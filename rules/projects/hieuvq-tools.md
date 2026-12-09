# Project Rules — HIEUVQ.Tools (NEXUS TOOL Revit Add-ins)

> **Phạm vi:** **Chỉ áp dụng khi làm việc trong dự án `HIEUVQ.Tools`** (`github.com/nexusvq/HIEUVQ.Tools`).
> **Kết hợp cùng:** `rules/global.md`, `rules/shared/revit-api.md`, `rules/shared/nexus-ui.md`, và `memory/projects/hieuvq-tools/`.

---

## 1. Bối cảnh kỹ thuật & Source chính

- **Source chính mặc định:** `D:\HIEUVQ.Tools\HIEUVQ.Tools` (nhánh chính `main`). Mọi cập nhật, sửa lỗi, build, triển khai và add-in mới làm trực tiếp tại đây; không dùng worktree/bản sao làm nguồn triển khai trừ khi anh chỉ định rõ.
- **Nền tảng cố định:** Autodesk Revit **2025**, `.NET 8` (`net8.0-windows`), C#, WPF, **x64**.
  - Tham chiếu: `C:\Program Files\Autodesk\Revit 2025\RevitAPI.dll` và `RevitAPIUI.dll` (`Private=false`).
  - Không tự đổi phiên bản Revit, TargetFramework, PlatformTarget, manifest hoặc đường dẫn DLL nếu chưa báo rõ lý do, tác động và cách hoàn tác.
- **Các project chính trong solution (`HIEUVQ.Tools.slnx`):**
  `HIEUVQ.KetCauPhanTren`, `HIEUVQ.KetCauPhanDuoi`, `HIEUVQ.BmcLopPhu`, `HIEUVQ.TaoDamNgang`, `HIEUVQ.TuongChan`, `HIEUVQ.RaiGoLanCan`, `HIEUVQ.RaiDamNgangSPT`, `HIEUVQ.RaiVanKhuonSPT`, `HIEUVQ.DatDamAdaptive`, `HIEUVQ.DimensionTools`, `HIEUVQ.CadCoordinates`, `HIEUVQ.BaoMatFamily`, `Shared`.
- **Thư mục bảo vệ tuyệt đối:** Không sửa, đổi tên, di chuyển hay xóa bất kỳ gì trong `D:\HIEUVQ.Tools\LUU TRU` hoặc mọi thư mục backup `LUU TRU`.
- **Bộ cài tạm cho máy khác (chốt 2026-12-03):** Mọi file cài tạm (MSI, hướng dẫn, script đóng gói tạm) xuất tập trung vào một thư mục riêng ngoài repo Git tại `D:\HIEUVQ.Tools\BO_CAI_TAM\` (file `.msi` để trong `D:\HIEUVQ.Tools\BO_CAI_TAM\MSI\`), **tuyệt đối không commit/push lên Git `HIEUVQ.Tools`**. Bộ cài chính thức cho toàn bộ add-ins sẽ tính riêng sau.

## 2. Quy ước bắt buộc đầu & cuối mỗi lượt làm việc

- **Trước khi plan/sửa/build/review:** Đọc `AGENT.MD` (hoặc bản quyết định tương ứng trong `memory/projects/hieuvq-tools/`), các mục mới nhất của `CHANGELOG.MD` và tài liệu acceptance liên quan trong `tools/*.md`.
- **Sau mỗi lần `git pull` thành công:** Đọc danh sách file thay đổi. Nếu add-in Revit có thay đổi source/UI/manifest thì build lại đúng project, kiểm tra manifest trỏ đúng output và báo rõ trạng thái nạp; nếu chỉ đổi tài liệu thì báo rõ không có DLL cần build.
- **Bản chính thức mặc định:** Mọi add-in/tính năng phát triển cùng anh là bản chính thức (lưu source chính, build đúng DLL manifest, cập nhật `CHANGELOG.MD`, sẵn sàng commit `main` khi đạt kiểm chứng) — chỉ giữ ở nhánh/tạm khi anh nói rõ là thử nghiệm/bản nháp.
- **Phạm vi sửa theo yêu cầu:** Khi chỉ yêu cầu cập nhật UI/nội dung/asset, không tự đổi kiến trúc, nghiệp vụ Revit, TargetFramework, package hay manifest. Không sửa file đang ổn ngoài nhiệm vụ.

## 3. Quy ước đặc thù của các module chính

- **Bảo Mật Family (`HIEUVQ.BaoMatFamily`):** Xử lý mọi loadable Family editable ở mọi category (không giới hạn Generic Model/Adaptive). Chỉ thay Family khi mọi `FamilyInstance` đạt snapshot/geometry QA; lỗi phải rollback toàn bộ. System Family ghi rõ "không áp dụng". Template thiếu `FamilyType` thì tạo 1 type cố định hoặc fail-closed. Bảng danh sách luôn có cuộn ngang, không cắt chữ theo chiều cao.
- **Thông báo lỗi Kết Cấu Phần Trên (`HIEUVQ.KetCauPhanTren`):** Giữ nguyên nội dung lỗi kỹ thuật, nối thêm ` ----> Hướng giải quyết cụ thể` trong report/popup/status. Không biến lỗi thành cảnh báo hoặc gợi ý xóa output/nới dung sai mặc định.
- **Chi tiết quyết định đã chốt theo từng module:** Xem đúng file tại `~/.hieuvq-skill/memory/projects/hieuvq-tools/`:
  - Phần trên (BMC, LTN, Đầu bản KCG, Lớp phủ, BTKCG, Cut/Join, Mở lại khai báo): `decisions-kcpt.md`
  - Phần dưới (Adaptive 0–1, Cọc theo bệ, Cut/Join/Pin, Tiền tố mã, Ưu tiên bản vẽ): `decisions-kcpd.md`
  - BMC / Lớp Phủ cũ (`HIEUVQ.BmcLopPhu`): `decisions-bmc-legacy.md`
  - Nhận diện & UI Canvas: `decisions-ui-brand.md`
  - Bẫy hình học & API đã gặp: `geometry-lessons.md`

## 4. Skills đi kèm cho dự án này

- Build / kiểm manifest / bàn giao: `revit-addin-delivery`
- Review Revit & lệnh `"test tự động"` qua 765T Flow: `revit-flow-auto-test`
- Chuẩn hóa UI sang Canvas KCPD: `nexus-ui-canvas-migration`
- Review commit / collaborator: `git-commit-review`
