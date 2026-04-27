#!/usr/bin/env bash
# Snapshot Mongo + MinIO into ./backups/<timestamp>.tar.gz
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

source .env

TS=$(date -u +%Y%m%d-%H%M%S)
BACKUP_DIR="$REPO_DIR/backups/$TS"
mkdir -p "$BACKUP_DIR"

echo "▸ Mongo dump…"
docker compose exec -T mongo mongodump \
  --username "${MONGO_ROOT_USER:-root}" \
  --password "${MONGO_ROOT_PASSWORD}" \
  --authenticationDatabase admin \
  --archive --gzip > "$BACKUP_DIR/mongo.archive.gz"

echo "▸ MinIO mirror…"
docker run --rm --network eazytask_default \
  -e MC_HOST_local="http://${MINIO_ROOT_USER}:${MINIO_ROOT_PASSWORD}@minio:9000" \
  -v "$BACKUP_DIR:/backup" \
  minio/mc mirror --quiet local /backup/minio

echo "▸ Compressing…"
cd "$REPO_DIR/backups"
tar czf "$TS.tar.gz" "$TS"
rm -rf "$TS"

echo "✓ Backup: $REPO_DIR/backups/$TS.tar.gz"
echo "  Size: $(du -h "$TS.tar.gz" | cut -f1)"
