---
trigger: model_decision
description: >-
  Quy chuẩn giao diện NEXUS TOOL Canvas (chuẩn KCPD 3653d20 anh chốt 2026-10-24) và quy tắc nhận diện thương hiệu.
  Áp dụng khi tạo mới, sửa đổi hoặc review XAML, WPF UI, theme, icon, Ribbon hoặc dialog của bất kỳ add-in NEXUS TOOL nào.
---

# Quy Chuẩn Giao Diện & Nhận Diện NEXUS TOOL (Shared Rule)

> **Phạm vi:** Dùng chung toàn máy cho mọi add-in thuộc bộ NEXUS TOOL.
> **Nguồn kỹ thuật chi tiết trong dự án:** `NEXUS_UI_QUY_TAC_CHUNG.md` và `HIEUVQ.KetCauPhanDuoi` mốc commit `3653d20`.
> **Skill đi kèm khi chuyển/tạo UI:** `nexus-ui-canvas-migration`.

---

## 1. Chuẩn nhận diện thương hiệu NEXUS TOOL

- **Tên thương hiệu hiển thị:** **NEXUS TOOL** (không dùng `NXS` làm logo mặc định). Tab Ribbon hiển thị `Nexus Tool`; tên nút lệnh viết hoa chữ đầu từng từ (VD: `Kết Cấu Phần Dưới`, `Tạo Tường Chắn`), dùng font/cỡ chữ mặc định của Revit.
- **Header Canvas hiện hành (chốt 2026-10-24):** Wordmark `Nexus tool.` (`PrimaryTextBrush` cho chữ, `CanvasFocusBrush` cho dấu chấm), tên công cụ (`SecondaryTextBrush`), tab tính năng và cụm chọn theme cùng shell.
- **Thanh tiêu đề native (nhắc lại 2026-10-27):** Chứa icon cầu tháp cổng và `NEXUS TOOL` luôn giữ nền trắng/sáng, chữ tối, icon nguyên màu như KCPD/KCPT — không đổi theo theme nội dung Canvas.
- **Bộ nút Theme (`Theo Revit` / `Sáng` / `Tối`):** Phải có đủ icon `Monitor`/`Sun`/`Moon` `15×15 DIP`, nét `1.7`, gap `7`, màu theo `Foreground` nút. `Theo Revit` đọc UI theme native (không đọc màu nền viewport model).
- **Asset chính thức đã duyệt:**
  - Ribbon PNG: `BrandAssets/Ribbon/Approved-2026-10-13` (16/32 px cho Ribbon, 128 px thu xuống cho header với `BitmapScalingMode=HighQuality`; không phóng 16/32 px, không đổi màu/cắt nền/sinh lại ảnh đã duyệt).
  - `Window.Icon` cầu tháp cổng: `BrandAssets/Window/Approved-2026-10-13`.
  - Ánh xạ cố định: ảnh `08` → `HIEUVQ.BmcLopPhu`; ảnh `10` → nút Bản Mặt Cầu trong `HIEUVQ.KetCauPhanTren`; ảnh `07` → Rải Tấm Ván Khuôn & hai cửa sổ Dầm SPT/Dầm I.
  - Icon trong content/card/nút dùng đúng geometry Lucide của `CanvasIcons.xaml` (giữ file license); không dùng ký tự Unicode thay icon.
- **Không đưa tên thương hiệu** (`NEXUS`, `NEXUS TOOL`) vào tiêu đề hoặc nội dung hộp xác nhận, cảnh báo, lỗi, `TaskDialog`, status bar hay tên bước Undo/Transaction — chỉ mô tả hành động/vấn đề.
- Trước khi thay thế asset hình ảnh đã có, luôn trình bày concept để anh duyệt trước.

## 2. Chuẩn Canvas chung (Mốc KCPD `3653d20`)

- **Hiệu lực:** Là chuẩn duy nhất cho toàn bộ add-in hiện tại/tương lai (thay hoàn toàn chuẩn màu BaoMat/Executive cũ, font 11/input 28/hàng 36 và tab gạch chân cũ).
- **Nguồn tái sử dụng:** `CanvasResources.xaml`, `CanvasPresentation.cs` (36 token Sáng/Tối), `CanvasIcons.xaml`, `CanvasControlFrame`, `CanvasPopupHost`, `CanvasDropDown`. Không tạo dependency runtime vào DLL KCPD; không lan implicit style ra `Application.Resources` của Revit.
- **Thông số kích thước (DIP WPF — không thu phóng theo cửa sổ):**
  - Font: `Segoe UI Variable`, fallback `Segoe UI`.
  - Cỡ chữ: Wordmark `19 SemiBold`, Tiêu đề trang `25`, Nội dung/card heading `13`, Input/nút/giá trị bảng/tab `12`, Nhãn phụ/header bảng `11`.
  - Control: TextBox/ComboBox cao `33`, bo `5`, viền `1`; Button cao tối thiểu `34`, bo `7`; Nút theme cao tối thiểu `32`; Hàng bảng `43` / header `36` (report auto-height tối thiểu `43`); Card bo `10`, padding `16`.
  - Checkbox: hình vuông `15×15`, nền trắng, tick đen, bo `2` (không tô tick theo màu thương hiệu).
  - Khoảng hở nhịp giữa các control/nút cùng hàng: **`8 DIP`** (cả trong bảng/card động). Scrollbar dày `11`, grip bo `5`.

## 3. Ràng buộc trình bày, Viền, Popup & Nghiệp vụ

- **Căn lề:** Input số/text ngắn, ComboBox, STT/giá trị bảng và cụm áp dụng từ–đến căn giữa ngang/dọc (kể cả khi đang sửa); mô tả dài/log/report căn trái và wrap đầy đủ (không ellipsis làm mất thông tin). Tên parameter có `_` hiển thị literal.
- **Viền & Clip (bài học Mố 125% DPI):** Mọi control, bảng, tooltip, context menu và popup ComboBox phải đủ **4 cạnh và 4 góc bo** ở mọi state và DPI thật. Kiểm tra cả `LayoutClip` của ancestor/owner và `PopupRoot/HWND`; không đặt `AppContext` switch toàn Revit để chữa clip.
- **Cửa sổ & Cuộn:** Auto-fit vừa `WorkArea`, giữ header/footer cố định. Bảng/log/preview tự cuộn trong viewport hữu hạn; không lồng `ScrollViewer` phá virtualization hoặc che footer.
- **Bảo toàn nghiệp vụ:** Chuẩn hóa UI chỉ đổi lớp presentation; tuyệt đối không bỏ nút, bỏ gate QA, đổi workflow, đổi dữ liệu/ownership/Undo hoặc tạo dependency giải pháp ngoài phạm vi. Khác biệt bố cục ảnh hưởng workflow phải hỏi anh trước.
- **Khi đề xuất UI chưa chốt bố cục:** Trình bày tối đa 3 phương án tương tác **trong cùng chuẩn Canvas** (không đề xuất 3 phong cách/palette khác chuẩn). Khi đã yêu cầu áp chuẩn Canvas, đi thẳng bước inventory + mapping.
