---
name: revit-bridge-inverted-t-modeling
description: >-
  Chuyên về dựng mô hình BIM 3D cầu xiên dầm T ngược BTCT DƯL (1 nhịp hoặc nhiều nhịp liên tục,
  góc xiên bất kỳ, dốc ngang biến thiên mố-trụ) trong Revit 2025 bằng Loadable Family (cấm DirectShape)
  qua pyRevit Agent: hiệu chỉnh mố MO CAU - LBH, dầm ngang đầu nhịp chữ U liền khối, bản mặt cầu cắt hốc
  khe co giãn, tấm đan khe cắt xiên song song, lớp phủ & lề bộ hành liền mạch qua trụ, khe co giãn 50mm +
  vữa khe co giãn chữ L xuống tới đỉnh dầm, bản quá độ, BTL và bố trí cọc khoan nhồi COC1 kèm QC 3D.
  Dùng khi anh yêu cầu dựng kết cấu phần trên/phần dưới cầu dầm T ngược xiên, sửa mố/dầm ngang/tấm đan khe/
  khe co giãn/vữa khe co giãn/bản quá độ/cọc hoặc nhân bản quy trình sang một dự án cầu mới.
---

# Kỹ Năng Dựng Mô Hình Cầu Xiên Dầm T Ngược (`Revit 2025 + pyRevit Agent`)

> **Phân loại chuyên môn:** **Bridge 3D BIM Modeling (Kết cấu phần trên & phần dưới cầu xiên dầm T ngược)**.
> *(Tách riêng với kỹ năng sơn ván khuôn & bóc/format bảng khối lượng trong `revit-bridge-qto-formwork`.)*

---

## 1. Nguyên tắc bất biến

1. **Tuyệt đối cấm `DirectShape`:** Mọi cấu kiện tạo mới đều là **Loadable Family** (`Metric Generic Model.rft`, tạo bằng `FreeFormElement` / `CreateBlendGeometry` / `BooleanOperationsUtils` từ bộ nhớ rồi `fdoc.LoadFamily(...)`).
2. **Đo thực tế trước khi dựng — không đoán dấu góc xiên:** Luôn chạy 1 script `--mode=dry_run` để đọc trực tiếp tọa độ gốc `O_bridge`, vector trục dọc `u_long`, trục ngang `u_perp`, hệ số xiên `k_skew` (có thể âm hoặc dương tùy hướng xiên cầu!), cao độ đỉnh dầm tại mố & trụ, và vị trí lỗ D42 thực trên dầm chủ.
3. **Không xóa phần tử cầu template cũ ở tọa độ xa:** Chỉ dựng ở tọa độ cầu đang làm; phần loại trừ khỏi bảng khối lượng do `revit-bridge-qto-formwork` xử lý bằng bộ lọc tọa độ.
4. **Không tự lưu `.rvt` hay đóng/mở Revit** ngoài phạm vi anh cho phép.

---

## 2. Hệ tọa độ cầu xiên chuẩn `(ds, t, z)`

- Đo từ instance `MO CAU - LBH` đầu tiên (Mố 1) và tập hợp dầm chủ `DV-DAMTNGUOC-*`:
  - `u_long`: đơn vị dọc cầu từ Mố 1 → Mố 2; `u_perp`: đơn vị ngang cầu; `yaw = atan2(u_long.y, u_long.x)`.
  - Luật đường xiên: `s(ds, t) = s_base + ds + k_skew * t`, với `cos_sk = cos(skew_angle)`.
  - Quy đổi kích thước vuông góc (`w_perp`) sang kích thước dọc trục dầm (`w_s`): `w_s = w_perp / cos_sk`.
  - Pháp tuyến mặt xiên trong hệ cục bộ `(s, t)`: `RIB_N = (1, -k_skew) / sqrt(1 + k_skew^2)`.

---

## 3. Quy trình dựng chuẩn theo từng nhóm cấu kiện

### Bước 1 — Hiệu chỉnh tham số mố `MO CAU - LBH`
Khi kiểm tra 2 mố đầu cầu, luôn sửa đủ 3 điểm:
1. **Lỗi lệch chiều rộng lề bộ hành 2 bên (nhân đôi `cos(skew)`):** Kiểm tra `B_LBH1`, `B_LBH_L`, `B_LBH_R` → đặt **`B_LBH1 = B_LBH_L = B_LBH_R`** theo kích thước dọc xiên chuẩn để 2 bên đối xứng hoàn toàn.
2. **Cao độ lề bộ hành mố:** Chỉnh **`H_LBH_L = H_LBH_R`** sao cho mặt lề bộ hành phần mố bằng đúng cao độ phần nhịp.
3. **Hạ đỉnh 4 tường cánh:** Chỉnh **`H1_CANH_L = H1_CANH_R`** hạ đỉnh tường cánh xuống đúng **cao độ đáy gờ lan can** để gác nguyên bộ gờ lan can + bó vỉa + gờ đỡ giống hệt phần nhịp (tuyệt đối không dùng tường cánh thay gờ lan can).

### Bước 2 — Dầm chủ & Dầm ngang (`DV_DamNgang_*`)
- **Dầm chủ `DV-DAMTNGUOC-*`:** Nếu vật liệu đang là `<By Category>`, gán về `BÊ TÔNG DẦM T NGƯỢC` trong Family trước khi dựng phần trên.
- **Dầm ngang đầu nhịp (tại mố & 2 đầu trụ) — BẮT BUỘC HÌNH CHỮ U LIỀN KHỐI:**
  - Mỗi khoang đầu nhịp gồm **2 sườn đứng** (`b_perp = 200 mm`, cách nhau lòng trong `500 mm` vuông góc → tổng `900 mm` vuông góc) nối liền bằng **bản đáy chữ U** (dày `~125 mm` tại tim khoang, ôm sát mặt trên cánh dưới & vát chân sườn dầm chủ).
  - Biên dạng sườn đứng ôm khít mặt cắt bầu trên – sườn – vát cánh dưới của đúng loại dầm (H750 hoặc H900 đo trực tiếp từ Family dầm chủ).
  - **Kỹ thuật tạo khối không lỗi Boolean:** Tạo 1 khối đặc suốt chiều dài `900 mm` (`s_full`) rồi **trừ (`Difference`)** 1 hộp khoang rỗng mở rộng vượt biên ngang & đỉnh (`s_cav`) → ra 1 Solid chữ U liền khối duy nhất, **không bao giờ gặp lỗi coplanar của `Boolean Union`**.
- **Dầm ngang giữa nhịp:** Dựng bám đúng tọa độ lỗ D42 dọc dầm và biên dạng sườn giữa nhịp.

### Bước 3 — Bản mặt cầu (`DV_BanMatCau_*`) & Lớp phủ (`DV_LopPhu_*`)
- **Cầu nhiều nhịp liên tục qua trụ (như 2 nhịp × 20 m):**
  - Đáy bản mặt cầu bám sát đỉnh dầm biến thiên theo thực tế (`SLOPE_MO` tại mố ↔ `SLOPE_TRU` tại trụ).
  - **Mặt trên bản mặt cầu, lớp phủ BTN, bó vỉa, gờ lan can giữ 1 độ dốc ngang phẳng đều (`SLOPE_MO`) xuyên suốt toàn cầu** → loại bỏ hoàn toàn vết lõm trên trụ và **không sinh đường phân chia / mạch nối** trên lớp phủ, bó vỉa, gờ lan can tại vị trí trụ.
- **Cắt hốc chờ khe co giãn trên Bản mặt cầu:**
  - Trong phạm vi lòng đường (giữa 2 bó vỉa), cắt lùi 2 đầu bản mặt cầu vào trong **`400 mm` vuông góc** (`TRIM_S = 0.400 / cos_sk`) bằng `Difference` (hoặc Void Extrusion hình chữ H) trùng khít mép lớp phủ BTN.
  - Ngoài phạm vi lòng đường (dưới bó vỉa & lề bộ hành 2 bên), giữ nguyên bản mặt cầu suốt chiều dài nhịp.
- **Lớp phủ BTN (`DV_LopPhu_*`):** Dày `70 mm`, dựng thành **1 Solid liền duy nhất** từ `TRIM_S` đến `L_TOT - TRIM_S` (0 đường nối qua trụ).

### Bước 4 — Tấm đan khe dầm (`DV_TamDanKhe_*`)
- Dựng thành **nhiều tấm rời** trong **1 Family duy nhất** (để bóc đúng ván khuôn 5 mặt/tấm).
- **Bắt buộc cắt 2 đầu mỗi tấm song song đúng góc xiên cầu** (`s_of(ds, t)`) — tuyệt đối không cắt vuông 90° gây hở tam giác sát dầm ngang.
- Khe hở với sườn dầm ngang `6 mm`, khe giữa 2 tấm `10 mm`, dày `30 mm`, mặt trên bám sát đáy bản mặt cầu, lọt khe giữa 2 cánh trên dầm chủ (`±4 mm` clearance mỗi bên).

### Bước 5 — Gờ lan can, Bó vỉa + Gờ đỡ, Lề bộ hành & Lan can thép (Nhịp + Mố)
- **Phần nhịp:** `DV_GoLanCan_*`, `DV_BoVia_GoDo_*`, `DV_VuaLBH_*`, `DV_GachLBH_*` dựng liền mạch 1 khối suốt từ Mố 1 → Mố 2 (0 mạch nối qua trụ).
- **Phần mố:** Dựng đầy đủ `DV_GoLanCan_Mo_*`, `DV_BoVia_GoDo_Mo_*`, `DV_TamDanLBH_Mo_*`, `DV_VuaLBH_Mo_*`, `DV_GachLBH_Mo_*` có mặt cắt và cao độ khớp 100% với phần nhịp, gác lên đỉnh tường cánh đã hạ.
- **Tấm đan lề bộ hành (`DV_TamDanLBH_*`):** Chia thành **các tấm rời** (3 dải ngang × nhiều nhịp dọc `~1.0 m`, khe `10 mm`) nằm chung trong 1 Family để lấy chuẩn diện tích ván khuôn đúc sẵn.
- **Lan can thép Adaptive:** Rải liên tục đều khoang từ Mố 1 → Mố 2 (không ngắt quãng trên trụ) + 4 đoạn trên tường cánh mố tại đúng cao độ đỉnh gờ lan can. Chú ý đảo thứ tự 2 điểm đặt `(p1, p2)` ở bên trái so với bên phải để tay vịn quay đúng hướng ra ngoài cầu.

### Bước 6 — Khe co giãn 50 mm & Vữa khe co giãn chữ L xuống tận đỉnh dầm
- **`DV_KheCoGian_*`:** Khe hở đúng **`50 mm` vuông góc** (`GAP_HALF_S = 0.025 / cos_sk`), 2 ray thép `60 × 70 mm` vuông góc bằng mặt đường hoàn thiện + gioăng cao su `44 × 35 mm` tụt mặt `10 mm`.
- **`DV_VuaKheCoGian_Nhip_*` (Chuẩn anh chốt):**
  - Chiều dày **xuống tận đỉnh dầm chủ** (đáy bám đúng biên dạng bậc thang đỉnh dầm & mặt trên tấm đan khe giống đáy bản mặt cầu).
  - Hình chữ L liền khối: phần sau ray thép lên bằng mặt đường hoàn thiện (`z_deck + 70 mm`), phần dưới ray thép đỡ sát đáy ray thép (`z_deck`).
  - Dựng bằng `Difference(full_block_to_road_top, oversized_rail_cut)` → 1 Solid chữ L liền khối mỗi đầu nhịp, **0 chồng lấn** với bản mặt cầu, khe co giãn, lớp phủ, bó vỉa và dầm chủ.
- **`DV_VuaKheCoGian_Mo_*`:** Dựng tương tự dạng chữ L liền khối từ đỉnh tường đỉnh mố lên đỡ cả đáy ray thép mố & khoang sau ray đến mép sau tường đỉnh.

### Bước 7 — Bản quá độ, Bê tông lót & Cọc khoan nhồi `COC1`
- **`DV_BQD_*` & `DV_BTLot_BQD_*`:** Dài `5.0 m` vuông góc, dày `350 mm`, dốc dọc `10%` (tụt `500 mm` ở đầu phía đường), đặt trên gờ đỡ BQD của mố; BTL dày `100 mm` rộng hơn mỗi phía `100 mm`, bắt đầu sau mép gờ đỡ mố.
- **`DV_BTL_Mo_*` & `DV_BTL_Tru_*`:** Dày `100 mm`, mở rộng `100 mm` vuông góc xung quanh chu vi đáy bệ mố/trụ.
- **Cọc khoan nhồi `COC1`:** Dùng trực tiếp Family `COC1` có sẵn trong dự án (hoặc copy từ dự án chuẩn), đặt lên `SketchPlane` nằm ngang tại đúng cao độ đáy bệ (`Z_bot`), set đủ 5 tham số (chú ý **dấu cách cuối tên tham số**!):
  - `"CHIỀU DÀI CỌC "` (`50.0 m`), `"ĐƯỜNG KÍNH "` (`1.5 m`), `"CHIỀU DÀY NGẠM BỆ "` (`0.15 m`), `"ĐẬP ĐẦU CỌC"` (`1.0 m`), `"ẨN ĐẦU CỌC"` (`1`).

---

## 4. Bẫy kỹ thuật pyRevit Agent & Revit 2025 (Tránh lặp lại)

| Bẫy đã gặp | Cách xử lý chuẩn |
| :--- | :--- |
| `fdoc.SaveAs(...)` bị chặn (`operation_blocked: save_as`) | Không lưu `.rfa` trong agent; gọi trực tiếp `fdoc.LoadFamily(tdoc, FamilyLoaderOptionsHandler(overwriteParameterValues=False))` rồi đổi `loaded_fam.Name` trong transaction dự án. |
| `r"C:\Users\..."` lỗi `\U` khi dùng `from __future__ import unicode_literals` | Bỏ tiền tố `r`, dùng đường dẫn hai gạch chéo `"C:\\Users\\..."`. |
| `Boolean Union` lỗi coplanar giữa 2 khối cùng mặt phẳng bên | Dùng `Difference` từ 1 khối bao lớn trừ hộp rỗng mở rộng vượt biên (`oversized_cut`), hoặc giữ các đoạn rời khi cùng thuộc 1 Family và lọc mặt nối nội bộ khi sơn. |
| BoundingBox của `COC1` vọt lên cao do reference line trong Family | Luôn nghiệm thu cao độ & thể tích cọc từ **Solid thực** (`~90.39 m³` cho D1500 L=50m), không dùng `get_BoundingBox()`. |

---

## 5. Checklist QC 3D bắt buộc trước khi bàn giao

- Chạy script `--mode=dry_run` kiểm tra `BooleanOperationsUtils.ExecuteBooleanOperation(s1, s2, Intersect)` = **`0.000000 m³`** cho mọi cặp tiếp giáp trọng yếu (`VuaNhip ↔ BanMatCau / KheCoGian / LopPhu / BoVia / Girders`, `VuaMo ↔ KheCoGian`, `LopPhu ↔ BanMatCau`, `BQD ↔ BTLotBQD`).
- Kiểm tra bảo toàn tổng thể tích khi cắt `BanMatCau` và tăng chiều dày `VuaKheCoGian_Nhip` (`ΔV_BMC + ΔV_VuaNhip == 0.00 m³`).
- Xác nhận cao độ thực của 4 đỉnh tường cánh, mặt lề bộ hành, lan can thép, đáy/đỉnh cọc `COC1` đều đúng tới `±1 mm`.
