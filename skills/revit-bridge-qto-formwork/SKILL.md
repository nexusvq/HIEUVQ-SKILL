---
name: revit-bridge-qto-formwork
description: >-
  Chuyên về sơn tự động ván khuôn (Paint vật liệu VÁN KHUÔN theo đúng biện pháp thi công cầu),
  chuẩn hóa màu vật liệu bê tông, đồng bộ khối lượng bê tông (KL_BT) và diện tích ván khuôn (DT_VK)
  theo phân nhóm 01d, loại trừ cấu kiện template cũ, và xuất/định dạng 1 bảng tổng hợp
  BẢNG TỔNG HỢP KHỐI LƯỢNG BÊ TÔNG VÀ VÁN KHUÔN duy nhất to rõ, không dòng trắng trên Sheet.
  Dùng khi anh yêu cầu bóc lại khối lượng bê tông & ván khuôn toàn cầu, sơn ván khuôn tự động,
  cập nhật lại khối lượng sau khi cắt/sửa cấu kiện, hoặc format bảng khối lượng trên bản vẽ.
---

# Kỹ Năng Sơn Ván Khuôn & Bóc / Format Bảng Khối Lượng Cầu (`Revit 2025`)

> **Phân loại chuyên môn:** **Bridge QTO, Auto-Paint Formwork & Schedule Formatting (Bóc khối lượng BT – Ván khuôn & Định dạng bảng KL)**.
> *(Tách riêng với kỹ năng dựng hình học 3D trong `revit-bridge-inverted-t-modeling`.)*

---

## 1. Quy chuẩn hiển thị vật liệu (Để kiểm tra 3D bằng mắt)

1. **Vật liệu `VÁN KHUÔN`:** Màu cam nổi bật **`RGB(255, 140, 0)`**, `UseRenderAppearanceForShading = False`, `Transparency = 0`.
2. **Tất cả vật liệu bê tông & vữa khe co giãn** (trừ nhựa/BTN/gạch/thép/cao su): chuẩn hóa màu xám trung tính **`RGB(192, 192, 192)`**, `UseRenderAppearanceForShading = False` → trong view 3D `ShadingWithEdges`, **màu cam chỉ duy nhất là mặt có tính ván khuôn**.
3. **Các cấu kiện KHÔNG tính vào bảng BT & VK:**
   - **Đá kê gối (`DV_DaKeGoi_*`):** Bắt buộc **xóa sạch sơn `VÁN KHUÔN`** (`RemovePaint`) trong mọi Family đá kê gối và loại khỏi bảng khối lượng.
   - **Không phải bê tông:** Lớp phủ BTN (`DV_BTN_*`), Thép khe co giãn, Cao su, Lan can thép, Gạch lát lề bộ hành, Vữa xi măng lát lề.
   - **Cầu template cũ ở tọa độ xa:** Lọc theo tâm `cx_m` của cầu đang làm, xóa trắng `01d. Phân nhóm cấu kiện` và gán `KL_BT = 0`, `DT_VK = 0` (tuyệt đối không xóa phần tử gốc).

---

## 2. Ma trận quy tắc sơn mặt `VÁN KHUÔN` theo đúng biện pháp thi công

> **Bẫy hình học:** Với mặt không lồi (mặt chữ L, mặt chữ U, bản mặt cầu khoét hốc), **tuyệt đối không** lấy trung điểm `0.5*(UV.Min + UV.Max)` trực tiếp — luôn dùng hàm `find_interior_uv(face)` kiểm tra `face.IsInside(uv)` trước khi gọi `Evaluate(uv)` và `ComputeNormal(uv)`.

| Cấu kiện | Mặt ĐƯỢC sơn `VÁN KHUÔN` | Mặt KHÔNG sơn (Loại trừ) |
| :--- | :--- | :--- |
| **Cọc khoan nhồi (`COC1`)** | Không sơn (`DT_VK = 0.00 m²`) | Đổ bê tông trong hố khoan |
| **BTL Mố / BTL Trụ / BTL BQD** | Mặt đứng chu vi (`\|n.Z\| < 0.65`) | Mặt trên, mặt đáy; BTL BQD trừ mặt áp mố |
| **Mố cầu (`MO CAU - LBH`) & Bệ trụ** | Giữ sơn chuẩn sẵn có + cập nhật màu cam | Kiểm tra nếu người dùng vừa cắt thêm mặt đứng mới |
| **Thân trụ tròn (`BR-SUB-TRU TRON`)** | Chỉ mặt trụ đứng (`\|n.Z\| < 0.5`). **Kiểm tra gán vật liệu `BÊ TÔNG THÂN TRỤ`** (sửa lỗi `<By Category>` bị nhận nhầm sang `VÁN KHUÔN`!) | Mặt đáy ngàm bệ & mặt đỉnh đỡ xà mũ |
| **Xà mũ trụ (`XA MU`)** | Toàn bộ mặt đứng, mặt nghiêng & đáy (`n.Z <= 0.5`) | Mặt đỉnh trên cùng; **trừ diện tích tiếp xúc đầu cột `N × π × R²`** khỏi `DT_VK` (VD: `3 × π × 1.0² = 9.425 m²`) |
| **Bản quá độ (`DV_BQD_*`)** | 2 mặt đứng bên + mặt đầu phía đường | Mặt trên, mặt đáy, mặt áp tường đỉnh mố, mạch nối tim đường |
| **Dầm chủ T ngược đúc sẵn** | Toàn bộ mặt (đáy, thành bên, đầu dầm, lỗ D42) | Chỉ trừ mặt đỉnh trên cùng |
| **Dầm ngang đầu chữ U & giữa nhịp** | Mặt đứng ngang lộ thiên theo pháp tuyến xiên (`\|n · RIB_N\| > 0.85`) + mặt đáy phẳng lộ thiên giữa khe dầm (`n.Z < -0.95`) | Mặt đỉnh trên cùng, mặt sàn trên bản đáy chữ U, mặt bên áp sườn dầm chủ, mặt vát tỳ lên cánh dưới dầm chủ |
| **Tấm đan khe & Tấm đan lề bộ hành** | Đáy + 4 cạnh đứng của **từng tấm rời** (`n.Z <= 0.5`) | Mặt trên hở (đúc sẵn) |
| **Bản mặt cầu (`DV_BanMatCau_*`)** | Toàn bộ mặt đứng chu vi (gồm mặt chặn hốc khe co giãn & 4 má bên hốc chờ) + 2 mặt đáy hẫng ngoài cùng | Mặt đường trên cùng, toàn bộ đáy các khoang giữa dầm (đã có tấm đan khe), và mạch nối nội bộ qua trụ |
| **Gờ lan can, Bó vỉa & Gờ đỡ** | Mặt đứng chu vi (`\|n.Z\| < 0.65`) | Mặt trên, mặt đáy, mạch nối nội bộ (nếu có) |
| **Vữa khe co giãn nhịp (`DV_VuaKheCoGian_Nhip_*`)** | Chỉ 2 mặt đứng hở hướng khe co giãn 50 mm | Mặt trên, đáy ngồi lên đỉnh dầm, mặt sau áp bản mặt cầu, 2 đầu bịt kẹp giữa bó vỉa & má bản mặt cầu, bậc áp ray thép |
| **Vữa khe co giãn mố (`DV_VuaKheCoGian_Mo_*`)** | Mặt đứng hở hướng khe 50 mm + 2 đầu bịt 2 bên | Mặt trên, mặt đáy trên tường đỉnh mố, mặt sau áp tường đỉnh |
| **Cống tròn BTLT quay ly tâm (`CONG TRON D1500`)** | Toàn bộ mặt khuôn ngoài, đầu loe, vai/rãnh đầu trơn & 2 đầu mút (`24/26` mặt Revolution) | **KHÔNG sơn lòng trụ trong** (tạo hình bằng lực quay ly tâm, không lắp khuôn trong) |
| **Cống hộp đúc sẵn (`CONG HOP` / `CO TAI`)** | 4 mặt đứng ngoài, 4 mặt đứng trong (kể cả vát góc), 2 mặt đầu/đuôi & mặt đáy bản tai/khớp | Mặt đổ hở trên cùng; **bắt buộc tách riêng** `Bản quá độ` (`DV_BQD_*`) và `BTL` (`DV_BTL_*`) thành Loadable Family độc lập để hiện thành các dòng riêng trên bảng KL (không gộp vào thân cống) |
| **Tấm đan đúc sẵn (`TAM DAN HT1` / `TAM DAN KT`)** | Toàn bộ mặt cạnh đứng chu vi + mặt đáy (và má trong hốc chữ U / lỗ chờ nếu có) | Chỉ trừ mặt trên hở (đúc phẳng trên bàn đúc) |

---

## 3. Đồng bộ Shared Parameters & Công thức tính chuẩn

Sử dụng đúng 3 Shared Parameter GUID chuẩn dự án:
- `01d. Phân nhóm cấu kiện`: `05f6d37e-8cef-40e5-ba49-94d60d8aa100` (đánh số `01. ...`, `02. ...` theo trình tự thi công từ móng → mố/trụ → dầm → mặt cầu → hoàn thiện).
- `KL_BT` (`KHỐI LƯỢNG BÊ TÔNG`): `c7a30005-4475-47e2-8692-2292f7637805`
- `DT_VK` (`DIỆN TÍCH VÁN KHUÔN`): `c7a30008-4475-47e2-8692-2292f7637808`
- Xóa về `0.0` hai tham số ván khuôn cũ (nếu còn): `1456e693-5959-1010-db6a-46dbfe33138c`, `85d9a915-e678-43f5-a33f-9be7a161fdd4`.

**Quy tắc đọc thể tích & diện tích chuẩn từ Revit:**
- **Bê tông (`bt_vol_ft3`):** Cộng `el.GetMaterialVolume(mid)` cho mọi `mid` trong `el.GetMaterialIds(False)` có tên chứa `BÊ TÔNG` / `BE TONG` / `VỮA KHE CO GIÃN` và không chứa từ khóa loại trừ (`VÁN KHUÔN`, `THÉP`, `GỐI`, `CAO SU`, `LỚP PHỦ`, `BTN`, `GẠCH`, `VỮA XI MĂNG`).
- **Ván khuôn (`vk_area_ft2`):**
  1. Từ Paint trong Family: mọi `mid` trong `el.GetMaterialIds(False)` có tên `VÁN KHUÔN` và `GetMaterialVolume(mid) < 1e-5` → cộng `el.GetMaterialArea(mid, False)`.
  2. Từ Paint mức Project: mọi `mid` trong `el.GetMaterialIds(True)` có tên `VÁN KHUÔN` → cộng `el.GetMaterialArea(mid, True)`.
  3. Ngoại lệ bắt buộc: `COC1` → ép `0.0`; `XA MU` → trừ diện tích đầu cột `N × π × R²`.

> **Khi anh cắt/chỉnh 1 cấu kiện (VD: cắt mố) và yêu cầu tính lại KL:** Chạy script re-sync `KL_BT`/`DT_VK` trên toàn bộ cấu kiện có `01d`, báo rõ bảng **Trước / Sau / Chênh lệch**, đồng thời quét nhanh xem mặt cắt mới có tạo mặt đứng chưa sơn `VÁN KHUÔN` hay không để báo anh quyết định.

---

## 4. Tạo & Format 1 Bảng Tổng Hợp Duy Nhất Đẹp, To Rõ Trên Sheet

1. **Dọn bảng cũ:** Xóa `VÁN KHUÔN`, `KHỐI LƯỢNG BÊ TÔNG`, `Generic Model Material Takeoff` (và bản cũ nếu tạo lại).
2. **Bí kíp bỏ dòng trắng dưới tiêu đề cột (`Blank row before data = OFF`) 100% native:**
   - `ViewSchedule.CreateSchedule(...)` luôn bật mặc định dòng trắng và **Revit 2025 API không có setter tắt dòng trắng**.
   - **Giải pháp chuẩn:** Tìm 1 bảng Generic Model sẵn có trong file đã tắt dòng trắng (VD: `LAN CAN THÉP`), gọi `src_sched.Duplicate(ViewDuplicateOption.Duplicate)` → đổi tên thành **`BẢNG TỔNG HỢP KHỐI LƯỢNG BÊ TÔNG VÀ VÁN KHUÔN`** → gọi `ClearFilters()`, `ClearSortGroupFields()`, `ClearFields()` rồi nạp lại đúng 3 cột (`01d`, `KL_BT`, `DT_VK`).
3. **Cấu hình cột, lọc & tổng:**
   - Cột 1: `PHÂN NHÓM CẤU KIỆN` — căn trái, rộng **`165 mm`**.
   - Cột 2: `KHỐI LƯỢNG BÊ TÔNG (m³)` — `DisplayType = Totals`, căn phải, rộng **`100 mm`**, đơn vị `CubicMeters`, làm tròn `0.01`.
   - Cột 3: `DIỆN TÍCH VÁN KHUÔN (m²)` — `DisplayType = Totals`, căn phải, rộng **`100 mm`**, đơn vị `SquareMeters`, làm tròn `0.01`.
   - Filter: `01d != ""` AND `KL_BT > 0.00001`.
   - Sort/Group: theo `01d` tăng dần, `IsItemized = False`, `ShowGrandTotal = True`, `ShowGrandTotalTitle = True`, `GrandTotalTitle = "TỔNG CỘNG"`.
4. **Cỡ chữ lớn dễ đọc trên khổ A3 (`420 × 297 mm`):**
   - Tạo 3 `TextNoteType` từ font chuẩn dự án (`BR Style 2` / nhân bản từ `CT3`):
     - `KL_TITLE_6.0MM`: **`6.0 mm Bold`** → `TitleTextTypeId`
     - `KL_HEADER_4.5MM`: **`4.5 mm Bold`** → `HeaderTextTypeId`
     - `KL_BODY_4.0MM`: **`4.0 mm Regular`** → `BodyTextTypeId`
   - Đặt lên Sheet bố trí chung (căn giữa trong vùng trống phía trên khung tên, VD `X ≈ 217.5 mm`, `Y ≈ 162.5 mm` trên A3) và **xuất ảnh PNG qua `export_view_image_safe` để mắt kiểm tra trực tiếp**.
5. **Giới hạn Revit 2025 API cần báo minh bạch (KHÔNG vẽ nét Detail Line giả):**
   - Revit 2025 API chưa mở quyền lập trình cho 2 ô **`Grid in headers/footers/spacers`** và **`Outline`** trong tab Appearance (nên nếu bảng mẫu gốc chưa tích sẵn 2 ô này, dòng `TỔNG CỘNG` sẽ chưa có đường kẻ khung dưới).
   - Không vẽ Detail Line giả đè lên Sheet vì sẽ lệch khi đổi số dòng hoặc di chuyển bảng; thay vào đó nhắc anh tích 2 ô trên trong `Appearance → Edit...` (mất 5 giây, có hiệu lực native vĩnh viễn).

---

## 5. Bảng KL Bê tông & Ván khuôn Công thức sống cho Cấu kiện đúc sẵn (`QTO_*`, Schedule `03`)

Khi dự án gồm nhiều đốt/tấm cấu kiện đúc sẵn (Tấm đan, Cống hộp, Cống tròn BTLT) và anh cần tự nhập/sửa tay cột **`SỐ LƯỢNG CẤU KIỆN`** trực tiếp trên bảng Revit để tổng bê tông & ván khuôn tự nhảy (`0.000` sai số, không cần script/add-in):

1. **Nhúng 7 Instance Shared Parameters (`9a220001-7650-4f10-9002-000000000001..07`) trực tiếp vào Loadable Family (`Generic Models`) qua `FamilyManager.AddParameter` + `SetFormula`:**
   - `QTO_PhanNhom` (`Text`): tên hàng cấu kiện (VD `01. Cống tròn BTLT D1500 L=2.5m`, `02. Bản quá độ (2 bản)`, `03. BTL 100mm`).
   - `QTO_MacBT` (`Text`): mác bê tông (VD `BT 30MPa`, `BT 15MPa`).
   - `QTO_SoLuongCK` (`Integer`): số lượng cấu kiện (mặc định `1` hoặc số đốt thực tế — người dùng sửa tay trực tiếp trên bảng!).
   - `QTO_BT_1CK` (`Number`, `0.001`): thể tích Solid thực 1 cấu kiện (`m³`).
   - `QTO_VK_1CK` (`Number`, `0.01`): diện tích sơn `VÁN KHUÔN` thực 1 cấu kiện (`m²`, khớp chính xác `GetMaterialArea(False)`/`True`).
   - `QTO_TongBT` (`Number`, `0.001`): công thức sống **`QTO_BT_1CK * QTO_SoLuongCK`**.
   - `QTO_TongVK` (`Number`, `0.01`): công thức sống **`QTO_VK_1CK * QTO_SoLuongCK`**.
2. **Tạo bảng thường `ViewSchedule.CreateSchedule(doc, OST_GenericModel)` (`IsKeySchedule = False`):**
   - Đặt tên `<Prefix> - 03. BẢNG KHỐI LƯỢNG BÊ TÔNG VÀ VÁN KHUÔN`, lọc `QTO_PhanNhom HasValue`, sort theo `QTO_PhanNhom`, bật `Totals` trên `QTO_TongBT` và `QTO_TongVK`, bật `GrandTotalTitle = "TỔNG CỘNG:"`.
   - Kiểm chứng sống trước khi bàn giao bằng giao dịch rollback thử đổi `QTO_SoLuongCK = 1 → 10` xác nhận cả `QTO_TongBT` và `QTO_TongVK` nhảy đúng `×10` với sai số `0.000`.
