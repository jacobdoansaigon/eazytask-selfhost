#!/usr/bin/env bash
# Restore from a backup .tar.gz. WARNING: overwrites current data.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

if [[ $# -ne 1 ]]; then
  echo "Usage: ./restore.sh <path-to-backup.tar.gz>" >&2
  exit 1
fi

BACKUP_FILE="$1"
if [[ ! -f "$BACKUP_FILE" ]]; then
  echo "File not found: $BACKUP_FILE" >&2
  exit 1
fi

echo "⚠️  This will OVERWRITE current data. Press Ctrl-C to cancel."
read -r -p "Type 'restore' to confirm: " CONFIRM
[[ "$CONFIRM" == "restore" ]] || { echo "Aborted."; exit 1; }

source .env

TMP=$(mktemp -d)
trap "rm -rf $TMP" EXIT

echo "▸ Extracting…"
tar xzf "$BACKUP_FILE" -C "$TMP"
SNAPSHOT=$(ls "$TMP" | head -1)

echo "▸ Stopping services (keep DB running)…"
docker compose stop client-backend client-worker client-frontend

echo "▸ Mongo restore…"
docker compose exec -T mongo mongorestore \
  --username "${MONGO_ROOT_USER:-root}" \
  --password "${MONGO_ROOT_PASSWORD}" \
  --authenticationDatabase admin \
  --archive --gzip --drop < "$TMP/$SNAPSHOT/mongo.archive.gz"

echo "▸ MinIO restore…"
docker run --rm --network eazytask_default \
  -e MC_HOST_local="http://${MINIO_ROOT_USER}:${MINIO_ROOT_PASSWORD}@minio:9000" \
  -v "$TMP/$SNAPSHOT/minio:/restore" \
  minio/mc mirror --overwrite --quiet /restore local

echo "▸ Restarting services…"
docker compose up -d

echo "✓ Restore complete."
