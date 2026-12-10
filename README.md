# HIEUVQ-SKILL — Kho Lưu Trữ Tập Trung Rules, Skills & Memory (Single Source of Truth)

Private repository lưu trữ và đồng bộ **1 nguồn duy nhất** toàn bộ **Rules**, **Skills** và **Memory** thuần Markdown (`.md`, không wrapper) cho **Antigravity**, **Codex** và **Claude Code** trên mọi máy tính.

---

## 1. Sơ đồ cây thư mục (Dễ hình dung & quản lý)

```text
HIEUVQ-SKILL/  (Local: C:\Users\ADMIN\.hieuvq-skill)
├── README.md                              # Tài liệu tổng quan & hướng dẫn setup máy mới
├── .gitignore                             # Chặn secrets, *.sqlite, rules/local/*, memory/local/*
├── .gitattributes                         # Chuẩn hóa xuống dòng LF/CRLF giữa các máy
│
├── rules/                                 # === 1. RULES (Thuần .md, mỗi file < 24 KB) ===
│   ├── global.md                          # [Global | Chung 3 AI] Vai trò, tiếng Việt, quy trình, bản đồ nạp
│   ├── shared/                            # [Shared | Chung 3 AI] Tự nạp theo chủ đề (Junction -> Anti & Claude)
│   │   ├── revit-api.md                   #   Quy tắc bất biến Revit 2025 / .NET 8 / Modeless / UnitUtils
│   │   ├── nexus-ui.md                    #   Chuẩn nhận diện NEXUS TOOL & Canvas KCPD (mốc 3653d20)
│   │   └── dynamo-geometry.md             #   Hệ chiếu q, mirror cục bộ, cấm DirectShape, tham số động
│   ├── projects/                          # [Project | Riêng dự án] Chỉ đọc khi mở đúng dự án
│   │   ├── hieuvq-tools.md                #   Kiến trúc solution, source chính, ràng buộc HIEUVQ.Tools
│   │   └── dynamo.md                      #   Quy ước riêng workspace D:\HIEUVQ\dynamo
│   ├── tools/                             # [Tool | Đặc thù từng AI] Chỉ chứa phần không dùng chung được
│   │   ├── antigravity/README.md          #   Ghi chú cấu hình riêng Antigravity
│   │   ├── codex/default.rules            #   Prefix allowlist riêng Codex (HardLink -> ~/.codex/rules/)
│   │   └── claude/README.md               #   Ghi chú cấu hình riêng Claude Code
│   └── local/                             # [Local | KHÔNG PUSH GIT] Override riêng cho từng máy tính
│       └── README.md
│
├── skills/                                # === 2. SKILLS (Chuẩn mở SKILL.md | Chung 3 AI) ===
│   ├── memory-manager/SKILL.md            #   Phân loại Rule/Skill/Memory & đồng bộ lên HIEUVQ-SKILL
│   ├── revit-addin-delivery/SKILL.md      #   Build x64, kiểm manifest/lock DLL, CHANGELOG, bàn giao
│   ├── revit-addin-acceptance-testing/    #   Nguyên lý & quy trình nghiệm thu đa tầng + hiện trường sạch sau test
│   ├── revit-flow-auto-test/SKILL.md      #   Quy ước "review Revit" & "test tự động" qua MCP 765T Flow
│   ├── revit-bridge-inverted-t-modeling/  #   [Bridge 3D] Dựng cầu xiên dầm T ngược (Loadable Family, U-diaphragm, KCG chữ L)
│   ├── revit-bridge-qto-formwork/         #   [Bridge QTO] Sơn ván khuôn Paint, bóc KL BT-VK & format bảng KL chuẩn
│   ├── nexus-ui-canvas-migration/SKILL.md #   Quy trình 6 bước chuyển UI Canvas + checklist 12 mục
│   └── git-commit-review/SKILL.md         #   Review commit/PR/collaborator an toàn
│
├── memory/                                # === 3. MEMORY (Thuần .md | Chung 3 AI) ===
│   ├── INDEX.md                           #   Mục lục siêu gọn (~2 KB) — mở file này trước khi tra cứu
│   ├── global/                            # [Global | Mọi dự án]
│   │   ├── profile.md                     #   Hồ sơ làm việc, tech stack, MCP tools (765T-Forge/Flow)
│   │   ├── preferences.md                 #   Gu giao tiếp, sơ đồ minh họa, phong cách báo cáo
│   │   └── lessons.md                     #   Bài học đa dự án (Windows link, khóa DLL, ngưỡng 24 KB)
│   ├── projects/                          # [Project | Riêng từng dự án]
│   │   ├── hieuvq-tools/
│   │   │   ├── decisions-kcpt.md          #   Quyết định đã chốt: BMC, LTN, KCG, Lớp phủ, BTKCG, Cut/Join
│   │   │   ├── decisions-kcpd.md          #   Quyết định đã chốt: Adaptive 0–1, Cọc, Join/Cut/Pin, Tiền tố mã
│   │   │   ├── decisions-bmc-legacy.md    #   Hợp đồng riêng HIEUVQ.BmcLopPhu (fixed-profile, khe xiên...)
│   │   │   ├── decisions-ui-brand.md      #   Mốc chốt nhận diện NEXUS TOOL, Ribbon PNG, Canvas KCPD/KCPT
│   │   │   └── geometry-lessons.md        #   Bẫy hình học, DPI 125% clip & Revit API từng gặp
│   │   └── dynamo/
│   │       └── notes.md                   #   Danh mục graph & lưu ý bảo vệ workspace D:\HIEUVQ\dynamo
│   └── local/                             # [Local | KHÔNG PUSH GIT] Đường dẫn/ghi chú tạm riêng máy này
│       └── README.md
│
└── scripts/                               # === 4. TỰ ĐỘNG SETUP & ĐỒNG BỘ 1 LỆNH ===
    ├── setup.ps1                          #   Cài nhanh toàn bộ trên máy mới (Anti + Codex + Claude + hook)
    ├── sync.ps1                           #   Vận hành hằng ngày: pull | push | status | link | doctor
    └── validate.ps1                       #   Kiểm tra size rule <= 24 KB, YAML SKILL.md, link INDEX, secret
```

### Luồng đồng bộ 1 nguồn duy nhất (Single Source of Truth)

```mermaid
flowchart LR
    GH["GitHub Private Repo\nnexusvq/HIEUVQ-SKILL"] <-->|"git pull / push"| LOCAL["~/.hieuvq-skill\n(1 kho duy nhất)"]
    LOCAL -->|"HardLink global.md\nJunction rules/shared\nskills.json"| ANTI["Antigravity\n(~/.gemini)"]
    LOCAL -->|"HardLink AGENTS.md + default.rules\nJunction từng skill"| CODEX["Codex\n(~/.codex)"]
    LOCAL -->|"HardLink CLAUDE.md\nJunction rules/shared + từng skill"| CLAUDE["Claude Code\n(~/.claude)"]
```

---

## 2. Bản đồ phân loại phạm vi (Scope) & mức độ dùng chung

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

## 3. Setup đầy đủ trên máy mới (2 lệnh — ~10 giây)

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

## 4. Lệnh vận hành hằng ngày

```powershell
# Kéo bản mới nhất từ GitHub, cập nhật liên kết & tự nâng cấp add-in DV nếu có bản mới (khi Revit đang đóng)
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode pull

# Kiểm tra trạng thái Git, liên kết HardLink/Junction, dung lượng rule & quét secret
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode doctor

# Xem trước thay đổi liên kết mà không ghi đĩa
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode link -WhatIf

# Validate, commit và đẩy thay đổi lên GitHub Private Repo
powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode push -Message "docs: update memory"
```

---

## 5. Nguyên tắc giữ kho sạch & an toàn

- **Không bọc wrapper**: mọi rule, skill, memory là file `.md` mở đọc/sửa trực tiếp.
- **Mỗi file rule luôn giữ < 18 KB** (trần cứng 24 KB theo giới hạn Antigravity).
- **Tuyệt đối không commit bí mật**: token, API key, `auth.json`, `*.sqlite`, dữ liệu dự án khách hàng.
- **Không sao chép trùng**: sửa 1 nơi duy nhất trong `C:\Users\ADMIN\.hieuvq-skill`, cả 3 công cụ AI tự nhận ngay lập tức.
