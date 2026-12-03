---
name: revit-pyrevit-open-models
description: >-
  Mở một hoặc nhiều file dự án Revit (.rvt) thành tab hiển thị thật trong đúng cửa sổ Revit mục tiêu
  (kèm tùy chọn chuyển View 3D, lọc hiển thị IsolateElementsTemporary và ZoomToFit) thông qua pyRevit Agent CLI.
  Nếu máy mới chưa cài pyRevit (>= 7.1 có agent host), tự động tải trực tiếp từ repo chính thức
  pyrevitlabs/pyRevit, cài đặt per-user và cấu hình [agent] enabled=true, policy="auto".
  Dùng khi anh yêu cầu mở file Revit, mở lại các model gần đây/hôm qua vào tab Revit đang trống,
  hoặc mở nhiều project kèm ẩn/hiện cấu kiện trên View 3D.
---

# Mở File Revit Thành Tab Hiển Thị Qua pyRevit Agent (`revit-pyrevit-open-models`)

## 1. Khi nào dùng skill này (phân biệt với 765T Flow)

| Công cụ | Cách mở file | Khi nào dùng |
| :--- | :--- | :--- |
| **pyRevit Agent** (`pyrevit agent run --revit=<PID>`) | Gọi `uiapp.OpenAndActivateDocument(path)` trực tiếp trên UI thread của đúng cửa sổ Revit (`PID`) → **hiện tab thật trên giao diện**, chuyển View 3D, `IsolateElementsTemporary`, `ZoomToFit`. | Khi anh yêu cầu **mở file / mở lại nhiều model lên giao diện Revit** (đặc biệt vào cửa sổ Revit đang trống khi có 2+ cửa sổ Revit chạy song song). |
| **MCP 765T Flow** (`document_open_background_read`) | Mở ngầm `OpenDocumentFile` trong RAM (`IsActive = false`), **không tạo tab hiển thị** và có thể khóa không cho mở tiếp trên UI. | Chỉ dùng để đọc dữ liệu ngầm/kiểm thử headless, **không dùng** khi anh cần xem trực tiếp trên màn hình Revit. |

> **Không dùng** `Start-Process "<file.rvt>"` (Windows DDE) vì khi chạy 2+ cửa sổ Revit hoặc lệch quyền Admin/UIPI, DDE sẽ bị chặn hoặc đẩy nhầm sang cửa sổ dự án khác.

---

## 2. Bước 0 — Kiểm tra & Tự động cài pyRevit Agent (cho máy mới)

1. Tìm `pyrevit.exe` trên máy:
   ```powershell
   $pyrevit = "$env:APPDATA\pyRevit-Master\bin\pyrevit.exe"
   if (-not (Test-Path $pyrevit)) {
       $cmd = Get-Command pyrevit -ErrorAction SilentlyContinue
       if ($cmd) { $pyrevit = $cmd.Source }
   }
   ```
2. Kiểm tra phiên bản có hỗ trợ `agent`:
   ```powershell
   & $pyrevit agent status --json
   ```
3. **Nếu máy chưa có pyRevit hoặc thiếu subcommand `agent`:** chạy script cài tự động đi kèm skill (tải trực tiếp bản phát hành mới nhất từ repo chính thức `https://github.com/pyrevitlabs/pyRevit/releases/latest`, dùng gói per-user `pyRevit_*_signed.exe` không cần quyền Admin, tự bật `[agent] enabled = true` + `policy = "auto"` và gắn vào Revit đã cài):
   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\.hieuvq-skill\skills\revit-pyrevit-open-models\scripts\install-pyrevit-agent.ps1"
   ```
   - **Lưu ý sau khi cài mới lần đầu:** Revit đang chạy trước lúc cài sẽ chưa nạp `pyRevit.addin`. Cần đóng và mở lại cửa sổ Revit đó 1 lần (luôn hỏi anh trước nếu có file chưa lưu) để `pyrevit agent status --json` nhận diện được `PID`.

---

## 3. Bước 1 — Xác định đúng PID cửa sổ Revit & danh sách file cần mở

1. **Liệt kê toàn bộ phiên Revit có pyRevit Agent:**
   ```powershell
   & "$env:APPDATA\pyRevit-Master\bin\pyrevit.exe" agent status --json
   ```
2. **Soi từng `PID` để chọn đúng cửa sổ mục tiêu** (tuyệt đối không đoán mù khi có ≥ 2 cửa sổ Revit):
   ```powershell
   & "$env:APPDATA\pyRevit-Master\bin\pyrevit.exe" agent context --revit=<PID>
   ```
   - Cửa sổ trống sẽ có `"open_documents": []`.
   - Ghi nhớ `PID` mục tiêu và **luôn truyền `--revit=<PID>`** ở mọi lệnh sau để không đụng cửa sổ dự án khác.
3. **Khi anh yêu cầu "mở lại các model hôm qua / gần đây":** đọc danh sách `[Recent File List]` trong `Revit.ini` (chỉ đọc):
   ```powershell
   Get-Content -LiteralPath "$env:APPDATA\Autodesk\Revit\Autodesk Revit 2025\Revit.ini" -Encoding Unicode |
       Select-String -Pattern "File\d+=" | Select-Object -First 15
   ```
   - Kiểm tra `Test-Path` từng file trước khi chạy.

---

## 4. Bước 2 — Mở 1 hoặc nhiều model & lọc View 3D (nếu yêu cầu)

Sử dụng script chuẩn đi kèm skill `scripts/open_models_template.py` (IronPython 2.7 — tương thích engine mặc định `IPY2712PR` của pyRevit):

1. Tạo file JSON đầu vào (hoặc truyền inline `--inputs`) chứa danh sách model cần mở, ví dụ:
   ```json
   {
     "models": [
       {
         "label": "CV_DH27",
         "path": "H:\\My Drive\\...\\QNPL-iDECO-DD-BR-M3-CV_DH27_KM13+429.rvt",
         "activate_3d": true,
         "isolate_families": ["KCPT_DAM_I_CANG SAU_33M", "KCPT_DAM_I_TVK"],
         "zoom_to_fit": true
       }
     ]
   }
   ```
   - Nếu chỉ cần mở model mà **không lọc ẩn/hiện**, để `"isolate_families": []`.
   - Nếu cần ẩn hết chỉ giữ một số Family trên View 3D, truyền danh sách tên Family chính xác (không phân biệt hoa thường) vào `isolate_families`.
2. Gọi `pyrevit agent run` với **`--mode=query`** và **`--revit=<PID>`**:
   ```powershell
   & "$env:APPDATA\pyRevit-Master\bin\pyrevit.exe" agent run `
       "$env:USERPROFILE\.hieuvq-skill\skills\revit-pyrevit-open-models\scripts\open_models_template.py" `
       --mode=query --revit=<PID> --timeout=600 `
       --inputs="<JSON_OR_CONFIG_PATH>" `
       --title="Open Revit Models"
   ```
   - **Tại sao dùng `--mode=query` khi cửa sổ Revit đang trống?** Vì `pyrevit agent --mode=modify` đòi phải có sẵn `ActiveDocument` trước khi chạy (`Error: A modify run requires an active document.`). Khi chạy `--mode=query`, script vẫn gọi được `uiapp.OpenAndActivateDocument(path)`, tự động đóng hộp thoại `TaskDialog_Unresolved_References` (link thiếu), chuyển View 3D và chạy `Transaction` ngắn chỉ cho `IsolateElementsTemporary` (trạng thái hiển thị tạm, không đổi dữ liệu mô hình).
   - **Lưu ý về exit code:** Khi script thực hiện `IsolateElementsTemporary` trên nhiều document vừa mở trong `--mode=query`, pyRevit có thể ghi cảnh báo `other_document_modified` (`rolled_back: false`) ở phần cuối nhưng **toàn bộ tab vẫn giữ nguyên trạng thái đã mở và đã Isolate**. Luôn đọc JSON `output` trả về và kiểm tra lại bằng bước 3.

---

## 5. Bước 3 — Xác nhận sau khi mở

Kiểm tra lại danh sách tab thực tế đang mở trên đúng `PID` mục tiêu (và xác nhận cửa sổ Revit khác không bị ảnh hưởng):
```powershell
& "$env:APPDATA\pyRevit-Master\bin\pyrevit.exe" agent context --revit=<PID>
```
Báo cáo rõ cho anh: bảng từng model (tên file, View 3D đang bật, số cấu kiện đã giữ lại nếu có Isolate, trạng thái thành công/lỗi).

---

## 6. Ràng buộc an toàn bắt buộc

- **Tuyệt đối không gọi `doc.Save()`** hoặc ghi đè file `.rvt` gốc.
- **Luôn dùng `Temporary Isolate`** (`IsolateElementsTemporary`) khi anh yêu cầu ẩn tạm các cấu kiện khác — anh có thể bấm `HR` để hiện lại toàn bộ mô hình bất cứ lúc nào.
- **Luôn khóa `--revit=<PID>`** vào đúng cửa sổ Revit mục tiêu; không bao giờ chạy lệnh không có `--revit` khi đang mở nhiều cửa sổ Revit.
- **Không lưu đường dẫn dữ liệu dự án khách hàng** cố định vào skill này; truyền danh sách file động theo từng phiên làm việc.
