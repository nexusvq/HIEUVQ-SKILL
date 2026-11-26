# Quyết Định Đã Chốt — Kết Cấu Phần Dưới (`HIEUVQ.KetCauPhanDuoi`)

> **Phạm vi:** Project `HIEUVQ.Tools` → module `HIEUVQ.KetCauPhanDuoi` (5 tab: Bệ+BTL, Thân trụ, Xà mũ, Mố, Cọc).
> **Trích xuất từ:** Mục 3 `AGENT.MD` (cập nhật tới 2026-11-10).
> **Tài liệu chi tiết trong repo code:** `HIEUVQ.KetCauPhanDuoi/SUBSTRUCTURE_RELIABILITY_HANDOFF.md`.

---

## 1. Tạo mới / Cập nhật & Tiền tố mã (chốt 2026-11-10)

- **4 tab điểm (Bệ+BTL / Thân trụ / Xà mũ / Mố):** Dùng tiền tố thủ công tùy chọn → mã hiệu lực `tiền tố:ElementKey` (để trống giữ mã legacy).
  - Chế độ **Cập nhật / bổ sung**: dùng cơ chế giữ ID hiện có.
  - Chế độ **Chỉ tạo mới**: gặp mã trùng phải dừng cả lượt.
  - Đổi sheet không tự đổi tiền tố hoặc suy ownership từ tên sheet/file, tọa độ hay Family; giữ mã nguồn khi sửa bảng để tránh ghép lặp; nhớ parameter theo mã hiệu lực trong vòng đời cửa sổ.
- **Tab Cọc:** Mỗi bệ **1 bộ owned duy nhất** (nhận diện bằng `host UniqueId` + khóa hàng/cột), không thêm tiền tố hay nhiều bộ chồng cùng bệ. Chế độ **Chỉ tạo mới** phải chặn ở cả Kiểm tra và service ghi khi bệ đã có cọc owned.

## 2. Family Adaptive trong KCPD (chốt 2026-10-21)

- Chỉ rải Family Adaptive **0 hoặc 1 Placement Point** (Adaptive0 dùng gốc/`LocationPoint`, Adaptive1 dùng đúng Placement Point).
- Family Adaptive từ **2 điểm trở lên** phải bị loại khỏi catalog và chặn ở đọc parameter, Kiểm tra, preview, Thực hiện (không áp giới hạn này sang `HIEUVQ.DatDamAdaptive`).
- Tab **Cọc** giữ workflow Family thường, không bổ sung rải Adaptive.

## 3. Parameter Cọc theo bệ & Mặt bằng cọc (chốt 2026-10-21 & 2026-10-23)

- Nếu parameter cùng tên có cả Instance và Type → **hiện cả hai**, giữ tên literal, phân biệt scope qua tooltip (không gộp giấu Type).
- **Bảng nhóm cọc (23/10):** Vùng 04 có `GIÁ TRỊ THEO BỆ` và `ÁNH XẠ PARAMETER`; khóa dữ liệu bằng `host UniqueId + Family + khóa dòng + binding` (không bằng STT/tên bệ).
  - `Ghi giá trị mới`: chỉ ghi parameter/nhóm khai báo.
  - `Giữ hiện có` (Keep): đọc và giữ từng cọc; nhóm có giá trị khác nhau hiện `Nhiều giá trị`. Cọc thêm/bật lại trong nhóm Keep chỉ nhận giá trị thống nhất của cọc owned cùng bệ; nhóm `Nhiều giá trị` phải khai báo Set rõ trước khi thêm mới.
  - Type khác giá trị sinh **Type riêng có marker ownership** (tái dùng khi khớp nguồn + bộ giá trị + trạng thái), không sửa Type gốc hay xóa Type người dùng.
- **WorkPlaneBased cập nhật tại chỗ:** Không suy `FamilyInstance.Host == null` là thiếu Level; đọc riêng `Host`/`HostFace`, đối chiếu trước–sau Commit, không rehost hay Delete/recreate.
- **Mặt bằng cọc:** Tất cả ký hiệu cọc vẽ cùng cỡ (sơ đồ chọn vị trí, không phải tiết diện tỷ lệ), không phóng to riêng khi `D` khác nhau; `D` thật vẫn dùng cho QC biên/va chạm và hiện ở tooltip.

## 4. Chính sách Cập nhật tại chỗ, Join/Cut/Pin & Ưu tiên bản vẽ (chốt 2026-10-23)

- **Cập nhật tại chỗ giữ ID/UniqueId trên cả 5 tab** để bảo toàn liên kết bản vẽ (thay chính sách giữ Cut/Join ngày 22/10).
- **Tự gỡ Join/Cut/Pin trên đúng batch output sở hữu:** Join/Cut/Pin không còn là lý do từ chối cập nhật. Tự gỡ native Join / instance-void / solid-solid cut chạm đúng batch output và bỏ ghim output/điểm Adaptive nội bộ; **không tự nối/cắt/ghim lại**; không đụng counterpart/view/chú thích/toàn project. Commit bước gỡ trước cập nhật nhưng chung 1 `TransactionGroup`/Undo.
- **Ưu tiên bản vẽ (cùng ngày 23/10):** Kiểm kê tag/dimension trên mọi view trước–sau cập nhật; nếu mất hoặc chưa xác minh được tham chiếu sau cập nhật → **vẫn cập nhật và liệt kê rõ loại, ID, view, lý do cần sửa trong Kết quả** (không rollback chỉ vì chú thích, không tự xóa/tạo lại tag/dim che lỗi).
- **Cọc dư (Surplus):** Khóa bền `host UniqueId + hàng/cột`; giảm/tắt vị trí chỉ xóa đúng surplus owned sau xác nhận theo bệ (tự gỡ Join/Cut/Pin trước xóa); cọc còn dùng giữ ID/UniqueId/Instance chưa khai báo.
- **Gỡ Join/Cut chủ động (tùy chọn):** Menu chuột phải KIỂM TRA vẫn giữ `GỠ JOIN KCPD` / `GỠ CUT KCPD` cho phạm vi sở hữu 5 tab.
- **Xác nhận trước Thực hiện:** Dùng bảng nền tối theo mẫu Mố đã duyệt (hiện khóa/role, xử lý, số tạo mới/thay cũ/giữ nguyên; không đưa tên thương hiệu vào tiêu đề/nội dung).
