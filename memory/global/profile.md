# User Profile & Môi Trường Kỹ Thuật (Global Memory)

> **Phạm vi:** Global — dùng chung cho mọi dự án và mọi công cụ AI (Antigravity, Codex, Claude Code).
> **Cập nhật gần nhất:** 2026-11-26

---

## 1. Thông tin làm việc

- **Người dùng:** Anh Hiếu (xưng hô: gọi **anh**, xưng **em**; ngôn ngữ chính: **tiếng Việt**).
- **Chuyên ngành:** Kỹ sư kết cấu cầu / BIM Automation (Revit, AutoCAD, Dynamo, C#/.NET).
- **Tài khoản GitHub:** `nexusvq` (`hieutqt.9a2@gmail.com`).
- **Thương hiệu bộ công cụ:** **NEXUS TOOL** (repo chính: `github.com/nexusvq/HIEUVQ.Tools`).

## 2. Môi trường phần mềm & công cụ AI

- **Hệ điều hành:** Windows (PowerShell, Git `2.55+`, Git Credential Manager, GitHub CLI `gh`).
- **Nền tảng phát triển Revit:** Autodesk Revit **2025**, `.NET 8` (`net8.0-windows`), C#, WPF, x64.
- **Công cụ AI sử dụng song song:**
  - **Antigravity** (`~/.gemini/`) — kho cấu hình `~/.gemini/config/` (có sẵn 33 skill GCP/BigQuery giữ nguyên).
  - **Codex** (`~/.codex/`).
  - **Claude Code** (`~/.claude/`) — sẵn sàng đồng bộ chung.
- **MCP Servers tích hợp:**
  - `765t-forge`: Tự động hóa AutoCAD (repo tham khảo `D:\HIEUVQ.Tools\765T-Forge`, upstream `meococ/765T-Forge`).
  - `bim765t-flow` / `765t-flow`: Điều khiển và kiểm chứng runtime Revit thực tế (dùng cho `"review/check Revit"` và `"test tự động"`).

## 3. Các dự án chính

- **`HIEUVQ.Tools`** (`D:\HIEUVQ.Tools\HIEUVQ.Tools`): Bộ add-in Revit C#/WPF NEXUS TOOL (KCPT, KCPD, BMC/Lớp phủ, Tạo dầm ngang, Tường chắn, Rải gờ lan can, Rải dầm ngang/ván khuôn SPT, Đặt dầm Adaptive, DimensionTools, CadCoordinates, Bảo Mật Family).
- **`Dynamo`** (`D:\HIEUVQ\dynamo`): Thư viện graph Dynamo cầu/kết cấu và quy ước hình học chiếu cục bộ.
- **`HIEUVQ-SKILL`** (`~/.hieuvq-skill` → `github.com/nexusvq/HIEUVQ-SKILL`, Private): Kho lưu trữ nguồn duy nhất (SSOT) cho Rules, Skills và Memory.
