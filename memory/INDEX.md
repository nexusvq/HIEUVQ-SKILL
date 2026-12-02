# MEMORY INDEX — Bản Đồ Trí Nhớ Dài Hạn (`HIEUVQ-SKILL`)

> **Cách dùng cho mọi AI (Antigravity / Codex / Claude Code):**
> Chỉ đọc file mục lục này trước (~2 KB), sau đó **chỉ mở đúng file memory liên quan** tới công việc hiện tại. Không nạp toàn bộ thư mục `memory/` vào ngữ cảnh.

---

## 1. Global Memory — Dùng chung mọi dự án, mọi công cụ AI (`memory/global/`)

| File | Nội dung tóm tắt | Khi nào cần mở |
| :--- | :--- | :--- |
| [profile.md](./global/profile.md) | Thông tin làm việc của anh, tài khoản GitHub `nexusvq`, tech stack (Revit 2025, .NET 8, AutoCAD), MCP servers (`765T-Forge`, `765T-Flow`) | Khi bắt đầu máy mới hoặc cần xác nhận môi trường/tool trên máy |
| [preferences.md](./global/preferences.md) | Gu giao tiếp, trình bày kèm sơ đồ minh họa, phong cách báo cáo, cách đề xuất phương án, quy tắc không hỏi lại việc đã chốt | Khi viết giải thích phức tạp, đề xuất UI/kiến trúc hoặc chuyển sang AI khác |
| [lessons.md](./global/lessons.md) | Bài học chung đa dự án: hoàn thiện tổng quát không vá cục bộ, kiểm khóa DLL `ReadWrite`, Windows Junction/HardLink không cần Admin, khôi phục hiện trường chuẩn sau test tự động | Khi gặp lỗi môi trường build/deploy, Git, nghiệm thu tự động hoặc thiết kế quy trình mới |

---

## 2. Project Memory — Riêng từng dự án (`memory/projects/`)

### Dự án `HIEUVQ.Tools` (`D:\HIEUVQ.Tools\HIEUVQ.Tools`)

| File | Nội dung tóm tắt | Khi nào cần mở |
| :--- | :--- | :--- |
| [decisions-kcpt.md](./projects/hieuvq-tools/decisions-kcpt.md) | Quyết định anh chốt cho **Kết Cấu Phần Trên** (`HIEUVQ.KetCauPhanTren`): BMC (tối ưu UV witness, Dày mép, chênh Z, cạnh bổ sung, ưu tiên mép trên, độ vồng, dốc hẫng), LTN (2 nhóm dầm A–B, một phía, tinh gọn mặt), Lớp phủ (QC ngân sách T), BTKCG, Mở lại khai báo, Cut/Join, Ranh thẳng tiếp diễn XY | Khi làm việc trên `HIEUVQ.KetCauPhanTren` |
| [decisions-kcpd.md](./projects/hieuvq-tools/decisions-kcpd.md) | Quyết định anh chốt cho **Kết Cấu Phần Dưới** (`HIEUVQ.KetCauPhanDuoi`): Adaptive 0–1 điểm, Cọc theo bệ (Keep/Set), WorkPlaneBased, Mặt bằng cọc, Chính sách tự gỡ Join/Cut/Pin (23/10), Ưu tiên bản vẽ, Tiền tố mã & Tạo mới/Cập nhật (10/11) | Khi làm việc trên `HIEUVQ.KetCauPhanDuoi` |
| [decisions-bmc-legacy.md](./projects/hieuvq-tools/decisions-bmc-legacy.md) | Quyết định & hợp đồng riêng cho **`HIEUVQ.BmcLopPhu`** (BMC/Lớp Phủ cũ): workflow v2 tách BMC/LP, chú thích khi cập nhật, mặt cắt cố định, nested Mass, nạp đè giữ instance, dọn nhịp, khe xiên/opaque helper/leaf proof | Khi làm việc trên `HIEUVQ.BmcLopPhu` |
| [decisions-ui-brand.md](./projects/hieuvq-tools/decisions-ui-brand.md) | Mốc chốt nhận diện **NEXUS TOOL**, Ribbon PNG (`07`/`08`/`10`), chuẩn Canvas KCPD (`3653d20`, 24/10), nghiệm thu UI KCPT (`8e1681a`, 26/10), thanh tiêu đề native (27/10), tóm tắt KCPT 4 cột (28/10), Preview 3D Mố | Khi làm UI, thương hiệu, icon, Ribbon hoặc preview 3D |
| [geometry-lessons.md](./projects/hieuvq-tools/geometry-lessons.md) | Các bẫy hình học/API từng gặp để không lặp lại: mặt cong/trim/Hermite/NURBS, độ vồng, Mố 125% DPI clip, Flow exact class `Dimension`, khóa mapped DLL Revit | Khi debug lỗi hình học, UI clip DPI hoặc lỗi native Revit |

### Dự án `Dynamo` (`D:\HIEUVQ\dynamo`)

| File | Nội dung tóm tắt | Khi nào cần mở |
| :--- | :--- | :--- |
| [notes.md](./projects/dynamo/notes.md) | Bối cảnh workspace `D:\HIEUVQ\dynamo`, nhóm graph chính (cọc, gối, dầm, lan can, BMC, cut) và lưu ý bảo vệ checkpoint | Khi làm việc với graph `.dyn` hoặc chuyển graph sang add-in |

---

## 3. Local Memory — Chỉ riêng máy tính hiện tại (`memory/local/`)

- Thư mục `memory/local/` bị bỏ qua bởi `.gitignore` (trừ `README.md`) để lưu đường dẫn cục bộ hoặc ghi chú tạm chỉ thuộc riêng máy này, không đẩy lên GitHub.
