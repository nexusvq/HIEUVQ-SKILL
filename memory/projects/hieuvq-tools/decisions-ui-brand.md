# Quyết Định Nhận Diện & UI Canvas — NEXUS TOOL (`HIEUVQ.Tools`)

> **Phạm vi:** Project `HIEUVQ.Tools` (áp dụng toàn bộ add-in khi làm UI/brand).
> **Rule ngắn gọn đi kèm:** `rules/shared/nexus-ui.md` · **Skill triển khai:** `skills/nexus-ui-canvas-migration/SKILL.md`.

---

## 1. Các mốc chốt lịch sử quan trọng

- **2026-10-13 — Asset Ribbon & Window Icon:** Chốt bộ PNG chính thức tại `BrandAssets/Ribbon/Approved-2026-10-13` và `BrandAssets/Window/Approved-2026-10-13` (cầu tháp cổng).
  - Ánh xạ cố định (không tráo): ảnh `08` → `HIEUVQ.BmcLopPhu`; ảnh `10` → nút Bản Mặt Cầu trong `HIEUVQ.KetCauPhanTren`; ảnh `07` → nhóm Rải Tấm Ván Khuôn & 2 cửa sổ Dầm SPT/Dầm I.
- **2026-10-24 — Chốt chuẩn Canvas chung toàn bộ add-in:** Anh nghiệm thu UI KCPD tại mốc commit `3653d20` và chọn làm chuẩn duy nhất cho mọi add-in hiện tại/tương lai (thay hoàn toàn chuẩn màu BaoMat/Executive cũ, font 11/input 28/hàng 36 và tab gạch chân cũ).
  - Header dùng wordmark `Nexus tool.` (`PrimaryTextBrush` + dấu chấm `CanvasFocusBrush`) + tên công cụ (`SecondaryTextBrush`) + tab tính năng + cụm theme. Không ép màu thương hiệu cũ `#55C8B2` vào shell mới.
  - Ngoại lệ Preview 3D Mố: HelixToolkit DirectX 11 có WPF dự phòng; khối màu sage/nền/lưới chỉ dùng cho preview (không ghi vật liệu vào model), chọn role dùng outline.
- **2026-10-26 — Nghiệm thu UI Kết Cấu Phần Trên (`HIEUVQ.KetCauPhanTren`):** Anh xác nhận giao diện sau commit `8e1681a` chuẩn và làm nền phát triển tiếp cho mọi tính năng Phần trên (tab cùng hàng trên cùng, footer Đóng–Kiểm tra–Thực hiện theo KCPD, 2 bước workflow, cuộn chung khai báo BMC/LP). Mapping lưu ở `docs/KCPT-Canvas-Implementation.md`.
- **2026-10-27 — Thanh tiêu đề native & nút Theme:** Anh nhắc lại: thanh tiêu đề native (`NEXUS TOOL` + icon cầu tháp cổng) giữ **nền trắng/sáng, chữ tối, icon nguyên màu** như KCPD/KCPT, không đổi theo theme Canvas. Cụm `Theo Revit` / `Sáng` / `Tối` bắt buộc đủ icon `Monitor` / `Sun` / `Moon` `15×15 DIP`, nét `1.7`, gap `7`.
- **2026-10-28 — Card Tóm tắt KCPT:** Card 4 cột, nhãn `11` / giá trị `12` căn trái, divider dọc, tên Family literal + wrap, chiều cao co giãn theo nội dung (không khóa 104 DIP cũ). LTN hiện đúng mode & vai trò A/B; BTKCG hiện đủ số khe/khấc Enabled.
- **Các add-in đã nâng cấp Canvas gần đây (xem `git log`):** `HIEUVQ.KetCauPhanDuoi`, `HIEUVQ.KetCauPhanTren` (Option A1), `HIEUVQ.RaiGoLanCan`.
