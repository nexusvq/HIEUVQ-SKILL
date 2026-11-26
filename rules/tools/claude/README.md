# Ghi Chú Cấu Hình Riêng Cho Claude Code

Thư mục này dành cho các ghi chú hoặc rule đặc thù riêng của **Claude Code** (nếu phát sinh về sau).

## Cơ chế kết nối hiện tại từ `HIEUVQ-SKILL`

- **Global rule:** `~/.claude/CLAUDE.md` ← HardLink tới `rules/global.md`
- **Modular rules:** `~/.claude/rules` ← NTFS Directory Junction tới `rules/shared`
- **Skills:** `~/.claude/skills/<skill-name>` ← NTFS Directory Junction từng skill tới `skills/<skill-name>`
- Khi cài đặt Claude Code trên máy này hoặc máy khác, toàn bộ Rules, Skills và Memory tự động có hiệu lực ngay sau khi chạy `scripts/setup.ps1`.
