# Nghiên Cứu 2 Bệnh Trọng Điểm Mekong Rynan & Lộ Trình 8 Nhiệm Vụ Đồng Hành Vụ Lúa (Happy Path Demo)

- **Phạm vi:** Luồng A (Nông học & Dữ liệu thực tế), cung cấp kịch bản Happy Path chuẩn mực từ gieo đến gặt cho **Luồng B (Demo Pack 365 ngày)** và **Luồng C (Today Companion App Logic)**.
- **Thửa ruộng thí điểm:** Thửa mẫu Trà Cú, tỉnh Trà Vinh (Vụ lúa Thu Đông / Đông Xuân, chu kỳ 90–95 ngày, giống OM5451 / Đài Thơm 8).
- **Nguyên tắc thiết kế:** Không over-engineering phức tạp, tập trung vào **Happy Path mạch lạc, khoa học, giàu cảm xúc và gắn liền với dữ liệu thực tế**.

---

## PHẦN I: NGHIÊN CỨU 2 BỆNH DỊCH TỄ TRỌNG ĐIỂM MEKONG RYNAN TẠI TRÀ CÚ

Tại vùng lúa huyện Trà Cú và tỉnh Trà Vinh, hệ thống giám sát sâu bệnh thông minh của **Rynan Technologies** phối hợp cùng **Chi cục Trồng trọt & BVTV Trà Vinh** tập trung phát hiện tự động 2 đối tượng nguy hiểm nhất:

### 1. Bệnh 1: Rầy Nâu (*Nilaparvata lugens*) & Bệnh Vàng Lùn - Lùn Xoắn Lá (RGSV/RRSV)
* **Bản chất khoa học:** 
  - Bệnh Vàng lùn và Lùn xoắn lá do 2 loại vi-rút *Rice Grassy Stunt Virus* (RGSV) và *Rice Ragged Stunt Virus* (RRSV) gây ra.
  - Vi-rút **không tự lây lan qua gió hay nước**, mà vector truyền bệnh duy nhất là **Rầy nâu**.
  - Giai đoạn mẫn cảm nhất: Lúa từ mạ đến đẻ nhánh rộ (ngày thứ 10 đến 35 sau sạ). Cây nhiễm bệnh ở giai đoạn này sẽ lùn tịt, không trổ bông được hoặc trổ nghẹn, gây mất mùa 100%.
* **Cách phát hiện của Mekong Rynan:**
  - Bẫy đèn thông minh AI sử dụng đèn bước sóng chuyên dụng dẫn dụ rầy trưởng thành vào ban đêm, camera AI tự động đếm số lượng và phân loại rầy nâu.
  - Thuật toán kích hoạt Happy Path: **Chỉ số đột biến tương đối $\text{Surge Ratio} \ge 3,5$** (mật độ rầy vào bẫy cao gấp 3,5 lần trung bình 7 đêm liền trước).
* **Kịch bản Happy Path trên App (Ngày 20–25 sau sạ - Giai đoạn Đẻ nhánh):**
  - **Sự kiện demo:** Bẫy đèn Rynan Tập Sơn ghi nhận đợt rầy di trú rộ ($\text{Surge Ratio} = 4,1$).
  - **Cảnh báo trên App:** Mức `khan` (Khẩn cấp) cho bệnh **Vàng lùn - Lùn xoắn lá**.
  - **Hành động đồng hành gợi ý:**
    1. *"Vạch gốc lúa kiểm tra mật số rầy cám tuổi 1–2."*
    2. *"Dâng mực nước ruộng lên 3–5 cm để che phủ gốc bẹ lúa, hạn chế rầy đẻ trứng."*
    3. *"Bảo vệ thiên địch (nhện ăn thịt, bọ xít nước); TUYỆT ĐỐI KHÔNG PHUN THUỐC TRỪ SÂU PHỔ RỘNG trước 40 ngày sau sạ (tránh làm bùng phát dịch rầy tái phát theo nguyên lý IPM)."*
    4. *"Vụ tới luân canh sang Đậu xanh/Bắp để cắt đứt hoàn toàn nguồn thức ăn của rầy nâu."*

---

### 2. Bệnh 2: Bệnh Đạo Ôn (*Pyricularia oryzae*) — Đạo Ôn Lá & Đạo Ôn Cổ Bông
* **Bản chất khoa học:**
  - Do nấm *Pyricularia oryzae* gây ra, là bệnh hại kinh điển và tàn phá nặng nề nhất trên các giống lúa chất lượng cao (OM5451, Đài Thơm 8, Jasmine 85) tại Trà Vinh vào mùa mưa ẩm hoặc sáng sớm nhiều sương mù.
  - Hai thời điểm xung yếu:
    + **Đạo ôn lá:** Giai đoạn đẻ nhánh – làm đòng (ngày 35–45), tạo vết bệnh hình mắt én (thoi xám viền nâu), làm cháy khô tán lá.
    + **Đạo ôn cổ bông:** Giai đoạn trổ lẹt xẹt đến trổ đều (ngày 60–70), nấm tấn công ngay cổ giáp ranh bông lúa làm thối đen, gãy cổ bông, toàn bộ hạt bị lép trắng lửng.
* **Cách phát hiện của Mekong Rynan & Viễn thám:**
  - Trạm thời tiết thông minh Rynan tích hợp cảm biến ẩm độ lá (Leaf Wetness) và trạm vi khí hậu: Ghi nhận nhiệt độ mát $22 - 28^\circ\text{C}$, ẩm độ không khí $\text{RH} \ge 90\%$ kéo dài $\ge 3\text{ ngày}$ liên tục kèm sương mù buổi sáng.
* **Kịch bản Happy Path trên App (Ngày 60–65 sau sạ - Giai đoạn Trổ lẹt xẹt):**
  - **Sự kiện demo:** Trạm khí tượng ghi nhận 3 ngày sương mù, ẩm độ sáng sớm $94\%$, lúa đang trổ $5\%$.
  - **Cảnh báo trên App:** Mức `chuan_bi` nâng lên `khan` cho **Đạo ôn cổ bông**.
  - **Hành động đồng hành gợi ý:**
    1. *"Thăm đồng lúc sáng sớm, kiểm tra lá đòng và vết chấm kim đạo ôn."*
    2. *"TẠM NGƯNG HOÀN TOÀN PHÂN ĐẠM (Urê), không phun phân bón lá chứa đạm vì đạm kích thích nấm phát triển nổ cổ bông."*
    3. *"Phun thuốc ngừa đạo ôn cổ bông đợt 1 ngay khi lúa trổ lẹt xẹt 5% (phun vào chiều mát sau 15:00, không phun sáng sớm lúc lúa phơi màu)."*

---

## PHẦN II: LỘ TRÌNH 8 NHIỆM VỤ ĐỒNG HÀNH SUỐT VỤ LÚA (HAPPY PATH DEMO)

Để người dùng kéo thanh trượt Demo 365 ngày từ ngày gieo sạ đến ngày gặt, hệ thống lần lượt bung ra **8 nhiệm vụ đồng hành thiết yếu**, bao quát toàn bộ quy trình canh tác thông minh:

| Mốc | Ngày sau sạ (Giai đoạn) | Tên nhiệm vụ đồng hành | Chỉ số kích hoạt (NASA / IoT Rynan) | Hành động gợi ý cho người nông dân | Tự kiểm vệ tinh / IoT |
| :---: | :---: | :--- | :--- | :--- | :--- |
| **1** | **Ngày 0–3**<br>(`nay_mam`) | **Sạ hàng né rầy & Rút ráo nước mặt** | Bẫy đèn Rynan rầy lắng xuống (`surge < 2.0`), kênh ngọt $< 1.0‰$, không mưa to. | Xuống giống tập trung theo lịch né rầy khuyến nông; tháo cạn nước mặt chỉ giữ ẩm rãnh để mầm bám rễ, tránh ốc bươu vàng cắn phá mầm. | Radar Sentinel-1: `field_water == false`, mặt ruộng ráo nước. |
| **2** | **Ngày 18–22**<br>(`de_nhanh`) | **Bón thúc đợt 2 theo bảng màu LCC & Cảnh báo rầy** | Bẫy đèn Rynan tăng nhẹ (`surge >= 2.0`), lúa đẻ nhánh rộ, màu lá vàng nhạt ($\text{LCC} < 4$). | Bón phân cân đối đạm–lân–kali theo bảng so màu lá LCC; **CẤM phun thuốc sâu ăn lá sớm** để bảo vệ thiên địch bọ xít nước và nhện ăn rầy. | HLS NDVI tăng trưởng đều ($\text{NDVI} \approx 0,40 - 0,55$). |
| **3** | **Ngày 30–35**<br>(cuối `de_nhanh`) | **Rút nước phơi ruộng nứt chân chim (AWD)** | Lúa đủ chồi hữu hiệu ($\text{GDD} \ge 500$), radar báo ruộng ngập nước, mặn kênh $< 1.0‰$. | Tháo cạn nước phơi ruộng 5–7 ngày đến khi nứt chân chim (kỹ thuật tưới ngập-khô xen kẽ AWD theo QĐ 4043) để rễ ăn sâu, giải độc hữu cơ $\text{H}_2\text{S}$, hạn chế chồi vô hiệu. | Radar Sentinel-1 xác nhận: Ruộng rút nước (`water_down`). |
| **4** | **Ngày 40–45**<br>(`lam_dong`) | **Bón đón đòng tim đèn 1mm & Cảnh báo Đạo ôn lá** | Thời gian $\text{TGST} - 50\text{ ngày}$; trạm Rynan báo $\ge 3\text{ ngày}$ sương mù ẩm $\ge 90\%$. | Xé bẹ lúa kiểm tra tim đèn $1\text{ mm}$ để bón phân đón đòng (tăng Kali, giảm Urê); thăm đồng kiểm tra vết chấm kim đạo ôn lá, phun chiều mát nếu có vết bệnh. | Nhiệt tích lũy $\text{GDD} \ge 680$; HLS NDVI đạt đỉnh tán. |
| **5** | **Ngày 60–65**<br>(`tro_bong`) | **Đóng cống trữ nước ngọt & Phòng đạo ôn cổ bông** *(CAO TRÀO DEMO)* | Mặn cống Cần Chông $\ge 1.0‰$ (QĐ 829); trạm khí tượng báo độ ẩm cao lúc lúa trổ $5\%$. | **Đóng kín cống ngăn mặn**, bơm nước ngọt từ ao/kênh nội đồng vào ruộng giữ $3–5\text{ cm}$; phun ngừa đạo ôn cổ bông đợt 1 khi lúa trổ lẹt xẹt (sau 15:00). | Cống Cần Chông chuyển trạng thái `DONG_CONG_NGAN_MAN`. |
| **6** | **Ngày 70–75**<br>(cuối `tro_bong`) | **Giữ nước mát ruộng khi trổ gặp sốc nhiệt $\ge 35^\circ\text{C}$** | NASA POWER dự báo nhiệt độ cực đại $T_{2\text{M\_MAX}} \ge 35^\circ\text{C}$, độ ẩm trưa thấp. | Duy trì mực nước mát $3–5\text{ cm}$ để hạ nhiệt độ vi khí hậu tán lá, chống hiện tượng lép hạt do sốc nhiệt; **CẤM phun thuốc hoặc lội ruộng từ 8:00 đến 12:00** lúc lúa đang thụ phấn phơi màu. | NASA POWER xác nhận ngày nhiệt độ cao $\ge 35^\circ\text{C}$. |
| **7** | **Ngày 80–85**<br>(`chin`) | **Tháo cạn nước trước thu hoạch (Xiết nước)** | Lúa đỏ đuôi, hạt chắc vàng $>85\%$, còn 7–10 ngày trước thu hoạch. | Tháo kiệt nước trong ruộng để lúa chín đồng loạt, vỏ trấu vàng sáng và chân ruộng khô cứng chuẩn bị cho máy gặt đập liên hợp di chuyển không bị lầy lún. | Radar Sentinel-1: `water_down`, mặt ruộng khô ráo trước cắt. |
| **8** | **Ngày 90–95**<br>(`sau_gat`) | **Thu hoạch & Chuẩn bị lên liếp luân canh Đậu xanh** *(CẦU NỐI LUÂN CANH)* | Thu hoạch lúa hoàn tất; động cơ MCDA kích hoạt phương án Đậu xanh né hạn mặn. | Thu gom rơm rạ hoặc phun vi sinh *Trichoderma* xử lý gốc rạ ráo nước; cày xới lên liếp cao $20–30\text{ cm}$ và xẻ rãnh thoát nước quanh bờ chuẩn bị gieo hạt đậu xanh né đỉnh mặn tháng 2. | Vệ tinh xác nhận gặt xong (`bare_ndvi <= 0.35`). |

---

## PHẦN III: ĐẶC TẢ TÍCH HỢP MÁY ĐỌC CHO LUỒNG B & C

Tất cả 8 nhiệm vụ trên được đóng gói chuẩn JSON với đầy đủ logic điều kiện (`when`), tùy chọn hành động (`options`), và luật kiểm tra vệ tinh (`check`).

Dev Luồng C (Flutter) chỉ việc nạp danh sách này vào `app/assets/knowledge/catalog.json` (mục `tasks`) và `app/lib/domain/update_engine.dart`. Dev Luồng B (Pipeline) chỉ việc gán các mốc sự kiện ngày vào tệp dữ liệu 365 ngày của gói demo Trà Cú.
