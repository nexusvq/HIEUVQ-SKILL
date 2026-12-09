# Cấu hình DV

## Tệp đi kèm

| Tệp | Vai trò |
|---|---|
| `assets/dv.json` | Thứ tự, tiêu đề và bề rộng cột. Tổng hợp theo D ≤ 10, 10 < D ≤ 18 và D > 18. Mặc định dàn 3 cột từ trên xuống, tag canh trái, nét thanh đỏ, hình chiếu theo mặt chính cho đai gần phẳng và duỗi thẳng thép theo tuyến. |
| `assets/families/RebarDetail.rfa` | Detail Item 2D. Hai Generic Annotation lồng `Text_Top` và `Text_Bot` đặt số đo hai phía nét thép. |
| `assets/families/RebarDetailTag.rfa` | Detail Item Tag. Đọc `TextTag` để hiện số hiệu, đường kính và L hoặc Ltb. |
| `assets/DV-Shared-Parameters.txt` | Bộ Shared Parameters do Revit tạo, có 3 nhóm `Quy cách`, `Bảng thép`, `Tổng hợp`. |
| `assets/tool/` | Rebar shape 1.7 cho Revit 2025, .NET 8, x64. |
| `scripts/install-dv.ps1` | Cài add-in, hai family, template JSON và file tham số cho người dùng hiện tại. |

## Cài đặt

Giải nén cả thư mục `dv`. Đặt thư mục đó vào kho skill của công cụ AI. Khi Revit 2025 đã đóng, mở PowerShell trong thư mục và chạy `pwsh -File scripts/install-dv.ps1`. Script dùng manifest add-in đang có nếu đúng ID. Với máy cài lần đầu, script đăng ký Rebar shape trong Revit 2025. Mở Revit qua ribbon **Nexus Tool → Cốt thép → Rebar shape**.

## Khai báo trong Revit

1. Chọn phạm vi theo thép đang chọn, view hiện tại hoặc toàn project. Tích Partition cần xuất. Nếu gom theo cấu kiện, chọn tham số văn bản của mô hình. Thiếu giá trị nhóm thì dùng Partition.
2. Chọn mẫu **DV** nếu cần cả hai bảng khối lượng. Chọn chiều dàn, số cột, canh tag và cách ghi đoạn cong theo hồ sơ.
3. Thanh free-form chạy theo tuyến cong nhẹ được duỗi thẳng trên hình. Số đo lấy theo tim thép. Ghi kích thước, bán kính, góc và chiều dài móc trực tiếp cạnh hình thanh. Dùng dấu `~` giữa hai giá trị biến thiên. Thể hiện số đo nối bằng ký hiệu gọn trên hình. Các bảng số liệu vẫn giữ thông tin nối. Khai báo nguồn nối từ dữ liệu mô hình, tham số project, bảng nối được duyệt hoặc chiều dài phôi. Chiều dài phôi và nối theo đường kính là dữ liệu của dự án. Chỉ tính bổ sung phần chồng chưa có trong hình học. Ghi chú ghi `CHỒNG NỐI` hoặc `ỐNG NỐI` tùy loại.
4. Đọc danh sách, kiểm tra số lượng và các ngoại lệ rồi xuất. Với thanh biến thiên, bảng lấy chiều dài trung bình một thanh. Hai Key Schedule ghi số lượng ở thời điểm xuất. Xuất lại cùng tên và phạm vi để cập nhật.

## Shared Parameters

- **Quy cách** có một `TextTag` kiểu Text ở Type, GUID `ce534b27-380b-4b10-8065-fae689540cc0`. Nhãn đoạn trong family đọc giá trị `Length` dạng text của annotation lồng. Tag chính đọc `TextTag`.
- **Bảng thép** có 12 trường gồm cấu kiện, số hiệu, đường kính, bán kính uốn, số lượng, chiều dài một thanh, số mối nối, chiều dài mối nối, tổng chiều dài, khối lượng đơn vị, tổng khối lượng và ghi chú.
- **Tổng hợp** có tên cấu kiện, tổng kg và 8 trường khối lượng cho các dải đường kính cấu hình được. DV dùng 3 dải đầu.
- Add-in có sẵn bản tham số đồng nhất với tệp TXT. Add-in gán các trường bảng dưới dạng Instance Parameter cho category Detail Items khi xuất và trả lại đường dẫn Shared Parameters trước đó. Không cần nạp tay khi dùng add-in. Khi một bảng Key Schedule khác trong cùng mô hình đang dùng bộ trường chuẩn, lần xuất tiếp theo dùng bộ tên dễ đọc như `DV 2 - Số hiệu thép`. Bộ bổ sung lấy GUID cố định từ GUID chuẩn và số thứ tự. Xuất lại giữ bộ đã cấp. Với API độc lập, dùng GUID có sẵn, kiểm tra đúng category, kiểu dữ liệu và đơn vị.
- Tạo mẫu trình bày mới bằng JSON có mã riêng. Các ngưỡng đường kính tăng dần và ngưỡng cuối để trống. Không đổi GUID, kiểu dữ liệu hoặc đơn vị của trường hiện có khi chỉ thay bố cục.


