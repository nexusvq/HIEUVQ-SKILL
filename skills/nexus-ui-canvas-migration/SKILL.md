---
name: nexus-ui-canvas-migration
description: >-
  Quy trình 6 bước chuẩn hóa hoặc tạo mới giao diện add-in NEXUS TOOL theo chuẩn Canvas KCPD (commit 3653d20)
  kèm checklist 12 điểm kiểm tra viền, popup, DPI thật và bảo toàn 100% nghiệp vụ.
  Dùng khi tạo UI mới, chuyển UI add-in sang Canvas hoặc review lỗi giao diện WPF trong HIEUVQ.Tools.
---

# Quy Trình Chuyển / Tạo Giao Diện Chuẩn Canvas NEXUS TOOL

> **Chuẩn áp dụng:** Mốc KCPD commit `3653d20` (`rules/shared/nexus-ui.md` và `NEXUS_UI_QUY_TAC_CHUNG.md`).
> Chuyển giao diện **chỉ đổi presentation**, tuyệt đối không thay đổi nghiệp vụ, geometry, QA, ownership, Undo hoặc tạo dependency runtime vào DLL KCPD.

---

## Bước A — Khóa phạm vi & Inventory trước khi sửa

1. Đọc quy tắc mới nhất (`rules/shared/nexus-ui.md`, `NEXUS_UI_QUY_TAC_CHUNG.md`, mục mới nhất `CHANGELOG.MD`, và các file hợp đồng `tools/*Acceptance.md` của add-in đích).
2. Xác nhận source chính, project, branch, manifest/DLL đang cài và ghi nhận các dirty files không liên quan để giữ nguyên.
3. Đọc **source thật hiện hành** của add-in đích (không suy chức năng từ mockup/HTML/zip cũ). Liệt kê đầy đủ mọi tab, role, dialog, context menu, kể cả control lazy/ẩn/disabled/busy.
4. Ghi lại cho từng phần tử: tên control, `Binding`/`Mode`/`UpdateSourceTrigger`, command/event/handler, nguồn dữ liệu thật, điều kiện khóa/validation và target scope.

## Bước B — Mapping Cũ → Canvas & Hỏi đúng chỗ

Lập bảng mapping đầy đủ cho từng tab/nhóm control:

| Control/nhóm cũ | Nguồn / binding / event | Vị trí Canvas | State & behavior phải giữ | Ca test nghiệm thu |
| :--- | :--- | :--- | :--- | :--- |
| Từ source thật | Không bịa dữ liệu mẫu | Card/bảng/preview | Ẩn/khóa/kế thừa/động | Trống/dài/đổi tab/Esc/QA |

- Giữ nguyên 36 token palette, font, kích thước DIP và Lucide icons của `CanvasPresentation.cs` / `CanvasResources.xaml` / `CanvasIcons.xaml`.
- Bố cục bám theo nghiệp vụ của add-in đích (không ép role Mố/Cọc sang công cụ khác).
- Hỏi anh trước khi thay đổi bố cục có ảnh hưởng workflow, ẩn/chuyển control quan trọng hoặc mở rộng background lớn. Không hỏi lại các chuẩn đã chốt (auto-fit màn hình, header-footer cố định).

## Bước C — Triển khai Presentation & Bảo toàn State

- Áp dụng style đúng cấp `Window` / `UserControl` / `Dialog`; **không** lan implicit style hoặc `SystemParameters` ra toàn Revit.
- Dùng `CanvasControlFrame`, `CanvasPopupHost`, `CanvasDropDown` cho viền/popup sạch 4 cạnh 4 góc.
- Giữ nguyên tên control, handler và hợp đồng dữ liệu; không xóa code nghiệp vụ đang ổn để viết lại.
- Đảm bảo đổi theme/metadata không làm mất QA invalidation, không quét model hay rebuild mesh theo từng phím; giữ modeless 1 instance, `ExternalEvent`, debounce và cleanup khi đóng.

## Bước D — Kiểm tĩnh & Fixture toàn diện

- So inventory trước–sau: không mất control/binding/event/menu/state; XAML parse sạch.
- Đối chiếu đúng 36 token màu và thông số DIP (`19/25/13/12/11`, input `33`, nút `34`, hàng `43`, header `36`, gap `8`).
- Render toàn trang ở khung thấp & DPI thật (100%/125%/150%) trên **mọi tab/role/dialog** (không chỉ tab đầu).
- Kiểm tra `LayoutSlot`, `LayoutClip`, ancestor clip và 4 cạnh/4 góc của control lẫn `PopupRoot/HWND` (tránh lỗi mất 1px đáy ở 125% DPI như bài học Mố). Không đặt `AppContext` switch toàn Revit để chữa UI.

## Bước E — Build & Nghiệm thu trong Revit

- Thực hiện theo skill `revit-addin-delivery` và `revit-flow-auto-test`.
- Ghi rõ bằng chứng fixture vs native Revit; không gọi ảnh fixture là ảnh native Revit.

## Bước F — Checklist 12 điểm bắt buộc trước khi bàn giao

- [ ] Header wordmark `Nexus tool.`, tên công cụ, tab tính năng, theme; title bar native nền sáng giữ nguyên; Ribbon/`Window.Icon` đúng asset duyệt.
- [ ] Pill navigation, bước workflow và footer cố định đúng target; không tự thêm/bỏ handler.
- [ ] Đủ `Theo Revit` / `Sáng` / `Tối` ở mọi state (hover/selected/focus/edit/disabled/read-only/busy), không mất chữ.
- [ ] Font `19/25/13/12/11`, input `33`, nút `34`, hàng `43`, header `36`, gap `8 DIP`, căn giữa/trái đúng chuẩn.
- [ ] Mọi TextBox, ComboBox, Button, tooltip, context menu, dialog đủ 4 cạnh/4 góc ở khung thấp & DPI thật.
- [ ] ComboBox mở xuống, arrow rõ, cuộn đủ danh sách; không dính sát control kề bên.
- [ ] Catalog dài có cuộn ngang, cột Data type không bị che; checkbox `15×15` vuông, `Yes/No` chuẩn, tên `_` literal.
- [ ] Report wrap đầy đủ (không ellipsis), hàng auto ≥ 43, đếm QA thật; scrollbar dày `11` không đè viền/footer.
- [ ] Làm mới không Reset; dữ liệu/selection/parameter/scroll/camera giữ nguyên khi chuyển tab/phạm vi.
- [ ] Preview 2D/3D giữ đúng nguồn thật, transform, hit-test, FIT/TOP/zoom/orbit.
- [ ] Đã kiểm đủ mọi feature/role/dialog, control ẩn/lazy và dữ liệu trống/dài.
- [ ] Đã ghi rõ commit/DLL/dependencies/license, phân biệt fixture vs native trong `CHANGELOG.MD`.
