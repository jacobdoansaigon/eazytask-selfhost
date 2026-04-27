# Eazytask Self-Host

Bộ cài đặt self-hosted cho Eazytask — quản lý công việc cho doanh nghiệp Việt Nam.

> Repo này **không chứa source code**. Image được kéo từ Github Container Registry, build từ các repo source riêng.

## Quick start

```bash
git clone https://github.com/jacobdoansaigon/eazytask-selfhost.git
cd eazytask-selfhost
./install.sh
```

Sau khi cài đặt xong, truy cập `https://<your-domain>/setup?token=<SETUP_TOKEN>` (URL hiển thị cuối script).

## Yêu cầu hệ thống

- Linux server (Ubuntu 22.04+ khuyến nghị) hoặc macOS để dev
- Docker 24+, Docker Compose v2
- 2 vCPU, 4GB RAM tối thiểu (8GB khuyến nghị)
- 50GB disk
- Domain trỏ A record về IP server

## Component

| Service | Image | Port |
|---|---|---|
| MongoDB | `mongo:7` | 27017 (internal) |
| MinIO | `minio/minio` | 9000/9001 (internal) |
| Redis | `redis:7-alpine` | 6379 (internal) |
| client-backend | `ghcr.io/jacobdoansaigon/eazytask-client-backend:stable` | 3001 (internal) |
| client-worker | cùng image, command khác | - |
| client-frontend | `ghcr.io/jacobdoansaigon/eazytask-client-frontend:stable` | 3000 (internal) |
| Caddy | `caddy:2` | 80, 443 (public) |

System admin (`system-frontend`/`system-backend`) **không có** trong self-hosted.

## Tài liệu

- [Cài đặt](./docs/installation.md)
- [Nâng cấp](./docs/upgrade.md)
- [Sao lưu & khôi phục](./docs/backup.md)
- [Troubleshooting](./docs/troubleshooting.md)
- [FAQ](./docs/faq.md)

## License

Apache 2.0. Xem [LICENSE](./LICENSE).

Source code các app (`client-frontend`, `client-backend`) là proprietary của Eazytask, được phân phối dạng container image qua GHCR.
