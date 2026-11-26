---
trigger: model_decision
description: >-
  Quy ước hình học bắt buộc cho Dynamo, Python và Revit add-in khi rải phần tử theo phương xiên, độ dốc,
  mirror qua mái đối diện, xuất FamilyInstance (cấm DirectShape) và xử lý tham số hình học động.
---

# Quy Ước Hình Học Dynamo & Rải Phần Tử Xiên (Shared Rule)

> **Phạm vi:** Dùng chung toàn máy cho mọi graph Dynamo, script Python và Revit add-in có bài toán rải theo phương xiên/độ dốc hoặc mirror mái đối diện.
> **Nguồn chuẩn hóa:** Trích xuất trực tiếp từ `D:\HIEUVQ\dynamo\AGENTS.md`.

---

## 1. Kích thước rải chính xác trong hệ chiếu cục bộ

- Khoảng cách người dùng nhập (bước rải, cách đầu, cách cuối, khoảng cách gối) là **kích thước chiếu cần đạt chính xác** trong hệ hình học cục bộ của kết cấu.
- Luôn lấy phương chuẩn và hệ số chiếu từ **hình học thực** của các cạnh/đường đã chọn — không dùng `Global X/Y`, tọa độ VN2000, góc làm tròn hay tên parameter cố định làm nguồn đặt point chính.
- Với `r` là vector đơn vị XY của cạnh chuẩn (VD: Cạnh 1) và `u` là vector đơn vị 3D của đường rải (Cạnh 3/4):
  - `q = abs(u.X * r.Y - u.Y * r.X)` (số mm kích thước chiếu đạt được khi đi 1 mm dọc đường rải 3D).
  - Lập toàn bộ lịch rải trong hệ chiếu: `D = Cách đầu + n * Khoảng cách`, rồi mới quy đổi sang chiều dài trên đường 3D bằng `D / q` khi tạo point.
- Chỉ dùng epsilon rất nhỏ (khuyến nghị tối đa `0.01 mm`) chống sai số floating-point; không dùng dung sai để coi `599` là `600`.
- Nếu chiều dài chiếu thực tế không thỏa `Cách đầu + n * Khoảng cách + Cách cuối`, báo rõ phần dư hoặc yêu cầu chọn quy tắc phân phối — không âm thầm làm tròn.

## 2. Parameter, Hệ trục & Mirror

- Các parameter như `A XÉO`, `I_T`, `I_D` chỉ dùng để xoay Family, hiển thị, kiểm tra hoặc dự phòng khi thiếu hình học — không thay hệ số chiếu hình học thật.
- **Mirror mái đối diện:** Thực hiện trong **hệ trục cục bộ** lấy từ kết cấu/cạnh đã chọn (không theo Global X/Y). Mirror đổi station sang phía mái còn lại nhưng giữ nguyên tọa độ hàng (không biến thành mirror Cạnh 3 sang Cạnh 4).
- **Thứ tự xử lý bắt buộc:**
  1. Sinh toàn bộ point phía thứ nhất
  2. Mirror phía đối diện (nếu bật)
  3. Gộp và loại trùng
  4. Tạo toàn bộ Family
  5. Xoay Family
  6. Cut cuối cùng

## 3. Đầu ra Revit & Tham số hình học động

- **Tuyệt đối không tạo `DirectShape`** (kể cả đầu ra tạm). Solid Dynamo chỉ là hình học trung gian; kết quả lưu trong Revit phải là `FamilyInstance` quản lý được (category, material, parameter, cập nhật đúng ownership không tạo trùng).
- **Tham số hình học động:** Cho phép thay đổi Family Type từ input trước khi lấy geometry mà không bắt người dùng Edit Family thủ công. Giá trị chiều dài nhập bằng `mm` phải đổi sang internal unit Revit qua `UnitUtils` trước khi `Parameter.Set`. Đọc danh sách parameter thực từ Family (không hard-code), và dùng bản sao hoặc khôi phục giá trị gốc để không làm thay đổi các type/instance khác trong project.

## 4. Kiểm thử tối thiểu

- Kiểm cả phương `90°` và ít nhất 1 phương xiên khác `90°`.
- Đo lại trong hệ chiếu cục bộ: bước `1000` phải đúng `1000`, mép `600` phải đúng `600` trong sai số máy tính.
- Xác nhận đúng chuỗi `Point → Mirror → Family → Rotation → Cut` trước khi bàn giao.
