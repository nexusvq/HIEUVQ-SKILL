# Đối chiếu & Nghiệm thu Mố, Tường cánh, LBH và Chốt neo dầm

> Tài liệu tham chiếu dùng chung cho `revit-bridge-inverted-t-modeling`. Mọi số lượng, cao độ, góc xiên, góc vát và kích thước cấu kiện phải đọc từ hồ sơ và mô hình của từng dự án — không áp mặc định từ một dự án cũ.

---

## 1. Bảng chốt nguồn trước khi lấy kích thước

Trước khi đọc số đo hoặc chỉnh bất kỳ cấu kiện mố nào, lập bảng đối chiếu nguồn theo từng hạng mục:

| Hạng mục | Bản CAD điều chỉnh (tên bản vẽ / phiên bản / mặt cắt) | Mốc cao độ bệ–thân–đỉnh trên CAD | Tài liệu Revit đang mở (đúng file, phiên bản, instance) | Sai khác & Quyết định áp dụng |
| :--- | :--- | :--- | :--- | :--- |
| Thân mố, bệ mố, tường đỉnh | Mặt bằng + cắt dọc/ngang tương ứng | Ghi rõ mốc bệ & đỉnh mố | Xác minh đúng file đang mở | Chốt nguồn thắng cuộc nếu lệch phiên bản |
| Tường cánh (từng bên/mố) | Bản vẽ mố mới nhất có hiệu lực | Đối chiếu bệ thực vs CAD | Đọc từ Solid thực từng cánh | Chốt ưu tiên khi bệ thực khác bản vẽ |
| Gờ lan can, LBH, bó vỉa, KCG | Mặt bằng + A–A / B–B / C–C | Cao độ hoàn thiện mố–nhịp | Kiểm family nhịp & mố hiện hữu | Tách phạm vi tường đỉnh và sau tường đỉnh |
| Chốt neo dầm / neo bản dẫn | Mặt bằng bố trí + chi tiết cấu tạo | Cao độ đỉnh mố từng khe | Đọc Solid đầu dầm & đá kê gối | Chốt phương án khác CAD với anh trước khi đặt |

> **Cảnh báo phiên bản tài liệu:** File DWG đang mở và file RVT có tên gần giống vẫn có thể thuộc khác phiên bản thiết kế hoặc khác mốc cao độ bệ/thân. Luôn kiểm tra chính xác tài liệu Revit đang hoạt động và so mốc cao độ bệ–thân thực trong model với bản CAD trước khi chốt kích thước.

---

## 2. Hệ quy chiếu chung & tách kích thước theo phương xiên

1. **Đối chiếu đồng bộ mặt bằng và mặt cắt:** Luôn kiểm chéo **Mặt bằng** cùng các mặt cắt liên quan (**A–A, B–B, C–C**, phân tách rõ mặt cắt trong phạm vi tường đỉnh với mặt cắt sau tường đỉnh dọc tường cánh).
2. **Dùng chung một gốc local cho mỗi mố:** Chọn hệ tọa độ cục bộ `(ds, u, z)` gắn vào các mặt bê tông đo trực tiếp từ Solid thực:
   - Mốc `ds = 0`: mặt trước tường đỉnh (hoặc tim khe co giãn) và mốc **mặt lưng tường đỉnh** (`ds_lưng`).
   - Mốc `u = 0`: mặt chuẩn ngoài/trong của gờ hoặc mép mặt cầu.
   - Mốc `z`: cao độ mặt hoàn thiện hoặc đỉnh bệ/đỉnh mố thực tế tại đúng mặt cắt.
3. **Tách rõ 3 hệ kích thước trên cầu xiên:**
   - **Vuông góc đường xiên / tường đỉnh (`L_perp`):** bề dày tường đỉnh, bề rộng khe co giãn, chiều rộng bậc kê/bản đệm.
   - **Dọc chiếu theo trục cầu / trục dầm (`L_s = L_perp / cos(skew)`):** chiều dài tường cánh, chiều dài gờ/LBH/bó vỉa dọc cầu, bước rải khoang lan can.
   - **Dọc theo cạnh xiên (`L_skew`):** chiều dài khe co giãn, tấm phủ hoặc bó vỉa chạy dọc đường xiên.
   - Không trộn lẫn số đo chiếu dọc với số đo vuông góc xiên khi nhập tham số Family hoặc dựng Solid.

---

## 3. Kiểm tra từng tường cánh (điều kiện theo hồ sơ)

Đo độc lập **từng tường cánh** (mỗi mố, từng phía trái/phải, phía xe chạy và phía LBH) trực tiếp từ hình học Solid thực:

- **Vị trí chân cánh so với bệ mố:** Đo tọa độ mép sau chân cánh (`ds_foot`), độ lệch so với mép sau bệ mố và khoảng cách tính từ mặt lưng tường đỉnh.
- **Kích thước đứng & đoạn vát:** Đo đủ 4 đại lượng cho từng cánh — **cao độ/chiều cao cổ đáy** trên đỉnh bệ, **chiều cao đầu đứng** ngoài cùng, **chiều dài & độ rơi đoạn vát**, và **độ dốc dọc thực** của mặt cầu/tuyến trong model.
- **Không mặc định đối xứng hay cố định một góc vát:**
  - Chỉ đặt tham số đối xứng 2 bên (bề rộng LBH, cao độ lề, cao độ hạ đỉnh cánh) khi mặt cắt ngang hồ sơ thật sự đối xứng. Với cầu bất đối xứng (VD cầu đôi một bên xe chạy, một bên LBH), khai báo riêng từng phía theo đúng mặt cắt.
  - Chỉ giữ một góc vát cố định (VD 45°) khi cao độ bệ thực tế, chiều dài tường cánh, chiều cao cổ đáy và đầu đứng cùng thỏa mãn hồ sơ. Nếu bệ mố trong model ở mốc cao độ khác bản vẽ mới khiến việc ép một góc vát làm hụt cổ đáy hoặc lệch đầu đứng, đối chiếu lại bản vẽ mốc bệ gốc và chốt phương án điều chỉnh với anh.

---

## 4. Gờ lan can, lớp LBH theo vật liệu, hoàn thiện & khe mố–nhịp

1. **Mặt kê gờ & phân tách phạm vi tường đỉnh / sau tường đỉnh:**
   - Kiểm tra cao độ và bề rộng mặt kê đáy gờ lan can trên cả tường đỉnh và tường cánh.
   - Nếu mặt cắt CAD **sau tường đỉnh** (VD nền đắp, lớp đá dăm đệm, bó vỉa đúc sẵn kèm móng đổ tại chỗ) khác với cấu tạo **trên tường đỉnh / phần nhịp** (VD bản bê tông/tấm đan), tách rạch ròi tại mạch lưng tường đỉnh thay vì kéo nguyên family nhịp suốt tường cánh.
2. **Tách lớp LBH đúng vật liệu:** Mô hình hóa riêng từng lớp hoàn thiện (gạch/đá lát, vữa đệm, đá dăm đệm, nền đắp, bê tông bó vỉa/móng) bằng vật liệu tách biệt để không làm sai lệch khối lượng bê tông và ván khuôn.
3. **Cao độ hoàn thiện & liên tục qua khe mố–nhịp:**
   - Kiểm tra đồng phẳng bề mặt hoàn thiện, góc vát bó vỉa, mặt gờ lan can và các tấm trượt/tấm thép chụp khe co giãn giữa phía mố và phía nhịp theo đúng độ dốc dọc/ngang thực.
   - Kiểm tra chiều xoay theo đường xiên và vị trí lọt của chi tiết khớp khe đầu lan can/bó vỉa để không nhô mặt ngoài hoặc cấn tấm chụp.
4. **Thứ tự Join, Void cục bộ & kiểm chất lượng Solid/Boolean:**
   - Thiết lập thứ tự `JoinGeometry` nhất quán (VD thân mố và khối bê tông khe co giãn cắt tường cánh; tường cánh cắt chân gờ lan can) để triệt tiêu chồng lấn thể tích.
   - Khi cần cắt khấc cho tấm chụp/tấm trượt hoặc bỏ phần thừa cục bộ trên cấu kiện dùng family chung của phần nhịp, ưu tiên `InstanceVoidCut` cục bộ (tắt tự cắt nội bộ trong family chứa Void) thay vì sửa định nghĩa family dùng chung.
   - Chạy kiểm tra **Boolean 3D `Intersect`** trên Solid thực cho toàn bộ cặp tiếp giáp trọng yếu (tường cánh ↔ thân mố / bệ mố / khối KCG / gờ / đá dăm; tấm chụp / khe LBH ↔ gờ / bó vỉa / gạch lát / khớp khe), mục tiêu **`0,000000 m³`** giao cắt ngoài ý đồ. Không thay thế kiểm Solid bằng `BoundingBox`.

---

## 5. Chốt neo dầm & đối chiếu bố trí thực tế

1. **Phân biệt rõ hạng mục:**
   - **Chốt neo dầm** (liên kết chống xô/kháng chấn giữa đầu dầm chủ và đỉnh mố/trụ) khác hoàn toàn với **thép/chốt neo bản dẫn (bản quá độ)** tại tường đỉnh về vị trí, kích thước, đường kính và vai trò chịu lực.
2. **Đọc đủ mặt bằng + chi tiết cấu tạo:**
   - Xác định rõ từng mố/trụ dùng loại **cố định** hay **di động**, cùng đủ thành phần cấu tạo theo hồ sơ: đường kính và chiều dài chốt, chiều sâu ngàm và đoạn nhô, kiểu ống lồng (tròn hay ôvan/rãnh trượt) và phương xoay trục dài, vật liệu chèn, hốc tạo sẵn.
3. **Khi số dầm hoặc khe dầm thực không khớp CAD:**
   - Đọc trực tiếp **Solid dầm chủ** và tọa độ **điểm đầu dầm / hốc khe thực** trong model; không rải theo khoảng cách danh nghĩa trên bản vẽ.
   - Kiểm tra **trục lỗ/ống** (độ thẳng đứng hoặc góc đặt của chốt; trục dài ống trượt song song phương chuyển vị dọc cầu) và đọc **cao độ đỉnh mố thực tế riêng tại từng khe** (xét đủ dốc ngang/dốc dọc).
   - **Chốt phương án trước khi áp dụng:** Nếu phải thay đổi số lượng, bỏ bớt vị trí không có hốc dầm phù hợp hoặc chọn quy tắc bố trí khác CAD, trình bày ngắn các phương án và **xin xác nhận của anh trước khi đặt vào model**.
4. **Bóc tách đối soát & kiểm va chạm dầm/gối:**
   - Báo cáo luôn tách rõ theo từng mố/trụ: **Số dự kiến (CAD) | Số đã đặt | Số bỏ/điều chỉnh | Lý do cụ thể**.
   - Kiểm tra Boolean 3D với toàn bộ dầm chủ, dầm ngang đầu nhịp, đá kê gối và gối cầu; **phân biệt rõ vùng ngàm / hốc chèn dự kiến** (giao có chủ đích với thân/đỉnh mố theo cấu tạo) với **cấn ngoài ý đồ** vào dầm, đá kê gối hoặc gối cầu (`0,000000 m³`).
   - Không biến số đếm, quy tắc số chốt/khe, cao độ hay kích thước của một phương án dự án thành giá trị mặc định trong skill.
