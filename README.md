# HIEUVQ-SKILL — Kho Lưu Trữ Tập Trung Rules, Skills & Memory (Single Source of Truth)

Private repository lưu trữ và đồng bộ **1 nguồn duy nhất** toàn bộ **Rules**, **Skills** và **Memory** thuần Markdown (`.md`, không wrapper) cho **Antigravity**, **Codex** và **Claude Code** trên mọi máy tính.

---

## 1. Bản đồ phân loại phạm vi (Scope) & mức độ dùng chung

| Thư mục | Phạm vi áp dụng | Dùng chung giữa các AI | Có push lên Git? |
| :--- | :--- | :--- | :--- |
| `rules/global.md` | **Toàn máy (Global)** — mọi dự án | **Chung 100%**: Antigravity (`~/.gemini/GEMINI.md`), Codex (`~/.codex/AGENTS.md`), Claude (`~/.claude/CLAUDE.md`) | Có |
| `rules/shared/*.md` | **Toàn máy theo chủ đề** (Revit API, NEXUS UI, Dynamo) | **Chung 100%**: Junction vào `~/.gemini/config/rules` & `~/.claude/rules`; Codex đọc theo `global.md` | Có |
| `rules/projects/*.md` | **Theo từng dự án riêng** (`hieuvq-tools`, `dynamo`...) | **Chung 100%** khi làm việc đúng dự án | Có |
| `rules/tools/<tool>/` | **Đặc thù riêng 1 công cụ AI** (VD: `codex/default.rules`) | Riêng từng công cụ | Có |
| `rules/local/` | **Chỉ máy cục bộ này** (override tạm/đường dẫn riêng máy) | Chỉ máy hiện tại | **Không** (`.gitignore`) |
| `skills/<tên>/SKILL.md` | **Quy trình tái sử dụng** (nạp theo nhu cầu) | **Chung 100%**: Antigravity (`skills.json`), Codex & Claude (Junction từng skill) | Có |
| `memory/INDEX.md` | **Mục lục trí nhớ** — điểm vào duy nhất | **Chung 100%** cho Antigravity, Codex, Claude | Có |
| `memory/global/*.md` | **Trí nhớ toàn máy** (hồ sơ, sở thích, bài học chung) | **Chung 100%** | Có |
| `memory/projects/<dự-án>/` | **Trí nhớ từng dự án** (quyết định đã chốt, bẫy kỹ thuật) | **Chung 100%** khi làm đúng dự án | Có |
| `memory/local/` | **Ghi chú chỉ riêng máy này** | Chỉ máy hiện tại | **Không** (`.gitignore`) |

---

## 2. Setup đầy đủ trên máy mới (2 lệnh — ~10 giây)

Yêu cầu: Windows đã cài Git và đăng nhập GitHub tài khoản `nexusvq`. Không cần quyền Administrator.

```powershell
git clone https://github.com/nexusvq/HIEUVQ-SKILL.git "$env:USERPROFILE\.hieuvq-skill"
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\setup.ps1"
```

Lệnh `setup.ps1` tự động thực hiện:
1. Gắn **HardLink** file `rules/global.md` vào Antigravity (`~/.gemini/GEMINI.md`), Codex (`~/.codex/AGENTS.md`) và Claude Code (`~/.claude/CLAUDE.md`).
2. Gắn **NTFS Directory Junction** thư mục `rules/shared` vào Antigravity (`~/.gemini/config/rules`) và Claude Code (`~/.claude/rules`).
3. Gắn **HardLink** `rules/tools/codex/default.rules` vào `~/.codex/rules/default.rules`.
4. Đăng ký `skills/` trực tiếp trong `~/.gemini/config/skills.json` (giữ nguyên các skill sẵn có) và gắn **Junction từng skill** vào `~/.codex/skills/` (giữ nguyên `.system/` & skill có sẵn) và `~/.claude/skills/`.
5. Cài Git `pre-commit` hook chạy `scripts/validate.ps1` (kiểm tra kích thước rule, frontmatter skill, link memory, chặn lộ secret).
6. Chạy `sync.ps1 -Mode doctor` để xác nhận toàn bộ liên kết đều xanh.

---

## 3. Lệnh vận hành hằng ngày

```powershell
# Kéo bản mới nhất từ GitHub và cập nhật liên kết (dùng khi mới mở máy / đổi máy)
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode pull

# Kiểm tra trạng thái Git, liên kết HardLink/Junction, dung lượng rule & quét secret
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode doctor

# Xem trước thay đổi liên kết mà không ghi đĩa
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode link -WhatIf

# Validate, commit và đẩy thay đổi lên GitHub Private Repo
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode push -Message "docs: update memory"
```

---

## 4. Nguyên tắc giữ kho sạch & an toàn

- **Không bọc wrapper**: mọi rule, skill, memory là file `.md` mở đọc/sửa trực tiếp.
- **Mỗi file rule luôn giữ < 18 KB** (trần cứng 24 KB theo giới hạn Antigravity).
- **Tuyệt đối không commit bí mật**: token, API key, `auth.json`, `*.sqlite`, dữ liệu dự án khách hàng.
- **Không sao chép trùng**: sửa 1 nơi duy nhất trong `C:\Users\ADMIN\.hieuvq-skill`, cả 3 công cụ AI tự nhận ngay lập tức.
