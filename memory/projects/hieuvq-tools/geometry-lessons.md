# Bẫy Hình Học, UI DPI & Revit API Đã Gặp (`HIEUVQ.Tools`)

> **Phạm vi:** Project `HIEUVQ.Tools` — danh sách các bẫy thực tế đã gặp trên model/máy thật để mọi AI tránh lặp lại.

---

## 1. Bẫy hình học Revit Native

- **Mặt cong / mối nối phẳng–vồng (BMC v14 → v15):** Giao tia đứng với `PlanarFace` hoặc mặt cong mà không giới hạn vòng biên kín trên XY có thể nhận nghiệm của phần kéo dài qua mối nối. Phải lọc bằng vòng biên từ endpoint curve thật theo `Edge.IsFlippedOnFace` và chạy `tools/DeckRoofSourceChecks`.
- **Lọc mép trên dầm I có bậc (BMC 18/11):** Lọc cũ lấy cực trị ngang trong dải cao độ 150 mm đã bám nhầm mép gờ thấp hơn ~80 mm. Luôn ưu tiên lọc mái trên liên tục và cạnh dọc thật cao hơn trước khi nhận cạnh bổ sung.
- **Suy mặt cong từ 2 endpoint / polygon chiếu:** Không bao giờ suy độ vồng/dốc dọc từ 2 đầu mút hoặc lấy bbox tessellation để loại cạnh; phải dùng full positive-weight control hull và giao mặt native có trim.
- **Đối chiếu mặt cong fixed-profile (15/11):** Scalar diện tích tích phân không đủ làm chứng cứ duy nhất; phải đối chiếu đầy đủ định nghĩa Hermite (kèm chain rule affine UV & 2 cờ hướng) và trim loop Line/Hermite/NURBS.
- **Snapshot `SketchPlane` sau `NewLoftForm` (24/10):** Không đọc plane input sau khi đã gọi `NewLoftForm`; phải chụp `CaptureLoftInput` trước khi gọi lệnh.
- **Mố Preview 3D offset X/Y:** Phải biến đổi qua hệ trục cụm của từng bệ giống kết quả đặt thật, không tịnh tiến theo trục project hoặc xoay translation hai lần; đổi trục nguồn phải tính lại yaw (không dùng yaw cache cũ).

## 2. Bẫy Revit API & Flow Runtime

- **`FamilyInstance.Host == null` ở WorkPlaneBased:** Không suy ra thiếu Level hay tự rehost; phải kiểm riêng cả `Host` lẫn `HostFace` và giữ trạng thái gốc qua Commit.
- **Cập nhật Family sau `LoadFamily`:** ID bản định nghĩa Family có thể thay đổi trong reload; phải đối chiếu snapshot bằng tên/document/category/placement/ownership và giữ nguyên ID/UniqueId instance & Type.
- **Vòng đời Family tạm:** Không gọi `Document.Equals`/`Contains`/`Remove` hay đọc property sau `Close()`; dùng `ReferenceEquals` và đóng con trước cha không lưu.
- **MCP 765T Flow query `Dimension`:** Exact class `Dimension` không bao gồm `LinearDimension`; kết quả `0` không chứng minh Family không có dimension.
- **Phân loại `CategoryType.Model`:** Bao gồm cả tài nguyên (`Material`, `PropertySetElement`, `AppearanceAssetElement`); phải lọc theo API type chứ không suy là phần tử dựng hình.

## 3. Bẫy WPF UI & Build

- **Mất 1px viền đáy ở DPI 125% (bài học Mố):** `Height=33` + `Margin=0,3,8,3` vẽ `33.6` nhưng bị clip `32.8` làm mất 1px đáy. Luôn kiểm `LayoutClip` của owner/ancestor và `PopupRoot/HWND` trên DPI thật; không bật `AppContext` switch toàn Revit để chữa UI.
- **Dấu gạch dưới `_` trong header WPF:** WPF mặc định diễn giải `_` thành phím tắt (AccessKey) nên nuốt mất dấu `_` của tên parameter; luôn dùng `TextBlock` literal.
- **Khóa DLL khi Revit chạy:** `FileAccess.Read` + `FileShare.None` vẫn qua được mapped image; phải kiểm bằng handle `ReadWrite` + `FileShare.None` (không ghi).
