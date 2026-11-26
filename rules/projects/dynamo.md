# Project Rules — Dynamo Workspace (`D:\HIEUVQ\dynamo`)

> **Phạm vi:** **Chỉ áp dụng khi làm việc trong workspace `D:\HIEUVQ\dynamo`** (graph `.dyn`, script Python Dynamo, review add-in xuất phát từ Dynamo).
> **Kết hợp cùng:** `rules/global.md` và `rules/shared/dynamo-geometry.md`.

---

## 1. Phạm vi & Nguyên tắc riêng

- Áp dụng đầy đủ toàn bộ quy ước hình học chiếu `q = abs(u.X * r.Y - u.Y * r.X)`, hệ trục cục bộ khi mirror, thứ tự `Point → Mirror → Family → Rotation → Cut`, cấm `DirectShape`, và tham số hình học động trong `rules/shared/dynamo-geometry.md`.
- Khi chuyển đổi một graph `.dyn` sang C# Revit add-in chính thức, chuyển sang tuân thủ `rules/projects/hieuvq-tools.md` và `rules/shared/revit-api.md` (không dùng Dynamo/pyRevit/macro thay thế khi anh yêu cầu add-in C#).
- Không ghi đè hoặc xóa các bản checkpoint/review trong `_HIEUVQ_ADDIN_REVIEW` hoặc file `.zip` checkpoint nếu chưa được anh yêu cầu rõ.
- Giữ nguyên file `D:\HIEUVQ\dynamo\AGENTS.md` trong workspace cho tương thích ngược khi mở trực tiếp thư mục đó; khi có quy tắc mới thì cập nhật đồng bộ cả `rules/shared/dynamo-geometry.md` trong kho `HIEUVQ-SKILL`.
