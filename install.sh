#!/usr/bin/env bash
# Eazytask Self-Host installer
# Usage: ./install.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="$REPO_DIR/.env"
ENV_EXAMPLE="$REPO_DIR/.env.example"

cyan() { printf "\033[36m%s\033[0m\n" "$*"; }
green() { printf "\033[32m%s\033[0m\n" "$*"; }
yellow() { printf "\033[33m%s\033[0m\n" "$*"; }
red() { printf "\033[31m%s\033[0m\n" "$*" >&2; }

# --- 1. Pre-flight ---
cyan "▸ Kiểm tra môi trường…"

if ! command -v docker >/dev/null 2>&1; then
  red "Docker chưa cài. Cài tại https://docs.docker.com/engine/install/"
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  red "Docker Compose v2 chưa có. Cập nhật Docker."
  exit 1
fi

if ! command -v openssl >/dev/null 2>&1; then
  red "openssl không có. Cài: apt install openssl"
  exit 1
fi

green "✓ Môi trường OK"

# --- 2. .env ---
if [[ ! -f "$ENV_FILE" ]]; then
  cp "$ENV_EXAMPLE" "$ENV_FILE"
  cyan "▸ Tạo .env từ .env.example"
fi

# Helper: set or generate secret in .env
set_secret() {
  local key="$1"
  local current
  current=$(grep -E "^${key}=" "$ENV_FILE" | cut -d= -f2- || true)
  if [[ -z "$current" ]]; then
    local val
    val=$(openssl rand -base64 32 | tr -d '/+=' | head -c 40)
    # macOS sed needs -i ''; Linux just -i. Use perl for portability.
    perl -i -pe "s|^${key}=.*|${key}=${val}|" "$ENV_FILE"
    yellow "  generated: ${key}"
  fi
}

cyan "▸ Sinh secret…"
set_secret MONGO_ROOT_PASSWORD
set_secret MINIO_ROOT_PASSWORD
set_secret REDIS_PASSWORD
set_secret JWT_SECRET
set_secret JWT_REFRESH_SECRET
set_secret SETUP_TOKEN

# --- 3. Domain ---
DOMAIN_VAL=$(grep -E "^DOMAIN=" "$ENV_FILE" | cut -d= -f2-)
if [[ -z "$DOMAIN_VAL" || "$DOMAIN_VAL" == "eazytask.example.com" ]]; then
  echo
  read -r -p "Nhập domain (vd: tasks.congtyabc.vn): " DOMAIN_INPUT
  if [[ -z "$DOMAIN_INPUT" ]]; then
    red "Bắt buộc nhập domain."
    exit 1
  fi
  perl -i -pe "s|^DOMAIN=.*|DOMAIN=${DOMAIN_INPUT}|" "$ENV_FILE"
  perl -i -pe "s|^PUBLIC_URL=.*|PUBLIC_URL=https://${DOMAIN_INPUT}|" "$ENV_FILE"
  green "✓ Domain: $DOMAIN_INPUT"
fi

# --- 4. Pull & start ---
cyan "▸ Kéo image (có thể mất vài phút)…"
docker compose pull

cyan "▸ Khởi động services…"
docker compose up -d

# --- 5. Wait & report ---
cyan "▸ Chờ healthcheck…"
sleep 5
docker compose ps

SETUP_TOKEN_VAL=$(grep -E "^SETUP_TOKEN=" "$ENV_FILE" | cut -d= -f2-)
PUBLIC_URL_VAL=$(grep -E "^PUBLIC_URL=" "$ENV_FILE" | cut -d= -f2-)

echo
green "════════════════════════════════════════════════════════════════"
green "  Eazytask đã chạy!"
green "════════════════════════════════════════════════════════════════"
echo
yellow "  1. Trỏ DNS A record của domain về IP server này"
yellow "  2. Đợi 1-2 phút để Caddy lấy cert HTTPS"
yellow "  3. Mở URL setup (chỉ dùng được 1 lần):"
echo
green "     ${PUBLIC_URL_VAL}/setup?token=${SETUP_TOKEN_VAL}"
echo
yellow "  4. Tạo tài khoản admin đầu tiên qua wizard"
echo
cyan "Log: docker compose logs -f"
cyan "Stop: docker compose down"
cyan "Backup: ./backup.sh"
echo
