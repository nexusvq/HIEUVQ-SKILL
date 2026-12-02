---
name: revit-addin-acceptance-testing
description: >-
  Nguyên lý và quy trình kiểm thử, nghiệm thu tự động đa tầng (Offline 360°/Unit + Render UI DPI thật +
  Staging DLL cô lập + Live Revit đa dự án + Đối chứng hình học 3D & Khôi phục trạng thái chuẩn sau test)
  áp dụng tổng quát cho mọi add-in Revit 2025 (.NET 8, WPF, x64). Dùng khi cần kiểm thử toàn diện,
  nghiệm thu tính năng mới, chạy ma trận biến thể, kiểm tra hồi quy đa mô hình hoặc xuất báo cáo nghiệm thu trực quan kèm hình ảnh.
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

3. **Ma trận kịch bản có tư duy kỹ thuật — không test vẹt, không vá cục bộ:**
   - Chọn biến thể kiểm thử **phù hợp đúng bản chất kỹ thuật của từng loại kết cấu/model** (không ép thử tùy chọn vô nghĩa lên sai họ đối tượng).
   - Luôn phủ đủ **2 mặt**:
     - *Ca chuẩn (Happy Path):* tạo mới chuẩn, cập nhật tại chỗ, biến thể thông số hợp lệ, quy mô lớn.
     - *Ca biên & Bảo vệ dữ liệu (Negative / Guard Cases):* chọn thiếu/lỗi 1 phần tử trong nhóm đang bật, hủy xác nhận, trùng tên/đổi tên sang phạm vi của bộ khai báo khác, phần tử bị ẩn trong View, xóa thủ công phần tử kết quả, dịch chuyển/xoay phần tử phụ thuộc, xóa dây chuyền ngoài phạm vi xác nhận (`Tag`/`DIM`), nhấn `Esc`, và `Undo` 1 bước.
   - Khi có lỗi: **chẩn đoán nguyên nhân gốc** (phân biệt rõ lỗi code add-in vs lỗi đầu vào script test vs đặc thù dữ liệu model). **Cấm vá cục bộ** chỉ để qua riêng 1 model/ca test.

4. **Kỷ luật HIỆN TRƯỜNG SẠCH SAU TEST (Clean-State Handoff — BẮT BUỘC):**
   - Mọi ca thử nghiệm gây biến dạng, cố tình tạo lỗi, tắt bớt phần tử, dịch chuyển đối tượng chủ hoặc đặt thông số cực đoan phải tuân thủ nghiêm ngặt:
     1. **Chụp ảnh & thu readback tại thời điểm chạy ca test đó để đưa vào báo cáo**, sau đó **`RollBack()`** (nếu chạy trong `TransactionGroup`) hoặc **dọn sạch** khỏi model.
     2. **Kết thúc toàn bộ vòng test, BẮT BUỘC dựng/khôi phục lại trạng thái CHUẨN ĐẸP NHẤT** (đủ 100% phần tử liên tiếp, đúng thông số chuẩn mặc định, `0` ô bị tắt thử nghiệm, `0` rác Family/DataStorage test) trên tất cả các model đang mở trong tab test để anh mở Revit lên là thấy kết quả chuẩn.
     3. **Ngoại lệ duy nhất:** nếu có lý do kỹ thuật cần giữ lại một trạng thái biến thể/lỗi ngay trong model để anh soi trực tiếp, **BẮT BUỘC phải thông báo nổi bật ngay đầu báo cáo** (nêu rõ tên model, trạng thái đang giữ lại và lý do). Không bao giờ để sót hiện trường test khiến anh hiểu nhầm là lỗi add-in.

5. **Bằng chứng 2 lớp song song (Quantitative Readback + Visual Proof):**
   - Mọi kết luận ĐẠT đều phải đi kèm:
     - **Số liệu readback thật từ Revit API:** số phần tử (tạo mới / giữ nguyên `ElementId` tại chỗ / thay thế / xóa theo yêu cầu), tổng thể tích (`m³`), số Family, thể tích giao cắt Boolean 3D (`cm³`, mục tiêu `0.00 cm³`), trạng thái bảo toàn `Tag`/`DIM`/`UniqueId`, trạng thái `SyncState`, kích thước & `SHA-256` của DLL đã kiểm.
     - **Hình ảnh đối chứng trực quan:** ảnh 3D/2D trích xuất từ hình học thật trong Revit + ảnh giao diện WPF thật (`Light`/`Dark`, `125% DPI`), tổng hợp gọn trong 1 báo cáo Markdown (có Carousel + bảng đối chiếu từng model) hoặc PDF khi có nhiều biến thể.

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

### Giai đoạn 3 — Nghiệm thu LIVE trên đa dự án thật (Staging DLL)
1. Build DLL sang thư mục Staging riêng (tránh chạm DLL canonical nếu Revit đang mở) và nạp qua `AssemblyLoadContext` cô lập.
2. **Tự kiểm chứng đầu vào của chính script test trước khi kết luận:**
   - Khi script tự lọc đối tượng đầu vào (dầm, trụ, tuyến, sàn...), luôn sắp xếp đúng thứ tự hình học và in ra kiểm tra khoảng cách/số lượng thực tế (ví dụ không cắt `list[:N]` chưa sort làm nhảy cóc đối tượng gây sai lệch giả).
3. Chạy đủ **5 nhóm bài kiểm thử bắt buộc** (chọn bộ model đa dạng: thẳng, xéo dương/âm, dốc dọc/ngang, vồng, nhiều đơn nguyên, nhiều họ kết cấu):
   - **Nhóm A — Dựng mới chuẩn & Hình học 3D:** kiểm số lượng, vị trí, kích thước bao, thể tích, số mặt, `0.00 cm³` Hard Clash Boolean với kết cấu liền kề, `0` Family rác.
   - **Nhóm B — Khai báo cũ, Highlight theo View & Reload:** kiểm lưu `DataStorage` nguyên tử trong cùng `TransactionGroup`, ẩn 1–2 phần tử khỏi `ActiveView` rồi xác nhận chỉ làm sáng đúng các phần tử còn hiển thị, nạp lại khai báo khôi phục đủ thông số.
   - **Nhóm C — Phát hiện biến động (Drift) & Bảo vệ dữ liệu:**
     - Xóa thủ công 1 phần tử → phát hiện `PartialMissing`.
     - Dịch chuyển/xoay 1 phần tử phụ thuộc (trong `TransactionGroup` rồi `RollBack`) → phát hiện `DependencyChanged`.
     - Gắn `Tag` + `DIM` thật lên phần tử kết quả rồi thử: (i) làm lỗi 1 phần tử đang bật, (ii) hủy hộp thoại xác nhận, (iii) xóa dây chuyền phần tử ngoài phạm vi chưa xác nhận, (iv) tạo mới/đổi tên đè sang phạm vi của bộ khai báo khác → xác nhận **bảo toàn 100% ID, Tag, DIM, bộ khác nguyên vẹn và `RollBack` sạch**.
   - **Nhóm D — Cập nhật tại chỗ & Biến thể thông số:**
     - Cập nhật thông số (bề dày, cao độ, góc, tắt/bật 1 phần tử có chủ đích, đổi tên bộ sang tên mới hợp lệ) → kiểm chứng `ElementId`/`UniqueId`/Tag/DIM của các phần tử giữ lại không bị mất, `0` đối tượng cũ sót lại.
   - **Nhóm E — Hoàn tác (`Undo`) & Hồi quy đa dự án:**
     - Xác minh 1 bước `Undo` hoàn tác gọn cả hình học lẫn `DataStorage`; lặp lại kiểm chứng xuyên suốt toàn bộ danh sách dự án mẫu.

### Giai đoạn 4 — Chụp bằng chứng & Khôi phục hiện trường CHUẨN (BẮT BUỘC)
1. Chụp ảnh đối chứng cho các ca đặc biệt (ca biến thể, ca có Tag/DIM, ca cô lập 2 bộ, giao diện khi chặn lỗi) ngay lúc chạy test để đưa vào báo cáo.
2. **Dọn sạch toàn bộ dữ liệu test tạm** (Family/Instance/DataStorage mang tiền tố test) trên tất cả các model đang mở ở tab test.
3. **Chạy lại cấu hình CHUẨN ĐẸP NHẤT** (đủ 100% phần tử chuẩn, thông số chuẩn mặc định, `0` ô bị tắt thử nghiệm) trên từng model đang mở trong tab test, xác minh lại số lượng & kích thước bao hợp lý, và chụp ảnh trạng thái chuẩn nếu cần.
4. **Không lưu file `.rvt`** (giữ nguyên file gốc trên đĩa).

### Giai đoạn 5 — Báo cáo Nghiệm thu Trực quan & Chuyển giao Build chính thức
1. Tạo 1 Artifact báo cáo `.md` (hoặc PDF nếu có nhiều biến thể) gồm:
   - Thông tin bản DLL đã test (`Staging` vs `Canonical`, dung lượng, kiến trúc `x64`, `SHA-256`).
   - Bảng kết quả tổng hợp: Offline Tests, Ca bảo vệ dữ liệu (Tag/DIM/Lỗi/Hủy/Xung đột), và từng dự án Live Revit (số phần tử, thể tích, giữ ID tại chỗ, Hard Clash, PASS/FAIL).
   - Carousel ảnh 3D/2D Revit thật & ảnh giao diện WPF (`125% DPI`, Light/Dark).
   - **Ghi chú rõ trạng thái hiện tại của các model đang mở trong tab test** (đã khôi phục chuẩn 100%, hay có model nào cố tình giữ lại trạng thái đặc biệt để anh xem).
2. Phân tách rõ bước tiếp theo: khi anh duyệt kết quả và đóng Revit → chuyển sang quy trình `revit-addin-delivery` để kiểm nhả khóa `ReadWrite`, build/nạp DLL canonical (`Debug`/`Release`), cập nhật `CHANGELOG.MD` và chỉ commit/push khi anh yêu cầu.

---

## 3. Checklist 10 Điểm Tự Kiểm Trước Khi Báo Cáo

- [ ] Đã xác nhận danh sách PID/tài liệu đang mở và **tuyệt đối không chạm** tab dự án làm việc của anh.
- [ ] Đã chạy và vượt qua 100% bộ test Offline (logic, phổ tham số, luật an toàn) trước khi kết luận.
- [ ] Đã render và **tự soi bằng mắt** ảnh giao diện WPF ở `125% DPI` (Light & Dark), không cắt chữ / chồng nhãn.
- [ ] Đã kiểm tra đầu vào của chính script test đúng thứ tự, đủ phần tử liên tiếp (không để lỗi script tạo kết quả giả).
- [ ] Đã kiểm chứng trên Revit 2025 thật bằng DLL Staging cô lập (`0` ghi đè DLL canonical khi Revit đang chạy).
- [ ] Đã kiểm đủ các ca bảo vệ dữ liệu: lỗi 1 phần, hủy xác nhận, trùng tên phạm vi khác, bảo toàn `ElementId` + `Tag` + `DIM`, `Hard Clash = 0.00 cm³`.
- [ ] Mọi ca lỗi / biến thể phá hoại đã được chụp vào báo cáo và **`RollBack` / dọn sạch** khỏi model.
- [ ] Toàn bộ model đang mở ở tab test đã được **khôi phục về trạng thái CHUẨN ĐẸP NHẤT** (hoặc đã ghi chú nổi bật ngay đầu báo cáo nếu cố tình giữ lại trạng thái đặc biệt).
- [ ] Không có file `.rvt` gốc nào bị lưu đè; không tự đóng Revit, không tự push Git ngoài yêu cầu.
- [ ] Báo cáo phân tách rạch ròi bằng chứng **Offline** vs **Live Revit**, có đủ số liệu readback, `SHA-256` và hình ảnh đối chứng.
