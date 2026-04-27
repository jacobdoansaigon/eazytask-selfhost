# Cài đặt Eazytask Self-Host

## 1. Chuẩn bị server

- Ubuntu 22.04 LTS hoặc Debian 12 (khuyến nghị)
- Tối thiểu 2 vCPU, 4GB RAM, 50GB disk
- Mở port 80 và 443 ra Internet

Cài Docker:

```bash
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
newgrp docker
```

## 2. Trỏ DNS

Tạo A record cho domain (vd: `tasks.congtyabc.vn`) trỏ về IP server.

Kiểm tra:

```bash
dig +short tasks.congtyabc.vn
# phải trả ra IP server
```

## 3. Tải bundle

```bash
# Cách 1: clone repo
git clone https://github.com/jacobdoansaigon/eazytask-selfhost.git
cd eazytask-selfhost

# Cách 2: tải release artifact
wget https://github.com/jacobdoansaigon/eazytask-selfhost/releases/latest/download/eazytask-selfhost.tar.gz
tar xzf eazytask-selfhost.tar.gz
cd eazytask-selfhost-*
```

## 4. Chạy installer

```bash
./install.sh
```

Script sẽ:

1. Kiểm tra Docker, openssl
2. Sinh `.env` từ `.env.example` nếu chưa có
3. Generate ngẫu nhiên các secret (Mongo, MinIO, Redis, JWT, setup token)
4. Hỏi domain (nếu chưa nhập trong `.env`)
5. Pull image từ GHCR
6. Khởi động services
7. In URL setup wizard

## 5. Setup wizard

Mở URL được in cuối installer:

```
https://tasks.congtyabc.vn/setup?token=<SETUP_TOKEN>
```

Tại đây nhập:

- Tên công ty (workspace)
- Email + mật khẩu admin đầu tiên
- LLM API key (Anthropic hoặc OpenAI) — bỏ trống nếu chưa có, cấu hình sau qua `Workspace Admin → AI`

Sau khi tạo xong, `SETUP_TOKEN` tự động vô hiệu — không ai có thể tạo workspace mới qua URL đó.

## 6. Kiểm tra

```bash
docker compose ps           # tất cả status: healthy
docker compose logs -f      # theo dõi log
```

Truy cập `https://tasks.congtyabc.vn` → đăng nhập bằng admin vừa tạo.

## Troubleshooting

Xem [troubleshooting.md](./troubleshooting.md).
