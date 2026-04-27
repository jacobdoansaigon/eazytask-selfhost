# CLAUDE.md — eazytask-selfhost

> Đọc file này trước mọi thay đổi. Đây là source of truth về phạm vi, ranh giới và quy trình của repo.

## 1. Mục tiêu

Repo này là **deployment kit** cho khách self-host Eazytask. Cung cấp:

- `docker-compose.yml` — orchestrate Mongo + MinIO + Redis + Eazytask app
- Script `install.sh`, `update.sh`, `backup.sh`, `restore.sh`
- Cấu hình Caddy (auto HTTPS via Let's Encrypt)
- Tài liệu cài đặt cho khách (không phải developer)

Mục tiêu xa: khách `git clone && ./install.sh` là chạy được, không cần biết Docker.

## 2. Phạm vi — ĐƯỢC làm

- Sửa `docker-compose.yml` (thêm/đổi service)
- Cập nhật script bash (`install.sh`, etc.)
- Cấu hình Caddy
- Viết doc tiếng Việt cho khách
- Bump image tag khi có release mới của 4 repo source
- Github Actions tạo release artifact (`.tar.gz` bundle để khách tải về)

## 3. Phạm vi — KHÔNG được làm

- **Không chứa source code** của bất kỳ app nào (`client-frontend`, `client-backend`, etc.)
- **Không build image** trong repo này. Image build ở repo source, push lên GHCR; repo này chỉ pull.
- **Không hardcode secret**. Mọi secret generate runtime trong `install.sh` hoặc nhập từ `.env`.
- **Không có route admin/billing logic** — system-frontend/system-backend không thuộc self-hosted.
- **Không support migration từ legacy Eazytask** trong v1. Sẽ làm khi có khách yêu cầu.

## 4. Persona phục vụ

Repo này phục vụ **khách self-host** (DevOps/IT của doanh nghiệp). Họ:

- Có quyền root server
- Biết Docker cơ bản (hoặc copy/paste theo doc)
- Không có kiến thức Mongo/Redis sâu — script phải tự xử lý

## 5. Quy ước commit

Conventional Commits, scope dùng tên service:

- `feat(compose): add zalo bot service`
- `fix(install): handle missing docker-compose v2`
- `chore(docs): update upgrade guide`
- `release: v1.2.0`

## 6. CI/CD

- **CI:** mọi PR → `shellcheck` cho `.sh`, `docker compose config` validate, link check trong docs
- **Release:** tag `v*` → Github Actions tạo bundle `.tar.gz` đính vào Github Release, khách download trực tiếp
- **Image stable channel:** `:stable` tag chỉ trỏ về image đã QA, update mỗi 2-4 tuần
- **Image edge channel:** `:edge` cho early adopter, build từ `develop` branch của 4 repo source

## 7. QA checklist trước release

- [ ] `./install.sh` chạy clean trên Ubuntu 22.04 fresh
- [ ] HTTPS hoạt động (Caddy auto-cert)
- [ ] Setup wizard tạo workspace + admin đầu tiên thành công
- [ ] Tạo task, upload attachment, gửi tin chatbot — happy path xanh
- [ ] `./backup.sh` tạo file backup, `./restore.sh` từ file đó dựng lại được
- [ ] `./update.sh` kéo image mới không mất data

## 8. Phối hợp với 4 repo source

Khi 4 repo source release version mới:

1. Repo source push image `:vX.Y.Z` lên GHCR
2. Maintainer self-host bump tag trong `docker-compose.yml` (hoặc CI bot tự bump)
3. Test lại checklist §7
4. Tag `vX.Y.Z` cho repo này
5. Cập nhật `docs/upgrade.md` nếu có breaking change

## 9. License

Apache 2.0 cho repo này (deployment kit). App source code là proprietary, image phân phối qua GHCR.
