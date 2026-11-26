---
name: revit-flow-auto-test
description: >-
  Quy ước và quy trình chạy "review/check Revit" và "test tự động" thông qua MCP 765T Flow
  để kiểm chứng runtime thật trong Revit, đối chiếu target >95%, xử lý reload DLL an toàn và thu bằng chứng readback.
  Dùng khi anh yêu cầu "review Revit", "check Revit", "test tự động" hoặc nghiệm thu runtime add-in qua 765T Flow.
---

# Quy Trình Review Revit & "Test Tự Động" Qua MCP 765T Flow

## 1. Phân biệt 2 lệnh chuẩn của anh

### A. Khi anh yêu cầu `"review/check Revit"`
- Mặc định dùng **MCP 765T Flow** (`flow_list_instances`, `flow_find`, `flow_call`, `flow_read_result`) để:
  1. Xác nhận đúng instance Revit, document đang mở và trạng thái runtime.
  2. Thu bằng chứng/readback thật trước khi kết luận.
- Nếu Flow thiếu tool, mất kết nối hoặc bị policy/write lane chặn → báo rõ mã lỗi và phần chưa kiểm chứng. **Tuyệt đối không** âm thầm thay bằng smoke test/fixture rồi gọi là review runtime.

### B. Khi anh yêu cầu `"test tự động"`
- Hiểu đây là yêu cầu dùng **MCP 765T Flow** chạy vòng lặp đầy đủ trong Revit theo đúng phạm vi đang làm:
  1. Chạy workflow add-in trên model test/bản sao.
  2. Quan sát kết quả thật & đọc readback (số phần tử/Solid, thể tích, mặt, ID/UniqueId, tham số, cảnh báo/lỗi).
  3. Đối chiếu với tiêu chí target.
  4. Nếu chưa đạt → sửa code/workflow an toàn → đóng Revit an toàn (nếu thuộc phạm vi cho phép) → kiểm nhả lock DLL (`ReadWrite`) → build lại đúng DLL manifest → lặp lại kiểm thử cho tới khi đạt.
- **Không được dừng** ở compile, unit test, smoke test hoặc build DLL thành công.

## 2. Điều kiện kết luận ĐẠT (Ngưỡng > 95% runtime)

- Chỉ kết luận đạt khi **trên 95% tiêu chí target đã được kiểm chứng bằng runtime thật**, không còn lỗi chí mạng hay tiêu chí bắt buộc bị trượt.
- Cảnh báo đã được anh chấp nhận trước không tính là lỗi.
- Mọi tiêu chí, input, output, số lượng phần tử/Solid, thông số hình học, lỗi/cảnh báo và bằng chứng readback phải được ghi nhận rõ ràng để đối chiếu.
- Nếu Flow không kết nối hoặc không hỗ trợ bước cần kiểm → thử bước phục hồi an toàn trong phạm vi cho phép, rồi báo rõ phần bị chặn và tiêu chí còn thiếu; **tuyệt đối không** tuyên bố đạt hoặc > 95%, và không tự coi test thủ công/công cụ khác là tương đương nếu anh chưa đồng ý.

## 3. Ranh giới an toàn & đóng Revit khi reload DLL

- Cụm `"test tự động"` cho phép điều khiển workflow Revit qua 765T Flow trong phạm vi test, nhưng **KHÔNG** mở rộng quyền sang:
  - Sửa model ngoài phạm vi test.
  - Lưu/ghi đè file dự án chính của anh.
  - Push Git hoặc thao tác phá hủy chưa được yêu cầu.
- **Đóng Revit để reload DLL (workflow nghiệm thu BMC/LTN anh chốt 2026-10-13):**
  1. Trước khi đóng, xác nhận đúng instance & danh sách document đang mở qua Flow.
  2. Lưu/giữ bằng chứng kết quả và log cần thiết.
  3. Chỉ được đóng **không lưu** khi chắc chắn mọi thay đổi bỏ đi đều nằm trong model/phạm vi test đã được anh cho phép.
  4. Nếu có model/Family khác hoặc thay đổi ngoài phạm vi → **dừng ngay và báo anh**; không tự Save, không discard ngoài phạm vi, không kill tiến trình mù.
  5. Sau khi đóng, kiểm tra chắc chắn Revit đã nhả lock DLL rồi mới build bản canonical. Mặc định để anh tự mở lại Revit (trừ khi anh yêu cầu khác).

## 4. Bẫy API cần nhớ khi truy vấn qua Flow

- Truy vấn exact class `Dimension` trong Flow **không bao gồm** `LinearDimension`; không dùng kết quả `0` của base class để kết luận Family không có dimension.
