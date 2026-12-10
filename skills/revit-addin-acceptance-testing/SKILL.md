---
name: revit-addin-acceptance-testing
description: >-
  Nguyên lý và quy trình kiểm thử, nghiệm thu tự động đa tầng (Offline 360°/Unit + Render UI DPI thật +
  Staging DLL cô lập + Live Revit đa dự án phủ 100% tùy chọn popup, xóa sạch dữ liệu cũ, tự truy sửa triệt để lỗi hệ thống +
  Đối chứng hình học 3D, bảo toàn ID/Tag/DIM & Xuất báo cáo PDF trực quan bằng ảnh cửa sổ Add-in sống trong Revit kèm khoanh đánh số ①..⑥ theo tọa độ control thật, tự kiểm 0 chồng lấn nhãn và soi mắt từng trang)
  áp dụng tổng quát cho mọi add-in Revit 2025 (.NET 8, WPF, x64). Dùng khi cần kiểm thử toàn diện,
  nghiệm thu tính năng mới, chạy ma trận phủ 100% tùy chọn popup trên đa mô hình, kiểm tra hồi quy
  hoặc xuất báo cáo nghiệm thu PDF/Markdown trực quan kèm hình ảnh giao diện thật.
---

# Nguyên Lý & Quy Trình Kiểm Thử Nghiệm Thu Tự Động Revit Add-in (Tổng Quát)

> **Phạm vi áp dụng:** Mọi add-in Revit 2025 (.NET 8, WPF, x64) trong hệ sinh thái `NEXUS TOOL` / `HIEUVQ.Tools` (độc lập nghiệp vụ từng add-in và độc lập công cụ chạy: `Offline Verify`, `pyRevit Agent`, `MCP 765T Flow`, `WPF RenderTargetBitmap`).
> **Phối hợp với các skill khác:**
> - Skill này định nghĩa **nguyên lý, kiến trúc kịch bản, tiêu chí bằng chứng và kỷ luật hiện trường sạch**.
> - Khi thao tác trực tiếp qua MCP `765T Flow`, kết hợp thêm `revit-flow-auto-test`.
> - Khi chốt bản và nạp DLL canonical / cập nhật `CHANGELOG.MD`, kết hợp thêm `revit-addin-delivery`.

---

## 1. Năm Nguyên Lý Bất Biến

1. **Kiểm chứng theo Kim tự tháp 3 tầng (không nhảy cóc, không đánh tráo tầng):**
   - **Tầng 1 — Offline Logic & Phổ tham số (`0` phụ thuộc Revit runtime):** kiểm chứng toán hình học, góc/hướng 360°, bất biến thứ tự chọn (pick order), biên dạng/khe, JSON/Codec lưu khai báo, phát hiện biến động (`Drift`), phân tách phạm vi cập nhật và luật đối chiếu xóa.
   - **Tầng 2 — Offline UI & DPI thật (`RenderTargetBitmap`):** render cửa sổ WPF thật ở đúng kích thước & DPI làm việc (mặc định `1400 × 740 DIP @ 125% DPI`), kiểm cả **Sáng / Tối (`Light` / `Dark`)** và **tự mở ảnh PNG soi bằng mắt** để phát hiện cắt chữ, chồng nhãn, lệch layout, độ sắc nét bản vẽ 2D.
   - **Tầng 3 — Live Runtime trên đa dự án thật trong Revit 2025:** chạy DLL thật trên nhiều model khác nhau về loại kết cấu, góc xéo, độ dốc, độ vồng, số phần tử — đọc trực tiếp `Solid`, thể tích, va chạm Boolean 3D (`Hard Clash`), `ElementId`/`UniqueId`, `Tag`/`DIM`, `ExtensibleStorage` và `Undo` nguyên tử. **Tuyệt đối không** tuyên bố "chạy ổn trong Revit" khi mới vượt qua Tầng 1–2.

2. **Cô lập tuyệt đối môi trường làm việc (Zero-Collateral Isolation):**
   - Trước mọi thao tác live, **bắt buộc quét danh sách tiến trình & tài liệu đang mở (read-only)** để tách rõ **tab/instance làm việc của anh** (tuyệt đối không chạm) với **tab/instance test trống**.
   - Gắn **chốt chặn an toàn (Safety Abort Guard)** ở đầu mọi script live để tự hủy ngay nếu phát hiện tài liệu đang làm việc của anh trong instance mục tiêu.
   - Khi Revit đang mở: **build DLL sang thư mục Staging tách biệt** (nạp qua `AssemblyLoadContext` riêng), **không bao giờ ghi đè DLL canonical đang bị khóa**, **không tự đóng/kill Revit ngoài phạm vi cho phép**, và **không bao giờ lưu/ghi đè file `.rvt` dự án gốc**.

3. **Ma trận phủ 100% tùy chọn Popup — Cấm test lặp 1 cấu hình, cấm vá theo 1 model:**
   - **Tư duy lỗi hệ thống:** Khi anh chỉ ra 1 lỗi trên 1 model cụ thể với 1 bộ thông số cụ thể, **luôn mặc định mọi dự án khác và dự án tương lai đều có thể gặp cùng gốc lỗi đó**. Phải truy gốc toán học/hình học/API để sửa triệt để toàn hệ thống — **tuyệt đối cấm vá cục bộ cho riêng 1 model** hay chỉ chạy lặp lại 1 cấu hình mặc định.
   - **Phủ 100% mọi tùy chọn trong popup UI (chạy thật, không giả định):** Liệt kê toàn bộ dropdown, checkbox, chế độ đo, mốc tham chiếu, kiểu mặt cắt, kiểu bám thành/đáy/đỉnh, biên ngoài, chế độ gom, dung sai (gồm cả nhập tay dấu phẩy `,` kiểu Việt Nam), mẫu tên tùy chỉnh và các tổ hợp chéo hợp lệ đúng bản chất từng họ kết cấu — duyệt sống xuyên suốt **toàn bộ bộ dự án mẫu** (thẳng, xéo dương/âm, vồng, dốc dọc/ngang, 1 nhịp và đa nhịp).
   - **Vòng lặp chủ động Tự phát hiện → Sửa gốc → Kiểm chứng lại (Proactive Fix-and-Reverify):** Trong lúc chạy ma trận sống, hễ phát hiện bất kỳ `Error`, `Warning`, va chạm `Hard Clash`, sai khác Preview vs Thực tế, lỗi gom Family, lỗi rollback xóa Family cũ hoặc điểm nghẽn hiệu năng → **tự chủ chẩn đoán gốc, sửa triệt để trong source, rebuild Staging DLL và chạy hồi quy lại toàn bộ các model bị ảnh hưởng** trước khi báo cáo (không để tồn lỗi chờ anh soi mới sửa). Khi tối ưu hiệu năng, **cấm dùng bước sàng lọc xấp xỉ/thoát sớm làm tụt độ chính xác hình học**; chỉ dùng tối ưu chính xác 100% (như cache lát cắt tĩnh bất biến).
   - Luôn phủ đủ **2 mặt**:
     - *Ca chuẩn & Đa cấu hình (Happy Path + Exhaustive Popup Matrix):* tạo mới sạch, cập nhật tại chỗ đa lượt đổi cấu hình, mọi biến thể popup hợp lệ, đa nhịp, quy mô lớn.
     - *Ca biên & Bảo vệ dữ liệu (Negative / Guard Cases):* chọn thiếu/lỗi 1 phần tử trong nhóm đang bật, hủy xác nhận, trùng tên/đổi tên sang phạm vi của bộ khai báo khác, phần tử bị ẩn trong View, xóa thủ công phần tử kết quả, dịch chuyển/xoay phần tử phụ thuộc, xóa dây chuyền ngoài phạm vi xác nhận (`Tag`/`DIM`), nhấn `Esc`, và `Undo` 1 bước.

4. **Kỷ luật HIỆN TRƯỜNG SẠCH & TRẠNG THÁI BÀN GIAO RÕ RÀNG (Clean-State Handoff — BẮT BUỘC):**
   - Mọi ca thử nghiệm gây biến dạng, cố tình tạo lỗi, tắt bớt phần tử, dịch chuyển đối tượng chủ hoặc đặt thông số cực đoan phải tuân thủ nghiêm ngặt:
     1. **Chụp ảnh & thu readback tại thời điểm chạy ca test đó để đưa vào báo cáo**, sau đó **`RollBack()`** (nếu chạy trong `TransactionGroup`) hoặc **dọn sạch** khỏi model.
     2. **Mặc định sau vòng test:** dựng/khôi phục lại trạng thái **CHUẨN ĐẸP NHẤT** (đủ 100% phần tử liên tiếp, đúng thông số chuẩn mặc định, `0` ô bị tắt thử nghiệm, `0` rác Family/DataStorage test) trên tất cả các model đang mở trong tab test để anh mở Revit lên là thấy kết quả chuẩn.
     3. **Chế độ bàn giao đa kịch bản (khi anh yêu cầu mỗi dự án 1 khai báo khác nhau):** giữ mỗi tab đang mở ở đúng 1 cấu hình hợp lệ khác nhau đã vượt qua `0E/0W` (ghi sạch sau khi xóa trắng dữ liệu cũ), và **BẮT BUỘC liệt kê bảng trạng thái thực tế của từng tab ngay trong báo cáo** (tên cầu, cấu hình đang giữ, số viên, số Family, thể tích, va chạm) để anh soi trực tiếp không nhầm lẫn.
     4. **Không tự lưu file `.rvt` gốc** trừ khi anh yêu cầu rõ `(save)` trên bộ file bản sao test. Khi anh yêu cầu lưu toàn bộ file bản sao rồi đóng Revit: lưu ý `pyrevit agent --mode=query` mở sẵn `TransactionGroup` nên Revit chặn `doc.Save()`; hãy lưu từng `documentKey` qua MCP `765T Flow` (`file_save_document`), xác nhận `SAVE_SUCCEEDED`, `modified = false` và kiểm tra timestamp mới trên đĩa rồi mới đóng Revit bằng `CloseMainWindow()`.

5. **Bằng chứng 2 lớp song song (Quantitative Readback + Visual Add-in Proof — CẤM báo cáo chỉ toàn chữ/bảng):**
   - Mọi kết luận ĐẠT đều phải đi kèm đủ 2 lớp:
     - **Số liệu readback thật từ Revit API:** số phần tử (tạo mới / giữ nguyên `ElementId` tại chỗ / thay thế / xóa theo yêu cầu), tổng thể tích (`m³`), số Family, thể tích giao cắt Boolean 3D (`cm³`, mục tiêu `0.00 cm³`), trạng thái bảo toàn `Tag`/`DIM`/`UniqueId`, trạng thái `SyncState`, kích thước & `SHA-256` của DLL đã kiểm.
     - **Hình ảnh giao diện Add-in sống trong Revit (BẮT BUỘC cho báo cáo PDF nghiệm thu):** **cấm xuất báo cáo chỉ toàn chữ, bảng số liệu hoặc sơ đồ SVG thay thế giao diện thật.** Phải chụp trực tiếp cửa sổ Add-in thật (`MainWindow` / popup) ngay trong Revit 2025 ở DPI làm việc (`125% DPI`, cả `Light` và `Dark`) trên dữ liệu Solid thật của **từng dự án**, trích xuất **tọa độ bounding-box thật của từng control WPF** (`TransformToAncestor`, cắt giới hạn theo khung `ScrollViewer`/dock), phủ **khung khoanh đánh số `①..⑥`** trỏ chính xác vào từng ô khai báo (tự kiểm **`0` chồng lấn nhãn**), kèm bảng thao tác tương ứng từng số. Khi có ảnh lỗi anh gửi, **bắt buộc ghép ảnh Trước (ảnh gốc anh chụp) cạnh ảnh Sau (ảnh Add-in sống trên đúng model & cấu hình)** để đối chứng trực diện.

---

## 2. Quy Trình Kiểm Thử Nghiệm Thu Chuẩn (6 Giai Đoạn)

```mermaid
flowchart LR
    G0["G0. Khóa phạm vi\n& Cô lập instance"] --> G1["G1. Offline Logic\n+ Render UI DPI thật"]
    G1 --> G2["G2. Probe Revit API\n(read-only / rollback)"]
    G2 --> G3["G3. Live Test đa model\n(Staging DLL cô lập)"]
    G3 --> G4["G4. Chụp bằng chứng\n& Khôi phục chuẩn 100%"]
    G4 --> G5["G5. Báo cáo trực quan\n& Phân tách nạp DLL"]
```

### Giai đoạn 0 — Khóa phạm vi & Đảm bảo an toàn môi trường
1. Liệt kê tất cả phiên Revit đang chạy (`PID` / `instanceId` / danh sách `Document` đang mở) ở chế độ **chỉ đọc**.
2. Đánh dấu rõ **tab làm việc của anh (CẤM CHẠM)** và **tab test trống**; gắn chốt chặn cứng vào script test.
3. Chốt **bộ tiêu chí ĐẠT định lượng** theo đúng tính năng đang nghiệm thu (hình học, va chạm, bảo toàn ID/Tag/DIM, phạm vi cập nhật, hiệu năng, UI DPI).

### Giai đoạn 1 — Kiểm thử Offline (Logic + Phổ tham số + UI DPI thật)
1. Bổ sung unit test cho mọi nhánh nghiệp vụ mới/sửa (gồm cả nhánh lỗi, nhánh biên, codec lưu trữ, phát hiện biến động, luật cô lập phạm vi).
2. Render cửa sổ WPF thật ở `1400 × 740 DIP @ 125% DPI` (hoặc độ phân giải mục tiêu), cả `Light` và `Dark`, cho tất cả tab/màn hình mới sửa.
3. **Tự mở file PNG kiểm tra bằng mắt** (kiểm cắt chữ, chồng chữ, viền/nét CAD, tương phản Dark/Light, thanh cuộn, nút Footer) — nếu thấy lỗi hiển thị thì sửa ngay trước khi chạy Live Revit.

### Giai đoạn 2 — Probe hành vi Revit API thật (trước khi giả định)
- Khi đụng các API nhạy cảm hoặc đặc thù theo phiên bản Revit (`ChangeTypeId` trên Adaptive/FamilyInstance, `LoadFamily` overwrite, `GetDependentElements`, `Document.Delete` trả về internal sub-elements hay cascade delete `Tag`/`Dimension`, `ExtensibleStorage` `AccessLevel`, `View` visibility, `Join/Cut`):
  - Chạy **1 probe nhanh tự `RollBack()`** ngay trên model test thật để ghi nhận chính xác tập phần tử, ngoại lệ và hành vi thực tế của Revit 2025, không suy đoán theo tài liệu.

### Giai đoạn 3 — Nghiệm thu LIVE trên đa dự án thật (Staging DLL — Phủ 100% tùy chọn Popup)
1. Build DLL sang thư mục Staging riêng (tránh chạm DLL canonical nếu Revit đang mở) và nạp qua `AssemblyLoadContext` cô lập.
2. **Xóa sạch dữ liệu cũ trong RAM trước khi chạy mới (Wipe-Before-Fresh-Run):** trên bộ file bản sao test (`*_DN.rvt`...), dọn sạch 100% `FamilyInstance`, `Family` cũ do add-in tạo và `DataStorage` khai báo cũ trong RAM trước khi chạy vòng test mới để bảo đảm kết quả phản ánh đúng 100% bản code hiện tại (không bị che bởi dữ liệu tồn dư cũ).
3. **Tự kiểm chứng đầu vào của chính script test trước khi kết luận:**
   - Khi script tự lọc đối tượng đầu vào (dầm, trụ, tuyến, sàn...), luôn sắp xếp đúng thứ tự hình học và in ra kiểm tra khoảng cách/số lượng thực tế (ví dụ không cắt `list[:N]` chưa sort làm nhảy cóc đối tượng gây sai lệch giả).
4. Chạy đủ **6 nhóm bài kiểm thử bắt buộc** xuyên suốt toàn bộ danh sách dự án mẫu (thẳng, xéo dương/âm, dốc dọc/ngang, vồng, nhiều đơn nguyên, nhiều nhịp, nhiều họ kết cấu):
   - **Nhóm A — Ma trận QA phủ 100% tùy chọn Popup (chạy thật):** quét toàn bộ các biến thể hình học/cấu hình popup hợp lệ trên từng dự án (bề dày, mặt cắt dọc, kiểu đỉnh/đáy/thành, cắt gọt `Trim ON/OFF`, biên ngoài, mốc đo, độ xiên/vuông góc `⊥ 90°`, quét `4 chế độ gom × 6 dung sai`) — ghi nhận đầy đủ số phần tử, thể tích, số Family, thể tích giao cắt Boolean 3D (`cm³`), `Error`, `Warning`, thời gian chạy.
   - **Nhóm B — Dựng mới & Cập nhật đa lượt sống (`Create / Update` nối tiếp):** trên mỗi dự án chạy `2–4` lượt ghi thật đổi cấu hình (đổi mặt cắt, đổi chế độ gom, đổi dung sai, đổi mẫu tên, thêm/bớt phần tử, dựng đa nhịp `N1 + N2`) → đo thật `ElementId`/`UniqueId` giữ nguyên tại chỗ (`100%`), `0` tên `_TMP`/hậu tố trùng, `0` Family thừa mồ côi, `0` rollback crash do sub-element nội bộ Revit 2025 (như `OST_PreviewLegendComponents -2000576`), và `Hard Clash = 0.00 cm³`.
   - **Nhóm C — Khai báo cũ, Highlight theo View & Reload (Tab 4):** kiểm lưu `DataStorage` nguyên tử trong cùng `TransactionGroup`, ẩn 1–2 phần tử khỏi `ActiveView` rồi xác nhận chỉ làm sáng đúng các phần tử còn hiển thị, nạp lại khai báo xác nhận `SyncState = Synced` và khôi phục đủ 100% thông số mới (kể cả tương thích ngược file cũ).
   - **Nhóm D — Phát hiện biến động (Drift) & Bảo vệ dữ liệu (`Tag`/`DIM`):**
     - Xóa thủ công 1 phần tử → phát hiện `PartialMissing`.
     - Dịch chuyển/xoay 1 phần tử phụ thuộc (trong `TransactionGroup` rồi `RollBack`) → phát hiện `DependencyChanged`.
     - Gắn `Tag` (`IndependentTag`) + `DIM` thật lên phần tử kết quả trên View rồi thử cập nhật đổi hình học/gom/tên và thử các ca lỗi/hủy/xóa dây chuyền/trùng tên bộ khác → xác nhận **bảo toàn 100% `ElementId`, `Tag`, `DIM`, bộ khác nguyên vẹn và `RollBack` sạch**.
   - **Nhóm E — Vòng lặp Tự sửa gốc & Hồi quy lại (Fix-and-Reverify):** nếu bất kỳ biến thể nào ở Nhóm A–D phát sinh `Error`/`Warning`/va chạm/lệch gom → truy gốc sửa phổ quát, rebuild Staging DLL mới (`r2`, `r3`...) và chạy lại xác minh toàn bộ các model bị ảnh hưởng + kiểm tra không gây hồi quy các model đã đạt trước đó.
   - **Nhóm F — Hoàn tác (`Undo`) nguyên tử:** xác minh 1 bước `Undo` hoàn tác gọn cả hình học, Family lẫn `DataStorage`.

### Giai đoạn 4 — Chụp bằng chứng & Khôi phục hiện trường CHUẨN (BẮT BUỘC)
1. Chụp ảnh đối chứng cho các ca đặc biệt (ca biến thể, ca có Tag/DIM, ca cô lập 2 bộ, giao diện khi chặn lỗi) ngay lúc chạy test để đưa vào báo cáo.
2. **Dọn sạch toàn bộ dữ liệu test tạm** (Family/Instance/DataStorage mang tiền tố test) trên tất cả các model đang mở ở tab test.
3. **Chạy lại cấu hình CHUẨN ĐẸP NHẤT** (đủ 100% phần tử chuẩn, thông số chuẩn mặc định, `0` ô bị tắt thử nghiệm) trên từng model đang mở trong tab test, xác minh lại số lượng & kích thước bao hợp lý, và chụp ảnh trạng thái chuẩn nếu cần.
4. **Không lưu file `.rvt`** (giữ nguyên file gốc trên đĩa).

### Giai đoạn 5 — Báo cáo Nghiệm thu Trực quan bằng Ảnh Add-in Sống (PDF / Markdown) & Chuyển giao Build chính thức
1. **Khi nghiệm thu đa dự án / ma trận popup đầy đủ — Xuất 1 file PDF trực quan hoàn chỉnh (CẤM chỉ dùng chữ/bảng/SVG thay thế giao diện thật):**
   - **Trang 1 (Cover & Executive Dashboard):** Tổng hợp KPI toàn dự án (biến thể QA, tổng viên 3D, `Error/Warning`, số lượt ghi thật, tỷ lệ giữ `ElementId`/Tag), danh mục tra cứu nhanh các chương dự án, quy tắc thao tác và thông tin DLL (`Staging` / `Canonical`, kiến trúc `x64`, `SHA-256`).
   - **Trang 2 (Bản đồ Giao diện Add-in & Quy trình chuẩn):** Ảnh chụp `MainWindow` thật full-frame có **6–8 mốc đánh số `①→⑧`** khoanh theo tọa độ control thật vào từng khu vực làm việc chính + bảng giải thích từng bước.
   - **Trang 3–4 (Đối chứng Trước/Sau bằng ảnh thật & Bảng lỗi gốc rễ hệ thống):**
     - Nếu anh có gửi ảnh lỗi: đặt **ảnh gốc anh chụp (Trước)** cạnh **ảnh chụp sống cửa sổ Add-in đã sửa (Sau)** trên đúng model, cùng theme và cùng bộ thông số để chứng minh trực diện kèm bảng so sánh số đo.
     - Bảng tổng hợp mọi lỗi gốc rễ đã tự phát hiện & sửa triệt để toàn hệ thống (`Nguyên nhân gốc` → `Giải pháp phổ quát, 0 vá theo model` → `Kết quả đo Trước → Sau`).
   - **Các chương chi tiết từng dự án (BẮT BUỘC có ảnh Add-in sống cho ĐỦ 100% dự án, 1–3 trang/dự án theo kịch bản):**
     - **Nửa trên mỗi trang:** Ảnh chụp sống cửa sổ Add-in thật trong Revit 2025 (`125% DPI`) đang nạp dữ liệu hình học thật của chính dự án đó (hiện rõ tab khai báo, từng dropdown/checkbox/ô số, vùng vẽ CAD 2D/Mặt cắt/Mặt bằng/Mặt đứng, Bảng kết quả QA sống hoặc thẻ Tab quản lý khai báo), phủ **khung khoanh đánh số `①..⑥`** xuất từ tọa độ control thật (`TransformToAncestor`, cắt viền hộp danh sách dài đúng đáy `ScrollViewer`/dock).
     - **Nửa dưới mỗi trang:** Bảng thao tác từng bước khớp chính xác số `①..⑥` (`Vị trí trên cửa sổ` | `Giá trị / Thao tác khai báo` | `Ý nghĩa kỹ thuật & Kiểm chứng thực tế`) + dải tóm tắt số liệu readback thật từ Revit 2025 (`viên`, `Family`, `m³`, `cm³` va chạm, giữ `ElementId`/Tag).
   - **Các trang tổng kết cuối (Dark Theme + Heatmap 100% Popup + Chứng chỉ DLL):**
     - Ảnh chụp sống giao diện **Nền Tối (`Dark Theme`)** (xác nhận đổi Sáng ↔ Tối đồng bộ, không kẹt màu) kèm hướng dẫn quản lý khai báo cũ / cập nhật giữ ID & `Ctrl+Z`.
     - **Ma trận Heatmap phủ 100% tùy chọn Popup × toàn bộ dự án** sinh trực tiếp từ JSON kết quả chạy thật + bảng xác nhận phạm vi điều khiển UI đã phủ.
     - **Bảng tổng hợp 100% dự án** + **Chứng chỉ Build/Nạp DLL** (`SHA-256`, `0W/0E`, `RevitAPI_Copied = False`, trạng thái lưu file bản sao & repo Git).
   - **Tự kiểm 2 tầng BẮT BUỘC trước khi bàn giao PDF (Tự động + Soi mắt 100% trang):**
     1. **Kiểm toán hình học nhãn chú thích tự động:** tính bounding-box của toàn bộ vòng tròn số + nhãn pill `①..⑥` trên mọi khung ảnh để xác nhận **`0` va chạm chồng nhãn**, **`0` khung khoanh vượt biên ảnh / tràn xuống thanh footer** và **`0` nhãn che mất số liệu/tiêu đề quan trọng**; nếu phát hiện chồng lấn phải chỉnh vị trí (`tl`/`tr`/`bl`/`br`/`t`/`b`/`l`/`r` hoặc dịch nhẹ `dy`) rồi xuất lại.
     2. **Soi mắt trực tiếp 100% số trang PDF sau lần build cuối:** mở đọc ảnh render từng trang để xác nhận `0` tràn trang mồ côi, `0` lỗi font/ngắt dòng hỏng mã định danh, `0` cắt bảng hay vỡ layout.
2. **Ghi chú rõ trạng thái hiện tại của các model đang mở** (đã khôi phục chuẩn 100%, hay giữ mỗi dự án 1 khai báo đại diện khác nhau theo yêu cầu của anh) và chỉ rõ đã lưu file hay giữ nguyên chưa lưu.
3. Phân tách rõ bước tiếp theo: khi anh duyệt kết quả và đóng Revit (hoặc yêu cầu lưu & đóng Revit) → chuyển sang quy trình `revit-addin-delivery` để kiểm nhả khóa `ReadWrite`, build/nạp DLL canonical (`Debug`/`Release`), đối chiếu `SHA-256`, cập nhật `CHANGELOG.MD` và chỉ commit/push khi anh yêu cầu.

---

## 3. Checklist 13 Điểm Tự Kiểm Trước Khi Báo Cáo

- [ ] Đã xác nhận danh sách PID/tài liệu đang mở và **tuyệt đối không chạm** tab dự án làm việc của anh.
- [ ] Đã chạy và vượt qua 100% bộ test Offline (logic, phổ tham số, luật an toàn) trước khi kết luận.
- [ ] Đã render và **tự soi bằng mắt** ảnh giao diện WPF ở `125% DPI` (Light & Dark), không cắt chữ / chồng nhãn.
- [ ] Đã kiểm tra đầu vào của chính script test đúng thứ tự, đủ phần tử liên tiếp (không để lỗi script tạo kết quả giả).
- [ ] Đã xóa sạch dữ liệu add-in cũ trong RAM (khi chạy vòng test sạch) và phủ **100% tùy chọn popup UI** trên toàn bộ bộ dự án mẫu thay vì lặp lại 1 cấu hình mặc định.
- [ ] Mọi lỗi/cảnh báo phát sinh trong quá trình test đã được **tự truy gốc sửa triệt để toàn hệ thống** (cấm vá riêng 1 model), rebuild Staging DLL và kiểm chứng hồi quy lại.
- [ ] Đã kiểm chứng trên Revit 2025 thật bằng DLL Staging cô lập (`0` ghi đè DLL canonical khi Revit đang chạy).
- [ ] Đã kiểm đủ các ca bảo vệ dữ liệu: lỗi 1 phần, hủy xác nhận, trùng tên phạm vi khác, bảo toàn `ElementId` + `Tag` + `DIM`, `Hard Clash = 0.00 cm³`.
- [ ] Mọi ca lỗi / biến thể phá hoại đã được chụp vào báo cáo và **`RollBack` / dọn sạch** khỏi model.
- [ ] Toàn bộ model đang mở ở tab test đã ở trạng thái bàn giao sạch rõ ràng (chuẩn đẹp nhất hoặc mỗi cầu 1 cấu hình đại diện theo yêu cầu và đã liệt kê rõ từng tab trong báo cáo).
- [ ] Không tự lưu đè `.rvt` gốc, không tự đóng Revit, không tự push Git ngoài yêu cầu rõ của anh.
- [ ] Báo cáo PDF nghiệm thu có **ảnh chụp sống cửa sổ Add-in trong Revit 2025 cho đủ từng dự án** (kèm đối chứng ảnh Trước/Sau nếu anh gửi ảnh lỗi; cấm báo cáo chỉ toàn chữ/bảng/SVG thay thế), phủ **khung khoanh đánh số `①..⑥` theo tọa độ control thật** và đã chạy **kiểm tra hình học `0` chồng lấn nhãn / `0` tràn khung**.
- [ ] Đã **soi mắt trực tiếp 100% số trang PDF** sau lần xuất cuối, phân tách rạch ròi bằng chứng **Offline** vs **Live Revit**, có đủ số liệu readback, `SHA-256` và trạng thái bàn giao từng tab.
