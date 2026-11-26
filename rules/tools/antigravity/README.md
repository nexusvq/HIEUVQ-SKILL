# Ghi Chú Cấu Hình Riêng Cho Antigravity

Thư mục này dành cho các rule chỉ áp dụng riêng cho **Antigravity** (nếu cần trong tương lai).

## Cơ chế kết nối hiện tại từ `HIEUVQ-SKILL`

- **Global rule:** `~/.gemini/GEMINI.md` ← HardLink tới `rules/global.md`
- **Modular rules:** `~/.gemini/config/rules` ← NTFS Directory Junction tới `rules/shared`
- **Skills:** `~/.gemini/config/skills.json` trỏ thẳng tới `~/.hieuvq-skill/skills`
- **Các skill có sẵn:** Giữ nguyên bộ 33 skill GCP/BigQuery trong `~/.gemini/config/skills/` (không ghi đè, không chỉnh sửa `config.json` bằng tay).
- **Giới hạn cần nhớ:** Mỗi file rule tối đa **24 KB** (`validate.ps1` cảnh báo từ 18 KB và chặn ở 24 KB); tổng ngân sách always-on rules là **20,000 tokens**.
