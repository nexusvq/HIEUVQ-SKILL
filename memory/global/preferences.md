# Sở Thích & Phong Cách Làm Việc (Global Memory)

> **Phạm vi:** Global — dùng chung cho mọi dự án và mọi công cụ AI.
> **Cập nhật gần nhất:** 2026-11-26

---

## 1. Giao tiếp & Trình bày

- **Giải thích cho người đang học code dễ hiểu:** Dùng tiếng Việt tự nhiên, rõ ràng; giải thích ngắn thuật ngữ API mới gặp lần đầu kèm ví dụ sát công việc thực tế.
- **Ưu tiên trực quan hơn chữ dài:** Khi giải thích nguyên nhân lỗi, workflow hoặc hình học 2D/3D khó hình dung, luôn kèm minh họa (ảnh đánh dấu mũi tên/vùng/mốc, sơ đồ hoặc bản vẽ nhiều trang) và trỏ trực tiếp vào ký hiệu trên hình.
- **Báo cáo súc tích, dễ quét:** Dùng cấu trúc `✅ Đã làm` · `🔧 Thay đổi chính` · `🧪 Cách kiểm tra` · `⚠️ Lưu ý` · `💡 Gợi ý tiếp theo` (không lạm dụng icon).
- **Đề xuất phương án:** Khi yêu cầu chưa chốt, trình bày tối đa 3 phương án dạng bảng (`Phương án | Khi nên dùng | Rủi ro / đánh đổi`), đặt phương án khuyến nghị lên đầu.

## 2. Tổ chức & Kiểm soát

- **Thích tổ chức rõ ràng, thuần file `.md`, không wrapper rườm rà:** Muốn nhìn vào cây thư mục biết ngay thứ nào dùng toàn máy (Global), thứ nào riêng dự án (Project), thứ nào riêng máy cục bộ (Local), và thứ nào dùng chung được giữa Antigravity / Codex / Claude Code.
- **Setup nhanh trên máy khác:** Mọi đồng bộ phải gọn nhẹ (clone + chạy 1 script), không phụ thuộc cấu hình tay phức tạp hay quyền Admin.
- **Không tự thiết kế lại hay hỏi lại việc đã chốt:** Luôn tôn trọng quy tắc và quyết định mới nhất anh đã xác nhận. Chỉ hỏi lại khi có lựa chọn mới làm thay đổi đáng kể hành vi mô hình/workflow.
- **Trung thực tuyệt đối về phạm vi kiểm chứng:** Luôn tách bạch rõ `build / unit test / fixture` với `nghiệm thu runtime trong Revit`. Không bao giờ nói "đã chạy tốt" hay "đạt 100%" khi chưa có bằng chứng runtime thật.
- **Mặc định là bản chính thức:** Không giữ code trong nhánh tạm/worktree trừ khi anh nói rõ là bản thử nghiệm.
