# Quyết Định & Hợp Đồng Riêng — `HIEUVQ.BmcLopPhu` (BMC / Lớp Phủ Cũ)

> **Phạm vi:** Project `HIEUVQ.Tools` → riêng module `HIEUVQ.BmcLopPhu`.
> **Trích xuất từ:** Mục 2 `AGENT.MD` (cập nhật tới 2026-11-15).
> **Ma trận nghiệm thu trong repo code:** `tools/BmcNativeAcceptance.md`.

---

## 1. Workflow v2 & Chú thích khi cập nhật (chốt 2026-10-28)

- **Tách riêng Bản mặt cầu hoặc Lớp phủ** (không tạo chung):
  - **Bản mặt cầu:** Mỗi lần đúng 1 tấm / 1 Family, bắt buộc pick 2 nét CAD thẳng đầu/cuối, không có khe/không chia-gộp theo khe; tên chung + mã nhịp nhập theo hồ sơ (không ép STT). Khi pick đủ 2 nét, thứ tự pick/ô đầu-cuối tùy ý (tự xác định theo lý trình giao với tim hiện hành); 1 nét hoặc nhập lý trình vẫn giữ đúng ý nghĩa đầu/cuối.
  - **Lớp phủ:** 1 Family chung; khe chỉ thuộc Lớp phủ (lưu cả dòng khe tắt và chuỗi rộng nhập dở).
  - DTO workflow v2 độc lập ownership v1 (giữ đọc cũ, không tự tiếp quản đợt cũ nhiều tấm/tạo chung, không tự xóa 3 Family test cũ).
- **Chú thích khi cập nhật (chốt 2026-10-28):** Kiểm kê dim/tag/cao độ/dốc qua mọi view. Giữ native ref đúng; chỉ tạo lại chú thích mới khi bắt buộc có ánh xạ duy nhất và khôi phục đầy đủ kiểu/dữ liệu. Loại không phục hồi được phép tiếp tục sau khi anh xác nhận danh sách tác động cụ thể (tắt khe phải hỏi tác động mất dim đo khe). Không làm số đo giả bằng `TextNote`.

## 2. Mặt cắt cố định & Nested Mass (chốt 2026-10-21 & 2026-11-15)

- **Mặt cắt cố định (15/11):** Hỗ trợ Family mặt cắt chỉ có vòng Model/Reference Curve không có numeric instance parameter bằng phép dịch toàn bộ Mass/host trong Family tạm, đối chiếu Solid chuẩn hóa + ID/UID/Type/pose/dữ liệu rồi rollback/readback. Không dùng scalar diện tích mặt cong làm chứng cứ duy nhất: đối chiếu đầy đủ mặt Hermite/Plane và trim loop Line/Hermite/NURBS (chuẩn hóa affine UV theo chain rule). Family có numeric instance vẫn giữ phép thử parameter, không fallback.
- **Nested Mass (21/10):** Mỗi nested Mass sửa parameter instance trực tiếp ở Properties (không tự association toàn bộ lên host); cập nhật giữ giá trị riêng từng mặt cắt. Bước 600 (hoặc bước nhập) theo tim XY giữ lưới đều, chỉ thêm ở điểm gãy hướng/cao độ thật.

## 3. Nạp đè, Dọn nhịp, UI & Proof Khe xiên (21–24/10/2026)

- **Nạp đè giữ instance (22/10):** Cập nhật tại chỗ, giữ ID/UniqueId instance & Type suốt đợt (không xóa–tạo lại instance); chỉ chấp nhận ID định nghĩa Family mới sau `LoadFamily` khi chứng minh khớp đầy đủ Project/tên/category/placement/ownership và không tạo Family trùng. Giữ `Mark`/`Comments` theo `BuiltInParameter` ID.
- **UI & Preview (21–23/10):** Hiển thị đầy đủ `"Bản mặt cầu"`, `"Lớp phủ"`, `"Bản mặt cầu và lớp phủ"` (không rút thành BMC ở nhãn hiển thị); bảng Đầu ra căn giữa ngang/dọc toàn ô; preview trải ngang theo tim XY phóng đại khe xiên từ DTO thật.
- **Dọn nhịp (23/10):** Quyền xóa kèm điểm điều khiển/bản ghi hệ thống chỉ dành riêng cho Family bị loại có baseline của chính công cụ (chặn ngay nếu có dim/tag/Group/pin/storage ngoài). Dùng chung `NativeGeneratedCleanupService.Inspect`; phân loại `Material`/`PropertySetElement`/`AppearanceAssetElement` theo API type.
- **Vòng đời Family tạm (23/10):** Dùng CLR `ReferenceEquals`, đóng con trước cha không lưu; reacquire bằng khóa rời sau Regenerate/Load/Close.
- **Khe xiên & Proof cảnh báo (23–24/10):** Chỉ acknowledge 2 warning đã duyệt (`InaccurateSketchLine` / `InaccurateMassingSketchLine`) khi có exact delta proof (trước–sau `NewLoftForm` / Regenerate / Commit) chứng minh thuộc đúng 4 curve CAD kín cùng cutter/plane; không whitelist theo `typeof(Element)` hay class đơn thuần; `CaptureLoftInput` chụp plane input trước `NewLoftForm`; ngoại lệ leaf proof chỉ cho private leaf sinh trong delta Commit duy nhất CAD parent.
