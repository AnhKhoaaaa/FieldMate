# BÁO CÁO QUY TRÌNH CANH TÁC, MA TRẬN CHỈ SỐ CÂY LUÂN CANH (`dau_xanh`, `bap`) & CHUYỂN ĐỔI VỤ ĐBSCL

- **Dự án:** FieldMate: trợ lý mùa vụ cho nông hộ
- **Phạm vi:** Cây luân canh ngắn ngày trên đất lúa vùng Đồng bằng sông Cửu Long (ĐBSCL) — Đậu xanh (`dau_xanh`) và Bắp (`bap`), cùng Ma trận chuyển đổi vụ (`transitions`) giữa lúa, đậu xanh, bắp và bỏ trống có chủ đích, áp dụng cho vùng ven biển ảnh hưởng mặn (mẫu Trà Cú – Trà Vinh cũ/Vĩnh Long) và vùng ngọt thâm canh 2–3 vụ.
- **Trạng thái:** Hoàn chỉnh (tiếp nối báo cáo cây lúa `bao-cao-quy-trinh-va-chi-so-lua-dbscl.md`)
- **Quy ước mã hệ thống đối chiếu:** `contracts/daily-indices.schema.json`, `app/assets/knowledge/catalog.json`, `pipeline/config/knowledge.sample.json`, `pipeline/config/rules.sample.json`, `pipeline/indices/ecostress.py`, `pipeline/indices/soil_log.py`

## MỤC LỤC

- [PHẦN A: CÂY ĐẬU XANH (`dau_xanh`) TRÊN ĐẤT LÚA CHUYỂN ĐỔI ĐBSCL](#phần-a-cây-đậu-xanh-dau_xanh-trên-đất-lúa-chuyển-đổi-đbscl)
  - [A.0. Hiệu chỉnh giống, mùa vụ, GDD & hệ số `Kc` cho Đậu xanh (`dau_xanh`)](#a0-hiệu-chỉnh-giống-mùa-vụ-gdd--hệ-số-kc-cho-đậu-xanh-dau_xanh)
  - [A.1. Phần 1 — Quy trình canh tác Đậu xanh theo 6 giai đoạn (`truoc_vu` → `sau_gat`)](#a1-phần-1--quy-trình-canh-tác-đậu-xanh-theo-6-giai-đoạn-truoc_vu--sau_gat)
  - [A.2. Phần 2 — Ma trận biến đổi chỉ số đặc thù cho Đậu xanh ĐBSCL (`A.2.1` – `A.2.10`)](#a2-phần-2--ma-trận-biến-đổi-chỉ-số-đặc-thù-cho-đậu-xanh-đbscl-a21--a210)
    - [A.2.1. `upland_water_stress` (ECOSTRESS `ECO_L4T_ESI`, 70 m, `0–1`, `MAX_AGE_DAYS = 16`)](#a21-upland_water_stress-ecostress-eco_l4t_esi-70-m-01-max_age_days--16)
    - [A.2.2. `water_deficit_7d` (`mm/7 ngày`, `Kc` đậu xanh FAO-56: `0,40 / 1,15 / 0,35`)](#a22-water_deficit_7d-mm7-ngày-kc-đậu-xanh-fao-56-040--115--035)
    - [A.2.3. `soil_moisture_anomaly` (SMAP L4, 9 km, `%`, luôn `confidence == "thap"`)](#a23-soil_moisture_anomaly-smap-l4-9-km--luôn-confidence--thap)
    - [A.2.4. `rain_10d` & `PRECTOTCORR` (kèm lưu ý `rain_onset` nếu trồng Hè Thu sớm đầu mùa mưa)](#a24-rain_10d--prectotcorr-kèm-lưu-ý-rain_onset-nếu-trồng-hè-thu-sớm-đầu-mùa-mưa)
    - [A.2.5. `heat_days_35c` & `T2M_MAX` (trọng tâm `ra_hoa`)](#a25-heat_days_35c--t2m_max-trọng-tâm-ra_hoa)
    - [A.2.6. `salinity_forecast_max` (`‰`, theo 4 giai đoạn + lead time dự báo)](#a26-salinity_forecast_max--theo-4-giai-đoạn--lead-time-dự-báo)
    - [A.2.7. `neighbor_flooded_pct` (`< 30% / 30–70% / > 70%`) & `flood_frequency` (`>= 0,5`)](#a27-neighbor_flooded_pct--30--3070---70--flood_frequency--05)
    - [A.2.8. `ndvi` (Diễn giải dị thường xanh cây đậu xanh trên đất lúa chuyển đổi)](#a28-ndvi-diễn-giải-dị-thường-xanh-cây-đậu-xanh-trên-đất-lúa-chuyển-đổi)
    - [A.2.9. `confidence == "thap"` & `measure_scope == "cum_ruong"`](#a29-confidence--thap--measure_scope--cum_ruong)
    - [A.2.10. Sâu bệnh trọng điểm trên Đậu xanh ĐBSCL (`bọ trĩ`, `lở cổ rễ Rhizoctonia`, `sâu đục quả Maruca/Helicoverpa`, `phấn trắng / gỉ sắt`)](#a210-sâu-bệnh-trọng-điểm-trên-đậu-xanh-đbscl-bọ-trĩ-lở-cổ-rễ-rhizoctonia-sâu-đục-quả-marucahelicoverpa-phấn-trắng--gỉ-sắt)
- [PHẦN B: CÂY BẮP (`bap`) TRÊN ĐẤT LÚA CHUYỂN ĐỔI ĐBSCL](#phần-b-cây-bắp-bap-trên-đất-lúa-chuyển-đổi-đbscl)
  - [B.0. Hiệu chỉnh giống, mùa vụ, GDD & hệ số `Kc` cho Bắp (`bap`)](#b0-hiệu-chỉnh-giống-mùa-vụ-gdd--hệ-số-kc-cho-bắp-bap)
  - [B.1. Phần 1 — Quy trình canh tác Bắp theo 5 giai đoạn (`truoc_vu` → `sau_gat`)](#b1-phần-1--quy-trình-canh-tác-bắp-theo-5-giai-đoạn-truoc_vu--sau_gat)
  - [B.2. Phần 2 — Ma trận biến đổi chỉ số đặc thù cho Bắp ĐBSCL (`B.2.1` – `B.2.11`)](#b2-phần-2--ma-trận-biến-đổi-chỉ-số-đặc-thù-cho-bắp-đbscl-b21--b211)
    - [B.2.1. `upland_water_stress` (ECOSTRESS `ECO_L4T_ESI`, 70 m, `0–1`, `MAX_AGE_DAYS = 16`)](#b21-upland_water_stress-ecostress-eco_l4t_esi-70-m-01-max_age_days--16)
    - [B.2.2. `water_deficit_7d` (`mm/7 ngày`, `Kc` bắp hạt `0,30–0,40 / 1,20 / 0,60`; bắp tươi cuối vụ `1,00–1,05`)](#b22-water_deficit_7d-mm7-ngày-kc-bắp-hạt-030040--120--060-bắp-tươi-cuối-vụ-100105)
    - [B.2.3. `soil_moisture_anomaly` (SMAP L4, 9 km, `%`, luôn `confidence == "thap"`)](#b23-soil_moisture_anomaly-smap-l4-9-km--luôn-confidence--thap)
    - [B.2.4. `rain_10d`, `PRECTOTCORR` & `WS2M` (úng rễ `cay_con`, mốc hạt `chin` & gió đổ ngã)](#b24-rain_10d-prectotcorr--ws2m-úng-rễ-cay_con-mốc-hạt-chin--gió-đổ-ngã)
    - [B.2.5. `rain_onset`, `rain_onset_lag_days` & `rain_onset_15d_prob` (chuyên vụ Đầu mùa mưa `04-01` – `05-31`)](#b25-rain_onset-rain_onset_lag_days--rain_onset_15d_prob-chuyên-vụ-đầu-mùa-mưa-04-01--05-31)
    - [B.2.6. `heat_days_35c` & `T2M_MAX` (trọng tâm `tro_co` thụ phấn – phun râu)](#b26-heat_days_35c--t2m_max-trọng-tâm-tro_co-thụ-phấn--phun-râu)
    - [B.2.7. `salinity_forecast_max` (`‰`, theo giai đoạn + lead time dự báo)](#b27-salinity_forecast_max--theo-giai-đoạn--lead-time-dự-báo)
    - [B.2.8. `neighbor_flooded_pct` (`30% / 70%`) & `flood_frequency` (`0,5`)](#b28-neighbor_flooded_pct-30--70--flood_frequency-05)
    - [B.2.9. `ndvi` (Diễn giải dị thường xanh cây bắp trên đất lúa chuyển đổi)](#b29-ndvi-diễn-giải-dị-thường-xanh-cây-bắp-trên-đất-lúa-chuyển-đổi)
    - [B.2.10. `confidence == "thap"` & `measure_scope == "cum_ruong"`](#b210-confidence--thap--measure_scope--cum_ruong)
    - [B.2.11. Sâu bệnh trọng điểm trên Bắp ĐBSCL (`sâu keo mùa thu`, `sâu đục thân/trái`, `khô vằn`, `phấn trắng / gỉ sắt`, `bọ trĩ / rệp cờ`)](#b211-sâu-bệnh-trọng-điểm-trên-bắp-đbscl-sâu-keo-mùa-thu-sâu-đục-thântrái-khô-vằn-phấn-trắng--gỉ-sắt-bọ-trĩ--rệp-cờ)
- [PHẦN C: PHẦN 3 — MA TRẬN CHUYỂN ĐỔI VỤ (`transitions`) & LỢI ÍCH CHO ĐẤT](#phần-c-phần-3--ma-trận-chuyển-đổi-vụ-transitions--lợi-ích-cho-đất)
  - [C.1. Tổng quan điều kiện thủy văn xung quanh & sổ đất trước khi mở nhánh màu](#c1-tổng-quan-điều-kiện-thủy-văn-xung-quanh--sổ-đất-trước-khi-mở-nhánh-màu)
  - [C.2. Chi tiết 8 nhánh chuyển đổi trong `catalog.json` & Bỏ trống có chủ đích](#c2-chi-tiết-8-nhánh-chuyển-đổi-trong-catalogjson--bỏ-trống-có-chủ-đích)
- [PHẦN D: PHẦN 4 — BẢNG LUẬT LOGIC (RULE ENGINE) & Q&A PROTOCOL CHO CÂY MÀU + LUÂN CANH](#phần-d-phần-4--bảng-luật-logic-rule-engine--qa-protocol-cho-cây-màu--luân-canh)
  - [D.1. Bảng luật logic (Rule Engine) cho `dau_xanh`, `bap` và `transitions`](#d1-bảng-luật-logic-rule-engine-cho-dau_xanh-bap-và-transitions)
  - [D.2. Giao thức Giải trình (Q&A Protocol) & 4 Tình huống mẫu cho cây màu + luân canh](#d2-giao-thức-giải-trình-qa-protocol--4-tình-huống-mẫu-cho-cây-màu--luân-canh)
  - [Phụ lục A: Tóm tắt các ngưỡng `[chưa xác minh]` của cây màu & luân canh cần team Nông học ĐBSCL chốt](#phụ-lục-a-tóm-tắt-các-ngưỡng-chưa-xác-minh-của-cây-màu--luân-canh-cần-team-nông-học-đbscl-chốt)

---

## PHẦN A: CÂY ĐẬU XANH (`dau_xanh`) TRÊN ĐẤT LÚA CHUYỂN ĐỔI ĐBSCL

### A.0. Hiệu chỉnh giống, mùa vụ, GDD & hệ số `Kc` cho Đậu xanh (`dau_xanh`)

Đậu xanh (*Vigna radiata*) là cây họ Đậu ngắn ngày chủ lực trong hệ thống luân canh lúa–màu ở ĐBSCL (đặc biệt trên đất gò giồng cát pha, đất phù sa thoát nước tốt sau lúa Đông Xuân hoặc vùng ven biển thiếu nước ngọt cho lúa vụ 3). Hiện tại `pipeline/config/knowledge.sample.json` mới có tham số cho `lua`, chưa có khối `dau_xanh`; bảng dưới đây đối chiếu khung mẫu trong `app/assets/knowledge/catalog.json` với tài liệu FAO-56, Viện Khoa học Kỹ thuật Nông nghiệp miền Nam (IAS), Viện Lúa ĐBSCL (CLRRI) và ĐH Cần Thơ (CTU):

| Thông số kỹ thuật (`dau_xanh`) | Giá trị mẫu trong `catalog.json` | Giá trị tham khảo / Hiệu chỉnh ĐBSCL | Trạng thái & Nguồn |
| :--- | :--- | :--- | :--- |
| **Mã cây & Tên** | `dau_xanh` — Đậu xanh | Cây họ Đậu (*Vigna radiata*) | `catalog.json` |
| **Các giai đoạn trong `catalog.json`** | `cay_con` (0 NSG), `ra_hoa` (20 NSG), `tao_qua` (35 NSG), `chin` (58 NSG) | Mở rộng quy trình đủ 6 giai đoạn: `truoc_vu`, `cay_con` (0–19 NSG), `ra_hoa` (20–34 NSG), `tao_qua` (35–57 NSG), `chin` (58–75/80 NSG), `sau_gat` | `catalog.json` + quy trình ĐBSCL `[chưa xác minh mốc NSG riêng từng giống ĐBSCL]` |
| **Thời gian sinh trưởng (`length_days`)** | `55 – 80 ngày` (fallback mẫu: `70 ngày`) | Các giống phổ biến vùng Nam Bộ/ĐBSCL (như ĐX208 / V94-208, HL89-E3, ĐX14, ĐX11): **60–75 ngày** (thu hoạch 1–3 đợt tùy giống chín tập trung hay rải) `[chưa xác minh theo từng giống cụ thể]` | IAS / CLRRI / `catalog.json` `[chưa xác minh]` |
| **Cửa sổ thời vụ (`sow_windows`)** | `Mùa khô`: `11-20` đến `02-28` (20/11 – 28/02) | ĐBSCL trồng trên đất lúa chia 3 khung chính: (1) **Đông Xuân sớm** (giữa tháng 11 – đầu tháng 12 trên đất giồng cao/sau lúa Mùa); (2) **Xuân Hè – Mùa khô chính** (sau thu hoạch lúa Đông Xuân sớm, tháng 01 – giữa tháng 03); (3) **Hè Thu sớm** (tháng 04–05 ở vùng đê bao thoát nước tốt, không ngập úng) `[chưa xác minh lịch từng tỉnh]` | IAS / Cục Trồng trọt / `catalog.json` `[chưa xác minh]` |
| **Nhiệt độ nền (`base_temp_c`) & Ngưỡng trên** | Chưa khai báo trong `knowledge.sample.json` | **`base_temp_c = 8,0 – 10,0 °C`** (chuẩn quốc tế phổ biến `8,0 °C`, một số mô hình dùng `7,5–10 °C`; `T_upper = 40 °C`); nhiệt độ tối thích `28–35 °C`, sốc nhiệt ra hoa `>= 35–40 °C` (`heat_threshold_c = 35 °C`) `[chưa xác minh hiệu chỉnh ĐBSCL]` | FAO / tài liệu sinh lý *Vigna radiata*; `heat_threshold_c` `[chưa xác minh]` |
| **Ước tính `gdd` theo giai đoạn (`T_base = 8 °C` / `10 °C`)** | Chưa khai báo | Với nền nhiệt mùa khô ĐBSCL ~27–29 °C (tích lũy ~17–21 °C·ngày/ngày): `cay_con` (`0–379`), `ra_hoa` (`>= 380`), `tao_qua` (`>= 665`), `chin` (`>= 1.100`), tổng vụ `~1.150–1.450 °C·ngày` `[chưa xác minh hoàn toàn cho giống ĐBSCL]` | Ước tính theo công thức `weather.py` `[chưa xác minh]` |
| **Hệ số cây trồng `Kc` (FAO-56 Bảng 12)** | Chưa khai báo | Theo FAO-56 Table 12 mục *Beans, dry / Pulses* (khí hậu bán ẩm, gió trung bình): **`Kc_ini = 0,40`** (`cay_con`), **`Kc_mid = 1,15`** (`ra_hoa` – `tao_qua`, một số tài liệu ghi `1,05`), **`Kc_end = 0,35`** (`chin` thu hạt khô; nếu còn tưới giữ ẩm thu quả xanh kéo dài có thể tới `0,60–0,90`) `[chưa xác minh giá trị và mốc ngày hiệu chỉnh ĐBSCL]` | FAO-56 Bảng 12 (`Beans, dry`) `[chưa xác minh cho ĐBSCL]` |
| **Năng suất, Chi phí & Giá bán tham khảo** | Chưa khai báo | Năng suất luân canh đất lúa ĐBSCL đạt **1,2 – 1,8 tấn/ha** (120–180 kg/công 1.000 m²); chi phí, giá bán biến động theo mùa vụ và thương lái xã | IAS / VAAS (năng suất); chi phí & giá bán `[chưa xác minh]` |

---

### A.1. Phần 1 — Quy trình canh tác Đậu xanh theo 6 giai đoạn (`truoc_vu` → `sau_gat`)

#### Giai đoạn 1: Chuẩn bị đất, lên liếp & xử lý giống (`truoc_vu`: T−10 đến T0)

##### Việc A1.1: Kiểm tra thoát nước, lên liếp cao & đào rãnh thoát úng quanh bờ (`truoc_vu`)
1. **Tên việc & Mã giai đoạn:** Kiểm tra thoát nước, làm đất lên liếp cao & đào rãnh quanh bờ — `truoc_vu`
2. **Thời điểm chuẩn:**
   - **T−7 đến T−10** trước ngày xuống giống dự kiến (`min_fallow_days = 7 ngày` khi chuyển từ `lua -> dau_xanh` theo `catalog.json` `[chưa xác minh]`).
   - *Điều chỉnh theo chân đất:* Đất lúa thịt nặng/sét giữ ẩm lâu ở Trà Cú hoặc vùng có `neighbor_flooded_pct` từ `30–70%` cần xẻ rãnh thoát nước sâu hơn và lên liếp cao hơn đất giồng cát pha.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Phá tầng đế cày của ruộng lúa giúp đất tơi xốp thoáng khí, tạo rãnh thoát nước mặt và cắt đường thấm ngang từ ruộng lúa xung quanh (bộ rễ đậu xanh có nốt sần *Rhizobium* cực kỳ sợ ngập úng).
   - *Nếu không lên liếp/không đào rãnh khi xung quanh còn ngập:* Chỉ cần đọng nước 24–48 giờ là cây con thối rễ, chết hàng loạt do bệnh lở cổ rễ (*Rhizoctonia solani*).
   - *Nếu làm đất quá sớm rồi để trống nắng gắt kéo dài:* Đất mất ẩm mặt, đóng váng cứng khiến hạt khó nảy mầm, tốn thêm công tưới nhử.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `neighbor_flooded_pct`, `flood_frequency`, sự kiện `harvest` vụ lúa trước.
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `rain_10d`, `soil_moisture_anomaly`, nền đất (SoilGrids/bản đồ đất phèn).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất tầng 0–15 cm (nắm thử không rỉ nước), pH đất (đất phèn `pH < 5,0` cần bón vôi), cao trình mặt ruộng so với mương thoát.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Chọn phương án chuyển `lua -> dau_xanh` hoặc đất màu chuẩn bị xuống giống, `flood_frequency < 0.5` AND `neighbor_flooded_pct <= 70%` `[chưa xác minh]`.
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bước lên liếp cao phức tạp nếu ruộng nằm trên đất giồng cát cao ráo tự nhiên, thoát nước nhanh và `neighbor_flooded_pct < 30%` `[chưa xác minh]` (chỉ cần xới tơi và xẻ rãnh phụ phòng mưa trái mùa).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM xuống giống `truoc_vu` / KHÓA nhánh `lua -> dau_xanh`** nếu `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` `[chưa xác minh]` (nguy cơ úng rễ mất trắng) OR nguồn nước kênh dự báo `salinity_forecast_max >= 1,5‰` `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]` mà thửa không có ao trữ ngọt độc lập (`< 0,5–0,8‰`). Ở ngưỡng `1,0–1,49‰`, **CẤM mở cống lấy nước kênh tưới** (bật ghim `>= 1,0‰`, chỉ xuống giống nếu có ao trữ ngọt riêng). **HOÃN làm đất/gieo hạt** nếu vừa có mưa lớn `PRECTOTCORR >= 30–50 mm` `[chưa xác minh]` làm đất bết dính nhão bùn.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Khi `neighbor_flooded_pct` ở mức `30–70%`):** *Kỹ thuật:* Cày bừa tơi đất sau khi dọn rơm rạ, lên liếp rộng 1,0–1,2 m, cao **20–30 cm** `[chưa xác minh]`, đào rãnh thoát nước sâu quanh bờ bao rộng 30–40 cm tách biệt hoàn toàn với ruộng lúa hàng xóm, bón vôi + lân lót nếu đất hơi chua. *Lời nông dân:* *"Ruộng xung quanh vẫn giữ nước làm lúa. Trồng đậu thì phải lên liếp cao, đào rãnh thoát nước quanh bờ tách nước thấm ngang rồi mới xuống hạt kẻo úng rễ."*
   - **Phương án 2 (`theo_doi` – Khi `neighbor_flooded_pct < 30%`, đất gò khô ráo):** *Kỹ thuật:* Xới nhẹ làm tơi đất mặt, lên luống thấp 10–15 cm `[chưa xác minh]` kèm rãnh tưới thấm/thoát mưa, giữ ẩm đều trước gieo 1–2 ngày. *Lời nông dân:* *"Đồng xung quanh đã khô ráo dưới 3 phần ngập, chú chỉ cần xới tơi đất, xẻ rãnh vừa phải để dễ tưới và thoát mưa trái mùa là trồng đậu được rồi."*
   - **Phương án 3 (`khan` – Khi đất còn nhão ướt hoặc mặn kênh `1,0–1,49‰` trở lên, đặc biệt `>= 1,5‰` chưa có ao trữ ngọt):** *Kỹ thuật:* Hoãn xuống giống 3–7 ngày chờ đất ráo bùn; đóng kín cống khi ngoài kênh `>= 1,0‰` và khóa xuống giống nếu `>= 1,5‰` mà không có ao trữ ngọt độc lập (`< 0,5–0,8‰`). *Lời nông dân:* *"Đất còn nhão nước hoặc nước mương ngoài kênh đã mặn từ 1 phần ngàn trở lên (nhất là từ 1,5 phần ngàn trở lên mà vườn không có ao trữ ngọt riêng) thì tuyệt đối khoan xuống hạt, chờ đất ráo và đủ nước ngọt hẳn làm."*
   - **Không làm lần này:** Bỏ qua nếu đã chọn giữ lúa hoặc bỏ trống đất ở mốc quyết định.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mặt liếp tơi xốp ráo nước, rãnh thoát quanh bờ thông thoáng, đất không đóng bùn nhão.
   - *Vệ tinh:* Chuỗi ảnh quang học/radar (`field_water == false`) liên tục `>= 7 ngày` từ sau `harvest` vụ trước đến trước ngày gieo (`bare_ndvi <= 0.35`). (Lưu ý: rãnh nhỏ dưới tán không phân biệt được riêng ở pixel 30 m nên ghi nhận trạng thái ráo mặt cả thửa).
8. **Nguồn trích dẫn uy tín:** `app/assets/knowledge/catalog.json` (`min_fallow_days = 7`, ngưỡng `neighbor_flooded_pct` `< 30% / 30–70% / > 70%` `[chưa xác minh]`); IAS / CLRRI (quy trình chuyển đổi đất lúa sang cây màu: làm rãnh thoát nước quanh bờ và lên liếp chống úng); Maas & Hoffman (FAO-29: đậu xanh rất nhạy mặn).

---

#### Giai đoạn 2: Cây con (`cay_con`: 0 – 19 NSG | `gdd` 0–379 `[chưa xác minh]`)

##### Việc A1.2: Gieo hạt, tưới giữ ẩm nảy mầm & phòng trừ bọ trĩ / lở cổ rễ (`cay_con`)
1. **Tên việc & Mã giai đoạn:** Gieo hạt đủ ẩm, tỉa dặm & bảo vệ cây con khỏi úng, bọ trĩ — `cay_con`
2. **Thời điểm chuẩn:**
   - **0 – 19 NSG** (`0–5 NSG`: nảy mầm nhú lá mầm; `7–15 NSG`: cây 2–3 lá thật, tỉa dặm định mật độ và làm cỏ sớm).
   - *Điều chỉnh theo vụ:* Mùa khô (tháng 12–02) nắng hanh dễ khô mặt liếp khiến hạt nảy mầm không đều; đầu mùa mưa (tháng 04–05) mưa giông dễ đóng váng và gây bệnh lở cổ rễ.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Đảm bảo tỷ lệ mọc đều (`>= 85–90%` `[chưa xác minh]`), giữ ẩm vừa đủ (không sũng nước) để rễ tơ phát triển và hình thành nốt sần *Rhizobium* sớm, bảo vệ đọt non khỏi bọ trĩ chích hút.
   - *Nếu tưới tràn ngập mặt liếp ở 0–10 NSG:* Thối hạt, nghẹt rễ, nổ bệnh lở cổ rễ chết cây con hàng loạt.
   - *Nếu thiếu ẩm khô kiệt 0–7 NSG:* Hạt nằm đất không nảy mầm hoặc chết mầm ngay dưới mặt đất; cây con suy yếu dễ bị bọ trĩ làm xoăn đọt.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `water_deficit_7d`, `upland_water_stress` (khi có ảnh ECOSTRESS trời quang), `rain_10d`.
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `field_water`, `T2M_MAX`, `PRECTOTCORR`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất ở độ sâu 3–5 cm trên mặt liếp, độ mặn nước mương tưới (`< 0,5–0,8‰` an toàn; `0,5–0,99‰` hạn chế tưới dồn), mật độ bọ trĩ trên đọt non và vết thắt nâu ở cổ rễ.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "cay_con"` AND (`water_deficit_7d >= 15–20 mm` `[chưa xác minh]` OR `upland_water_stress < 0.65` `[chưa xác minh]` OR thời tiết khô hanh liên tục `>= 5–7 ngày` sau gieo).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới bổ sung nếu vừa có mưa nhẹ thấm đều mặt liếp (`rain_10d` đủ ẩm, đất nắm chặt còn kết dính nhưng không rỉ nước) hoặc rơm phủ gốc còn giữ ẩm tốt.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM tưới ngập tràn lên mặt liếp** (chỉ tưới rãnh thấm 1/2–2/3 chiều cao liếp rồi tháo rút phần nước thừa sau khi đất thấm đủ ẩm, hoặc tưới phun mưa/nhỏ giọt nhẹ). **CẤM mở cống lấy nước kênh tưới khi mặn `1,0–1,49‰`** (bật ghim `>= 1,0‰`) và **KHẨN / CẤM TUYỆT ĐỐI** mọi nguồn nước kênh `>= 1,5‰` `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]`; nếu mương `0,5–0,99‰` thì theo dõi và hạn chế tưới dồn nhiều lần. **HOÃN tưới** nếu dự báo sắp có mưa dông trong 12–24 giờ tới. **CẤM bón thúc Urê liều cao** lúc cây còn 1–2 lá thật (ức chế hình thành nốt sần cố định đạm và làm nặng bệnh lở cổ rễ).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Đất liếp khô mặt khi nắng hanh không mưa):** *Kỹ thuật:* Tưới nhẹ bằng vòi phun/tưới rãnh thấm nước ngọt (`< 0,5–0,8‰`, hạn chế tưới dồn nếu `0,5–0,99‰`) ngập 1/2–2/3 rãnh trong 1–2 giờ rồi tháo cạn nước đọng rãnh (không để ngâm qua đêm), kết hợp tủ lớp rơm mỏng giữa hàng giữ ẩm mát gốc (theo quy trình tuần hoàn rơm từ ruộng lúa). *Lời nông dân:* *"Mấy ngày nay nắng hanh thiếu mưa, mặt liếp đậu con khô nhanh. Bà con kiểm nước thật ngọt (tốt nhất dưới 0,5–0,8 phần ngàn) rồi tưới phun nhẹ hoặc cho vô rãnh thấm ẩm mặt liếp và rút bớt nước thừa ra liền, đừng ngâm ngập qua đêm kẻo thúi gốc."*
   - **Phương án 2 (`theo_doi` – Kiểm tra đọt non & cổ rễ ở 7–15 NSG):** *Kỹ thuật:* Thăm đồng sáng sớm vạch đọt non kiểm tra bọ trĩ (chích hút làm quăn đọt lúc nắng hạn) và kiểm tra cổ rễ sát đất (thắt nâu héo rũ khi ẩm ướt); tỉa bỏ cây yếu giữ mật độ chuẩn, bón thúc nhẹ lân/NPK khởi đầu cân đối nếu đất nghèo dinh dưỡng; nếu thấy sâu bệnh chớm ngưỡng thì liên hệ cán bộ BVTV xã. *Lời nông dân:* *"Đậu xanh mới lên 1–2 tuần gặp trời khô rất dễ bị bọ trĩ chích xoăn đọt, còn gặp mưa đọng nước lại dễ lở cổ rễ. Sáng sớm bà con ra ngó kỹ đọt non với gốc sát đất; thấy nhiều thì báo cán bộ BVTV xã chỉ cách xử lý đúng."*
   - **Phương án 3 (`khan` – Mưa lớn đọng nước trong rãnh):** *Kỹ thuật:* Khơi thông ngay đầu rãnh, bơm tát nước đọng ra khỏi mương bao càng sớm càng tốt trong vòng dưới 12 giờ. *Lời nông dân:* *"Mưa lớn làm nước đọng đầy rãnh đậu con rồi. Bà con ra khơi thông bọng tháo cạn rãnh liền trong ngày, để lâu qua ngày mai là đậu bị thối rễ chết hàng loạt."*
   - **Không làm lần này:** Nếu mặt liếp đang ẩm mát đều, cây mọc xanh khỏe và không có dấu hiệu bọ trĩ/thối gốc.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mặt liếp ẩm tơi (không nứt khô, không đọng vũng rãnh), tỷ lệ cây mọc đều, lá mầm và lá thật xanh mở phẳng, cổ rễ trắng khỏe.
   - *Vệ tinh:* `ndvi` bắt đầu nhích lên sau 10–15 NSG (`green_up` sớm hơn so với đất trống); khi có ảnh trời quang mùa khô, `upland_water_stress` giữ ở mức `>= 0,65–0,75`.
8. **Nguồn trích dẫn uy tín:** IAS & Cục BVTV (quy trình trồng đậu xanh đất lúa, phòng trừ bọ trĩ giai đoạn cây con & lở cổ rễ *Rhizoctonia solani*, khuyến cáo không ngập úng); FAO-56 (`Kc_ini = 0,40`); `pipeline/indices/ecostress.py`.

---

#### Giai đoạn 3: Ra hoa (`ra_hoa`: 20 – 34 NSG | `gdd` 380–664 `[chưa xác minh]`)

##### Việc A1.3: Tưới giữ ẩm chống rụng hoa, kiểm soát sốc nhiệt & phòng sâu đục hoa (`ra_hoa`)
1. **Tên việc & Mã giai đoạn:** Tưới rãnh giữ ẩm nuôi hoa, chống sốc nhiệt & kiểm tra sâu đục hoa — `ra_hoa`
2. **Thời điểm chuẩn:**
   - **20 – 34 NSG** (bắt đầu phân hóa nụ, nở hoa rộ — giai đoạn nhạy cảm bậc nhất với thiếu nước và nhiệt độ cao `>= 35 °C`).
   - *Điều chỉnh theo vụ:* Vụ Xuân Hè (tháng 2–3) tại ĐBSCL thường gặp nắng nóng đỉnh điểm buổi trưa và độ mặn kênh tăng cao; cần kiểm tra nước ngọt trữ sẵn trước kỳ ra hoa.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Duy trì độ ẩm đất ổn định (`Kc_mid` tăng vọt lên `1,05–1,15`) để hoa thụ phấn tốt và đậu trái cao; giảm nhiệt độ tiểu khí hậu tán lá khi `T2M_MAX >= 35 °C`; phát hiện sớm sâu ăn nụ/đục hoa (*Maruca testulalis*).
   - *Nếu thiếu nước lúc ra hoa:* Cây rụng hoa hàng loạt (abscission), tỷ lệ đậu quả sụt giảm 30–60%.
   - *Nếu tưới ngập sũng rãnh nhiều ngày lúc ra hoa:* Rễ thiếu oxy làm rụng hoa sinh lý không kém gì khô hạn, đồng thời kích thích sâu bệnh hại lá/rễ.
   - *Nếu bón dư đạm (Urê) lúc ra hoa:* Cây phát triển cành lá um tùm ("lốp"), kéo dài sinh trưởng sinh dưỡng, ít hoa và dễ thu hút sâu đục quả/phấn trắng.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `upland_water_stress` (ECOSTRESS ESI), `water_deficit_7d`, `heat_days_35c` (`T2M_MAX >= 35 °C`).
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `rain_10d`, `ndvi`, `RH2M`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất tầng rễ 5–10 cm trên liếp, độ mặn nguồn nước tưới (`< 0,5–0,8‰` an toàn; `0,5–0,99‰` hạn chế tưới dồn), tỷ lệ hoa bị sâu kết tơ hoặc đục nụ.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "ra_hoa"` AND (`upland_water_stress < 0.50` OR `water_deficit_7d >= 15–20 mm` `[chưa xác minh]` OR `T2M_MAX >= 35 °C`).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới nếu đất liếp dưới lớp phủ rơm ở độ sâu 5 cm vẫn còn ẩm dẻo, hoặc mới có mưa đều trong 2–3 ngày gần đây (`water_deficit_7d < 10 mm`).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM tưới nước vào giữa trưa nắng gắt (10–15 giờ)** (gây sốc nhiệt bốc hơi nóng làm cháy nụ rụng hoa). **CẤM mở cống lấy nước kênh tưới khi mặn `1,0–1,49‰`** (bật ghim `>= 1,0‰`) và **CẤM TUYỆT ĐỐI** nguồn nước kênh `>= 1,5‰` `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]`. **CẤM bón thêm đạm Urê** khi tán lá đã xanh rậm (`ndvi` cao hơn `normal`). **HOÃN phun xịt** vào sáng sớm lúc hoa đang nở rộ thụ phấn (nếu buộc phải xử lý sâu hại theo chỉ định BVTV, chỉ thao tác vào chiều mát sau 15:00).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` / `khan` – Khi `upland_water_stress < 0,50` hoặc `water_deficit_7d >= 15–20 mm` và có nước ngọt `< 0,5–0,8‰`):** *Kỹ thuật:* Tưới rãnh thấm (bơm nước ngọt `< 0,5–0,8‰`, nếu `0,5–0,99‰` thì hạn chế tưới dồn nhiều lần) vào rãnh 1/2 chiều cao liếp vào **sáng sớm trước 8 giờ hoặc chiều mát sau 16 giờ**, thấm đều trong 2–3 giờ rồi rút bớt nước đọng rãnh. *Lời nông dân:* *"Đậu đang ra hoa mà ruộng thiếu ẩm (hoặc nắng nóng trên 35 độ dễ làm rụng bông). Bà con tranh thủ sáng sớm hoặc chiều mát bơm nước ngọt dưới 0,8 phần ngàn vô rãnh cho thấm ẩm liếp rồi rút ra, tuyệt đối không tưới giữa trưa nắng gắt."*
   - **Phương án 2 (`chuan_bi` – Khi phát hiện tán quá xanh rậm hoặc sâu kết tơ trên chùm hoa):** *Kỹ thuật:* Ngưng bón phân đạm, tăng cường Kali/vi lượng Bo–Canxi qua lá theo khuyến cáo kỹ thuật (tránh phun lúc hoa nở sáng sớm); thăm chùm nụ phát hiện sâu đục quả/sâu xanh tuổi nhỏ và liên hệ cán bộ BVTV xã để được hướng dẫn biện pháp sinh học/an toàn. *Lời nông dân:* *"Thấy nụ hoa bị sâu ăn hoặc kết tơ dính chùm thì bà con báo cán bộ BVTV xã kiểm tra hướng dẫn xử lý kịp lúc sâu còn nhỏ, nhớ làm vào chiều mát để khỏi hại bông và ong thụ phấn."*
   - **Phương án 3 (`khan` – Khi ngoài kênh đã mặn `>= 1,0‰`, đặc biệt `>= 1,5‰`):** *Kỹ thuật:* Đóng kín cống không lấy nước mặn từ kênh; tận dụng nước ngọt tích trong ao/mương vườn (`< 0,5–0,8‰`) tưới nhỏ giọt/tưới gốc tiết kiệm vào chiều mát, phủ dày thêm rơm rạ giữa hai hàng đậu để giảm bốc hơi đất. *Lời nông dân:* *"Nước ngoài sông đang mặn từ 1 phần ngàn trở lên là không mở cống tưới đậu được nữa. Bà con đóng chặt bọng, lấy nước ngọt dành trong ao vườn tưới cầm chừng vô gốc lúc chiều mát và tủ thêm rơm quanh gốc để giữ ẩm cho bông đừng rụng."*
   - **Không làm lần này:** Nếu đất liếp vẫn ẩm mát, nhiệt độ dưới 35 °C và chùm hoa sạch sâu.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Hoa nở vàng đều không bị khô rụng nụ bất thường, tầng đất 5 cm dưới gốc ẩm mát, không còn nước đọng trong rãnh sau 12–24 giờ.
   - *Vệ tinh:* Khi có ảnh ECOSTRESS trời quang trong kỳ này, `upland_water_stress` hồi phục về mức `>= 0,65–0,75`; chuỗi `ndvi` đạt đỉnh ổn định không tụt đột ngột. (Lưu ý ECOSTRESS pixel 70 m rộng hơn thửa nhỏ nên cần kết hợp kiểm tra độ ẩm đất thực địa).
8. **Nguồn trích dẫn uy tín:** FAO-56 (`Kc_mid = 1,15` cho *Beans, dry*); Tài liệu sinh lý nhiệt đậu xanh (ngưỡng `>= 35–40 °C` gây rụng hoa, giảm đậu quả); Cục BVTV (phòng trừ sâu đục quả *Maruca testulalis* giai đoạn nụ–hoa); `ecostress.py`.

---

#### Giai đoạn 4: Tạo quả & Vô hạt (`tao_qua`: 35 – 57 NSG | `gdd` 665–1.099 `[chưa xác minh]`)

##### Việc A1.4: Giữ ẩm nuôi trái non, bổ sung Kali & chặn sâu đục quả (`tao_qua`)
1. **Tên việc & Mã giai đoạn:** Giữ ẩm nuôi trái, cân đối Kali & bảo vệ trái non khỏi sâu đục quả — `tao_qua`
2. **Thời điểm chuẩn:**
   - **35 – 57 NSG** (từ lúc trái non hình thành đến khi hạt vào mẩy, vỏ trái chuyển đầy).
   - *Điều chỉnh theo vụ:* Vụ mùa khô ở Trà Cú (tháng 2–3), đây là lúc nắng mạnh và độ mặn sông Cửu Long lên cao nhất; cần dồn phần nước ngọt dự trữ cho 1–2 lần tưới quyết định giai đoạn vào hạt (`35–50 NSG`).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Đảm bảo nước và dinh dưỡng (đặc biệt là Kali) để hạt chắc mẩy, hạn chế rụng trái non và tỷ lệ trái lép; chặn đứng sâu đục quả (*Maruca* / sâu xanh *Helicoverpa*) trước khi sâu chui sâu vào bên trong vỏ trái.
   - *Nếu thiếu nước nặng ở `35–50 NSG`:* Trái ngắn, hạt nhỏ lép, giảm 30–50% năng suất dù trước đó ra hoa nhiều.
   - *Nếu tưới ngập úng hoặc để ẩm độ cao kéo dài sát thu hoạch:* Dễ phát sinh bệnh đốm lá, phấn trắng, gỉ sắt hoặc thối trái dưới gốc.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `upland_water_stress`, `water_deficit_7d`, `ndvi`.
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `RH2M`, `PRECTOTCORR`, `T2M_MAX`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất vùng rễ 5–10 cm, độ mặn nước ao/mương tưới, số trái non có lỗ đục hoặc phân sâu dính trên chùm trái.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "tao_qua"` AND (`upland_water_stress < 0.50` OR `water_deficit_7d >= 20 mm` `[chưa xác minh]` OR `RH2M > 85%` tạo nguy cơ phấn trắng/gỉ sắt).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới bổ sung khi đậu đã bước sang cuối `tao_qua` (`> 50–55 NSG`, vỏ trái bắt đầu ngả vàng chuẩn bị chín) hoặc vừa có mưa đủ ẩm.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM mở cống lấy nước kênh tưới khi mặn `1,0–1,49‰`** (bật ghim `>= 1,0‰`), **CẤM TUYỆT ĐỐI** nguồn nước kênh `>= 1,5‰` `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]`, hoặc tưới ngập mặt liếp; ở ngưỡng `0,5–0,99‰` theo dõi và hạn chế tưới dồn. **CẤM bón thúc đạm muộn** từ sau 40 NSG (làm cây ra đọt non muộn, chậm chín và sâu đục quả phá mạnh). **HOÃN tưới** nếu sắp có mưa rào trong 24 giờ tới. **CẤM tự ý phun thuốc hóa học sát ngày hái trái** (khi còn `< 10–14 ngày (tới 21 ngày tùy hoạt chất nếu có)` trước thu hoạch `[chưa xác minh thời gian cách ly từng loại]`).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Nuôi hạt chắc giai đoạn `35–50 NSG` khi khô hạn):** *Kỹ thuật:* Tưới rãnh thấm nhẹ 1–2 lần bằng nước ngọt `< 0,5–0,8‰` (nếu `0,5–0,99‰` hạn chế tưới dồn) vào sáng sớm hoặc chiều mát rồi tháo ráo; bổ sung phân Kali (hoặc NPK giàu Kali) nếu đất cát nghèo dinh dưỡng để tăng độ chắc hạt. *Lời nông dân:* *"Đậu đang vô hạt rất cần đủ ẩm để trái dài và chắc hạt. Nếu đất khô mặt và nước thật ngọt dưới 0,5–0,8 phần ngàn, bà con cho nước vô rãnh thấm nhẹ một lượt vào chiều mát rồi tháo cạn ra, không cần bón thêm phân đạm nữa."*
   - **Phương án 2 (`chuan_bi` – Khi kiểm tra thấy sâu đục quả hoặc phấn trắng trên lá):** *Kỹ thuật:* Ngắt bỏ các trái bị sâu đục nặng/lá bệnh già dưới gốc (nếu diện tích nhỏ), thông thoáng luống; liên hệ cán bộ BVTV địa phương hướng dẫn biện pháp sinh học/an toàn đúng thời gian cách ly trước thu hoạch. *Lời nông dân:* *"Vạch chùm trái thấy lỗ sâu đục hoặc lá nổi phấn trắng, bà con ngắt bỏ bớt trái hư và gọi cán bộ BVTV xã chỉ cách xử lý an toàn, nhớ giữ đủ ngày cách ly trước khi hái trái."*
   - **Không làm lần này:** Khi đất đủ ẩm, trái phát triển bình thường và lá khỏe sạch sâu bệnh.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Trái căng mẩy, ít trái rụng hoặc bị sâu đục, lớp đất tầng rễ 5–10 cm ẩm vừa không sũng nước.
   - *Vệ tinh:* `ndvi` duy trì vùng cao ổn định trong 35–48 NSG rồi giảm nhẹ tự nhiên cuối `tao_qua`; `upland_water_stress` (nếu có ảnh trời quang) không rơi xuống vùng hạn nặng `< 0,25–0,49`.
8. **Nguồn trích dẫn uy tín:** FAO-56 (`Kc_mid = 1,15`); IAS / Cục BVTV (chăm sóc tạo quả và phòng sâu đục quả đậu xanh *Maruca testulalis*, *Helicoverpa armigera*, phấn trắng/gỉ sắt); `catalog.json`.

---

#### Giai đoạn 5: Chín & Thu hoạch (`chin`: 58 – 75/80 NSG | `gdd` >= 1.100 `[chưa xác minh]`)

##### Việc A1.5: Ngưng tưới đúng lúc & thu hoạch khô ráo tránh nảy mầm trên cây (`chin`)
1. **Tên việc & Mã giai đoạn:** Ngưng tưới siết khô mặt liếp & thu hoạch đúng độ chín — `chin`
2. **Thời điểm chuẩn:**
   - **58 – 75/80 NSG** (khi `>= 75–80%` số quả trên cây chuyển màu vàng nâu/đen khô vỏ).
   - *Điều chỉnh theo giống:* Giống chín tập trung (thu 1–2 lần) thu hoạch gọn ở ~65–72 NSG; giống chín rải (thu 2–3 đợt) hái lần đầu từ ~58–62 NSG. Vào cuối mùa khô chuyển mưa (tháng 4–5), phải theo dõi sát dự báo mưa để thu hoạch chạy mưa.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Ngưng tưới `7–10 ngày` trước thu hoạch (`Kc_end` giảm về `0,35`) để trái chín đồng loạt, hạt khô chắc, giảm chi phí phơi sấy và tránh tách vỏ/nảy mầm ngay trong trái khi gặp mưa ẩm.
   - *Nếu tưới tiếp sát ngày hái:* Cây kéo dài ra lá non, trái chín không đều, vỏ trái ẩm dễ bị nấm mốc thối hạt.
   - *Nếu thu hoạch trễ lúc nắng gắt khô giòn hoặc gặp mưa lớn:* Trái tự tách vỏ văng hạt ngoài đồng (thất thoát cao) hoặc hạt nảy mầm ngay trong vỏ quả nếu gặp mưa dầm.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `stage` (`chin`, `day_in_season >= 55–58`), `PRECTOTCORR`, `rain_10d`, `RH2M`.
   - *(b) Chỉ số điều kiện kèm theo:* `ndvi` (giảm dần tự nhiên), `T2M_MAX`, dự báo thời tiết mưa dông 3–7 ngày tới.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Tỷ lệ quả khô nâu/đen trên cây (`>= 75–80%`), độ cứng hạt khi cắn thử.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "chin"` (trái bắt đầu chuyển màu vàng nâu).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới nước hoàn toàn từ mốc `7–10 ngày` trước ngày dự kiến thu hoạch. Bỏ qua nhổ cả cây ở lần hái 1 nếu đang trồng giống chín rải nhiều đợt (chỉ hái trái chín đợt 1).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **HOÃN thu hoạch vài giờ** vào sáng sớm nếu quả còn đọng sương ướt đẫm (chờ ráo sương rồi hái nhanh trước nắng trưa gắt để tránh ẩm mốc và tránh nứt vỏ). **CẤM tưới thêm nước** khi `>= 60–70%` trái đã ngả vàng nâu `[chưa xác minh]` (trừ trường hợp giống thu nhiều đợt mà đợt 2–3 vẫn đang còn nhiều trái non đang nuôi hạt). **CẤM dùng hóa chất trừ sâu/bệnh** trong suốt giai đoạn `chin`. **CẤM ủ đống trái đậu ẩm ướt** trong bao kín quá 12–24 giờ sau hái (làm nóng mốc và thối hạt).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Thời tiết nắng ráo bình thường):** *Kỹ thuật:* Ngưng hoàn toàn việc tưới rãnh; thu hoạch vào **sáng sớm khi sương vừa tan (tránh buổi trưa nắng gắt làm trái nứt tung văng hạt)**, phơi ngay trên bạt/sân nắng tới ẩm độ an toàn (`<= 11–12%` `[chưa xác minh]`) trước khi đóng bao bảo quản. *Lời nông dân:* *"Đậu đã vô giai đoạn chín khô, bà con ngưng tưới nước hẳn cho trái chín đều. Sáng sớm ráo sương thì tranh thủ hái hoặc nhổ ngay (tránh hái giữa trưa nắng gắt kẻo trái nổ bung rơi hạt) rồi đem phơi khô liền."*
   - **Phương án 2 (`khan` – Dự báo có mưa lớn / mưa chuyển mùa trong 2–3 ngày tới):** *Kỹ thuật:* Huy động nhân công thu hoạch gấp toàn bộ trái đã già/chuyển vàng (hái chạy mưa), mở rãnh thoát hết nước nếu mưa xuống và dùng quạt gió/sấy nhẹ làm ráo ngay nếu không có nắng phơi. *Lời nông dân:* *"Dự báo 2–3 bữa tới có mưa lớn. Trái đậu nào đã ngả vàng hoặc sậm vỏ thì bà con tranh thủ thu hoạch chạy mưa ngay, kẻo gặp mưa hạt bị mốc hoặc mọc mầm ngay trong trái."*
   - **Không làm lần này:** Nếu trái trên cây còn xanh trên 50% (chưa bước vào pha chín thực sự).
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Vỏ trái khô nâu/đen giòn, hạt căng cứng, ruộng được thu dọn gọn gàng.
   - *Vệ tinh:* `ndvi` sụt rõ rệt từ đỉnh xuống mức đất trống/tàn dư (`<= 0,35`), đánh dấu sự kiện `harvest` trong chuỗi `season_events`.
8. **Nguồn trích dẫn uy tín:** IAS & Cục Trồng trọt (kỹ thuật thu hoạch đậu xanh sáng sớm tránh tách hạt và ngưng tưới trước thu hoạch); FAO-56 (`Kc_end = 0,35` cho đậu khô).

---

#### Giai đoạn 6: Sau thu hoạch & Chuyển tiếp vụ (`sau_gat`: T_gặt đến T_gặt + 3–15 ngày)

##### Việc A1.6: Trả thân lá đậu xanh cải tạo đất & chuẩn bị chuyển tiếp vụ sau (`sau_gat`)
1. **Tên việc & Mã giai đoạn:** Cày vùi thân lá đậu xanh trả đạm cho đất & lập kế hoạch chuyển tiếp vụ — `sau_gat`
2. **Thời điểm chuẩn:**
   - Ngay sau khi thu hoạch trái xong (**T_gặt đến T_gặt + 3–7 ngày**; `min_fallow_days = 3 ngày` theo `catalog.json` khi chuyển `dau_xanh -> lua` hoặc `dau_xanh -> bap` `[chưa xác minh]`).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Toàn bộ thân, lá, rễ và nốt sần đậu xanh còn lại chứa hàm lượng đạm hữu cơ cao (ước tính trả lại cho đất **30–50 kg N/ha** `[chưa xác minh cho từng chân đất ĐBSCL]` tương đương giảm một phần đáng kể phân Urê ở vụ lúa tiếp theo), giúp đất tơi xốp và bổ sung chất hữu cơ tự nhiên.
   - *Nếu đốt bỏ hoặc vứt bỏ hết thân lá đậu xanh:* Mất trắng nguồn phân xanh và lượng đạm sinh học quý giá mà vụ đậu đã tích lũy cho đất.
   - *Nếu cày vùi ngập nước ngay trên đất nặng rồi xuống giống lúa liền trong 1–2 ngày không chờ ráo phân hủy nhẹ:* Có thể gây phân giải yếm khí nhẹ cục bộ (dù nhẹ hơn nhiều so với vùi rơm rạ lúa vì thân đậu xanh tỷ lệ C/N thấp, dễ mục hơn rất nhiều).
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* Sự kiện `harvest` vụ đậu xanh, `cash_crop_seasons_5y`, `soil_rest_status`, `rain_onset` (nếu chuẩn bị quay lại lúa Hè Thu).
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `rain_10d`, `neighbor_flooded_pct`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Lượng sinh khối thân lá đậu còn trên ruộng (có bị bệnh nấm nặng cuối vụ không), thời điểm dự kiến xả nước/làm đất vụ tới.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `harvest` vụ `dau_xanh` vừa hoàn tất.
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua cày vùi thân lá tại chỗ nếu cuối vụ ruộng đậu bị nhiễm rất nặng bệnh héo rũ/lở cổ rễ *Rhizoctonia* hoặc *Sclerotium* (cần thu gom tàn dư mang ra khỏi ruộng tiêu hủy/ủ riêng ngoài bờ để tránh lưu tồn mầm bệnh nếu vụ tới trồng tiếp họ Đậu; nếu quay lại lúa nước thì ngập nước sẽ triệt tiêu phần lớn nấm cạn).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM đốt tàn dư thân lá đậu xanh ngoài đồng** (gây mất đạm N bay hơi và khói bụi). **HOÃN xuống giống lúa Hè Thu ngay sau đậu xanh** nếu vùng ven biển (như Trà Cú) chưa vào mùa mưa ổn định (`rain_onset == None`) và độ mặn kênh còn `>= 1,5–2,0‰`.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Quay lại vụ Lúa tiếp theo `dau_xanh -> lua`):** *Kỹ thuật:* Băm nhỏ và cày vùi toàn bộ thân lá, rễ đậu xanh vào đất ẩm, nghỉ **3–7 ngày** `[chưa xác minh]` rồi dẫn nước ngọt (`< 1,0‰`) vào trục làm đất sạ lúa; **giảm khoảng 20–30% lượng phân đạm (Urê) bón lót/thúc đầu vụ lúa** `[chưa xác minh mức giảm chính xác theo giống lúa ĐBSCL]` nhờ lượng đạm sinh học thân lá đậu để lại. *Lời nông dân:* *"Thu đậu xong bà con đừng đốt bỏ dây lá đậu mà hãy băm vùi trả lại xuống đất. Vụ lúa sau nhờ thân rễ đậu mục mà đất xốp hơn và bớt được một phần phân đạm đầu vụ."*
   - **Phương án 2 (`theo_doi` – Nếu muốn trồng tiếp Bắp `dau_xanh -> bap`):** *Kỹ thuật:* Vùi thân lá đậu xuống rãnh/luống, san chỉnh lại mặt luống để tận dụng đạm hữu cơ cho cây bắp. *Lời nông dân:* *"Sau vụ đậu xanh bà con vùi dây lá đậu xuống đất rồi lên lại luống trồng bắp rất tốt, cây bắp tận dụng được chất đạm từ rễ đậu để lại và không bị sâu bệnh giống nhau."*
   - **Không làm lần này:** Nếu thân lá đậu đã thu cắt làm thức ăn gia súc/ủ phân chuồng sạch sẽ.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Thân lá đậu được băm vùi đều trong tầng đất mặt, không có đống tro đốt.
   - *Vệ tinh:* `ndvi` giữ ở mức đất trống (`<= 0,35`), không có điểm dị thường nhiệt FIRMS báo cháy đồng; sổ đất ghi nhận `cash_crop_seasons_5y` tăng thêm `+1` vụ và đặt lại bộ đếm `consecutive_rice_seasons = 0`.
8. **Nguồn trích dẫn uy tín:** CLRRI & CTU (lượng đạm sinh học cây đậu xanh để lại ~30–50 kg N/ha `[chưa xác minh riêng từng chân đất ĐBSCL]`, cải tạo độ xốp tầng canh tác); `catalog.json` (`dau_xanh -> lua` được ưu tiên); `soil_log.py`.

---

### A.2. Phần 2 — Ma trận biến đổi chỉ số đặc thù cho Đậu xanh ĐBSCL (`A.2.1` – `A.2.10`)

#### A.2.1. `upland_water_stress` (ECOSTRESS `ECO_L4T_ESI`, 70 m, `0–1`, `MAX_AGE_DAYS = 16`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Tỷ số `ET thực tế / ET tiềm năng` (thang `0–1`) trích từ ảnh nhiệt ECOSTRESS trên Trạm Vũ trụ ISS (độ phân giải `70 m`, chỉ kích hoạt cho cây màu `rice == false`). Giá trị càng gần `1` là tán lá đậu xanh đang thoát hơi nước bình thường và mát; tụt xuống `< 0,50` là khí khổng đóng do thiếu ẩm vùng rễ hoặc sốc nhiệt. Vì độ trễ/tần suất ảnh vệ tinh có thể thưa nên pipeline đặt giới hạn tuổi ảnh `MAX_AGE_DAYS = 16 ngày` `[chưa xác minh]`; quá 16 ngày hoặc bị mây che thì `upland_water_stress == null`.
   - *Lời nông dân:* *"Mức độ cây đậu nóng khát nước nhìn từ ảnh nhiệt trên cao lúc trời quang."* (Tuyệt đối không dùng từ `ESI`, `ET`, `ET₀`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` / `sau_gat` | Không áp dụng (chưa có tán lá đậu; chỉ đọc `soil_moisture_anomaly` & `water_deficit_7d`) | — | — | — |
   | `cay_con` (0–19 NSG) | `0,75 – 1,00` | `0,50 – 0,74` | `0,25 – 0,49` `[chưa xác minh]` | `< 0,25` (`0,00 – 0,24` `[chưa xác minh]`) |
   | **`ra_hoa` / `tao_qua`** (20–57 NSG — cực kỳ nhạy) | `0,75 – 1,00` | `0,50 – 0,74` `[chưa xác minh]` | **`0,25 – 0,49`** `[chưa xác minh]` | **`< 0,25`** (`0,00 – 0,24` `[chưa xác minh]`, nguy cơ rụng hoa/lép trái hàng loạt) |
   | `chin` (58–75/80 NSG) | `>= 0,40` `[chưa xác minh]` (giảm tưới tự nhiên để trái chín đều) | `< 0,40` đầu kỳ `chin` khi còn trái non `[chưa xác minh]` | Chỉ tưới nhẹ nếu quá sớm trước `~62–65 NSG` `[chưa xác minh]` | Bỏ qua cảnh báo tưới ở `7–10 ngày` cuối trước hái `[chưa xác minh]` |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `water_deficit_7d`, `heat_days_35c`, `salinity_forecast_max`, `rain_10d`, `ndvi`, `confidence`.
   - *Luật tổ hợp:* `crop == "dau_xanh"` **AND** `stage IN ["ra_hoa", "tao_qua"]` **AND** `upland_water_stress < 0,50` **AND** `salinity_forecast_max < 1,0‰` → kích hoạt tưới rãnh thấm ngay. Nếu `upland_water_stress == null` (mây che hoặc quá `16 ngày`), hạ `confidence` và chuyển sang đọc `water_deficit_7d` + `heat_days_35c`.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `0,50–0,74`):** *Kỹ thuật:* Rà rãnh tưới và trữ nước ngọt vào mương; giữ lớp rơm tủ gốc. *Lời nông dân:* *"Ảnh nhiệt báo lá đậu hơi ấm khát nhẹ, bà con thăm ẩm đất dưới gốc và chuẩn bị nguồn nước ngọt sẵn sàng."*
   - **Phương án 2 (`chuan_bi` – `0,25–0,49`):** *Kỹ thuật:* Tưới rãnh thấm nhẹ 1/2–2/3 chiều cao liếp bằng nước ngọt `< 0,8‰` (tối đa `< 1,0‰`) vào sáng sớm hoặc chiều mát rồi rút cạn rãnh sau 2–3 giờ. *Lời nông dân:* *"Cây đậu bắt đầu khát nước rõ, bà con cho nước ngọt thấm nhẹ vô rãnh vào chiều mát rồi rút ra ngay, đừng để ngập tràn mặt liếp."*
   - **Phương án 3 (`khan` – `0,00–0,24` ở `ra_hoa`/`tao_qua`):** *Kỹ thuật:* Tưới rãnh cứu hoa/quả khẩn cấp (nếu nước ngọt sẵn), kiểm tra sâu/bọ trĩ đi kèm nắng nóng. *Lời nông dân:* *"Ruộng đậu đang khát gắt đúng lúc trổ bông–vô trái, cần tưới thấm nước ngọt liền trong chiều nay để giữ bông không rụng."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** cảnh báo `upland_water_stress` khi `stage == "chin"` (7–10 ngày cuối). **CẤM** tưới rãnh nếu `salinity_forecast_max >= 1,0‰` (khi không có ao ngọt riêng) hoặc **CẤM** bơm tràn ngập lên đỉnh mặt liếp. **HOÃN** tưới nếu dự báo `rain_10d` sắp có mưa lớn trong 24 giờ tới.
5. **Giải quyết xung đột đa chỉ số:**
   - Thửa đậu ở ĐBSCL thường nhỏ (2–5 công, 2.000–5.000 m²), nhỏ hơn pixel `70 m` (~5 công) của ECOSTRESS nên dễ bị "nhiễu rìa" từ mương nước hoặc ruộng lúa xung quanh; hoặc ảnh đã cũ gần 16 ngày không phản ánh lần tưới hôm qua. Khi `upland_water_stress` xung đột với `water_deficit_7d` hoặc thực địa, **LUÔN ưu tiên `water_deficit_7d` + sờ tay kiểm tra độ ẩm đất sâu 5 cm trên liếp**.
6. **Nguồn trích dẫn uy tín:** NASA ECOSTRESS Level-4 Evaporative Stress Index (`ECO_L4T_ESI`) Product Guide; `pipeline/indices/ecostress.py` (`MAX_AGE_DAYS = 16` `[chưa xác minh]`).

#### A.2.2. `water_deficit_7d` (`mm/7 ngày`, `Kc` đậu xanh FAO-56: `0,40 / 1,15 / 0,35`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Mức thâm hụt nước cộng dồn 7 ngày = `(ET₀ × Kc) − Mưa hữu hiệu`, tính theo FAO-56 cho cây đậu xanh cạn (`Kc đầu vụ = 0,40`, `Kc giữa vụ ra hoa–làm quả = 1,15`, `Kc cuối vụ chín = 0,35`). Chỉ số này cập nhật liên tục từ khí tượng POWER khi ảnh nhiệt vệ tinh bị mây che.
   - *Lời nông dân:* *"Lượng nước nắng bốc hơi nhiều hơn lượng mưa rơi xuống ruộng đậu trong 7 ngày qua."* (Không dùng `ET₀`, `Kc`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` | Không cảnh báo thiếu ẩm nếu chuẩn bị làm đất khô; chỉ nhắc đủ ẩm gieo hạt | `10 – 19 mm` | `>= 20 mm` (tưới ẩm nhẹ trước khi rạch hàng gieo) `[chưa xác minh]` | Đất nứt nẻ quá khô không nảy mầm nổi |
   | `cay_con` (0–19 NSG, `Kc = 0,40`) | `< 10 mm` | `10 – 14,9 mm` `[chưa xác minh]` | `15 – 24,9 mm` `[chưa xác minh]` | `>= 25 mm` `[chưa xác minh]` |
   | **`ra_hoa` / `tao_qua`** (20–57 NSG, `Kc = 1,15`) | `< 10 mm` | `10 – 14,9 mm` `[chưa xác minh]` | **`15 – 24,9 mm`** `[chưa xác minh]` | **`>= 25 mm`** `[chưa xác minh]` (hoặc kèm `upland_water_stress < 0,50`) |
   | `chin` (58–75/80 NSG, `Kc = 0,35`) | Mọi mức bình thường ở `7–10 ngày` cuối `[chưa xác minh]` | `15 – 24,9 mm` ở đầu `chin` `[chưa xác minh]` | Chỉ xử lý nếu hạt còn non chưa vô chắc | **Bỏ qua** cảnh báo thiếu nước cuối vụ |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `PRECTOTCORR`, `rain_10d`, `salinity_forecast_max`, `heat_days_35c`, `soil_moisture_anomaly`.
   - *Luật tổ hợp:* `water_deficit_7d >= 15–25 mm` **AND** `stage IN ["cay_con", "ra_hoa", "tao_qua"]` **AND** `salinity_forecast_max < 1,0‰` **AND NOT** (`PRECTOTCORR >= 15 mm/24h` sắp tới) → tưới thấm rãnh.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `10–14,9 mm`):** *Kỹ thuật:* Giữ rơm tủ gốc, kiểm tra mực nước mương dự trữ. *Lời nông dân:* *"Bảy ngày qua nắng bốc hơi hơi nhỉnh hơn mưa, bà con giữ lớp rơm tủ gốc và coi lại mực nước ngọt trong mương."*
   - **Phương án 2 (`chuan_bi` – `15–24,9 mm` ở `cay_con`/`ra_hoa`/`tao_qua`):** *Kỹ thuật:* Lên lịch tưới thấm rãnh hoặc tưới vòi/nhỏ giọt bằng nước ngọt `< 0,8‰` vào sáng sớm hoặc chiều mát. *Lời nông dân:* *"Ruộng đậu đã hụt ẩm khá nhiều trong tuần qua, bà con nên cho nước ngọt thấm nhẹ vô rãnh vào chiều mát để cây giữ bông giữ trái."*
   - **Phương án 3 (`khan` – `>= 25 mm` kèm `ra_hoa`/`tao_qua`):** *Kỹ thuật:* Tưới thấm rãnh ngay (đặc biệt khi kết hợp `heat_days_35c`), sau 2–3 giờ tháo nước thừa ra khỏi rãnh. *Lời nông dân:* *"Tuần qua trời nắng bốc hơi mạnh làm cây đậu hụt nước gắt, bà con tưới thấm giữ ẩm rãnh liền chiều nay (nhớ chỉ dùng nước ngọt)."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** tưới ở `stage == "chin"` (7–10 ngày cuối trước hái). **HOÃN** tưới nếu vừa có mưa thật ngoài đồng hoặc dự báo mưa lớn. **CẤM** tưới rãnh khi kênh mặn `>= 1,0‰` mà không có ao trữ ngọt độc lập.
5. **Giải quyết xung đột đa chỉ số:**
   - Vì dữ liệu NASA POWER có thể trễ tới `MAX_LAG_DAYS = 7 ngày` và ô lưới khí tượng rộng (~50 km), nếu nông dân mới tưới rãnh hôm qua nhưng `water_deficit_7d` vẫn báo cao, **tin vào độ ẩm đất nắm tay ở tầng 5–10 cm trên liếp**; ngược lại nếu `upland_water_stress == null` do mây, `water_deficit_7d` là căn cứ chính.
6. **Nguồn trích dẫn uy tín:** FAO Irrigation and Drainage Paper No. 56 (FAO-56, Bảng 12 – *Beans, dry*: `Kc_ini = 0,40`, `Kc_mid = 1,15`, `Kc_end = 0,35`); `pipeline/indices/weather.py` `[chưa xác minh ngưỡng mm cụ thể cho đậu ĐBSCL]`.

#### A.2.3. `soil_moisture_anomaly` (SMAP L4, 9 km, `%`, luôn `confidence == "thap"`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Độ lệch phần trăm độ ẩm đất tầng rễ vùng rộng từ vệ tinh SMAP L4 (ô lưới `9 km`) so với trung bình nhiều năm cùng kỳ. Do độ phân giải 9 km trùm lên cả đất lúa, vườn cây, sông rạch và khu dân cư nên hệ thống **LUÔN gán `confidence == "thap"`** khi đọc riêng chỉ số này cho 1 thửa đậu xanh.
   - *Lời nông dân:* *"Độ ẩm đất cả vùng quanh xã đang khô hay ướt hơn mức quen mọi năm."* (Tuyệt đối không dùng từ `SMAP`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` / `sau_gat` | `-10% đến +10%` `[chưa xác minh]` | `-20% đến -11%` hoặc `+11% đến +25%` `[chưa xác minh]` | `-35% đến -21%` (đất vùng khô hạn, lo nguồn nước tưới) hoặc `+26% đến +45%` (vùng còn ẩm cao, phải lên liếp cao) `[chưa xác minh]` | `< -35%` (hạn vùng rộng) hoặc `> +45%` (vùng quá ướt nguy cơ úng) `[chưa xác minh]` |
   | `cay_con` / `ra_hoa` / `tao_qua` | `-10% đến +10%` | `-20% đến -11%` hoặc `+11% đến +25%` | `-35% đến -21%` (áp lực thiếu nước ngọt chung) hoặc `+26% đến +45%` (ẩm vùng cao, dễ lở cổ rễ/phấn trắng) | `< -35%` kèm `water_deficit_7d >= 25 mm` hoặc `> +45%` kèm mưa lớn |
   | `chin` | `-20% đến +10%` (khô ráo thuận lợi thu hái) | `+11% đến +25%` | `+26% đến +45%` (theo dõi ẩm mốc hạt) | `> +45%` kèm mưa → nguy cơ nảy mầm/thối trái |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `water_deficit_7d`, `upland_water_stress`, `rain_10d`, `salinity_forecast_max`, `neighbor_flooded_pct`.
   - *Luật tổ hợp:* **KHÔNG BAO GIỜ** dùng `soil_moisture_anomaly` đơn lẻ để ra lệnh tưới/tháo cho 1 ruộng đậu (`confidence == "thap"`). Dùng làm lớp bối cảnh: `soil_moisture_anomaly < -20%` **AND** `water_deficit_7d >= 15 mm` → tăng mức cảnh báo thiếu nước vùng; `soil_moisture_anomaly > +25%` **AND** `PRECTOTCORR >= 30 mm` → báo nguy cơ ngập úng diện rộng khó tiêu thoát.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `-20% đến -11%` hoặc `+11% đến +25%`):** *Kỹ thuật:* Ghi nhận bối cảnh vùng, kiểm tra mực nước mương nội đồng và độ thông thoáng rãnh thoát. *Lời nông dân:* *"Đất cả vùng quanh xã đang hơi khô/hơi ướt hơn mọi năm, bà con ngó chừng mực nước mương và rãnh thoát trên liếp nhà mình."*
   - **Phương án 2 (`chuan_bi` – `-35% đến -21%` hoặc `+26% đến +45%`):** *Kỹ thuật:* Nếu khô vùng (`< -21%`), ưu tiên trữ nước ngọt sớm trước khi mực mương tụt; nếu ướt vùng (`> +26%`), kiểm tra cống/máy bơm tháo rãnh tránh ngập chân liếp. *Lời nông dân:* *"Cả vùng đang thiếu ẩm/dư ẩm rõ rệt, bà con nhớ kiểm tra thực tế độ ẩm đất trên liếp đậu trước khi quyết định tưới hoặc khơi rãnh tháo nước."*
   - **Phương án 3 (`khan` – `< -35%` hoặc `> +45%` kèm chỉ số mưa/hạn):** *Kỹ thuật:* Kích hoạt kiểm tra nguồn nước cộng đồng/mương trữ hoặc trực bơm tiêu úng. *Lời nông dân:* *"Đất cả vùng đang khô hạn/quá ẩm ở mức gắt, bà con chủ động trữ nước ngọt hoặc chuẩn bị bơm thoát rãnh kịp thời."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** ra quyết định tưới/bơm tốn kém chỉ dựa vào `soil_moisture_anomaly` khi chưa đối chiếu `water_deficit_7d` và sờ đất trên liếp (`confidence == "thap"`).
5. **Giải quyết xung đột đa chỉ số:**
   - Nếu `soil_moisture_anomaly` báo vùng rất ẩm (`> +30%` do các xã xung quanh đang lấy nước sạ lúa) nhưng ruộng đậu lên liếp cao của hộ thực tế đang khô trắng (`upland_water_stress < 0,50`, sờ đất khô rời): **THỰC ĐỊA & `upland_water_stress`/`water_deficit_7d` THẮNG** vì SMAP 9 km phản ánh cả ruộng lúa ngập xung quanh.
6. **Nguồn trích dẫn uy tín:** NASA SMAP Level-4 Global 9 km Root-Zone Soil Moisture; `pipeline/indices/climate.py` (`confidence == "thap"`, các mốc `%` `[chưa xác minh]`).

#### A.2.4. `rain_10d` & `PRECTOTCORR` (kèm lưu ý `rain_onset` nếu trồng Hè Thu sớm đầu mùa mưa)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Lượng mưa ngày (`PRECTOTCORR`, mm/ngày) và tổng mưa 10 ngày (`rain_10d` so với bình thường nhiều năm) từ IMERG/NASA POWER. Cây đậu xanh rễ cạn cực kỳ sợ ngập úng ở `cay_con` (thối rễ trong 24–48 giờ ngập) và sợ mưa dầm lúc `chin` (trái đen, hạt nảy mầm ngay trên cây). Nếu hộ trồng đậu xanh **lấp vụ Hè Thu sớm đầu mùa mưa** (tháng 4–5), cần đọc kèm `rain_onset` (`5 ngày >= 40 mm` trong cửa sổ `04-01` đến `09-30` `[chưa xác minh]`) để tránh dông lốc đầu mùa làm úng cây con hoặc xói hạt mới gieo.
   - *Lời nông dân:* *"Lượng mưa từng ngày và tổng lượng mưa 10 ngày qua ít hay nhiều hơn mọi năm (kèm dấu hiệu mùa mưa đã vào ổn định hay chưa)."* (Không dùng `IMERG`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` | Đất ráo vừa ẩm gieo hạt; nếu trồng đầu mùa mưa thì xem `rain_onset` | Mưa dông đầu mùa rải rác `15–25 mm/ngày` `[chưa xác minh]` | `PRECTOTCORR >= 30 mm/ngày` `[chưa xác minh]` làm nhão đất | Mưa lớn `>= 50 mm/ngày` ngập ruộng trước gieo |
   | `cay_con` (0–19 NSG) | Mưa nhẹ thấm đều, không đọng vũng | Mưa dông đơn lẻ `15–25 mm/ngày` `[chưa xác minh]` | `PRECTOTCORR >= 30 mm/ngày` `[chưa xác minh]` (rãnh có nguy cơ ứ nước) | **`PRECTOTCORR >= 50 mm/ngày`** `[chưa xác minh]` (úng rễ, bùng lở cổ rễ) |
   | `ra_hoa` / `tao_qua` (20–57 NSG) | Đủ ẩm ráo | `rain_10d` giảm `30–50%` so với TB hoặc mưa vừa `20–30 mm/ngày` `[chưa xác minh]` | `rain_10d < 30%` bình thường (nguy cơ hạn) hoặc mưa to `30–49 mm/ngày` (rụng bông) `[chưa xác minh]` | Mưa lớn kéo dài `>= 50 mm/ngày` ngập rãnh hoặc hạn kiệt không mưa kèm `water_deficit_7d >= 25 mm` |
   | **`chin`** (58–75/80 NSG) | Nắng ráo | Sương mù/mưa nhỏ rải rác | **`PRECTOTCORR >= 20–30 mm/ngày`** `[chưa xác minh]` | **`PRECTOTCORR >= 40–50 mm/ngày`** `[chưa xác minh]` (hạt đen/nảy mầm trên cây) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `rain_onset`, `neighbor_flooded_pct`, `water_deficit_7d`, `soil_moisture_anomaly`, các chỉ số bệnh (`RH2M`, `T2M`).
   - *Luật tổ hợp:* `stage == "chin"` **AND** (`PRECTOTCORR >= 20–30 mm/ngày` OR dự báo mưa lớn) → phát lệnh **thu hoạch chạy mưa ngay**. `stage == "cay_con"` **AND** `PRECTOTCORR >= 30–50 mm/ngày` → khơi rãnh tháo nước khẩn trong `< 12 giờ`. Nếu trồng đầu mùa mưa (tháng 4–5): kiểm tra `rain_onset` và `rain_onset_15d_prob` để tránh gieo đúng đợt mưa dông cực đoan hoặc khô hạn giả giữa 2 đợt mưa đầu mùa.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – mưa `15–25 mm/ngày` hoặc `rain_10d` chớm hụt):** *Kỹ thuật:* Kiểm tra miệng rãnh thoát nước ra mương, dọn cỏ nghẹt rãnh. *Lời nông dân:* *"Mới có mưa vừa hoặc lượng mưa 10 ngày hơi lệch mọi năm, bà con kiểm tra lại rãnh thoát nước coi có bị ứ chỗ nào không."*
   - **Phương án 2 (`chuan_bi` – `>= 30 mm/ngày` ở `cay_con`/`chin`):** *Kỹ thuật:* Nếu `cay_con`, khơi thông rãnh thoát triệt để; nếu `chin`, tranh thủ nắng ráo hái ngay lứa trái đã già đen/vàng vỏ. *Lời nông dân:* *"Trời sắp hoặc vừa có mưa lớn, nếu đậu còn nhỏ bà con khơi rãnh cho rút nước lẹ; nếu trái đã già thì tranh thủ hái chạy mưa ngay kẻo thối hột."*
   - **Phương án 3 (`khan` – `>= 50 mm/ngày`):** *Kỹ thuật:* Bơm tát nước khỏi rãnh/mương vườn ngay trong `< 12 giờ` (không để nước ngập chân liếp quá 24 giờ); ở `chin` thì thu hoạch dứt điểm toàn bộ trái chín. *Lời nông dân:* *"Mưa dầm lớn dễ ngập úng thúi rễ đậu hoặc làm hột nảy mầm trên cây, bà con phải bơm rút nước rãnh liền trong ngày."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** cày xới đất khi mưa vừa làm nhão bùn (`>= 30 mm`). **HOÃN** hái đậu vài giờ vào sáng sớm nếu đêm qua có mưa nhỏ làm vỏ trái còn ướt sũng (chờ nắng ráo ráo sương hái để khỏi ẩm mốc, trừ trường hợp hái chạy bão). **HOÃN** gieo hạt đầu mùa mưa nếu `rain_onset` chưa ổn định và ruộng không có nguồn nước tưới mồi khi bị "khô hạn giả".
5. **Giải quyết xung đột đa chỉ số:**
   - Mưa đối lưu ĐBSCL thường cục bộ theo đám mây nhỏ: vệ tinh báo mưa `30 mm` nhưng tại ruộng chỉ lắc rắc vài giọt (hoặc ngược lại). Nếu báo mưa nhưng ruộng khô, dựa vào **lượng mưa thực đo tại ruộng/xã** để quyết định tưới hoặc không.
6. **Nguồn trích dẫn uy tín:** Đài KTTV khu vực Nam Bộ; NASA POWER / GPM IMERG; `pipeline/indices/weather.py` & `climate.py` (`rain_onset` `[chưa xác minh ngưỡng mm cụ thể cho đậu]`).

#### A.2.5. `heat_days_35c` & `T2M_MAX` (trọng tâm `ra_hoa`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* `T2M_MAX` là nhiệt độ không khí cực đại ngày (`°C`), còn `heat_days_35c` đếm số ngày có `T2M_MAX >= 35 °C` (`heat_threshold_c = 35` `[chưa xác minh riêng cho đậu xanh ĐBSCL]`). Cây đậu xanh có ngưỡng nhiệt phát triển thích hợp `28–32 °C`; khi `T2M_MAX >= 35–38 °C` đúng giai đoạn `ra_hoa`, hạt phấn giảm sức sống nhanh, hoa rụng hàng loạt và trái ít hạt.
   - *Lời nông dân:* *"Nhiệt độ cao nhất ban ngày và số ngày nắng nóng gắt từ 35 độ trở lên (nhất là lúc đậu đang trổ bông)."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` / `sau_gat` | `< 35 °C` | `>= 35 °C` (nhắc giữ ẩm mương/tủ rơm trước khi gieo) | `>= 35 °C` kéo dài kèm đất khô | Hạn nóng gay gắt không đủ nước tưới đầu vụ |
   | `cay_con` (0–19 NSG) | `< 34 °C` | `34–34,9 °C` hoặc `>= 35 °C` 1–2 ngày khi đất đủ ẩm | `heat_days_35c >= 3 ngày` kèm thiếu ẩm `[chưa xác minh]` | `>= 35–38 °C` kèm khô hạn nặng làm héo cây con |
   | **`ra_hoa`** (20–34 NSG — trọng tâm) | `< 34 °C`, `0 ngày >= 35 °C` | `34–34,9 °C` `[chưa xác minh]` | **`heat_days_35c >= 1–2 ngày`** liên tiếp `[chưa xác minh]` ngay trước/đầu `ra_hoa` | **`heat_days_35c >= 3 ngày`** liên tiếp (`T2M_MAX >= 35–38 °C` `[chưa xác minh]`) ngay trong `ra_hoa` kèm khô hạn |
   | `tao_qua` (35–57 NSG) | `< 35 °C` | `>= 35 °C` 1 ngày | `heat_days_35c >= 2–3 ngày` `[chưa xác minh]` | `>= 35–38 °C` kéo dài kèm `upland_water_stress < 0,25` `[chưa xác minh]` (ép chín sớm, lép trái) |
   | `chin` (58–75/80 NSG) | `< 37 °C` (nắng ấm giúp trái khô nhanh, dễ thu hái) | — | — | Bỏ qua cảnh báo nóng (trừ bảo vệ sức khỏe người hái buổi trưa) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `water_deficit_7d`, `salinity_forecast_max`, `RH2M` (nóng khô kéo bọ trĩ).
   - *Luật tổ hợp:* `stage == "ra_hoa"` **AND** (`heat_days_35c >= 1–2 ngày` ở mức `chuan_bi`, hoặc `heat_days_35c >= 3 ngày` kèm `T2M_MAX >= 35–38 °C` ở mức `khan` theo `R-DX-03` `[chưa xác minh]`) **AND** `water_deficit_7d >= 15 mm` **AND** `salinity_forecast_max < 1,0‰` → kích hoạt tưới rãnh làm mát + tủ rơm gốc + thăm bọ trĩ.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `34–34,9 °C` hoặc nóng nhẹ ở `cay_con`):** *Kỹ thuật:* Giữ lớp rơm phủ luống không để đất nóng nứt, kiểm tra bọ trĩ ở đọt non. *Lời nông dân:* *"Trời bắt đầu nắng nóng gần 35 độ, bà con kiểm tra lớp rơm phủ gốc và ngó chừng bọ trĩ chích đọt."*
   - **Phương án 2 (`chuan_bi` – `1–2 ngày >= 35 °C` sát/đầu `ra_hoa`):** *Kỹ thuật:* Tưới rãnh thấm làm mát tiểu khí hậu vào sáng sớm hoặc chiều mát bằng nước ngọt `< 0,8–1,0‰`. *Lời nông dân:* *"Sắp hoặc đang có nắng nóng 35 độ ngay lúc đậu trổ bông, bà con tưới thấm nhẹ nước ngọt vô rãnh vào chiều mát để làm dịu nhiệt giữ bông."*
   - **Phương án 3 (`khan` – `>= 3 ngày` có `T2M_MAX >= 35–38 °C` trong `ra_hoa` kèm khô):** *Kỹ thuật:* Tưới thấm giữ ẩm rãnh đều hơn (không ngập mặt liếp) + bổ sung nước ngọt dự phòng; theo dõi chặt bọ trĩ. *Lời nông dân:* *"Nắng nóng gắt kéo dài đúng kỳ đậu trổ bông rất dễ làm rụng bông rụng trái non, bà con ưu tiên tưới thấm giữ mát gốc ngay chiều mát nếu có nước ngọt."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** tưới phun lên ngọn lúc trưa nắng gắt (10–15 giờ, dễ cháy lá và làm hỏng hoa đang nở) hoặc **CẤM** tưới rãnh bằng nước mặn `>= 1,0‰` để "giải nhiệt" (muối tích tụ làm rụng hoa nhanh hơn). **BỎ QUA** cảnh báo nhiệt khi `stage == "chin"`.
5. **Giải quyết xung đột đa chỉ số:**
   - Nếu `heat_days_35c >= 3 ngày` ở `ra_hoa` NHƯNG ngoài sông mặn `salinity_forecast_max >= 1,0‰`: **CHỐNG MẶN THẮNG** — cấm mở cống lấy nước kênh tưới giải nhiệt; chỉ dùng ao trữ ngọt độc lập (nếu có) và tăng tủ rơm che mát đất.
6. **Nguồn trích dẫn uy tín:** Tài liệu sinh lý nhiệt *Vigna radiata* (ngưỡng sốc nhiệt trổ hoa `35–40 °C`); `knowledge.sample.json` (`heat_threshold_c = 35`); `pipeline/indices/weather.py` `[chưa xác minh số ngày cụ thể cho ĐBSCL]`.

#### A.2.6. `salinity_forecast_max` (`‰`, theo 4 giai đoạn + lead time dự báo)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Độ mặn tối đa dự báo của nguồn nước sông/kênh tại trạm địa phương (SIWRR / Đài KTTV Nam Bộ) theo đơn vị `‰`, kèm thời gian dẫn (`lead time` tới `21 ngày`). Đậu xanh thuộc nhóm cây họ Đậu rất mẫn cảm mặn (Maas & Hoffman FAO-29: ngưỡng bắt đầu giảm năng suất ở đất bão hòa chỉ `~1,0–1,8 dS/m`), nên ngưỡng nước tưới an toàn của đậu xanh khắt khe hơn lúa (`< 0,5–0,8‰` an toàn; bật ghim từ `1,0‰` theo `catalog.json`).
   - *Lời nông dân:* *"Độ mặn cao nhất dự báo ngoài sông rạch theo đơn vị phần ngàn (và còn bao nhiêu ngày nữa mặn tràn tới)."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`) & `lead time`:**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường (An toàn) | Mức 2: `theo_doi` (Lợ nhẹ) | Mức 3: `chuan_bi` (Bật ghim `>= 1,0‰`) | Mức 4: `khan` (Khẩn / Cấm tuyệt đối) |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` (Chuẩn bị xuống giống) | **`< 0,5 – 0,8‰`** `[chưa xác minh]` | `0,5 – 0,99‰` `[chưa xác minh]` (hạn chế tưới dồn, ưu tiên trữ ngọt mương) | `1,0 – 1,49‰` `[chưa xác minh]` (**CẤM mở cống** lấy nước kênh; chỉ xuống giống nếu hộ **đã có ao trữ ngọt độc lập đủ dùng**) | **`>= 1,5‰`** `[chưa xác minh]` (**KHẨN – CẤM TUYỆT ĐỐI xuống giống** nếu không có ao trữ ngọt độc lập) |
   | `cay_con` (0–19 NSG — cực nhạy) | **`< 0,5 – 0,8‰`** `[chưa xác minh]` | `0,5 – 0,99‰` (tưới thưa, không để mặt liếp khô trắng bốc muối) | **`1,0 – 1,49‰`** (**CẤM mở cống** lấy nước kênh tưới; chuyển sang ao trữ ngọt) | **`>= 1,5‰`** (**KHẨN – CẤM TUYỆT ĐỐI** mọi nguồn nước kênh; phủ rơm giữ ẩm chống bốc mặn) |
   | `ra_hoa` / `tao_qua` (20–57 NSG) | **`< 0,5 – 0,8‰`** `[chưa xác minh]` | `0,5 – 0,99‰` (hạn chế tưới dồn nhiều lần gây tích muối trên mặt liếp) | **`1,0 – 1,49‰`** (**CẤM mở cống** lấy nước kênh; dùng ao trữ ngọt dự phòng) | **`>= 1,5‰`** (**KHẨN – CẤM TUYỆT ĐỐI** lấy nước kênh tưới đậu) |
   | `chin` (58–75/80 NSG) | `< 1,0‰` | `1,0 – 1,49‰` (ngưng tưới hoàn toàn cuối vụ) | — (cuối vụ đậu đã cắt nước tự nhiên, không lấy thêm nước kênh) | `>= 1,5‰` (đóng kín cống bọng giữ đồng, thu hoạch xong sớm) |
   | *Phân tầng theo `lead time`:* | `<= 7 ngày`: áp dụng ngay | `8 – 14 ngày`: tranh thủ lấy đầy mương/ao trữ ngọt khi sông còn `< 0,5–0,8‰` | `15 – 21 ngày`: cảnh báo sớm để tính lại lịch xuống giống hoặc bơm trữ nước | Đang giảm từ `>= 1,5‰` xuống `< 0,8‰`: nhắc kiểm tra lại nước ngoài vàm bằng máy đo mặn trước khi mở cống |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `water_deficit_7d`, `heat_days_35c`, `rain_10d`.
   - *Luật tổ hợp:* `crop == "dau_xanh"` **AND** `salinity_forecast_max >= 1,0‰` → kích hoạt ghim mặn (`pinned_salinity_from = 1.0`), **CHẶN** mọi lệnh mở cống lấy nước kênh. Nếu `stage == "truoc_vu"` **AND** `salinity_forecast_max >= 1,5‰` **AND NOT** (`co_ao_tru_ngot_doc_lap`) → kích hoạt luật `R-DX-01` (**CẤM XUỐNG GIỐNG**).
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `0,5–0,99‰` hoặc cảnh báo xa `15–21 ngày`):** *Kỹ thuật:* Hạn chế tưới dồn nhiều lần trên kênh lợ nhẹ; nếu nước sông hiện tại còn ngọt (`< 0,5–0,8‰`) và dự báo mặn tăng sau 8–14 ngày thì bơm trữ ngay vào mương/ao kín và phủ rơm mặt liếp. *Lời nông dân:* *"Nước sông bắt đầu hơi lợ nhẹ hoặc dự báo vài tuần nữa mặn lên, bà con tranh thủ lúc nước còn ngọt bơm trữ đầy mương ao và phủ rơm giữ ẩm sẵn."*
   - **Phương án 2 (`chuan_bi` – `1,0–1,49‰`):** *Kỹ thuật:* Đóng kín cống/bọng thông ra kênh rạch; chỉ tưới tiết kiệm bằng nước ao trữ ngọt độc lập (nếu có). *Lời nông dân:* *"Độ mặn ngoài kênh đã tới mức nguy hiểm cho cây đậu (1,0–1,49 phần ngàn), bà con tuyệt đối đóng kín cống không lấy nước sông lên tưới nữa, chỉ xài nước ao ngọt trữ sẵn."*
   - **Phương án 3 (`khan` – `>= 1,5‰`):** *Kỹ thuật:* Ở `truoc_vu`, hủy/hoãn xuống giống nếu không có ao trữ ngọt riêng; đang có cây thì khóa tuyệt đối nước kênh, tăng tủ rơm tránh muối mao dẫn từ tầng dưới bốc lên mặt liếp. *Lời nông dân:* *"Nước kênh ngoài sông đã mặn gắt (từ 1,5 phần ngàn trở lên), cấm tuyệt đối không lấy nước sông tưới đậu; nếu chưa gieo mà không có ao ngọt riêng thì dứt khoát không xuống giống."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** mở cống lấy nước kênh ở `1,0–1,49‰` và **CẤM TUYỆT ĐỐI** ở `>= 1,5‰`. **BỎ QUA** lệnh tưới ở `stage == "chin"` (cuối vụ không cần tưới thêm). **HOÃN** xả/thay nước sau khi mặn mới rút xuống dưới `0,8‰` cho tới khi kiểm tra thực tế nước ngoài vàm đã ngọt ổn định.
5. **Giải quyết xung đột đa chỉ số:**
   - Khi cây đậu đang khát (`upland_water_stress < 0,40` OR `water_deficit_7d >= 20 mm`) nhưng `salinity_forecast_max >= 1,0‰`: **CHỐNG MẶN LUÔN THẮNG** (tưới nước mặn lên liếp cạn rồi nắng bốc hơi sẽ làm muối cô đặc ở tầng rễ nông, gây chết rễ và rụng toàn bộ lá nhanh hơn nhiều so với chịu khô tạm thời).
6. **Nguồn trích dẫn uy tín:** Maas & Hoffman (FAO-29: đậu khô rất nhạy mặn `~1,0–1,5 dS/m`); Viện KHTL Miền Nam (SIWRR); `catalog.json` (`pinned_salinity_from = 1.0`, `decision.lead_days = 21`) `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]`.

#### A.2.7. `neighbor_flooded_pct` (`< 30% / 30–70% / > 70%`) & `flood_frequency` (`>= 0,5`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* `neighbor_flooded_pct` là tỷ lệ % diện tích ruộng trong bán kính `400 m` xung quanh đang ngập nước (đọc từ ảnh ra-đa Sentinel-1); `flood_frequency` là tần suất năm vùng đó bị ngập mùa lũ tháng 8–11. Trên nền đất lúa chuyển sang đậu xanh, nếu xung quanh đa số đang giữ nước trồng lúa (`> 30%`, nhất là `> 70%`), nước ngấm ngang làm chân liếp đậu luôn sũng nước, không thoát được khi mưa xuống.
   - *Lời nông dân:* *"Số phần ruộng hàng xóm xung quanh (khoảng 400 mét) đang còn ngập nước và mức độ vùng đó có hay ngập sâu mùa nước nổi hằng năm hay không."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` (Quyết định chuyển `lua -> dau_xanh`) | `neighbor < 30%` và `flood_freq < 0,30` `[chưa xác minh]` | `flood_freq 0,30–0,49` `[chưa xác minh]` (chú ý cao trình liếp) | **`neighbor 30–70%`** `[chưa xác minh]` (`catalog.json`: **mở nhánh nhưng bắt lên liếp cao + đào rãnh bao**, hạ độ tin cậy 1 mức) | **`neighbor > 70%` OR `flood_freq >= 0,5`** `[chưa xác minh]` (**KHÓA chuyển đổi** sang đậu xanh) |
   | `cay_con` / `ra_hoa` / `tao_qua` | `neighbor < 30%` | `neighbor 30–50%` `[chưa xác minh tiểu ngưỡng tách]` (kiểm tra nước thấm ngang chân bờ; biên `30%` theo `catalog.json`) | `neighbor 51–70%` `[chưa xác minh tiểu ngưỡng tách]` (khơi thông rãnh bao, trực máy bơm; biên `70%` theo `catalog.json`) | **`neighbor > 70%`** (hàng xóm xả nước ngập đồng khi đậu đang đứng cây → bơm tiêu khẩn) |
   | `chin` / `sau_gat` | `neighbor < 30%` | `neighbor 30–70%` | Theo dõi nước thấm mương trước thu hái | Ngập chân liếp kèm mưa → thu hái gấp |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `PRECTOTCORR`, `rain_10d`, `soil_moisture_anomaly`, `confidence`.
   - *Luật tổ hợp:* `stage == "truoc_vu"` **AND** (`neighbor_flooded_pct > 70%` **OR** `flood_frequency >= 0,5`) → **KHÓA** nhánh `lua -> dau_xanh`. Nếu `neighbor_flooded_pct` trong khoảng `30–70%` → cho phép mở nhánh nhưng gắn điều kiện bắt buộc lên liếp cao, làm rãnh thoát quanh bờ và `lower_confidence`.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `flood_frequency 0,30–0,49` hoặc `neighbor 30–50%`):** *Kỹ thuật:* Đắp gia cố bờ bao chống thấm ngang từ ruộng lúa kế bên. *Lời nông dân:* *"Ruộng xung quanh có phần giữ nước, bà con kiểm tra lại bờ bao coi nước có rỉ thấm qua rãnh đậu không."*
   - **Phương án 2 (`chuan_bi` – `neighbor 30–70%` trước vụ):** *Kỹ thuật:* Thực hiện đúng kỹ thuật lên liếp cao `25–30 cm`, đào rãnh sâu `30 cm` quanh bờ và bố trí đầu thoát ra kênh tiêu; hệ thống tự hạ 1 mức tin cậy. *Lời nông dân:* *"Xung quanh cũng còn nhiều ruộng đang ngập nước, nếu muốn lên đậu thì bà con bắt buộc phải lên liếp cao, đào rãnh sâu quanh bờ mới an toàn."*
   - **Phương án 3 (`khan` – `neighbor > 70%` OR `flood_freq >= 0,5`):** *Kỹ thuật:* Dừng kế hoạch chuyển sang đậu xanh ở `truoc_vu` (giữ vụ lúa hoặc nghỉ đất); nếu cây đã mọc mà hàng xóm bơm nước ngập đồng thì bơm tiêu khẩn ra kênh. *Lời nông dân:* *"Hầu hết ruộng hàng xóm xung quanh đang ngập nước hoặc vùng này hay ngập mùa lũ, không nên trồng đậu xanh lúc này kẻo úng chết hết."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** mở nhánh chuyển sang `dau_xanh` khi `neighbor_flooded_pct > 70%` **OR** `flood_frequency >= 0,5` (trừ khi thực địa hộ có đê bao khép kín + trạm bơm tiêu riêng).
5. **Giải quyết xung đột đa chỉ số:**
   - Nếu ảnh Sentinel-1 đã cũ 20–25 ngày báo `neighbor_flooded_pct > 70%` nhưng thực tế tuần này cả cánh đồng xung quanh vừa rút nước gặt lúa xong hoặc ruộng đậu nằm trong ô đê bao cao riêng: hạ độ tin cậy (`confidence`) và ưu tiên kiểm tra thực địa bờ bao + mực nước kênh tiêu xung quanh.
6. **Nguồn trích dẫn uy tín:** `catalog.json` (`transitions` với ngưỡng `30%`, `70%`, `flood_frequency >= 0.5` `[chưa xác minh]`); `pipeline/indices/neighbors.py` (bán kính `400 m`); `pipeline/indices/water.py`.

#### A.2.8. `ndvi` (Diễn giải dị thường xanh cây Đậu xanh trên đất lúa chuyển đổi)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Chỉ số độ xanh tán lá thực vật `ndvi` từ ảnh quang học đa phổ (HLS / Sentinel-2). Trên ruộng chuyển đổi từ lúa sang đậu xanh: khởi đầu sau thu hoạch lúa rạ còn trơ đất (`ndvi <= bare_ndvi = 0,35` `[chưa xác minh]`), không ngập `flooded`, sau gieo đậu xanh mọc lên phủ luống (`green_up` hướng tới `green_ndvi = 0,55` `[chưa xác minh]`), đạt đỉnh độ xanh vào cuối `cay_con` – `ra_hoa` – đầu `tao_qua` (`~0,65–0,80`), rồi **giảm dần tự nhiên ở `chin`** khi lá già vàng rụng chuẩn bị thu hái.
   - *Phân biệt hai chiều bất thường của `ndvi`:*
     - **Chiều GIẢM bất thường** ở `cay_con` / `ra_hoa` / `tao_qua`: có thể do **úng nước/lở cổ rễ**, **nhiễm mặn**, **thiếu ẩm gay gắt**, hoặc **bọ trĩ xoăn đọt**.
     - **Chiều TĂNG quá mức (xanh đậm bít luống)** ở `ra_hoa`: thường do **bón thừa đạm**, làm cây đậu lốp vống thân lá, rụng hoa, che kín ẩm độ cao dễ bùng **bệnh phấn trắng / gỉ sắt**.
   - *Lời nông dân:* *"Độ xanh và độ rậm tán lá của ruộng đậu nhìn từ ảnh chụp trên cao."* (Tuyệt đối không dùng từ `NDVI`, `HLS`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` | `ndvi <= 0,35` (`bare`, đất rạ khô chuẩn bị gieo) `[chưa xác minh]` | `ndvi 0,36–0,45` (còn cỏ dại/lúa chét cần làm sạch) | Chưa phát `bare` rõ hoặc còn dấu ngập `flooded` | Ruộng vẫn ngập nước không thể làm đất |
   | `cay_con` (0–19 NSG) | Tăng đều từ `0,25 -> 0,55` `[chưa xác minh]` | Tăng chậm hơn chuẩn vùng `10–15%` | Chững/tụt `ndvi` (nghi úng, lở cổ rễ, mặn hoặc bọ trĩ) | Giảm mạnh hoặc trống chồm chết cây con thực địa |
   | `ra_hoa` / `tao_qua` (20–57 NSG) | `0,60 – 0,80` (phủ tán đều, xanh vừa) `[chưa xác minh]` | Tụt nhẹ `< 0,55` hoặc xanh quá đậm (`> 0,82`, rậm thân lá) `[chưa xác minh]` | Tụt rõ kèm `upland_water_stress < 0,50` (khô/mặn) **OR** quá rậm kèm `RH2M > 85%` (rụng hoa, phấn trắng) | Tụt đột ngột diện rộng hoặc lốp đổ/bệnh nặng |
   | `chin` (58–75/80 NSG) | Giảm tự nhiên xuống `0,40–0,55` (lá ngả vàng chín trái) | Chậm vàng lá (do thừa đạm cuối vụ) | Xanh kéo dài làm trái chín không đều | **Bỏ qua** cảnh báo tụt xanh ở cuối `chin` (đây là dấu hiệu sắp hái bình thường) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `water_deficit_7d`, `salinity_forecast_max`, `PRECTOTCORR`, `RH2M`, `confidence`.
   - *Luật tổ hợp:* **Chiều giảm:** `stage IN ["cay_con", "ra_hoa", "tao_qua"]` **AND** `ndvi` tụt bất thường → tra chéo với `PRECTOTCORR` (nếu mưa to → kiểm tra úng/lở cổ rễ), `salinity_forecast_max` (nếu `>= 1,0‰` → ngộ độc mặn), `upland_water_stress` (nếu `< 0,50` → thiếu nước), hoặc khô nóng (bọ trĩ). **Chiều tăng quá rậm:** `stage == "ra_hoa"` **AND** `ndvi` quá cao + `RH2M > 85%` → cảnh báo thừa đạm rụng hoa/phấn trắng.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – lệch xanh nhẹ):** *Kỹ thuật:* Ra thăm 3–5 điểm đầu/giữa/cuối liếp để xác định nguyên nhân (lá vàng khô mép do mặn/hạn hay đọt xoăn do bọ trĩ hay rậm lá do thừa đạm). *Lời nông dân:* *"Ảnh trên cao thấy màu xanh ruộng đậu hơi khác bình thường, bà con ra ruộng ngó thử coi cây thiếu nước, bị bọ trĩ hay đang tốt lá quá."*
   - **Phương án 2 (`chuan_bi` – tụt xanh do thiếu ẩm/úng hoặc quá rậm thừa đạm):** *Kỹ thuật:* Nếu khô thì tưới thấm nước ngọt `< 0,8–1,0‰`; nếu úng thì khơi rãnh; nếu quá rậm thừa đạm ở `ra_hoa` thì **ngưng hoàn toàn phân đạm**, tỉa bớt lá già sát gốc cho thoáng luống. *Lời nông dân:* *"Độ xanh của đậu lệch rõ rồi: nếu đất khô thì tưới thấm nước ngọt, nếu rậm lá quá thì ngưng phân đạm ngay để đậu ra bông đậu trái."*
   - **Phương án 3 (`khan` – tụt xanh mạnh diện rộng do úng/mặn/bệnh):** *Kỹ thuật:* Xử lý thoát úng/cách ly mặn khẩn hoặc báo cán bộ BVTV kiểm tra bệnh hại. *Lời nông dân:* *"Đám đậu bị sụt màu xanh mạnh ở giai đoạn đang nuôi trái, bà con ra kiểm tra gốc rễ và sâu bệnh ngay để xử lý kịp."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** cảnh báo `ndvi` giảm ở `stage == "chin"` (lá già vàng tự nhiên trước thu hái). **CẤM** tự ý rải thêm phân đạm Urê để "kéo xanh lại" khi chưa xác định rõ nguyên nhân (nếu tụt xanh do úng rễ, mặn hoặc lở cổ rễ mà rải đạm sẽ làm cây chết nhanh hơn; nếu đã quá rậm lại càng rụng hoa và bùng phấn trắng).
5. **Giải quyết xung đột đa chỉ số:**
   - Luống đậu xanh có rãnh đất trống xen kẽ và diện tích thửa nhỏ nên `ndvi` dễ pha màu của cỏ bờ hoặc ruộng kế bên; khi mây che dày ở mùa mưa, `ndvi` bị `gap` nhiều ngày (`max_gap_days = 60`). **Thăm đọt non, gốc rễ và màu lá thực tế trên liếp luôn thắng chỉ số xanh vệ tinh.**
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`bare_ndvi = 0.35`, `green_ndvi = 0.55`, `max_gap_days = 60`); NASA HLS / Sentinel-2 `[chưa xác minh ngưỡng dị thường xanh riêng cho đậu xanh ĐBSCL]`.

#### A.2.9. `confidence == "thap"` & `measure_scope == "cum_ruong"`
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Trạng thái giảm độ tin cậy (`confidence.level == "thap"`) và mở rộng phạm vi đánh giá lên cụm ruộng (`measure_scope == "cum_ruong"`, bán kính `cluster_radius_m = 120 m`, `cluster_min_cells = 33`, `cluster_min_corr = 0.8` trong `rules.sample.json`) xảy ra khi: (1) Thửa đậu quá nhỏ (`< min_area_ha = 0,5 ha` hoặc `< 3` ô sạch `min_clean_cells = 3`); (2) Mây che làm mất ảnh xanh (`ndvi`) hoặc ảnh nhiệt ECOSTRESS (`70 m` lớn hơn thửa 2–3 công và `MAX_AGE_DAYS > 16 ngày`); (3) Chỉ đọc được ẩm đất SMAP L4 `9 km` (`confidence` luôn `"thap"`). Khi đó hệ thống không dám kết luận riêng 1 liếp đậu mà phải gộp ngữ cảnh cụm `120 m` và **nhắc nông dân kiểm tra thực địa**.
   - *Lời nông dân:* *"Kiểm theo cánh đồng — ảnh vệ tinh đợt này bị mây che, ảnh cũ hoặc ruộng đậu nhỏ hơn ô đo nên hệ thống chỉ ước lượng chung cho cả cụm đồng 120 mét quanh đây, bà con cần ra thăm liếp trực tiếp để chốt."* (Không dùng `NDVI`, `SMAP`, `HLS`).
2. **Bảng ngưỡng 4 mức phân cấp tin cậy & hành động tương ứng:**
   | Tình huống dữ liệu | `confidence.level` | `measure_scope` | Nguyên tắc hiển thị & ra quyết định |
   | :--- | :--- | :--- | :--- |
   | Đủ ô ảnh sạch trong thửa, ảnh nhiệt `<= 16 ngày`, không mây | `"cao"` | `"thua"` | Tư vấn trực tiếp theo dữ liệu thửa + lịch tưới/mưa/mặn |
   | Thửa nhỏ `0,2–0,5 ha`, ảnh nhiệt hơi thưa hoặc `neighbor 30–70%` | `"vua"` | `"thua"` / `"cum_ruong"` | Đưa khuyến cáo kèm lưu ý kiểm tra độ ẩm đất 5 cm trên liếp |
   | **Mây che dày, ảnh nhiệt `null` / `> 16 ngày`, thửa `< 3` ô sạch, hoặc chỉ có ẩm đất 9 km** | **`"thap"`** | **`"cum_ruong"`** (`120 m`) | **Bắt buộc bật nhãn "Kiểm theo cánh đồng"**, không tự động khóa/bơm nếu chưa có xác nhận thực địa (trừ luật mặn khẩn từ trạm đo) |
   | Số đo tại ruộng của nông dân trái ngược với ảnh vệ tinh cũ | Thực địa thắng | `"thua"` (ưu tiên người trồng) | **Thực địa luôn thắng vệ tinh** cho hành động tưới/bón/thoát nước |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `ndvi`, `soil_moisture_anomaly`, `neighbor_flooded_pct`, `water_deficit_7d`, `salinity_forecast_max`.
   - *Luật tổ hợp:* (`upland_water_stress == null` **OR** `clean_cells < 3` **OR** `area_ha < 0,5`) → ép `confidence.level = "thap"` và `measure_scope = "cum_ruong"`. Ngoại lệ: nếu `salinity_forecast_max >= 1,0–1,5‰` (đọc từ trạm đo thủy văn/KTTV) thì lệnh **chặn mở cống mặn vẫn giữ nguyên hiệu lực** bất kể vệ tinh mây che.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`confidence == "thap"` nhưng khí tượng/mặn rõ):** *Kỹ thuật:* Dựa vào `water_deficit_7d` + `salinity_forecast_max` + `PRECTOTCORR` làm khung, yêu cầu hộ xác nhận 2 câu thực địa (đất nắm 5 cm khô hay nhão? nước mương ngọt hay lợ?). *Lời nông dân:* *"Đợt này trời nhiều mây hoặc ruộng đậu nhỏ nên ảnh trên cao nhìn chưa rõ từng liếp; bà con bóp thử nắm đất sâu 5 phân trên mặt liếp coi còn ẩm không rồi hãy quyết định tưới hay rút nước."*
   - **Phương án 2 (`measure_scope == "cum_ruong"` khi `upland_water_stress > 16 ngày`):** *Kỹ thuật:* Tắt cảnh báo khát nước từ ảnh nhiệt cũ, chuyển sang lịch tưới dựa trên `water_deficit_7d` và tuổi cây (`NSG`). *Lời nông dân:* *"Ảnh nhiệt đã cũ quá hai tuần nên không còn đúng cho lần tưới tuần này, bà con cứ coi theo lượng nắng mưa 7 ngày và đất thực tế ngoài liếp."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** dựa vào dữ liệu vệ tinh `confidence == "thap"` để ra lệnh tưới tốn kém hoặc phán quyết sâu bệnh nếu không có xác nhận thực địa hoặc số đo trạm mặn/mưa đi kèm.
5. **Giải quyết xung đột đa chỉ số:**
   - Nguyên tắc vàng: **Thực địa tại liếp đậu > Trạm đo mặn/mưa địa phương > Khí tượng 7 ngày (`water_deficit_7d`) > Ảnh nhiệt/ảnh xanh vệ tinh mới (`<= 16 ngày`) > Ảnh cũ / Ẩm đất vùng 9 km (`confidence == "thap"`).**
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`min_area_ha = 0.5`, `min_clean_cells = 3`, `cluster_radius_m = 120`, `cluster_min_corr = 0.8`, `cluster_min_cells = 33`); `pipeline/indices/ecostress.py` (`MAX_AGE_DAYS = 16` `[chưa xác minh]`); `contracts/daily-indices.schema.json`.

#### A.2.10. Sâu bệnh trọng điểm trên Đậu xanh ĐBSCL (`bọ trĩ`, `lở cổ rễ Rhizoctonia`, `sâu đục quả Maruca/Helicoverpa`, `phấn trắng / gỉ sắt`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Hệ thống không "chẩn đoán bệnh bằng ảnh vệ tinh", mà kết hợp **giai đoạn sinh trưởng** (`cay_con`, `ra_hoa`, `tao_qua`), **tổ hợp thời tiết NASA** (`T2M`, `RH2M`, `PRECTOTCORR`) và **tình trạng tán lá/rãnh nước** để phát cảnh báo phòng ngừa 4 nhóm dịch hại trọng điểm trên đậu xanh ĐBSCL:
     1. **Bọ trĩ (*Megalurothrips usitatus* / *Thrips* spp.):** Phát triển mạnh khi nắng nóng, khô hạn (`T2M > 30–33 °C`, ít mưa) ở `cay_con` và `ra_hoa`, làm xoăn đọt, rụng nụ hoa.
     2. **Lở cổ rễ (*Rhizoctonia solani* / *Sclerotium*):** Nảy mầm khi đất rãnh ẩm ướt kéo dài, mưa đọng chân liếp (`RH2M > 85–90%`, mưa to) ở `cay_con`, làm thối đen cổ rễ và chết rạp.
     3. **Sâu đục quả (*Maruca vitrata*, *Helicoverpa armigera*):** Tấn công nặng từ cuối `ra_hoa` sang `tao_qua`, đục lỗ vào hoa và trái non.
     4. **Bệnh phấn trắng (*Erysiphe polygoni*) & Gỉ sắt (*Uromyces*):** Bùng phát ở `ra_hoa`–`tao_qua` khi ruộng rậm tán, ẩm độ đêm cao (`RH2M > 85%`), sương nhiều hoặc mưa nắng xen kẽ.
   - *Lời nông dân:* *"Thời tiết nóng khô dễ kéo bọ trĩ xoăn đọt, hoặc mưa ẩm dễ gây thúi gốc, sâu đục trái và mốc phấn trắng trên lá đậu."*
   - **Quy tắc an toàn BVTV tuyệt đối:** **Không nêu bất kỳ tên thương mại thuốc BVTV hay liều lượng pha phun cụ thể nào.**
2. **Bảng ngưỡng 4 mức theo giai đoạn (`dau_xanh`):**
   | Dịch hại trọng điểm | Giai đoạn nhạy nhất | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- | :--- |
   | **Bọ trĩ** | `cay_con`, `ra_hoa` | Mát ẩm, không khô hạn | Nắng khô `T2M > 30 °C` 3–5 ngày `[chưa xác minh]` | Nắng hạn kéo dài `>= 7 ngày` `[chưa xác minh]` không mưa, kèm đọt hơi chùn | Thấy bọ trĩ rộ trong chùm hoa/đọt xoăn thực địa kèm hạn nóng `>= 35 °C` `[chưa xác minh]` |
   | **Lở cổ rễ (*Rhizoctonia*)** | `cay_con` (0–19 NSG) | Rãnh ráo thoát tốt | Mưa nhẹ làm ẩm kéo dài `RH2M 80–85%` `[chưa xác minh]` | Mưa vừa/to `PRECTOTCORR >= 30 mm` + `RH2M > 85%` `[chưa xác minh]` | **Đọng ngập rãnh + `RH2M > 90%`** `[chưa xác minh]` và có cây héo rạp cổ rễ thối đen |
   | **Sâu đục quả** | Cuối `ra_hoa`, `tao_qua` | Sạch nụ sạch trái | Thời tiết ấm ẩm chuyển từ hoa sang trái non | Xuất hiện bướm/sâu non gặm nụ hoa đầu `tao_qua` | Thấy sâu đục lỗ phân sâu trên hoa/trái non vượt ngưỡng kinh tế (cán bộ BVTV xác nhận) |
   | **Phấn trắng / Gỉ sắt** | `ra_hoa`, `tao_qua` | Tán thoáng, nắng ấm đều | Sương đêm nhiều, `RH2M 80–85%` `[chưa xác minh]` | Mưa nắng xen kẽ + `RH2M > 85%` `[chưa xác minh]` + ruộng rậm tán thừa đạm | Đốm phấn trắng/ổ bào tử gỉ sắt lan nhanh từ lá dưới lên tầng lá nuôi trái |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `T2M`, `T2M_MAX`, `RH2M`, `PRECTOTCORR`, `water_deficit_7d`, `ndvi`.
   - *Luật tổ hợp:*
     - `stage IN ["cay_con", "ra_hoa"]` **AND** `T2M > 30 °C` **AND** `water_deficit_7d >= 15 mm` `[chưa xác minh]` → cảnh báo **bọ trĩ**.
     - `stage == "cay_con"` **AND** `PRECTOTCORR >= 30 mm` **AND** `RH2M > 85%` `[chưa xác minh]` → cảnh báo **lở cổ rễ**.
     - `stage IN ["ra_hoa", "tao_qua"]` **AND** `RH2M > 85%` `[chưa xác minh]` (kèm `ndvi` rậm hoặc mưa nắng xen) → cảnh báo **sâu đục quả & phấn trắng / gỉ sắt**.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi`):** *Kỹ thuật:* Thăm đồng kiểm tra mặt dưới lá, đọt non và cổ rễ sau mưa/nắng kéo dài; giữ luống sạch cỏ thông thoáng. *Lời nông dân:* *"Thời tiết mấy bữa nay thuận lợi cho bọ trĩ (nếu nắng gắt) hoặc thúi gốc/nấm lá (nếu ẩm ướt), bà con ra thăm đọt non, gốc rễ và mặt dưới lá đậu sớm."*
   - **Phương án 2 (`chuan_bi`):** *Kỹ thuật:* Với bọ trĩ: tưới thấm rãnh giữ ẩm (nếu có nước ngọt `< 1,0‰`) giúp cây vượt hạn; với lở cổ rễ: khơi rãnh thoát nước ngay, nhổ bỏ cây bệnh đem tiêu hủy xa ruộng; với phấn trắng/gỉ sắt: tỉa bỏ lá già tầng dưới cho thoáng luống, cắt hẳn phân đạm; với sâu đục quả: ngắt bỏ hoa/trái sâu sớm và hỏi ý kiến cán bộ BVTV xã nếu mật độ tăng. *Lời nông dân:* *"Nguy cơ sâu bệnh đang lên rõ: bà con khơi rãnh cho ráo gốc, ngưng phân đạm nếu cây rậm lá, ngắt bỏ lá bệnh hoặc hỏi cán bộ bảo vệ thực vật xã hướng xử lý an toàn."*
   - **Phương án 3 (`khan`):** *Kỹ thuật:* Phối hợp cán bộ BVTV địa phương thăm ruộng xác định đúng đối tượng trước khi xử lý theo nguyên tắc "4 đúng"; luôn ưu tiên chế phẩm sinh học nếu phù hợp giai đoạn và giữ nguyên tắc cách ly thu hoạch. *Lời nông dân:* *"Bệnh hoặc sâu đục trái đang phát mạnh ngoài ruộng, bà con mời cán bộ bảo vệ thực vật hoặc người có chuyên môn ra coi đúng bệnh để xử lý kịp, nhớ giữ đúng ngày cách ly trước khi hái."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM (Bắt buộc):**
     - **CẤM bón phân đạm (Urê) hoặc phân bón lá giàu đạm** khi ruộng đang rậm tán hoặc đang có dấu hiệu **lở cổ rễ, phấn trắng, gỉ sắt**.
     - **CẤM phun xịt vào buổi sáng lúc hoa đậu đang nở rộ thụ phấn** (dễ làm rụng hoa, hỏng hạt phấn và hại ong thụ phấn; nếu có chỉ định xử lý của BVTV chỉ làm vào **chiều mát sau 15:00**).
     - **CẤM phun thuốc BVTV hóa học trong vòng `< 10–14 ngày` (tới `21 ngày` tùy hoạt chất nếu có) trước khi hái trái** (`dau_xanh` thu hái nhiều đợt rất dễ tồn dư nếu phun muộn).
     - **BỎ QUA** phun phòng định kỳ không căn cứ khi mật độ sâu/bệnh thực địa chưa tới ngưỡng và thiên địch (nhện, bọ rùa) còn nhiều.
5. **Giải quyết xung đột đa chỉ số:**
   - Khi vừa nắng hạn ở `ra_hoa` (dễ **bọ trĩ**) vừa ẩm sương đêm (dễ **phấn trắng**): ưu tiên giữ ẩm đất vừa đủ bằng tưới thấm rãnh buổi chiều mát (không tưới phun ướt tán lá ban đêm để tránh làm phấn trắng lây lan thêm).
6. **Nguồn trích dẫn uy tín:** Cục BVTV; Viện KHKT Nông nghiệp Miền Nam (IAS); Trường ĐH Cần Thơ (CTU); `knowledge.sample.json` `[chưa xác minh ngưỡng ngày liên tiếp định lượng cho bệnh đậu xanh ĐBSCL]`.

---

## PHẦN B: CÂY BẮP (`bap`) TRÊN ĐẤT LÚA CHUYỂN ĐỔI ĐBSCL

### B.0. Hiệu chỉnh giống, mùa vụ, GDD & hệ số `Kc` cho Bắp (`bap`)

Bắp (*Zea mays* — gồm bắp lai lấy hạt làm thức ăn chăn nuôi và bắp nếp/bắp đường thu tươi) là cây màu chuyển đổi phổ biến trên đất lúa ĐBSCL có chân đất cao ráo hoặc có bờ bao tiêu thoát tốt. Dù cùng họ Hòa thảo (*Poaceae*) với lúa nên không cố định đạm như đậu xanh, bắp chuyển sang canh tác cạn giúp đất nghỉ khỏi trạng thái ngập yếm khí liên tục và cắt vòng rầy nâu/bệnh virus của lúa.

| Thông số kỹ thuật (`bap`) | Giá trị mẫu trong `catalog.json` | Giá trị tham khảo / Hiệu chỉnh ĐBSCL | Trạng thái & Nguồn |
| :--- | :--- | :--- | :--- |
| **Mã cây & Tên** | `bap` — Bắp | Cây họ Hòa thảo (*Zea mays*) | `catalog.json` |
| **Các giai đoạn trong `catalog.json`** | `cay_con` (0 NSG), `tro_co` (30 NSG), `chin` (55 NSG) | Mở rộng quy trình đủ 5 giai đoạn: `truoc_vu`, `cay_con` (0–29 NSG: nảy mầm đến trước vươn lóng/phân hóa cờ), `tro_co` (30–54 NSG: vươn lóng, trổ cờ, phun râu, thụ phấn), `chin` (55–80/105 NSG: vào hạt, chín sáp đến chín sinh lý), `sau_gat` | `catalog.json` + quy trình ĐBSCL `[chưa xác minh mốc NSG riêng từng giống lai/nếp]` |
| **Thời gian sinh trưởng (`length_days`)** | `80 – 105 ngày` (fallback mẫu: `90 ngày`) | Bắp nếp/bắp đường thu tươi: **65–75 ngày** `[chưa xác minh]`; bắp lai lấy hạt trên đất lúa ĐBSCL (như các dòng DK, NK, CP, LVN): **90–105 ngày** | Cục Trồng trọt / CLRRI / `catalog.json` `[chưa xác minh theo giống]` |
| **Cửa sổ thời vụ (`sow_windows`)** | 1) `Mùa khô`: `11-20` đến `02-15`; 2) `Đầu mùa mưa`: `04-01` đến `05-31` | Vụ **Đông Xuân (Mùa khô: 20/11–15/02)** cho năng suất và hiệu quả cao nhất; vụ **Đầu mùa mưa / Hè Thu (01/04–31/05)** chỉ trồng ở vùng chủ động tiêu úng tốt, tránh ngập đỉnh triều/mưa dầm | Cục Trồng trọt / CLRRI / `catalog.json` `[chưa xác minh lịch từng tỉnh]` |
| **Nhiệt độ nền (`base_temp_c`) & Ngưỡng trên** | Chưa khai báo trong `knowledge.sample.json` | **`base_temp_c = 10,0 °C`** (một số giống nhiệt đới/ôn đới dùng `8,0–10,0 °C`; `T_upper = 30–34 °C`); nhiệt độ tối thích `25–30 °C`; **ngưỡng sốc nhiệt trổ cờ–phun râu: `>= 35 °C`** (sức sống hạt phấn và kéo dài ống phấn giảm mạnh ở `35–38 °C`, `heat_threshold_c = 35 °C`) | Tài liệu sinh lý ngô / FAO; nghiên cứu sức sống phấn ngô (`35–38 °C`) `[chưa xác minh hiệu chỉnh ĐBSCL]` |
| **Ước tính `gdd` theo giai đoạn (`T_base = 10 °C`)** | Chưa khai báo | Với nền nhiệt ĐBSCL 26–29 °C (tích lũy ~16–19 °C·ngày/ngày, có giới hạn trên `30–34 °C` tùy mô hình): `cay_con` (`0–509`), `tro_co` (`>= 510`), `chin` (`>= 935`), tổng vụ bắp hạt `~1.400–1.800 °C·ngày` `[chưa xác minh hoàn toàn cho giống ĐBSCL]` | Ước tính theo công thức `weather.py` `[chưa xác minh]` |
| **Hệ số cây trồng `Kc` (FAO-56 Bảng 12)** | Chưa khai báo | Theo FAO-56 Table 12: **Bắp hạt (*Maize, grain*):** `Kc_ini = 0,30–0,40` (`0,30` chuẩn bảng 12), `Kc_mid = 1,20`, `Kc_end = 0,60` (hoặc thấp hơn ~0,35 nếu để khô trên đồng); **Bắp ngọt/thu tươi (*Maize, sweet*):** `Kc_ini = 0,30`, `Kc_mid = 1,15`, `Kc_end = 1,00–1,05` `[chưa xác minh mốc ngày chuyển giai đoạn cho ĐBSCL]` | FAO-56 Bảng 12 (`Maize`) `[chưa xác minh cho ĐBSCL]` |
| **Ngưỡng chịu mặn (Maas & Hoffman, FAO-29)** | Chưa khai báo | Bắp thuộc nhóm **chịu mặn trung bình kém / nhạy trung bình**: ngưỡng đất bão hòa **`ECe a = 1,7 dS/m`**, độ dốc giảm năng suất **`b = 12%` mỗi 1 dS/m vượt ngưỡng** (tương đương nước tưới bắt đầu gây hại quanh `1,0–1,5‰` nếu tích tụ lâu ngày) `[chưa xác minh quy đổi ‰ nguồn nước tưới ĐBSCL]` | Maas & Hoffman / FAO Irrigation Paper No. 29 `[chưa xác minh cho ĐBSCL]` |
| **Chi phí & Giá bán tham khảo** | Chưa khai báo | Phụ thuộc giá bắp hạt thức ăn chăn nuôi / bắp tươi thương lái thu mua tại xã `[chưa xác minh]` | Cần cập nhật theo vùng `[chưa xác minh]` |

---

### B.1. Phần 1 — Quy trình canh tác Bắp theo 5 giai đoạn (`truoc_vu` → `sau_gat`)

#### Giai đoạn 1: Chuẩn bị đất, lên luống thoát nước & dọn gốc rạ (`truoc_vu`: T−10 đến T0)

##### Việc B1.1: Cày làm đất tơi, lên luống cao & xẻ rãnh thoát úng cho bắp (`truoc_vu`)
1. **Tên việc & Mã giai đoạn:** Cày phá đế cày, lên luống cao & xẻ rãnh thoát nước quanh bờ — `truoc_vu`
2. **Thời điểm chuẩn:**
   - **T−7 đến T−10** trước ngày gieo bắp (`min_fallow_days = 7 ngày` khi chuyển `lua -> bap` theo `catalog.json` `[chưa xác minh]`).
   - *Điều chỉnh theo vụ:* Vụ **Mùa khô (20/11–15/02)** tận dụng độ ẩm đất còn lại sau gặt lúa để cày sớm khỏi đất đóng cục; vụ **Đầu mùa mưa (01/04–31/05)** phải ưu tiên xẻ rãnh tiêu thoát sâu nối thông với mương bao để tránh úng khi mưa đầu mùa trút xuống.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Dọn sạch gốc rạ lúa cũ, làm đất tơi xốp để rễ cọc và rễ chân kiềng bắp bám sâu chống đổ ngã; tạo luống cao thoát nước cắt đường nước thấm ngang từ ruộng lúa xung quanh.
   - *Nếu không lên luống / rãnh thoát ở đất lúa trũng:* Mưa to hoặc nước thấm từ ruộng bên cạnh làm rễ bắp thiếu oxy, cây còi cọc vàng lá và dễ chết úng.
   - *Nếu đất quá ướt mà đưa máy xới nặng vào:* Đất bị nén dẽ thành cục lớn, hạt bắp nảy mầm kém.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `neighbor_flooded_pct`, `flood_frequency`, `harvest` vụ trước.
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `rain_10d`, `rain_onset_15d_prob`, `soil_moisture_anomaly`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất cày (không dính bùn), pH đất (đất phèn `pH < 5,0` cần bón vôi), cao trình mương tiêu thoát.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Chọn phương án chuyển `lua -> bap` hoặc đất màu chuẩn bị xuống giống, `flood_frequency < 0.5` AND `neighbor_flooded_pct <= 70%` `[chưa xác minh]`.
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bước lên luống quá cao phức tạp trên đất gò cao ráo sẵn có `neighbor_flooded_pct < 30%` `[chưa xác minh]` vào mùa khô (chỉ cần cày tơi và rạch hàng gieo hạt kèm rãnh tưới nông).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM mở nhánh / xuống giống** nếu `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` `[chưa xác minh]`. **CẤM TUYỆT ĐỐI xuống giống vụ Mùa khô (`truoc_vu`)** nếu `salinity_forecast_max > 2,0‰` `[chưa xác minh quy đổi ‰]` mà thửa không có ao trữ ngọt riêng; ở mức `1,5–2,0‰` **CẤM mở cống lấy nước kênh tưới** (chỉ xuống giống nếu có ao ngọt độc lập). **HOÃN cày làm đất** khi đất vừa ngập mưa nhão bùn (`PRECTOTCORR >= 30–50 mm` `[chưa xác minh]`).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Khi `neighbor_flooded_pct` ở mức `30–70%` hoặc trồng vụ Đầu mùa mưa):** *Kỹ thuật:* Dọn sạch tàn dư rơm lúa, cày phơi ráo mặt, **lên luống cao 20–30 cm** `[chưa xác minh]` (luống đơn hoặc luống đôi) kèm rãnh thoát nước sâu nối ra mương tiêu chính quanh bờ bao; bón lót phân lân/hữu cơ hoai và vôi (nếu đất chua). *Lời nông dân:* *"Ruộng xung quanh vẫn giữ nước làm lúa (hoặc sắp vô mùa mưa). Trồng bắp thì phải lên luống cao, đào rãnh thoát nước quanh bờ để rễ bắp không bị ngâm úng."*
   - **Phương án 2 (`theo_doi` – Khi `neighbor_flooded_pct < 30%`, vụ Mùa khô đất ráo):** *Kỹ thuật:* Cày bừa tơi đất ngay khi đất đủ ẩm mềm (tránh để khô cứng đóng tảng), lên luống thấp hoặc xẻ rãnh tưới thấm cách hàng 70–80 cm `[chưa xác minh]`. *Lời nông dân:* *"Đồng xung quanh đã khô ráo, chú tranh thủ cày đất lúc vừa ráo ẩm cho tơi, xẻ rãnh vừa phải để sau này dễ cho nước ngọt vô tưới."*
   - **Phương án 3 (`khan` – Khi dự báo mặn tăng sớm hoặc đất đang đọng nước chưa rút):** *Kỹ thuật:* Hoãn gieo chờ đất ráo hoặc kiểm tra lại lượng nước ngọt trữ trong mương vườn; nếu độ mặn dự báo vượt ngưỡng suốt giai đoạn `tro_co`, cân nhắc chuyển sang phương án bỏ trống hoặc giữ lúa giống chịu mặn ở mốc quyết định. *Lời nông dân:* *"Đất còn nhão nước hoặc nguồn nước tưới sắp mặn quá mức bắp chịu nổi mà vườn không có ao ngọt, bà con khoan xuống giống bắp kẻo hụt nước lúc trổ cờ."*
   - **Không làm lần này:** Nếu thửa đất đã quyết định giữ lúa hoặc cho nghỉ trống.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Đất cày tơi nhỏ, luống và rãnh thoát nước thông suốt ra mương bao, không còn vũng đọng.
   - *Vệ tinh:* `field_water == false` liên tục `>= 7 ngày` từ sau `harvest` vụ trước (`bare_ndvi <= 0.35`).
8. **Nguồn trích dẫn uy tín:** Cục Trồng trọt & CLRRI (quy trình chuyển đổi đất lúa sang bắp lai ĐBSCL: lên luống sâu, thoát nước nội đồng); `catalog.json` (`min_fallow_days = 7`, `30–70%`, `> 70%` `[chưa xác minh]`).

---

#### Giai đoạn 2: Cây con & Tăng trưởng thân lá (`cay_con`: 0 – 29 NSG | `gdd` 0–509 `[chưa xác minh]`)

##### Việc B1.2: Tưới ẩm nảy mầm, tỉa dặm, bón thúc & kiểm soát sâu keo mùa thu (`cay_con`)
1. **Tên việc & Mã giai đoạn:** Gieo hạt, tưới ẩm đều, bón thúc & thăm dò sâu keo mùa thu ở giai đoạn 3–8 lá — `cay_con`
2. **Thời điểm chuẩn:**
   - **0 – 29 NSG** (`0–5 NSG`: nảy mầm; `7–10 NSG`: cây 2–3 lá tỉa dặm + bón thúc đợt 1; `15–28 NSG`: cây 6–8 lá bón thúc kết hợp xới xáo vun gốc nhẹ, giai đoạn trọng điểm kiểm tra **sâu keo mùa thu** *Spodoptera frugiperda*).
   - *Điều chỉnh theo vụ:* Mùa khô chú ý tưới giữ ẩm ở 0–10 NSG và 20–29 NSG khi cây bắt đầu phân hóa cờ; đầu mùa mưa chú ý khơi rãnh thoát nước nhanh và phòng sâu keo mùa thu phát sinh rộ.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Giúp bắp mọc đều một cỡ, bộ rễ phát triển sâu trước khi vươn lóng, và **phát hiện sớm ổ trứng/sâu keo mùa thu tuổi 1–2** ẩn trong nõn bắp trước khi sâu lớn đục nát đỉnh sinh trưởng.
   - *Nếu bỏ qua kiểm tra sâu keo mùa thu ở `10–25 NSG` (3–8 lá):* Sâu ăn khuyết lá, đục nát nõn làm cây mất đỉnh sinh trưởng, giảm mạnh mật độ và năng suất.
   - *Nếu ngập úng ở giai đoạn `cay_con` (`< 30 NSG`, đỉnh sinh trưởng còn nằm dưới/sát mặt đất):* Cây bắp non rất dễ chết úng chỉ sau 24–48 giờ ngập nước.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `water_deficit_7d`, `upland_water_stress`, `rain_10d`, `PRECTOTCORR`.
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `T2M`, `RH2M`, `ndvi`, bản tin BVTV tỉnh (cảnh báo sâu keo mùa thu).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất vùng rễ 5 cm, độ mặn nước tưới (`< 1,0‰` an toàn; `1,0–1,49‰` hạn chế tưới dồn), tỷ lệ cây có lỗ thủng lá non/phân sâu trong nõn bắp.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "cay_con"` AND (`water_deficit_7d >= 15–20 mm` `[chưa xác minh]` OR `upland_water_stress < 0.60` `[chưa xác minh]` OR cây đạt mốc `7–10` / `18–25 NSG` cần thăm nõn và bón thúc).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới nếu đất luống vẫn đủ ẩm (`water_deficit_7d < 10 mm`) hoặc vừa có mưa đều.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM tưới ngập lên đỉnh mặt luống** (chỉ tưới thấm rãnh rồi tháo cạn nước thừa). **CẤM mở cống lấy nước kênh tưới** ở mức `1,5–2,0‰` và **CẤM TUYỆT ĐỐI** khi mặn `> 2,0‰` `[chưa xác minh quy đổi ‰]` (giữ an toàn `< 1,0‰`, còn `1,0–1,49‰` bật ghim `>= 1,0‰` hạn chế tưới dồn). **HOÃN bón phân đạm** nếu ruộng đang ngập nước rãnh chưa rút hết hoặc lá nõn đang bị sâu keo/bệnh cháy lá nặng chưa xử lý.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Tưới rãnh & Bón thúc vun gốc ở `15–25 NSG`):** *Kỹ thuật:* Tưới rãnh thấm 1/2 chiều cao luống bằng nước ngọt (`< 1,0‰`, tối đa `< 1,49‰` hạn chế tưới dồn) vào sáng sớm hoặc chiều mát rồi tháo nước thừa; kết hợp bón thúc Đạm + Kali vừa phải (nếu vụ trước vừa trồng đậu xanh thì giảm bớt phân đạm khởi đầu) và vun đất nhẹ quanh gốc chống đổ ngã. *Lời nông dân:* *"Bắp lên 6–8 lá bắt đầu ăn phân và cần ẩm nuôi thân. Nếu đất khô mặt, bà con bơm nước ngọt vô nửa rãnh cho thấm ẩm luống rồi rút ra, kết hợp bón thúc nhẹ và vun gốc cho bắp đứng vững."*
   - **Phương án 2 (`chuan_bi` / `khan` – Kiểm tra sâu keo mùa thu trong nõn bắp `7–28 NSG`):** *Kỹ thuật:* Đi thăm đồng sáng sớm vạch nõn bắp kiểm tra ổ trứng dưới mặt lá hoặc sâu non tuổi nhỏ; thu gom ổ trứng bằng tay nếu mật độ ít, **liên hệ ngay cán bộ BVTV xã** hướng dẫn biện pháp sinh học (như chế phẩm vi sinh *Bt*, nấm xanh/trắng, thiên địch) hoặc xử lý đúng cách tập trung vào nõn khi sâu còn tuổi nhỏ. *Lời nông dân:* *"Giai đoạn bắp 3–8 lá là lúc sâu keo mùa thu hay chui vô nõn ăn rách lá nhất. Bà con nhớ vạch đọt nõn coi sớm; thấy có ổ trứng hay sâu con thì báo liền cán bộ BVTV xã hướng dẫn xử lý lúc sâu còn nhỏ mới hiệu quả."*
   - **Phương án 3 (`khan` – Mưa lớn đầu mùa gây đọng nước ngập rãnh):** *Kỹ thuật:* Khơi thông rãnh thoát nước gấp ra mương tiêu, bơm rút ngay không để nước ngập quá nửa ngày. *Lời nông dân:* *"Mưa lớn làm nước tràn rãnh bắp con rồi. Bà con khơi thông rãnh bơm thoát cạn nước liền trong ngày, bắp con bị ngập gốc quá 1–2 ngày là thúi rễ vàng cây hết."*
   - **Không làm lần này:** Nếu đất đủ ẩm, cây lên xanh đều và kiểm tra nõn không thấy dấu hiệu sâu keo hay bọ trĩ.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Cây bắp xanh khỏe, lá nõn mở phẳng không bị cắn khuyết rách tơi, đất trên luống ẩm tơi, rãnh ráo nước.
   - *Vệ tinh:* `ndvi` tăng đều từ mức đất trống lên `0,40–0,60` sau 20–25 NSG (`green_up`); khi có ảnh trời quang, `upland_water_stress >= 0,60`.
8. **Nguồn trích dẫn uy tín:** Cục Trồng trọt & Cục BVTV (quy trình IPM phòng trừ sâu keo mùa thu *Spodoptera frugiperda* giai đoạn 3–8 lá trên bắp); FAO-56 (`Kc_ini = 0,30–0,40`); Maas & Hoffman (`ECe = 1,7 dS/m`).

---

#### Giai đoạn 3: Trổ cờ – Phun râu – Thụ phấn (`tro_co`: 30 – 54 NSG | `gdd` 510–934 `[chưa xác minh]`)

##### Việc B1.3: Tưới đủ ẩm chống khô râu – lép hạt khi trổ cờ & phòng sâu đục thân/bắp (`tro_co`)
1. **Tên việc & Mã giai đoạn:** Giữ ẩm tối ưu nuôi cờ–râu, chống sốc nhiệt thụ phấn & kiểm tra sâu đục thân/phấn trắng — `tro_co`
2. **Thời điểm chuẩn:**
   - **30 – 54 NSG** (`30–40 NSG`: vươn lóng mạnh, bón thúc đợt cuối nuôi bắp/cờ; `40–54 NSG`: trổ cờ, phun râu, tung phấn — cửa sổ **mẫn cảm nhất cả đời cây bắp** với hạn và nóng `>= 35 °C`).
   - *Điều chỉnh theo giống & vụ:* Bắp nếp/ngọt ngắn ngày trổ cờ sớm quanh `35–42 NSG`, bắp lai dài ngày hơn quanh `45–54 NSG`; vụ Mùa khô tại ĐBSCL cần canh chặt nguồn nước ngọt và nhiệt độ cực đại trưa.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Đảm bảo cây bắp đạt nhu cầu nước đỉnh điểm (`Kc_mid = 1,20`) để cờ tung phấn đồng bộ với thời điểm râu bắp vươn ra (tránh lệch pha cờ–râu); giữ nhiệt độ tiểu khí hậu dưới `35 °C` bảo vệ hạt phấn và kéo dài ống phấn; phòng bệnh khô vằn, phấn trắng/gỉ sắt và sâu đục thân.
   - *Nếu thiếu nước hoặc sốc nhiệt `>= 35–38 °C` đúng tuần trổ cờ–phun râu:* Phấn chết hoặc mất sức nảy mầm, râu héo khô không thụ phấn kịp, gây hiện tượng **trái bắp "răng lược" / đầu bắp lép trắng**, mất tới 40–70% năng suất chỉ trong 3–5 ngày hạn nóng.
   - *Nếu bón thừa đạm muộn sau khi đã trổ cờ:* Cây dễ đổ ngã, bùng phát bệnh khô vằn/đốm lá và thu hút rệp cờ, sâu đục trái.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `upland_water_stress` (ECOSTRESS ESI), `water_deficit_7d`, `heat_days_35c` (`T2M_MAX >= 35 °C`).
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `WS2M` (gió mạnh làm đổ ngã hoặc bay phấn), `RH2M`, `ndvi`, `rain_10d`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ ẩm đất sâu 5–10 cm trên luống, độ mặn nguồn nước tưới (`< 1,0‰` an toàn; `1,0–1,49‰` hạn chế tưới dồn), đồng bộ giữa bung phấn cờ và phun râu, mật độ rệp muội trên cờ và sâu đục thân/trái.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "tro_co"` AND (`upland_water_stress < 0.50` OR `water_deficit_7d >= 20 mm` `[chưa xác minh]` OR `T2M_MAX >= 35 °C`).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới bổ sung nếu đất luống ở tầng rễ 10 cm còn ẩm mát hoặc vừa có mưa đều `>= 20–30 mm`.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM bón thúc đạm Urê muộn** khi cờ đã trổ bung phấn. **CẤM phun xịt hóa chất vào buổi sáng (7–11 giờ)** lúc cờ đang tung phấn mạnh (làm ướt vón cục và chết hạt phấn). **CẤM mở cống lấy nước kênh tưới bắp** khi mặn `1,5–2,0‰` và **CẤM TUYỆT ĐỐI** khi mặn `> 2,0‰` `[chưa xác minh quy đổi ‰]` (giữ an toàn `< 1,0‰`, còn `1,0–1,49‰` bật ghim `>= 1,0‰` hạn chế tưới dồn). **HOÃN tưới thấm ngập rãnh lâu** nếu dự báo sắp có gió giật mạnh `WS2M >= 6–8 m/s` `[chưa xác minh]` (đất nhão sâu dễ làm cây bắp cao `~2 m` bị đổ ngã hàng loạt).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` / `khan` – Khi thiếu nước hoặc nắng nóng `>= 35 °C` lúc trổ cờ–phun râu):** *Kỹ thuật:* Tưới rãnh thấm bằng nước ngọt (`< 1,0‰`, hoặc tối đa `1,0–1,49‰` tưới thưa một cữ nếu thật cần khi chưa mở ngưỡng cấm) vào **chiều mát hoặc sáng sớm**, thấm ẩm đều tầng rễ 10–15 cm rồi rút bớt nước đọng rãnh (không ngâm lâu); phủ tàn dư rơm rạ giữa rãnh giữ mát gốc. *Lời nông dân:* *"Bắp đang trổ cờ phun râu mà trời khô hạn hoặc nắng gắt trên 35 độ là hạt phấn rất dễ chết, làm trái bắp bị thưa hạt răng lược. Bà con tranh thủ chiều mát bơm nước ngọt vô rãnh cho thấm ẩm đều rồi tháo bớt nước dư ra, tránh tưới giữa trưa nắng."*
   - **Phương án 2 (`chuan_bi` – Bón thúc đón cờ & kiểm tra rệp cờ/sâu đục trái ở `30–40 NSG`):** *Kỹ thuật:* Bón thúc cân đối Kali + lượng Đạm vừa đủ ngay trước khi bắp trổ cờ (`30–35 NSG`), vun cao gốc chống đổ ngã; thăm đồng kiểm tra rệp muội bám cờ, sâu đục thân/sâu keo chui nõn cờ và bệnh khô vằn/phấn trắng, báo cán bộ BVTV xã nếu vượt ngưỡng. *Lời nông dân:* *"Bắp sắp bung cờ cần vun gốc cao cho cứng cây và bón đón thêm phân Kali nuôi trái lớn. Bà con cũng coi kỹ coi có rệp bám cờ hay sâu đục vô thân trái không để báo cán bộ BVTV xã hướng dẫn xử lý chiều mát."*
   - **Không làm lần này:** Khi đất luống đang đủ ẩm, nhiệt độ dưới 35 °C và cờ râu tung phấn bình thường.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Cờ bung phấn và râu phun tươi đồng bộ, đầu râu không bị khô héo trước khi thụ phấn, cây đứng vững không đổ ngã.
   - *Vệ tinh:* `ndvi` đạt đỉnh cực đại (`0,70–0,85+` `[chưa xác minh]`) và giữ ổn định không tụt sớm; nếu có ảnh ECOSTRESS trời quang, `upland_water_stress >= 0,60–0,75`.
8. **Nguồn trích dẫn uy tín:** FAO-56 (`Kc_mid = 1,20`); Tài liệu sinh lý nhiệt ngô (hạt phấn và ống phấn suy giảm mạnh ở `35–38 °C`); Cục Trồng trọt & Cục BVTV (quản lý sâu đục thân, rệp cờ, phấn trắng, khô vằn bắp); `ecostress.py`.

---

#### Giai đoạn 4: Vào hạt – Chín (`chin`: 55 – 80/105 NSG | `gdd` >= 935 `[chưa xác minh]`)

##### Việc B1.4: Giữ ẩm giai đoạn vào sữa–chín sáp, siết nước cuối vụ & thu hoạch (`chin`)
1. **Tên việc & Mã giai đoạn:** Giữ ẩm đầu pha vào hạt, cắt nước trước thu hoạch & gặt đúng độ chín — `chin`
2. **Thời điểm chuẩn:**
   - **55 – 80/105 NSG** (`55–75 NSG`: hạt vào sữa–chín sáp, vẫn cần đủ ẩm đối với bắp hạt; `10–15 ngày` cuối trước thu hoạch bắp hạt khô: ngưng tưới hẳn; riêng **bắp nếp/bắp ngọt thu tươi** thu sớm ở `65–75 NSG` nên giữ ẩm đều tới sát ngày bẻ trái).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Nuôi hạt mẩy từ chân đến đầu bắp ở nửa đầu giai đoạn `chin`; cắt nước đúng lúc ở cuối vụ bắp hạt để hạt khô nhanh, giảm nấm mốc *Aspergillus* (độc tố aflatoxin) và dễ tách hạt.
   - *Nếu cắt nước quá sớm khi hạt mới vào sữa (`55–65 NSG`):* Hạt đầu bắp bị teo nhăn, giảm trọng lượng 1.000 hạt rõ rệt.
   - *Nếu thu hoạch bắp hạt quá trễ gặp mưa ẩm kéo dài:* Hạt trên cây bị thối mốc hoặc nảy mầm ngay trong bẹ.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `stage` (`chin`), `water_deficit_7d`, `upland_water_stress`, `PRECTOTCORR`, `rain_10d`.
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `RH2M`, `ndvi` (giảm dần lúc chín sinh lý bắp hạt).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Kiểm tra lớp tầng đen (*black layer*) ở chân hạt bắp hạt (dấu hiệu chín sinh lý hoàn toàn) hoặc độ căng sữa của bắp tươi; độ ẩm hạt lúc bẻ (`~20–25%` lúc thu để phơi sấy xuống `<= 13–14%` `[chưa xác minh]`).
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `stage == "chin"` (55–75 NSG cần kiểm tra ẩm nuôi hạt; từ `> 75–85 NSG` ở bắp hạt chuyển sang chuẩn bị ngưng tưới và thu hoạch).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua tưới nước khi bắp hạt đã bước vào pha chín sáp cứng–chín sinh lý (`10–15 ngày` cuối trước thu hoạch).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM phun thuốc BVTV hóa học** trong vòng `10–14 ngày (tới 21 ngày tùy hoạt chất nếu có)` trước thu hoạch bắp tươi/bắp hạt `[chưa xác minh thời gian cách ly cụ thể]`. **CẤM chất đống trái bắp tươi ẩm** trong bao kín qua đêm (làm bắp nếp mất ngọt và bắp hạt dễ nhiễm nấm mốc). **HOÃN thu hoạch vài giờ** vào sáng sớm nếu đêm qua có sương ướt đọng hoặc mưa nhỏ làm vỏ bẹ còn ướt (chờ ráo nắng hãy bẻ để tránh ẩm mốc hạt, trừ trường hợp thu hoạch chạy bão).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Nửa đầu `chin` 55–70 NSG khi khô hạn gay gắt):** *Kỹ thuật:* Tưới rãnh nhẹ 1 lần nước ngọt `< 1,0‰` (tối đa `< 1,49‰` hạn chế tưới dồn, **CẤM mở cống** khi `>= 1,5‰`) nếu `upland_water_stress < 0,45` hoặc `water_deficit_7d >= 20 mm` để hạt no tròn; riêng bắp hạt từ sau ~75–80 NSG thì cắt nước hẳn. *Lời nông dân:* *"Hạt bắp đang vào sữa và chắc sáp mà đất khô quá thì hạt đầu cùi dễ bị lép teo. Bà con cho nước ngọt vô rãnh thấm nhẹ một cữ ở giai đoạn đầu vô hạt, còn 10–15 bữa cuối trước khi bẻ bắp khô thì cắt nước hẳn cho chắc hạt."*
   - **Phương án 2 (`khan` – Cuối `chin` gặp dự báo mưa dầm / sắp bão):** *Kỹ thuật:* Khơi thông rãnh thoát nước mặt không để đọng rãnh; nếu bắp đã đạt độ chín sinh lý (có điểm đen chân hạt) thì huy động thu hoạch chạy mưa ngay, lột vỏ phơi/sấy kịp thời về độ ẩm bảo quản (`<= 13–14%` `[chưa xác minh]`). *Lời nông dân:* *"Bắp đã chín già mà dự báo sắp có mưa dầm nhiều ngày, bà con tranh thủ bẻ chạy mưa ngay và lột bẹ phơi/sấy liền kẻo hạt bị mốc đen hay mọc mầm trên cây."*
   - **Không làm lần này:** Khi bắp hạt đang giai đoạn khô chờ bẻ trong thời tiết nắng ráo bình thường.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Lá bi chuyển vàng khô, hạt bắp cứng chắc có tầng đen ở chân hạt (bắp hạt) hoặc căng sữa dẻo (bắp tươi).
   - *Vệ tinh:* `ndvi` giảm dần từ vùng đỉnh xuống mức `< 0,45` ở bắp hạt, rồi tụt mạnh về `<= 0,35` đánh dấu `harvest`. (Lưu ý: với bắp tươi thu hoạch khi thân lá còn xanh, `ndvi` chỉ sụt mạnh khi nông dân cắt dọn thân cây sau hái bắp).
8. **Nguồn trích dẫn uy tín:** FAO-56 (`Kc_end = 0,60` bắp hạt; `1,00–1,05` bắp ngọt); Cục Trồng trọt & CLRRI (quy trình thu hoạch và làm khô bắp tránh nấm mốc).

---

#### Giai đoạn 5: Sau thu hoạch & Chuyển tiếp vụ (`sau_gat`: T_gặt đến T_gặt + 3–15 ngày)

##### Việc B1.5: Thu gom / ủ thân lá bắp không đốt đồng & chuẩn bị chuyển tiếp vụ (`sau_gat`)
1. **Tên việc & Mã giai đoạn:** Thu gom hoặc băm vùi thân lá bắp (Không đốt đồng) & lập kế hoạch vụ sau — `sau_gat`
2. **Thời điểm chuẩn:**
   - Ngay sau bẻ bắp (**T_gặt đến T_gặt + 3–7 ngày**; `min_fallow_days = 3 ngày` khi chuyển `bap -> lua` hoặc `bap -> dau_xanh` theo `catalog.json` `[chưa xác minh]`).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Tiêu hủy nơi trú ẩn của nhộng sâu keo mùa thu, sâu đục thân và mầm bệnh khô vằn/đốm lá; tận dụng thân lá bắp làm thức ăn gia súc (ủ chua) hoặc băm nhỏ cày vùi trả chất hữu cơ và Kali cho đất; **không đốt thân lá bắp** gây khói bụi và mất hữu cơ.
   - *Nếu đốt thân lá bắp trên ruộng:* Mất chất hữu cơ và vi sinh vật đất mặt, có thể bị ghi nhận điểm nhiệt FIRMS.
   - *Nếu cày vùi nguyên thân cây bắp to tươi chưa băm nhỏ rồi ngập nước sạ lúa liền:* Thân bắp có tỷ lệ C/N cao hơn đậu xanh, khó mục trong nước, dễ gây ngộ độc hữu cơ yếm khí cho lúa non tương tự vùi rơm tươi.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* Sự kiện `harvest`, điểm cháy FIRMS, `cash_crop_seasons_5y`, `soil_rest_status`.
   - *(b) Chỉ số điều kiện kèm theo:* `rain_onset`, `salinity_forecast_max`, `neighbor_flooded_pct`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Khối lượng thân lá bắp còn lại trên đồng, có ổ nhộng sâu keo mùa thu hay triệu chứng bệnh gỉ sắt/khô vằn nặng cuối vụ không.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Đã thu hoạch xong trái bắp (`harvest`).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua công đoạn băm vùi nếu toàn bộ thân cây bắp xanh đã được cắt bán/thu gom làm thức ăn bò sữa – bò thịt hoặc ủ phân ngoài ruộng ngay sau khi bẻ trái.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM đốt thân lá bắp ngoài đồng.** **CẤM vùi nguyên cây bắp to rồi cho ngập nước sạ lúa ngay trong 1–3 ngày** (nếu băm vùi lại đất, phải dùng chế phẩm phân hủy + chờ ráo mục hoặc chuyển trồng `bap -> dau_xanh` / dẫn nước xả rửa kỹ). **HOÃN sạ vụ lúa kế tiếp** nếu chưa đủ `min_fallow_days` (`>= 3–7 ngày`, hoặc `>= 7–15 ngày` nếu băm vùi nhiều thân bắp tươi chưa hoai mục, hay `>= 21–30 ngày` nếu vùng đang có áp lực rầy nâu).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Thu gom làm thức ăn gia súc hoặc băm nhỏ phân hủy):** *Kỹ thuật:* Cắt thu gom thân lá bắp tươi làm thức ăn chăn nuôi/ủ chua (tăng thêm thu nhập phụ) hoặc băm nhỏ, cày lật đất phơi ải 5–7 ngày để diệt nhộng sâu keo mùa thu trước khi dẫn nước làm vụ lúa mới (`bap -> lua`). *Lời nông dân:* *"Thu bắp xong bà con đừng đốt thân bắp trên đồng: có thể cắt bán hoặc ủ cho bò ăn, hoặc băm nhỏ cày phơi vài bữa cho chết hết nhộng sâu keo rồi hãy đưa nước vô làm đất sạ lúa lại."*
   - **Phương án 2 (`theo_doi` – Chuyển tiếp sang Đậu xanh `bap -> dau_xanh`):** *Kỹ thuật:* Dọn sạch gốc bắp và cỏ dại, xới lại luống có sẵn để gieo đậu xanh (đổi từ họ Hòa thảo sang họ Đậu giúp cắt sâu keo mùa thu và bổ sung đạm sinh học cho đất). *Lời nông dân:* *"Sau vụ bắp, nếu đất còn khô ráo và nước ngọt đủ, bà con tận dụng lại luống cũ gieo thêm một vụ đậu xanh để cắt sâu bệnh của bắp và trả lại chất đạm cho đất."*
   - **Không làm lần này:** Nếu thân cây bắp đã được thu dọn sạch khỏi mặt ruộng ngay lúc thu hoạch.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mặt ruộng sạch gốc bắp, không có tàn dư cháy đen hay ổ nhộng sâu keo lộ trên luống.
   - *Vệ tinh:* Điểm nhiệt FIRMS không báo cháy đồng; `ndvi <= 0,35`; sổ đất cộng `+1` vào `cash_crop_seasons_5y` và đặt lại `consecutive_rice_seasons = 0`.
8. **Nguồn trích dẫn uy tín:** Cục Trồng trọt & Cục BVTV (cày lật đất diệt nhộng sâu keo mùa thu, tận dụng phụ phẩm bắp tuần hoàn); QĐ 145 (tinh thần không đốt phụ phẩm nông nghiệp); `catalog.json`; `soil_log.py`.

---

### B.2. Phần 2 — Ma trận biến đổi chỉ số đặc thù cho Bắp ĐBSCL (`B.2.1` – `B.2.11`)

#### B.2.1. `upland_water_stress` (ECOSTRESS `ECO_L4T_ESI`, 70 m, `0–1`, `MAX_AGE_DAYS = 16`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Tỷ số `ET thực tế / ET tiềm năng` (thang `0–1`) từ ảnh nhiệt ECOSTRESS (ô `70 m`, chỉ kích hoạt cho cây màu `rice == false`). Cây bắp có tán rộng, sinh khối cao (`~2 m`), cần thoát hơi nước mạnh ở giai đoạn `tro_co`; khi `upland_water_stress` tụt xuống `< 0,50`, cây đóng khí khổng để tự vệ, làm lá cuốn hình ống và nhiệt độ cờ–râu tăng vọt. Hệ thống giới hạn tuổi ảnh `MAX_AGE_DAYS = 16 ngày` `[chưa xác minh]`; quá hạn hoặc mây che thì `upland_water_stress == null`.
   - *Lời nông dân:* *"Mức độ cây bắp nóng khát nước nhìn từ ảnh nhiệt trên cao lúc trời quang."* (Không dùng `ESI`, `ET`, `ET₀`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` / `sau_gat` | Không áp dụng (chưa có tán lá bắp) | — | — | — |
   | `cay_con` (0–29 NSG) | `0,75 – 1,00` | `0,50 – 0,74` | `0,25 – 0,49` `[chưa xác minh]` | `< 0,25` (`0,00 – 0,24` `[chưa xác minh]`) |
   | **`tro_co`** (30–54 NSG — mẫn cảm nhất) | `0,75 – 1,00` | `0,50 – 0,74` `[chưa xác minh]` | **`0,25 – 0,49`** `[chưa xác minh]` | **`< 0,25`** (`0,00 – 0,24` `[chưa xác minh]`, lá cuốn ống, nguy cơ khô râu–lép đầu bắp) |
   | `chin` (55–80/105 NSG) | `>= 0,50` nửa đầu `chin` `[chưa xác minh]` | `< 0,50` ở 55–70 NSG (bắp hạt) hoặc ở bắp tươi `[chưa xác minh]` | `< 0,35` khi bắp tươi sắp bẻ hoặc hạt mới vào sữa `[chưa xác minh]` | **Bỏ qua** ở `10–15 ngày` cuối trước bẻ bắp hạt khô `[chưa xác minh]` |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `water_deficit_7d`, `heat_days_35c`, `salinity_forecast_max`, `WS2M`, `rain_10d`, `confidence`.
   - *Luật tổ hợp:* `crop == "bap"` **AND** `stage == "tro_co"` **AND** `upland_water_stress < 0,50` **AND** `salinity_forecast_max < 1,5‰` **AND NOT** (`WS2M >= 6 m/s`) → kích hoạt tưới rãnh thấm ngay chiều mát. Nếu `upland_water_stress == null` → lùi về `water_deficit_7d` + kiểm tra lá cuốn ống lúc trưa.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `0,50–0,74`):** *Kỹ thuật:* Rà rãnh luống, chuẩn bị nguồn nước ngọt sẵn trong mương; phủ rơm giữa rãnh. *Lời nông dân:* *"Ảnh nhiệt báo bắp hơi ấm khát nhẹ, bà con thăm độ ẩm đất luống và chừng mực nước ngọt trong mương sẵn."*
   - **Phương án 2 (`chuan_bi` – `0,25–0,49` ở `cay_con`/`tro_co`):** *Kỹ thuật:* Tưới thấm nửa rãnh bằng nước ngọt (`< 1,0‰`, tối đa `1,0–1,49‰` hạn chế tưới dồn) vào sáng sớm hoặc chiều mát rồi tháo nước thừa sau 2–3 giờ. *Lời nông dân:* *"Cây bắp đang khát nước rõ, bà con bơm nước ngọt vô nửa rãnh cho thấm ẩm luống vào chiều mát rồi rút bớt nước dư ra."*
   - **Phương án 3 (`khan` – `0,00–0,24` lúc `tro_co`):** *Kỹ thuật:* Tưới thấm cứu cờ–râu khẩn cấp ngay chiều mát (khi kênh `< 1,5‰` hoặc dùng ao ngọt riêng); theo dõi rệp cờ phát sinh khi khô nóng. *Lời nông dân:* *"Bắp đang khát gắt đúng tuần trổ cờ phun râu, bà con tưới thấm rãnh giữ ẩm liền chiều nay kẻo râu khô, hạt đầu trái bị lép răng lược."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** ở 10–15 ngày cuối `chin` của bắp hạt. **CẤM** tưới tràn ngập đỉnh luống hoặc lấy nước kênh mặn `>= 1,5‰`. **HOÃN** tưới ngập rãnh lâu nếu sắp có gió mạnh `WS2M >= 6 m/s` (tránh nhão đất làm bắp cao ~2 m đổ ngã).
5. **Giải quyết xung đột đa chỉ số:**
   - Trong vụ Đầu mùa mưa (`04–05`), mây dông nhiều dễ che ECOSTRESS (`upland_water_stress == null` hoặc quá `16 ngày`), hoặc pixel `70 m` dính ruộng lúa kế bên: **ưu tiên `water_deficit_7d` + quan sát lá bắp có cuốn ống lúc 11–14 giờ hay không và bóp đất sâu 10 cm trên luống.**
6. **Nguồn trích dẫn uy tín:** NASA ECOSTRESS (`ECO_L4T_ESI`); `pipeline/indices/ecostress.py` (`MAX_AGE_DAYS = 16` `[chưa xác minh]`).

#### B.2.2. `water_deficit_7d` (`mm/7 ngày`, `Kc` bắp hạt `0,30–0,40 / 1,20 / 0,60`; bắp tươi cuối vụ `1,00–1,05`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Lượng nước bốc thoát hơi trừ mưa cộng dồn 7 ngày = `(ET₀ × Kc) − Mưa hữu hiệu`. Bắp có nhu cầu nước ở đỉnh cao hơn đậu xanh khi bước vào trổ cờ (`Kc_mid = 1,20` theo FAO-56). Cần tách rõ 2 mục tiêu thu hoạch ở cuối vụ (`chin`): **bắp hạt khô** (`Kc_end = 0,60`, cắt nước 10–15 ngày cuối) và **bắp nếp/bắp đường thu tươi** (`Kc_end = 1,00–1,05` vì thu ở 65–75 NSG khi lá còn xanh, vẫn cần giữ ẩm nhẹ để trái dẻo ngọt).
   - *Lời nông dân:* *"Lượng nước nắng bốc hơi nhiều hơn lượng mưa rơi xuống ruộng bắp trong 7 ngày qua."* (Không dùng `ET₀`, `Kc`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` | Đất tơi vừa ẩm | `12 – 20 mm` | `>= 25 mm` (tưới mồi trước trỉa hạt) `[chưa xác minh]` | Đất quá khô không trỉa/nảy mầm đều |
   | `cay_con` (0–29 NSG, `Kc = 0,30–0,40`) | `< 12 mm` | `12 – 19,9 mm` `[chưa xác minh]` | `20 – 29,9 mm` `[chưa xác minh]` | `>= 30 mm` `[chưa xác minh]` |
   | **`tro_co`** (30–54 NSG, `Kc = 1,20`) | `< 12 mm` | `12 – 19,9 mm` `[chưa xác minh]` | **`20 – 29,9 mm`** `[chưa xác minh]` | **`>= 30 mm`** `[chưa xác minh]` (kèm `upland_water_stress < 0,50`) |
   | `chin` — Bắp tươi (55–75 NSG, `Kc = 1,00–1,05`) | `< 15 mm` | `15 – 24,9 mm` | `>= 25 mm` (tưới nhẹ 1 cữ giữ độ dẻo ngọt hạt) `[chưa xác minh]` | Kiệt nước kèm lá héo sớm |
   | `chin` — Bắp hạt (55–105 NSG, `Kc = 0,60`) | `< 15 mm` (55–75 NSG) | `15 – 24,9 mm` (55–75 NSG) | `>= 25 mm` trước 75 NSG | **Bỏ qua** sau `75–85 NSG` (`10–15 ngày` cuối cắt nước hoàn toàn) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `PRECTOTCORR`, `rain_10d`, `salinity_forecast_max`, `WS2M`, `heat_days_35c`.
   - *Luật tổ hợp:* `water_deficit_7d >= 20–30 mm` **AND** `stage IN ["cay_con", "tro_co"]` **AND** `salinity_forecast_max < 1,5‰` **AND NOT** (`WS2M >= 6 m/s`) → mở việc tưới thấm rãnh. Nếu `stage == "chin"` (bắp hạt `10–15 ngày` cuối) → khóa lệnh tưới (`R-BP-02` Nhánh B).
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `12–19,9 mm`):** *Kỹ thuật:* Giữ rơm tủ gốc giữa rãnh, kiểm tra mực nước mương ngọt. *Lời nông dân:* *"Bảy ngày qua nắng gió lấy nước nhiều hơn mưa một chút, bà con giữ rơm phủ rãnh và kiểm tra nước ngọt dự trữ."*
   - **Phương án 2 (`chuan_bi` – `20–29,9 mm` ở `cay_con`/`tro_co` hoặc đầu `chin`):** *Kỹ thuật:* Tưới rãnh thấm 1/2 chiều cao luống bằng nước `< 1,0‰` (tối đa `< 1,49‰` tưới thưa) vào sáng sớm hoặc chiều mát. *Lời nông dân:* *"Ruộng bắp đã hụt ẩm khá rõ trong tuần qua, bà con cho nước ngọt thấm nhẹ vô rãnh vào chiều mát để bắp đủ sức vươn cờ phun râu."*
   - **Phương án 3 (`khan` – `>= 30 mm` lúc `tro_co`):** *Kỹ thuật:* Tưới thấm rãnh ngay (đặc biệt khi trùng `heat_days_35c`) rồi tháo ráo phần nước thừa sau 2–3 giờ. *Lời nông dân:* *"Tuần qua nắng khô làm bắp thiếu nước nặng đúng lúc trổ cờ, bà con tưới thấm nước ngọt liền chiều nay (xong rút nước dư ra khỏi rãnh)."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** tưới ở `10–15 ngày` cuối `chin` của bắp hạt. **HOÃN** tưới nếu dự báo có mưa dông hoặc gió mạnh `WS2M >= 6 m/s`. **CẤM** lấy nước kênh mặn `>= 1,5‰`.
5. **Giải quyết xung đột đa chỉ số:**
   - Mưa dông đầu mùa tại ĐBSCL hay rơi cục bộ lệch khỏi ô lưới NASA POWER (`~50 km`): nếu `water_deficit_7d` báo cao nhưng thực tế tối qua ruộng vừa hứng cơn mưa 25 mm làm đất luống còn ẩm bóp thành cục → **tin độ ẩm đất thực tế trên luống, không bơm thêm gây úng rễ.**
6. **Nguồn trích dẫn uy tín:** FAO-56 (Bảng 12 – *Maize grain*: `Kc = 0,30–0,40 / 1,20 / 0,60`; *Maize sweet*: `Kc_end = 1,00–1,05`); `pipeline/indices/weather.py` `[chưa xác minh ngưỡng mm cụ thể cho bắp ĐBSCL]`.

#### B.2.3. `soil_moisture_anomaly` (SMAP L4, 9 km, `%`, luôn `confidence == "thap"`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Dị thường % độ ẩm đất tầng rễ vùng rộng từ vệ tinh SMAP L4 (ô lưới `9 km`) so với trung bình nhiều năm. Vì ô 9 km trộn lẫn nhiều loại ruộng (lúa ngập, vườn cây, kênh rạch), chỉ số này **LUÔN có `confidence == "thap"`** và chỉ làm lớp bối cảnh áp lực hạn/úng toàn vùng.
   - *Lời nông dân:* *"Độ ẩm đất cả vùng quanh xã đang khô hay ướt hơn mức quen mọi năm."* (Không dùng `SMAP`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` / `sau_gat` | `-10% đến +10%` `[chưa xác minh]` | `-20% đến -11%` hoặc `+11% đến +25%` | `-35% đến -21%` hoặc `+26% đến +45%` (vùng ướt khó cày ráo) | `< -35%` (hạn vùng) hoặc `> +45%` (úng vùng) |
   | `cay_con` / `tro_co` | `-10% đến +10%` | `-20% đến -11%` hoặc `+11% đến +25%` | `-35% đến -21%` (áp lực cạn nước ngọt chung) hoặc `+26% đến +45%` (dễ úng/đổ ngã khi gió) | `< -35%` kèm hạn dài hoặc `> +45%` kèm mưa lớn đầu mùa |
   | `chin` | `-20% đến +10%` | `+11% đến +25%` | `+26% đến +45%` (nguy cơ ẩm mốc bẹ nếu mưa) | `> +45%` kèm mưa lớn → bẻ bắp sớm/thoát rãnh |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `water_deficit_7d`, `upland_water_stress`, `rain_10d`, `neighbor_flooded_pct`, `WS2M`.
   - *Luật tổ hợp:* Chỉ dùng phối hợp: `soil_moisture_anomaly > +25%` **AND** `WS2M >= 6 m/s` → cảnh báo đất vùng đã no nước, cây bắp cao rất dễ đổ ngã. Không dùng đơn lẻ để ra lệnh bơm tưới.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi`):** *Kỹ thuật:* Theo dõi mực nước kênh mương nội đồng và kiểm tra rãnh thoát trên luống. *Lời nông dân:* *"Đất cả vùng quanh đây hơi khô/hơi ướt hơn mọi năm, bà con ngó chừng mực nước mương và rãnh luống nhà mình."*
   - **Phương án 2 (`chuan_bi`):** *Kỹ thuật:* Nếu khô vùng (`< -21%`), chủ động trữ nước ngọt sớm; nếu ướt vùng (`> +26%`), kiểm tra cửa thoát rãnh và tránh tưới thêm trước khi gió lớn về. *Lời nông dân:* *"Vùng mình đang thiếu ẩm/dư ẩm rõ, bà con nhớ bóp thử đất trên luống bắp trước khi tưới hay tháo nước."*
   - **Phương án 3 (`khan`):** *Kỹ thuật:* Chuẩn bị máy bơm tiêu rãnh (khi `> +45%` + mưa) hoặc nguồn nước ngọt dự phòng tập thể (khi `< -35%` + hạn). *Lời nông dân:* *"Cả vùng đang hạn gắt hoặc quá ướt dễ úng, bà con chủ động nguồn nước ngọt hoặc trực máy bơm thoát rãnh kịp thời."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** tự động kích hoạt bơm tưới hay hủy gieo chỉ dựa riêng vào `soil_moisture_anomaly` (`confidence == "thap"`).
5. **Giải quyết xung đột đa chỉ số:**
   - Vụ Đầu mùa mưa, hàng xóm xung quanh lấy nước làm đất sạ lúa làm SMAP 9 km nhảy vọt lên `> +30%`, trong khi luống bắp trên đê bao riêng vẫn khô: **thực địa trên luống + `water_deficit_7d` luôn thắng.**
6. **Nguồn trích dẫn uy tín:** NASA SMAP L4 (9 km); `pipeline/indices/climate.py` (`confidence == "thap"`, các mốc `%` `[chưa xác minh]`).

#### B.2.4. `rain_10d`, `PRECTOTCORR` & `WS2M` (úng rễ `cay_con`, mốc hạt `chin` & gió đổ ngã)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Lượng mưa ngày (`PRECTOTCORR`, mm/ngày), tổng mưa 10 ngày (`rain_10d`) và tốc độ gió ở độ cao 2 m (`WS2M`, m/s). Trên cây bắp có 3 rủi ro đặc thù: (1) ở `cay_con` (`< 30 NSG`), đỉnh sinh trưởng còn sát mặt đất nên ngập rãnh 24–48 giờ làm chết úng; (2) ở `tro_co`–`chin`, cây cao `~2 m`, nếu đất nhão ẩm gặp gió mạnh `WS2M >= 6–8 m/s` sẽ đổ ngã hàng loạt; (3) ở cuối `chin`, mưa dầm dễ làm hạt nảy mầm trong bẹ và nhiễm nấm mốc *Aspergillus* (aflatoxin).
   - *Lời nông dân:* *"Lượng mưa từng ngày, mưa 10 ngày qua và sức gió ngoài đồng dễ làm úng bắp con, ngã cây bắp cao hoặc mốc hạt lúc sắp bẻ."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `cay_con` (0–29 NSG) | Mưa vừa, `WS2M < 4 m/s` | `PRECTOTCORR 25–39 mm/ngày` `[chưa xác minh]` | **`PRECTOTCORR >= 40–50 mm/ngày`** `[chưa xác minh]` (đọng rãnh) | **`PRECTOTCORR >= 70 mm/ngày`** `[chưa xác minh]` (ngập rãnh, ngập đỉnh sinh trưởng) |
   | **`tro_co`** (30–54 NSG) | Mưa đều, `WS2M < 4 m/s` | `WS2M 4–5,9 m/s` `[chưa xác minh]` | **`WS2M >= 6 m/s`** `[chưa xác minh]` (nguy cơ ngã cây; hoãn tưới rãnh) | Mưa lớn `>= 70 mm/ngày` kèm gió giật `>= 7–8 m/s` `[chưa xác minh]` |
   | `chin` (55–80/105 NSG) | Nắng ráo, gió nhẹ | `PRECTOTCORR 20–30 mm` hoặc `WS2M 4–5,9 m/s` | Mưa kéo dài `>= 30–50 mm` hoặc `WS2M >= 6 m/s` `[chưa xác minh]` | **`PRECTOTCORR >= 70–80 mm/ngày`** kèm gió mạnh `>= 7–8 m/s` (đổ ngã + mốc/mọc mầm hạt) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `soil_moisture_anomaly`, `water_deficit_7d`, `neighbor_flooded_pct`, `rain_onset`.
   - *Luật tổ hợp:* `stage IN ["tro_co", "chin"]` **AND** `WS2M >= 6 m/s` → **HOÃN tưới thấm rãnh** để giữ đất chặt chân rễ chống đổ ngã. `stage == "cay_con"` **AND** `PRECTOTCORR >= 40–50 mm` → bơm/khơi rãnh tháo nước khẩn trong `< 12 giờ`. `stage == "chin"` (hạt đã có tầng đen) **AND** `PRECTOTCORR >= 40–50 mm` → thu hoạch chạy mưa ngay.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – mưa `25–39 mm` hoặc gió `4–5,9 m/s`):** *Kỹ thuật:* Rà rãnh thoát nước, kiểm tra đất vun gốc đã đủ cao chưa. *Lời nông dân:* *"Mưa dông và gió hơi mạnh lên, bà con coi lại rãnh thoát nước và độ cao đất vun gốc bắp."*
   - **Phương án 2 (`chuan_bi` – mưa `>= 40–50 mm` hoặc gió `>= 6 m/s`):** *Kỹ thuật:* Ở `cay_con`: khơi thông rãnh tiêu; ở `30–40 NSG`: tranh thủ vun cao gốc đợt cuối khi đất ráo; ở `tro_co`: **hoãn tưới thấm rãnh** trước đợt gió. *Lời nông dân:* *"Sắp có gió mạnh từ 6 mét/giây trở lên hoặc mưa lớn: nếu bắp đang cao mà đất chưa quá khô thì bà con khoan bơm nước vô rãnh kẻo đất nhão làm bắp đổ ngã."*
   - **Phương án 3 (`khan` – `>= 70–80 mm/ngày` hoặc gió `>= 7–8 m/s`):** *Kỹ thuật:* Bơm tát tiêu úng rãnh ngay lập tức (nhất là `cay_con`); ở `chin` nếu hạt đã chín sinh lý thì thu hoạch chạy mưa–chạy gió và lột bẹ phơi/sấy về `<= 13–14%` ẩm độ `[chưa xác minh]`; nếu cây bị nghiêng nhẹ lúc chưa gãy thân có thể dựng nhẹ vun gốc lại khi đất ráo. *Lời nông dân:* *"Mưa dầm lớn kèm gió giật rất dễ làm úng bắp con hoặc đổ gãy bắp đang mang trái; bà con bơm rút cạn rãnh liền trong ngày, bắp chín già rồi thì huy động bẻ gấp đem lột phơi kẻo mốc hột."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **HOÃN tưới rãnh** khi `WS2M >= 6 m/s` sắp tràn về (nếu đất luống chưa đến mức khô héo cấp cứu). **HOÃN** bẻ bắp hạt vài giờ vào sáng sớm nếu đêm qua mưa nhỏ làm bẹ ướt (chờ ráo nắng bẻ nếu không phải chạy bão). **CẤM** chất đống bắp tươi ẩm trong bao kín qua đêm.
5. **Giải quyết xung đột đa chỉ số:**
   - Khi `water_deficit_7d` báo cần tưới nhẹ nhưng cùng lúc dự báo `WS2M >= 6 m/s` kèm mưa rào sắp tới: **AN TOÀN CHỐNG ĐỔ NGÃ THẮNG** — hoãn tưới ngập rãnh sâu; nếu cần lắm chỉ tưới nhẹ đủ thấm mặt rồi rút cạn ngay.
6. **Nguồn trích dẫn uy tín:** Đài KTTV khu vực Nam Bộ; NASA POWER (`PRECTOTCORR`, `WS2M`); `pipeline/indices/weather.py` `[chưa xác minh ngưỡng gió đổ ngã bắp ĐBSCL]`.

#### B.2.5. `rain_onset`, `rain_onset_lag_days` & `rain_onset_15d_prob` (chuyên vụ Đầu mùa mưa `04-01` – `05-31`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Bộ chỉ số chuyên biệt cho chuyển tiếp vụ Đông Xuân → **Đầu mùa mưa (`04-01` đến `05-31`)** trong `catalog.json`:
     - `rain_onset`: Ngày bắt đầu mùa mưa ổn định (mô hình thử nghiệm `rules.sample.json`: cửa sổ `[4,1]..[9,30]`, đạt ngưỡng `5 ngày liên tiếp >= 40 mm` `[chưa xác minh]`).
     - `rain_onset_lag_days`: Số ngày lệch so với trung bình nhiều năm — quy ước **dấu dương (`+`) = mùa mưa đến TRỄ**, **dấu âm (`-`) = mùa mưa đến SỚM**.
     - `rain_onset_15d_prob`: Xác suất bắt đầu mùa mưa trong `15 ngày` tới (`%`).
   - *Ý nghĩa cho Bắp:* Nông dân vùng nước trời/giồng cát hay chờ cơn mưa đầu mùa để trỉa bắp. Nếu gặp **"mưa giả" (mưa 1 trận rồi nắng hạn 10–15 ngày)** trong khi `rain_onset == None`, hạt bắp vừa nhú mầm sẽ chết khô trên luống. Ngược lại, nếu `rain_onset_lag_days` âm (mưa đến sớm), bắp Đầu mùa mưa gieo muộn dễ bị úng rễ hoặc trùng lúc hàng xóm xả nước sạ lúa Hè Thu.
   - *Lời nông dân:* *"Dấu hiệu mùa mưa đã vào ổn định chưa, năm nay mưa tới sớm hay trễ hơn mọi năm mấy ngày, và khả năng có mưa đều trong nửa tháng tới."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap` vụ Đầu mùa mưa):**
   | Trạng thái chỉ số | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` (`04-01` – `05-31`) | `rain_onset` đã xác nhận, `lag_days` trong `-7 đến +7 ngày` `[chưa xác minh]` | `rain_onset_15d_prob 40–60%` `[chưa xác minh]` (rập rình chuyển mùa) | `rain_onset == None` + **`lag_days >= +10 ngày`** (mưa đến **trễ**) hoặc **`lag_days <= -10 ngày`** (mưa **sớm** đột ngột) `[chưa xác minh]` | **`rain_onset == None` + `lag_days >= +15–20 ngày`** `[chưa xác minh]` (hạn kéo dài, rủi ro "mưa giả") |
   | `cay_con` (sau gieo đầu mùa) | Mưa đều `20–40 mm/10 ngày` `[chưa xác minh]` | Chuỗi khô xen kẽ `5–7 ngày` sau trận mưa đầu `[chưa xác minh]` | Chuỗi khô `>= 7–10 ngày` sau gieo khi chưa có nước tưới mồi `[chưa xác minh]` | Mưa lớn bất thường do `rain_onset` dồn dập làm ngập rãnh `cay_con` |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `PRECTOTCORR`, `water_deficit_7d`, `salinity_forecast_max`, `neighbor_flooded_pct`.
   - *Luật tổ hợp:* `crop == "bap"` **AND** vụ `Đầu mùa mưa` **AND** `stage == "truoc_vu"` **AND** `rain_onset == None` **AND** `rain_onset_15d_prob < 50%` **AND** không có nguồn nước tưới mồi `< 1,5‰` → cảnh báo rủi ro **mưa giả**, hoãn trỉa hạt đồng loạt. Nếu `rain_onset_lag_days <= -10 ngày` (mưa sớm) → nhắc lên luống cao + thoát rãnh ngay vì hàng xóm có thể xả nước sạ lúa Hè Thu sớm.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `rain_onset_15d_prob 40–60%`):** *Kỹ thuật:* Cày ải làm đất trước chờ mưa; chuẩn bị sẵn giống và mương chứa nước mưa đầu trận. *Lời nông dân:* *"Khả năng sắp vô mùa mưa ổn định trong nửa tháng tới là mức trung bình, bà con cày đất lên luống sẵn chờ đất đủ ẩm đều hãy trỉa hạt."*
   - **Phương án 2 (`chuan_bi` – `lag_days >= +10 ngày` hoặc `<= -10 ngày`):** *Kỹ thuật:* Nếu mưa trễ (`+`): chỉ trỉa bắp ở thửa có nguồn nước ngọt tưới mồi; nếu mưa sớm (`-`): nâng cao luống `25–30 cm`, khơi rãnh sâu sẵn sàng. *Lời nông dân:* *"Năm nay mùa mưa tới trễ/sớm hơn mọi năm cả chục ngày: nếu trễ mà không có nước tưới mồi thì khoan trỉa bắp; nếu mưa tới sớm thì phải lên luống thật cao chống úng."*
   - **Phương án 3 (`khan` – `lag_days >= +15–20 ngày` kèm hạn):** *Kỹ thuật:* Rút ngắn cửa sổ xuống giống bắp hoặc chuyển sang đậu xanh ngắn ngày hơn (`70 ngày`) nếu đất chưa bị hàng xóm giữ nước, để kịp thu hoạch trước đỉnh ngập/lúa kế. *Lời nông dân:* *"Mùa mưa năm nay tới quá trễ, nếu trỉa bắp hạt trễ quá sẽ đụng lúc hàng xóm sạ lúa hoặc ngập mưa cuối vụ; bà con cân nhắc có nước tưới hẵng làm hoặc đổi giống ngắn ngày."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** bộ `rain_onset` khi đã vào giữa mùa mưa hoặc ở vụ Mùa khô có tưới chủ động hoàn toàn. **HOÃN** xuống giống bắp nước trời ngay sau 1 trận mưa dông lẻ đầu mùa nếu `rain_onset == None` (tránh bẫy mưa giả).
5. **Giải quyết xung đột đa chỉ số:**
   - Khi vừa mưa `15–20 mm` hôm qua nhưng `rain_onset == None` và `water_deficit_7d` tuần tới vẫn âm nặng: **CHƯA VÀO MÙA MƯA THẬT** — không tính là đủ ẩm tự nhiên để bỏ qua tưới mồi cho hạt bắp mới gieo.
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`rain_onset: [4,1]..[9,30]`, `5d >= 40mm` `[chưa xác minh]`); `pipeline/indices/climate.py`; Đài KTTV khu vực Nam Bộ; `catalog.json` (cửa sổ `Đầu mùa mưa`: `04-01` đến `05-31`).

#### B.2.6. `heat_days_35c` & `T2M_MAX` (trọng tâm `tro_co` thụ phấn – phun râu)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* `T2M_MAX` là nhiệt độ tối đa ban ngày (`°C`), `heat_days_35c` đếm số ngày `T2M_MAX >= 35 °C` (`heat_threshold_c = 35 °C`). Trên cây bắp, tuần `tro_co` (tung phấn–phun râu) là cửa sổ tử huyệt: ở `35–38 °C`, hạt phấn mất sức sống chỉ sau vài giờ, đồng thời râu bị héo khô làm chậm phun râu khiến cờ tung phấn xong mà râu chưa ra (lệch pha cờ–râu), dẫn tới **trái bắp bị "răng lược" hoặc lép trắng đầu cùi**.
   - *Lời nông dân:* *"Nhiệt độ cao nhất ban ngày và số ngày nắng nóng gắt từ 35 độ trở lên (nguy hiểm nhất là tuần bắp đang trổ cờ phun râu)."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` / `sau_gat` | `< 35 °C` | `>= 35 °C` | Hạn nóng dài gây cứng đất | — |
   | `cay_con` (0–29 NSG) | `< 35 °C` | `35 °C` 1–2 ngày | `heat_days_35c >= 3 ngày` kèm khô hạn `[chưa xác minh]` | Cháy mép lá/héo nõn kèm `upland_water_stress < 0,25` `[chưa xác minh]` |
   | **`tro_co`** (30–54 NSG — trọng tâm) | `< 34 °C`, `0 ngày >= 35 °C` | `34–34,9 °C` lúc `tro_co` `[chưa xác minh]` | **`heat_days_35c >= 1–2 ngày`** liên tiếp `[chưa xác minh]` ngay trước/đầu `tro_co` | **`heat_days_35c >= 3 ngày`** liên tiếp (`T2M_MAX >= 35–38 °C` `[chưa xác minh]`) ngay lúc tung phấn–phun râu (`tro_co`, nhất là kèm `RH2M < 55–60%`) |
   | `chin` (55–80/105 NSG) | `< 36 °C` | `>= 35 °C` đầu `chin` (vào sữa) | `>= 36–38 °C` kéo dài đầu `chin` (ép chín non hạt nhỏ) | **Bỏ qua** ở cuối `chin` bắp hạt khô (nắng giúp hạt mau khô) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `water_deficit_7d`, `RH2M`, `salinity_forecast_max`, `WS2M`.
   - *Luật tổ hợp:* `stage == "tro_co"` **AND** (`heat_days_35c >= 1–2 ngày` ở mức `chuan_bi`, hoặc `heat_days_35c >= 3 ngày` ở mức `khan` theo `R-BP-01` **OR** `T2M_MAX >= 35 °C` `[chưa xác minh]`) **AND** (`RH2M < 55–60%` OR `water_deficit_7d >= 20 mm`) **AND** `salinity_forecast_max < 1,5‰` → kích hoạt tưới rãnh làm mát vào chiều mát.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `34–34,9 °C`):** *Kỹ thuật:* Giữ rơm phủ rãnh, kiểm tra ẩm độ tầng rễ 10 cm chuẩn bị đón cờ. *Lời nông dân:* *"Nắng trưa bắt đầu gắt gần 35 độ rồi, bà con coi ẩm đất trong rãnh để giữ mát cho bắp sắp trổ cờ."*
   - **Phương án 2 (`chuan_bi` – `1–2 ngày >= 35 °C` đầu `tro_co`):** *Kỹ thuật:* Tưới rãnh thấm làm dịu nhiệt tiểu khí hậu vào **chiều mát hoặc sáng sớm** bằng nước ngọt (`< 1,0‰`, tối đa `< 1,49‰`), sau đó tháo bớt nước dư. *Lời nông dân:* *"Sắp có đợt nắng 35 độ ngay lúc bắp chuẩn bị bung cờ, bà con cho nước ngọt thấm nhẹ vô rãnh buổi chiều mát để hạ nhiệt giữ hạt phấn."*
   - **Phương án 3 (`khan` – `>= 3 ngày` có `T2M_MAX >= 35–38 °C` trong `tro_co`):** *Kỹ thuật:* Giữ ẩm đều tầng rễ 10–15 cm bằng tưới rãnh chiều mát (nếu có nước ngọt `< 1,5‰`), tuyệt đối tránh để cây héo lá cuốn ống lúc tung phấn. *Lời nông dân:* *"Nắng nóng gắt trên 35 độ nhiều ngày đúng lúc bắp phun râu làm phấn chết nhanh và hạt dễ lép đầu cùi. Bà con ưu tiên tưới thấm rãnh nước ngọt vào chiều mát liền."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** tưới phun mưa lên ngọn/cờ vào buổi sáng (7–11 giờ, làm ướt vón cục hạt phấn) hoặc giữa trưa nắng gắt. **CẤM** bơm nước mặn `>= 1,5‰` để "giải nhiệt". **BỎ QUA** cảnh báo nóng ở giai đoạn `chin` cuối vụ bắp hạt khô.
5. **Giải quyết xung đột đa chỉ số:**
   - Nếu `tro_co` gặp `T2M_MAX >= 35 °C` NHƯNG kênh mặn `>= 1,5‰` (không có ao ngọt) hoặc đang có gió giật `WS2M >= 6 m/s`: **không bơm nước mặn và không tưới ngập nhão đất**; ưu tiên phủ tàn dư thực vật giữ ẩm gốc.
6. **Nguồn trích dẫn uy tín:** Tài liệu sinh lý nhiệt cây ngô (*Zea mays* – hạt phấn và ống phấn suy giảm mạnh ở `35–38 °C`); `knowledge.sample.json` (`heat_threshold_c = 35`); `pipeline/indices/weather.py` `[chưa xác minh số ngày cụ thể]`.

#### B.2.7. `salinity_forecast_max` (`‰`, theo giai đoạn + lead time dự báo)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Độ mặn tối đa dự báo tại trạm thủy văn/cống gần nhất (`‰`, SIWRR / Đài KTTV Nam Bộ) kèm `lead time` tối đa `21 ngày`. Theo Maas & Hoffman (FAO-29), bắp thuộc nhóm **chịu mặn trung bình** (`ECe a = 1,7 dS/m`, dốc `b = 12%/dS/m`) — **nhỉnh hơn đậu xanh** (`~1,0–1,5 dS/m`) nhưng **thua lúa giai đoạn đẻ nhánh/chín (`3–4‰`)**, vì bắp trồng trên luống cạn nắng bốc hơi khiến muối tích tụ cô đặc rất nhanh ở vùng rễ nông. Hệ thống bật ghim mặn từ `>= 1,0‰` (`catalog.json`).
   - *Lời nông dân:* *"Độ mặn cao nhất dự báo ngoài sông rạch theo đơn vị phần ngàn (và còn bao nhiêu ngày nữa mặn lên tới)."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`) & `lead time`:**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường (An toàn) | Mức 2: `theo_doi` (Bật ghim `>= 1,0‰`) | Mức 3: `chuan_bi` (Cấm mở cống kênh) | Mức 4: `khan` (Khẩn / Cấm tuyệt đối) |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` (Chuẩn bị xuống giống) | **`< 1,0‰`** `[chưa xác minh]` | `1,0 – 1,49‰` `[chưa xác minh]` (hạn chế tưới dồn, ưu tiên trữ ngọt mương) | **`1,5 – 2,0‰`** `[chưa xác minh]` (**CẤM mở cống** lấy nước kênh; chỉ xuống giống nếu có ao ngọt độc lập đủ tưới tới `tro_co`) | **`> 2,0‰`** `[chưa xác minh quy đổi ‰]` (**KHẨN – CẤM TUYỆT ĐỐI** xuống giống `truoc_vu` nếu không có ao ngọt riêng) |
   | `cay_con` (0–29 NSG) | **`< 1,0‰`** | `1,0 – 1,49‰` (tưới thưa, không để mặt luống khô trắng bốc muối) | **`1,5 – 2,0‰`** (**CẤM mở cống** lấy nước kênh tưới; chuyển sang ao trữ ngọt) | **`> 2,0‰`** (**KHẨN – CẤM TUYỆT ĐỐI** mọi nguồn nước kênh; cây non cháy chóp lá, còi cọc) |
   | `tro_co` (30–54 NSG) | **`< 1,0‰`** | `1,0 – 1,49‰` (hạn chế tưới dồn nhiều lần gây tích muối mặt luống) | **`1,5 – 2,0‰`** (**CẤM mở cống** lấy nước kênh; chỉ xài ao ngọt dự phòng) | **`> 2,0‰`** (**KHẨN – CẤM TUYỆT ĐỐI** lấy nước kênh) |
   | `chin` (55–80/105 NSG) | `< 1,0‰` | `1,0 – 1,49‰` (giữ rãnh kín, hạn chế tưới thêm với bắp hạt) | **`1,5 – 2,0‰`** (**CẤM mở cống** lấy nước kênh) | **`> 2,0‰`** (đóng kín bọng, bắp hạt cắt nước thu hoạch) |
   | *Phân tầng theo `lead time`:* | `<= 7 ngày`: áp dụng ngay | `8 – 14 ngày`: tranh thủ lấy đầy ao/mương ngọt khi kênh còn `< 1,0‰` | `15 – 21 ngày`: cảnh báo sớm để tính lại lịch gieo hoặc trữ nước ngọt cho tuần `tro_co` | Khi mặn giảm về `< 1,0‰`: đo thực tế nước ngoài vàm bằng máy trước khi mở cống |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `water_deficit_7d`, `heat_days_35c`, `rain_10d`.
   - *Luật tổ hợp:* `crop == "bap"` **AND** `salinity_forecast_max >= 1,0‰` → bật ghim `>= 1,0‰` (nhắc hạn chế tưới dồn); `salinity_forecast_max IN [1,5, 2,0]‰` → **CẤM mở cống lấy nước kênh**; `salinity_forecast_max > 2,0‰` → **KHẨN / CẤM TUYỆT ĐỐI** (ở `truoc_vu` khóa xuống giống nếu không có ao ngọt riêng).
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `1,0–1,49‰`):** *Kỹ thuật:* Hạn chế tưới dồn nhiều lần trên nền lợ nhẹ; tranh thủ bơm trữ nước ngọt đầy mương kín nếu sắp tới mặn lên `>= 1,5‰`; phủ rơm giữ ẩm luống. *Lời nông dân:* *"Nước ngoài kênh đã chớm lợ từ 1,0 đến dưới 1,5 phần ngàn rồi. Bà con hạn chế tưới nhiều lần kẻo muối đóng trên mặt luống, tranh thủ trữ nước ngọt sẵn nếu dự báo mặn còn lên."*
   - **Phương án 2 (`chuan_bi` – `1,5–2,0‰`):** *Kỹ thuật:* Đóng kín cống/bọng không lấy nước kênh; chỉ tưới rãnh tiết kiệm bằng nước ao trữ ngọt độc lập vào giai đoạn trọng yếu (`tro_co`). *Lời nông dân:* *"Độ mặn ngoài kênh đã tới 1,5–2,0 phần ngàn, cấm mở cống lấy nước sông tưới bắp nữa; bà con chỉ dùng nước ao ngọt dự trữ riêng."*
   - **Phương án 3 (`khan` – `> 2,0‰`):** *Kỹ thuật:* Ở `truoc_vu`, khóa/hủy xuống giống nếu không có ao ngọt riêng; nếu bắp đang đứng cây thì khóa tuyệt đối nước kênh và tăng tủ rơm tránh muối mao dẫn lên rễ. *Lời nông dân:* *"Nước kênh đã mặn vượt 2,0 phần ngàn, cấm tuyệt đối không lấy nước sông tưới bắp; nếu chưa trỉa hạt mà không có ao ngọt riêng thì dứt khoát không xuống giống."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** mở cống lấy nước kênh từ `1,5‰` trở lên và **CẤM TUYỆT ĐỐI** ở `> 2,0‰`. **BỎ QUA** tưới ở cuối `chin` bắp hạt khô. **HOÃN** lấy nước kênh ngay sau khi mặn dự báo rút xuống `< 1,0‰` cho tới khi tự đo kiểm tra thực tế ngoài cửa cống.
5. **Giải quyết xung đột đa chỉ số:**
   - Khi bắp đang `tro_co` thiếu nước (`upland_water_stress < 0,40`) hoặc nắng `>= 35 °C` nhưng mặn kênh `>= 1,5‰`: **CHỐNG MẶN LUÔN THẮNG** (nước mặn bốc hơi trên luống cạn sẽ làm cháy rễ, héo râu nhanh hơn chịu thiếu ẩm).
6. **Nguồn trích dẫn uy tín:** Maas & Hoffman (FAO-29: *Maize*, ngưỡng `ECe a = 1,7 dS/m`, dốc `b = 12%/dS/m`); SIWRR; `catalog.json` (`pinned_salinity_from = 1.0`, `decision.lead_days = 21`) `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]`.

#### B.2.8. `neighbor_flooded_pct` (`30% / 70%`) & `flood_frequency` (`0,5`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* `neighbor_flooded_pct` là tỷ lệ % ruộng xung quanh bán kính `400 m` đang ngập nước; `flood_frequency` là tần suất năm ngập mùa lũ tháng 8–11. Riêng với **Bắp vụ Đầu mùa mưa (`04-01` – `05-31`)**, có một xung đột đặc trưng ở ĐBSCL: đầu mùa mưa có thể đất đang khô (`neighbor < 30%`) nhưng chỉ 3–5 tuần sau, hàng xóm đồng loạt xả nước làm đất sạ lúa Hè Thu làm `neighbor_flooded_pct` tăng vọt lên `> 70%` khi bắp mới tới kỳ `tro_co` hoặc `chin`.
   - *Lời nông dân:* *"Số phần ruộng hàng xóm xung quanh (khoảng 400 mét) đang giữ nước làm lúa và mức độ vùng đó có hay ngập sâu mùa nước nổi hay không."*
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` (Quyết định chuyển `lua -> bap`) | `neighbor < 30%`, `flood_freq < 0,30` `[chưa xác minh]` | `flood_freq 0,30–0,49` `[chưa xác minh]` | **`neighbor 30–70%`** `[chưa xác minh]` (`catalog.json`: mở nhánh kèm **lên luống cao 20–30 cm, đào rãnh quanh bờ**, hạ độ tin cậy 1 mức) | **`neighbor > 70%` OR `flood_freq >= 0,5`** `[chưa xác minh]` (**KHÓA chuyển đổi** sang bắp) |
   | `cay_con` / `tro_co` / `chin` | `neighbor < 30%` | `neighbor 30–50%` `[chưa xác minh tiểu ngưỡng tách]` (theo dõi thấm ngang bờ bao; biên `30%` theo `catalog.json`) | `neighbor 51–70%` `[chưa xác minh tiểu ngưỡng tách]` (vụ Đầu mùa mưa hàng xóm bắt đầu xả nước làm lúa Hè Thu → gia cố bờ bao, trực bơm; biên `70%` theo `catalog.json`) | **`neighbor > 70%`** khi bắp chưa thu hoạch → bơm tiêu cục bộ khẩn cấp (nếu có đê bao) hoặc thu bắp tươi/non cứu vốn |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `PRECTOTCORR`, `rain_onset`, `soil_moisture_anomaly`, `confidence`.
   - *Luật tổ hợp:* `stage == "truoc_vu"` **AND** (`neighbor_flooded_pct > 70%` **OR** `flood_frequency >= 0,5`) → **KHÓA** nhánh `lua -> bap` (`R-CL-01`). Nếu `neighbor 30–70%` → mở kèm `cautions` + `lower_confidence`. Nếu bắp đang đứng cây mà `neighbor_flooded_pct` nhảy lên `> 70%` (xung đột xả nước sạ lúa Hè Thu) → bật cảnh báo **gia cố bờ bao & bơm tiêu nội bộ**.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi` – `flood_freq 0,30–0,49` hoặc `neighbor 30–50%`):** *Kỹ thuật:* Kiểm tra độ kín của bờ bao giáp ruộng lúa kế bên và độ sâu rãnh thoát. *Lời nông dân:* *"Quanh ruộng có phần đã giữ nước, bà con kiểm tra bờ bao coi có bị rỉ thấm ngang vô rãnh bắp không."*
   - **Phương án 2 (`chuan_bi` – `neighbor 30–70%` ở `truoc_vu` hoặc hàng xóm bắt đầu bơm nước sạ Hè Thu):** *Kỹ thuật:* Bắt buộc lên luống cao `20–30 cm`, đào rãnh sâu quanh bốn bờ và dẫn ra kênh tiêu; hệ thống tự hạ 1 mức tin cậy. *Lời nông dân:* *"Xung quanh còn nhiều ruộng giữ nước làm lúa (hoặc sắp xả nước sạ Hè Thu), trồng bắp thì bà con phải đắp bờ bao kín, lên luống cao và đào rãnh thoát nước sâu quanh bờ."*
   - **Phương án 3 (`khan` – `neighbor > 70%` OR `flood_freq >= 0,5`):** *Kỹ thuật:* Ở `truoc_vu`: khóa chuyển đổi sang bắp. Nếu bắp đã trồng vào vụ Đầu mùa mưa mà hàng xóm ngập hết đồng: gia cố bờ bao + bơm tiêu rãnh liên tục; nếu bắp tươi đã gần ngày thu thì tranh thủ bẻ chạy nước. *Lời nông dân:* *"Gần hết ruộng hàng xóm xung quanh đang ngập nước rồi: nếu chưa trỉa thì thôi đừng lên bắp; nếu đã trồng sắp thu thì gia cố bờ bao bơm tát rãnh gấp để cứu bắp."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** mở nhánh `lua -> bap` khi `neighbor_flooded_pct > 70%` **OR** `flood_frequency >= 0,5` (trừ khi thực địa có đê bao khép kín cao hơn mực ngập đồng).
5. **Giải quyết xung đột đa chỉ số:**
   - Khi bắp nằm trong khu đê bao vườn/màu khép kín có trạm bơm tiêu riêng nên bên ngoài đê bao `neighbor_flooded_pct > 70%` nhưng bên trong hoàn toàn khô ráo: hạ độ tin cậy (`confidence`) và ưu tiên xác nhận **cao trình bờ bao thực tế của hộ**; ngoài ra vào vụ Đầu mùa mưa cần hỏi thêm **lịch xả nước xuống giống Hè Thu của hợp tác xã xung quanh** trước khi chọn trồng bắp dài ngày.
6. **Nguồn trích dẫn uy tín:** `catalog.json` (`transitions`: `30%`, `70%`, `flood_frequency >= 0.5` `[chưa xác minh]`); `pipeline/indices/neighbors.py` (`400 m`); `pipeline/indices/water.py`.

#### B.2.9. `ndvi` (Diễn giải dị thường xanh cây Bắp trên đất lúa chuyển đổi)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Chỉ số độ xanh tán lá thực vật `ndvi` (HLS / Sentinel-2). Trên đất lúa chuyển đổi sang bắp: bắt đầu từ đất rạ không ngập (`ndvi <= bare_ndvi = 0,35` `[chưa xác minh]`), tăng dần trong `cay_con` (`green_up` qua `green_ndvi = 0,55` `[chưa xác minh]`), đạt đỉnh cao nhất trong nhóm cây màu vào `tro_co` (`~0,70–0,85+` `[chưa xác minh]`), rồi **khác nhau giữa 2 loại bắp ở `chin`**:
     - **Bắp hạt khô:** `ndvi` giảm tự nhiên về `< 0,45` khi lá bi và lá thân khô vàng, rồi về `<= 0,35` khi thu hoạch (`harvest`).
     - **Bắp tươi (bắp nếp/bắp đường):** trái được bẻ khi thân lá **vẫn còn xanh** (nên `ndvi` chỉ tụt mạnh về `<= 0,35` khi nông dân chặt dọn thân cây sau thu hoạch hoặc bò cắt thân lá).
   - *Phân biệt hai chiều bất thường của `ndvi`:*
     - **Chiều GIẢM bất thường** ở `cay_con` / `tro_co`: thường do **sâu keo mùa thu cắn rách nõn**, **úng rễ ở `cay_con`**, hoặc **khô hạn/mặn cháy lá ở `tro_co`**.
     - **Chiều TĂNG quá rậm (xanh đậm quá mức)** ở `30–45 NSG`: do **bón thừa đạm**, làm cây vươn lóng yếu thân dễ **đổ ngã** khi gặp gió và bùng **bệnh khô vằn / đốm lá**.
   - *Lời nông dân:* *"Độ xanh và độ rậm lá của ruộng bắp nhìn từ ảnh chụp trên cao."* (Không dùng `NDVI`, `HLS`).
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Giai đoạn (`catalog.json`) | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- |
   | `truoc_vu` | `ndvi <= 0,35` (`bare`, ráo nước `field_water == false`) `[chưa xác minh]` | `0,36–0,45` (cỏ dại/lúa chét) | Còn ngập hoặc chưa ráo | Ngập nước không thể cày |
   | `cay_con` (0–29 NSG) | Tăng đều lên `0,40–0,60` `[chưa xác minh]` | Tăng chậm hơn chuẩn vùng | Tụt/chững xanh (nghi **sâu keo mùa thu cắn nõn**, úng rễ hoặc thiếu ẩm/mặn) | Mất chồm xanh diện rộng (chết cây con/bị sâu keo phá trụi nõn) |
   | `tro_co` (30–54 NSG) | `0,70 – 0,85+` `[chưa xác minh]` | Hơi tụt `< 0,65` hoặc quá xanh đậm thừa đạm | Tụt rõ kèm `upland_water_stress < 0,50` (hạn cháy lá) **OR** quá rậm kèm `RH2M > 85%` (dễ khô vằn, đổ ngã) | Sụt mạnh diện rộng (hạn nặng, mặn hoặc đổ ngã/bệnh nặng) |
   | `chin` (55–80/105 NSG) | Bắp hạt giảm dần `< 0,45`; bắp tươi còn xanh tới lúc bẻ | Vàng lá sớm ở 55–65 NSG (bắp hạt vào sữa bị hạn/khô vằn sớm) | — | **Bỏ qua** tụt xanh sau 75 NSG ở bắp hạt (chín bình thường) |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `PRECTOTCORR`, `salinity_forecast_max`, `WS2M`, `RH2M`, `confidence`.
   - *Luật tổ hợp:* `stage == "cay_con"` **AND** `ndvi` chững/giảm → kiểm tra `PRECTOTCORR` (úng rễ) và nhắc **vạch nõn tìm sâu keo mùa thu**. `stage == "tro_co"` **AND** `ndvi` tụt + `upland_water_stress < 0,50` → thiếu nước/nóng; nếu `ndvi` quá cao + `WS2M >= 6 m/s` + `RH2M > 85%` → cảnh báo thừa đạm dễ **khô vằn & đổ ngã**.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi`):** *Kỹ thuật:* Thăm 5 điểm trên ruộng bắp kiểm tra nõn lá (sâu keo), bẹ lá sát gốc (khô vằn) và ẩm độ luống. *Lời nông dân:* *"Ảnh trên cao thấy độ xanh ruộng bắp hơi lệch bình thường, bà con ra ruộng vạch nõn coi sâu keo và ngó gốc coi có úng hay khô đất không."*
   - **Phương án 2 (`chuan_bi`):** *Kỹ thuật:* Nếu tụt xanh do khô thì tưới thấm rãnh (`< 1,5‰`); nếu do sâu keo ở 3–8 lá thì báo cán bộ BVTV xã xử lý sớm; nếu quá rậm thừa đạm trước `tro_co` thì **ngưng ngay phân đạm Urê**, tăng Kali và vun gốc chắc. *Lời nông dân:* *"Nếu cây thiếu ẩm thì tưới thấm nước ngọt, nếu bị sâu keo cắn nõn thì xử lý kịp lúc sâu nhỏ; còn thấy bắp tốt lá quá mức thì ngưng phân đạm ngay kẻo dễ đổ ngã và bệnh khô vằn."*
   - **Phương án 3 (`khan`):** *Kỹ thuật:* Xử lý thoát úng/cách ly mặn hoặc mời cán bộ BVTV xã kiểm tra dịch hại khẩn. *Lời nông dân:* *"Đám bắp đang sụt xanh mạnh bất thường, bà con ra kiểm tra gốc rễ, nõn bắp và báo cán bộ kỹ thuật địa phương coi gấp."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **BỎ QUA** tụt `ndvi` cuối `chin` ở bắp hạt. **CẤM** rải thêm đạm Urê khi cờ đã trổ hoặc khi cây đang tốt rậm dễ khô vằn/đổ ngã. Lưu ý trên bắp tươi, không nhầm việc bẻ trái xong mà thân còn xanh là "chưa thu hoạch".
5. **Giải quyết xung đột đa chỉ số:**
   - Nếu `ndvi` đang tụt ở `cay_con` nhưng không khô (`water_deficit_7d` bình thường) và không mưa úng: nguyên nhân hàng đầu ngoài thực địa ở ĐBSCL là **sâu keo mùa thu cắn rách nõn** — luôn nhắc vạch nõn kiểm tra thực địa thay vì vội bón phân hay tưới.
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`bare_ndvi = 0.35`, `green_ndvi = 0.55`, `max_gap_days = 60`); NASA HLS / Sentinel-2 `[chưa xác minh ngưỡng dị thường xanh riêng cho bắp ĐBSCL]`.

#### B.2.10. `confidence == "thap"` & `measure_scope == "cum_ruong"`
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Độ tin cậy giảm xuống `"thap"` và phạm vi chuyển sang `"cum_ruong"` (bán kính `cluster_radius_m = 120 m`, `cluster_min_cells = 33`, `cluster_min_corr = 0.8`) khi thửa bắp nhỏ (`< 0,5 ha` hoặc `< 3` ô sạch), mây mùa mưa che khuất ảnh quang học/nhiệt, ảnh ECOSTRESS quá hạn `MAX_AGE_DAYS = 16 ngày`, hoặc chỉ dựa vào SMAP L4 `9 km`.
   - *Lời nông dân:* *"Kiểm theo cánh đồng — đợt này trời mây che, ảnh cũ hoặc ruộng bắp nhỏ hơn ô đo nên hệ thống chỉ ước lượng chung cho cả cụm đồng 120 mét quanh đây, bà con cần ra ngó luống bắp trực tiếp."* (Không dùng `NDVI`, `SMAP`, `HLS`).
2. **Bảng ngưỡng 4 mức phân cấp tin cậy & hành động tương ứng:**
   | Tình huống dữ liệu | `confidence.level` | `measure_scope` | Nguyên tắc hiển thị & ra quyết định |
   | :--- | :--- | :--- | :--- |
   | Đủ ô sạch trong thửa, ảnh nhiệt `<= 16 ngày`, ít mây | `"cao"` | `"thua"` | Tư vấn trực tiếp theo dữ liệu thửa + khí tượng/mặn |
   | Thửa nhỏ `0,2–0,5 ha` hoặc `neighbor 30–70%` | `"vua"` | `"thua"` / `"cum_ruong"` | Khuyến cáo kèm kiểm tra đất sâu 10 cm và bờ bao thực tế |
   | **Mây che dày, ảnh nhiệt `null` / `> 16 ngày`, `< 3` ô sạch, hoặc chỉ có ẩm đất 9 km** | **`"thap"`** | **`"cum_ruong"`** (`120 m`) | **Hiển thị rõ "Kiểm theo cánh đồng"**, bắt buộc xác nhận thực địa (trừ luật mặn/bão từ trạm đo) |
   | Quan sát thực địa của nông dân khác ảnh vệ tinh | Thực địa thắng | `"thua"` | **Thực địa luôn thắng vệ tinh** |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `upland_water_stress`, `ndvi`, `soil_moisture_anomaly`, `neighbor_flooded_pct`, `water_deficit_7d`, `salinity_forecast_max`.
   - *Luật tổ hợp:* (`upland_water_stress == null` **OR** `clean_cells < 3` **OR** `area_ha < 0,5`) → `confidence.level = "thap"` & `measure_scope = "cum_ruong"`. Luật chặn mặn từ trạm thủy văn (`>= 1,5‰` / `> 2,0‰`) và cảnh báo gió/mưa cực đoan vẫn giữ nguyên `Priority = 1`.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`confidence == "thap"` mùa mưa Đầu mùa mưa):** *Kỹ thuật:* Dựa vào `water_deficit_7d` + `PRECTOTCORR` + `WS2M` + `salinity_forecast_max`, nhắc nông dân kiểm đất tầng rễ 10 cm và mực nước rãnh. *Lời nông dân:* *"Trời chuyển mưa nhiều mây che ảnh trên cao nên máy chỉ đọc được chung cả cụm đồng 120 mét. Bà con ra coi đất trên luống bắp còn ẩm hay không và rãnh có đọng nước không để xử lý."*
   - **Phương án 2 (`upland_water_stress > 16 ngày`):** *Kỹ thuật:* Tắt cảnh báo từ ảnh nhiệt quá hạn, chuyển hoàn toàn sang cân bằng nước 7 ngày (`water_deficit_7d`) và quan sát lá bắp buổi trưa. *Lời nông dân:* *"Ảnh nhiệt đã cũ quá hai tuần nên không còn phản ánh đúng lần tưới mới đây, bà con cứ coi độ ẩm đất ngoài luống và lá bắp lúc gần trưa."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM:** **CẤM** dựa vào dữ liệu vệ tinh `confidence == "thap"` để ra quyết định phun/tưới tốn kém hoặc khẳng định dịch hại nếu chưa kiểm tra thực địa.
5. **Giải quyết xung đột đa chỉ số:**
   - Thứ tự ưu tiên: **Thực địa tại luống bắp > Trạm đo mặn/mưa địa phương > Khí tượng 7 ngày (`water_deficit_7d`, `WS2M`) > Ảnh nhiệt/ảnh xanh mới (`<= 16 ngày`) > Ảnh cũ / Ẩm đất vùng 9 km (`confidence == "thap"`).**
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`min_area_ha = 0.5`, `min_clean_cells = 3`, `cluster_radius_m = 120`, `cluster_min_corr = 0.8`, `cluster_min_cells = 33`); `pipeline/indices/ecostress.py` (`MAX_AGE_DAYS = 16`); `contracts/daily-indices.schema.json`.

#### B.2.11. Sâu bệnh trọng điểm trên Bắp ĐBSCL (`sâu keo mùa thu`, `sâu đục thân/trái`, `khô vằn`, `phấn trắng / gỉ sắt`, `bọ trĩ / rệp cờ`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Kết hợp giai đoạn cây bắp (`cay_con`, `tro_co`, `chin`), điều kiện thời tiết (`T2M`, `RH2M`, `PRECTOTCORR`), mật độ tán (`ndvi`) và bản tin BVTV tỉnh để cảnh báo sớm 5 đối tượng chính trên bắp ĐBSCL:
     1. **Sâu keo mùa thu (*Spodoptera frugiperda*):** Nguy hiểm nhất ở giai đoạn **3–8 lá (`cay_con`, 7–28 NSG)**, bướm đẻ trứng mặt lá và sâu non tuổi 1–2 chui sâu vào nõn cắn rách tơi lá non; nắng ấm xen mưa rào làm sâu rộ nhanh.
     2. **Sâu đục thân / Sâu đục trái (*Ostrinia furnacalis*, *Helicoverpa armigera*):** Đục vào thân giai đoạn vươn lóng–trổ cờ hoặc đục đầu trái bắp từ `tro_co` sang đầu `chin`.
     3. **Bệnh khô vằn (*Rhizoctonia solani*):** Vết bệnh loang hình da hổ trên bẹ lá gần mặt đất khi ẩm cao (`RH2M > 85%`), `T2M 26–32 °C`, ruộng rậm thừa đạm hoặc đọng nước rãnh.
     4. **Bệnh phấn trắng (*Peronosclerospora*) & Gỉ sắt (*Puccinia polysora*):** Phấn trắng/lá sọc vàng hoặc ổ gỉ sắt nâu cam khi đêm ẩm sương nhiều (`RH2M > 85%`), mật độ dày, bón thừa đạm.
     5. **Bọ trĩ & Rệp cờ (*Rhopalosiphum maidis*):** Bám dày mặt dưới lá non khi khô hạn (`cay_con`) hoặc bám đen bông cờ khi trổ (`tro_co`), làm giảm tung phấn và truyền bệnh virus.
   - *Lời nông dân:* *"Thời tiết nóng ẩm xen kẽ dễ làm sâu keo ăn nõn bắp con, khô vằn bẹ lá, phấn trắng/gỉ sắt, bọ trĩ rệp cờ hay sâu đục trái."*
   - **Quy tắc an toàn BVTV tuyệt đối:** **Không nêu bất kỳ tên thương mại thuốc BVTV hay liều lượng pha phun cụ thể nào.**
2. **Bảng ngưỡng 4 mức theo giai đoạn (`bap`):**
   | Dịch hại trọng điểm | Giai đoạn nhạy nhất | Mức 1: Bình thường | Mức 2: `theo_doi` | Mức 3: `chuan_bi` | Mức 4: `khan` |
   | :--- | :--- | :--- | :--- | :--- | :--- |
   | **Sâu keo mùa thu** | **`cay_con` (3–8 lá, 7–28 NSG)** | Không có lỗ cắn lá non | Nắng ấm xen mưa rào đầu vụ ở 7–28 NSG | Thấy ổ trứng hoặc sâu non tuổi 1–2 trong nõn bắp (tỷ lệ thấp) | Sâu cắn rách nõn hàng loạt hoặc bản tin BVTV tỉnh báo dịch rộ |
   | **Sâu đục thân / Sâu đục trái** | `tro_co`, đầu `chin` | Thân trái sạch lỗ đục | Bắt đầu trổ cờ–phun râu trong thời tiết ấm ẩm | Thấy phân sâu ở nách lá/cờ hoặc râu trái non bị cắn cụt | Sâu đục gãy cờ/đục trái vượt ngưỡng theo kiểm tra BVTV |
   | **Khô vằn** | `tro_co`, đầu `chin` | Rãnh ráo, tán thoáng | `T2M 26–32 °C` + `RH2M 80–85%` `[chưa xác minh]` | `T2M 26–32 °C` + `RH2M > 85%` + ruộng rậm thừa đạm/ẩm rãnh `[chưa xác minh]` | Vết loang da hổ lan nhanh lên bẹ mang trái (`RH2M > 90%` `[chưa xác minh]`) |
   | **Phấn trắng / Gỉ sắt** | `cay_con` muộn, `tro_co` | Nắng ấm khô ráo | Sương đêm nhiều, `RH2M 80–85%` `[chưa xác minh]` | `RH2M > 85%` `[chưa xác minh]` kéo dài + tán rậm thừa đạm | Lá ngọn sọc trắng bạc hoặc rỉ sắt phủ dày tầng lá nuôi trái |
   | **Bọ trĩ / Rệp cờ** | `cay_con` (bọ trĩ), `tro_co` (rệp cờ) | Đủ ẩm | Khô nóng đầu vụ (`cay_con`) | Nắng hạn `>= 7 ngày` `[chưa xác minh]` (bọ trĩ) hoặc thấy rệp xuất hiện ở cờ non | Rệp phủ đen bông cờ cản tung phấn lúc `tro_co` |
3. **Tương tác đa chỉ số (`AND`/`OR`/`NOT`) & Danh sách chỉ số ảnh hưởng:**
   - *Chỉ số liên kết:* `T2M`, `RH2M`, `PRECTOTCORR`, `water_deficit_7d`, `ndvi`, bản tin BVTV tỉnh.
   - *Luật tổ hợp:*
     - `stage == "cay_con"` (7–28 NSG) **AND** thời tiết ấm xen mưa (hoặc đầu mùa mưa) → nhắc thăm nõn tìm **sâu keo mùa thu**.
     - `stage == "tro_co"` **AND** `T2M 26–32 °C` **AND** `RH2M > 85%` `[chưa xác minh]` → cảnh báo **khô vằn, phấn trắng / gỉ sắt & sâu đục thân**.
     - `stage == "tro_co"` **AND** nắng khô (`water_deficit_7d >= 20 mm` `[chưa xác minh]`) → kiểm tra **rệp cờ**.
4. **Các phương án hành động & Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - **Phương án 1 (`theo_doi`):** *Kỹ thuật:* Thăm đồng sáng sớm ở giai đoạn 3–8 lá (vạch nõn tìm ổ trứng/sâu keo tuổi nhỏ) và lúc sắp trổ cờ (kiểm tra bẹ gốc tìm khô vằn, ngó cờ tìm rệp). *Lời nông dân:* *"Bắp ở giai đoạn 3–8 lá hoặc sắp trổ cờ rất dễ bị sâu keo chui nõn, khô vằn và rệp cờ; bà con ra đồng vạch nhẹ đọt nõn và bẹ lá gốc coi sớm."*
   - **Phương án 2 (`chuan_bi`):** *Kỹ thuật:* Thu gom ngắt bỏ ổ trứng/cây bị phấn trắng nặng đem hủy; khơi rãnh cho ráo chân luống, tỉa bỏ lá già sát gốc cho thoáng (giảm khô vằn); ngưng bón thừa đạm; liên hệ cán bộ BVTV xã để được hướng dẫn biện pháp sinh học (chế phẩm *Bt*, nấm ký sinh, bảo vệ bọ đuôi kìm/ong ký sinh). *Lời nông dân:* *"Thấy ổ trứng sâu keo hay bẹ gốc chớm bệnh khô vằn, bà con khơi rãnh cho ráo gốc, ngưng phân đạm, ngắt bỏ lá bệnh nặng và hỏi cán bộ BVTV xã hướng xử lý sinh học lúc sâu còn nhỏ mới đỡ tốn công."*
   - **Phương án 3 (`khan`):** *Kỹ thuật:* Phối hợp cán bộ BVTV địa phương thăm đồng xác định đúng đối tượng trước khi xử lý theo nguyên tắc "4 đúng" (đặc biệt với sâu keo tuổi nhỏ phải tác động đúng vào nõn trước khi sâu lớn đục sâu); luôn kiểm tra thời gian cách ly thu hoạch. *Lời nông dân:* *"Sâu keo, sâu đục trái hoặc bệnh nấm đang lan mạnh ngoài ruộng, bà con mời cán bộ BVTV xã ra kiểm tra chỉ dẫn xử lý kịp thời và đúng cách."*
   - **Điều kiện BỎ QUA / HOÃN / CẤM LÀM (Bắt buộc):**
     - **CẤM phun xịt hóa chất vào buổi sáng (7–11 giờ) khi bắp đang tung phấn (`tro_co`)** (làm ướt vón cục và chết hạt phấn, gây lép hạt răng lược).
     - **CẤM phun thuốc BVTV hóa học trong vòng `< 10–14 ngày` (tới `21 ngày` tùy hoạt chất nếu có) trước khi thu hoạch** (đặc biệt nghiêm ngặt với **bắp tươi / bắp nếp / bắp ngọt**).
     - **CẤM bón thúc đạm Urê** khi ruộng đang rậm tán, cờ đã bung phấn hoặc đang có bệnh **khô vằn / phấn trắng / gỉ sắt**.
     - **BỎ QUA** phun hóa chất tràn lan khi bắp đã bước vào cuối `chin` hoặc khi chỉ mới thấy vài con sâu nhỏ có thể ngắt bỏ/dùng thiên địch kiểm soát.
5. **Giải quyết xung đột đa chỉ số:**
   - Khi vừa phát hiện **sâu đục thân/rệp cờ** cần xử lý vào lúc `tro_co`, nhưng cờ đang tung phấn rộ vào buổi sáng: **chỉ xử lý vào chiều mát sau 15:00** (khi hoa phấn đã tung xong trong ngày) và tuân thủ chỉ dẫn của cán bộ BVTV địa phương.
6. **Nguồn trích dẫn uy tín:** Cục BVTV (quy trình IPM phòng trừ sâu keo mùa thu *Spodoptera frugiperda* trên ngô, sâu đục thân/trái, khô vằn, phấn trắng); Cục Trồng trọt; IAS & CTU `[chưa xác minh ngưỡng ngày liên tiếp định lượng cho bệnh bắp ĐBSCL]`.

---

## PHẦN C: PHẦN 3 — MA TRẬN CHUYỂN ĐỔI VỤ (`transitions`) & LỢI ÍCH CHO ĐẤT

### C.1. Tổng quan điều kiện thủy văn xung quanh & sổ đất trước khi mở nhánh màu

Theo mục 3.1, 3.2 và 5.3 của `docs/01-y-tuong/he-thong-hoa-y-tuong.md` cùng `app/assets/knowledge/catalog.json`, ở mốc quyết định (`lead_days = 21 ngày` trước gặt `[chưa xác minh]`), hệ thống đánh giá đồng thời **sức khỏe đất (`soil_rest_status`)** và **bối cảnh thủy văn vùng (`flood_frequency`, `neighbor_flooded_pct` bán kính 400 m)** để quyết định mở bình thường, mở kèm cảnh báo chuẩn bị (`cautions`), hoặc khóa nhánh (`locks`) trên sơ đồ vụ:

1. **Cổng lọc thủy văn khi chuyển từ lúa sang cây màu (`lua -> dau_xanh`, `lua -> bap`):**
   - `flood_frequency >= 0.5` `[chưa xác minh]` (từ 50% số năm trở lên bị ngập trong mùa lũ tháng 8–11 dương lịch): **KHÓA CỨNG** mọi nhánh chuyển sang đậu xanh/bắp trong cửa sổ mùa nước.
   - `neighbor_flooded_pct > 70%` `[chưa xác minh]`: **KHÓA CỨNG** (nước từ hơn 7 phần ruộng lúa xung quanh thấm qua bờ gây úng rễ cây màu).
   - `neighbor_flooded_pct` từ **`30% đến 70%`** `[chưa xác minh]`: **MỞ NHÁNH kèm `cautions`** (bắt buộc thêm vào mục *"Cần chuẩn bị"*: *"Ruộng xung quanh vẫn giữ nước làm lúa. Trồng đậu/bắp thì phải lên liếp/luống cao, đào rãnh thoát nước quanh bờ"*, đồng thời đặt `lower_confidence: true` — hạ độ tin cậy xuống một mức).
   - `neighbor_flooded_pct < 30%` `[chưa xác minh]` **AND** `flood_frequency < 0.5`: **MỞ NHÁNH BÌNH THƯỜNG**.
2. **Lưu ý nguồn dữ liệu về hiệu quả luân canh Lúa–Màu:**
   - Thí nghiệm dài hạn tại ĐBSCL và khảo sát Tiền Giang (CTU DSpace / IJERD) ghi nhận luân canh Lúa–Màu–Lúa hoặc Lúa–Màu–Màu giúp **tăng năng suất lúa +32–36%** và **tăng lợi nhuận gấp 2,5–2,9 lần** (2.490–2.686 USD/ha/năm so với 1.094 USD/ha/năm ở mô hình độc canh 3 vụ lúa) trên vùng đất phù sa không mặn.
   - Tuy nhiên, theo nguyên tắc trung thực khoa học (ghi nhận tại `docs/02-nghien-cuu/field-shift-ba-huong-di.md`), một nghiên cứu preprint năm 2024 (chưa bình duyệt, Preprints.org) ghi nhận luân canh đậu nành dài hạn có trường hợp không tăng năng suất lúa đáng kể và làm tăng dung trọng đất. Do đó hệ thống trình bày lợi ích luân canh kèm bối cảnh chân đất phù sa/giồng thoát nước tốt, không cam kết tuyệt đối mọi chân đất.

---

### C.2. Chi tiết 8 nhánh chuyển đổi trong `catalog.json` & Bỏ trống có chủ đích

| STT | Nhánh (`from -> to`) | `min_fallow_days` (`catalog.json` vs. Nông học) | Điều kiện Khóa nhánh (`locks`) | Điều kiện Mở kèm chuẩn bị (`cautions` / `rotation_hint`) | Lợi ích cắt vòng sâu bệnh & Lượng đạm / Lợi ích đất để lại cho vụ sau | Nguồn trích dẫn |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | **`lua -> lua`** (Giữ lúa tiếp tục) | `catalog.json`: `3 ngày` `[chưa xác minh]`.<br>**Khuyến cáo BVTV:** **`>= 21–30 ngày`** ở vùng thâm canh 3 vụ để cắt cầu rầy nâu (chỉ rút ngắn `3–10 ngày` khi vùng đã sạ đồng loạt sạch rầy/đốt bỏ không có lúa chét `[chưa xác minh]`). | Không khóa cứng trong `catalog.json` (Cách A luôn giữ làm mốc so sánh); nhưng Rule Engine **CHẶN xuống giống sớm `< 21 ngày`** khi vùng đang có rầy nâu vào bẫy đèn cao hoặc `salinity_forecast_max >= 2,0‰` ở `truoc_vu`. | **`rotation_hint` (`consecutive_rice_seasons >= 3` `[chưa xác minh]`):** *"Ruộng đã làm lúa liền nhiều vụ. Đổi cây một vụ giúp đất được nghỉ."* Với `>= 4` (`lam_lien_tuc`) và `>= 9` (`lam_lien_tuc_lau_nam`), nhấn mạnh rủi ro đất chai, ngộ độc hữu cơ và lúa cỏ. | Không cắt được vòng rầy nâu, đạo ôn, lúa cỏ; đất tiếp tục yếm khí thêm một vụ, không bổ sung đạm sinh học. Cần bắt buộc thu rơm hoặc xử lý *Trichoderma* tháo ráo 5–7 ngày nếu nghỉ ngắn. | `catalog.json`; Cục BVTV (cách ly né rầy 21–30 ngày); QĐ 145; `soil_log.py` |
| 2 | **`lua -> dau_xanh`** (Chuyển sang Đậu xanh) | `catalog.json`: **`7 ngày`** `[chưa xác minh]`.<br>**Thực tế đất lúa:** **`7–10 ngày`** để tháo cạn nước mặt, thu rơm, cày phá đế cày cho đất ráo và lên liếp (`he-thong-hoa-y-tuong.md` mục 5.3 `[chưa xác minh]`). | 1. `flood_frequency >= 0.5` (`"Ruộng hay ngập trong mùa lũ, trồng đậu dễ bị úng."`) `[chưa xác minh]`<br>2. `neighbor_flooded_pct > 70%` (`"Gần hết ruộng quanh đây còn giữ nước. Trồng đậu một mình dễ úng rễ."`) `[chưa xác minh]`<br>3. *(Đề xuất bổ sung Rule Engine)*: `salinity_forecast_max >= 1,5‰` `[chưa xác minh quy đổi ‰]` **KHẨN / CẤM TUYỆT ĐỐI xuống giống** nếu không có ao trữ ngọt độc lập (từ `1,0–1,49‰` bật ghim `>= 1,0‰`, **CẤM mở cống** lấy nước kênh tưới). | **`neighbor_flooded_pct >= 30%` (tức `30–70%`):** `lower_confidence: true`; *"Ruộng xung quanh vẫn giữ nước làm lúa. Trồng đậu thì phải lên liếp cao, đào rãnh thoát nước quanh bờ."* Ngoài ra cần giống đậu và công làm đất/lên liếp, kiểm tra đầu ra thương lái xã. | **Cắt sâu bệnh:** Phá vỡ hoàn toàn cầu nối ký chủ của rầy nâu, bệnh vàng lùn – lùn xoắn lá, đạo ôn, bạc lá, lúa cỏ.<br>**Lợi cho đất:** Đặt lại bộ đếm `consecutive_rice_seasons`; rễ phá đế cày giúp đất thoáng khí oxy hóa độc chất yếm khí; **đậu xanh cố định đạm sinh học để lại ước tính `30–50 kg N/ha` (`~3–5 kg N/công`)** `[chưa xác minh cho từng chân đất ĐBSCL]` giúp vụ lúa sau giảm phân đạm. | `catalog.json`; IAS / CTU / CLRRI (cố định đạm `30–50 kg N/ha` `[chưa xác minh]`, cắt rầy nâu); Maas-Hoffman |
| 3 | **`lua -> bap`** (Chuyển sang Bắp) | `catalog.json`: **`7 ngày`** `[chưa xác minh]`.<br>**Thực tế đất lúa:** **`7–10 ngày`** (`he-thong-hoa-y-tuong.md` mục 5.3 `[chưa xác minh]`) để đất ráo, cày sâu và lên luống thoát nước. | 1. `flood_frequency >= 0.5` (`"Ruộng hay ngập trong mùa lũ, trồng bắp dễ bị úng."`) `[chưa xác minh]`<br>2. `neighbor_flooded_pct > 70%` (`"Gần hết ruộng quanh đây còn giữ nước. Trồng bắp một mình dễ úng rễ."`) `[chưa xác minh]`<br>3. *(Đề xuất bổ sung Rule Engine)*: `salinity_forecast_max > 2,0‰` `[chưa xác minh quy đổi ‰]` **KHẨN / CẤM TUYỆT ĐỐI xuống giống `truoc_vu`** nếu không có ao ngọt riêng (mức `1,5–2,0‰` **CẤM mở cống** lấy nước kênh; `1,0–1,49‰` bật ghim hạn chế tưới dồn). | **`neighbor_flooded_pct >= 30%` (tức `30–70%`):** `lower_confidence: true`; *"Ruộng xung quanh vẫn giữ nước làm lúa. Trồng bắp thì phải lên luống cao, đào rãnh thoát nước quanh bờ."* Cần nguồn nước tưới ngọt nhất là lúc trổ cờ và kiểm tra sâu keo mùa thu. | **Cắt sâu bệnh:** Dù cùng họ Hòa thảo nhưng canh tác cạn giúp cắt rầy nâu (không sống trên bắp cạn), cắt đạo ôn lúa và hạn chế ốc bươu vàng, lúa cỏ.<br>**Lợi cho đất:** Đất được **nghỉ hoàn toàn khỏi trạng thái ngập nước** một vụ (thoáng khí, giảm H₂S và phát thải CH₄); bắp không tự cố định đạm nên **không tự tăng đạm** cho vụ sau nhưng giúp rễ ăn sâu cải thiện kết cấu đất nếu thân lá được thu gom/ủ hợp lý. | `catalog.json`; Cục Trồng trọt / CLRRI; Maas-Hoffman (`a = 1,7 dS/m`) |
| 4 | **`dau_xanh -> lua`** (Quay lại Lúa sau Đậu xanh) | `catalog.json`: **`3 ngày`** `[chưa xác minh]`.<br>**Nông học:** `3–7 ngày` đủ để băm vùi thân lá đậu xanh (tỷ lệ C/N thấp dễ phân hủy) và dẫn nước ngọt trục làm đất lúa. | *(Đề xuất bổ sung Rule Engine)*: Cấm sạ lúa nếu vùng ven biển (Trà Cú) chưa vào mùa mưa (`rain_onset == None`) và kênh ngoài còn mặn `>= 1,5–2,0‰`. | Giảm **~20–30% lượng phân đạm (Urê)** ở lần bón đầu vụ lúa `[chưa xác minh mức giảm chính xác theo giống ĐBSCL]` để tránh lúa non tốt lốp thừa đạm dễ nổ đạo ôn. | **Được ưu tiên trong `catalog.json`:** Đất có thêm **`~30–50 kg N/ha`** `[chưa xác minh cho ĐBSCL]` từ thân lá và nốt sần đậu xanh, tầng mặt tơi xốp thoáng khí, lúa phục hồi sức sinh trưởng và giảm sâu bệnh đất/rầy so với lúa liên tục. | `catalog.json` (`note: Được ưu tiên`); IAS / CTU (`30–50 kg N/ha` `[chưa xác minh]`) |
| 5 | **`bap -> lua`** (Quay lại Lúa sau Bắp) | `catalog.json`: **`3 ngày`** `[chưa xác minh]`.<br>**Nông học:** Nếu đã cắt/thu thân lá bắp làm thức ăn gia súc thì `3–7 ngày` làm đất là đủ; nếu băm vùi nhiều thân bắp tươi già, cần **`>= 7–15 ngày`** + chế phẩm vi sinh để tránh ngộ độc hữu cơ khi ngập nước `[chưa xác minh]`. | *(Đề xuất bổ sung)*: Không cho ngập sạ ngay trong 3 ngày nếu cày vùi nguyên khối thân bắp tươi dày dưới nước; kiểm tra mặn `>= 1,5–2,0‰` đầu vụ lúa Hè Thu. | Thu dọn hoặc băm vùi hoai thân lá bắp kết hợp cày diệt nhộng sâu keo mùa thu trước khi xả nước vào ruộng. | **Cắt sâu bệnh:** Khi đưa nước vào ngập làm lúa, toàn bộ nhộng sâu keo mùa thu, sâu đục thân và nấm hại cạn còn sót từ vụ bắp bị tiêu diệt triệt để.<br>**Lợi cho đất:** Đất đã qua 1 vụ cạn tơi xốp; trả lại chất hữu cơ và một phần Kali nếu tận dụng ủ phân từ phụ phẩm bắp. | `catalog.json`; Cục BVTV; CLRRI |
| 6 | **`dau_xanh -> bap`** (Đậu xanh sang Bắp) | `catalog.json`: **`3 ngày`** `[chưa xác minh]`. | `flood_frequency >= 0.5` hoặc `neighbor_flooded_pct > 70%` nếu bước vào tháng mưa/lũ; hoặc `salinity_forecast_max > 2,0‰` `[chưa xác minh quy đổi ‰]` mà không có ao ngọt riêng (`1,5–2,0‰` cấm mở cống kênh). | Kiểm tra nguy cơ chuyển sang đầu mùa mưa cần đào sâu rãnh thoát nước luống bắp; bật ghim mặn nếu `>= 1,0‰`. | **Cắt sâu bệnh:** Đổi họ thực vật (họ Đậu → họ Hòa thảo cạn), cắt sâu đục quả/bọ trĩ đậu xanh.<br>**Lợi cho đất:** Cây bắp tận dụng trực tiếp lượng đạm sinh học (`30–50 kg N/ha` `[chưa xác minh]`) và đất tơi xốp do đậu xanh để lại, giảm chi phí phân đạm bón lót cho bắp. | `catalog.json`; IAS / CTU |
| 7 | **`bap -> dau_xanh`** (Bắp sang Đậu xanh) | `catalog.json`: **`3 ngày`** `[chưa xác minh]`. | `flood_frequency >= 0.5` hoặc `neighbor_flooded_pct > 70%`; hoặc `salinity_forecast_max >= 1,5‰` `[chưa xác minh quy đổi ‰]` không có ao trữ ngọt độc lập (`1,0–1,49‰` cấm mở cống kênh). | Dọn sạch gốc bắp và nhộng sâu cạn; cần kiểm soát mặn khắt khe hơn vụ bắp (`< 0,5–0,8‰` an toàn; `0,5–0,99‰` hạn chế tưới dồn). | **Cắt sâu bệnh:** Cắt vòng đời sâu keo mùa thu và sâu đục thân của bắp.<br>**Lợi cho đất:** Đậu xanh giúp phục hồi lại lượng đạm mà vụ bắp (cây lấy nhiều đạm) vừa hút đi, duy trì độ màu mỡ trước khi quay lại lúa. | `catalog.json`; Cục BVTV |
| 8 | **`dau_xanh -> dau_xanh`** (Đậu xanh liền vụ) | `catalog.json`: **`3 ngày`** `[chưa xác minh]`.<br>**Khuyến cáo:** Nên hạn chế hoặc kéo dài nghỉ 10–15 ngày xử lý vôi nếu bắt buộc làm lại. | Khóa nếu `flood_frequency >= 0.5` hoặc `neighbor_flooded_pct > 70%` hoặc mặn vượt ngưỡng; cảnh báo mạnh nếu cuối vụ trước bị lở cổ rễ nặng. | `catalog.json` (`cautions`): `lower_confidence: true`; *"Trồng đậu liền vụ dễ tích tụ sâu bệnh [chưa xác minh]."* (nhất là bệnh lở cổ rễ *Rhizoctonia*, gỉ sắt, sâu đục quả và hiện tượng tự độc/mỏi đất cây họ Đậu). | **Không khuyến khích:** Giảm lợi ích cắt sâu bệnh; tăng áp lực nấm đất và sâu đục quả. Nên xen `bap` hoặc quay về `lua` sau 1 vụ đậu xanh. | `catalog.json`; IAS / Cục BVTV `[chưa xác minh]` |
| 9 | **Bỏ trống có chủ đích** (`nghi_dat` / Xả lũ đón phù sa) | Tối thiểu **`21–30 ngày`** giữa 2 vụ lúa để né rầy, hoặc **nghỉ trọn 1 vụ (60–90 ngày/năm)** vào mùa lũ tháng 8–11 hoặc đỉnh hạn mặn mùa khô (`enough_fallow_days = 60 ngày/năm` trong `rules.sample.json` `[chưa xác minh]`). | Không khóa; đây là phương án dự phòng an toàn tối thượng khi tất cả các nhánh trồng trọt đều gặp rủi ro mất vốn quá cao. | Kích hoạt ưu tiên đề xuất khi: (a) `salinity_forecast_max >= 2,0–4,0‰` kéo dài suốt mùa khô mà không có nước ngọt cứu hạn; **HOẶC** (b) `flood_frequency >= 0.5` + `soil_rest_status == "lam_lien_tuc_lau_nam"` (`>= 9 vụ` lúa liền). | **Lợi ích lớn nhất cho vùng lũ & vùng mặn cực đoan:** Cắt đứt 100% chu kỳ rầy nâu, lúa cỏ, sâu bệnh cạn; khi xả lũ đón phù sa (ở vùng phù sa/đê bao lửng), nước lũ rửa trôi độc chất chua phèn/hữu cơ và bồi đắp phù sa tự nhiên; nông hộ **tránh mất trắng vốn đầu tư giống, phân, bơm tát** trong năm hạn mặn lịch sử. | `he-thong-hoa-y-tuong.md` mục 5.2; `rules.sample.json` (`60 ngày/năm` `[chưa xác minh]`); Nghị quyết 120/NQ-CP |

---

## PHẦN D: PHẦN 4 — BẢNG LUẬT LOGIC (RULE ENGINE) & Q&A PROTOCOL CHO CÂY MÀU + LUÂN CANH

### D.1. Bảng luật logic (Rule Engine) cho `dau_xanh`, `bap` và `transitions`

Bảng dưới đây chuẩn hóa toàn bộ điều kiện kích hoạt (`IF`), đầu ra hệ thống (`THEN`), mức ưu tiên xử lý xung đột (`Priority`, theo khung `he-thong-hoa-y-tuong.md` mục 3.4 & 4.2) và lời nông hộ chuẩn không lọt thuật ngữ cấm (`catalog.json`).

| Mã luật | Nhóm / Đối tượng | Điều kiện kích hoạt (`IF`) | Đầu ra hệ thống (`THEN`) & Độ ưu tiên | Lời nông hộ mẫu (không thuật ngữ cấm) | Nguồn đối chiếu |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`R-DX-01`** | Chặn xuống giống & lấy nước mặn đậu xanh | `crop == "dau_xanh"` **AND** (`(stage == "truoc_vu" AND salinity_forecast_max >= 1.5‰)` **OR** `salinity_forecast_max IN [1.0, 1.49]‰`) `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]` **AND** không có ao trữ ngọt độc lập *(xác nhận thực địa của hộ, ngoài schema `indices`)* | - `>= 1,5‰`: **KHẨN / CẤM TUYỆT ĐỐI XUỐNG GIỐNG `truoc_vu`** hoặc lấy nước kênh.<br>- `1,0–1,49‰`: Bật ghim `>= 1,0‰`, **CẤM mở cống lấy nước kênh tưới đậu** (`0,5–0,99‰` theo dõi hạn chế tưới dồn).<br>`Priority = 1` (Khẩn/An toàn sống còn) | *"Nước kênh ngoài sông mặn từ 1,0 phần ngàn trở lên là cấm mở cống tưới đậu; từ 1,5 phần ngàn trở lên thì tuyệt đối không xuống giống hay lấy nước kênh nếu vườn không có ao trữ ngọt riêng."* | Maas & Hoffman / FAO-29; SIWRR; `catalog.json` |
| **`R-DX-02`** | Tưới cứu hạn đậu xanh | `crop == "dau_xanh"` **AND** `stage IN ["cay_con", "ra_hoa", "tao_qua"]` **AND** (`upland_water_stress < 0.50` `[chưa xác minh]` — `0,25–0,49` mức `chuan_bi`, `< 0,25` (`<= 0,24`) mức `khan` trên thang `0–1` của `ecostress.py` **OR** `water_deficit_7d >= 15 mm` — `15–24,9 mm` mức `chuan_bi`, `>= 25 mm` mức `khan` `[chưa xác minh]`) **AND** `salinity_forecast_max < 1.0‰` `[chưa xác minh]` *(tốt nhất `< 0,5–0,8‰`; ở `0,5–0,99‰` hạn chế tưới dồn)* | **BẬT VIỆC TƯỚI RÃNH NHẸ** (nếu `0,5–0,99‰` thì nhắc tưới thưa, không tưới dồn nhiều lần); mức `Khẩn` nếu đang `ra_hoa`/`tao_qua` và `< 0,25` hoặc `>= 25 mm`; `Priority = 2` | *"Đất màu đang thiếu nước rõ, lá đậu bắt đầu héo nhẹ vào trưa nắng. Mình kiểm tra nước kênh còn ngọt dưới 0,8 phần ngàn (hoặc dưới 1 phần ngàn nhưng không tưới dồn) thì tháo tưới thấm vào rãnh cho cây giữ bông, giữ trái."* | ECOSTRESS ESI (`ecostress.py`); FAO-56 (`Kc = 1,15`); IAS / CTU |
| **`R-DX-03`** | Cảnh báo sốc nhiệt đậu xanh | `crop == "dau_xanh"` **AND** `stage == "ra_hoa"` **AND** `heat_days_35c >= 3 ngày` `[chưa xác minh]` **AND** `T2M_MAX >= 35–38 °C` `[chưa xác minh]` *(mức `chuan_bi` cảnh báo sớm từ `heat_days_35c >= 1–2 ngày` `[chưa xác minh]` khớp `A.2.5`)* | **CẢNH BÁO RỤNG HOA / ĐẬU TRÁI KÉM** (`chuan_bi` từ `1–2 ngày`, `khan` từ `>= 3 ngày`); gợi ý giữ ẩm rãnh mát rễ (không tưới phun lên hoa lúc trưa nắng gắt); `Priority = 2` | *"Trời nắng nóng trên 35 độ kéo dài đúng lúc đậu đang trổ bông dễ làm rụng bông. Mình tưới thấm nhẹ rãnh vào sáng sớm hoặc chiều mát để giữ ẩm gốc, tránh tưới xối lúc giữa trưa."* | Khoa học đậu xanh nhiệt đới (`T >= 35–40 °C`); NASA POWER `T2M_MAX` |
| **`R-BP-01`** | Chặn mặn / úng / Sốc nhiệt trổ cờ bắp | `crop == "bap"` **AND** (`(stage == "truoc_vu" AND salinity_forecast_max > 2.0‰)` **OR** `(stage == "tro_co" AND heat_days_35c >= 3 ngày AND T2M_MAX >= 35–38 °C)` `[chưa xác minh]` *(mức `chuan_bi` từ `1–2 ngày` `[chưa xác minh]` khớp `B.2.6`)* **OR** `(neighbor_flooded_pct > 70% AND không có đê bao bơm tiêu)`) `[chưa xác minh quy đổi ‰]` | - `> 2,0‰` ở `truoc_vu` (không ao ngọt riêng): **KHẨN / CẤM TUYỆT ĐỐI xuống giống**.<br>- `1,5–2,0‰`: **CẤM mở cống lấy nước kênh**.<br>- Úng `> 70%`: **KHÓA/HOÃN GIEO**.<br>- `tro_co` + nóng gắt (`chuan_bi` `1–2 ngày`, `khan` `>= 3 ngày`): **TƯỚI GIỮ ẨM KỊP THỜI** nếu `< 1,0‰` (hoặc `1,0–1,49‰` bật ghim hạn chế tưới dồn); `Priority = 1–2` | *"Nước kênh mặn trên 2 phần ngàn (không ao ngọt riêng) thì dứt khoát không xuống giống bắp; từ 1,5 phần ngàn trở lên cấm mở cống lấy nước kênh. Nếu bắp đang trổ cờ gặp nắng gắt mà nước còn dưới 1 phần ngàn (tối đa dưới 1,5 phần ngàn tưới thưa), mình tưới rãnh chiều mát cho bắp thụ phấn đều."* | Maas & Hoffman (`a = 1,7 dS/m`); nghiên cứu phấn bắp (`35–38 °C`); NASA POWER |
| **`R-BP-02`** | Tưới bắp thiếu ẩm & Khóa tưới lúc chín | `crop == "bap"`:<br>- Nhánh A: (`stage IN ["cay_con", "tro_co"]` **AND** (`water_deficit_7d >= 20 mm` — `20–29,9 mm` mức `chuan_bi`, `>= 30 mm` mức `khan` `[chưa xác minh]` **OR** `upland_water_stress < 0.50` `[chưa xác minh]`)) **OR** (`stage == "chin"` trước `75 NSG` **AND** `water_deficit_7d >= 25 mm` `[chưa xác minh]`) **AND** `salinity_forecast_max < 1.5‰`<br>- Nhánh B: `stage == "chin"` (`10–15 ngày` cuối bắp hạt khô `>= 75–90 NSG` `[chưa xác minh]`) | - Nhánh A: Tưới rãnh khi kênh an toàn `< 1,0‰` (`1,0–1,49‰` bật ghim hạn chế tưới dồn; `>= 1,5‰` cấm mở cống); `Priority = 2`.<br>- Nhánh B: **NGƯNG TƯỚI HOÀN TOÀN** (trừ đất cát nứt quá sớm); `Priority = 2` | - Nhánh A: *"Bắp giai đoạn trổ cờ cần nhiều nước nhất, đất đang hụt ẩm, mình kiểm nước kênh còn ngọt dưới 1 phần ngàn (tối đa dưới 1,5 phần ngàn tưới thưa) thì tưới rãnh giữ ẩm vừa đủ."*<br>- Nhánh B: *"Bắp đã chắc hạt, sắp thu hoạch, mình ngưng tưới để trái khô nhanh, không bị mốc đầu trái."* | FAO-56 (`Kc_mid = 1,20`; `Kc_end = 0,60`); Cục Trồng trọt |
| **`R-CL-01`** | Cổng chuyển đổi `lua -> dau_xanh` / `bap` | `transition IN ["lua->dau_xanh", "lua->bap"]` tại mốc `lead_days = 21 ngày` `[chưa xác minh]` trước gặt lúa | - Nếu `flood_frequency >= 0.5` **OR** `neighbor_flooded_pct > 70%`: **KHÓA NHÁNH (`locks`)**.<br>- Nếu `neighbor_flooded_pct IN [30%, 70%]`: **MỞ KÈM `cautions` + `lower_confidence: true`**.<br>- Nếu `neighbor_flooded_pct < 30%` **AND** `flood_frequency < 0.5`: **MỞ BÌNH THƯỜNG**.<br>`Priority = 1` | - Khóa `> 70%`: *"Gần hết ruộng quanh đây còn giữ nước. Trồng đậu/bắp một mình rất dễ úng rễ."*<br>- Cảnh báo `30–70%`: *"Ruộng xung quanh vẫn giữ nước làm lúa. Nếu trồng đậu/bắp, bà con phải lên liếp cao và đào rãnh thoát nước quanh bờ."* | `catalog.json`; `he-thong-hoa-y-tuong.md` mục 3.2 & 5.3 `[chưa xác minh]` |
| **`R-CL-02`** | Nghỉ tối thiểu & Đạo ôn sau đậu xanh | *(Số ngày nghỉ suy diễn từ `season_events` mốc `harvest` gần nhất đến ngày xuống giống dự kiến)*:<br>- Nhánh A: `transition == "lua->lua"` **AND** số ngày sau `harvest` `< 21 ngày` (khi vùng có rầy)<br>- Nhánh B: `transition IN ["lua->dau_xanh", "lua->bap"]` **AND** số ngày sau `harvest` `< 7 ngày`<br>- Nhánh C: `transition == "dau_xanh->lua"` (đầu vụ lúa) | - Nhánh A: Cảnh báo né rầy `21–30 ngày` (so với mốc cấu hình tối thiểu `3 ngày` trong `catalog.json` `[chưa xác minh]`).<br>- Nhánh B: Ép đủ `7–10 ngày` rút ráo lên liếp.<br>- Nhánh C: Gợi ý giảm **~20–30% phân đạm Urê đợt 1** `[chưa xác minh]` để ngừa thừa đạm nổ đạo ôn. | - Nhánh B: *"Đất vừa gặt lúa còn ướt sũng, mình cần tháo ráo và để nghỉ ít nhất 7 ngày, lên liếp xong mới trỉa đậu/bắp."*<br>- Nhánh C: *"Vụ trước trồng đậu xanh đất đã có thêm đạm tự nhiên, vụ lúa này mình bớt phân đạm đợt đầu để lúa không tốt lốp dễ bị đạo ôn."* | `catalog.json`; Cục BVTV; IAS / CTU (`30–50 kg N/ha` `[chưa xác minh]`) |
| **`R-CL-03`** | Xung đột & Che mây ECOSTRESS (`confidence`) | (`upland_water_stress == null` — *mây che hoặc quá hạn `MAX_AGE_DAYS = 16 ngày` trong `ecostress.py`, `confidence.level = "thap"`*) **OR** (`rain_10d` dự báo mưa lớn trùng lịch tưới màu) **OR** ((`crop == "dau_xanh"` **AND** `salinity_forecast_max >= 1,0‰`) **OR** (`crop == "bap"` **AND** `salinity_forecast_max >= 1,5‰`) trùng lúc cây màu khát nước) | - Mây che/quá hạn ECOSTRESS (`ecostress.py`: `MAX_AGE_DAYS = 16`): Hạ `confidence.level = "vua"` hoặc `"thap"`, lùi về dùng `water_deficit_7d` + `soil_moisture_anomaly` và hỏi nông dân quan sát lá héo/mặt đất.<br>- Mưa lớn sắp tới: Hoãn tưới, mở ngay việc kiểm tra thoát nước rãnh.<br>- Nước mặn + thiếu ẩm: **LUẬT MẶN THẮNG (`Priority = 1`)** — khóa mở cống lấy nước kênh mặn (`>= 1,0‰` với đậu xanh; `>= 1,5‰` với bắp). | - Mây che: *"Mấy ngày nay trời nhiều mây nên ảnh vệ tinh đo độ khát nước của cây màu bị che. Bà con ra thăm liếp lúc trưa nắng xem lá có bị cụp héo hay đất nứt mặt không để quyết định tưới."*<br>- Mặn + hạn: *"Cây đang thiếu nước nhưng nước kênh đã mặn vượt mức chịu của đậu/bắp, tuyệt đối không mở cống lấy nước mặn tưới vô liếp."* | `pipeline/indices/ecostress.py`; `pipeline/run_day.py`; `he-thong-hoa-y-tuong.md` mục 3.4 |

---

### D.2. Giao thức Giải trình (Q&A Protocol) & 4 Tình huống mẫu cho cây màu + luân canh

#### Nguyên tắc giải trình 3 lớp (tránh lọt thuật ngữ vệ tinh)
Khi trả lời câu hỏi *"Tại sao khuyên vậy?"*, trợ lý luôn tách rõ:
1. **Lý do tại ruộng (lời mộc mạc):** Đưa các dấu hiệu thực tế nông dân nhìn/sờ được trước (mực nước ruộng kế bên, độ mặn nước kênh, độ ẩm gốc, nắng gắt trưa).
2. **Bằng chứng vệ tinh/thời tiết (đọc theo lớp kỹ thuật nội bộ nhưng dịch sang tiếng bình dân):** Tuyệt đối không chèn ký hiệu `NDVI`, `GDD`, `ET`, `ET₀`, `ESI`, `Kc`, `SMAP`, `LSWI`, `NDWI`, `HLS`, `IMERG` vào câu trả lời cho nông hộ.
3. **Bước kiểm chứng tay chân:** Luôn kèm 1 thao tác kiểm tra tại chỗ + phương án dự phòng nếu trời mây che ảnh vệ tinh.

---

#### 4 Tình huống Q&A mẫu (đối chiếu Rule Engine)

**Tình huống 1 — Tại sao `neighbor_flooded_pct > 70%` thì khóa nhánh chuyển sang trồng đậu xanh?**
- **Hỏi (Nông dân):** *"Tui sắp cắt xong lúa Đông Xuân, đất nhà tui gò cao hơn bờ một chút, tính trỉa vài công đậu xanh ăn chắc. Sao máy lại khóa không cho chọn trồng đậu xanh?"*
- **Dữ liệu đầu vào & Luật kích hoạt:** `transition == "lua->dau_xanh"`, `neighbor_flooded_pct == 78%` (`> 70%` trong bán kính `400 m` `[chưa xác minh]`) → kích hoạt **`R-CL-01` (nhánh khóa `locks > 70%`)**.
- **Trả lời chuẩn (bản nông dân — không thuật ngữ cấm):**
  > *"Trong vòng 400 mét quanh ruộng mình hiện có gần 8 phần ruộng hàng xóm vẫn còn giữ nước làm lúa. Cây đậu xanh rất sợ úng rễ; khi ruộng kế bên ngậm nước suốt ngày đêm, nước sẽ thấm ngang qua bờ làm đất dưới gốc đậu bị sũng nước và thối rễ, dễ mất trắng tiền giống phân. Chú giữ hướng làm lúa hoặc để ruộng nghỉ một thời gian; chỉ trồng đậu nếu cả xóm cùng tháo cạn nước hoặc ruộng nhà có bờ bao kín và mương thoát nước thật sâu tách biệt hẳn với xung quanh."*

**Tình huống 2 — Tại sao `neighbor_flooded_pct` ở mức `30–70%` vẫn mở nhánh màu nhưng bắt lên liếp cao và hạ độ tin cậy?**
- **Hỏi (Nông dân):** *"Ruộng quanh nhà tui có khoảng phân nửa người ta rút nước rồi, phân nửa còn giữ nước. Sao máy vẫn cho tui chọn trồng đậu xanh hoặc bắp, nhưng lại hiện dấu nhắc độ tin cậy Vừa và bắt đào rãnh cực vậy?"*
- **Dữ liệu đầu vào & Luật kích hoạt:** `neighbor_flooded_pct == 48%` (`30–70%` `[chưa xác minh]`), `flood_frequency < 0.5` → kích hoạt **`R-CL-01` (nhánh mở kèm `cautions` `30–70%` + `lower_confidence: true`)**.
- **Trả lời chuẩn (bản nông dân — không thuật ngữ cấm):**
  > *"Quanh ruộng mình vẫn còn khoảng phân nửa ruộng giữ nước nên nước ngầm vẫn còn dềnh lên, chứ chưa khô hẳn đồng loạt. Vẫn trồng đậu hoặc bắp được nếu chú chịu khó lên liếp cao từ 20 đến 30 phân và đào rãnh thoát nước sâu quanh bốn bờ để cắt mạch nước thấm từ ruộng kế bên. Máy báo độ tin cậy mức Vừa vì vệ tinh chỉ nhìn được mặt ruộng xung quanh rộng, còn bờ bao nhà chú cao hay thấp, đất cát hay đất thịt thoát nước nhanh hay chậm thì chỉ có chú ra đồng nhìn mới chắc chắn được."*

**Tình huống 3 — Giải thích khi `upland_water_stress` (ECOSTRESS) bị mây che hoặc quá hạn `16 ngày` & ô lưới `70 m`**
- **Hỏi (Nông dân):** *"Mấy bữa nay trời âm u lúc nắng lúc mây, sao mục theo dõi độ khát nước của cây đậu xanh cứ báo tin cậy Thấp và nhắc tui phải tự ra bóp đất?"*
- **Dữ liệu đầu vào & Luật kích hoạt:** `upland_water_stress == null` (do mây che hoặc tuổi ảnh `> 16 ngày` theo `MAX_AGE_DAYS = 16` trong `pipeline/indices/ecostress.py`), ô ảnh `70 m` (có thể lẫn bờ cỏ/mương nhỏ của thửa 2–3 công ĐBSCL) → kích hoạt **`R-CL-03`**, lùi về `water_deficit_7d` + `soil_moisture_anomaly`.
- **Trả lời chuẩn (bản nông dân — không thuật ngữ cấm):**
  > *"Vệ tinh đo độ khát nước của lá cây màu chụp bằng tia nhiệt từ trên cao, nên hễ trời nhiều mây hoặc mấy tuần chưa có lượt ảnh trong thì mắt vệ tinh bị che mất, lại thêm một ô ảnh rộng cỡ 70 mét có thể dính cả mương nước hay bờ cỏ kế bên ruộng nhỏ. Vì vậy máy chủ động hạ độ tin cậy xuống mức Thấp để không đoán bừa. Bà con ra liếp lúc gần trưa: nếu thấy đọt đậu hơi cụp xuống hoặc bới đất sâu cỡ một lóng tay thấy đất tơi khô không nắm thành cục được, cộng thêm nước kênh còn ngọt dưới 1 phần ngàn, thì mình hãy cho nước vào rãnh tưới thấm nhẹ."*

**Tình huống 4 — Tính khoảng bỏ trống tối thiểu (`min_fallow_days`) giữa lúa Đông Xuân và đậu xanh/bắp so với làm lúa tiếp**
- **Hỏi (Nông dân):** *"Tui mới gặt lúa Đông Xuân hôm kia. Nếu tui sạ lúa Hè Thu liền sau 3–4 ngày thì sao, còn nếu đổi qua trồng đậu xanh hoặc bắp thì phải bỏ ruộng nghỉ mấy ngày mới làm đất được?"*
- **Dữ liệu đầu vào & Luật kích hoạt:** `catalog.json` (`lua->lua`: `3`, `lua->dau_xanh`: `7`, `lua->bap`: `7` `[chưa xác minh]`) đối chiếu khuyến cáo né rầy `21–30 ngày` của Cục BVTV → kích hoạt **`R-CL-02`**.
- **Trả lời chuẩn (bản nông dân — không thuật ngữ cấm):**
  > *"Nếu chú định làm lúa tiếp, theo kỹ thuật tránh rầy nâu truyền bệnh vàng lùn – lùn xoắn lá, tốt nhất nên bỏ ruộng nghỉ và dọn sạch lúa chét ít nhất 21 đến 30 ngày cho rầy mất chỗ ăn rồi mới sạ đồng loạt cùng xóm (mốc 3 ngày trong cấu hình ban đầu chỉ là tối thiểu để cày xới nếu cả vùng đã sạch rầy, vẫn cần kiểm tra lại tại địa phương). Còn nếu chú chuyển sang trồng đậu xanh hoặc bắp, đất ruộng lúa vừa gặt còn sũng nước nên phải tháo cạn và cho đất nghỉ ráo từ 7 đến 10 ngày mới đủ khô để cày phá lớp đất cứng bên dưới, lên liếp cao và trỉa giống không bị thối hột."*

---

### Phụ lục A: Tóm tắt các ngưỡng `[chưa xác minh]` của cây màu & luân canh cần team Nông học ĐBSCL chốt

| Nhóm tham số | Giá trị hiện đặt / cần kiểm chứng | Nguồn đề xuất đối chiếu |
| :--- | :--- | :--- |
| **GDD & Mốc NSG `dau_xanh` / `bap`** | `dau_xanh`: `0 / 20 / 35 / 58 NSG` (`length_days = 70`, `T_base = 8 °C`); `bap`: `0 / 30 / 55 NSG` (`length_days = 100`, `T_base = 10 °C`) | Khảo nghiệm giống thực tế ĐBSCL (ĐX201, ĐX22, DX208; bắp lai/nếp IAS & CLRRI) |
| **Ngưỡng `upland_water_stress` (ESI) & `water_deficit_7d`** | Thang `0–1` trong `ecostress.py`: `< 0,50` (`0,25–0,49` mức `chuan_bi`) và `< 0,25` (`0,00–0,24` mức `khan`); `water_deficit_7d` đậu xanh `>= 15–25 mm`, bắp `>= 20–30 mm` `[chưa xác minh]` | Hiệu chỉnh dữ liệu ECOSTRESS thực tế tại chân đất phù sa/giồng Trà Vinh – Vĩnh Long |
| **Ngưỡng mặn từng giai đoạn `dau_xanh` & `bap`** | Đậu xanh: `< 0,5–0,8‰` an toàn, `0,5–0,99‰` hạn chế tưới dồn, `1,0–1,49‰` cấm mở cống kênh (bật ghim `>= 1,0‰`), `>= 1,5‰` khẩn/cấm tuyệt đối xuống giống `truoc_vu` hoặc lấy nước kênh (trừ ao ngọt độc lập).<br>Bắp: `< 1,0‰` an toàn, `1,0–1,49‰` hạn chế tưới dồn (bật ghim `>= 1,0‰`), `1,5–2,0‰` cấm mở cống kênh, `> 2,0‰` khẩn/cấm tuyệt đối `truoc_vu` khóa xuống giống nếu không có ao ngọt riêng `[chưa xác minh quy đổi ‰]` | Quy đổi EC đất bão hòa (FAO-29/Maas-Hoffman) sang độ mặn nước tưới thực tế kênh mương ĐBSCL |
| **Thủy văn & Cổng chuyển đổi vụ** | `neighbor_flooded_pct`: `30%` / `70%`; `flood_frequency >= 0.5`; `min_fallow_days`: `3` vs `7` vs `21–30 ngày`; lượng đạm đậu xanh để lại `30–50 kg N/ha` (giảm `20–30%` Urê vụ lúa sau) | Thí nghiệm đồng ruộng IAS / ĐH Cần Thơ & Chi cục Trồng trọt BVTV Trà Vinh (Vĩnh Long) |
