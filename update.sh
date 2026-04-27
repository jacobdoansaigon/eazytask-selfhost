#!/usr/bin/env bash
# Pull latest image tags and restart services. Migrations run automatically on backend boot.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_DIR"

echo "▸ Backing up before upgrade…"
./backup.sh

echo "▸ Pulling latest images…"
docker compose pull

echo "▸ Restarting services…"
docker compose up -d --remove-orphans

echo "▸ Pruning old images…"
docker image prune -f

echo "✓ Upgrade complete. Check: docker compose ps"
