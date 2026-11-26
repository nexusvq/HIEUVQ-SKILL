---
name: memory-manager
description: >-
  Quản lý, phân loại, cập nhật và đồng bộ Rules, Skills và Memory trong kho lưu trữ duy nhất
  HIEUVQ-SKILL (~/.hieuvq-skill) cho cả Antigravity, Codex và Claude Code.
  Dùng khi anh yêu cầu ghi nhớ quyết định mới, cập nhật quy tắc, tạo skill mới,
  đọc bối cảnh cũ hoặc đồng bộ kho giữa các máy tính.
---

# Memory & Knowledge Manager (`HIEUVQ-SKILL`)

Kho lưu trữ nguồn duy nhất (Single Source of Truth): `~/.hieuvq-skill` (`github.com/nexusvq/HIEUVQ-SKILL`).

## 1. Phân loại đúng nơi lưu trước khi ghi

Luôn xác định **Loại tri thức** và **Phạm vi (Scope)** trước khi sửa/tạo file:

| Nội dung anh vừa chốt / yêu cầu lưu | Đưa vào đâu? | Ghi chú bắt buộc |
| :--- | :--- | :--- |
| Quy tắc bắt buộc cho **mọi dự án, mọi AI** | `rules/global.md` | Giữ siêu gọn (< 8 KB) vì luôn nạp ở mọi phiên. |
| Quy tắc bắt buộc theo **lĩnh vực dùng chung** (Revit API, UI Canvas, Dynamo) | `rules/shared/<chủ-đề>.md` | Giữ < 18 KB (trần cứng 24 KB); có YAML frontmatter `trigger: model_decision`. |
| Quy tắc chỉ thuộc **1 dự án cụ thể** | `rules/projects/<dự-án>.md` | Giữ < 18 KB; không trộn vào `rules/global.md`. |
| Cấu hình đặc thù **1 công cụ AI** (VD: `default.rules` của Codex) | `rules/tools/<tool>/` | Chỉ đặt thứ không thể chia sẻ chung 3 tool. |
| Quy trình nhiều bước tái sử dụng được | `skills/<tên-skill>/SKILL.md` | `name` chữ thường nối `-`, `description` rõ lúc nào cần gọi. |
| Hồ sơ, sở thích, bài học chung **mọi dự án** | `memory/global/*.md` | Cập nhật 1 dòng tóm tắt vào `memory/INDEX.md` nếu thêm file mới. |
| Quyết định đã chốt (ADR), bẫy kỹ thuật của **1 dự án** | `memory/projects/<dự-án>/*.md` | Ghi rõ **ngày chốt**, **version/phạm vi**, và trạng thái **đã nghiệm thu native hay chưa**. |
| Ghi chú/đường dẫn **chỉ thuộc máy cục bộ hiện tại** | `rules/local/*.md` hoặc `memory/local/*.md` | Đã có trong `.gitignore`, không push lên GitHub. |

## 2. Quy trình cập nhật & đồng bộ

1. **Đọc trước khi ghi:** Mở đúng file đích và `memory/INDEX.md` để cập nhật thay vì tạo bản trùng lặp hoặc mâu thuẫn với quyết định cũ.
2. **Thay thế rõ ràng khi đổi quyết định:** Nếu quyết định mới thay thế quyết định cũ, cập nhật trực tiếp hoặc ghi rõ `[Đã thay thế bởi chốt ngày ...]` để agent sau không áp nhầm quy tắc cũ.
3. **Cập nhật mục lục:** Nếu tạo file mới trong `memory/`, thêm dòng tương ứng vào `memory/INDEX.md`.
4. **Kiểm tra hợp lệ:** Chạy script kiểm tra trước khi commit:
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\validate.ps1"
   ```
5. **Đồng bộ liên kết (nếu vừa thêm/xóa skill hoặc rule mới):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode link
   ```
6. **Commit & Push (chỉ push khi anh đồng ý hoặc yêu cầu đồng bộ):**
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\scripts\sync.ps1" -Mode push -Message "<commit message rõ nghĩa>"
   ```

## 3. Ràng buộc an toàn

- **Không bao giờ ghi bí mật** (token, mật khẩu, API key, `auth.json`, dữ liệu dự án khách hàng) vào kho.
- **Không để bất kỳ file rule nào vượt 24 KB** (cảnh báo từ 18 KB). Nếu file phình lớn, tách phần lịch sử/quyết định chi tiết sang `memory/projects/<dự-án>/`.
- **Khi đổi máy / bắt đầu ngày mới:** Chạy `sync.ps1 -Mode pull` để kéo bản mới nhất trước khi làm việc.
