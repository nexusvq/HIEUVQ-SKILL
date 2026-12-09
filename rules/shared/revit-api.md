---
trigger: model_decision
description: >-
  Quy tắc bất biến khi phát triển, sửa lỗi hoặc review Revit API C# (.NET 8, WPF, Revit 2025),
  bao gồm Transaction, UnitUtils, Modeless ExternalEvent, chọn parameter động, hiệu năng UI và hình học cốt thép.
---

# Quy Tắc Bất Biến Revit API & WPF Modeless (Shared Rule)

> **Phạm vi:** Dùng chung toàn máy (Antigravity / Codex / Claude) cho mọi add-in Revit C#.

---

## 1. An toàn Transaction & Ownership

- Mọi thay đổi `Document` phải nằm trong `Transaction`; gộp nhiều bước liên quan bằng `TransactionGroup` để Undo 1 lần. Không mở Transaction chỉ để đọc.
- Chỉ `Commit()` khi toàn bộ validation đầu vào đã đạt; lỗi phải `RollBack()` và báo rõ không có thay đổi nào được lưu. Không dùng `try/catch` nuốt lỗi, không tắt failure handling để che warning/error.
- **Cập nhật nguyên tử theo Ownership:** Lần chạy lại trên cùng phạm vi/khóa output phải cập nhật hoặc thay thế nguyên tử đúng kết quả do chính add-in sở hữu, không tạo trùng. Tuyệt đối không ghi đè/xóa phần tử không có ownership của add-in.
- Trước thao tác diện rộng (xóa, đổi type, ghi parameter hàng loạt), liệt kê rõ số lượng phần tử bị ảnh hưởng và yêu cầu xác nhận.
- **Cấm `DirectShape`** (kể cả tạm thời) khi tạo cấu kiện mô hình: kết quả lưu trong Revit phải là `FamilyInstance` thuộc Family có category, material, type/instance parameter và dữ liệu quản lý được.

## 2. Đơn vị, Tọa độ & Dữ liệu

- Đơn vị nội bộ Revit là **feet**. Luôn chuyển đổi bằng `UnitUtils.ConvertToInternalUnits` / `ConvertFromInternalUnits`; không hard-code `304.8`.
- **Nhập liệu chiều dài chuẩn:** Mọi ô nhập chiều dài và cột parameter kiểu `Length` hiểu thống nhất hậu tố `mm`, `cm`, `m` (không phân biệt hoa/thường, cho phép khoảng trắng; không hậu tố hiểu là `mm`). Dùng `Shared/MetricLengthInput.cs`, chuẩn hóa khi Enter/mất focus/áp dụng hàng loạt và kiểm lại trước Transaction; không dùng `double.TryParse` thô.
- Luôn kiểm tra `null`, `IsValidObject`, document đang mở, `ActiveView`, category, level, type và parameter trước khi dùng.
- Dùng `ElementId.InvalidElementId` và enum API thay vì magic number hoặc tên hiển thị phụ thuộc ngôn ngữ. Tham chiếu bền vững ưu tiên `UniqueId`.

## 3. Luồng chạy, Modeless WPF & View 2D/3D

- **API Context:** Chỉ gọi Revit API trên Revit UI thread hợp lệ. Không gọi API từ `Task.Run`, thread nền, timer hay callback WPF trực tiếp. Modeless window bắt buộc đi qua `ExternalEvent` + `IExternalEventHandler`.
- **Không giữ tham chiếu sống** tới `Document`, `UIDocument`, `Element`, `Parameter`, `Face`, `Solid` qua callback hoặc phiên làm việc; chỉ lưu khóa/DTO thuần và reacquire trong `ExternalEvent`.
- **Cửa sổ Modeless chuẩn:** Dùng `Show()`, duy trì **1 instance duy nhất** mỗi add-in (bấm Ribbon lần 2 chỉ activate cửa sổ đang mở). Khi pick trong Revit, tạm ẩn cửa sổ rồi khôi phục sau chọn/Esc/lỗi; không khóa cửa sổ chính Revit.
- Sau `PREVIEW` và `THỰC HIỆN`, giữ cửa sổ mở và giữ nguyên dữ liệu đã khai báo (chỉ reset khi anh chủ động yêu cầu). Thành công ghi vào vùng `ĐẦU RA`/status; modal dialog chỉ dùng cho lỗi, cảnh báo quan trọng hoặc xác nhận tác động dữ liệu.
- **Hỗ trợ View 2D/3D:** Đọc lại `ActiveView` mỗi lượt trong `ExternalEvent`. Nếu thao tác chỉ hỗ trợ 1 loại view, kiểm tra `ViewType` trước khi chạy và hướng dẫn chuyển view; không tự chuyển view.

## 4. Chuẩn Chọn Parameter Động

- Ưu tiên **quét parameter thực có** trên đối tượng nguồn để người dùng chọn qua `ComboBox` thay vì hard-code tên parameter.
- Hiển thị **tên parameter nguyên văn (literal)** kể cả dấu gạch dưới `_` (dùng `TextBlock` tránh WPF biến `_` thành phím tắt). Nhãn Family chỉ hiện `Tên Family : Tên Type`; nhãn parameter chỉ hiện `Tên parameter`, không nối hậu tố kỹ thuật (`INSTANCE`, `TYPE`, `Category`...) trừ khi anh yêu cầu riêng.
- Kiểu `Yes/No` bắt buộc dùng **checkbox** (cả cell và cụm áp dụng hàng loạt), không dùng ô nhập `0/1`. Cột kiểu dữ liệu dùng nhãn Revit chuẩn (`Text`, `Length`, `Angle`, `Slope`, `Number`, `Integer`, `Yes/No`).
- **Ghi nhớ state parameter (mặc định toàn bộ add-in):** Chuyển tab, đổi bộ lọc/phạm vi, quét lại nguồn, Preview hoặc Thực hiện không được xóa lựa chọn và giá trị đã nhập. Commit ô đang sửa trước khi dựng lại bảng, giữ dữ liệu theo khóa đối tượng ổn định trong vòng đời cửa sổ; chỉ reset khi anh chủ động yêu cầu hoặc nguồn thật sự không tương thích.
- Parameter do chế độ tự động quản lý phải giữ chọn, khóa/làm mờ cột đích và loại khỏi áp dụng hàng loạt; tắt tự động phải mở lại.

## 5. Mở rộng Family, Hình học & Hoàn thiện tổng quát

- Thiết kế công cụ dùng lại cho **nhiều dự án**, không vá riêng cho 1 model đang mở. Phân nhánh theo metadata Revit thật (`Category`, `FamilyPlacementType`, host/work plane, số điểm Adaptive, Instance/Type, đơn vị); không hard-code tên Family, Level, ElementId hay tọa độ mẫu.
- Luôn rà các biến thể: loadable vs System Family, Family không có `FamilyType`, nested Family, host/work-plane placement, Adaptive origin/transform, Revit Group, shared parameter.
- **Hoàn thiện tổng quát:** Mọi lỗi phải tìm nguyên nhân gốc, biến thành kiểm thử hồi quy, rà các nhánh lân cận và đối chiếu chính ca lỗi với ca đang chạy tốt. Không nới dung sai, bỏ mặt/đỉnh, tăng budget vô hạn hay fallback âm thầm để ép ra Solid.
- Phân biệt rõ bằng chứng **unit/fixture/build** với **Revit runtime/readback**.

- **Chuyển lệch móc đai tại cung uốn:** Khi hai móc đai kín cần tách để tránh trùng tim, bắt đầu và kết thúc chuyển mặt phẳng ở các cung uốn có sẵn. Đoạn thân giữa hai cung chạy thẳng, liền và tiếp tuyến với các cung. Giữ móc sát thân; chỉ chọn độ lệch đủ theo quy cách và đường kính thanh. Kiểm tra hình học Revit ở góc nhìn dọc thanh, đối chiếu bán kính uốn, chiều dài đuôi móc và lớp bảo vệ.
- **Bố trí cốt thép theo đúng lớp BTBV của Solid thực tế & bước thép tròn chẵn (quy tắc mặc định):** Khi dựng cốt thép 3D trong Revit, lấy hình dạng (topology), đường kính, bước rải và quy cách uốn/móc từ hồ sơ CAD, nhưng **luôn kéo dài và khống chế biên thanh thép theo đúng khai báo lớp bê tông bảo vệ (BTBV) thực tế trên Solid của host** (không mặc định ép chiều dài thanh phải khớp số chiều dài tĩnh trên CAD, vì CAD có thể thụt thừa hoặc vẽ sai). **Về bước rải:** mọi khoảng bên trong bắt buộc rải **đúng bước thép tròn chẵn theo thiết kế** (VD `100`, `150`, `200`, `500`, `600 mm` đo đúng phương thực, không tự ý chia đều thành bước lẻ); khi chiều dài vùng rải không chia hết cho bước thép, **dồn phần dư vào khoảng cuối cùng gần thanh biên** (giữ thanh biên đúng BTBV, tránh cấn nếu dư quá nhỏ). Với thép móc liên kết hai lớp (C-link / đai móc), đặt đúng mặt phẳng và tâm cung móc để **hai đầu móc ôm tiếp xúc khít cặp thanh thiết kế** (không lơ lửng lệch pha), rải đúng bước tròn 3D và né va chạm các thanh vuông góc lân cận; đối chiếu minh bạch chênh lệch chiều dài/số lượng/khối lượng với CAD sau khi dựng.
- **Ghim (`Pin`) cốt thép sau khi bố trí:** Mọi thanh hoặc bộ cốt thép (`Rebar` / `RebarInSystem`, cả native lẫn free-form) vừa được tạo mới hoặc chỉnh vị trí đều phải gán `Pinned = true` ngay sau khi hoàn tất đặt/kiểm tra vị trí, để tránh click nhầm kéo lệch thanh thép trong Revit. Khi cần cập nhật lại thanh đã ghim, tạm bỏ ghim (`Pinned = false`) trong `Transaction` rồi ghim lại (`Pinned = true`) sau khi hoàn tất, trừ khi anh yêu cầu giữ mở ghim.

## 6. Hiệu năng nhập liệu & Cập nhật UI

- Phân loại trường nhập theo tác động thật: **metadata/tên xuất** | **ngưỡng QC** | **hiển thị/vật liệu** | **hình học/nguồn**. Gõ tên Family/output không được quét model hay dựng lại Solid/mesh theo từng ký tự.
- Mọi thay đổi liên quan phải **invalidate QA/readiness cũ** đúng cách; tách revision cho `input/QA`, `scene` và `model/nguồn` để callback trễ không ghi đè dữ liệu mới.
- Debounce/coalesce yêu cầu cập nhật hình học liên tiếp; cập nhật UI phải **idempotent** (không Clear/reset lại `ItemsSource`, độ rộng cột hay camera khi dữ liệu không đổi). Dừng lịch/timer khi ẩn hoặc đóng cửa sổ.

## 7. Preview 3D Modeless

- Mặc định dựng trong `Viewport3D` WPF (hoặc HelixToolkit DX11 có WPF fallback cho màn hình đã duyệt như Mố), không dùng `PreviewControl` hay tự tạo/đổi view Revit.
- Tách kiến trúc sạch: DTO thuần → `PreviewGeometryBuilder` (không phụ thuộc engine) → `I3DPreviewRenderer`.
- Dựng **tăng dần** theo role đã có Family hợp lệ; nút `TOP` đặt camera từ `+Z` nhìn xuống `-Z`; không reset camera/orbit/zoom khi đổi offset, góc hay chọn hàng (chỉ auto-fit lần đầu có hình hoặc khi bấm `FIT`).
