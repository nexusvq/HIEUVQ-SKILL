---
name: revit-addin-delivery
description: >-
  Quy trình build, kiểm tra manifest/DLL, kiểm khóa file ReadWrite, cập nhật CHANGELOG.MD và checklist bàn giao
  cho các add-in Revit 2025 (.NET 8, WPF, x64) trong HIEUVQ.Tools.
  Dùng khi cần build/deploy add-in Revit, kiểm tra thay đổi sau git pull, hoặc chuẩn bị bàn giao/commit.
---

# Quy Trình Build, Deploy & Bàn Giao Revit Add-in

## 1. Xác định đúng source & đường dẫn manifest trước khi build

1. Xác nhận đang làm việc trực tiếp tại source chính (`D:\HIEUVQ.Tools\HIEUVQ.Tools`, trừ khi anh chỉ định khác).
2. **Đọc file `.addin` manifest đang cài** trong thư mục Addins Revit 2025 (`%AppData%\Autodesk\Revit\Addins\2025` hoặc `%ProgramData%\Autodesk\Revit\Addins\2025`) để biết chính xác thẻ `<Assembly>`.
   - Nếu manifest trỏ tới `bin\Debug\net8.0-windows\...`, **KHÔNG** truyền `-p:Platform=x64` làm output lệch sang `bin\x64\Debug\...`.
   - Phải build đúng đường dẫn mà manifest đang nạp; đảm bảo `RevitAPI.dll` / `RevitAPIUI.dll` để `Private=false` (không copy sang output).

## 2. Kiểm tra khóa DLL đúng chuẩn (chống bẫy mapped image)

- **Không** kiểm khóa chỉ bằng `FileAccess.Read` với `FileShare.None` (Revit có thể vẫn map image và chặn ghi đè).
- Phải xác nhận tiến trình Revit và thử mở handle `FileAccess.ReadWrite` với `FileShare.None` **không ghi dữ liệu** khi cần kiểm nhả lock.
- **Không** rename/delete DLL đang bị khóa để bypass; không tự đóng/kill Revit hay ghi vào thư mục Addins trừ khi anh yêu cầu rõ hoặc nằm trong phạm vi workflow nghiệm thu đã chốt.

## 3. Build & kiểm chứng output

1. Build đúng project bị ảnh hưởng với target `net8.0-windows` (x64).
2. Đọc và xử lý toàn bộ warning/error mới do thay đổi gây ra.
3. Đối chiếu **timestamp / SHA-256 hash** của file DLL tại đúng đường dẫn `<Assembly>` trong manifest (cùng các dependency đi kèm nếu có).
4. **Không tự mở lại Revit** sau build; mặc định để anh tự mở Revit kiểm tra (trừ khi anh yêu cầu mở trong lượt hiện tại).

## 4. Xử lý sau `git pull`

- Đọc danh sách file thay đổi trong các commit vừa kéo về.
- Nếu có thay đổi source/UI/manifest của add-in → build lại đúng project đó, kiểm tra manifest và báo rõ trạng thái nạp.
- Nếu chỉ đổi tài liệu (`.md`) → báo rõ **không có DLL cần build**, không nói chung chung là "đã cập nhật Revit".
- Nếu xuất hiện add-in mới có file `.addin` → chỉ triển khai manifest khi Revit không chạy (nếu đang chạy thì báo anh); bỏ qua nếu anh nói chỉ cập nhật source.

## 5. Cập nhật `CHANGELOG.MD` & Checklist bàn giao

Với mọi thay đổi lớn (hoặc khi anh yêu cầu): cập nhật `CHANGELOG.MD` gồm ngày, nội dung đã làm, file bị ảnh hưởng, cách kiểm tra và lưu ý còn lại (không ghi thông tin nhạy cảm). Không tự tạo/sửa `README` chỉ vì vừa build.

**Checklist bắt buộc trước khi báo cáo:**
- [ ] Đúng Revit 2025, `net8.0-windows`, WPF, x64; đúng đường dẫn DLL trong manifest.
- [ ] Không thay đổi model/file ngoài phạm vi yêu cầu; giữ nguyên dirty files không liên quan.
- [ ] Mọi thay đổi `Document` trong `Transaction` / `TransactionGroup`, có rollback khi lỗi.
- [ ] Chuyển đơn vị bằng `UnitUtils` và `Shared/MetricLengthInput.cs` cho input `Length`.
- [ ] Đã validate input, selection, parameter, `null`, `IsValidObject`.
- [ ] Không gọi Revit API từ background thread; modeless UI qua `ExternalEvent`.
- [ ] Collector/filter đủ hẹp; không loop API nặng thừa.
- [ ] Phân biệt rõ phần đã kiểm bằng **build/unit/fixture** với phần còn cần **test thủ công / runtime trong Revit**.

**Test thủ công tối thiểu cần nhắc anh (khi chưa chạy runtime):**
1. Model mới/trống hoặc bản sao test.
2. Dữ liệu hợp lệ quy mô nhỏ.
3. Không chọn / chọn sai / nhấn `Esc`.
4. Parameter thiếu, read-only hoặc sai đơn vị.
5. Quy mô nhiều phần tử (kiểm hiệu năng & kết quả tổng hợp).
6. `Undo` 1 lần để kiểm tra phạm vi TransactionGroup.
