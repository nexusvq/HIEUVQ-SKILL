# Bài Học Kinh Nghiệm Chung (Global Memory)

> **Phạm vi:** Global — bài học đa dự án áp dụng trên mọi máy tính.
> **Cập nhật gần nhất:** 2026-12-10

---

## 1. Hoàn thiện tổng quát — không vá theo một dự án (chốt 2026-10-11)

- Một model test chạy được không phải bằng chứng chạy được trên mọi dự án.
- Mỗi lỗi phải phân tích nguyên nhân gốc, rà các nhánh dùng chung, viết kiểm thử hồi quy cho các biến thể lân cận (hướng/thứ tự pick, transform, đơn vị, hình học cong/xiên/dốc, thiếu/trùng nguồn) và công bố rõ giới hạn chưa hỗ trợ.
- Không nới dung sai, bỏ đỉnh/mặt, tăng cap vô hạn hay fallback âm thầm để ép kết quả ra.

## 2. Môi trường Windows & Đồng bộ công cụ AI

- **Không cần Developer Mode / Admin để chia sẻ file trên Windows:**
  - **NTFS Directory Junction** (`New-Item -ItemType Junction`) hoạt động không cần Admin và chạy xuyên ổ đĩa (`C:` ↔ `D:`).
  - **NTFS HardLink** (`New-Item -ItemType HardLink`) hoạt động không cần Admin trên cùng ổ đĩa (`C:` ↔ `C:`), giúp `rules/global.md` chia sẻ cùng 1 inode cho `~/.gemini/GEMINI.md`, `~/.codex/AGENTS.md` và `~/.claude/CLAUDE.md` mà không cần wrapper hay copy lặp.
- **Ngưỡng rule của Antigravity:** Mỗi file rule bị cắt tại **24 KB (24,000 bytes)** và tổng always-on budget là **20,000 tokens**. Vì vậy không nhồi lịch sử quyết định vào 1 file rule khổng lồ (như `AGENT.MD` 128 KB trước đây); luôn tách lịch sử sang `memory/` có `INDEX.md`.
- **Tên file tự động khám phá:** Antigravity và Codex tự phát hiện `AGENTS.md` (số nhiều) và `GEMINI.md`, **không** tự nạp `AGENT.MD` (số ít).

## 3. Build & Kiểm khóa DLL Revit trên Windows (bài học 2026-10-24)

- Mở file DLL với `FileAccess.Read` + `FileShare.None` vẫn có thể thành công dù Revit đang map image và chặn ghi đè. Phải kiểm bằng handle `FileAccess.ReadWrite` + `FileShare.None` (không ghi dữ liệu) kết hợp xác nhận tiến trình.
- Đọc `<Assembly>` trong manifest `.addin` trước khi build; tránh truyền `-p:Platform=x64` khi manifest đang trỏ vào `bin\Debug\...` khiến DLL mới rơi nhầm sang `bin\x64\Debug\...`.

## 4. Nghiệm thu tự động trên mô hình Revit & Hiện trường sạch sau test (bài học 2026-12-02)

- **Phải khôi phục trạng thái CHUẨN ĐẸP NHẤT trên các model đang mở sau khi chạy test tự động:** các ca thử nghiệm biến thể, tắt bớt phần tử, tăng kích thước quá cỡ hoặc cố tình gây lỗi chỉ được `RollBack()` hoặc chụp ảnh đưa vào báo cáo — **không** để sót hiện trường test trên model đang mở khiến anh soi Revit bị hiểu nhầm là lỗi add-in. Nếu cố tình giữ lại trạng thái đặc biệt để anh xem trực tiếp, bắt buộc báo rõ ngay đầu báo cáo.
- **Tự kiểm đầu vào của chính script test:** khi script tự lọc phần tử trên model thật, luôn sắp xếp đúng thứ tự hình học và kiểm tra khoảng cách/số lượng thực tế (tránh cắt `list[:N]` chưa sort làm nhảy cóc đối tượng tạo kết quả giả).
- Quy trình nghiệm thu đa tầng đầy đủ đã được chuẩn hóa tại skill `revit-addin-acceptance-testing`.

## 5. Kiểm thử phủ 100% tùy chọn Popup đa dự án & Lưu file Revit an toàn (bài học 2026-12-10)

- **Chống tuyệt đối bệnh "vá riêng model lỗi / test lặp 1 cấu hình":** Mọi lỗi anh phát hiện trên 1 dự án đều phải xem là lỗi hệ thống; nghiệm thu sống phải xóa sạch dữ liệu cũ trong RAM, phủ **100% mọi tùy chọn popup UI** xuyên suốt bộ dự án mẫu, tự chủ sửa gốc & chạy hồi quy lại trong phiên, và xuất báo cáo PDF (đúng 1 trang / dự án, vẽ từ tọa độ Solid thật, tự soi mắt từng trang) trước khi bàn giao.
- **Lưu file `.rvt` khi anh yêu cầu `(save)` trước khi đóng Revit:** `pyrevit agent run --mode=query` mở sẵn `TransactionGroup` nên Revit API chặn `doc.Save()`; hãy dùng MCP `765T Flow` (`file_save_document`) theo từng `documentKey`, xác nhận `SAVE_SUCCEEDED`, `modified = false` và kiểm tra timestamp trên đĩa trước khi đóng Revit.
- **Xử lý tiến trình Revit 2025 zombie sau khi tắt cửa sổ:** Đôi khi sau khi đã Save và đóng hết cửa sổ Revit, `Revit.exe` vẫn kẹt lại đúng 1 thread thoát (`Threads.Count <= 2`, `MainWindowHandle == 0`, đã ngắt khỏi `pyrevit agent status` và `flow_list_instances`) nhưng vẫn giữ khóa file `.rvt` khiến cửa sổ Revit khác mở bị `InternalException`. Chỉ dọn tiến trình zombie khi đã kiểm chứng file `.rvt` đã lưu mới trên đĩa, `MainWindowHandle == 0`, và tiến trình đã không còn trong danh sách sống của `pyrevit agent` / `765T Flow`.
- **Bảng khối lượng công thức sống trong Revit không cần add-in:** Key Schedule (`IsKeySchedule = true`) không hỗ trợ Calculated Value và Revit 2025 API không có `AddCalculatedField()`. Khi cần anh sửa tay `SỐ LƯỢNG CẤU KIỆN` (hoặc số thanh/chiều dài/mối nối) và tự nhảy khối lượng trên mọi máy, dùng bảng `Detail Items` thường (`IsItemized = true` cho bảng `01`, `IsItemized = false` cho bảng `02`) kết hợp công thức gắn trực tiếp trong các family `Nexus_QC_*` qua `FamilyManager.SetFormula` (file Shared Parameter tạm bắt buộc CRLF `\r\n`, dùng `SpecTypeId.Number` cho khối lượng và `not(x > ...)` thay cho `<=`).
- **Revit 2025 xóa Family cũ kèm sub-element nội bộ:** `Document.Delete(family)` có thể kéo theo phần tử nội bộ thuộc `OST_PreviewLegendComponents (-2000576)` (tương tự `-2000575`, có `OwnerViewId == InvalidElementId`); bộ lọc an toàn chống xóa dây chuyền cần nhận diện đúng loại sub-element vô hại này để tránh rollback giả khi đổi chế độ gom/tên Family.
