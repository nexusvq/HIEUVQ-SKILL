# Quyết Định Đã Chốt — Kết Cấu Phần Trên (`HIEUVQ.KetCauPhanTren`)

> **Phạm vi:** Project `HIEUVQ.Tools` → module `HIEUVQ.KetCauPhanTren` (5 tính năng: BMC, LTN, Đầu bản KCG, Lớp phủ, BTKCG).
> **Trích xuất từ:** Mục 0 & Mục 2 `AGENT.MD` (cập nhật tới 2026-11-23).
> **Lưu ý chung:** Mọi mục ghi "chưa nghiệm thu native" không được coi fixture/build là nghiệm thu Revit.

---

## 1. Bản Mặt Cầu (BMC)

- **Tối ưu kiểm chứng (chốt 2026-11-23):** Giữ nguyên hình học, dung sai 5 mm, mọi probe và cổng nguồn/Solid/Family/Project; không ảnh hưởng SPT/tab khác. `DeckBmcNativeWitness` chỉ lưu seed UV request/candidate-local theo exact XYZ (cap 4.096/mặt, tối đa 2 bước tiếp tuyến). Seed chỉ là gợi ý: mọi thành công phải đọc lại native `Evaluate`/`IsInside`/`ComputeNormal` trong budget cũ; thiếu chứng cứ chạy Project/trim gốc. `DeckSolidService` cờ mặc định `false`, chỉ BridgeDeck opt-in; marker log `BmcRequestLocalUv.v1`. Ca nền Flow xác nhận BMC 180 mm hai bên = 1 Solid / 21 mặt / 53,369 m³ (trước tối ưu 103,961 s) — đang chờ nạp DLL mới đo lại runtime.
- **BMC Dày mép (chốt 2026-11-22):** Mỗi bên mặc định chọn **Dốc (%)** hoặc **Dày mép (mm)** (chiều dày đứng dương tại giao điểm biên trên CAD hạ theo Z xuống đáy rồi nối về cạnh tiếp xúc ngoài cùng; áp dụng cả có/không cạnh bổ sung). Giữ điểm tiếp xúc & cảnh báo Dày kiểm tra độc lập. Khi nạp bên từng dùng Chênh Z phải hiện đúng nhãn **Chênh Z** và phục hồi cách tính cũ, không tự đổi sang Dày mép. Wrapper khai báo v4, đọc ngược v1–v3, hai bên được dùng khác mode.
- **BMC Chênh Z & đọc Family (chốt 2026-11-20):** Mỗi phía chọn Dốc hoặc Chênh Z (mm), không cộng hai giá trị. `ΔZ = Z_đáy_ngoài_biên_CAD − Z_cạnh_tiếp_xúc_ngoài_cùng` (dương lên, âm xuống). Không có phần hẫng mà `ΔZ ≠ 0` phải báo lỗi. Nullable `Left/RightOverhangDeltaZMillimeters` (`null` giữ slope legacy); wrapper v3; suffix `.OverhangDeltaZ.v1`, cạnh bổ sung v17. Khi scalar/Boolean chưa đủ chứng minh, so đầy đủ định nghĩa native Plane/Hermite (kèm chain rule & 2 cờ hướng) và mọi loop trim Line/Hermite/NURBS (ngưỡng `1e-8`, kín/positive/XYZ `1e-6 ft`). Ca native 19→21 mặt chờ nghiệm thu v17.
- **BMC cạnh bổ sung — đọc Family & hiệu năng (2026-11-19, v16):** Giữ operand ghi Family tới sau Commit rồi đọc lại; dùng gate scalar cũ + set-proof native 1 khối khi cả hai hiệu zero faces/edges/volume. Mọi probe QA phải có witness thật; cache chỉ request-local có giới hạn; bbox loại cạnh phải dùng full positive-weight control hull, không dùng bbox tessellation.
- **BMC cạnh bổ sung — phạm vi mặt cong (2026-11-19, v15):** Giới hạn vòng biên đã chứng nhận trên XY cho cả `PlanarFace` và mặt cong/Hermite theo `Edge.IsFlippedOnFace`; mặt cong đọc giao mặt native, không suy phẳng từ polygon chiếu. Phải chạy `tools/DeckRoofSourceChecks` khi sửa bộ đọc.
- **BMC cạnh bổ sung — mối nối & ưu tiên mép mặt trên (18–19/11/2026, v14):** Quét dầm, lọc mặt trên cùng và 2 mép dọc, lấy điểm giao tại tiết diện trước (tránh bám nhầm mép gờ thấp ~80 mm trên dầm I có bậc); cạnh bổ sung chỉ nối tiếp từ các điểm đã nhận trên cùng dầm biên. Dùng 1 nút `Chọn các cạnh bổ sung` dưới bảng Nhịp dầm (Finish hiện số cạnh từng bên, bỏ hình mặt cắt khỏi UI; chuột phải để bỏ; `OrderedEdgeContacts.v12`). Checklist: `tools/DeckEdgeContactAcceptance.md`.
- **Dốc hẫng neo cạnh thật (chốt 2026-11-17):** BMC giữ đoạn `I–O` trên mặt dầm nguồn rồi mới nối `O–E` tới biên CAD (`preserveContactAnchors`, version `ContactAnchoredOverhang.v8`).

## 2. Liên Tục Nhiệt (LTN)

- **Độ vồng dầm (chốt 2026-11-17, `NativeCurvedContact.v5`):** Giữ hình học độ vồng/dốc dọc thật, không suy cạnh từ 2 endpoint. Nguồn không phẳng qua `ContinuityCurvedGirderSource` / `ContinuityRoofRailTopology` độc lập, không catch fallback. Ghép mảnh mái thật qua biên chung, đọc Z bằng giao tia đứng với đúng mặt native có trim. Chưa nghiệm thu native DLL v5 trên dầm vồng. Checklist: `tools/DeckContinuityAcceptance.md`.
- **LTN hai nhóm dầm A–B (chốt 15–17/11/2026):** Mode tường minh `TwoGirderGroups=2` (không đổi `TwoSided=0` hay `OneSidedFromA=1`). Lấy đầu dầm thật, nối cao độ đáy A–B tại cùng U (không ghép theo STT hay ép chung plane), xuất đúng **1 Solid** chung. Hỗ trợ dốc hẫng T/P có dấu (`ContactAnchoredOverhang.v4`), kiểm mốc nguồn (`WitnessedEndBridge.v2`, `BuildWithWitnesses`), tinh gọn mặt (`CompactWitnessGrid.v3`, `BuildCompactWithWitnesses` giữ biên `T/3`, mặt `T/2`). Lỗi Execute phải thay kết luận xanh bằng lỗi Xuất Family + `---->`.
- **LTN một phía (`OneSidedFromA`, chốt 2026-10-28, `CertifiedBoundaryRoles.v29`):** Giữ dầm A & nối A–khấc, đầu đối diện tự dừng tại **mép xa thật của hợp mặt khấc đã pick** (hoặc nét chặn cuối nếu gần hơn); giới hạn chiều dọc, không chặn phần hẫng ngang. Gỡ nhánh ghi `latest-extent.json` sau chẩn đoán.

## 3. Lớp Phủ (LP) & Bê Tông Khe Co Giãn (BTKCG)

- **Lớp phủ (chốt 2026-10-17 / 18 / 2026-11-10):**
  - Mặt trên 3 tuyến 3D CAD, dày xuống global Z, pick riêng từng tim khe (rộng vuông góc line trên XY, bật/tắt riêng), xuất 1 Family/instance chung.
  - **Cập nhật LP (18/10):** Giữ ID/UniqueId instance & Type; cho phép Revit đổi ID bản định nghĩa Family khi reload nếu đối chiếu khớp tên/document/category/placement/ownership và không tạo bản sao.
  - **QC riêng LP (10/11, `DeclaredCadNativeBudget.v1`):** Ngân sách theo dung sai khai báo: `fit ≤ T/4` + `native boundary ≤ T/4` (+ 2 lần `1e-6 ft` vẫn ≤ `T`). Chuẩn request-local bằng số đo native thực; không opt-in sang BMC/LTN/KCG/BTKCG. Checklist: `tools/DeckPavementUiAcceptance.md`.
- **Bê tông khe co giãn (BTKCG, chốt 18–19/10/2026):**
  - Version `KetCauPhanTren.JointConcrete.LPv4SteppedShell.v2`, khóa `BTKCG::`, kế thừa `KetCauPhanTren.Pavement.MultiSpanDividedDomain.v4`.
  - Khe xuyên giữ cách Lớp phủ (pick tim khe + `W`); Khấc pick 2 line CAD độc lập + chiều sâu `h` theo global Z (`Z_khấc = Z_CAD − h`, đáy `Z_CAD − t`). Chỉ khe xuyên tách Solid; ghép vỏ ngoài analytic liền mạch (không xuất Solid chạm nhau tại ranh khấc); toàn phạm vi 1 Family/instance.
  - UI Song song (`43–57`), 2 tab cục bộ Khe co giãn / Khấc bê tông; mặt cắt dọc tim hiển thị `L`, `h`, `t−h`, `i` / `i_tb` (hai trục fit riêng có chú thích). Checklist: `tools/DeckJointConcreteUiAcceptance.md`.

## 4. Hợp Đồng Dùng Chung Cho 5 Tính Năng Phần Trên

- **Cập nhật Cut/Join (chốt 2026-11-01):** Chỉ với output đúng ownership. Nếu có native Join / instance-void Cut / solid-solid Cut → liệt kê cặp/chiều cắt và hỏi rõ đồng ý **gỡ Cut/Join rồi cập nhật**, không tự cắt/nối lại. Gỡ trong Transaction riêng nhưng chung TransactionGroup/Undo; `No` hoặc lỗi phải rollback cả việc gỡ và khối. Bảo vệ counterpart/chú thích. Không port sang KCPD hoặc `HIEUVQ.BmcLopPhu`.
- **Ranh thẳng đã pick (chốt 2026-10-28, `PickedStraightCutXY.v1`):** Nét thẳng làm ranh cắt tiếp diễn vô hạn trên XY (không phụ thuộc chiều dài đoạn vẽ), giữ nguyên đoạn nguồn/UID/layer để ValidateCurrent và mở lại khai báo. Mỗi ranh phải có giao duy nhất với từng tuyến hữu hạn. Không áp dụng cho 3 tuyến 3D hoặc footprint mặt xà mũ. Checklist: `tools/DeckPickedCutAcceptance.md`.
- **Mở lại khai báo (chốt 2026-10-20):** Nút `MỞ LẠI KHAI BÁO` bên phải thanh Khai báo/Kết quả; chỉ nhận instance có ownership của 5 tính năng trong project hiện tại (`HIEUVQ.DeckDeclaration` v1 trong `InputsJson`). Đọc mới qua `ExternalEvent`, không Transaction/Save; hỏi xác nhận trước khi thay input ở tab đích; gỡ QA/ẩn preview cũ chờ Kiểm tra lại. Checklist: `tools/DeckDeclarationAcceptance.md`.
- **Thông báo lỗi (chốt 2026-10-18):** Giữ nội dung lỗi + thêm ` ----> Hướng giải quyết cụ thể`.
