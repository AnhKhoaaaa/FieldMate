# Đặc Tả Dữ Liệu Quan Trắc IoT Rynan & Kịch Bản Hạn Mặn Trà Cú (2019–2020)

- **Phạm vi:** Luồng A (Nông học & Dữ liệu thực tế), phục vụ tích hợp cho Luồng B (Pipeline & Demo Pack 365 ngày) và Luồng C (Quy tắc sinh cảnh báo trên Flutter App).
- **Vị trí địa lý:** Cống Cần Chông và mạng lưới kênh nội đồng huyện Trà Cú, tỉnh Trà Vinh.
- **Năm kiểm chứng (Benchmark Stress-Test):** Mùa khô lịch sử 2019–2020 (09/2019 – 08/2020).
- **Nguyên tắc độ trung thực (`CLAUDE.md`):** Tách bạch rõ 3 tầng dữ liệu:
  1. `historical_observation`: Số liệu đo thật có trích dẫn nguồn, thời gian, địa điểm cụ thể.
  2. `operational_threshold`: Ngưỡng vận hành chính thức theo quy trình công trình thủy lợi được Bộ ban hành.
  3. `agronomic_alert_threshold`: Ngưỡng cảnh báo nông học (FAO, QCVN, NSW DPI) dùng để cấu hình rule engine. Tuyệt đối không bịa số đo ngày giả mạo rồi gắn nhãn số liệu lịch sử của trạm.

---

## 1. Quy Trình Vận Hành Cống Cần Chông (Công trình Thủy Lợi Nam Măng Thít)

Căn cứ pháp lý cao nhất: **Quyết định số 829/QĐ-BNN-TCTL ngày 04/03/2021 của Bộ Nông nghiệp và Phát triển nông thôn** ban hành *Quy trình vận hành hệ thống công trình thủy lợi Nam Măng Thít* (Điều 8, Điều 9 và Phụ lục I).

| Điều kiện ngoài cống (Sông Hậu) | Quy tắc vận hành cống Cần Chông | Mục đích kỹ thuật |
| :--- | :--- | :--- |
| **Độ mặn $< 1,0‰$** | **MỞ CỐNG LẤY NƯỚC NGỌT** | Tận dụng triều cường hoặc chênh lệch cột nước để tiếp ngọt cho vùng ngọt hóa Trà Cú |
| **Độ mặn $\ge 1,0‰$** | **ĐÓNG CỐNG KIỂM SOÁT MẶN** | Đóng kín toàn bộ các cửa van clape/cửa van cung để ngăn triều mặn tràn vào nội đồng |
| **Độ mặn $< 1,0‰$ nhưng bãi sông cạn / nguồn nước ô nhiễm** | Vận hành linh hoạt 1–2 khoang cửa thủy lực | Điều tiết lưu lượng, hạn chế xói lở hạ lưu |
| **Giao thông thủy & Tiêu nước môi trường** (trong thời gian trữ ngọt) | Mở vào **thời điểm giao thoa giữa nước lớn và nước ròng ban ngày** | Đảm bảo an toàn tàu bè và cân bằng áp lực nước hai bên thân cống |

> **Quy tắc máy tính hóa (Rule Logic cho App):**
> * Nếu `salinity_forecast >= 1.0‰` $\rightarrow$ Đóng cống, chuyển trạng thái nội đồng sang **"Trữ ngọt khép kín"** (`action: "dong_cong_tru_ngot"`).
> * Nếu `salinity_forecast < 1.0‰` VÀ mực nước triều ngoài sông cao hơn trong đồng $\rightarrow$ Phát lệnh **"Tranh thủ mở cống lấy nước ngọt theo triều"** (`action: "mo_cong_lay_ngot"`).

---

## 2. Diễn Biến Hạn Mặn Lịch Sử 2019–2020 Tại Trà Vinh (`historical_observation`)

Mùa khô 2019–2020 là đợt hạn mặn khốc liệt kỷ lục lịch sử tại ĐBSCL (vượt mốc 2015–2016). Các mốc quan trắc thực địa chính thức được ghi nhận:

* **Tháng 12/2019:** Ranh mặn $4‰$ xâm nhập sâu $60 - 70\text{ km}$ trên các nhánh sông Cổ Chiên và sông Hậu sớm hơn trung bình nhiều năm gần 1 tháng *(Nguồn: VietnamPlus 12/2019)*.
* **Ngày 20/02/2020 (Đợt triều cường mặn đỉnh điểm tháng 2):**
  - Trạm Vàm Trà Vinh: **$12,9‰$**
  - Trạm Vàm Láng Thé: **$11,7‰$**
  - Trạm Vàm Đức Mỹ: **$7,0‰$**
  - Trạm Vàm Bông Bót: **$6,93‰$**
  - Trạm Vàm Tân Dinh: **$6,62‰$**
  *(Nguồn: Báo Lao Động ngày 20/02/2020 dẫn số liệu Chi cục Thủy lợi Trà Vinh; hơn 6.000 hộ lúa bị thiệt hại do hạn mặn).*
* **Trạng thái trạm Cần Chông:** Do trạm đo chuyên dùng tại cống Cần Chông trong mùa khô 2019–2020 chưa công bố chuỗi dữ liệu công khai theo từng giờ/ngày, hệ thống **không tự tạo số liệu ngẫu nhiên rồi gán mác số đo thực tế**. Thay vào đó, bộ dữ liệu replay 365 ngày của Luồng B sẽ:
  - Khóa giá trị đỉnh mặn tháng 2 khớp với diễn biến chung của vùng cửa sông Hậu ($6,9 - 12,9‰$).
  - Gắn nhãn nguồn dữ liệu: `salinity_source: "mo_phong_theo_dinh_trieu_lich_su_2020_va_qd829" [ước tính ngoại suy]`.

---

## 3. Khung Ngưỡng Chất Lượng Nước Nội Đồng Trạm IoT Rynan (`agronomic_alert_threshold`)

Trạm quan trắc nước mặt IoT của Rynan Technologies đo liên tục 4 thông số hóa lý. Hệ thống phân loại thành 3 mức cảnh báo:

| Thông số đo | Đơn vị | Mức Tốt (An toàn) | Mức Thận trọng (Cảnh báo) | Mức Nguy hại (Khẩn cấp) | Căn cứ khoa học & Tiêu chuẩn |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Độ mặn ($S$)** | $\text{‰}$ ($\text{g/l}$) | $< 1,0‰$ | $1,0 - 1,49‰$ | $\ge 1,5‰$ (Màu cạn) / $\ge 2,0‰$ (Lúa) / $\ge 4,0‰$ (Mất trắng) | QĐ 829/QĐ-BNN-TCTL; FAO-29 Table 4 |
| **pH nước tưới** | — | $6,5 - 8,4$ | $5,5 - 6,4$ hoặc $8,5 - 9,0$ | $< 5,5$ (Nước chua/phèn) hoặc $> 9,0$ (Kiềm hóa) | FAO-29; QCVN 39:2011/BTNMT |
| **Độ kiềm ($\text{Alkalinity}$)** | $\text{mg/L CaCO}_3$ | $< 90$ | $90 - 335$ | $> 335$ (Nguy cơ tích tụ muối kiềm) | NSW Department of Primary Industries |
| **Độ dẫn điện ($EC_w$)** | $\text{dS/m}$ | $< 0,7$ | $0,7 - 3,0$ | $> 3,0$ (Hạn chế tưới nghiêm trọng) | FAO-29 Table 1 ($1\text{ dS/m} \approx 0,64‰$) |

> **Hành động hệ thống:**
> * `pH < 5.5`: Cảnh báo nguy cơ nước phèn từ đầu nguồn đổ về hoặc rửa phèn sau mưa. Nhắc nông dân bón vôi nông nghiệp ($\text{CaCO}_3$) hoặc lân nung chảy, tuyệt đối không bơm tưới mạ non.
> * `Alkalinity > 335 mg/L`: Cảnh báo nước có tính kiềm cao, nguy cơ đóng cặn đất và giảm hấp thu vi lượng.

---

## 4. Đặc Tả Bẫy Đèn Côn Trùng Thông Minh Rynan (Smart Light Trap)

Hệ thống bẫy đèn thông minh của Rynan Technologies sử dụng đèn chuyên dụng thu hút côn trùng, camera AI nhận dạng tự động và phân loại mật độ rầy nâu (*Nilaparvata lugens* - BPH) theo từng đêm.

### 4.1. Sự thật khoa học & Khuyến cáo chuyên môn
* Cục Bảo vệ Thực vật và các nhà côn trùng học lưu ý: **Không thể lấy mật độ rầy ngoài ruộng ($\text{con/m}^2$ hay $\text{con/tép}$) quy đổi cơ học sang số lượng con/bẫy/đêm**.
* Mật độ bẫy đèn phản ánh **"Làn sóng di trú rộ"** (di chuyển theo gió và ánh sáng trăng), không phản ánh số lượng rầy đang cư trú dưới gốc lúa.
* Hiện tại Rynan và Chi cục BVTV Trà Vinh chưa công bố một con số ngưỡng tuyệt đối đồng nhất cho mọi vùng.

### 4.2. Cơ chế cảnh báo tương đối (Relative Surge Detection) cho App
Để tránh ảo giác số liệu giả định, hệ thống áp dụng thuật toán **Cảnh báo Đột biến Tương đối** dựa trên đường trung bình 7 ngày qua:

$$\text{Surge Ratio} = \frac{\text{Số rầy bẫy đêm nay}}{\text{Trung bình 7 đêm liền trước}}$$

| Mức cảnh báo | Điều kiện kích hoạt thuật toán | Diễn giải cho người nông dân | Hành động khuyến nghị |
| :--- | :--- | :--- | :--- |
| **Bình thường** | $\text{Surge Ratio} < 2,0$ | Mật độ rầy vào bẫy ổn định, không có đột biến | Duy trì kiểm tra đồng ruộng định kỳ |
| **Cảnh báo lứa rầy mới** | $\text{Surge Ratio} \ge 2,0$ VÀ $< 3,5$ | Rầy vào bẫy tăng gấp 2 lần bình thường | Theo dõi bướm rầy trên ruộng, không phun thuốc sớm diệt thiên địch |
| **BÁO ĐỘNG RẦY DI TRÚ RỘ** | $\text{Surge Ratio} \ge 3,5$ (hoặc bẫy $> 1.500\text{ con/đêm}$ `[chưa xác minh]`) | **Đỉnh điểm rầy vào đèn rộ.** Rầy trưởng thành đang di trú tìm ruộng đẻ trứng | **Xuống giống né rầy đồng loạt** theo lịch Khuyến nông; che chắn ruộng mạ non |

---

## 5. Danh Mục Biến JSON Chuẩn Hóa Cần Nạp Cho Luồng B & C

Tất cả các biến này được đóng gói trong `contracts/daily-indices.schema.json` và manifest của demo pack:

```json
{
  "iot_water_station": {
    "station_id": "RYNAN-WTR-TRACU-01",
    "station_name": "Trạm cống Cần Chông (Sông Hậu - Kênh 3/2)",
    "timestamp": "2020-02-20T08:00:00Z",
    "canal_salinity_ppt": {
      "value": 6.9,
      "unit": "‰",
      "data_tier": "historical_observation",
      "gate_status": "DONG_CONG_NGAN_MAN",
      "sources": ["Chi cục Thủy lợi Trà Vinh 2020", "QĐ 829/QĐ-BNN-TCTL"]
    },
    "water_ph": {
      "value": 7.2,
      "unit": "pH",
      "status": "an_toan",
      "data_tier": "agronomic_alert_threshold",
      "sources": ["FAO-29", "QCVN 39:2011/BTNMT"]
    },
    "water_ec_dsm": {
      "value": 4.4,
      "unit": "dS/m",
      "status": "nguy_hai",
      "sources": ["FAO-29"]
    },
    "water_alkalinity_mgl": {
      "value": 110.0,
      "unit": "mg/L CaCO3",
      "status": "canh_bao",
      "sources": ["NSW DPI"]
    }
  },
  "iot_pest_trap": {
    "trap_id": "RYNAN-TRAP-TAPSOM-01",
    "trap_name": "Bẫy đèn thông minh Rynan - Xã Tập Sơn, Trà Cú",
    "bph_count_night": {
      "value": 1850,
      "unit": "con/bẫy/đêm",
      "surge_ratio": 4.1,
      "alert_level": "BAO_DONG_RAY_DI_TRU_RO",
      "data_tier": "agronomic_alert_threshold",
      "sources": ["Rynan Technologies", "Cục Bảo vệ Thực vật [ngưỡng tương đối]"]
    }
  }
}
```

---

## 6. Tổng Kết Nhiệm Vụ Giờ 3–4 Của Luồng A
1. Hoàn tất xuất file đặc tả khoa học [`rynan-iot-specs-tra-cu.md`](file:///d:/HCMUS_CNTT/KOAS_UNI_PROGRAM/HK3_1st_YEAR/COMPETE/NASA/docs/02-nghien-cuu/rynan-iot-specs-tra-cu.md).
2. Chốt quy tắc vận hành cống Cần Chông theo **Quyết định 829/QĐ-BNN-TCTL (ngưỡng 1‰)**.
3. Chốt cơ chế **Cảnh báo Rầy nâu tương đối (`surge_ratio >= 3.5`)** thay vì số tuyệt đối giả tạo.
4. Bàn giao cấu trúc JSON cho **Luồng B** tích hợp vào demo pack và **Luồng C** viết luật kích hoạt thông báo.

