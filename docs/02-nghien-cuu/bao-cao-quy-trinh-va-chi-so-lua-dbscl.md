# BÁO CÁO QUY TRÌNH CANH TÁC & MA TRẬN CHỈ SỐ LÚA NGẮN NGÀY ĐỒNG BẰNG SÔNG CỬU LONG

- **Dự án:** FieldMate: trợ lý mùa vụ cho nông hộ
- **Phạm vi:** Lúa ngắn ngày (85–110 ngày) vùng Đồng bằng sông Cửu Long (ĐBSCL), gồm vùng ngọt thâm canh 2–3 vụ (Đông Xuân, Hè Thu, Thu Đông) và vùng ven biển ảnh hưởng xâm nhập mặn (như Trà Cú – Trà Vinh/Vĩnh Long)
- **Trạng thái:** Hoàn chỉnh
- **Quy ước mã hệ thống đối chiếu:** `contracts/daily-indices.schema.json`, `app/assets/knowledge/catalog.json`, `pipeline/config/knowledge.sample.json`, `pipeline/config/rules.sample.json`

## MỤC LỤC

- [HIỆU CHỈNH MỐC THỜI GIAN SINH TRƯỞNG & NHIỆT TÍCH LŨY THEO GIỐNG CHỦ LỰC ĐBSCL](#hiệu-chỉnh-mốc-thời-gian-sinh-trưởng--nhiệt-tích-lũy-theo-giống-chủ-lực-đbscl)
- [PHẦN 1: QUY TRÌNH CANH TÁC LÚA THEO 7 GIAI ĐOẠN (`truoc_vu` → `sau_gat`)](#phần-1-quy-trình-canh-tác-lúa-theo-7-giai-đoạn-truoc_vu--sau_gat)
  - [Giai đoạn 1: Chuẩn bị đất & giống trước xuống giống (`truoc_vu`: T−21 đến T0)](#giai-đoạn-1-chuẩn-bị-đất--giống-trước-xuống-giống-truoc_vu-t21-đến-t0)
  - [Giai đoạn 2: Nảy mầm / Mạ (`nay_mam`: 0 – 9 NSG | `gdd` 0–169 `[chưa xác minh]`)](#giai-đoạn-2-nảy-mầm--mạ-nay_mam-0--9-nsg--gdd-0169-chưa-xác-minh)
  - [Giai đoạn 3: Đẻ nhánh (`de_nhanh`: 10 – 39 NSG | `gdd` 170–679 `[chưa xác minh]`)](#giai-đoạn-3-đẻ-nhánh-de_nhanh-10--39-nsg--gdd-170679-chưa-xác-minh)
  - [Giai đoạn 4: Làm đòng (`lam_dong`: 40 – 59 NSG | `gdd` 680–1.019 `[chưa xác minh]`)](#giai-đoạn-4-làm-đòng-lam_dong-40--59-nsg--gdd-6801019-chưa-xác-minh)
  - [Giai đoạn 5: Trổ bông – Phơi màu (`tro_bong`: 60 – 74 NSG | `gdd` 1.020–1.274 `[chưa xác minh]`)](#giai-đoạn-5-trổ-bông--phơi-màu-tro_bong-60--74-nsg--gdd-10201274-chưa-xác-minh)
  - [Giai đoạn 6: Vô gạo – Chín (`chin`: 75 – 95/110 NSG | `gdd` >= 1.275 `[chưa xác minh]`)](#giai-đoạn-6-vô-gạo--chín-chin-75--95110-nsg--gdd--1275-chưa-xác-minh)
  - [Giai đoạn 7: Sau thu hoạch & Chuyển tiếp vụ (`sau_gat`: T_gặt đến T_gặt + 15–30 ngày)](#giai-đoạn-7-sau-thu-hoạch--chuyển-tiếp-vụ-sau_gat-t_gặt-đến-t_gặt--1530-ngày)
- [PHẦN 2: MA TRẬN ỨNG PHÓ KHI CÓ BIẾN ĐỔI CỦA CÁC CHỈ SỐ (7 NHÓM A–G)](#phần-2-ma-trận-ứng-phó-khi-có-biến-đổi-của-các-chỉ-số-7-nhóm-ag)
  - [Nhóm A: Nhiệt & Tiến độ sinh trưởng](#nhóm-a-nhiệt--tiến-độ-sinh-trưởng)
  - [Nhóm B: Nước, Mưa & Ẩm](#nhóm-b-nước-mưa--ẩm)
  - [Nhóm C: Xâm nhập mặn & Triều cường (`salinity_forecast_max`)](#nhóm-c-xâm-nhập-mặn--triều-cường-salinity_forecast_max)
  - [Nhóm D: Thủy văn vùng & Ruộng xung quanh (`flood_frequency`, `neighbor_flooded_pct`)](#nhóm-d-thủy-văn-vùng--ruộng-xung-quanh-flood_frequency-neighbor_flooded_pct)
  - [Nhóm E: Sinh khối, Đất & Lịch sử canh tác (`ndvi`, `sow_date_estimate`, `soil_rest_status`, đốt rơm, nền đất)](#nhóm-e-sinh-khối-đất--lịch-sử-canh-tác-ndvi-sow_date_estimate-soil_rest_status-đốt-rơm-nền-đất)
  - [Nhóm F: Nguy cơ sâu bệnh & Ngộ độc sinh lý (`disease_risk`)](#nhóm-f-nguy-cơ-sâu-bệnh--ngộ-độc-sinh-lý-disease_risk)
  - [Nhóm G: Dị thường dữ liệu, Mây che & Độ tin cậy (`confidence`)](#nhóm-g-dị-thường-dữ-liệu-mây-che--độ-tin-cậy-confidence)
- [PHẦN 3: BẢNG TỔNG HỢP LUẬT LOGIC CHUẨN HÓA (RULE ENGINE)](#phần-3-bảng-tổng-hợp-luật-logic-chuẩn-hóa-rule-engine)
- [PHẦN 4: GIAO THỨC GIẢI TRÌNH & ĐÁP ỨNG THẮC MẮC (Q&A PROTOCOL)](#phần-4-giao-thức-giải-trình--đáp-ứng-thắc-mắc-qa-protocol)
  - [4.1. Khung Giải trình Ngưỡng (6 điểm bắt buộc)](#41-khung-giải-trình-ngưỡng-6-điểm-bắt-buộc)
  - [4.2. Khung Giải trình Hành động & Điều kiện Bỏ qua / Hoãn / Cấm](#42-khung-giải-trình-hành-động--điều-kiện-bỏ-qua--hoãn--cấm)
  - [4.3. Chín tình huống Q&A thực tế & liên thông vùng ĐBSCL (Lúa ↔ Cây màu ↔ Kho bệnh ↔ Nguồn Trà Cú)](#43-chín-tình-huống-qa-thực-tế--liên-thông-vùng-đbscl-lúa--cây-màu--kho-bệnh--nguồn-trà-cú)
- [PHỤ LỤC A: DANH MỤC TỔNG HỢP CÁC NGƯỠNG `[chưa xác minh]` CẦN KIỂM CHỨNG ĐỊA PHƯƠNG](#phụ-lục-a-danh-mục-tổng-hợp-các-ngưỡng-chưa-xác-minh-cần-kiểm-chứng-địa-phương)

---

## HIỆU CHỈNH MỐC THỜI GIAN SINH TRƯỞNG & NHIỆT TÍCH LŨY THEO GIỐNG CHỦ LỰC ĐBSCL

Tại ĐBSCL, quy trình khuyến nông chính thống (Cục Trồng trọt và BVTV, Viện Lúa ĐBSCL – CLRRI) lấy **Ngày sau gieo/sạ (NSS/NSG)** kết hợp **dấu hiệu hình thái** (bóc thân đo tim đèn 1–3 mm) làm chuẩn. Khi quy đổi sang chỉ số `gdd` (**nền `base_temp_c = 10 °C`** như phần lớn nghiên cứu GDD lúa — Mote 2015 dẫn Thomas 1957; còn **ORYZA2000** của IRRI dùng nền `8 °C`, tối ưu `30 °C`, tối đa `42 °C`; nhiệt độ trung bình ĐBSCL 26–29 °C tạo ~16–19 °C·ngày/ngày), khung mặc định trong `knowledge.sample.json` (`0 / 170 / 680 / 1.020 / 1.275 °C·ngày`, thực chất là `NSG × ~17`, chưa đo trên giống ĐBSCL `[chưa xác minh]`) được hiệu chỉnh theo nhóm giống phổ biến như sau:

| Nhóm giống phổ biến | Thời gian sinh trưởng (NSG) | `nay_mam` (NSG) | `de_nhanh` (NSG) | `lam_dong` / Đón đòng (`TGST − 50`) | `tro_bong` (NSG) | `chin` (NSG) | Tổng `gdd` ước tính (`T_base = 10 °C`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Khung mẫu hệ thống** (`catalog.json` / `knowledge.sample.json`) | 85–110 | 0–9 | 10–39 (`>= 170` `[chưa xác minh]`) | 40–59 (`>= 680` `[chưa xác minh]`) | 60–74 (`>= 1.020` `[chưa xác minh]`) | 75–95/110 (`>= 1.275` `[chưa xác minh]`) | 1.450–1.950 `[chưa xác minh]` |
| **OM5451** (rất ngắn ngày, gieo sớm né mặn) | 88–93 (ĐX); 90–95 (HT/TĐ) | 0–9 | 10–37 | 38–57 (đón đòng ~38–42) | 58–69 | 70–95 | ~1.450–1.700 `[chưa xác minh]` |
| **Đài Thơm 8** | 90–95 (tới 100 tùy vụ) | 0–9 | 10–39 | 40–59 (đón đòng ~40–45) | 60–71 | 72–98 | ~1.500–1.780 `[chưa xác minh]` |
| **OM18** | 95–100 | 0–9 | 10–41 | 42–61 (đón đòng ~42–48) | 62–74 | 75–100 | ~1.580–1.850 `[chưa xác minh]` |
| **ST24 / ST25** (thơm đặc sản, vùng lúa–tôm/lúa–màu) | 102–110 (ĐX có thể tới 115) | 0–9 | 10–47 | 48–67 (đón đòng ~50–55) | 68–81 | 82–110 | ~1.700–2.050 `[chưa xác minh]` |

*Khung lịch thời vụ tham khảo theo `catalog.json` (cần đối chiếu lịch của từng tỉnh mỗi vụ):* **Đông Xuân 2026–2027** vùng ven biển Vĩnh Long (gồm Trà Cú, theo `CV 2504/2026` mục 2): sạ sớm **10–30/10/2026**, đợt 1 **01–30/11/2026**, đợt 2 **01–31/12/2026**, hạn chót xong trước **10/01/2027** (`catalog.json`: `10/10–10/01`); **Thu Đông 2026** Vĩnh Long (`VL-TĐ26`): **5–25/7, 5–25/8, 5–25/9, 1–15/10** (`catalog.json`: `05/07–15/10`); **Hè Thu** (`15/04–31/05` `[chưa xác minh]`). Vụ Đông Xuân đêm se lạnh (tháng 12–01) tích lũy `gdd` đầu vụ chậm hơn nên có thể kéo dài 3–5 ngày; vụ Hè Thu nắng nóng đầu vụ nên tích lũy `gdd` nhanh hơn; vụ Thu Đông mưa nhiều bức xạ thấp dễ kéo dài vô gạo và tăng rủi ro đổ ngã. *(Giống chịu mặn theo danh sách Viện Lúa ĐBSCL khuyến cáo [VOV 2026]: OM2517, OM8959, OM11735, OM9582, OM9577, OM429, OM380 — chịu 2–4‰; không gắn nhãn "chịu mặn" cho OM5451 hay ST24/25).*

---

## PHẦN 1: QUY TRÌNH CANH TÁC LÚA THEO 7 GIAI ĐOẠN (`truoc_vu` → `sau_gat`)

### Giai đoạn 1: Chuẩn bị đất & giống trước xuống giống (`truoc_vu`: T−21 đến T0)

#### Việc 1.1: Nghỉ đất giãn vụ, vệ sinh đồng ruộng & cày ải phơi đất (`truoc_vu`)
1. **Tên việc & Mã giai đoạn:** Nghỉ đất giãn vụ, dọn lúa chét/cỏ dại & cày ải phơi đất — `truoc_vu`
2. **Thời điểm chuẩn:**
   - Tối thiểu **T−21 đến T−30** trước khi xuống giống vụ mới (thời gian cách ly giữa 2 vụ ít nhất 3 tuần theo khuyến cáo né rầy của Cục BVTV). `gdd = 0`.
   - *Điều chỉnh theo vụ:* Bắt buộc siết chặt từ vụ Hè Thu sang Thu Đông và Thu Đông sang Đông Xuân ở vùng 3 vụ để cắt cầu nối rầy nâu và bệnh vàng lùn – lùn xoắn lá; vùng ven biển (Trà Cú) chờ mưa đầu mùa vào vụ Hè Thu/Mùa có thể kéo dài thời gian nghỉ đất hơn (`fallow_days_per_year` cao hơn).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Cắt đứt vòng đời rầy nâu, tiêu diệt lúa chét và cỏ dại là ký chủ phụ của virus vàng lùn – lùn xoắn lá, giúp đất thoáng khí oxy hóa bớt chất khử độc từ vụ trước.
   - *Nếu không đủ ngày nghỉ (`< 21 ngày`) hoặc làm sát ngày sạ:* Rầy nâu từ ruộng lân cận hoặc lúa chét di trú sang chích hút mạ non ngay từ `nay_mam`, truyền virus không thể chữa; đất còn yếm khí dễ gây ngộ độc hữu cơ.
   - *Nếu cày phơi đất quá sâu, để khô nứt nẻ kéo dài trên đất phèn tiềm tàng:* Tầng sinh phèn bị oxy hóa gây xì phèn nặng (`pH < 4,5`) khi đưa nước vào.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `consecutive_rice_seasons`, `fallow_days_per_year`, `soil_rest_status`, sự kiện `harvest` vụ trước trong `season_events`.
   - *(b) Chỉ số điều kiện kèm theo:* `rain_10d`, `field_water`, `neighbor_flooded_pct`, nền đất (phèn/phù sa/sét), bản tin BVTV tỉnh.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ sâu tầng phèn tiềm tàng, mật độ rầy nâu vào bẫy đèn địa phương, tỷ lệ lúa chét còn sót trên ruộng.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `days_since_last_harvest >= 0` AND chuẩn bị xuống giống vụ lúa mới.
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bước cày phơi đất khô kiệt đối với ruộng **đất phèn nặng hoặc phèn tiềm tàng nông** (giữ đất ẩm hoặc cày ngập nông để tránh xì phèn). Bỏ qua cày ải sâu nếu ruộng đang nằm trong vùng xả lũ mùa nước nổi (`neighbor_flooded_pct > 70%` `[chưa xác minh]`).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM xuống giống nối đuôi** khi khoảng cách giữa `harvest` vụ trước và ngày dự kiến sạ **`< 14 ngày`** sau vụ Đông Xuân (theo QĐ 4043; cách ly giữa hai vụ **2–3 tuần** theo Sở NN&MT tỉnh Vĩnh Long TĐ 2026). **HOÃN phơi đất** nếu dự báo mưa lớn liên tục (`rain_10d` dự báo cao) gây ngập úng không phơi được.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi`):** *Kỹ thuật:* Sau Đông Xuân giữ ruộng khô tối thiểu **14 ngày** (`QĐ 4043`; các vụ khác cách ly **2–3 tuần** theo lịch tỉnh Vĩnh Long), cắt/cày vùi sạch lúa chét, phơi đất 7–10 ngày (trên đất phù sa ngọt). *Lời nông dân:* *"Sau Đông Xuân giữ ruộng khô ít nhất 2 tuần (cách ly giữa hai vụ 2–3 tuần theo khuyến cáo của tỉnh), dọn sạch lúa chét và cỏ bờ rồi hãy trục làm đất."*
   - **Phương án 2 (`theo_doi` – dành cho đất phèn):** *Kỹ thuật:* Cày trục trong điều kiện đất đủ ẩm hoặc ngập nông, giữ ẩm liên tục đến ngày sạ, không phơi nứt sâu. *Lời nông dân:* *"Đất phèn thì đừng phơi nứt nẻ sâu kẻo xì phèn chua, chỉ cần trục sạch lúa chét rồi giữ đất ẩm chờ ngày sạ."*
   - **Phương án 3 (`khan` – khi định sạ sớm `< 14 ngày` sau Đông Xuân; `14–21 ngày` là mức cảnh báo):** *Kỹ thuật:* Lùi ngày xuống giống theo đúng lịch xuống giống tập trung của tỉnh/huyện hoặc chuyển 1 vụ màu nếu `consecutive_rice_seasons >= 3` (`rice_streak = 3`, `[ngưỡng nhóm]`; `soil_rest_status == "lam_lien_tuc"`). *Lời nông dân:* *"Ruộng vừa gặt Đông Xuân chưa đủ 2 tuần (hoặc chưa đủ 2–3 tuần cách ly) thì khoan sạ liền, nên chờ đúng đợt xuống giống của xã để tránh rầy nâu truyền bệnh."*
   - **Không làm lần này:** Chỉ bỏ qua nếu ruộng đã nghỉ đất đủ **2–3 tuần** (hoặc vừa qua vụ luân canh màu/tôm và mặt ruộng sạch lúa chét).
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Ruộng sạch lúa chét, cỏ bờ đã phát quang, đất tơi ráo, không còn rầy nâu trú ngụ.
   - *Vệ tinh:* `season_events` ghi nhận `harvest` vụ trước và khoảng `ndvi` thấp (`<= 0.35` `[chưa xác minh]`) kéo dài tối thiểu **14 ngày** sau ĐX (`2–3 tuần` cách ly) không có `green_up` sớm do lúa chét.
8. **Nguồn trích dẫn uy tín:** QĐ 4043/QĐ-TTTV-TTBVTV (10/11/2025, mục Quản lý rơm rạ – sau ĐX vùi gốc rạ ngay, giữ khô tối thiểu 2 tuần); Sở Nông nghiệp và Môi trường (NN&MT) tỉnh Vĩnh Long (khuyến cáo cách ly giữa 2 vụ **2–3 tuần**, mỗi tiểu vùng sạ tập trung `<= 7 ngày` – `VL-TĐ26`) *(bỏ câu "Cục BVTV khuyến cáo 21–30 ngày")*; Linh 2016 (luân canh ít nhất 1 vụ màu).

#### Việc 1.2: Xử lý rơm rạ trước xuống giống (`truoc_vu`)
1. **Tên việc & Mã giai đoạn:** Thu gom hoặc phân hủy sinh học rơm rạ (Không đốt rơm) — `truoc_vu`
2. **Thời điểm chuẩn:**
   - Thu rơm hoặc vùi rơm đúng kỹ thuật: **không vùi rơm trong ruộng ngập** (`QĐ 4043` mục 3). Sau **Đông Xuân**: xới vùi gốc rạ ngay, giữ khô **tối thiểu 2 tuần (14 ngày)**; sau **Hè Thu, Thu Đông**: xới ngay kết hợp chế phẩm sinh học; rút hết nước **10–15 ngày** trước làm đất (`QĐ 4043` mục 1.4a; `ST145` IV.2). *(Mốc chờ 5–7 / 7–10 ngày sau chế phẩm là `[giả định nhóm]`, bỏ mốc 20–30 ngày vùi rơm tươi cũ).*
   - *Điều chỉnh theo vụ:* Vụ Hè Thu và Thu Đông mưa nhiều dễ bị ngập nước yếm khí sau khi cày vùi rơm, làm tăng nguy cơ ngộ độc hữu cơ (sinh H₂S, CH₄, acid hữu cơ) nên ưu tiên thu gom rơm ra khỏi đồng sớm (`<= 5 ngày` sau gặt) càng sớm càng tốt.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Ngăn ngộ độc hữu cơ đầu vụ (thối rễ đen, nghẹt rễ mạ), cắt phát thải khí nhà kính CH₄ và thực hiện nông nghiệp tuần hoàn theo Đề án 1 triệu ha (`QĐ 4043`).
   - *Nếu vùi rơm tươi ngập nước rồi sạ ngay:* Rễ mạ bị thối đen, lúa vàng lụi đầu vụ, có thể làm giảm tới 15% năng suất (theo ĐH Cần Thơ; không vùi rơm ngập là quy định bắt buộc của QĐ 4043).
   - *Nếu đốt rơm trên đồng:* Mất chất hữu cơ và vi sinh vật đất mặt, phát thải khí nhà kính, vi phạm tiêu chuẩn canh tác phát thải thấp.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* Sự kiện `harvest` trong `season_events`, điểm cháy FIRMS (nếu tích hợp), `consecutive_rice_seasons`.
   - *(b) Chỉ số điều kiện kèm theo:* `field_water`, `rain_10d`, `T2M`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Lượng rơm rạ còn phủ trên mặt ruộng (đã cuốn hay còn rải dày), mùi hôi tanh H₂S của bùn khi cày trục.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Ruộng vừa thu hoạch xong và vẫn còn rơm rạ trên mặt đồng.
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bước phun phân hủy rơm dày nếu toàn bộ rơm đã được thu gom bằng máy cuộn rơm ra khỏi ruộng ngay sau thu hoạch (chỉ còn gốc rạ thấp).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM đốt rơm rạ tại ruộng.** **CẤM xuống giống** ngay sau khi cày vùi rơm tươi trong ruộng ngập nước khi chưa qua tối thiểu 5–7 ngày phân hủy hiếu khí (có *Trichoderma* và đã tháo ráo nước). **HOÃN phun *Trichoderma*** khi trời đang mưa to gây rửa trôi hoặc ruộng ngập sâu không rút nước cho ráo mặt được.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – ưu tiên Đề án 1 triệu ha):** *Kỹ thuật:* Dùng máy cuốn thu gom rơm ra khỏi ruộng (bán, trồng nấm, làm thức ăn gia súc, ủ phân hữu cơ), chỉ cày trục nhẹ gốc rạ. *Lời nông dân:* *"Cuốn rơm chở khỏi ruộng bán hoặc ủ làm nấm, tuyệt đối không đốt rơm trên đồng để đất khỏe và vụ mới không bị ngộ độc rễ."*
   - **Phương án 2 (`chuan_bi` – xử lý tại ruộng):** *Kỹ thuật:* Phun đều chế phẩm vi sinh *Trichoderma* lên rơm rạ ẩm, cày vùi/trục bùn rồi **tháo cạn nước để mặt đất ráo 5–7 ngày** (tốt nhất 7–10 ngày) cho rơm phân hủy hiếu khí trước khi làm đất lần cuối. *Lời nông dân:* *"Nếu để rơm lại ruộng thì phun nấm Trichoderma, xới trộn rồi tháo cạn nước cho ráo mặt 5–7 ngày cho rơm hoai mục hẳn mới lấy nước vô sạ."*
   - **Phương án 3 (`khan` – khi cận ngày sạ không kịp ủ):** *Kỹ thuật:* Kéo gom rơm lên bờ ủ đống, tuyệt đối không vùi rơm tươi ngập nước rồi sạ ngay; nếu đã lỡ vùi thì phải lùi ngày sạ thêm tối thiểu 7 ngày kèm tháo xả nước độc. *Lời nông dân:* *"Sát ngày sạ không kịp ủ thì kéo gom rơm lên bờ ủ đống, đừng vùi rơm tươi dưới nước rồi sạ liền kẻo lúa con bị đen rễ chết cây."*
   - **Không làm lần này:** Nếu rơm rạ đã được cuốn sạch ngay lúc thu hoạch vụ trước.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Rơm mục mềm dễ đứt, bùn hết mùi trứng thối (H₂S), mặt nước không đóng váng dầu đỏ/đen.
   - *Vệ tinh:* Điểm nhiệt FIRMS không báo cháy đồng; `field_water == false` trong 5–7 ngày sau trục ủ rơm (cho thấy đã tháo ráo tạo hiếu khí).
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (10/11/2025, Cục Trồng trọt và BVTV – mục 1.4a rút nước 10–15 ngày trước làm đất; mục 3 không đốt rơm, không vùi rơm ngập nước, sau ĐX vùi gốc rạ giữ khô `>= 2 tuần`); Sổ tay theo QĐ 145 (`ST145` IV.2); ĐH Cần Thơ (giảm ~15% năng suất nếu vùi rơm tươi ngập nước).


#### Việc 1.3: Làm đất, san phẳng mặt ruộng & Rửa mặn / Rửa phèn, bón vôi (`truoc_vu`)
1. **Tên việc & Mã giai đoạn:** San phẳng mặt ruộng & Rửa mặn / Rửa phèn, bón vôi cải tạo — `truoc_vu`
2. **Thời điểm chuẩn:**
   - **T−15 đến T−1**: Rửa mặn/rửa phèn (ngâm 1–3 ngày rồi xả bỏ, lặp lại 1–3 lần nếu cần), bón vôi + lân lót (nếu đất phèn), san phẳng mặt ruộng sao cho chênh lệch cao–thấp không quá **5 cm**.
   - *Điều chỉnh theo vụ:* Vùng ven biển như Trà Cú chuẩn bị vụ Hè Thu phải bám sát `rain_onset` (mưa đầu mùa) hoặc nước ngọt thủy lợi để rửa muối tích tụ sau mùa khô; vụ Đông Xuân chú ý rửa phèn nhẹ đầu vụ khi nước lũ rút.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Mặt ruộng phẳng (`<= 5 cm`) giúp quản lý nước ướt–khô xen kẽ (AWD), ém cỏ và lên mạ đều; rửa mặn/phèn đưa `pH >= 5,5` và độ mặn nước ruộng `< 1,0–1,5‰` an toàn cho mạ non.
   - *Nếu làm đất gồ ghề (`> 5 cm`):* Chỗ trũng úng chết mầm, ốc ăn; chỗ gò khô nứt xì phèn, cỏ mọc rậm, không thể áp dụng AWD.
   - *Nếu bỏ qua rửa mặn/phèn trước sạ:* Độc chất Al³⁺, Fe²⁺ hoặc muối Na⁺, Cl⁻ làm cháy chóp rễ, chết mạ hàng loạt ngay tuần đầu.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `salinity_forecast_max`, `rain_onset`, `rain_onset_15d_prob`, `soil_moisture_anomaly`, nền đất (phèn, pH, sét).
   - *(b) Chỉ số điều kiện kèm theo:* `rain_10d`, `field_water`, `water_deficit_7d`, `neighbor_flooded_pct`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ mặn nước kênh và nước mặt ruộng (phần ngàn), pH nước/đất ruộng (bút đo hoặc giấy quỳ), độ chênh cao mặt ruộng (cm), cao trình mực nước kênh tiêu.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Chuẩn bị xuống giống; kích hoạt rửa mặn khi đất/nước ruộng có tồn dư mặn `>= 1,0–1,5‰` sau mùa khô hoặc kích hoạt rửa phèn + bón vôi theo **`pH_KCl`**: `pH_KCl < 4,0` bón **400–500 kg CaO/ha**; `pH_KCl 4,0–5,0` bón **200–300 kg CaO/ha** (`QĐ 4043` 1.5b; `ST145` II.5b). *(Trường `ph` trong hệ thống phải ghi rõ là **`pH_KCl`**).*
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bước rửa mặn nếu vùng ngọt hoàn toàn và nước ruộng `< 1,0‰`. **Bỏ qua bón vôi nếu `pH_KCl > 5,0`** (`QĐ 4043` 1.5b; `ST145` II.5b).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM mở cống lấy nước kênh** vào rửa đất khi `salinity_forecast_max >= 1,0‰` (hoặc nước đo trực tiếp tại cống `>= 1,0–1,5‰`). **HOÃN tháo xả nước rửa mặn/phèn** khi triều cường ngoài kênh cao hơn mặt ruộng khiến nước chua/mặn không thoát đi được. **HOÃN xuống giống** ở vùng nhờ nước trời nếu chưa có `rain_onset` và chưa rửa được mặn.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Rửa mặn khi có nước ngọt/mưa đầu mùa):** *Kỹ thuật:* Đo nước kênh `< 1,0‰`, bơm nước ngọt vào ngập xấp mặt ruộng, ngâm **1–2 ngày** cho muối hòa tan rồi mở bọng tháo cạn triệt để ra kênh tiêu (lặp lại 1–2 lần nếu mặn đất còn cao), sau đó bón hữu cơ/vôi hoặc thạch cao nông nghiệp (nếu mặn-kiềm) và trục trang phẳng mặt ruộng (`<= 5 cm`). *Lời nông dân:* *"Đợi mưa lớn đầu mùa hoặc thử nước ngoài kênh ngọt dưới 1 phần ngàn thì bơm vô ngâm 1–2 ngày rồi tháo cạn xả bỏ nước mặn; làm 1–2 lượt rồi trang ruộng thật phẳng mới sạ."*
   - **Phương án 2 (`chuan_bi` – Rửa phèn đất chua `pH_KCl <= 5,0`):** *Kỹ thuật:* Cày bừa trục bùn với nước ngọt ngâm **2–3 ngày** rồi xả bỏ nước chua (lặp 2–3 lần nếu đủ nước); bón vôi theo `pH_KCl`: **200–300 kg CaO/ha** khi `pH_KCl 4,0–5,0` hoặc **400–500 kg CaO/ha** khi `pH_KCl < 4,0` (`QĐ 4043` 1.5b) kết hợp bón lót Super Lân. *Lời nông dân:* *"Đất phèn (`pH_KCl <= 5,0`) thì ém nước ngọt ngâm 2–3 ngày rồi xả bỏ nước chua, rải vôi đúng mức theo độ chua (20–30 kg hoặc 40–50 kg vôi/công 1.000 m² tùy pH_KCl) với phân lân lót trước khi sạ."*
   - **Phương án 3 (`khan` – Ngoài cống vẫn mặn `>= 1,0–1,5‰`):** *Kỹ thuật:* Đóng kín bọng/cống ngăn mặn tuyệt đối, chờ `rain_onset` hoặc thông báo xả ngọt từ hệ thống thủy lợi. *Lời nông dân:* *"Ngoài cống còn mặn từ 1 phần ngàn trở lên thì đóng chặt cống lại, tuyệt đối không lấy vô rửa đất kẻo ruộng thêm mặn."*
   - **Không làm lần này:** Nếu ruộng phù sa ngọt ổn định (`pH_KCl > 5,0`), nước ruộng ngọt `< 1,0‰` và mặt ruộng đã phẳng từ vụ trước.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Nước ruộng trong (không váng phèn đỏ), đo đất/nước mặt ruộng `pH_KCl > 5,0` và độ mặn `< 1,0‰`, mặt bùn phẳng không lồi lõm quá 5 cm.
   - *Vệ tinh:* `season_events` ghi nhận nhịp `water_up` rồi `water_down` (hoặc `flooded` rồi rút mặt) trong giai đoạn chuẩn bị đất trước khi xuất hiện `green_up`.
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.1, 1.5b: san phẳng mặt ruộng `<= 5 cm`, quy tắc bón vôi theo `pH_KCl`); **Sổ tay QĐ 145** (`ST145` II.5b); **FAO-29 Bảng 4** & **Chi cục Trồng trọt & BVTV Cần Thơ 2026** (ngưỡng mặn tưới lúa).

#### Việc 1.4: Chọn giống xác nhận, ngâm ủ giống & Chốt ngày xuống giống né mặn – né rầy (`truoc_vu`)
1. **Tên việc & Mã giai đoạn:** Chọn giống xác nhận, xử lý giống & Chốt ngày xuống giống — `truoc_vu`
2. **Thời điểm chuẩn:**
   - **T−5 đến T−2**: Chốt giống và ngày sạ theo lịch thời vụ của địa phương; phơi giống **2–3 giờ**, thử nảy mầm trước, sau đó **ngâm hạt 24–48 giờ** (thay nước sau **12 giờ**) và **ủ 12–24 giờ** đến khi nứt nanh mầm dài **0,5–1,0 mm** (`ST145` II.2d; `QĐ 4043` 1.2).
   - *Điều chỉnh theo vụ:* Vùng ven biển (Trà Cú) vụ Đông Xuân muộn hoặc Hè Thu sớm ưu tiên giống **ngắn ngày né mặn** (như OM5451, gieo sớm theo lịch) hoặc chọn các giống **chịu mặn 2–4‰** theo danh sách Viện Lúa ĐBSCL khuyến cáo (OM2517, OM8959, OM11735, OM9582, OM9577, OM429, OM380 — `VOV 2026`), và tính ngược ngày làm đòng – trổ bông tránh đỉnh `salinity_forecast_max`. Vụ Đông Xuân lạnh cần ủ giữ ấm lâu hơn vụ Hè Thu.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Thực hiện "1 Phải" (dùng giống xác nhận sạch bệnh, tỷ lệ nảy mầm **`>= 80%`** theo `QCVN 01-54:2011` dẫn ở `TB 196 Hà Tĩnh 2025` [hiệu lực QCVN chưa kiểm]; mức `>= 85%` là `[mốc nhóm]`), xuống giống đồng loạt tập trung trên cả cánh đồng (mỗi tiểu vùng `<= 7 ngày` – `VL-TĐ26`) để né rầy và tránh hạn mặn/bão vào lúc trổ.
   - *Nếu dùng giống tự để lâu đời:* Lẫn lúa cỏ/lúa 2 tầng, dễ nhiễm đạo ôn, năng suất và giá bán thấp.
   - *Nếu ngâm ủ xong gặp mưa bão hoặc trễ lịch sạ:* Mầm quá dài dễ gãy khi sạ máy/drone, hạt bị thối ngộp nếu buộc phải giữ trong bao quá lâu.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `salinity_forecast_max`, `rain_onset` / `rain_onset_lag_days` / `rain_onset_15d_prob`, lịch thời vụ & bẫy đèn né rầy tỉnh/huyện.
   - *(b) Chỉ số điều kiện kèm theo:* Dự báo mưa 3–5 ngày tới (`PRECTOTCORR`), `T2M_MIN` (rét đầu vụ ĐX), `neighbor_flooded_pct`, `consecutive_rice_seasons`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Tỷ lệ nảy mầm thử nghiệm lô giống, mật độ rầy vào bẫy đèn địa phương, lịch vận hành cống thủy lợi.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Khớp khung lịch xuống giống tập trung né rầy AND `fallow_days >= 21` AND dự báo nguồn nước đủ ngọt qua giai đoạn trổ bông (`salinity_forecast_max` ở thời điểm 55–75 ngày sau sạ `< 1,5‰`).
   - *Điều kiện BỎ QUA (Skip):* Không được bỏ qua việc chọn giống xác nhận ("1 Phải" bắt buộc).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **HOÃN ngâm ủ giống** nếu: (1) dự báo có mưa bão lớn đúng ngày dự kiến sạ; (2) địa phương đang có đỉnh rầy nâu vào bẫy đèn (chờ qua cao điểm theo thông báo Chi cục BVTV); (3) vùng nhờ nước trời mà chưa có `rain_onset` và `rain_onset_15d_prob` còn thấp (`< 50%` `[chưa xác minh]`) trong khi kênh ngoài mặn `>= 1,5‰`; (4) `neighbor_flooded_pct > 70%` `[chưa xác minh]` khiến ruộng không rút nước sạ được. **CẤM ngâm ủ giống bằng nước mặn `> 2,0‰`** (tốt nhất `< 1,0‰`).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Đủ điều kiện chuẩn):** *Kỹ thuật:* Chọn giống xác nhận (OM5451, Đài Thơm 8, OM18 hoặc ST24/25 tùy vùng; vùng mặn ưu tiên nhóm giống chịu mặn 2–4‰ theo Viện Lúa: OM2517, OM8959, OM11735, OM9582, OM9577, OM429, OM380), kiểm tra dự báo thời tiết 3–5 ngày tới thuận lợi mới bắt đầu ngâm 24–48 giờ (thay nước sau 12 giờ), ủ 12–24 giờ (`ST145` II.2d) bằng nước ngọt `< 1,0‰`. *Lời nông dân:* *"Mua giống xác nhận đúng chuẩn, coi lịch xuống giống của xã và thời tiết 3–5 ngày tới êm trời không mưa bão rồi mới đổ giống ra ngâm 24–48 giờ (thay nước sau 12 giờ), ủ 12–24 giờ bằng nước ngọt."*
   - **Phương án 2 (`chuan_bi` / `khan` – Vùng ven biển có nguy cơ mặn cuối Đông Xuân hoặc đầu Hè Thu):** *Kỹ thuật:* Ưu tiên giống ngắn ngày gieo sớm né mặn (như OM5451) hoặc dùng giống chịu mặn 2–4‰ của Viện Lúa (`VOV 2026`), hoặc dời lịch chờ `rain_onset` chắc chắn; nếu dự báo `salinity_forecast_max >= 2,0‰` trùng giai đoạn làm đòng–trổ bông mà không có trữ ngọt, chuyển sang vụ màu ngắn ngày hoặc chờ mùa mưa. *Lời nông dân:* *"Vùng ven biển gần cống nên chọn giống ngắn ngày sạ sớm để né mặn (hoặc chọn giống chịu mặn Viện Lúa khuyến cáo); nếu dự báo mặn cao từ 2 phần ngàn trở lên ngay lúc lúa trổ thì đừng ráng sạ, nên đợi mưa đầu mùa hoặc đổi sang trồng màu ngắn ngày."*
   - **Không làm lần này (Hoãn ngâm giống):** Khi còn chưa đủ 14 ngày giữ khô sau ĐX (`QĐ 4043`; 2–3 tuần cách ly theo tỉnh Vĩnh Long), rầy đang vào đèn cao, hoặc sắp có bão/mưa to ngay ngày dự kiến sạ.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Giống đạt chuẩn bao bì xác nhận, nứt nanh đều, không chua mùi; cả cánh đồng xung quanh xuống giống đồng bộ.
   - *Vệ tinh:* `neighbor_flooded_pct` giảm xuống mức bình thường để thoát nước sạ; `rain_onset` đã xác lập (nếu vùng nước trời).
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.2: giống xác nhận, mật độ gieo 70–80 kg/ha trước 2028 và `<= 70 kg/ha` từ 2028); **Sổ tay QĐ 145** (`ST145` II.2d: ngâm 24–48 giờ, ủ 12–24 giờ, mầm 0,5–1,0 mm); `TB 196 Hà Tĩnh 2025` / `QCVN 01-54:2011` (`>= 80%`); Sở NN&MT Vĩnh Long (`VL-TĐ26`); Viện Lúa ĐBSCL (`VOV 2026` – danh sách 7 giống OM chịu mặn 2–4‰).

---

### Giai đoạn 2: Nảy mầm / Mạ (`nay_mam`: 0 – 9 NSG | `gdd` 0–169 `[chưa xác minh]`)

#### Việc 2.1: Rút nước mặt trước sạ & Gieo sạ giảm lượng giống (`nay_mam`)
1. **Tên việc & Mã giai đoạn:** Rút nước mặt & Gieo sạ thưa đúng mật độ — `nay_mam`
2. **Thời điểm chuẩn:**
   - **Rút nước mặt:** Trước khi gieo sạ **6–12 giờ** (tháo từ chiều/đêm hôm trước, sáng hôm sau sạ).
   - **Gieo sạ:** Ngày **0 NSG** (`T0`, `gdd = 0`).
   - *Điều chỉnh theo vụ:* Vụ Hè Thu và Thu Đông mưa giông nhiều nên phải đánh rãnh thoát nước mặt (rãnh xương cá cách nhau 4–6 m) sâu và thông suốt ra cống hơn vụ Đông Xuân.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Giảm lượng giống xuống **70–80 kg/ha** (và **`<= 70 kg/ha` từ 2028** theo `QĐ 4043` mục 1.2) bằng sạ hàng/sạ cụm/máy bay; hạt nằm trên bùn ẩm đủ oxy lên mầm đều, cây lúa khỏe cứng gốc và ít sâu bệnh.
   - *Nếu sạ dày (`> 120–150 kg/ha`):* Tán rậm thiếu nắng, bùng phát đạo ôn, khô vằn, rầy nâu, đổ ngã, tốn phân thuốc.
   - *Nếu không rút nước mặt trước sạ (đọng vũng sâu):* Hạt thối mầm do thiếu oxy, trôi dồn về chỗ trũng, ốc bươu vàng tập trung cắn phá.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `T0` (ngày giống nứt nanh), `field_water`, dự báo mưa `PRECTOTCORR` trong 48 giờ tới, `WS2M` (gió nếu sạ drone).
   - *(b) Chỉ số điều kiện kèm theo:* `salinity_forecast_max`, `T2M_MIN` (rét đầu vụ ĐX).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ nhão bùn mặt, các vũng đọng nước cục bộ, mật độ ốc bươu vàng trên mặt ruộng.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Đã rút nước mặt 6–12 giờ (mặt ruộng ráo ẩm không đọng vũng sâu) AND không có mưa to trong 6–12 giờ sau sạ AND gió êm (`WS2M < 3–4 m/s` `[chưa xác minh]` nếu sạ máy bay).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bước bơm rút bổ sung nếu mặt ruộng đã ráo bùn ẩm tự nhiên (`field_water == false` nhưng đất vẫn đủ ẩm).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **HOÃN sạ vài giờ đến 1 ngày** (trải mỏng hạt giống chỗ mát để hãm mầm) khi đang có mưa to hoặc dông gió mạnh ngay giờ sạ. **CẤM sạ** khi ruộng đang ngập nước sâu `> 2–3 cm` `[chưa xác minh]` toàn mặt ruộng (trừ quy trình sạ ngầm chuyên biệt).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Chuẩn 1P5G / Đề án 1 triệu ha):** *Kỹ thuật:* Tháo nước từ tối hôm trước, đánh rãnh thoát nước, tiến hành sạ hàng/sạ cụm hoặc máy bay lượng giống **70–100 kg/ha** (7–10 kg/công 1.000 m²). *Lời nông dân:* *"Tháo cạn nước mặt từ chiều hôm trước, đánh đường rãnh thoát nước rồi sáng ra sạ thưa chừng 7–10 kg giống cho một công 1.000 m²; sạ thưa lúa mập cây và ít sâu bệnh hơn hẳn."*
   - **Phương án 2 (`chuan_bi` – Khi dự báo có mưa rào sau sạ):** *Kỹ thuật:* Đánh rãnh xương cá dày hơn (3–4 m/rãnh) và mở sẵn bọng thoát nước mặt ngay sau sạ. *Lời nông dân:* *"Thấy trời chuyển mây sắp mưa thì đánh thêm đường nước thoát và mở sẵn cống tháo mặt để mưa xuống nước rút liền, không dồn trôi hột giống."*
   - **Không làm lần này (Hoãn sạ):** Khi đang mưa giông lớn hoặc ruộng còn ngập sâu chưa rút kịp.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Hạt giống bám đều trên mặt bùn ẩm, không bị nước ngập lênh láng, không trôi tụ thành đám.
   - *Vệ tinh:* `season_events` ghi nhận `water_down` / trạng thái không ngập tại `T0`, tiếp nối bằng `green_up` sau khoảng 10–14 ngày.
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.1, 1.2, 1.3b: rút nước mặt 6–12 giờ trước sạ, lượng giống 70–80 kg/ha trước 2028 và `<= 70 kg/ha` từ 2028); Sổ tay QĐ 145; Quy trình "1 Phải 5 Giảm".

#### Việc 2.2: Quản lý nước giai đoạn mạ, chống ngập úng & ngăn mặn sớm (`nay_mam`)
1. **Tên việc & Mã giai đoạn:** Giữ ẩm / Nhử nước nông & Bảo vệ mạ khỏi ngập úng hoặc nhiễm mặn — `nay_mam`
2. **Thời điểm chuẩn:**
   - **1–7 NSG:** Giữ đất ẩm (không rút cạn khô nứt, không ngập sâu) để rễ mạ cắm chặt xuống bùn và hạn chế cỏ/ốc.
   - **7–10 NSG:** Khi mạ đạt 2–3 lá thật, chuẩn bị thúc đợt 1 thì nhử nước ngọt nông **2–3 cm** `[chưa xác minh mức cm cụ thể từng giống]`.
   - *Điều chỉnh theo vụ:* Vụ Hè Thu/Thu Đông mưa lớn cần túc trực tháo úng nhanh; vụ Đông Xuân muộn/Hè Thu sớm vùng ven biển Trà Cú phải đóng kín cống nếu `salinity_forecast_max >= 1,0–1,5‰`.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Giúp rễ mạ ăn sâu bám chặt đất (tránh nổi mạ, đổ ngã về sau), đồng thời ngăn mặn/xì phèn gây cháy mạ.
   - *Nếu cho ngập sâu sớm (`1–5 NSG`):* Mạ thiếu oxy thối rễ, nhổ rễ trôi nổi, ốc bươu vàng cắn mất cây.
   - *Nếu để ruộng khô nứt trên đất phèn/mặn:* Mao dẫn kéo phèn/muối lên mặt làm cháy chóp lá; mạ là giai đoạn rất mẫn cảm mặn (ngưỡng an toàn `< 1,0‰`, giới hạn `< 2,0‰`, vượt `3–4‰` cháy chóp lá và chết hàng loạt).
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `field_water`, `water_deficit_7d`, `PRECTOTCORR` (mưa lớn gây ngập), `salinity_forecast_max`.
   - *(b) Chỉ số điều kiện kèm theo:* `soil_moisture_anomaly`, `neighbor_flooded_pct`, `T2M_MAX`, `T2M_MIN` (rét `< 15–18 °C` ở ĐX giữ nước nông giữ ấm gốc mạ).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Mực nước mặt ruộng thực tế (cm), độ mặn nước kênh & nước ruộng (phần ngàn), pH nước ruộng, độ nứt mặt đất.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt bơm tiêu:* Mưa lớn gây ngập lút ngọn mạ (`1–6 NSG`) AND `neighbor_flooded_pct` chưa tràn ngập toàn bộ đê bao.
   - *Điều kiện kích hoạt nhử nước ngọt:* Lúa đạt 7–10 NSG AND mặt ruộng se khô (`field_water == false` hoặc `water_deficit_7d >= 15–20 mm` `[chưa xác minh]`) AND độ mặn nước kênh `< 1,0‰` (tối đa `< 1,5‰`).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua bơm nước nếu `field_water == true` hoặc đất bùn còn đủ ẩm bão hòa (`1–6 NSG` không cần ngập).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM lấy nước kênh** vào ruộng mạ khi `salinity_forecast_max >= 1,5–2,0‰` (hoặc đo thực tế `>= 1,5‰`; tốt nhất `< 1,0‰`). **CẤM rút khô kiệt** trên đất phèn nặng/mặn ở 1–7 NSG. **CẤM bơm ngập sâu `> 3–5 cm`** ở 1–6 NSG.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`khan` – Mưa ngập lút mạ 1–7 NSG):** *Kỹ thuật:* Mở bọng/bơm rút cạn nước qua rãnh thoát để lộ ngọn mạ, tránh ngập ngộp quá 24–48 giờ `[chưa xác minh]`. *Lời nông dân:* *"Mưa lớn làm ngập lút mạ non thì bơm tháo nước ra liền theo rãnh cho mạ thở, để ngập lâu là thối mộng và ốc ăn hết."*
   - **Phương án 2 (`chuan_bi` – Ruộng khô mặt lúc 7–10 NSG, nước ngọt sẵn):** *Kỹ thuật:* Đo nước kênh `< 1,0‰`, nhử nước ngọt nông **2–3 cm** để chuẩn bị rải phân đợt 1 và ém cỏ. *Lời nông dân:* *"Lúa được 7–10 ngày, thử nước ngoài rạch ngọt dưới 1 phần ngàn thì cho vô xăm xắp chừng 2–3 phân để giữ ẩm và chuẩn bị rải phân đợt đầu."*
   - **Phương án 3 (`khan` – Ruộng thiếu ẩm nhưng kênh ngoài mặn `>= 1,5‰`):** *Kỹ thuật:* Đóng kín bọng ngăn mặn tuyệt đối; chỉ dùng nước ngọt dự trữ trong ao/kênh nội đồng (`< 1,0‰`) tưới giữ ẩm vừa đủ mặt bùn nếu có. *Lời nông dân:* *"Đất khô mà nước ngoài sông mặn từ 1,5 phần ngàn trở lên thì tuyệt đối KHÔNG bơm vô ruộng, mạ non gặp mặn là cháy lá chết hàng loạt."*
   - **Không làm lần này:** Khi 1–6 NSG đất bùn còn ẩm đều, không đọng vũng sâu và không bị mặn/phèn.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mạ 2–3 lá đứng xanh, rễ trắng bám sâu xuống bùn, chóp lá không cháy vàng, mực nước xăm xắp đều ở 7–10 NSG.
   - *Vệ tinh:* `field_water == false` (tránh ngập sâu) trong tuần đầu, chuyển sang trạng thái có nước nông (`water_up`) quanh 7–10 NSG.
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.4b: 1–7 NSS giữ đủ ẩm, không rút khô nứt hay ngập sâu); **FAO-29 Bảng 4** (`ECw = 2,0 dS/m ≈ 1,3 g/L` ngưỡng không giảm năng suất, `≈ 3,1–3,8‰` quanh mức mất 50% năng suất) `[mốc mạ < 1,5–2,0‰ theo giai đoạn do nhóm đặt]`; IRRI (ngưỡng rét mạ `< 15–18 °C` `[chưa xác minh]`).


#### Việc 2.3: Quản lý cỏ dại đầu vụ & Ốc bươu vàng (`nay_mam`)
1. **Tên việc & Mã giai đoạn:** Phòng trừ cỏ dại đầu vụ & Ốc bươu vàng — `nay_mam`
2. **Thời điểm chuẩn:**
   - **Ốc bươu vàng:** Theo dõi liên tục **0–9 NSG** (đặc biệt sau mưa hoặc khi có rãnh nước).
   - **Cỏ dại:** Tiền nảy mầm **1–3 NSG** trên mặt bùn ẩm, hoặc hậu nảy mầm sớm **7–12 NSG** (lúc cỏ 1–3 lá).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Ngăn ốc cắn mất mật độ và ngăn cỏ cạnh tranh dinh dưỡng ngay giai đoạn lúa mới mọc.
   - *Nếu xử lý quá trễ (`cỏ > 4–5 lá` hoặc ốc ăn trống từng chòm):* Khó diệt, tốn công sạ dặm và chi phí xử lý cao.
   - *Nếu phun xử lý cỏ khi trời sắp mưa to hoặc gió lớn:* Thuốc dồn xuống vũng trũng làm chết mạ hoặc mất tác dụng.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `field_water`, `PRECTOTCORR` (mưa tạo đường cho ốc bò hoặc làm trôi thuốc), `WS2M` (gió lúc phun).
   - *(b) Chỉ số điều kiện kèm theo:* `T2M_MAX` (nắng gắt buổi trưa dễ táp lá mạ), bản tin BVTV tỉnh.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Mật độ ốc bươu vàng (con/m²), mật độ và số lá cỏ dại (vệ tinh không phân biệt được cỏ non với mạ non ở 0–10 NSG).
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Quan sát thực địa có ốc bươu vàng hoặc cỏ dại mật độ cao vượt ngưỡng gây hại.
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua can thiệp hóa học nếu mặt ruộng phẳng, điều tiết nước 7–10 NSG ém cỏ hiệu quả và mật độ ốc thấp (chỉ bắt thủ công).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **HOÃN phun xử lý cỏ** khi dự báo mưa trong 4–6 giờ tới (`PRECTOTCORR` cao), hoặc gió mạnh (`WS2M > 3–4 m/s` `[chưa xác minh]`), hoặc ruộng đang ngập vũng sâu, hoặc mạ đang suy yếu vì ngộ độc phèn/mặn/hữu cơ.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Biện pháp cơ giới & thủy nông ưu tiên):** *Kỹ thuật:* Lắp lưới chắn tại bọng lấy nước không cho ốc lọt vào; cắm cọc dọc rãnh để gom trứng ốc và bắt ốc thủ công sáng sớm/chiều mát; nhử nước 2–3 cm ở 7–10 NSG để ém cỏ. *Lời nông dân:* *"Đặt lưới chắn ở cống nước, sáng sớm đi lượm ốc với ổ trứng màu hồng dọc đường rãnh, rồi ém nước xăm xắp lúc 7–10 ngày để kìm cỏ mọc."*
   - **Phương án 2 (`chuan_bi` – Khi cỏ/ốc quá dày vượt tầm kiểm soát thủ công):** *Kỹ thuật:* Liên hệ cán bộ BVTV địa phương để được hướng dẫn xử lý đúng nguyên tắc "4 đúng" vào chiều mát lặng gió, kết hợp tháo/nhử nước đúng quy trình an toàn cho mạ. *Lời nông dân:* *"Nếu cỏ hoặc ốc quá dày bắt không xuể thì hỏi cán bộ BVTV xã cách xử lý an toàn cho lúa non, chọn chiều mát êm trời không mưa hãy làm."*
   - **Không làm lần này:** Nếu ruộng sạch cỏ, ốc dưới 1 con/m² `[chưa xác minh]` hoặc trời đang mưa gió.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mạ mọc đều không khuyết chòm do ốc, mặt ruộng sạch cỏ lồng vực/đuôi phụng.
   - *Vệ tinh:* Không kiểm trực tiếp được cỏ non hay ốc từ vệ tinh; kiểm gián tiếp qua độ đồng đều tăng trưởng `ndvi` giai đoạn 15–25 NSG.
8. **Nguồn trích dẫn uy tín:** Cục BVTV & Quy trình "1 Phải 5 Giảm" / IPM (ưu tiên bắt ốc thủ công, lưới chắn, điều tiết nước ém cỏ, nguyên tắc 4 đúng, tuyệt đối không kê đơn thuốc hóa học tự phát).

#### Việc 2.4: Dặm tỉa định mật độ & Bón thúc đợt 1 (`nay_mam`)
1. **Tên việc & Mã giai đoạn:** Dặm tỉa định mật độ & Bón thúc đợt 1 (nhử / bén rễ hồi xanh) — `nay_mam` (nối đầu `de_nhanh`)
2. **Thời điểm chuẩn:**
   - **Bón thúc đợt 1:** **7–10 NSS** (bón **40% N** theo `QĐ 4043` mục 1.5c; `gdd` ~120–170 `[chưa xác minh]`).
   - **Dặm tỉa:** **10–15 NSG** (vừa dặm xong kết hợp giữ nước ổn định).
   - *Điều chỉnh theo vụ:* Vụ Đông Xuân đầu vụ lạnh (`T2M_MIN` thấp) mạ chậm ra lá hơn nên có thể dặm muộn hơn 2–3 ngày (12–16 NSG); nếu đã bón lót đủ Lân lúc làm đất thì đợt 1 tập trung lượng Đạm nhẹ cân đối.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Kích thích ra rễ trắng mới, giúp mạ hồi xanh nhanh và đẻ nhánh sớm tạo chồi hữu hiệu; dặm chỗ trống giúp tán đều.
   - *Nếu bón thúc 1 quá sớm (`< 5–6 NSG`):* Rễ mạ chưa hấp thu được, phân trôi thất thoát và kích thích cỏ dại phát triển.
   - *Nếu bón trễ (`> 12–14 NSG`) hoặc thiếu Lân trên đất phèn:* Mạ còi cọc, đẻ nhánh muộn, giảm số bông hữu hiệu.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* NSG (`7–10`), `gdd`, `field_water`, `salinity_forecast_max`.
   - *(b) Chỉ số điều kiện kèm theo:* `PRECTOTCORR` (tránh mưa bão tràn bờ), `T2M_MIN`, nền đất (phèn/phù sa).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Tình trạng bộ rễ (rễ trắng mới hay rễ đen thối do ngộ độc hữu cơ/phèn), độ mặn nước ruộng (phần ngàn), mật độ mạ thực tế và khoảng trống (cm²), màu lá theo bảng so màu lá (LCC).
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Lúa đạt 7–10 NSG (2–3 lá) AND cây đã nhú rễ trắng mới AND mực nước mặt ruộng nông 2–3 cm, độ mặn `< 1,5‰` (tốt nhất `< 1,0‰`).
   - *Điều kiện BỎ QUA (Skip):* Bỏ qua dặm tỉa nếu mật độ lúa đều, không có khoảng trống `>= 20×20 cm` `[chưa xác minh]`. Giảm hoặc bỏ Lân đợt 1 nếu đã bón lót đủ Lân trước sạ.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM bón phân đạm (Urê)** khi: (1) rễ lúa đang **thối đen do ngộ độc hữu cơ** hoặc **xì phèn nặng (`pH < 4,5`)** (rễ hư không hút được, bón đạm làm nặng ngộ độc thêm); (2) nước ruộng nhiễm mặn `>= 2,0‰`; (3) ruộng ngập sâu hoặc sắp có mưa bão lớn tràn bờ gây thất thoát phân.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Lúa khỏe, nước ngọt):** *Kỹ thuật:* Giữ mực nước nông 2–3 cm, bón thúc đợt 1 (Lân + Đạm cân đối theo 1P5G, giảm 20–30% đạm so với tập quán cũ); tỉa dặm chỗ thưa ở 10–15 NSG. *Lời nông dân:* *"Lúa 7–10 ngày nhổ lên thấy ra rễ trắng, giữ nước xăm xắp 2–3 phân rồi rải phân đợt 1 (Lân và ít Đạm); chỗ nào trống chòm thì dặm cho đều."*
   - **Phương án 2 (`khan` – Phát hiện rễ đen ngộ độc hữu cơ hoặc xì phèn):** *Kỹ thuật:* **Hoãn bón đạm**, tháo xả nước cũ chứa độc chất và cấp nước ngọt mới (`< 1,0‰`), có thể bổ sung vôi/Super Lân giải độc theo khuyến cáo địa phương; đợi khi rễ trắng ra lại mới bón thúc nhẹ. *Lời nông dân:* *"Nhổ lúa lên thấy rễ đen thối, đất hôi hoặc xì phèn thì NGƯNG rải Urê liền, phải tháo thay nước ngọt mới, rải thêm ít lân/vôi cho ra rễ trắng lại rồi mới bón."*
   - **Không làm lần này (Hoãn bón):** Nếu trời sắp mưa lớn tràn bờ hoặc nước ngoài kênh/ruộng đang nhiễm mặn `>= 2,0‰`.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Sau bón 3–5 ngày lá xanh sáng khỏe, rễ trắng phát triển mạnh, chồi nhánh đầu tiên bắt đầu nhú.
   - *Vệ tinh:* `ndvi` bắt đầu tăng tốc (`green_up`) trong 7–10 ngày sau bón (khoảng 14–20 NSG).
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.5b–c: bón thúc đợt 1 ở **7–10 NSS** với 40% N, HT/TĐ giảm đạm 15–20% so với ĐX); Quy trình "1 Phải 5 Giảm" & Sổ tay QĐ 145.

---

### Giai đoạn 3: Đẻ nhánh (`de_nhanh`: 10 – 39 NSG | `gdd` 170–679 `[chưa xác minh]`)

#### Việc 3.1: Bón thúc đợt 2 (Đẻ nhánh rộ) theo bảng so màu lá (`de_nhanh`)
1. **Tên việc & Mã giai đoạn:** Bón thúc đợt 2 (nuôi chồi hữu hiệu) — `de_nhanh`
2. **Thời điểm chuẩn:**
   - Nhóm giống ngắn ngày (OM5451, Đài Thơm 8, OM18): **18–22 NSS** (bón **40% N + 40% K₂O** theo `QĐ 4043` mục 1.5c; `gdd` ~300–390 `[chưa xác minh]`).
   - Nhóm giống 102–110 ngày (ST24, ST25): **22–25 NSG**.
   - *Điều chỉnh theo vụ:* Vụ Đông Xuân đêm se lạnh sương mù dễ phát sinh đạo ôn lá cần kiểm tra vết bệnh trước khi bón; vụ Hè Thu nắng ấm tích lũy `gdd` nhanh chú ý không bón trễ sau 25 NSG.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Nuôi tối đa chồi hữu hiệu (chồi cho bông) đạt mật độ bông/m² mục tiêu mà không làm tán lúa quá rậm.
   - *Nếu bón quá muộn (`> 25–28 NSG` với giống ngắn ngày) hoặc bón dư đạm:* Sinh nhiều chồi vô hiệu, lá xanh đen mềm yếu rủ xuống, bùng phát **đạo ôn lá, khô vằn, bạc lá, rầy nâu** và dễ đổ ngã.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* NSG (`18–25`), `gdd`, `ndvi` (so với `normal`), `disease_risk` (`dao_on`, `bac_la`).
   - *(b) Chỉ số điều kiện kèm theo:* `RH2M`, `T2M`, `T2M_MIN`, `PRECTOTCORR`, `field_water`, `salinity_forecast_max`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Màu lá theo bảng so màu lá (LCC), vết bệnh đạo ôn lá (`đốm mắt én`), mật độ rầy nâu, mực nước ruộng (cm).
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Lúa đạt 18–25 NSG (tùy giống) AND không có bệnh đạo ôn lá/bạc lá đang lan AND nước ruộng nông 2–4 cm, độ mặn `< 2,0–3,0‰` (tốt nhất `< 2,0‰`).
   - *Điều kiện BỎ QUA / CẮT GIẢM (Skip / Reduce):* **Giảm hoặc bỏ qua lượng đạm** nếu lá lúa đo theo bảng LCC đang ở mức xanh đậm (`>= mức 4`) hoặc `ndvi` cao hơn `normal` bất thường (dư đạm).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM / HOÃN bón đạm** khi: (1) trên ruộng đang có vết **đạo ôn lá** hoặc **bạc lá**; (2) thời tiết âm u ẩm cao nhiều ngày (`RH2M > 90%`, `T2M 20–28 °C`, sương mù đêm nhiều — rất thuận lợi đạo ôn); (3) ruộng ngập sâu hoặc sắp mưa bão tràn bờ; (4) độ mặn nước ruộng `> 3,0–4,0‰` vượt ngưỡng chịu của lúa đẻ nhánh.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Lúa khỏe, màu lá bình thường):** *Kỹ thuật:* Giữ nước nông 2–4 cm, bón thúc đợt 2 cân đối (Đạm + Kali nhẹ theo 1P5G/LCC); chuẩn bị rút nước AWD sau bón 5–7 ngày. *Lời nông dân:* *"Lúa 18–22 ngày (giống ST thì 22–25 ngày), soi màu lá vừa xanh sáng và không thấy đốm bệnh đạo ôn thì rải phân thúc đợt 2 để nuôi nhánh khỏe."*
   - **Phương án 2 (`khan` – Lá xanh đậm hoặc có nguy cơ/chớm đạo ôn lá):** *Kỹ thuật:* **Ngưng bón phân đạm ngay**, chỉ giữ nước ổn định 3–5 cm; nếu cần cứng cây chỉ bón bổ sung Kali nhẹ theo khuyến cáo, ưu tiên kiểm soát bệnh trước. *Lời nông dân:* *"Thấy lá lúa đã xanh đen hoặc trời âm u sương nhiều có chấm đạo ôn thì NGƯNG phân đạm lại ngay, rải thêm đạm vô là sụp lá vì bệnh."*
   - **Không làm lần này:** Nếu ruộng đang bệnh đạo ôn/bạc lá, ngập sâu hoặc sắp mưa lớn.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Chồi đẻ khỏe mập, màu lá xanh vàng sáng (mức 3–3,5 LCC), lá đứng đón nắng, không có đốm mắt én.
   - *Vệ tinh:* `ndvi` tăng đều đạt vùng xanh khỏe quanh 30–40 NSG mà không suy giảm cục bộ.
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.5b–c: thúc đợt 2 lúc **18–22 NSS** với 40% N + 40% K₂O, kết hợp bảng so màu lá); Sổ tay QĐ 145 & Cục BVTV (ngưng đạm khi có nguy cơ đạo ôn).

#### Việc 3.2: Điều tiết nước Tưới ướt – khô xen kẽ (AWD) & Rút nước phơi ruộng giữa vụ (`de_nhanh`)
1. **Tên việc & Mã giai đoạn:** Rút nước phơi ruộng giữa vụ (AWD đợt 1 & đợt 2) — `de_nhanh`
2. **Thời điểm chuẩn:**
   - **Theo quy trình `QĐ 4043` mục 1.4b:** Rút nước **`>= 2 lần`**, mỗi lần tốt nhất sau bón thúc **5–7 ngày**, giữ khô **`>= 3 ngày liền`** đến khi mặt ruộng nứt chân chim nhẹ hoặc mực nước ống đo **`−10 đến −15 cm`**, sau đó cho nước lại **`<= 5 cm`**; vùng trũng hoặc mùa mưa rút tối thiểu **1 lần trong 28–50 NSS** *(theo `ST145`: khoảng **12–22** và **28–40 NSS**)*.
   - *Điều chỉnh theo vụ:* Vụ Hè Thu/Thu Đông mưa dầm khó rút cạn hoàn toàn thì mở bọng tháo cạn nước mặt theo con nước ròng; vụ Đông Xuân vùng ven biển (Trà Cú) **bắt buộc kiểm tra `salinity_forecast_max` 7–14 ngày tới** trước khi rút cạn.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Cắt giảm mạnh khí thải metan (CH₄), giúp rễ ăn sâu, hạn chế chồi vô hiệu cuối đẻ nhánh, cứng cây chống đổ ngã, tiết kiệm khoảng **15–30%** nước bơm (`BRKB AWD`, dẫn IRRI; chưa có số đo ĐBSCL `[chưa xác minh]`).
   - *Nếu rút khô quá sâu (`< −15 đến −20 cm`, nứt toác rộng):* Đứt rễ, sốc hạn giảm số hạt/bông; trên đất phèn/mặn gây xì phèn hoặc mao dẫn muối mặn dâng lên vùng rễ.
   - *Nếu để ngập sâu liên tục không rút:* Rễ ăn nông, thân mềm dễ đổ ngã, phát thải CH₄ cao.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* NSG (`25–39`), `field_water`, `water_deficit_7d`, `salinity_forecast_max`.
   - *(b) Chỉ số điều kiện kèm theo:* `rain_10d`, `soil_moisture_anomaly`, `neighbor_flooded_pct`, nền đất (phèn/mặn/sét).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Mực nước trong ống nhựa AWD (`+5 cm` đến `−15 cm`), độ rộng vết nứt chân chim, độ mặn và pH đất/nước ruộng, mực nước kênh ngoài.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt rút nước:* Lúa ở cửa sổ 25–39 NSG (đã qua thúc đợt 2 ít nhất 5 ngày) AND `salinity_forecast_max` trong 7–14 ngày tới an toàn (`< 1,5‰`, không làm mất nguồn nước ngọt bơm lại lúc làm đòng).
   - *Điều kiện BỎ QUA bơm nước lại (tiếp tục để khô AWD):* Khi mực nước trong ống AWD vẫn cao hơn `−15 cm` hoặc đất mới se mặt chưa đủ 3 ngày khô.
   - *Điều kiện HOÃN / CẤM RÚT NƯỚC KHÔ (Defer / Block):* **CẤM rút cạn phơi ruộng** nếu: (1) `salinity_forecast_max >= 2,0‰` trong 7–14 ngày tới khiến lúc làm đòng không có nước ngọt bơm lại (lúc này phải tranh thủ bơm trữ nước ngọt 3–5 cm và đóng cống); (2) ruộng đang **xì phèn nặng (`pH < 4,5`)** hoặc đất đang **nhiễm mặn**; (3) ruộng đang bùng phát **đạo ôn lá** (thiếu nước làm bệnh đạo ôn nặng hơn); (4) `neighbor_flooded_pct > 70%` `[chưa xác minh]` và mực nước kênh ngoài cao hơn ruộng không thoát tự nhiên được.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Đủ điều kiện AWD chuẩn):** *Kỹ thuật:* Mở bọng rút cạn nước mặt hoặc ngưng bơm cho khô tự nhiên, giữ khô mặt ruộng tối thiểu **3 ngày** tới khi ống AWD tụt xuống **−10 đến −15 cm** (đất nứt chân chim nhẹ) rồi bơm nước ngọt vào nông 3–5 cm chuẩn bị đón đòng. *Lời nông dân:* *"Sau bón đợt 2 chừng 5–7 ngày, tháo cạn nước phơi ruộng ít nhất 3 ngày tới khi đất se mặt nứt chân chim nhẹ (nước trong ống đo tụt xuống 15 phân) rồi mới bơm vô lại 3–5 phân. Làm vậy rễ ăn sâu, cứng cây, bớt chồi lép và đỡ tốn tiền bơm."*
   - **Phương án 2 (`khan` – Ven biển sắp có mặn `>= 2,0‰` trong 1–2 tuần tới):** *Kỹ thuật:* **Hủy bỏ rút khô AWD**, khẩn trương bơm trữ nước ngọt (`< 1,0–1,5‰`) đạt **3–5 cm** trong ruộng và đóng kín bọng giữ ẩm qua giai đoạn làm đòng. *Lời nông dân:* *"Nghe báo ngoài sông sắp có mặn trong 1–2 tuần tới thì ĐỪNG phơi ruộng; tranh thủ nước còn ngọt bơm giữ sẵn 3–5 phân nước trong ruộng rồi đóng chặt cống lại."*
   - **Phương án 3 (`theo_doi` – Mưa nhiều không khô nổi):** *Kỹ thuật:* Mở bọng tháo bớt nước mặt theo con nước ròng, tránh ngập sâu quá 5 cm. *Lời nông dân:* *"Trời mưa dầm không phơi khô được thì cứ rút bớt nước mặt theo nước ròng, giữ nước đừng sâu quá 5 phân."*
   - **Không làm lần này:** Nếu ruộng đang có đạo ôn lá, xì phèn, hoặc sắp đón đợt mặn.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mặt ruộng se ráo, nứt chân chim nhỏ (`< 0,5 cm` `[chưa xác minh]`), mực nước ống AWD từ `−10` đến `−15 cm`, cây lúa lá đứng cứng, chồi vô hiệu héo bớt.
   - *Vệ tinh:* `season_events` ghi nhận `water_down` (`field_water == false`) kéo dài `>= 3 ngày` trong giai đoạn 25–40 NSG, sau đó ghi nhận `water_up` trở lại trước `lam_dong` (nếu `ndvi` chưa vượt ngưỡng giao tán `0.7` `[chưa xác minh]`).
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.4b: rút `>= 2 lần` [vùng trũng/mùa mưa `>= 1 lần` trong 28–50 NSS], khô `>= 3 ngày`, ống `−10 đến −15 cm` hoặc nứt chân chim nhẹ, cho nước lại `<= 5 cm`); **Sổ tay QĐ 145** (`ST145`: 12–22, 28–40 NSS); **BRKB AWD** (tiết kiệm 15–30% nước); **FAO-29 / Chi cục Cần Thơ 2026** (lưu ý mặn khi rút nước).

#### Việc 3.3: Giám sát sâu bệnh & ngộ độc giai đoạn đẻ nhánh (`de_nhanh`)
1. **Tên việc & Mã giai đoạn:** Giám sát & Phòng trừ tổng hợp (IPM) đạo ôn lá, sâu cuốn lá, rầy nâu, ngộ độc phèn/hữu cơ — `de_nhanh`
2. **Thời điểm chuẩn:**
   - Liên tục từ **15–39 NSG**.
   - *Điều chỉnh theo vụ:* Vụ Đông Xuân đêm se lạnh sương mù (`T2M_MIN` thấp, `RH2M > 90%`) rất dễ nổ **đạo ôn lá**; vụ Hè Thu/Thu Đông mưa giông nhiều dễ có **sâu cuốn lá, bạc lá, ngộ độc hữu cơ**.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Chặn mầm bệnh lây lên lá đòng/cổ bông và bảo vệ quần thể thiên địch (nhện, bọ rùa, ong ký sinh) trong 40 ngày đầu (IPM / 1P5G).
   - *Nếu phun thuốc trừ sâu phổ rộng sớm (`< 40 NSG`) khi sâu ăn lá còn dưới ngưỡng:* Giết sạch thiên địch → gây **bùng phát rầy nâu ("tái bộc phát dịch rầy")** ở cuối vụ.
   - *Nếu để đạo ôn lá lan rộng mà vẫn bón đạm/để khô ruộng:* Ruộng bị "cháy lụi" mất diện tích lá, bào tử lưu tồn truyền thẳng sang **đạo ôn cổ bông**.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `disease_risk` (`dao_on`, `bac_la`, `kho_van`), `days_in_condition` (`T2M`, `T2M_MIN`, `T2M_MAX`, `RH2M`, `PRECTOTCORR`, `WS2M`), bản tin BVTV tỉnh.
   - *(b) Chỉ số điều kiện kèm theo:* `ndvi` (dư đạm quá xanh hoặc sụt bất thường), `field_water`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Tỷ lệ % lá bị đạo ôn, mật độ rầy nâu (con/tép) và tuổi rầy, mật độ sâu cuốn lá (con/m²), hiện diện thiên địch, màu rễ/mùi bùn (ngộ độc hữu cơ/phèn).
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `days_in_condition >= 3 ngày` `[chưa xác minh]` thỏa điều kiện thời tiết bệnh OR bản tin BVTV tỉnh cảnh báo OR thăm đồng thấy vết bệnh/rầy tăng nhanh.
   - *Điều kiện BỎ QUA phun thuốc (Skip):* **KHÔNG phun thuốc trừ sâu ăn lá trong 40 NSG đầu** khi sâu cuốn lá chưa vượt ngưỡng gây hại kinh tế (lúa đẻ nhánh tự ra lá mới bù rất tốt theo quy trình 1P5G/IPM).
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM bón đạm hoặc phun phân bón lá giàu đạm** khi có dấu hiệu đạo ôn lá hoặc bạc lá. **HOÃN rút cạn nước** nếu ruộng đang bị đạo ôn lá nặng hoặc xì phèn (giữ nước 3–5 cm ổn định tiểu khí hậu; riêng ngộ độc hữu cơ thì phải tháo xả thay nước ngọt). **HOÃN phun xử lý** khi đang mưa hoặc gió mạnh (`WS2M` cao).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` / `khan` – Nguy cơ hoặc chớm Đạo ôn lá):** *Kỹ thuật:* Ngưng hoàn toàn phân đạm, giữ mực nước mặt ổn định 3–5 cm (không để ruộng khô), thăm đồng kiểm tra vết mắt én trên lá non; nếu bệnh lan nhanh, liên hệ ngay cán bộ BVTV địa phương để được hướng dẫn xử lý đúng cách. *Lời nông dân:* *"Trời sương mù âm u dễ nổ đạo ôn hoặc thấy đốm mắt én trên lá thì ngưng phân đạm liền, giữ nước ruộng chừng 3–5 phân và báo cán bộ BVTV xã tới coi hướng dẫn xử lý sớm."*
   - **Phương án 2 (`theo_doi` – Sâu cuốn lá đầu vụ `< 40 NSG`):** *Kỹ thuật:* Không tự ý phun thuốc trừ sâu phổ rộng; thăm đồng đánh giá mật độ và số lượng thiên địch, chỉ tham vấn BVTV nếu mật độ quá cao gây trắng toàn bộ ruộng. *Lời nông dân:* *"Lúa dưới 40 ngày bị sâu cuốn lá lai rai thì khoan xịt thuốc trừ sâu, cây tự ra lá mới bù được; xịt sớm chết hết thiên địch thì cuối vụ rầy nâu bùng dữ lắm."*
   - **Phương án 3 (`chuan_bi` / `khan` – Rầy nâu mật độ cao):** *Kỹ thuật:* Không bón thừa đạm, nâng nhẹ mực nước ngọt (nếu có) để lộ phần thân trên và hạn chế rầy đẻ trứng dưới gốc; liên hệ cán bộ BVTV địa phương kiểm tra tuổi rầy để có biện pháp phù hợp. *Lời nông dân:* *"Vạch gốc thấy rầy nâu nhiều thì ngưng đạm, dâng nhẹ nước lên chút rồi hỏi cán bộ BVTV xã coi tuổi rầy mà xử lý cho trúng."*
   - **Không làm lần này:** Nếu ruộng khỏe sạch bệnh, thiên địch dồi dào, sâu hại dưới ngưỡng.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Vết bệnh đạo ôn chuyển nâu khô viền, không xuất hiện chấm kim mới trên lá đọt; mật độ rầy giảm; thiên địch còn nhiều.
   - *Vệ tinh:* `ndvi` ổn định hoặc phục hồi sau 7–14 ngày; không có mảng tụt `ndvi` cục bộ bất thường.
8. **Nguồn trích dẫn uy tín:** Cục BVTV & Quy trình "1 Phải 5 Giảm" / IPM (không phun thuốc trừ sâu ăn lá trong 40 ngày đầu, bảo vệ thiên địch, ngưng đạm và giữ nước khi có đạo ôn); thông số nhiệt–ẩm bệnh đạo ôn (20–28 °C, `RH > 90%`, sương mù) và rầy nâu (25–30 °C, ẩm cao) từ Cục BVTV & IRRI.


---

### Giai đoạn 4: Làm đòng (`lam_dong`: 40 – 59 NSG | `gdd` 680–1.019 `[chưa xác minh]`)

#### Việc 4.1: Bón phân đón đòng theo tuổi sinh lý & tim đèn (`lam_dong`)
1. **Tên việc & Mã giai đoạn:** Bón phân đón đòng (nuôi bông, tăng số hạt/bông) — `lam_dong`
2. **Thời điểm chuẩn:**
   - Công thức chuẩn CLRRI: **`Thời gian sinh trưởng (TGST) − 50 ngày`**, kết hợp kiểm tra **đòng non ("tim đèn") dài 1–3 mm** và màu lá ngả vàng chanh.
   - Nhóm giống ngắn ngày theo `QĐ 4043` mục 1.5c (như OM5451, Đài Thơm 8): **38–42 NSS** (bón **20% N + 60% K₂O**; `gdd` ~650–760 `[chưa xác minh]`).
   - Nhóm 95–100 ngày (OM18): **45–50 NSG**.
   - Nhóm 103–110 ngày (ST24, ST25): **53–60 NSG**.
   - *Điều chỉnh theo vụ:* Vụ Hè Thu nắng nóng `gdd` tăng nhanh (`progress_lag_days > 0`) thì tim đèn nhú sớm hơn 2–4 ngày; vụ Đông Xuân lạnh kéo dài (`progress_lag_days < 0`) thì lùi ngày tương ứng. **Luôn lấy tim đèn 1–3 mm làm chuẩn**, không rải cứng theo lịch.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Quyết định số gié cấp 1, cấp 2 và số hoa trên bông.
   - *Nếu bón quá sớm (chưa phân hóa đòng, lá còn xanh đậm):* Sinh thêm chồi vô hiệu, kéo dài lóng gốc, dễ đổ ngã và nổ đạo ôn cổ bông/bạc lá.
   - *Nếu bón quá trễ (đòng `> 10 mm`):* Không tăng được số hạt/bông, dễ kéo dài thời gian trổ không đồng loạt và tăng tỷ lệ hạt lép/lửng.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* NSG quanh `TGST − 50`, `gdd`, `stage_by_heat`, `progress_lag_days`, `ndvi` (đạt đỉnh tán hoặc hụt nhẹ do rút nước giữa vụ).
   - *(b) Chỉ số điều kiện kèm theo:* `field_water`, `salinity_forecast_max`, `disease_risk` (`dao_on`, `bac_la`, `kho_van`), `PRECTOTCORR`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Xé thân cái kiểm tra **chiều dài đòng non (1–3 mm)**, màu lá bằng bảng so màu lá (LCC đạt vàng chanh mức 3–3,5), độ mặn nước ruộng (phần ngàn), vết bệnh đạo ôn/bạc lá.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Xé thân cái thấy đòng 1–3 mm AND ruộng đã bơm nước ngọt lại `3–5 cm` (`< 1,0–1,5‰`) sau đợt rút khô AWD AND lá ngả vàng chanh nhẹ, không có bệnh đạo ôn/bạc lá đang phát triển.
   - *Điều kiện BỎ QUA / GIẢM ĐẠM (Skip / Reduce):* **Cắt giảm hoặc bỏ hẳn phân đạm** (chỉ bón Kali) nếu lá lúa vẫn xanh đen (`LCC >= 4`) hoặc `ndvi` cao bất thường so với `normal`.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM bón đón đòng có đạm** khi: (1) đang có bệnh **đạo ôn lá hoặc bạc lá** trên ruộng; (2) ruộng khô nứt do chưa có nước ngọt bơm lại (`field_water == false` kèm `salinity_forecast_max >= 2,0‰`); (3) sắp có mưa giông lớn tràn bờ gây trôi phân.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Đúng tim đèn, lá vàng chanh, nước ngọt sẵn):** *Kỹ thuật:* Bơm nước ngọt 3–5 cm, bón đón đòng cân đối Đạm + Kali theo 1P5G (tăng tỷ lệ Kali để cứng cây, chắc hạt). *Lời nông dân:* *"Xé thân lúa thấy tim đèn 1–3 ly, lá hơi ngả vàng chanh và ruộng đã vô lại 3–5 phân nước ngọt thì rải phân đón đòng (ít đạm, đủ kali) để bông to nhiều hạt."*
   - **Phương án 2 (`khan` – Lá quá xanh hoặc có bệnh/nước mặn):** *Kỹ thuật:* **Cắt bỏ hoàn toàn Urê**, chỉ bón bổ sung Kali đơn (nếu đủ nước ngọt) hoặc ngưng bón phân để xử lý dứt điểm bệnh đạo ôn/bạc lá trước; giữ mực nước ngọt 3–5 cm. *Lời nông dân:* *"Lá còn xanh đậm hoặc đang có đốm bệnh đạo ôn, cháy bìa lá thì tuyệt đối bỏ Urê ra; nước ngoài sông mặn chưa bơm vô được cũng khoan rải phân kẻo cháy rễ."*
   - **Không làm lần này:** Khi chưa thấy tim đèn, hoặc ruộng còn khô trắng chưa bơm nước ngọt vào được, hoặc sắp mưa bão lớn.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Sau bón 5–7 ngày lá chuyển xanh sáng khỏe, lá đứng gọn, đòng phát triển mập đều không bị vết bệnh mới.
   - *Vệ tinh:* `ndvi` giữ ổn định vùng tán kín (`>= 0.70–0.85` `[chưa xác minh]`) mà không bị sụt đột ngột.
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.5b–c: đón đòng **38–42 NSS** với 20% N + 60% K₂O, bảng so màu lá); Viện Lúa ĐBSCL (CLRRI – công thức `TGST − 50 ngày` + tim đèn 1–3 mm).

#### Việc 4.2: Giữ nước liên tục nuôi đòng & Bảo vệ trước xâm nhập mặn (`lam_dong`)
1. **Tên việc & Mã giai đoạn:** Giữ nước ngọt liên tục & Chống hạn mặn giai đoạn làm đòng — `lam_dong`
2. **Thời điểm chuẩn:**
   - Từ lúc kết thúc rút khô giữa vụ đến suốt giai đoạn làm đòng (đặc biệt **~10 ngày cuối trước trổ**, tức khoảng **45–59 NSG** với giống 90–100 ngày; **55–68 NSG** với ST24/ST25).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Lúa bước vào giai đoạn mẫn cảm nhất với **thiếu nước và mặn** (phân chia giảm nhiễm tạo hạt phấn). Giữ nước ngọt 3–5 cm đảm bảo thụ phấn tối đa.
   - *Nếu thiếu nước hoặc nhiễm mặn `>= 1,5–2,0‰` lúc này:* Thoái hóa gié, lép trắng đầu bông ("bông cờ trắng"), giảm 30–70% năng suất hoặc mất trắng.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `water_deficit_7d`, `salinity_forecast_max`, `rain_10d`.
   - *(b) Chỉ số điều kiện kèm theo:* `soil_moisture_anomaly`, `field_water` (lưu ý: từ `ndvi >= 0.7` trở đi vệ tinh quang học khó thấy mặt nước dưới tán, độ tin cậy `field_water` giảm xuống `thap`), `neighbor_flooded_pct`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* **Mực nước mặt ruộng thực tế (cm)** hoặc ống đo AWD (bắt buộc vì tán đã che), **độ mặn ngoài cống & trong ruộng (phần ngàn)** bằng khúc xạ kế/bút đo, lịch triều cường và thông báo đóng/mở cống thủy lợi.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt bơm nước ngọt:* Nước mặt ruộng cạn (`< 2–3 cm`) OR `water_deficit_7d >= 20 mm` `[chưa xác minh]` AND độ mặn nước nguồn ngoài kênh `< 1,0–1,5‰` (tuyệt đối `< 2,0‰`).
   - *Điều kiện BỎ QUA bơm (Skip):* Mực nước trong ruộng đang ổn định 3–5 cm OR `rain_10d` đủ bù ẩm (`water_deficit_7d < 10 mm` `[chưa xác minh]`).
   - *Điều kiện CẤM LẤY NƯỚC (Block):* **CẤM TUYỆT ĐỐI mở cống bơm nước** khi độ mặn ngoài kênh **`>= 1,0‰`** lúc làm đòng–trổ (theo **Chi cục Trồng trọt & BVTV Cần Thơ 2026**: lúc trổ chỉ dùng nước `< 1‰`) — thà giữ ẩm bùn bằng nước ngọt sẵn có còn hơn đưa nước mặn vào làm thối đòng. **CẤM rút nước AWD** trong 10 ngày trước trổ (`QĐ 4043` 1.4b / `ST145`).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` / `khan` – Ngoài kênh còn ngọt `< 1,0‰`, dự báo sắp thiếu/mặn):** *Kỹ thuật:* Khẩn trương bơm cấp nước ngọt **3–5 cm, tối đa 5 cm** (`QĐ 4043` mục 1.4b; `ST145`: mực ngập tối đa 5 cm), gia cố bờ vùng chống rò rỉ và đóng kín bọng giữ nước. *Lời nông dân:* *"Lúa đang ôm đòng rất sợ khát với sợ mặn. Đo ngoài sông còn ngọt dưới 1 phần ngàn thì tranh thủ bơm vô 3–5 phân nước (không quá 5 phân) rồi đắp kỹ bờ, đóng chặt cống giữ nước qua kỳ trổ."*
   - **Phương án 2 (`khan` – Nước ngoài kênh đã `>= 1,0‰` lúc làm đòng–trổ):** *Kỹ thuật:* **Đóng chặt cống tuyệt đối không lấy nước**, tận dụng mương trữ nội đồng (nếu còn ngọt) bơm chuyền giữ ẩm mặt bùn; liên hệ thủy lợi xã lịch xả ngọt cục bộ. *Lời nông dân:* *"Nước ngoài sông đã lên từ 1 phần ngàn trở lên lúc lúa ôm đòng/trổ thì KHÓA CHẶT CỐNG, không bơm dù ruộng đang khô; chỉ châm tạm nước ao trữ ngọt (nếu có) đủ ẩm bùn."*
   - **Không làm lần này:** Nếu ruộng đang ngập 3–5 cm ổn định và trời có mưa đều.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Nước mặt ruộng giữ liên tục 3–5 cm (tối đa 5 cm), độ mặn nước ruộng `< 1,0‰`, bẹ lá ôm đòng căng tròn khỏe.
   - *Vệ tinh:* Do tán lá dày (`ndvi >= 0.7`), vệ tinh quang học không xác định tin cậy được mực nước dưới tán (`field_water` chuyển `null`, `confidence == "thap"`) → **bắt buộc xác minh tại ruộng**.
8. **Nguồn trích dẫn uy tín:** **QĐ 4043/QĐ-TTTV-TTBVTV** (mục 1.4b: cho nước lại không quá 5 cm; bảo vệ nước quanh trổ) & **Sổ tay QĐ 145**; **Chi cục Trồng trọt & BVTV Cần Thơ 2026** (lúc trổ chỉ dùng nước `< 1‰`); **FAO-29 Bảng 4**; `water.py` trong repo (`canopy_ndvi = 0.7`).

#### Việc 4.3: Giám sát & Phòng ngừa khô vằn, bạc lá, đạo ôn lá cuối làm đòng (`lam_dong`)
1. **Tên việc & Mã giai đoạn:** Phòng ngừa bệnh hại tán lá đòng (khô vằn, cháy bìa lá, đạo ôn lá) — `lam_dong`
2. **Thời điểm chuẩn:**
   - Suốt **40–59 NSG** (khi tán lúa giao khép kín, độ ẩm tiểu khí hậu dưới gốc rất cao).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Bảo vệ nguyên vẹn **3 lá đòng trên cùng** (lá đòng là nguồn quang hợp lớn nhất nuôi hạt `[tỷ lệ % cụ thể chưa mở được bản gốc]`).
   - *Nếu để khô vằn ăn lên bẹ lá đòng hoặc cháy bìa lá sớm:* Hạt lửng lép hàng loạt, đổ ngã trước khi thu hoạch.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `disease_risk` (`kho_van`, `bac_la`, `dao_on`), `T2M` (`28–32 °C` cho khô vằn; `25–30 °C` cho bạc lá), `RH2M` (`> 85–90%`), `WS2M` + `PRECTOTCORR` (gió mưa giông làm rách lá → bạc lá).
   - *(b) Chỉ số điều kiện kèm theo:* `days_in_condition`, `ndvi` (tán quá rậm vượt `normal` do thừa đạm), bản tin BVTV tỉnh.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Vết loang vằn da hổ trên bẹ (khô vằn), viền vàng gợn sóng từ mép lá có giọt dịch vi khuẩn (bạc lá), đốm mắt én cổ lá, mật độ rầy nâu.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* `disease_risk` đạt mức `chuan_bi` hoặc `khan` OR sau các đợt mưa giông gió mạnh (`PRECTOTCORR` & `WS2M` cao) OR thăm đồng thấy bệnh xuất hiện.
   - *Điều kiện BỎ QUA (Skip):* Không phun phòng ngừa định kỳ theo lịch khi thời tiết nắng ráo thoáng, tán lúa cân đối và ruộng không có vết bệnh.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM rải thêm đạm hoặc phun phân bón lá có đạm/kích thích sinh trưởng** khi thấy chớm **bạc lá, khô vằn hoặc đạo ôn**; tránh để tán quá rậm.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Nguy cơ cao sau mưa giông / ẩm nóng):** *Kỹ thuật:* Giữ mực nước ruộng ổn định 3–5 cm, ngưng mọi nguồn phân đạm và phân bón lá giàu đạm; tách nhẹ lối đi/rẽ hàng (nếu tiện) để thoáng gốc; liên hệ cán bộ BVTV địa phương thăm đồng đánh giá. *Lời nông dân:* *"Sau trận mưa giông gió mạnh hoặc trời nóng ẩm kéo dài, lúa rất dễ bị cháy bìa lá với đốm vằn. Ngưng liền phân bón lá và Urê, đi vạch gốc kiểm tra rồi báo cán bộ BVTV xã hướng dẫn giữ bộ lá đòng."*
   - **Phương án 2 (`khan` – Phát hiện bệnh đang lan lên bẹ trên):** *Kỹ thuật:* Liên hệ ngay cán bộ BVTV địa phương để xác định đúng tác nhân (nấm khô vằn/đạo ôn hay vi khuẩn bạc lá — xử lý sai tác nhân sẽ làm bệnh nặng hơn) và thực hiện theo hướng dẫn chuyên môn vào chiều mát. *Lời nông dân:* *"Thấy vết bệnh ăn lên gần lá đòng thì gọi ngay cán bộ BVTV xã tới coi phân biệt đúng bệnh nấm hay vi khuẩn để xử lý cho trúng, đừng tự ý xịt lẫn lộn."*
   - **Không làm lần này:** Nếu ruộng sạch bệnh, lá đòng đứng xanh sáng, trời nắng ráo thông thoáng.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Ba lá trên cùng nguyên vẹn xanh sáng; vết khô vằn/cháy bìa lá khô lại, không lan lên lá đòng.
   - *Vệ tinh:* `ndvi` duy trì vùng cao ổn định, không xuất hiện điểm sụt giảm sớm trước `chin`.
8. **Nguồn trích dẫn uy tín:** Cục BVTV & IRRI (khô vằn: 28–32 °C, ẩm cao; bạc lá vi khuẩn: 25–30 °C, mưa gió làm xây xát lá; nguyên tắc IPM không lạm dụng đạm và bảo vệ 3 lá trên cùng).

---

### Giai đoạn 5: Trổ bông – Phơi màu (`tro_bong`: 60 – 74 NSG | `gdd` 1.020–1.274 `[chưa xác minh]`)

#### Việc 5.1: Bảo vệ trổ – phơi màu trước sốc nhiệt, mặn, mưa bão (`tro_bong`)
1. **Tên việc & Mã giai đoạn:** Bảo vệ thụ phấn – phơi màu (chống nóng `>= 35 °C`, lạnh `< 18–20 °C`, mặn và khô hạn) — `tro_bong`
2. **Thời điểm chuẩn:**
   - **60–74 NSG** (khoảng 7–10 ngày trổ rộ và phơi màu thụ phấn; kéo dài muộn hơn 5–10 ngày với nhóm ST24/ST25).
   - *Điều chỉnh theo vụ:* Vụ Hè Thu sớm/Đông Xuân muộn (tháng 3–4 dương lịch) dễ đụng nắng nóng `T2M_MAX >= 35 °C` kèm xâm nhập mặn đỉnh điểm; vụ Đông Xuân sớm (tháng 12–1) có thể gặp gió bấc lạnh `< 18–20 °C` lúc trổ; vụ Thu Đông dễ gặp mưa bão làm đổ ngã và rửa trôi hạt phấn (cao điểm thụ phấn 9:00–11:30 sáng `[chưa xác minh khung giờ chi tiết ĐBSCL]`).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Đảm bảo hạt phấn sống khỏe, tung phấn và thụ tinh trọn vẹn trong cửa sổ nhạy cảm nhất cả vụ.
   - *Nếu nhiệt độ `>= 33,7 °C` (`Jagadish et al. 2007 [tóm tắt]`) hoặc nắng nóng `> 35 °C` (`QĐ 18/2021`) khi phơi màu, kèm thiếu nước hoặc mặn `>= 1,0‰` (`Chi cục TT&BVTV TP Cần Thơ 2026`):* Hạt phấn giảm sức sống/bất dục, bông lúa lép trắng, giảm mạnh năng suất.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `heat_days_35c` (`T2M_MAX >= 35 °C`), `RH2M` (`>= 85%` tăng bất dục hạt phấn khi trời nóng), `T2M_MIN` (`< 18–20 °C`), `salinity_forecast_max`, `water_deficit_7d`.
   - *(b) Chỉ số điều kiện kèm theo:* `PRECTOTCORR`, `WS2M` (gió mạnh làm rách cờ lá, va đập gié bông), `field_water` (tin cậy thấp dưới tán dày).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Mực nước thực tế dưới gốc (3–5 cm, tối đa 5 cm), độ mặn nước ruộng và kênh ngoài (`< 1,0‰`), tỷ lệ % ruộng đã trổ bông.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt biện pháp hạ nhiệt/cấp nước:* Dự báo có chuỗi ngày `T2M_MAX >= 35 °C` (đặc biệt kèm `RH2M >= 85%`) hoặc `T2M_MIN < 18–20 °C` trùng kỳ trổ AND mực nước ruộng `< 3 cm` AND nước nguồn `< 1,0‰`.
   - *Điều kiện BỎ QUA (Skip):* Không bơm thêm nước nếu ruộng đã có sẵn 3–5 cm nước ngọt và thời tiết mát mẻ (25–32 °C).
   - *Điều kiện CẤM LÀM (Block):* **CẤM tháo cạn nước** trong suốt kỳ trổ – phơi màu (`QĐ 4043/QĐ-BNNMT` mục 1.4b). **CẤM phun bất kỳ chế phẩm/nước nào vào buổi sáng (8:00–12:00)** khi lúa đang mở vỏ trấu phơi màu vì sẽ làm thối/rửa hạt phấn gây lép. **CẤM bơm nước mặn `>= 1,0‰`**.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`khan` – Nắng nóng `>= 35 °C`, tăng cấp khi `RH2M >= 85%`, hoặc gió lạnh `< 18–20 °C` lúc trổ):** *Kỹ thuật:* Giữ mực nước ngọt **3–5 cm (tối đa 5 cm theo `QĐ 4043` 1.4b & `ST145`)** `[chưa xác minh hiệu quả hạ nhiệt cụ thể từng giống]` liên tục để làm mát tiểu khí hậu vùng tán (khi trời nóng) hoặc giữ ấm gốc (khi trời rét); tuyệt đối không can thiệp cơ giới hay phun xịt vào buổi sáng lúc lúa đang phơi màu. *Lời nông dân:* *"Lúa đang trổ mà nắng gắt từ 35 độ trở lên (nhất là lúc trời oi ẩm, hay khi lạnh dưới 18–20 độ) sẽ làm giảm thụ phấn gây lép bông. Giữ đều 3–5 phân nước ngọt trên ruộng (tối đa 5 phân) và tuyệt đối không lội ruộng hay phun xịt buổi sáng lúc bông đang phơi màu."*
   - **Phương án 2 (`khan` – Mưa bão + gió mạnh `WS2M` cao lúc trổ):** *Kỹ thuật:* Khơi thông đường thoát nước mặt chống ngập úng cổ bông nhưng giữ tối thiểu 2–3 cm ẩm mặt; tạm ngưng mọi hoạt động phun xịt. *Lời nông dân:* *"Gặp bão mưa dầm lúc lúa trổ thì mở bọng hạ bớt nước ngập cao kẻo úng ngã, nhưng đừng rút khô kiệt; đợi tạnh ráo hẳn mới ra kiểm tra đồng."*
   - **Không làm lần này:** Nếu ruộng đã giữ 3–5 cm nước ngọt, thời tiết ôn hòa 25–32 °C.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Bông lúa trổ thoát hết cổ bông, hạt phấn tung đều (có nhiều bao phấn vàng bám ngoài vỏ trấu), sau thụ phấn 5–7 ngày bông bắt đầu ngậm sữa và hơi cúi đầu.
   - *Vệ tinh:* `ndvi` đạt cực đại cả vụ (`~0.75–0.85+` `[chưa xác minh]`) rồi chững lại chuẩn bị chuyển pha chín.
8. **Nguồn trích dẫn uy tín:** `Jagadish et al. (2007 [tóm tắt]` – bất dục phấn ở `>= 33,7 °C <= 1 giờ` lúc phơi màu); `Weerakoon et al. (2008 [tóm tắt]` – ẩm cao `RH >= 85%` khi trời nóng làm tăng bất dục phấn); `QĐ 18/2021/QĐ-TTg Điều 5, 47` (nắng nóng `> 35 °C`; mốc `Satake & Yoshida 1978` chưa đọc bản gốc); IRRI (ngưỡng rét `< 18–20 °C` `[chưa xác minh nguồn gốc]`); `QĐ 4043/QĐ-BNNMT` mục 1.4b (giữ nước `3–5 cm`, tối đa `5 cm`); `Chi cục TT&BVTV TP Cần Thơ (2026 [toàn văn]` – nước tưới `< 1‰` giai đoạn làm đòng–trổ).

#### Việc 5.2: Bảo vệ cổ bông trước đạo ôn cổ bông, lem lép hạt & rầy nâu (`tro_bong`)
1. **Tên việc & Mã giai đoạn:** Bảo vệ cổ bông & Hạt non (đạo ôn cổ bông, lem lép hạt, rầy nâu) — `tro_bong`
2. **Thời điểm chuẩn:**
   - Cửa sổ then chốt: **Trước trổ đều 5–7 ngày** (lúc lúa bắt đầu trổ lác đác 5%) đến **sau trổ hoàn toàn 5–7 ngày** (60–74 NSG).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Ngăn nấm đạo ôn thắt nghẽn cổ bông (gây bạc bông/gãy cổ bông) và ngăn tổ hợp nấm/vi khuẩn gây lem lép hạt, đồng thời chặn rầy nâu lứa cuối gây "cháy rầy".
   - *Nếu phát hiện muộn khi cổ bông đã thối đen hoặc rầy đã cháy chòm:* Hạt không vô gạo được, thiệt hại không thể cứu vãn.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `disease_risk` (`dao_on`, lem lép hạt), `RH2M` (`> 85–90%`), `T2M` (`20–28 °C` cho đạo ôn; `25–30 °C` cho rầy nâu), `T2M_MIN`, `PRECTOTCORR`, `days_in_condition`.
   - *(b) Chỉ số điều kiện kèm theo:* `WS2M` (gió đưa bào tử/rầy di trú và gây cọ xát tạo vết thương cho lem lép), bản tin BVTV tỉnh (lịch rầy vào bẫy đèn).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Tỷ lệ % trổ bông thực tế (trổ lác đác hay trổ đều), vết đạo ôn trên lá đòng/lá dưới, mật độ rầy nâu (ngưỡng sau trổ Cục BVTV tham chiếu: `>= 2.000 con/m²` `[chưa xác minh ngưỡng cụ thể theo tuổi rầy & giống kháng]`).
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt kiểm tra/phòng ngừa:* `disease_risk` đạt mức `chuan_bi` hoặc `khan` trong cửa sổ trước/sau trổ (`RH2M > 85–90%`, sương mù, mưa phùn, hoặc trước đó ruộng từng có đạo ôn lá) OR bản tin BVTV tỉnh báo rầy nâu rộ.
   - *Điều kiện BỎ QUA (Skip):* Thời tiết nắng ráo thoáng, `RH2M < 80%`, ruộng sạch hoàn toàn vết đạo ôn lá trước đó và rầy dưới ngưỡng → chỉ thăm đồng theo dõi, không can thiệp tràn lan.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM phun xử lý vào buổi sáng (khi lúa đang phơi màu tung phấn)** — nếu bắt buộc phải can thiệp theo hướng dẫn BVTV, chỉ làm **buổi chiều mát sau 15:00** khi vỏ trấu đã khép. **CẤM bón đạm hoặc phân bón lá giàu đạm** giai đoạn trổ. **HOÃN phun** khi trời đang mưa hoặc gió lớn.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` / `khan` – Thời tiết ẩm mù `RH2M > 90%`, từng có đạo ôn lá hoặc mưa nhiều lúc trổ):** *Kỹ thuật:* Giữ mực nước ổn định 3–5 cm, tuyệt đối không bón phân đạm/lá; chủ động **liên hệ cán bộ BVTV địa phương** để được hướng dẫn biện pháp bảo vệ cổ bông/hạt đúng thời điểm (lưu ý chỉ thao tác vào chiều mát sau khi lúa hết phơi màu). *Lời nông dân:* *"Lúa sắp trổ mà gặp trời âm u sương mù, ẩm độ cao hay mưa phùn rất dễ bị đạo ôn cổ bông làm bạc bông và lem lép hạt. Tuyệt đối không xịt phân bón lá giàu đạm, liên hệ ngay cán bộ BVTV xã để được hướng dẫn bảo vệ cổ bông lúc lúa mới lú trổ và chỉ làm vào chiều mát."*
   - **Phương án 2 (`khan` – Vạch gốc thấy rầy nâu tuổi nhỏ mật độ cao / bản tin BVTV báo cao điểm):** *Kỹ thuật:* Giữ nước ruộng ổn định (không để khô kiệt tạo điều kiện rầy sinh sản mạnh), kiểm tra tuổi rầy (ưu tiên phát hiện ở tuổi 1–3) và báo ngay cán bộ BVTV địa phương để có biện pháp xử lý an toàn giai đoạn trổ, tránh cháy rầy cuối vụ. *Lời nông dân:* *"Vạch gốc lúa đang trổ thấy rầy cám dày đặc thì giữ nước đều đừng để khô ruộng và báo gấp cán bộ BVTV xã kiểm tra tuổi rầy hướng dẫn xử lý sớm, đừng để qua tới kỳ vô gạo là cháy rầy không kịp trở tay."*
   - **Không làm lần này:** Nếu ruộng sạch bệnh, rầy ít, nắng ráo thông thoáng, hoặc lúa đang mở hoa phơi màu buổi sáng.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Cổ bông xanh dẻo không có đốm nâu thắt nghẽn; vỏ trấu sáng vàng sạch không chấm đen lem lép; gốc lúa không có rầy mật độ cao.
   - *Vệ tinh:* `ndvi` giữ độ dốc giảm tự nhiên chậm rãi ở pha sau trổ, không tụt gãy bất thường từng mảng (dấu hiệu cháy rầy/sụp mặt).
8. **Nguồn trích dẫn uy tín:** Cục BVTV & IRRI (đạo ôn cổ bông: 20–28 °C, `RH > 90%`, sương mù, 2 mốc nhạy cảm trước trổ và sau trổ; lem lép hạt: `RH > 85%`, mưa gió lúc trổ; ngưỡng rầy nâu tham chiếu Cục BVTV và khuyến cáo tránh phun buổi sáng khi lúa phơi màu).


---

### Giai đoạn 6: Vô gạo – Chín (`chin`: 75 – 95/110 NSG | `gdd` >= 1.275 `[chưa xác minh]`)

#### Việc 6.1: Điều tiết nước vô gạo & Rút cạn nước hoàn toàn trước thu hoạch (`chin`)
1. **Tên việc & Mã giai đoạn:** Điều tiết ẩm độ vô gạo & Rút cạn nước cuối vụ — `chin`
2. **Thời điểm chuẩn:**
   - **Pha ngậm sữa – chắc xanh (75–85 NSG với giống 95–100 ngày):** Giữ ẩm mặt ruộng (không để khô nứt trắng).
   - **Pha chắc xanh muộn – đỏ đuôi (rút cạn hoàn toàn):** Rút hết nước mặt ruộng **7–15 ngày trước ngày thu hoạch dự kiến** (thường quanh **80–88 NSG** cho giống 90–100 ngày; **90–100 NSG** cho ST24/ST25).
   - *Điều chỉnh theo vụ:* Đất thịt nặng/trũng khó thoát nước hoặc vụ Hè Thu/Thu Đông mưa nhiều nên bắt đầu rút sớm ở mốc **12–15 ngày** trước gặt; đất pha cát nhẹ/đất phèn dễ khô nứt nên rút muộn hơn (**7–10 ngày** trước gặt).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Duy trì ẩm đủ ở pha ngậm sữa để vận chuyển tinh bột về hạt, sau đó làm cứng nền đất cho máy gặt đập liên hợp chạy không lún, chín đồng loạt và giảm thất thoát sau thu hoạch.
   - *Nếu rút cạn quá sớm (khi hạt mới ngậm sữa, `> 18–20 ngày` trước gặt):* Gián đoạn vận chuyển tinh bột → hạt lép lửng, gạo bị bạc bụng, giảm khối lượng 1.000 hạt; trên đất phèn gây xì phèn cuối vụ.
   - *Nếu giữ ngập nước tới sát ngày gặt:* Ruộng lầy lội sụp lún máy gặt, lúa đổ ngã mọc mầm trên bông, khó thu hoạch và tăng chi phí vận chuyển.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* NSG & `gdd` dự kiến thu hoạch (`decision.lead_days` tham chiếu 10–15 ngày cuối), `PRECTOTCORR` / `rain_10d`, `salinity_forecast_max`.
   - *(b) Chỉ số điều kiện kèm theo:* `water_deficit_7d`, `soil_moisture_anomaly`, `neighbor_flooded_pct`, `field_water` (tin cậy `thap` do tán che).
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ chắc hạt thực tế trên bông (ngậm sữa / sáp mềm / đỏ đuôi 1/3 bông trên), độ lún bùn chân người đi, độ mặn nước kênh & pH đất phèn.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt rút nước:* Lúa đã qua pha ngậm sữa bước sang chắc xanh – đỏ đuôi (còn 7–15 ngày tới ngày thu hoạch dự kiến).
   - *Điều kiện BỎ QUA bơm thêm nước (Skip):* Từ khi lúa bước vào chắc xanh–đỏ đuôi, bỏ qua việc bơm tưới thêm trừ khi đất khô nứt sớm gây héo lá đòng trước kỳ rút nước.
   - *Điều kiện HOÃN / CẤM LÀM (Defer / Block):* **CẤM rút cạn quá sớm** khi hạt vẫn đang ngậm sữa (`chưa vào chắc xanh`). **CẤM mở cống lấy nước mặn `> 3,0–4,0‰`** vào ruộng giai đoạn này; nếu `salinity_forecast_max` cao trong khi lúa vẫn còn ở pha ngậm sữa cần ẩm, giữ ẩm tự nhiên và đóng kín cống. Nếu `neighbor_flooded_pct > 70%` `[chưa xác minh]` nước ngoài kênh dâng cao hơn mặt ruộng, ưu tiên bơm tát cạn cục bộ (nếu có đê bao) thay vì mở bọng tràn ngược vào ruộng.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Lúa đúng pha chắc xanh–đỏ đuôi, còn 7–15 ngày gặt):** *Kỹ thuật:* Mở bọng tháo rút hết nước mặt ruộng và giữ khô tự nhiên cho tới thu hoạch để cứng mặt đất; theo dõi dự báo `PRECTOTCORR` sắp tới để chốt ngày gặt sớm nếu có áp thấp/mưa dầm. *Lời nông dân:* *"Hạt lúa đã vô chắc xanh hơi đỏ đuôi (còn khoảng 7–15 ngày nữa cắt) thì tháo cạn hết nước ruộng cho đất se cứng, máy gặt vô chạy êm không lún và lúa chín đồng loạt."*
   - **Phương án 2 (`khan` – Mưa nhiều làm ruộng đọng nước hoặc sắp bão sát ngày gặt):** *Kỹ thuật:* Khơi rãnh thoát nước mặt theo rãnh chân vịt/bờ, chủ động bơm tiêu nước đọng nếu có đê bao để tránh ngập đổ ngã mọc mầm. *Lời nông dân:* *"Trời mưa nhiều nước đọng mặt ruộng sắp cắt thì khơi rãnh tháo cạn liền kẻo lúa ngã ngập mọc mộng trên bông."*
   - **Không làm lần này (Hoãn rút nước):** Nếu hạt vẫn đang ngậm sữa non (bóp ra toàn nước đục trắng) hoặc đất phèn mới rút nhẹ còn ướt bùn chưa tới mốc 7–10 ngày trước gặt.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mặt đất se cứng đi bộ không lún mắt cá, vỏ trấu chuyển vàng đều.
   - *Vệ tinh:* `ndvi` giảm dần đều từ ngưỡng đỉnh xuống vùng thấp hơn `0.55` `[chưa xác minh]`; sau thu hoạch ghi nhận `harvest`.
8. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 1.4c & Quy trình "1 Phải 5 Giảm" (rút cạn nước 7–15 ngày trước thu hoạch); `FAO-29 Bảng 4` (ngưỡng nền toàn vụ $EC_e = 3,0\text{ dS/m}$; tách ngưỡng theo giai đoạn `chin` `[mốc giai đoạn do nhóm đặt]`, tránh khô nứt sớm làm xì phèn hoặc gạo bạc bụng).

#### Việc 6.2: Giám sát rầy nâu cuối vụ & An toàn thời gian cách ly trước gặt (`chin`)
1. **Tên việc & Mã giai đoạn:** Giám sát cháy rầy cuối vụ, đổ ngã & Tuân thủ thời gian cách ly — `chin`
2. **Thời điểm chuẩn:**
   - Suốt **75 NSG đến trước thu hoạch** (đặc biệt 20 ngày cuối).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Ngăn dịch rầy nâu bùng phát gây "cháy rầy" làm gãy sập ruộng đồng thời **bảo đảm an toàn dư lượng nông sản** (không phun thuốc hóa học trong thời gian cách ly).
   - *Nếu tự ý phun thuốc sát ngày thu hoạch (`< 10–14 ngày` trước gặt):* Tồn dư hóa chất vượt mức cho phép, không bán được lúa chất lượng cao / xuất khẩu, gây ngộ độc.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `disease_risk` (rầy nâu / bản tin BVTV), `ndvi` (sụt tụt mảng bất thường sớm trước kỳ chín sinh lý), `PRECTOTCORR` & `WS2M` (gió giật gây đổ ngã).
   - *(b) Chỉ số điều kiện kèm theo:* `RH2M`, `T2M`, thời gian dự kiến còn lại đến ngày thu hoạch.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Mật độ rầy nâu tại gốc (đặc biệt vùng lá dưới còn xanh), vết chuột cắn phá, dấu hiệu đổ ngã từng chòm.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt kiểm tra/xử lý:* Vạch gốc thấy mật độ rầy tăng vọt hoặc `ndvi` giảm đột ngột bất thường trong pha ngậm sữa – chắc xanh (`còn >= 14 ngày` trước gặt).
   - *Điều kiện BỎ QUA (Skip):* Mật độ rầy thấp, lúa chuẩn bị đỏ đuôi bình thường.
   - *Điều kiện CẤM LÀM (Block):* **CẤM TUYỆT ĐỐI phun thuốc BVTV hóa học khi lúa đã vào giai đoạn chín vàng (`còn < 10–14 ngày` trước gặt)** hoặc vi phạm thời gian cách ly.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`khan` – Chớm rầy mật độ cao khi lúa còn xanh, còn `>= 14 ngày` mới gặt):** *Kỹ thuật:* Liên hệ ngay cán bộ BVTV địa phương đánh giá mật độ thực tế và tuổi rầy để có hướng dẫn xử lý tuân thủ nghiêm thời gian cách ly (PHI); không tự ý pha trộn nhiều loại thuốc. *Lời nông dân:* *"Lúa còn 2–3 tuần nữa mới cắt mà vạch gốc thấy rầy nâu dày đặc thì gọi cán bộ BVTV xã tới coi liền, chỉ xử lý theo hướng dẫn an toàn cách ly đủ ngày tới lúc cắt."*
   - **Phương án 2 (`khan` – Rầy/đổ ngã nặng khi lúa đã chín vàng gần tới ngày gặt `< 10 ngày`):** *Kỹ thuật:* **Không phun thuốc**; khẩn trương tháo sạch nước mặt ruộng và **thu hoạch chạy (cắt sớm ngay khi đạt `>= 80–85%` hạt chín)** để cứu năng suất và giữ an toàn thực phẩm. *Lời nông dân:* *"Lúa sắp cắt dưới 10 ngày mà gặp rầy hoặc sắp bão lớn làm sập lúa thì TUYỆT ĐỐI KHÔNG xịt thuốc nữa; tháo khô đất rồi kêu máy gặt cắt chạy liền cho sạch hạt."*
   - **Không làm lần này:** Nếu ruộng khỏe sạch rầy đến lúc gặt.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Gốc lúa sạch không bị thối gốc/cháy lụi từng ổ tròn; thân lúa đứng tới ngày gặt.
   - *Vệ tinh:* `ndvi` giảm đều theo tiến độ chín tự nhiên của cả cánh đồng.
8. **Nguồn trích dẫn uy tín:** Cục BVTV (quy định thời gian cách ly an toàn nông sản và IPM); `QĐ 4043/QĐ-BNNMT` mục 2a (thu hoạch kịp thời giảm thất thoát).

#### Việc 6.3: Chốt ngày thu hoạch vàng (`chin`)
1. **Tên việc & Mã giai đoạn:** Xác định thời điểm vàng & Tổ chức thu hoạch bằng máy gặt đập liên hợp — `chin`
2. **Thời điểm chuẩn:**
   - Khi **85–90% số hạt trên bông đã chín vàng** (`QĐ 4043` mục 2a; và **80–85%** theo `IRRI Rice Knowledge Bank – Harvesting` `[toàn văn]`) với đa số giống OM5451, OM18, Đài Thơm 8, ST24/ST25 theo lịch TGST giống +/- lệch nhiệt `progress_lag_days`.
   - *Điều chỉnh theo vụ:* Vụ Hè Thu/Thu Đông nếu dự báo `PRECTOTCORR` lớn sắp đổ bộ vào cửa sổ chín 80–90%, cân nhắc thu sớm ở ngưỡng **80–85%** (`IRRI RKB Harvesting` `[toàn văn]`, ẩm độ ~20–25%) để tránh đổ ngã mọc mầm.
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Đạt tỷ lệ thu hồi gạo nguyên tối đa, hạt sáng đẹp, giảm rơi vãi ngoài đồng.
   - *Nếu gặt quá sớm (`< 80%` hạt chín):* Nhiều hạt xanh, non, tỷ lệ gạo tấm/bạc bụng cao, thương lái trừ giá.
   - *Nếu gặt quá trễ (`> 95%` chín khô trên cây):* Rụng hạt nhiều khi máy va đập, hạt bị rạn nứt nội sinh khi phơi nắng rồi sương đêm (giảm tỷ lệ gạo nguyên).
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* NSG & `gdd`, `PRECTOTCORR` (cửa sổ tạnh ráo 3 ngày để đặt máy gặt và chở lúa), `ndvi` (giảm về vùng chín).
   - *(b) Chỉ số điều kiện kèm theo:* `WS2M` (gió bão gây ngã), `field_water` (đất ráo hay ngập), lịch thương lái/lò sấy.
   - *(c) Chỉ số cần đo thêm tại ruộng:* **Tỷ lệ % hạt chín vàng trên bông** (đếm mẫu 10 bông tiêu biểu), ẩm độ hạt ước lượng, độ khô mặt đất cho máy gặt.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Tỷ lệ hạt chín trên bông đạt **85–90%** AND mặt đất đủ ráo cho máy gặt chạy AND dự báo thời tiết có khoảng nắng ráo (hoặc sẵn lò sấy).
   - *Điều kiện BỎ QUA / HOÃN (Skip / Defer):* Hoãn gặt vài giờ/1 ngày nếu lúa mới 75–80% hạt vàng và dự báo 3–5 ngày tới nắng ráo hoàn toàn, hoặc lúa còn ướt sương sớm/mới tạnh mưa (trừ trường hợp chạy bão).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Đạt chuẩn 85–90% hạt vàng, trời ráo):** *Kỹ thuật:* Chốt lịch máy gặt đập liên hợp, cắt khi sương đã ráo mặt lá; đặt sẵn xe/ghe vận chuyển tới lò sấy nếu độ ẩm thu hoạch cao. *Lời nông dân:* *"Đếm thử trên bông thấy 85–90% hạt đã chín vàng (chỉ còn vài hạt xanh ở chót gié dưới), trời ráo sương thì kêu máy vô cắt liền để hạt nặng ký, ít gãy tấm."*
   - **Phương án 2 (`khan` – Dự báo sắp mưa bão lớn khi lúa đạt 80–85% chín):** *Kỹ thuật:* Tranh thủ cửa sổ nắng ráo cuối cùng cắt thu hoạch sớm và đưa thẳng vào lò sấy cơ giới trong ngày. *Lời nông dân:* *"Thấy tin sắp mưa bão tới mà lúa đã vàng 8 phần rồi thì tranh thủ cắt chạy bão và đặt sẵn lò sấy liền kẻo mưa làm sập ruộng mọc mộng."*
   - **Không làm lần này:** Khi lúa mới đạt dưới 80% chín và thời tiết 5 ngày tới nắng ráo an toàn.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Lúa gặt gọn sạch đồng, ít hạt rơi rụng, tỷ lệ hạt xanh thấp.
   - *Vệ tinh:* Hệ thống phát hiện sự kiện `harvest` (`ndvi` giảm đột ngột từ vùng vàng chín xuống gốc rạ trong ảnh quang học/radar sau cắt).
8. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 2a & Quy trình "1 Phải 5 Giảm" (thu hoạch khi 85–90% hạt chín vàng); `IRRI Rice Knowledge Bank – Harvesting` `[toàn văn]` (80–85% hạt chín vàng, ẩm độ 20–25%); CLRRI (giảm thất thoát sau thu hoạch & chất lượng xay xát).

---

### Giai đoạn 7: Sau thu hoạch & Chuyển tiếp vụ (`sau_gat`: T_gặt đến T_gặt + 15–30 ngày)

#### Việc 7.1: Thu gom rơm rạ & Không đốt đồng (`sau_gat`)
1. **Tên việc & Mã giai đoạn:** Quản lý rơm rạ bền vững & Ngăn đốt rơm ngoài đồng — `sau_gat`
2. **Thời điểm chuẩn:**
   - Ngay sau gặt **0–5 ngày** (trước khi mưa làm ướt mục rơm hoặc chuẩn bị làm đất vụ mới).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Thực hiện tiêu chí bắt buộc của Đề án 1 triệu ha lúa chất lượng cao (`QĐ 4043/QĐ-BNNMT` mục 3): thu rơm khỏi ruộng tăng thu nhập (làm nấm rơm, thức ăn gia súc, phân hữu cơ) hoặc phân hủy hiếu khí, **tuyệt đối không đốt rơm** (mất đạm, chết vi sinh vật có ích, khói bụi) và **không vùi rơm tươi khi ruộng ngập nước** (gây ngộ độc hữu cơ cho vụ sau).
   - *Nếu đốt đồng hoặc vùi rơm tươi trong nước ngập:* Giảm năng suất vụ kế tiếp tới ~15% (CLRRI) do ngộ độc axit hữu cơ/H₂S, chai đất, phát thải khí nhà kính cao.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* Sự kiện `harvest`, `PRECTOTCORR` (nắng ráo thuận lợi máy cuộn rơm), điểm dị thường nhiệt/cháy (nếu tích hợp cảnh báo đốt rơm).
   - *(b) Chỉ số điều kiện kèm theo:* Thời gian nghỉ giữa hai vụ (sau Đông Xuân giữ khô tối thiểu **14 ngày** theo `QĐ 4043` mục 3; cách ly **2–3 tuần** theo lịch tỉnh Vĩnh Long), `field_water`.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Lượng rơm rải trên mặt ruộng, độ ẩm rơm (cuốn rơm), tình trạng có nước hay khô ráo để chọn phương án phân hủy.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt:* Ngay khi sự kiện `harvest` hoàn tất.
   - *Điều kiện BỎ QUA cuốn rơm (Skip):* Nếu thời gian nghỉ đất rất dài (`>= 30 ngày`), mặt ruộng khô ráo và nông dân chọn cày vùi kết hợp chế phẩm *Trichoderma* đúng kỹ thuật hiếu khí (không ngập nước) thay cho bán rơm.
   - *Điều kiện CẤM LÀM (Block):* **CẤM đốt rơm rạ tại đồng**. **CẤM cày vùi rơm tươi khi ruộng ngập nước liên tục** nếu khoảng nghỉ giữa 2 vụ ngắn (`< 14 ngày` sau Đông Xuân hoặc `< 2–3 tuần` theo lịch tỉnh).
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Thu rơm khỏi ruộng, đặc biệt khi nghỉ giữa vụ ngắn):** *Kỹ thuật:* Tranh thủ ngày nắng sau cắt gọi máy cuốn rơm thu gom toàn bộ rơm ra khỏi mặt ruộng (bán rơm, ủ phân hữu cơ hoặc trồng nấm). *Lời nông dân:* *"Cắt lúa xong gặp trời ráo thì gọi máy cuốn rơm gom ra khỏi ruộng bán hoặc ủ nấm; tuyệt đối đừng đốt đồng vừa mất chất đất vừa phạm quy chuẩn lúa sạch."*
   - **Phương án 2 (`theo_doi` – Để lại rơm phân hủy tại ruộng khi đủ thời gian cách ly):** *Kỹ thuật:* Phun chế phẩm nấm đối kháng *Trichoderma* lên rơm ẩm, xới nhẹ vào đất **trên nền đất ráo nước (không cho ngập úng)** ít nhất 2–3 tuần để rơm hoai mục hiếu khí hoàn toàn trước khi xuống giống vụ mới. *Lời nông dân:* *"Không cuốn rơm thì xịt men vi sinh phân hủy rơm rồi cày vùi trên nền đất ráo, phơi ải cho mục hẳn chứ đừng ngâm nước ngập lênh láng với rơm tươi kẻo vụ sau lúa bị thối rễ."*
   - **Không làm lần này:** Không áp dụng — luôn phải chọn 1 trong 2 cách xử lý rơm không đốt đồng.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Mặt ruộng sạch rơm cuộn hoặc rơm chuyển nâu mục tơi, không có vệt tro đen đốt đồng.
   - *Vệ tinh:* Không ghi nhận điểm cháy nhiệt bất thường trên nền ruộng vừa `harvest`.
8. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 3 & Sổ tay 1 triệu ha `ST145` mục IV.2 (không đốt rơm, thu gom khỏi ruộng hoặc xử lý sinh học không ngập); CLRRI & ĐH Cần Thơ (vùi rơm tươi ngập nước gây ngộ độc hữu cơ và giảm năng suất tới 15%).

#### Việc 7.2: Sấy & Bảo quản lúa thu hoạch an toàn (`sau_gat`)
1. **Tên việc & Mã giai đoạn:** Làm khô hạt về ẩm độ an toàn (`<= 14%`) sau thu hoạch — `sau_gat`
2. **Thời điểm chuẩn:**
   - Ngay trong ngày thu hoạch (**trong vòng 24 giờ sau gặt** theo `QĐ 4043/QĐ-BNNMT` mục 2b, `ST145` mục III.2, `IRRI RKB Drying` `[toàn văn]`).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Đưa ẩm độ hạt lúa tươi (thường 22–28%) về **<= 14%** cho lúa thương phẩm (`QĐ 4043` mục 2c; hoặc **<= 13,5%** cho lúa giống theo `TB 196 Hà Tĩnh` `[toàn văn]`) để giữ trắng trong, không nứt hạt và ngăn nấm mốc sinh độc tố.
   - *Nếu ủ lúa tươi ẩm `> 20%` trong bao kín quá 24 giờ khi trời mưa:* Hạt nóng bốc hơi, biến vàng/hư thối, mất phẩm cấp hoàn toàn (`IRRI RKB Drying`).
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* Sự kiện `harvest`, `PRECTOTCORR` (mưa không phơi nắng được), `RH2M` (ẩm độ không khí cao > 85% khiến phơi sân không khô nổi).
   - *(b) Chỉ số điều kiện kèm theo:* `T2M_MAX`.
   - *(c) Chỉ số cần đo thêm tại ruộng/kho:* Ẩm độ hạt thực tế bằng máy đo ẩm độ, nhiệt độ đống bao lúa tươi.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt sấy cơ giới khẩn:* Vừa gặt xong AND (`PRECTOTCORR` có mưa OR `RH2M > 80–85%` không đủ nắng phơi) OR lúa bán lưu kho chưa xuất ngay.
   - *Điều kiện BỎ QUA lò sấy (Skip):* Thương lái cân mua lúa tươi ngay tại ruộng trong vòng vài giờ (trách nhiệm sấy thuộc cơ sở thu mua) hoặc nắng ráo phơi được ngay về `<= 14%`.
   - *Điều kiện CẤM LÀM (Block):* **CẤM dồn bao lúa tươi ướt chất đống kín ngoài đồng/trong kho quá 24 giờ** không tản nhiệt hay không đưa vào lò sấy.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`khan` – Trời mưa ẩm, chưa giao lúa ngay được):** *Kỹ thuật:* Tải mỏng lúa, bật quạt thông gió và đưa khẩn vào lò sấy tầng sôi/vỉ ngang trong 24 giờ để hạ ẩm độ xuống `<= 14%`. *Lời nông dân:* *"Gặt xong gặp trời mưa ẩm mà chưa cân cho ghe lái liền thì tuyệt đối đừng cột bao chất đống lâu, phải đổ tản ra hoặc chở đi sấy ngay trong ngày cho hạt xuống dưới 14% ẩm kẻo lúa nóng bị vàng hạt mất giá."*
   - **Phương án 2 (`theo_doi` – Trời nắng ráo, tự phơi giữ giống/ăn):** *Kỹ thuật:* Phơi nắng nhẹ đảo đều mỗi 2–3 giờ (tránh nắng trưa quá gắt trên nền xi măng nóng dễ gây rạn nứt hạt xay xát bị tấm), đạt ẩm độ `<= 14%` (giữ giống `<= 13,5%`, cắn hạt giòn kêu "rốp") mới đóng bao kê cao cách nền ẩm. *Lời nông dân:* *"Phơi ăn hoặc giữ giống thì trải mỏng đảo đều trên bạt, tránh phơi quá gắt giữa trưa dễ nứt hạt gạo; cắn thử thấy hạt giòn hẳn mới đóng bao để nơi khô ráo."*
   - **Không làm lần này:** Nếu cân lúa tươi ngay tại bờ cho thương lái/hợp tác xã có lò sấy trong ngày.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Hạt lúa sáng vàng, khô giòn (`<= 14%` thương phẩm, `<= 13,5%` giống), không có mùi chua/mốc hay hạt nóng bên trong bao.
   - *Vệ tinh:* Không đo trực tiếp được qua vệ tinh; xác minh bằng máy đo ẩm độ tại kho/lò sấy.
8. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 2b, 2c (sấy kịp thời trong 24 giờ, ẩm độ bảo quản thương phẩm `<= 14%`); Sổ tay `ST145` mục III.2; `TB 196/TB-SNN` Hà Tĩnh `[toàn văn]` (ẩm độ lúa giống `<= 13,5%`); `IRRI Rice Knowledge Bank – Drying` `[toàn văn]`.

#### Việc 7.3: Quyết định nghỉ đất, thời gian cách ly né rầy hay luân canh cây màu (`sau_gat`)
1. **Tên việc & Mã giai đoạn:** Đánh giá sức khỏe đất, cách ly né rầy & Quyết định luân canh / nghỉ đất — `sau_gat`
2. **Thời điểm chuẩn:**
   - Ngay sau thu hoạch **1–15 ngày** (trước khi làm đất vụ tiếp theo ít nhất 21 ngày theo `decision.lead_days`).
3. **Mục đích nông học & Hậu quả nếu làm sớm/trễ quá mức:**
   - *Mục đích:* Cắt đứt chu kỳ rầy nâu–bệnh virus (cách ly **2–3 tuần** theo lịch tỉnh Vĩnh Long; sau Đông Xuân giữ đất khô tối thiểu **14 ngày** theo `QĐ 4043` mục 3), phục hồi dinh dưỡng đất khi thâm canh lúa liên tục nhiều năm (`rice_streak >= 3–9 vụ`), và chọn đúng cây trồng hợp thủy văn vùng (tránh trồng màu trên ruộng ngập lụt).
   - *Nếu xuống giống lúa nối đuôi liền (`< 14 ngày`) hoặc làm lúa 3 vụ liên miên nhiều năm:* Bùng phát rầy nâu, vàng lùn–lùn xoắn lá, đất chai cứng suy kiệt vi sinh vật, ngộ độc hữu cơ nặng.
   - *Nếu chuyển sang đậu xanh/bắp trên vùng trũng dễ ngập:* Úng chết rễ toàn bộ cây màu.
4. **Danh sách chỉ số ảnh hưởng:**
   - *(a) Chỉ số kích hoạt chính:* `consecutive_rice_seasons`, `fallow_days_per_year`, `cash_crop_seasons_5y`, `soil_rest_status` (`nghi_du` | `lam_lien_tuc` | `lam_lien_tuc_lau_nam`), `flood_frequency`, `neighbor_flooded_pct`, `salinity_forecast_max`.
   - *(b) Chỉ số điều kiện kèm theo:* `rain_onset` / `rain_onset_15d_prob`, lịch thời vụ khuyến cáo của Sở Nông nghiệp và Môi trường / cơ quan chuyên môn địa phương.
   - *(c) Chỉ số cần đo thêm tại ruộng:* Độ cao mặt ruộng so với mực nước kênh mùa lũ, cấu trúc rễ & độ pH đất, khả năng tiêu thoát nước riêng của thửa ruộng, nguồn tiêu thụ cây màu địa phương.
5. **Điều kiện thực hiện vs. Điều kiện BỎ QUA / HOÃN / CẤM LÀM:**
   - *Điều kiện kích hoạt khuyến nghị ĐỔI MÀU (Đậu xanh/Bắp) hoặc NGHỈ ĐẤT:* `soil_rest_status` ở mức `"lam_lien_tuc"` (`consecutive_rice_seasons >= 3` `[chưa xác minh]`) hoặc `"lam_lien_tuc_lau_nam"` (`>= 9` `[chưa xác minh]`) AND `flood_frequency < 0.5` `[chưa xác minh]` AND `neighbor_flooded_pct < 30%` `[chưa xác minh]` AND đất thoát nước tốt (thường vào vụ Hè Thu hoặc Đông Xuân trên chân đất cao/giồng).
   - *Điều kiện KHÓA GIỮ LÚA / CẤM ĐỔI CÂY MÀU (Block chuyển màu):* **KHÓA CHẶT giữ lúa (hoặc để nghỉ xả lũ), KHÔNG khuyến nghị đậu xanh/bắp** khi `flood_frequency >= 0.5` `[chưa xác minh]` OR `neighbor_flooded_pct > 70%` `[chưa xác minh]` (vùng trũng ngập nước theo mùa hoặc xả lũ Thu Đông). Mức thận trọng khi `neighbor_flooded_pct` ở dải `50–70%` `[chưa xác minh]` (cấp theo dõi `30–50%`; phải hỏi kỹ khả năng thoát nước cục bộ).
   - *Điều kiện BẮT BUỘC CÁCH LY (Defer sạ vụ mới):* Bắt buộc giữ khoảng trống tối thiểu **14 ngày** sau Đông Xuân (`QĐ 4043` mục 3; cách ly **2–3 tuần** theo lịch tỉnh `CV 1805 Vĩnh Long`) giữa ngày cắt vụ trước và ngày sạ vụ sau.
6. **Các phương án hành động cho nông hộ:**
   - **Phương án 1 (`chuan_bi` – Đất làm lúa liên tục `>= 3–9 vụ`, chân đất cao ráo, không ngập lũ):** *Kỹ thuật:* Để đất nghỉ đủ **tối thiểu 14 ngày sau Đông Xuân / 2–3 tuần theo lịch tỉnh** (hoặc **60 ngày/năm** tích lũy `[chưa xác minh]`), cân nhắc **luân canh 1 vụ cây màu ngắn ngày (đậu xanh, bắp)** ở vụ thuận lợi thoát nước để cố định đạm (`đậu xanh` ~58–109 kg N/ha theo `Van Haeften 2023`, `Nair 2013`), cắt cầu sâu bệnh lúa và phục hồi đất tơi xốp (`NĐ 112/2024/NĐ-CP` Điều 6). *Lời nông dân:* *"Ruộng nhà mình làm lúa liên tiếp nhiều vụ rồi mà vùng này ít bị ngập (xung quanh cũng không xả lũ), vụ tới có thể cho đất nghỉ tối thiểu 2–3 tuần hoặc trồng xen 1 vụ đậu xanh/bắp cho đất thở, cắt mầm rầy bệnh rồi quay lại trồng lúa rất trúng."*
   - **Phương án 2 (`theo_doi` – Vùng ngập lũ theo mùa `flood_frequency >= 0.5` hoặc xung quanh ngập `> 70%`):** *Kỹ thuật:* Giữ mô hình trồng lúa (hoặc xả lũ tự nhiên lấy phù sa trong vụ Thu Đông thay vì cố làm 3 vụ); đảm bảo cách ly tối thiểu **14 ngày sau Đông Xuân / 2–3 tuần theo lịch tỉnh** trước vụ kế tiếp và tuân thủ lịch thời vụ tập trung. *Lời nông dân:* *"Vùng này mùa nước hay ngập sâu và ruộng xung quanh cũng ngập nhiều thì mình giữ làm lúa thôi, đừng ráng lên liếp trồng đậu hay bắp kẻo úng; nhớ cho đất nghỉ ít nhất 2–3 tuần lấy phù sa và cắt mầm rầy rồi hãy sạ vụ mới theo lịch chung của xã."*
   - **Không làm lần này (Tiếp tục nghỉ phơi đất):** Nếu tổng số ngày nghỉ đất vẫn chưa đạt mốc tối thiểu 14 ngày sau Đông Xuân (2–3 tuần theo lịch tỉnh) hoặc mặn chưa rút / chưa có nước ngọt chuẩn bị vụ sau.
7. **Dấu hiệu kiểm chứng:**
   - *Thực địa:* Ruộng để trống sạch cỏ lúa chét đủ `>= 14 ngày` (2–3 tuần theo lịch tỉnh) hoặc lên luống thoát nước trồng màu khỏe; không xuất hiện lúa chét mang mầm bệnh virus/rầy.
   - *Vệ tinh:* `season_events` ghi nhận giai đoạn nghỉ (`bare` / không có tín hiệu `green_up`) đủ `>= 14 ngày` (`2–3 tuần`) trước khi khởi tạo chu kỳ vụ tiếp theo; `cash_crop_seasons_5y` cập nhật nếu chuyển cây màu.
8. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 3 (sau Đông Xuân giữ khô tối thiểu 2 tuần); `CV 1805/SNNMT-TTBVTV Vĩnh Long` (cách ly 2–3 tuần giữa 2 vụ lúa); `NĐ 112/2024/NĐ-CP` Điều 6 (chuyển đổi cơ cấu cây trồng trên đất lúa); Viện Lúa ĐBSCL CLRRI; `app/assets/knowledge/catalog.json` & `pipeline/indices/soil_log.py` (logic khóa chuyển màu theo `flood_frequency >= 0.5` và `neighbor_flooded_pct > 70%` `[chưa xác minh]`).


---

## PHẦN 2: MA TRẬN ỨNG PHÓ KHI CÓ BIẾN ĐỔI CỦA CÁC CHỈ SỐ (7 NHÓM A–G)

*Quy ước chung: Mọi ngưỡng kinh nghiệm/chưa có nguồn riêng cho ĐBSCL đều gắn nhãn `[chưa xác minh]`. Mọi câu "Lời nông dân" tuyệt đối không dùng thuật ngữ kỹ thuật cấm.*

---

### Nhóm A: Nhiệt & Tiến độ sinh trưởng

#### A.1. `gdd` & `stage_by_heat` (Nhiệt tích lũy & Giai đoạn theo tổng độ ấm)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* `gdd = sum(max(0, (T2M_MAX + T2M_MIN)/2 - base_temp_c))` với `base_temp_c = 10 °C` (`Mote et al. 2015 [toàn văn]`; `ORYZA2000` dùng `T_base = 8 °C` `[toàn văn]`), tính từ ngày sạ. Dùng xác định `stage_by_heat` (chính xác hơn đếm lịch NSG thuần túy khi thời tiết nóng/lạnh bất thường). Khoảng tham chiếu tổng nhiệt ~700–1.000 °C·ngày đến trổ bông và 1.400–2.200+ °C·ngày đến chín hiện **chưa có nguồn IRRI trực tiếp** `[chưa xác minh]`; mẫu config repo tạm đặt mốc `nay_mam: 0`, `de_nhanh: 170`, `lam_dong: 680`, `tro_bong: 1020`, `chin: 1275` `[chưa xác minh]`.
   - *Quy đổi nông dân:* Không nói "GDD"; nói là **"tổng độ ấm tích lũy giúp cây lúa lớn nhanh hay chậm hơn lịch bình thường"**.
2. **Bảng ngưỡng 4 mức (xét cả chiều TĂNG nhanh & GIẢM chậm):**
   | Mức độ | Chiều TĂNG (`gdd` tích lũy nhanh hơn chuẩn `>= +10–15%` `[chưa xác minh]`) | Chiều GIẢM (`gdd` tích lũy chậm hơn chuẩn `<= -10–15%` `[chưa xác minh]`) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | Lệch `< +/- 5%` (`+/- 2 ngày` so với mọi năm) `[chưa xác minh]` | Lệch < -5% (chậm <= 2 ngày so với mọi năm) [chưa xác minh] | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | Tích ấm nhanh hơn `3–5 ngày` `[chưa xác minh]` | Tích ấm chậm hơn `3–5 ngày` `[chưa xác minh]` | `de_nhanh`, `chin` |
   | **Chuẩn bị** (`chuan_bi`) | Nhanh hơn `>= 5–7 ngày` `[chưa xác minh]`, chạm ngưỡng chuyển sang `lam_dong` (đón đòng) sớm hơn lịch | Chậm hơn `>= 5–7 ngày` `[chưa xác minh]`, kéo dài `nay_mam` / `lam_dong` | `lam_dong` (đón đòng), `tro_bong` |
   | **Khẩn** (`khan`) | Tích ấm quá nhanh kèm `heat_days_35c >= 3 ngày` làm rút ngắn pha vô gạo (`tro_bong`/`chin`), hạt lép/lửng | Lạnh kéo dài làm `gdd` tăng rất chậm tại `tro_bong` (`trễ trổ > 10 ngày`), nguy cơ kẹt đòng/đụng mặn cuối Đông Xuân `[chưa xác minh]` | `tro_bong`, `nay_mam` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `stage_by_heat == "lam_dong"` **AND** `NSG < TGST - 53` **AND** xé thân có tim đèn 1–3 mm → kích hoạt lịch bón đón đòng sớm (không chờ đúng lịch NSG cứng).
   - `gdd` chậm **AND** `T2M_MIN < 18 °C` **AND** `RH2M > 90%` → tăng rủi ro đạo ôn & chậm phát triển mạ.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – Lúa lớn nhanh hơn lịch):** *Kỹ thuật:* Ra đồng xé thân kiểm tra tim đèn sớm hơn 3–5 ngày để bón đón đòng kịp thời; rút ngắn lịch chuẩn bị thu hoạch. *Lời nông dân:* *"Trời nắng ấm nên lúa năm nay lớn nhanh hơn lịch thường vài ngày. Bà con nhớ thăm đồng xé thân kiểm tim đèn sớm hơn mọi năm 3–5 ngày để rải phân đón đòng cho kịp."*
   - **Phương án 2 (`theo_doi` – Lúa lớn chậm do trời mát/lạnh):** *Kỹ thuật:* Không vội thúc Urê ép cây khi trời còn lạnh; chờ ấm và kiểm tim đèn thực tế mới đón đòng. *Lời nông dân:* *"Mấy bữa nay trời mát/lạnh nên cây lúa lên chậm lại vài ngày, bà con đừng nóng ruột rải thêm phân đạm thúc ép kẻo thừa đạm sinh bệnh."*
   - **Bỏ qua (Skip):** Nếu sai lệch nhiệt tích lũy chỉ trong vòng `+/- 2 ngày`, giữ nguyên nhịp thăm đồng bình thường.
5. **Giải quyết xung đột đa chỉ số:** Nếu `stage_by_heat` báo đã tới `lam_dong` nhưng thực địa xé thân **chưa có tim đèn (`< 1 mm`)** (do giống ST dài ngày hơn mẫu mặc định): **luôn lấy kiểm tra tim đèn thực tế làm chuẩn** và hiệu chỉnh `TGST` của giống trong hồ sơ.
6. **Nguồn trích dẫn uy tín:** `Mote et al. (2015 [toàn văn]` – `base_temp_c = 10 °C`); `ORYZA2000 (IRRI [toàn văn]` – `T_base = 8 °C`, bỏ gán IRRI cho `~1.400–2.200+ °C·ngày`); Viện Lúa ĐBSCL CLRRI (xác định đón đòng theo tim đèn 1–3 mm chứ không đếm ngày cứng); `pipeline/indices/stage.py` & `knowledge.sample.json` `[chưa xác minh]`.

#### A.2. `progress_lag_days` (Lệch tiến độ ngày so với trung bình nhiều năm)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* **QUY ƯỚC DẤU CỦA REPO (`stage.py`):** `progress_lag_days = normal_days - now_days`. Do đó **GIÁ TRỊ DƯƠNG (`> 0`) = Lúa đang ĐI NHANH HƠN mọi năm**; **GIÁ TRỊ ÂM (`< 0`) = Lúa đang CHẬM HƠN mọi năm**.
   - *Quy đổi nông dân:* "Lúa năm nay đang chạy sớm hơn mọi năm X ngày" (`> 0`) hoặc "Lúa đang trễ nhịp hơn mọi năm X ngày" (`< 0`).
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Chiều DƯƠNG (Nhanh hơn mọi năm) | Chiều ÂM (Chậm hơn mọi năm) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `0 đến +2 ngày` `[chưa xác minh]` | `-2 đến 0 ngày` `[chưa xác minh]` | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `+3 đến +4 ngày` `[chưa xác minh]` | `-4 đến -3 ngày` `[chưa xác minh]` | `de_nhanh`, `lam_dong` |
   | **Chuẩn bị** (`chuan_bi`) | `+5 đến +7 ngày` `[chưa xác minh]` | `-7 đến -5 ngày` `[chưa xác minh]` | `lam_dong`, `tro_bong`, `chin` |
   | **Khẩn** (`khan`) | `> +7 ngày` (rút ngắn mạnh chu kỳ vô gạo hoặc đón đòng bị lỡ nhịp) `[chưa xác minh]` | `< -7 ngày` (chậm trổ/chín kéo dài dễ kẹt đỉnh mặn cuối vụ hoặc mưa đầu mùa) `[chưa xác minh]` | `tro_bong`, `chin` (vùng mặn Trà Cú) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `progress_lag_days <= -5` **AND** `salinity_forecast_max` dự báo tăng mạnh vào cuối tháng → cảnh báo `khan` nguy cơ lúa trổ muộn đụng đỉnh mặn (cần giữ/trữ nước ngọt sớm).
   - `progress_lag_days >= +5` **AND** `stage == "lam_dong"` → đẩy lịch kiểm tra rút nước kết thúc AWD và chuẩn bị đón đòng sớm.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – Lệch dương `>= +5 ngày`):** Kiểm tra tim đèn, chốt lịch máy gặt sớm hơn dự kiến ban đầu 5–7 ngày. *Lời nông dân:* *"Tiến độ lúa năm nay đi nhanh hơn mọi năm gần một tuần, bà con nhớ dời lịch thăm đòng và đặt máy cắt sớm hơn dự tính kẻo quá lứa."*
   - **Phương án 2 (`chuan_bi` / `khan` – Lệch âm `<= -5 đến -7 ngày`):** Kiểm tra nguyên nhân chậm (do thiếu nước, ngộ độc phèn/mặn hay trời lạnh); vùng ven biển Trà Cú phải tính toán trữ thêm nước ngọt vì kỳ trổ kéo dài đụng đợt mặn tới. *Lời nông dân:* *"Lúa năm nay chậm nhịp gần tuần so với mọi năm; vùng gần biển phải tranh thủ trữ thêm nước ngọt vì lúa trổ trễ dễ đụng con nước mặn cuối vụ."*
   - **Bỏ qua:** Lệch trong khoảng `-2` đến `+2 ngày`.
5. **Giải quyết xung đột đa chỉ số:** Nếu `progress_lag_days >= +5` (nhanh theo nhiệt) nhưng `ndvi` lại **thấp hơn `normal`** (cây còi yếu do mặn/phèn/sâu bệnh): ưu tiên xử lý suy dinh dưỡng/mặn/phèn theo `ndvi` và thực địa chứ không chỉ tin tốc độ nhiệt.
6. **Nguồn trích dẫn uy tín:** `pipeline/indices/stage.py` (định nghĩa công thức `normal_days - now_days`); CLRRI (khuyến cáo điều chỉnh lịch bón phân & thu hoạch theo sinh trưởng thực tế) `[chưa xác minh các mốc ngày cảnh báo]`.

#### A.3. `heat_days_35c` & `T2M_MAX` (Nắng nóng cực đoan `>= 35 °C`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Đếm số ngày có `T2M_MAX >= 35 °C` (`heat_threshold_c = 35` trong `knowledge.sample.json`). (Lưu ý đối chiếu code: `weather.py` đếm `v > crop.heat_threshold_c`; về quy chuẩn nắng nóng, `QĐ 18/2021/QĐ-TTg Điều 5, Điều 47` lấy mốc `> 35 °C` và `>= 3 ngày` nắng nóng liên tiếp là cấp 1; về sinh lý lúa, `Jagadish et al. (2007 [tóm tắt])` ghi nhận bất dục hạt phấn bắt đầu khi nhiệt độ `>= 33,7 °C` (`~34 °C`) kéo dài `<= 1 giờ` ngay lúc phơi màu; mốc `Satake & Yoshida (1978)` chưa đọc toàn văn bản gốc). Ở chiều giảm quá thấp (`T2M_MAX < 22–24 °C` âm u kéo dài), quang hợp giảm, hạt lửng.
   - *Quy đổi nông dân:* "Số ngày nắng nóng gay gắt từ 35 độ trở lên" (không cần giải thích chỉ số kỹ thuật).
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Giai đoạn `nay_mam`, `de_nhanh` | Giai đoạn `lam_dong`, `tro_bong` (MẪN CẢM NHẤT) | Giai đoạn `chin` |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `T2M_MAX < 35 °C` | `T2M_MAX < 34 °C` (`Jagadish 2007` `~33,7 °C`) | `T2M_MAX < 35 °C` |
   | **Theo dõi** (`theo_doi`) | `heat_days_35c` 1–2 ngày liên tiếp `[chưa xác minh]` | Dự báo 1–2 ngày tới `T2M_MAX` 34–34,9 °C `[chưa xác minh]` | `heat_days_35c` 1–2 ngày `[chưa xác minh]` |
   | **Chuẩn bị** (`chuan_bi`) | `heat_days_35c >= 3 ngày` (`QĐ 18/2021`) kèm `water_deficit_7d >= 20 mm` `[chưa xác minh]` | Dự báo `heat_days_35c >= 1 ngày` sắp trùng `tro_bong` `[chưa xác minh]` | `heat_days_35c >= 3 ngày` ở pha ngậm sữa `[chưa xác minh]` |
   | **Khẩn** (`khan`) | `T2M_MAX >= 37–38 °C` `[chưa xác minh]` kèm khô ruộng gây cháy lá mạ | **`T2M_MAX >= 35 °C`** xảy ra ngay trong `tro_bong` (tăng cấp mạnh khi kèm `RH2M >= 85%` theo `Weerakoon et al. 2008`) hoặc `>= 3 ngày` lúc `lam_dong` (`QĐ 18/2021`) | `>= 38 °C` `[chưa xác minh]` khô kiệt gây chín ép |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `stage == "tro_bong"` **AND** `T2M_MAX >= 35 °C` **AND** `RH2M >= 85%` → bất dục hạt phấn tăng mạnh khi trời vừa nóng vừa ẩm (`Weerakoon et al. 2008 [tóm tắt]`), cảnh báo `khan` (đã bỏ nhánh `RH2M < 55–60%` vì sai chiều).
   - `T2M_MAX >= 35 °C` **AND** `field_water == true` (mực nước ruộng `3–5 cm`, tối đa `5 cm` theo `QĐ 4043` 1.4b) → giúp ổn định tiểu khí hậu tán lúa `[chưa xác minh mức hạ nhiệt °C]`.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`khan` – Nắng nóng `>= 35 °C` lúc `lam_dong` / `tro_bong`, nhất là khi `RH2M >= 85%`):** Giữ mực nước ngọt **3–5 cm (tối đa 5 cm theo `QĐ 4043` 1.4b & `ST145`)** liên tục để giữ ẩm mát tán lá; không rút cạn ruộng, không phun xịt buổi sáng 8–12 giờ. *Lời nông dân:* *"Mấy bữa tới nắng gắt từ 35 độ trở lên ngay lúc lúa trổ bông (nhất là lúc trời oi ẩm) rất dễ làm điếc hạt phấn gây lép trắng. Bà con giữ đều 3–5 phân nước ngọt trong ruộng cho mát gốc mát bông và tuyệt đối không xịt gì buổi sáng lúc lúa phơi màu."*
   - **Phương án 2 (`theo_doi` – Nắng nóng lúc mạ/đẻ nhánh):** Châm nước nông 2–3 cm giữ ẩm mát rễ nếu mặt đất khô nứt. *Lời nông dân:* *"Trời bắt đầu nắng gắt trên 35 độ lúc lúa còn non. Bà con châm nước xâm xấp 2–3 cm cho đất mát rễ, tránh để ruộng khô nứt nhé."*
   - **Bỏ qua:** Nếu ruộng đang có 3–5 cm nước ngọt ổn định và `T2M_MAX < 34 °C`, hoặc đang vào pha rút nước chín hoàn toàn (7–10 ngày cuối trước cắt).
5. **Giải quyết xung đột đa chỉ số:** Nếu `heat_days_35c >= 1 ngày` lúc `tro_bong` cần nước hạ nhiệt, nhưng `salinity_forecast_max >= 1,0‰` (`Chi cục TT&BVTV TP Cần Thơ 2026`): **CHẶN lấy nước mặn**, giữ tối đa lượng nước ngọt hiện có trong ruộng + đóng chặt bọng (không xả bớt hay rút nước), thà chịu hơi nóng còn hơn đưa mặn vào làm hại bông.
6. **Nguồn trích dẫn uy tín:** `QĐ 18/2021/QĐ-TTg Điều 5, 47` (`> 35 °C`, `>= 3 ngày`); `Jagadish et al. (2007 [tóm tắt]` – `>= 33,7 °C <= 1 giờ` lúc phơi màu; `Satake & Yoshida 1978` chưa đọc toàn văn bản gốc); `Weerakoon et al. (2008 [tóm tắt]` – nâng mức rủi ro khi `RH2M >= 85%`); `QĐ 4043/QĐ-BNNMT` mục 1.4b (`<= 5 cm`); `knowledge.sample.json` (`heat_threshold_c = 35`).

#### A.4. `T2M_MIN` (Rét / Lạnh ban đêm bất thường)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Nhiệt độ tối thiểu ngày (`T2M_MIN`). Theo IRRI, lúa mẫn cảm lạnh ở ngưỡng `< 15–18 °C` (giai đoạn mạ & phân hóa đòng) và `< 18–20 °C` (giai đoạn trổ bông, gây lép hạt vì không tung phấn). Tại ĐBSCL ít khi xuống `< 15 °C`, nhưng ngưỡng `T2M_MIN <= 18–20 °C` vào đêm gió bấc tháng 12–1 cộng `RH2M > 90%` vừa gây chậm phát triển vừa là ổ kích phát **đạo ôn**.
   - *Quy đổi nông dân:* "Đêm trở lạnh gió bấc xuống dưới 18–20 độ".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Giá trị `T2M_MIN` | Tác động chính |
   | :--- | :--- | :--- |
   | **Bình thường** | `21–26 °C` | Sinh trưởng thuận lợi |
   | **Theo dõi** (`theo_doi`) | `19–20,9 °C` (hoặc biên độ ngày–đêm `T2M_MAX - T2M_MIN >= 10 °C` `[chưa xác minh]`) | Sương mù nhiều, dễ phát sinh nấm đạo ôn (nếu `RH2M > 90%`) |
   | **Chuẩn bị** (`chuan_bi`) | `18–19,9 °C` trong `tro_bong` hoặc `16–18 °C` ở `nay_mam` / `lam_dong` | Chậm ra lá/đẻ nhánh, nguy cơ đạo ôn lá & cổ bông cao |
   | **Khẩn** (`khan`) | **`< 18 °C` tại `tro_bong`** (tối đa `< 18–20 °C`) hoặc **`< 15 °C` tại `nay_mam` / `lam_dong`** | Lép phấn do lạnh, chết rét mạ (với giống mẫn cảm) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `T2M_MIN <= 20–22 °C` **AND** `T2M` trung bình `20–28 °C` **AND** `RH2M > 90%` **AND** `days_in_condition >= 3 ngày` `[chưa xác minh]` → kích hoạt cảnh báo **`disease_risk.dao_on = khan`** (xem Nhóm F).
   - `T2M_MIN < 18 °C` **AND** `stage == "nay_mam"` **AND** ruộng khô cạn → dễ chết mạ.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` / `khan` – Đêm lạnh ở `nay_mam` / `tro_bong`):** Dâng nhẹ mực nước ngọt ấm gốc (2–3 cm với mạ đã cứng; 4–5 cm với lúa đang làm đòng/trổ nếu nguồn nước ngọt); **ngưng bón phân đạm** khi trời lạnh ẩm. *Lời nông dân:* *"Mấy đêm tới gió bấc lạnh dưới 18–20 độ, bà con giữ mực nước ổn định trên ruộng cho ấm gốc, ngưng rải phân đạm và sáng ra nhớ thăm kỹ coi có chớm đốm đạo ôn không."*
   - **Bỏ qua:** Khi `T2M_MIN >= 21 °C` và trời không sương mù kéo dài.
5. **Giải quyết xung đột đa chỉ số:** Trời lạnh ở `nay_mam` cần giữ nước ấm gốc nhưng ruộng mới sạ 1–5 ngày chưa bén rễ: **không ngập sâu tràn đọt mạ** (chỉ giữ bùn no ẩm ban ngày, ngập rất nhẹ vào rãnh nếu rét đậm `< 15 °C`).
6. **Nguồn trích dẫn uy tín:** IRRI Rice Knowledge Bank (ngưỡng rét mạ/đòng `< 15–18 °C`, trổ bông `< 18–20 °C`); Cục BVTV (ngưỡng nhiệt độ 20–28 °C và chênh lệch ngày đêm phát sinh đạo ôn).


---

### Nhóm B: Nước, Mưa & Ẩm

#### B.1. `water_deficit_7d` & Hệ số nhu cầu nước `Kc` theo giai đoạn
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* `water_deficit_7d = max(0, sum_7d(ET₀ × Kc − Mưa))` tính bằng **mm/7 ngày** (`ET₀` theo Hargreaves FAO-56 eq. 52 từ `T2M_MAX`, `T2M_MIN`, `T2M`; dữ liệu POWER trễ ~3 ngày). Hệ số `Kc` lúa nước theo **FAO-56** (`Bảng 12`, và `Bảng 14` cho lúa ngập ẩm gió nhẹ–vừa): `Kc_ini = 1,05`, `Kc_mid = 1,20`, `Kc_end = 0,90–0,60` (bảng chuẩn `Bảng 14` lúa ngập ẩm dùng `0,90`; `Bảng 11` thời gian 4 pha `30 / 30 / 60–80 / 30` ngày, `h = 1,0 m`); mẫu config repo (`knowledge.sample.json`) dùng `0 NSG: 1.05`, `40 NSG: 1.20`, `75 NSG: 0.90` `[chưa xác minh hiệu chỉnh cho từng giống ĐBSCL]`.
   - *Bảng tham chiếu `Kc` theo 5 giai đoạn sinh trưởng trong ruộng:*
     | Giai đoạn | `nay_mam` (0–9 NSG) | `de_nhanh` (10–39 NSG) | `lam_dong` (40–59 NSG) | `tro_bong` (60–74 NSG) | `chin` (75–95+ NSG) |
     | :--- | :--- | :--- | :--- | :--- | :--- |
     | **Giá trị `Kc` (FAO-56 / mẫu repo)** | `1,05` (`Bảng 12, 14`) | `1,05 -> 1,20` | `1,20` (`Bảng 12, 14`) | `1,20` | `0,90–0,60` (`Bảng 12`; lúa ngập ẩm `0,90` `Bảng 14`) |
   - *Quy đổi nông dân:* Không dùng `ET₀`, `Kc`; diễn đạt là **"lượng nước hụt do nắng bốc hơi trừ đi lượng mưa trong 7 ngày qua (tương đương mấy phân nước mặt ruộng bị rút bớt)"** (ví dụ `20 mm` = 2 phân nước).
2. **Bảng ngưỡng 4 mức (chiều TĂNG thiếu hụt & chiều GIẢM dư ẩm):**
   | Mức độ | Chiều TĂNG (`water_deficit_7d` dương cao — Thiếu nước) | Chiều GIẢM (`water_deficit_7d == 0` kèm mưa thừa) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `< 10–15 mm/7 ngày` `[chưa xác minh]` | `0 mm` (mưa cân bằng nhu cầu, không ngập sâu) | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `15–19,9 mm/7 ngày` `[chưa xác minh]` | `0 mm` kèm mưa 2–3 ngày liên tiếp | `de_nhanh`, `chin` |
   | **Chuẩn bị** (`chuan_bi`) | **`>= 20 mm/7 ngày`** `[chưa xác minh]` (theo `catalog.json`: kích hoạt việc `cho_nuoc`) | `0 mm` kèm tổng mưa vượt chuẩn `> 50–80 mm/7 ngày` `[chưa xác minh]` | `lam_dong`, `tro_bong` |
   | **Khẩn** (`khan`) | **`>= 30–35 mm/7 ngày`** `[chưa xác minh]` kèm `field_water == false` tại `lam_dong` / `tro_bong` | `0 mm` kèm mưa dầm ngập sâu `> 100 mm/7 ngày` `[chưa xác minh]` tại `nay_mam` / `chin` | `lam_dong`, `tro_bong` (thiếu); `nay_mam`, `chin` (thừa) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `water_deficit_7d >= 20 mm` **AND** `stage IN ["lam_dong", "tro_bong"]` **AND** `salinity_forecast_max < 1,0‰` → `cho_nuoc` mức `chuan_bi`/`khan`.
   - `water_deficit_7d >= 20 mm` **AND** `stage == "de_nhanh"` (25–39 NSG, cửa sổ rút nước AWD) **AND** không có mặn/đạo ôn → **KHÔNG báo thiếu nước**; đây là thời điểm thuận lợi rút khô AWD.
   - `water_deficit_7d >= 20 mm` **AND** `salinity_forecast_max >= 1,0‰` (tại `lam_dong`/`tro_bong`, `Chi cục TT&BVTV TP Cần Thơ 2026`) → kích hoạt `khan` ĐÓNG CỐNG, CẤM bơm nước mặn.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi`/`khan` – Thiếu nước `>= 20 mm` khi nguồn ngọt `< 1,0‰` ngoài kỳ AWD/rút nước chín):** Bơm cấp nước ngọt **3–5 cm** (tối đa `5 cm` theo `QĐ 4043` 1.4b). *Lời nông dân:* *"Bảy ngày nay trời nắng gắt bốc hơi nhiều, ruộng hụt khoảng 2 phân nước rồi. Nước ngoài sông còn ngọt thì bà con châm vô lại 3–5 phân kẻo lúa đòng/trổ bị khát."*
   - **Bỏ qua (Skip):** Đang trong kỳ rút khô giữa vụ `de_nhanh` (25–39 NSG), hoặc đang rút nước 7–15 ngày cuối trước cắt (`chin`), hoặc thực địa mặt ruộng vẫn còn 3–5 cm nước.
5. **Giải quyết xung đột đa chỉ số:** `water_deficit_7d >= 20 mm` báo hụt nước nhưng **ruộng đang còn 4 cm nước trên mặt** (do nông dân mới bơm hôm qua mà dữ liệu POWER trễ 3 ngày): luôn nhắc nông dân nhìn mực nước thực tế/ống AWD trước khi mở máy bơm.
6. **Nguồn trích dẫn uy tín:** `FAO-56` Irrigation and Drainage Paper (Hargreaves eq. 52 `ET₀`; `Bảng 11, 12, 14` hệ số `Kc` lúa nước); `QĐ 4043/QĐ-BNNMT` mục 1.4b (giữ nước `3–5 cm` lúc `lam_dong`/`tro_bong`); `Chi cục TT&BVTV TP Cần Thơ (2026)` (`< 1,0‰`); `catalog.json` (`>= 20 mm` `[chưa xác minh]`) & `weather.py`.

#### B.2. `rain_10d` & `PRECTOTCORR` (Lượng mưa 10 ngày & Mưa ngày so với trung bình)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Tổng lượng mưa 10 ngày gần nhất (`rain_10d`, mm) đối chiếu với chuẩn trung bình nhiều năm (`normal`), kết hợp mưa ngày (`PRECTOTCORR`) từ NASA POWER/IMERG. Phản ánh cả **hạn giữa vụ** (chiều giảm so với `normal`) và **mưa bão/ngập úng** (chiều tăng đột biến).
   - *Quy đổi nông dân:* Không nói `IMERG`; nói là **"tổng lượng mưa 10 ngày qua ít hay nhiều hơn hẳn mọi năm (tính bằng phân/ly nước mưa)"**.
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Chiều GIẢM (Khô hạn bất thường) | Chiều TĂNG (Mưa lớn / Ngập úng bất thường) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `70–130%` so với `normal` `[chưa xác minh]` | `70–130%` so với `normal` `[chưa xác minh]` | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `< 50–70% normal` `[chưa xác minh]` trong mùa mưa | `> 130–180% normal` `[chưa xác minh]` hoặc `PRECTOTCORR >= 30 mm/ngày` `[chưa xác minh]` | `de_nhanh`, `lam_dong` |
   | **Chuẩn bị** (`chuan_bi`) | `< 30% normal` kéo dài `>= 10 ngày` ("hạn bà chằn" Hè Thu) `[chưa xác minh]` | **`rain_10d >= 100–150 mm`** `[chưa xác minh]` hoặc **mưa to `50–100 mm/24 giờ`** (`QĐ 18/2021 Điều 5 khoản 17`) | `nay_mam`, `lam_dong`, `chin` |
   | **Khẩn** (`khan`) | Không mưa `>= 14–20 ngày` `[chưa xác minh]` kèm `water_deficit_7d >= 30 mm` `[chưa xác minh]` lúc đòng/trổ | **Mưa rất to `> 100 mm/24 giờ`** (`QĐ 18/2021 Điều 5 khoản 17`) hoặc `rain_10d > 200 mm` `[chưa xác minh]` gây ngập đọt mạ/đổ ngã lúa chín | `nay_mam` (ngập), `tro_bong` (rửa phấn), `chin` (nảy mầm) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `PRECTOTCORR >= 30–50 mm/ngày` **AND** `WS2M` gió mạnh **AND** `stage IN ["de_nhanh", "lam_dong"]` → kích hoạt nguy cơ **bạc lá vi khuẩn (`bac_la`)**.
   - `rain_10d` cao ở vùng mặn (Trà Cú) lúc chuẩn bị sạ (`truoc_vu`) → cơ hội vàng **rửa mặn/rửa phèn tự nhiên** không tốn dầu bơm.
   - `rain_10d` quá thấp giữa mùa mưa (hạn bà chằn Hè Thu) **AND** `salinity_forecast_max >= 1,5‰` → mặn xâm nhập sâu sớm ngoài dự kiến.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`khan` – Mưa cực lớn tại `nay_mam` hoặc `chin`):** Khẩn trương khơi rãnh, mở bọng tháo nước mặt (hoặc bơm tiêu nếu có đê bao); **hoãn rải phân, hoãn phun thuốc**. *Lời nông dân:* *"Mưa dồn dập mấy ngày qua vượt xa mọi năm, bà con khơi rãnh rút bớt nước kẻo ngập chết mạ hoặc sập lúa chín, và khoan rải phân kẻo trôi sạch."*
   - **Phương án 2 (`chuan_bi` – Hạn giữa vụ mưa hụt sâu `< 30%` mọi năm):** Tranh thủ bơm bổ sung nếu nước sông còn ngọt (`< 1,0–1,5‰`), dừng rút nước AWD nếu lúa sắp bước vào `lam_dong`. *Lời nông dân:* *"Mưa dạo này hụt nhiều so với mọi năm, ruộng dễ thiếu nước. Nếu nước sông còn ngọt (dưới 1–1,5 phần ngàn), bà con tranh thủ bơm dặm giữ ẩm và tạm khoan rút phơi ruộng nếu lúa sắp làm đòng."*
   - **Bỏ qua:** Mưa vừa đủ cấp ẩm mà mực nước ruộng vẫn dưới 5 cm và chưa ngập đọt mạ.
5. **Giải quyết xung đột đa chỉ số:** Nếu `rain_10d` lớn (vệ tinh báo mưa to) nhưng **mực nước thực tế ngoài đồng lại cạn** (do mưa dông cục bộ lệch ô lưới 0,5° của NASA POWER): **luôn lấy kiểm tra mực nước thực tế tại ruộng làm chuẩn** trước khi quyết định mở bọng tháo hay bơm thêm.
6. **Nguồn trích dẫn uy tín:** `QĐ 18/2021/QĐ-TTg Điều 5 khoản 17` (mưa to `50–100 mm/24 giờ`, mưa rất to `> 100 mm/24 giờ`); Đài KTTV khu vực Nam Bộ (hạn bà chằn); Cục BVTV (mưa giông kích phát bạc lá & lem lép hạt); `weather.py` `[chưa xác minh ngưỡng phần trăm & rain_10d]`.

#### B.3. `rain_onset`, `rain_onset_lag_days`, `rain_onset_15d_prob` (Ngày vào mùa mưa & Xác suất)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Trong `climate.py` & `rules.sample.json`, `rain_onset` theo chuẩn Đài KTTV khu vực Nam Bộ (`SGGP 2020`, `Tuổi Trẻ 2025 [toàn văn]`) là ngày đầu tiên trong cửa sổ `[01/04 – 30/09]` có **mưa ngày `> 5 mm`, tổng lượng mưa `10 ngày` tiếp theo `> 50 mm` với ít nhất `5` ngày mưa và không có đoạn khô hạn liên tiếp `> 5 ngày`**. **QUY ƯỚC DẤU REPO:** `rain_onset_lag_days = now_doy - normal_doy` → **DƯƠNG (`> 0`) = Mùa mưa đến TRỄ hơn mọi năm**; **ÂM (`< 0`) = Mùa mưa đến SỚM hơn mọi năm**. `rain_onset_15d_prob` (%) là xác suất mùa mưa bắt đầu trong 15 ngày tới (dựa trên tối đa **30 năm** dữ liệu mưa vệ tinh IMERG theo `CLIMATE_YEARS = 30` trong `run_day.py`, hoặc **10 năm** khi fallback sang dữ liệu NASA POWER; trả `None` sau khi đã vào mùa mưa).
   - *Quy đổi nông dân:* "Ngày bắt đầu mùa mưa thực thụ tới sớm/trễ hơn mọi năm X ngày" và "Khả năng trong nửa tháng tới có mưa lớn rửa mặn để sạ được hay chưa (X trên 10 lần)".
2. **Bảng ngưỡng 4 mức (áp dụng chủ yếu cho `truoc_vu` Hè Thu & vùng nước trời/mặn Trà Cú):**
   | Mức độ | Chiều TĂNG `rain_onset_lag_days > 0` (Mưa đến TRỄ) | Chiều GIẢM `rain_onset_lag_days < 0` (Mưa đến SỚM) | `rain_onset_15d_prob` |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `-7 đến +7 ngày` `[chưa xác minh]` | `-7 đến 0 ngày` `[chưa xác minh]` | `>= 60–70%` `[chưa xác minh]` (khi gần tới tiết lập hạ) |
   | **Theo dõi** (`theo_doi`) | Trễ `+8 đến +14 ngày` `[chưa xác minh]` | Sớm `-14 đến -8 ngày` (cảnh báo mưa trái mùa dễ sạ hụt) `[chưa xác minh]` | `40–59%` |
   | **Chuẩn bị** (`chuan_bi`) | Trễ **`>= +15 ngày`** `[chưa xác minh]` → chậm tiến độ rửa mặn Hè Thu | Sớm `< -15 ngày` + mưa giả đầu mùa (sau đó khô hạn lại) | `>= 70–80%` (chuẩn bị làm đất, vệ sinh cống mương đón mưa rửa mặn) |
   | **Khẩn** (`khan`) | Trễ **`>= +25–30 ngày`** `[chưa xác minh]` kèm `salinity_forecast_max >= 2,0‰` | Mưa đầu mùa tới quá sớm ngay lúc đang phơi/gặt cuối Đông Xuân muộn (`chin`) | `< 30%` khi đã quá lịch sạ Hè Thu bình thường → **khẩn cấp HOÃN sạ** |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `stage == "truoc_vu"` (vụ Hè Thu vùng Trà Cú) **AND** `rain_onset == None` **AND** `rain_onset_15d_prob < 40%` **AND** `salinity_forecast_max >= 2,0‰` → **CẤM xuống giống Hè Thu sớm** vì chưa đủ mưa rửa mặn.
   - `rain_onset` vừa xảy ra **AND** `salinity_forecast_max < 1,0‰` → kích hoạt khẩn trương quy trình rửa mặn/làm đất & sạ đồng loạt né rầy.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – `rain_onset_15d_prob >= 70%`, mặn ngoài sông bắt đầu giảm):** Cày xới mặt đất phơi ải sẵn, nạo vét mương phèn để khi mưa thật xuống là ém nước rửa mặn/phèn thoát đi ngay; ngâm ủ giống khi mưa đã ổn định và kênh có nước ngọt `< 1,0‰`. *Lời nông dân:* *"Nửa tháng tới khả năng cao (trên 7 phần 10) sẽ bắt đầu mùa mưa thật. Bà con cày xới đất sẵn, dọn mương thông thoáng để đón mưa rửa phèn mặn rồi mới ngâm giống xuống sạ."*
   - **Phương án 2 (`khan` – Mùa mưa trễ `>= 15–30 ngày`, xác suất 15 ngày tới thấp `< 30–40%`):** **HOÃN xuống giống Hè Thu**, tuyệt đối không sạ khô chạy theo vài cơn mưa rào đầu mùa giả tạo. *Lời nông dân:* *"Mùa mưa năm nay tới trễ và 15 ngày tới khả năng mưa đều còn thấp. Bà con khoan xuống giống vội, đừng thấy một hai cơn mưa dông đầu mùa mà sạ khô kẻo hụt nước chết giống."*
   - **Bỏ qua:** Đã qua ngày vào mùa mưa thực thụ (`rain_onset != None`), hoặc ruộng ở vùng chủ động nước ngọt hoàn toàn quanh năm không phụ thuộc nước trời.
5. **Giải quyết xung đột đa chỉ số:** Có 1 cơn mưa chuyển mùa cục bộ lớn (nhưng 10 ngày tiếp theo khô hạn hoàn toàn nên chưa đạt chuẩn vào mùa mưa thật) và `salinity_forecast_max >= 2,0‰`: ưu tiên **chỉ xuống giống khi CẢ mưa thật ổn định (`rain_onset` đạt chuẩn) VÀ nước mặn đất/kênh đã rửa xuống `< 1,0–1,5‰`**, không sạ theo mưa đơn lẻ đầu mùa.
6. **Nguồn trích dẫn uy tín:** Đài KTTV khu vực Nam Bộ (`SGGP 2020`, `Tuổi Trẻ 2025 [toàn văn]` – ngày vào mùa mưa: mưa ngày `> 5 mm`, 10 ngày tiếp theo `> 50 mm` với `>= 5` ngày mưa và không quá `5` ngày khô liên tiếp); `QĐ 4043/QĐ-BNNMT` / CLRRI (lịch xuống giống ĐBSCL); `pipeline/indices/climate.py`.


#### B.4. `field_water` (Trạng thái có nước mặt trên ruộng từ ảnh quang học & radar)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Giá trị `true` (có nước mặt) / `false` (mặt đất khô/ẩm không đọng nước), hoặc `null` (`confidence = "thap"`) khi lúa giao tán che kín mặt ruộng (`ndvi >= 0.70` hoặc radar `VH >= -14.0 dB` `[chưa xác minh]`) hoặc ảnh quá cũ (`> 30 ngày`). Xác định trên ảnh quang học HLS theo `Xiao et al. (2005 [toàn văn])` (`LSWI + 0.05 >= EVI` hoặc `>= NDVI`, kết hợp điều kiện lọc nền `Zhao et al. 2026 [toàn văn]`: `EVI <= 0.35`, `LSWI > 0.05`) và radar Sentinel-1 (`VH <= -20.0 dB` `[chưa xác minh]`). Đối với ruộng nhỏ `< 0.5 ha` hoặc `< 3` ô ảnh bên trong, hệ thống dùng `measure_scope = "cum_ruong"` (~120 m, "kiểm theo cánh đồng").
   - *Quy đổi nông dân:* Không dùng chữ `LSWI`, `HLS`, `NDVI`; nói là **"hình ảnh từ trên cao thấy mặt ruộng đang có nước hay đã cạn"** (kèm ghi chú "chỉ là nước hay khô, chưa đo được độ sâu bao nhiêu phân" và "khi lúa đã xanh rậm rạp thì hình không soi thấu xuống gốc được nữa, bà con tự nhìn ống đo").
2. **Bảng ngưỡng 4 mức (theo giai đoạn & sự kiện chuyển trạng thái `water_up` / `water_down`):**
   | Mức độ | Trường hợp `field_water == false` (Cạn / Khô mặt) | Trường hợp `field_water == true` (Có nước mặt / Ngập) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `false` trong `truoc_vu` phơi ải, `nay_mam` (1–6 NSG), `de_nhanh` (25–39 NSG rút AWD), `chin` (7–15 ngày cuối) | `true` (ngập nông 2–5 cm) ở `nay_mam` (7–10 NSG), `de_nhanh` (lúc bón phân), `lam_dong`, `tro_bong` | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `false` kéo dài 3–5 ngày ở đầu `de_nhanh` ngoài lịch AWD | `true` sớm ngay sau gieo sạ 1–5 NSG (nghi ngờ vũng đọng/mưa) | `nay_mam`, `de_nhanh` |
   | **Chuẩn bị** (`chuan_bi`) | `false` kéo dài `>= 3–5 ngày` `[chưa xác minh]` kèm `water_deficit_7d >= 20 mm` tại `lam_dong` | `true` kéo dài liên tục suốt `de_nhanh` không có nhịp `water_down` (chưa thực hiện AWD) | `lam_dong`, `de_nhanh` |
   | **Khẩn** (`khan`) | `false` kéo dài tại `lam_dong`/`tro_bong` (khi `field_water` còn soi được) | `true` + tín hiệu ngập sâu (`VH` rất thấp) ngay tại **`nay_mam` 0–5 NSG** (thối giống) hoặc **`chin` sát gặt** (ngã mọc mầm) | `nay_mam`, `lam_dong`, `tro_bong`, `chin` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `field_water == false` **AND** `stage == "de_nhanh"` (25–39 NSG) **AND** kéo dài `>= 3 ngày` → xác nhận đã thực hiện rút nước AWD (`water_down` trong `season_events`).
   - `field_water == null` (`ndvi >= 0.70`) **AND** `water_deficit_7d >= 20 mm` → nhắc nông dân kiểm tra mực nước trực tiếp trong ống AWD/gốc lúa, không phỏng đoán.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` / `khan` – Mất nước ngoài lịch AWD tại `lam_dong` / `tro_bong`):** Đo độ mặn ngoài sông; nếu `< 1,0–1,5‰` thì bơm cấp ngay 3–5 cm. *Lời nông dân:* *"Nhìn từ trên cao thấy mặt ruộng đã cạn khô lúc lúa sắp làm đòng/trổ. Bà con ra đồng ngó lại gốc, nếu ngoài sông nước còn ngọt dưới 1 phần ngàn thì bơm vô giữ 3–5 phân nước ngay."*
   - **Phương án 2 (`khan` – Ngập mặt ngay lúc mới sạ `0–5 NSG` hoặc sắp cắt `chin`):** Mở bọng khơi rãnh rút cạn nước mặt ngay. *Lời nông dân:* *"Ruộng vừa sạ hoặc sắp gặt mà bị ngập nước mặt rồi. Bà con mở bọng khơi rãnh tháo cạn nước ra liền để khỏi thúi mầm hay ngã lúa đổ hạt."*
   - **Bỏ qua:** Khi `field_water == false` nằm đúng cửa sổ rút khô giữa vụ (25–39 NSG) chưa quá 7–10 ngày hoặc giai đoạn rút nước trước thu hoạch.
5. **Giải quyết xung đột đa chỉ số:** Nếu `field_water == false` (radar báo khô) nhưng ở vùng ruộng nhỏ `measure_scope == "cum_ruong"` và nông dân đã bơm nước riêng ruộng nhà mình hôm qua (ảnh vệ tinh 6–12 ngày mới quét 1 lần): **tin mực nước thực tế tại ruộng nhà nông dân**, hệ thống đánh dấu "kiểm theo cánh đồng".
6. **Nguồn trích dẫn uy tín:** `Xiao et al. (2005 [toàn văn]` – công thức `LSWI + 0.05 >= EVI` / `>= NDVI`); `Zhao et al. (2026 [toàn văn]` – `EVI <= 0.35`, `LSWI > 0.05`); `QĐ 4043/QĐ-BNNMT` mục 1.4a–b (không ngập 1–6 NSG, chuẩn AWD); `pipeline/indices/water.py` & `rules.sample.json` (`canopy_ndvi = 0.7`, `flood_vh_db = -20.0`, `green_vh_db = -14.0` `[chưa xác minh]`).

#### B.5. `soil_moisture_anomaly` (Dị thường ẩm đất tầng mặt vùng rộng)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Độ lệch phần trăm **ẩm đất tầng rễ (`SM_ROOTZONE`)** từ vệ tinh SMAP L4 (ô lưới **9 km**, đối chiếu `climate.py` và `run_day.py`): `100 * (now - normal) / normal` (%). **QUY ƯỚC DẤU REPO:** **ÂM (`< 0%`) = Khô hơn trung bình nhiều năm**; **DƯƠNG (`> 0%`) = Ẩm/ướt hơn trung bình nhiều năm**. Vì điểm ảnh 9 km rất thô, repo **LUÔN gán `confidence == "thap"`** ("cả vùng, không riêng ruộng nhà mình").
   - *Quy đổi nông dân:* Không dùng chữ `SMAP`; diễn đạt là **"độ ẩm đất cả vùng rộng quanh xã mình đang khô hay ướt hơn hẳn mọi năm"** (nhấn mạnh đây là xu thế cả vùng, ruộng nhà mình có bơm riêng vẫn khác).
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Chiều GIẢM (`soil_moisture_anomaly < 0` — Vùng khô hơn) | Chiều TĂNG (`soil_moisture_anomaly > 0` — Vùng ướt hơn) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `-10% đến +10%` `[chưa xác minh]` | `-10% đến +10%` `[chưa xác minh]` | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `-20% đến -11%` `[chưa xác minh]` | `+11% đến +25%` `[chưa xác minh]` | `truoc_vu`, `de_nhanh` |
   | **Chuẩn bị** (`chuan_bi`) | `-35% đến -21%` `[chưa xác minh]` (vùng bắt đầu thiếu ẩm/khô hạn cục bộ) | `+26% đến +45%` `[chưa xác minh]` (nền đất cả vùng no nước, khó rút cạn AWD) | `lam_dong`, `chin` |
   | **Khẩn** (`khan`) | **`< -35%` kéo dài** `[chưa xác minh]` kèm `water_deficit_7d >= 25 mm` và `salinity_forecast_max` tăng | **`> +45%` kéo dài** `[chưa xác minh]` kèm mưa lớn (nguy cơ úng ngập diện rộng toàn vùng) | `lam_dong`, `tro_bong` (khô); `nay_mam`, `chin` (ướt) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `soil_moisture_anomaly <= -25%` `[chưa xác minh]` **AND** `water_deficit_7d >= 20 mm` **AND** `salinity_forecast_max >= 1,5‰` → cảnh báo **hạn – mặn kép quy mô vùng**, nguy cơ tranh chấp nguồn nước ngọt kênh nội đồng → ưu tiên trữ nước ngọt sớm hơn 1 nhịp.
   - `soil_moisture_anomaly >= +30%` `[chưa xác minh]` **AND** `stage == "chin"` → nền đất toàn vùng nhão ướt, máy gặt dễ lún → nhắc rút nước sớm ở mốc 12–15 ngày trước gặt.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – Vùng khô hơn nhiều năm `<= -21%`):** Chủ động kiểm tra mực nước mương trữ nội đồng, không rút khô AWD quá sâu và hạn chế xả nước bừa bãi. *Lời nông dân:* *"Đất cả vùng quanh đây đang khô hơn mọi năm khá nhiều. Bà con giữ kỹ nước trong ruộng và mương nhà mình, tránh tháo bỏ nước ngọt uổng phí."*
   - **Bỏ qua hành động trực tiếp:** Không bao giờ dùng riêng chỉ số này để ra lệnh bơm hay tháo nước trên từng thửa ruộng cụ thể vì `confidence` luôn là `thap`.
5. **Giải quyết xung đột đa chỉ số:** Nếu `soil_moisture_anomaly = -30%` (vùng khô) nhưng `field_water == true` và ruộng có đê bao bơm chủ động đủ nước: **luôn ưu tiên tình trạng nước thực tế tại ruộng** (`field_water` và thăm đồng); chỉ dùng độ ẩm đất vùng làm cảnh báo nền về áp lực nguồn nước chung.
6. **Nguồn trích dẫn uy tín:** NASA SMAP L4 Soil Moisture; `pipeline/indices/weather.py` & `docs/02-nghien-cuu/du-lieu-nasa-field-shift.md` (`9 km`, luôn `confidence == "thap"`) `[chưa xác minh các mốc phần trăm]`.

#### B.6. `upland_water_stress` (Chỉ số khô hạn cây màu trên cạn — CHỈ DÀNH CHO CÂY MÀU / KHÔNG DÙNG CHO LÚA)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Trích xuất từ NASA ECOSTRESS ESI (Evaporative Stress Index, độ phân giải **70 m**, thang `0.0–1.0`). **QUY TẮC CỨNG CỦA HỆ THỐNG (`ecostress.py`):** Khi `rice == true` (`crop == "lua"`), hệ thống **BẮT BUỘC trả `null`** với lý do ghi rõ *"ruộng đang trồng lúa nước; ảnh nhiệt chủ yếu đo mặt nước nên không dùng cho lúa"*. Chỉ số này **CHỈ kích hoạt khi nông hộ chuyển vụ sang cây màu (`dau_xanh`, `bap`)** trong giai đoạn chuyển đổi đất nghỉ `sau_gat` / luân canh.
   - *Quy đổi nông dân:* Không nói `ECOSTRESS`, `ESI`; nói là **"mức độ héo nóng, thiếu nước của cây đậu/bắp trên ruộng gò (đo bằng độ mát của lá cây từ trên cao; chỉ đo cho đậu/bắp chứ không dùng cho ruộng lúa nước)"**.
2. **Bảng ngưỡng 4 mức (áp dụng riêng cho `crop IN ["dau_xanh", "bap"]`):**
   | Mức độ | Giá trị `upland_water_stress` (0–1, càng thấp càng hạn) | Ý nghĩa sinh lý cây màu | Giai đoạn mẫn cảm (đậu xanh / bắp) |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `0,75 – 1,00` | Cây màu đủ ẩm, lá thoát hơi mát bình thường | Toàn vụ màu |
   | **Theo dõi** (`theo_doi`) | `0,50 – 0,74` | Bắt đầu chớm thiếu ẩm nhẹ (cần chuẩn bị tưới) | Nảy mầm – sinh trưởng thân lá |
   | **Chuẩn bị** (`chuan_bi`) | `0,25 – 0,49` | Stress nước rõ rệt, cần tưới bổ sung sớm trong 1–2 ngày | Ra hoa, trổ cờ, vô trái/bắp |
   | **Khẩn** (`khan`) | **`0,00 – 0,24`** | Khô hạn gay gắt, cây màu héo nặng nguy cơ rụng hoa/lép trái | Ra hoa – làm hạt đậu xanh / trổ cờ – phun râu bắp |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `crop == "lua"` → **LUÔN BỎ QUA (`null`)**, không kích hoạt bất kỳ cảnh báo nào từ `upland_water_stress`.
   - `crop IN ["dau_xanh", "bap"]` **AND** `upland_water_stress < 0.50` **AND** `water_deficit_7d >= 15–20 mm` `[chưa xác minh]` **AND** `salinity_forecast_max < 1,0‰` → kích hoạt tưới rãnh/tưới phun cho cây màu.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` / `khan` – Khi trồng đậu xanh/bắp và chỉ số `< 0,50`):** Tưới rãnh thấm hoặc tưới phun nhẹ vào sáng sớm/chiều mát, giữ mặt luống ẩm ráo không đọng ngập rãnh quá 24 giờ; phủ rơm giữ ẩm gốc. *Lời nông dân:* *"Ruộng đang trồng đậu xanh/bắp có dấu hiệu lá bị nóng thiếu nước. Bà con tranh thủ bơm nước vô rãnh cho thấm ẩm gốc rồi tháo bớt nước thừa ra vào sáng sớm hoặc chiều mát, kết hợp tủ rơm giữ ẩm."*
   - **Bỏ qua:** Khi đang trồng lúa (`crop == "lua"`), hoặc khi vừa có mưa đủ ẩm mặt luống (`rain_10d` cao).
5. **Giải quyết xung đột đa chỉ số:** Nếu ảnh ECOSTRESS cho giá trị thấp `< 0.5` ngay sau ngày nông dân mới tưới rãnh tối hôm qua hoặc vào ngày có mây che nhẹ làm sai lệch ảnh nhiệt (`confidence == "thap"`): **kiểm tra độ ẩm đất dưới tầng rễ 5–10 cm trên luống màu trước khi tưới tiếp** để tránh ngập úng rễ đậu/bắp.
6. **Nguồn trích dẫn uy tín:** NASA ECOSTRESS ESI product guide (`0.75–1.00` optimal, `0.50–0.75` moderate, `0.25–0.50` elevated, `0.00–0.25` severe stress); `pipeline/indices/ecostress.py` (rule trả `None` cho ruộng lúa).


---

### Nhóm C: Xâm nhập mặn & Triều cường (`salinity_forecast_max`)

#### C.1. `salinity_forecast_max` (Độ mặn dự báo cực đại nguồn nước vùng ven biển ĐBSCL)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Giá trị độ mặn dự báo cao nhất (‰ hay g/l) trên nhánh sông/cống chính trong kỳ triều cường (từ bản tin Viện KHTL miền Nam SIWRR / Đài KTTV Nam Bộ). Trong `catalog.json`, hệ thống **tự động ghim cảnh báo mặn lên đầu màn hình khi `salinity_forecast_max >= 1,0‰`** (`pinned_salinity_from = 1.0`). Xét cả **chiều TĂNG** (mặn lấn sâu theo triều rằm/mùng 1) và **chiều GIẢM** (nước ngọt về sớm nhờ mưa/xả lũ giúp rửa mặn).
   - *Quy đổi nông dân:* Dùng đơn vị **"phần ngàn"** thay cho ‰ (ví dụ `1,5‰` đọc là *"1 phần ngàn rưỡi"*, `2‰` đọc là *"2 phần ngàn"*), giải thích gắn với vị lợ nhẹ/mặn rõ và lịch con nước ròng – lớn.
2. **Bảng ngưỡng 4 mức theo GIAI ĐOẠN SINH TRƯỞNG & MỐC THỜI GIAN DỰ BÁO:**
   - **Bảng 1 — Ngưỡng theo 4 nấc độ mặn & giai đoạn sinh trưởng (`Chi cục TT&BVTV TP Cần Thơ 2026 [toàn văn]`, `FAO-29 Bảng 4 [toàn văn]`, `QCVN 08:2023/BTNMT`; bỏ gán `CLRRI, SIWRR`):**
     | Mức độ mặn (`salinity_forecast_max`) | `nay_mam` (Mạ 0–9 NSG) | `de_nhanh` (10–39 NSG) | `lam_dong` & `tro_bong` (40–74 NSG — MẪN CẢM NHẤT) | `chin` (75+ NSG) & `truoc_vu` |
     | :--- | :--- | :--- | :--- | :--- |
     | **`< 1,0‰`** (*Bình thường*) | An toàn lấy nước (`QCVN 08:2023`) | An toàn lấy nước & bón phân | An toàn để cấp nước 3–5 cm (`Chi cục Cần Thơ 2026`: `< 1‰`) | An toàn; đủ ngọt để rửa đất `truoc_vu` |
     | **`1,0 – 1,29‰`** (*Theo dõi / Cảnh báo đòng–trổ*) | Bắt đầu **ghim cảnh báo** (`>= 1,0‰`); dưới ngưỡng chuẩn `FAO-29` (1,3‰) | Bắt đầu **ghim cảnh báo** (`>= 1,0‰`); hạn chế bơm dồn nhiều ngày gây tích muối | **CẢNH BÁO / TRỮ NƯỚC NGỌT (`>= 1,0‰`)** (`Chi cục TT&BVTV TP Cần Thơ 2026 [toàn văn]`: giai đoạn làm đòng–trổ yêu cầu nước tưới **`< 1‰`**; `tru_nuoc_ngot` khóa theo 1 ngưỡng `>= 1,0‰`) | Bắt đầu **ghim cảnh báo**; không lấy thêm nước nếu đất đã ẩm đủ |
     | **`1,3 – 3,99‰`** (*Chuẩn bị / Mẫn cảm `FAO-29`*) | `>= 1,3‰` là ngưỡng bắt đầu giảm năng suất tiềm năng (quy đổi `FAO-29 Bảng 4`: $EC_e = 3,0\text{ dS/m}$, điều kiện ruộng ngập bão hòa); từ **`>= 1,5–2,0‰`** `[mốc nhóm]` tránh bơm cho mạ non `nay_mam` | Dưới ngưỡng `FAO-29` không còn an toàn; hạn chế mở cống lấy nước mặn (`> ~2–3‰` `[mốc nhóm]`, bỏ mốc `"chịu ngắn hạn 3–4‰"`) | **KHẨN (`khan`) – CẤM BƠM / CẤM MỞ CỐNG**: vượt xa chuẩn `< 1,0‰` lúc làm đòng–trổ (`>= 1,5–2,0‰` `[mốc nhóm]` gây bất dục phấn nặng) | **CẤM BƠM** (`truoc_vu` & `chin` đóng cống giữ ẩm tự nhiên; bỏ mốc `"chịu ngắn hạn 3–4‰"`) |
     | **`>= 4,0‰`** (*Khẩn cấp toàn diện `khan` `[mốc nhóm]`*) | **CẤM TUYỆT ĐỐI** | **KHẨN – CẤM TUYỆT ĐỐI** | **KHẨN – CẤM TUYỆT ĐỐI** | **KHẨN – CẤM TUYỆT ĐỐI**; `truoc_vu` cấm sạ |
   - **Bảng 2 — Ngưỡng theo 3 mốc thời gian dự báo (`lead time` trước khi mặn chạm ngưỡng nguy hiểm) `[chưa xác minh phân kỳ theo giờ triều từng cống]`:**
     | Mốc thời gian tới đỉnh mặn | Mức cảnh báo | Ý nghĩa hành động thủy nông |
     | :--- | :--- | :--- |
     | **Xa (`> 14 ngày`)** | `theo_doi` | Kiểm tra rò rỉ bờ bao/cống bọng, hoãn kế hoạch sạ muộn vùng ven biển, theo dõi lịch triều cường |
     | **Trung hạn (`7 – 14 ngày`)** | `chuan_bi` | **Hủy bỏ rút khô AWD giữa vụ**; tranh thủ các con nước ngọt `< 1,0‰` bơm trữ đủ 3–5 cm (tối đa 5 cm) trong ruộng và đầy mương nội đồng |
     | **Sát hạn (`<= 3 ngày`)** | `khan` | Đo mặn thực tế tại miệng cống mỗi 2–3 giờ theo nước ròng; bơm vét giờ ngọt nhất (`< 1,0‰`) rồi **ĐÓNG CHẶT CỐNG** trước con nước lớn |
   - *Chiều GIẢM bất thường (`salinity_forecast_max` tụt xuống `< 1,0‰` sớm hơn mọi năm):* Mức `theo_doi` → cơ hội xả nước mặn/phèn tồn đọng trong ruộng/mương (`truoc_vu`) hoặc bổ sung nước ngọt cho lúa `lam_dong`/`chin`.
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `salinity_forecast_max >= 1,0‰` **AND** `stage IN ["lam_dong", "tro_bong"]` → kích hoạt **`tru_nuoc_ngot`** và **KHÓA** bơm từ nguồn kênh đã `>= 1,0‰` (`Chi cục Cần Thơ 2026 [toàn văn]`), chuyển sang đóng cống giữ ẩm và dùng ao/mương trữ ngọt.
   - `salinity_forecast_max >= 1,0‰` (trong 7–14 ngày tới, trước `lam_dong`/`tro_bong`) **AND** `stage == "de_nhanh"` → **CHẶN lệnh rút khô AWD**, ưu tiên bơm trữ ngọt ngay khi ngoài sông còn `< 1,0‰`.
   - `salinity_forecast_max >= 1,3–2,0‰` **AND** `water_deficit_7d >= 20 mm` **AND** `heat_days_35c >= 1` → báo động đỏ **hạn–mặn–nóng kép**.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – Dự báo 7–14 ngày tới mặn lên `>= 1,0‰` lúc đòng/trổ, hiện tại ngoài sông còn `< 1,0‰`):** Hủy rút cạn AWD, bơm trữ đầy **3–5 cm** (tối đa **5 cm** theo `QĐ 4043` 1.4b & `ST145`, bỏ mức 5–7 cm) nước ngọt vào ruộng và trữ đầy mương ao nội đồng, đắp gia cố mọi hang cua/mối trên bờ vùng. *Lời nông dân:* *"Báo trong 1–2 tuần tới ngoài sông sẽ lên mặn từ 1 phần ngàn trở lên đúng lúc lúa sắp làm đòng/trổ. Hiện giờ nước còn ngọt dưới 1 phần ngàn thì bà con NGỪNG rút phơi ruộng, tranh thủ bơm vô giữ sẵn 3–5 phân nước ngọt trong ruộng và đầy mương rồi đóng chặt cống lại."*
   - **Phương án 2 (`khan` – Mặn ngoài cống đã `>= 1,0‰` ở đòng/trổ hoặc `>= ~4,0‰` `[mốc nhóm]` ở mọi giai đoạn):** **Đóng chặt bọng/cống tuyệt đối không lấy nước**; chỉ dùng bút/khúc xạ kế đo trực tiếp miệng cống khi nước ròng kiệt xem có lớp nước ngọt mặt thoáng qua `< 1,0‰` hay không; tuyệt đối không rải phân Urê khi ruộng đang mặn/thiếu nước. *Lời nông dân:* *"Nước ngoài cống đã chạm từ 1 phần ngàn trở lên ngay lúc lúa ôm đòng/trổ thì KHÓA CHẶT CỐNG TUYỆT ĐỐI, thà giữ ẩm gốc chứ không bơm nước mặn vô làm hại bông; đồng thời ngưng rải phân đạm."*
   - **Phương án 3 (`theo_doi` – Cảnh báo xa `> 14 ngày` hoặc chiều GIẢM mặn `< 1,0‰` sớm để rửa mặn/phèn):** Khi mặn dự báo tăng ở ngưỡng xa `> 14 ngày`, đi kiểm tra rò rỉ bờ bao, hang cua/mối và miệng bọng cống, hoãn kế hoạch sạ muộn; ngược lại, nếu độ mặn ngoài kênh giảm sớm xuống `< 1,0‰` nhờ mưa đầu mùa hoặc xả ngọt thủy lợi (ở `truoc_vu` hay khi ruộng còn đọng phèn/mặn nhẹ), tranh thủ mở cống theo nước ròng để xả rửa mặn/phèn và thay nước ngọt mới. *Lời nông dân:* *"Ngoài sông báo nửa tháng nữa mới có khả năng lên mặn, bà con đi dậm lại bờ bao, bịt hang cua hang mọi cho kín trước. Còn nếu nước sông bỗng ngọt sớm xuống dưới 1 phần ngàn thì tranh thủ thay nước rửa mặn, rửa phèn cho khỏe đất nhé."*
   - **Bỏ qua:** Nếu ruộng nằm trong vùng ngọt hóa quanh năm khép kín không bị ảnh hưởng triều mặn, hoặc `salinity_forecast_max < 1,0‰` ổn định và ruộng đã đủ nước.
5. **Giải quyết xung đột đa chỉ số:** **Xung đột kinh điển: Khát nước (`water_deficit_7d >= 25 mm`, `field_water == false`) + Nắng nóng `>= 35 °C` vs. Nước ngoài kênh mặn `>= 1,0‰` (hoặc `>= 2,0‰`) ở kỳ đòng/trổ.** *Nguyên tắc tối thượng:* **Chống mặn ưu tiên cao hơn cấp nước trực tiếp từ kênh.** Tuyệt đối KHÔNG mở cống bơm nước `>= 1,0‰` vào lúa đòng/trổ để hạ nhiệt hay cứu hạn; chỉ tìm nguồn ngọt dự trữ (ao lắng, hoặc chờ con nước ròng đo đạt `< 1,0‰`), đồng thời đóng kín giữ ẩm tối đa lớp bùn hiện hữu.
6. **Nguồn trích dẫn uy tín:** `Chi cục TT&BVTV TP Cần Thơ (2026 [toàn văn]` – nước tưới giai đoạn làm đòng–trổ phải `< 1‰`); `FAO-29 Bảng 4 [toàn văn]` (ngưỡng lúa toàn vụ $EC_e = 3,0\text{ dS/m}$, tương đương $EC_w \approx 2,0\text{ dS/m} \approx 1,3\text{ g/l}$ khi ruộng ngập bão hòa; mốc phân theo từng giai đoạn do nhóm đặt); `QĐ 4043/QĐ-BNNMT` mục 1.4b (mực nước tối đa 5 cm); `QCVN 08:2023/BTNMT`; `app/assets/knowledge/catalog.json` (`pinned_salinity_from = 1.0`). (Bỏ gán `CLRRI & SIWRR` và bỏ mốc `"chịu ngắn hạn 3–4‰"` vì không nằm trong các nguồn đã mở).

---

### Nhóm D: Thủy văn vùng & Ruộng xung quanh (`flood_frequency`, `neighbor_flooded_pct`)

#### D.1. `flood_frequency` (Tần suất ngập mùa lũ các năm có ảnh vệ tinh, tháng 8–11 dương lịch)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Tỷ lệ số năm (0.0–1.0) ruộng ghi nhận ngập trong mùa lũ tháng 8–11 dương lịch (`water.py` tính tỷ lệ trên **toàn bộ các năm trọn có dữ liệu ảnh** từ `first_year` đến `day.year`, không cố định 5 năm; `rules.sample.json`: `flood_months = [8, 11]` là **tháng dương lịch**, `min_obs: 4`, `min_wet_obs: 2`). Theo `catalog.json`, mốc `>= 0.5` (`>= 50%` số năm ngập lũ `[chưa xác minh]`) **KHÓA chuyển đổi cây màu** (giữ làm lúa hoặc xả lũ). Xét cả chiều TĂNG (ngập thường xuyên) và chiều GIẢM (nhiều năm liền không ngập lũ `-> 0.0` ở vùng từng đón lũ).
   - *Quy đổi nông dân:* "Tính qua nhiều năm có hình chụp đồng ruộng, trung bình cứ mấy năm lại có 1 năm đồng ruộng chỗ mình bị ngập nước vào mùa lũ từ tháng 8 đến tháng 11 dương lịch".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Chiều TĂNG (`flood_frequency` cao — Vùng ngập lũ) | Chiều GIẢM (`flood_frequency < 0,2` ở vùng thâm canh 3 vụ) | Giai đoạn áp dụng |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `0,0 – 0,29` (ít/không ngập lũ; thoát nước tốt nếu làm cây màu) | `0,2 – 0,4` (vùng có đón lũ nhẹ định kỳ 2–3 năm/lần) | `sau_gat`, `truoc_vu` |
   | **Theo dõi** (`theo_doi`) | `0,30 – 0,49` `[chưa xác minh]` (cần kiểm tra bờ bao khi muốn lên màu) | `< 0,2` nhưng đất nghỉ đủ 60 ngày/năm (cày ải tốt) | `sau_gat` (lập kế hoạch vụ) |
   | **Chuẩn bị** (`chuan_bi`) | **`>= 0,50`** `[chưa xác minh]` (`>= 50%` số năm ngập mùa lũ → **KHÓA giữ lúa**, không lên màu đậu xanh/bắp) | `< 0,1` liên tục nhiều năm kèm `consecutive_rice_seasons >= 6–9` `[chưa xác minh]` (thiếu phù sa tự nhiên, đất chai/tích lũy sâu bệnh) | `sau_gat` → `truoc_vu` |
   | **Khẩn** (`khan`) | `>= 0,80` `[chưa xác minh]` (vùng rốn lũ/xả lũ sâu) nếu nông dân định sạ Thu Đông không đê bao | Không áp dụng mức khẩn cấp ngày, chuyển sang khuyến cáo cải tạo đất/nghỉ đất bắt buộc ở `sau_gat` | `sau_gat`, `truoc_vu` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `flood_frequency >= 0.5` **OR** `neighbor_flooded_pct > 70%` → **KHÓA cứng**, chỉ gợi ý giữ lúa hoặc xả lũ lấy phù sa; KHÔNG gợi ý chuyển đậu xanh/bắp.
   - `flood_frequency < 0.3` **AND** `neighbor_flooded_pct < 30%` **AND** `soil_rest_status IN ["lam_lien_tuc", "lam_lien_tuc_lau_nam"]` → đủ điều kiện khuyến nghị luân canh 1 vụ cây màu hoặc nghỉ đất.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – `flood_frequency >= 0,5` ở `sau_gat`):** Tư vấn giữ mô hình lúa (2 vụ ăn chắc + 1 vụ xả lũ hoặc Thu Đông có đê bao an toàn), tuyệt đối không đầu tư làm liếp trồng đậu xanh/bắp vụ lũ. *Lời nông dân:* *"Ruộng nhà mình mấy năm nay cứ tới tháng 8–11 là hay ngập nước (từ phân nửa số năm trở lên), nên mình giữ trồng lúa hoặc xả lũ lấy phù sa thôi, đừng lên liếp trồng đậu hay bắp kẻo ngập úng mất trắng."*
   - **Phương án 2 (`theo_doi` – Mức `0,30–0,49` hoặc chiều GIẢM `< 0,1` thiếu phù sa nhiều năm):** Nếu tần suất ngập nằm ở khoảng chuyển tiếp `0,30–0,49` khi muốn trồng màu vụ cận mùa mưa, kiểm tra kỹ cao trình bờ bao nội bộ và khả năng bơm tiêu chủ động; ngược lại nếu đất nhiều năm liên tục không được ngập đón phù sa (`< 0,1`) kèm làm lúa 3 vụ liên miên (`consecutive_rice_seasons >= 6–9`), ưu tiên cho đất nghỉ cày phơi ải hoặc luân canh đậu xanh/bắp vào mùa khô để chống chai đất. *Lời nông dân:* *"Vùng này thỉnh thoảng mới có năm ngập mùa lũ, nếu muốn lên liếp trồng màu gần mùa mưa thì phải coi kỹ bờ bao có kín và có máy bơm thoát kịp không. Còn nếu mấy năm liền đồng không đón nước phù sa mà cứ làm 3 vụ lúa miết, sau vụ này bà con nên cho đất nghỉ phơi ải hoặc đổi một vụ đậu/bắp cho tơi đất lại."*
   - **Bỏ qua:** Nếu nông dân đang ở giữa vụ Đông Xuân khô ráo (`nay_mam`–`tro_bong`), không dùng chỉ số lũ dài hạn làm phiền cảnh báo hàng ngày.
5. **Giải quyết xung đột đa chỉ số:** Nếu `flood_frequency = 0.6` (vệ tinh báo lịch sử hay ngập) nhưng xã vừa hoàn thành **đê bao khép kín trạm bơm điện mới** năm nay: hỏi xác nhận lại với nông dân về hạ tầng đê bao mới trước khi áp dụng cứng khóa chuyển màu.
6. **Nguồn trích dẫn uy tín:** `app/assets/knowledge/catalog.json` (`flood_frequency >= 0.5` `[chưa xác minh]`); `pipeline/indices/soil_log.py` & `rules.sample.json` (`months: [8, 11]`).

#### D.2. `neighbor_flooded_pct` (% Ruộng lân cận trong bán kính 400 m đang ngập nước)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Tỷ lệ % diện tích lúa/ruộng xung quanh trong bán kính **400 m** (`surrounding.radius_m = 400`, `max_image_age_days = 30`) đang ở trạng thái ngập nước. Phản ánh **áp lực thủy văn đồng bộ của cánh đồng** (câu chuyện "người ta ngâm nước hết mình khô làm sao nổi / rầy dồn về ruộng xanh").
   - *Quy đổi nông dân:* "Bao nhiêu phần ruộng của bà con xung quanh cánh đồng mình đang có nước ngập".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Chiều TĂNG (`neighbor_flooded_pct` cao — Xung quanh ngập nhiều) | Chiều GIẢM (`neighbor_flooded_pct` tụt về `0–10%`) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `< 30%` `[chưa xác minh]` (khi muốn làm đất khô hoặc trồng màu) | Đồng bộ với lịch rút nước chung của cả cánh đồng | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `30 – 50%` `[chưa xác minh]` (bắt đầu có nước xung quanh) | `< 10%` khi ruộng nhà vẫn còn xanh non hơn hàng xóm 10–15 ngày | `truoc_vu`, `sau_gat` |
   | **Chuẩn bị** (`chuan_bi`) | **`50 – 70%`** `[chưa xác minh]` (`catalog.json`: mức **Thận trọng** khi tính chuyện chuyển màu; phân biệt rõ với cấp theo dõi `30–50%`; hỏi kỹ khả năng tiêu thoát riêng) | Xung quanh đã cắt lúa khô ráo (`< 10%` ngập & `harvest` hàng loạt) trong khi ruộng nhà còn `tro_bong`/`chin` (nguy cơ **rầy nâu & chuột dồn về**) | `sau_gat`, `chin` |
   | **Khẩn** (`khan`) | **`> 70%`** `[chưa xác minh]` (`catalog.json`: **KHÓA giữ lúa**, cấm chuyển màu; đồng thời cảnh báo thấm ngược khi cần rút khô gặt `chin` hoặc sạ `nay_mam`) | Ruộng xung quanh cạn kiệt vì hạn/mặn chung trong khi ruộng nhà đang `lam_dong`/`tro_bong` (nguy cơ mất nước thấm ngang cực nhanh) | `truoc_vu`, `nay_mam`, `chin`, `sau_gat` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `neighbor_flooded_pct > 70%` **AND** `stage == "chin"` (cần rút nước trước gặt) → cảnh báo nước thấm ngang qua bờ; cần đắp bờ kỹ và bơm tát cạn cục bộ nếu không tự chảy được.
   - `neighbor_flooded_pct` tụt mạnh (hàng xóm gặt sạch) **AND** ruộng nhà đang sạ muộn (`lam_dong`/`tro_bong`) → cảnh báo `khan` **rầy nâu và chuột dồn cư** về ruộng nhà.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` / `khan` – Xung quanh ngập `> 70%` khi chuẩn bị chuyển vụ hoặc cần rút nước gặt):** Giữ làm lúa ở vụ kế tiếp (không lên màu); nếu đang kỳ rút nước gặt thì gia cố bờ ngăn nước thấm ngang và bơm tát ráo bằng bơm cục bộ. *Lời nông dân:* *"Hơn 7 phần ruộng hàng xóm xung quanh đều đang ngập nước. Bà con đừng chuyển qua trồng đậu/bắp kẻo thấm úng theo; nếu đang tới kỳ cắt lúa thì phải đắp kỹ bờ bao và bơm rút nước mặt chứ mở bọng không chảy nổi đâu."*
   - **Phương án 2 (`chuan_bi` – Hàng xóm quanh cánh đồng cắt xong khô hết, ruộng mình còn xanh trễ):** Tăng cường thăm đồng kiểm tra rầy nâu di trú ở gốc và đặt rào/bẫy chuột bảo vệ bờ. *Lời nông dân:* *"Ruộng xung quanh bà con đã gặt khô hết, chỉ còn ruộng mình xanh trễ nên dễ bị rầy nâu và chuột dồn qua phá. Bà con chịu khó ra vạch gốc coi rầy và đặt rào, đặt bẫy quanh bờ bảo vệ lúa nhé."*
   - **Phương án 3 (`chuan_bi` – `neighbor_flooded_pct` ở mức `50–70%` khi định chuyển cây màu):** Mở nhánh cho phép chuyển sang đậu xanh/bắp nhưng bắt buộc kèm điều kiện chuẩn bị **lên liếp/luống cao 20–30 cm và đào rãnh thoát nước sâu quanh bờ bao** tách nước thấm ngang, đồng thời **hạ độ tin cậy xuống một mức** (`lower_confidence: true`) để nhắc nông dân tự đánh giá cao trình bờ bao thực tế (mức `30–50%` ở cấp theo dõi vẫn khuyến cáo kiểm tra thoát nước). *Lời nông dân:* *"Khoảng 5 tới 7 phần ruộng xung quanh vẫn giữ nước làm lúa. Nếu bà con muốn trồng đậu hoặc bắp thì vẫn làm được nhưng bắt buộc phải lên liếp cao và đào rãnh thoát nước sâu quanh bờ để tránh thấm úng rễ."*
   - **Bỏ qua:** Khi `neighbor_flooded_pct` thay đổi đồng bộ đúng nhịp lịch thời vụ chung "xuống giống đồng loạt – thu hoạch đồng loạt" của hợp tác xã.
5. **Giải quyết xung đột đa chỉ số:** Nếu `neighbor_flooded_pct = 80%` (vệ tinh báo xung quanh ngập) nhưng ảnh gần nhất đã cũ 25 ngày (sát ngưỡng `max_image_age_days = 30`) và hàng xóm thực tế vừa tháo khô để gặt tuần này: giảm độ tin cậy xuống `vua`/`thap` và nhắc nông dân nhìn thực tế ruộng kế bên.
6. **Nguồn trích dẫn uy tín:** `app/assets/knowledge/catalog.json` (`< 30%`, `30–50%` theo dõi, `50–70%` thận trọng, `> 70%` khóa `[chưa xác minh]`); `pipeline/indices/neighbors.py` (`radius_m = 400`, `max_image_age_days = 30`); Cục Trồng trọt (khuyến cáo xuống giống đồng loạt tránh "da beo").


---

### Nhóm E: Sinh khối, Đất & Lịch sử canh tác (`ndvi`, `sow_date_estimate`, `soil_rest_status`, đốt rơm, nền đất)

#### E.1. `ndvi` (Chỉ số thực vật / Độ xanh tán lá lúa so với đường chuẩn `normal` theo giai đoạn)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Đo sức khỏe và độ che phủ diệp lục từ ảnh Sentinel-2 / HLS (`-1` đến `+1`). Đường chuẩn lúa ĐBSCL: lúc sạ (`nay_mam`) `<= 0,20–0,30`, đẻ nhánh (`de_nhanh`) tăng từ `0,30 -> 0,70`, làm đòng–trổ (`lam_dong`, `tro_bong`) đạt đỉnh `0,75–0,85+`, chín (`chin`) giảm dần về `~0,20–0,35` `[chưa xác minh đường cong từng giống]`. Điểm giao tán đóng kín mặt ruộng trong repo là `0,70` (`water.py`). Cần theo dõi **cả chiều GIẢM bất thường** (lúa còi, nhiễm mặn/phèn, cháy rầy, đạo ôn nặng) lẫn **chiều TĂNG bất thường** (tán quá rậm xanh đen do bón thừa đạm). Với ruộng nhỏ `< 0,5 ha` `[chưa xác minh]` hoặc `< 3` ô ảnh bên trong, hệ thống đọc theo cụm đồng `measure_scope = "cum_ruong"` (~`120 m` `[chưa xác minh]`, độ tương quan `>= 0,8` `[chưa xác minh]`).
   - *Quy đổi nông dân:* **Tuyệt đối không dùng chữ `NDVI` hay `HLS`**; quy đổi sang **"độ xanh của lúa (X trên 10 điểm)"** (ví dụ `0,72` = *"độ xanh 7,2 trên 10"*) kèm so sánh *"xanh yếu hơn mọi năm"* hoặc *"xanh rậm quá mức mọi năm"*.
2. **Bảng ngưỡng 4 mức (so với giá trị `normal` cùng kỳ NSG/GDD):**
   | Mức độ | Chiều GIẢM (`ndvi` thấp hơn `normal` — Lúa yếu/hư hại) | Chiều TĂNG (`ndvi` cao hơn `normal` — Dư đạm/Quá rậm) | Giai đoạn mẫn cảm |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | Lệch trong khoảng `+/- 0,05` (`+/- 5–8%`) so với `normal` `[chưa xác minh]` | Lệch trong khoảng `+/- 0,05` | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | Thấp hơn `normal` từ `0,06 – 0,10` `[chưa xác minh]` | Cao hơn `normal` từ `+0,06 – +0,10` (thúc phân hơi mạnh) `[chưa xác minh]` | `nay_mam`, `de_nhanh` |
   | **Chuẩn bị** (`chuan_bi`) | Thấp hơn `normal` từ `0,11 – 0,18` `[chưa xác minh]` (chậm đẻ nhánh, thưa lúa hoặc nhiễm phèn/mặn nhẹ) | Cao hơn `normal` **`> +0,10 – +0,15`** `[chưa xác minh]` tại `de_nhanh`/`lam_dong` (dư đạm, nguy cơ cao nổ đạo ôn/bạc lá/đổ ngã) | `de_nhanh`, `lam_dong` |
   | **Khẩn** (`khan`) | Tụt giảm **`> 0,18–0,20`** `[chưa xác minh]` hoặc **đảo chiều đi xuống đột ngột `>= 0,10` giữa `de_nhanh`/`lam_dong`/`tro_bong`** (nghi ngờ cháy rầy, ngộ độc, đạo ôn nặng hoặc chết mặn) | Quá rậm kèm `RH2M > 90%` & `T2M 20–30 °C` trong lịch sử có bệnh | `de_nhanh` đến `tro_bong` (trước kỳ chín tự nhiên) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `ndvi` cao vượt `normal >= +0,10` **AND** `stage IN ["de_nhanh", "lam_dong"]` → khuyến nghị **giảm hoặc bỏ phân đạm** ở đợt bón thúc 2 hoặc đón đòng (khớp LCC `>= 4`).
   - `ndvi` tụt đột ngột `>= 0,10` ở `tro_bong` / đầu `chin` **AND** `disease_risk` cao → báo động `khan` khả năng **cháy rầy từng chòm hoặc đạo ôn nặng**, yêu cầu ra vạch gốc kiểm tra ngay trong ngày.
   - `ndvi` thấp kéo dài đầu vụ (`nay_mam`/`de_nhanh`) **AND** `salinity_forecast_max >= 2,0‰` → nghi ngờ ngộ độc mặn/phèn làm chết chồi.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` / `khan` – Độ xanh sụt thấp hơn mọi năm ngoài kỳ chín):** Ra đồng kiểm tra 3 điểm tại gốc (1) rễ đen/xì phèn hay không, (2) gốc có rầy nâu hay lá có vết đạo ôn/bạc lá hay không, (3) nước ruộng có bị mặn hay khô hạn quá không; xử lý đúng nguyên nhân thay vì vội vàng rải thêm Urê. *Lời nông dân:* *"Độ xanh lúa tuần này tụt yếu hơn hẳn mọi năm (khoảng X trên 10). Bà con khoan rải phân vội mà hãy ra vạch gốc kiểm tra rễ xem có bị phèn/mặn hay rầy nâu, đốm bệnh không để xử lý đúng gốc rễ."*
   - **Phương án 2 (`chuan_bi` – Độ xanh cao rậm bất thường ở `de_nhanh`/`lam_dong`):** Ngưng/cắt giảm đạm, kiểm tra bằng bảng so màu lá (LCC); nếu đang cửa sổ 25–39 NSG không có mặn/đạo ôn thì rút nước AWD phơi ruộng hạ chồi vô hiệu. *Lời nông dân:* *"Lúa đang xanh đậm hơn mọi năm nhiều (trên 8 điểm ở kỳ đẻ nhánh/ôm đòng), dễ thu hút sâu bệnh và đổ ngã. Đợt bón tới bà con giảm hẳn phân Urê lại."*
   - **Bỏ qua:** Nếu lúa đang ở giai đoạn `chin` (75+ NSG) thì độ xanh giảm dần xuống thấp là quá trình chín vàng sinh lý bình thường.
5. **Giải quyết xung đột đa chỉ số:** Trên ruộng nhỏ `< 0,5 ha` (`measure_scope == "cum_ruong"`), độ xanh vệ tinh đo chung cả cụm 120 m nên nếu ruộng hàng xóm xung quanh đã gặt hoặc mới sạ lệch ngày, giá trị độ xanh cụm sẽ bị kéo xuống thấp giả tạo dù ruộng nhà đang tốt: hệ thống luôn ghi rõ *"kiểm theo cánh đồng"* và nhắc nông dân xác nhận bằng màu lá thật (LCC).
6. **Nguồn trích dẫn uy tín:** Sentinel-2 / NASA HLS NDVI rice phenology curve (`<= 0.3` sạ -> `0.75–0.85+` trổ -> `0.2` chín); Quy trình "1 Phải 5 Giảm" (giảm đạm theo LCC); `pipeline/indices/water.py` & `rules.sample.json` (`min_area_ha = 0.5`, `cluster_radius_m = 120`, `cluster_min_corr = 0.8` `[chưa xác minh]`).

#### E.2. `sow_date_estimate` & Chuỗi sự kiện vụ (`flooded`, `green_up`, `harvest`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Ngày xuống giống ước tính tự động từ chuỗi sự kiện vệ tinh (`flood_date` hoặc `last_bare` ngay trước `green_up` khi `ndvi` vượt `0.35 -> 0.55` `[chưa xác minh]` trên diện tích dài tối thiểu `min_season_days = 50 ngày` `[chưa xác minh]`). Nếu mây che quá `max_gap_days = 60` `[chưa xác minh]` (`radar_bare_gap_days = 10`, `modis_fill_gap_days = 32` `[chưa xác minh]`), hàm trả `sow_date_estimate = null` hoặc `confidence = "thap"`.
   - *Quy đổi nông dân:* "Ngày sạ ước tính theo lịch sử ảnh ruộng" (chỉ dùng hỗ trợ khởi tạo; luôn ưu tiên ngày sạ thật do bà con bấm xác nhận trong ứng dụng).
2. **Bảng ngưỡng 4 mức (lệch ước tính ngày sạ & đứt gãy tín hiệu đầu vụ):**
   | Mức độ | Sai lệch hoặc trạng thái `sow_date_estimate` | Ý nghĩa vận hành |
   | :--- | :--- | :--- |
   | **Bình thường** | Lệch `+/- 0–3 ngày` `[chưa xác minh]` so với ngày sạ thực tế hoặc đã được người dùng xác nhận | Lịch bón phân, AWD và đón đòng chạy đúng tuổi lúa |
   | **Theo dõi** (`theo_doi`) | Lệch `4–6 ngày` `[chưa xác minh]` (thường do trễ lịch quét vệ tinh Sentinel) | Cần nhắc người dùng bấm xác nhận ngày sạ thật để chốt lịch tim đèn chính xác |
   | **Chuẩn bị** (`chuan_bi`) | Lệch `>= 7 ngày` `[chưa xác minh]` OR `green_up` xuất hiện chậm/rời rạc (nghi ngờ chết giống phải **sạ lại**) | Toàn bộ lịch `stage` và `Kc` có thể lệch 1 tuần → buộc xác minh lại ngày sạ thật |
   | **Khẩn** (`khan`) | `sow_date_estimate == null` kéo dài tới `> 25–30 NSG` thực tế (mây mù liên tục `> 60 ngày` `[chưa xác minh]` / chưa xác định được vụ) hoặc gặt sớm bất thường `< 50 ngày` `[chưa xác minh]` | Hệ thống không tự đẩy cảnh báo theo giai đoạn cứng mà phải hỏi trực tiếp nông dân |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `sow_date_estimate == null` **AND** nông dân chưa nhập ngày sạ tay → tắt mọi cảnh báo phụ thuộc `stage`, chuyển sang hỏi xác nhận ngày sạ.
   - Phát hiện `green_up` tụt về `bare` rồi mới `green_up` lại trong vòng 15–20 ngày → ghi nhận sự kiện nghi ngờ **sạ dặm / sạ lại**, cập nhật lại `T0`.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` – Lệch `>= 7 ngày` hoặc thiếu ngày sạ):** Hiển thị nút 1 chạm hỏi nông dân chọn lại ngày xuống giống thật và tên giống (`OM5451`, `OM18`, `Đài Thơm 8`, `ST24/25`). *Lời nông dân:* *"Mấy tuần nay trời nhiều mây nên hình trên cao chưa đoán chắc ngày sạ của ruộng nhà mình. Bà con bấm chọn lại đúng ngày xuống giống và giống lúa để trợ lý tính lịch bón phân, canh nước chính xác nhé."*
   - **Bỏ qua:** Nếu nông dân đã tự khai báo và khóa ngày sạ thật trong hồ sơ ruộng.
5. **Giải quyết xung đột đa chỉ số:** Nếu `sow_date_estimate` từ vệ tinh lệch với ngày nông dân nhập tay (ví dụ do cỏ dại mọc trước khi sạ hoặc sạ chay không ngâm nước `flooded`): **LUÔN ưu tiên ngày sạ thật do nông dân xác nhận** làm gốc `T0`.
6. **Nguồn trích dẫn uy tín:** `Xiao et al. (2005 [toàn văn]` – phát hiện chuỗi ngập–xanh lên lúa nước); `Sakamoto et al. (2009 [toàn văn]` – nội suy chuỗi thời gian MODIS theo cửa sổ ~32 ngày cho vùng trồng lúa); `pipeline/config/rules.sample.json` (`green_ndvi = 0.55`, `bare_ndvi = 0.35`, `max_gap_days = 60`, `min_season_days = 50` `[chưa xác minh]`); `contracts/daily-indices.schema.json`.

#### E.3. `consecutive_rice_seasons`, `fallow_days_per_year`, `cash_crop_seasons_5y`, `soil_rest_status` (Sức khỏe đất & Chuỗi làm lúa liên tục)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Bốn chỉ số lịch sử đất (`soil_log.py`): số vụ lúa làm liên tiếp không nghỉ dài (`consecutive_rice_seasons`), tổng số ngày đất nghỉ trống trong năm (`fallow_days_per_year`, trong `soil_log.py` tính trung bình trên **3 năm trọn gần nhất**), số vụ trồng cây màu trong **5 năm** (`cash_crop_seasons_5y`), phân loại thành `soil_rest_status`: `"nghi_du"` | `"lam_lien_tuc"` | `"lam_lien_tuc_lau_nam"`. Mẫu config: `rice_streak = 3` (thâm canh độc canh liên tục từ 3 vụ trở lên, đối chiếu `NĐ 112/2024/NĐ-CP` Điều 6 khoản 4c và khuyến cáo luân canh `2 lúa – 1 màu`), `long_rice_streak = 9` (`~3–4 năm`), `enough_fallow_days = 60 ngày/năm` `[chưa xác minh]`.
   - *Quy đổi nông dân:* "Ruộng nhà mình đã làm bao nhiêu vụ lúa liền tù tì không nghỉ đất / không đổi cây màu" và "Số ngày đất được phơi nghỉ mỗi năm".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Chiều TĂNG áp lực đất (Thâm canh lúa dày, ít nghỉ) | Chiều GIẢM áp lực (`fallow_days_per_year` đủ / có màu) | Trạng thái hệ thống |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** | `consecutive_rice_seasons < 3 vụ` liên tiếp hoặc có `>= 1 vụ màu / 5 năm` | `fallow_days_per_year >= 60 ngày` `[chưa xác minh]` và khoảng nghỉ giữa 2 vụ `>= 14 ngày` sau Đông Xuân (`QĐ 4043`; hoặc `2–3 tuần` theo lịch tỉnh) | `soil_rest_status == "nghi_du"` |
   | **Theo dõi** (`theo_doi`) | `consecutive_rice_seasons = 2 vụ` `[chưa xác minh]` hoặc `fallow_days_per_year = 40–59 ngày` `[chưa xác minh]` | Nghỉ vừa đủ 14 ngày sau Đông Xuân (`2–3 tuần`) nhưng chưa cày phơi ải sâu | Cần bắt đầu nhắc nghỉ đất sau gặt |
   | **Chuẩn bị** (`chuan_bi`) | **`consecutive_rice_seasons = 3–8 vụ` liên tiếp** (`>= rice_streak = 3`), `fallow_days_per_year < 60` `[chưa xác minh]` | Nếu đã có kế hoạch xen 1 vụ đậu xanh/bắp thì hạ mức rủi ro | `soil_rest_status == "lam_lien_tuc"` |
   | **Khẩn** (`khan`) | **`consecutive_rice_seasons >= 9 vụ` liên tiếp** (`>= long_rice_streak = 9`) VÀ `cash_crop_seasons_5y == 0`, đất chai, ngộ độc hữu cơ/lúa cỏ/rầy tích lũy nặng | Khoảng cách giữa 2 vụ liên tiếp **`< 14 ngày` sau Đông Xuân** (`< 2 tuần`, sạ nối đuôi) | `soil_rest_status == "lam_lien_tuc_lau_nam"` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `soil_rest_status IN ["lam_lien_tuc", "lam_lien_tuc_lau_nam"]` **AND** `flood_frequency < 0.5` **AND** `neighbor_flooded_pct < 30%` **AND** `stage == "sau_gat"` → đề xuất mạnh mẽ **nghỉ đất `>= 14 ngày` sau Đông Xuân (`2–3 tuần` lịch tỉnh) hoặc luân canh đậu xanh/bắp**.
   - `soil_rest_status == "lam_lien_tuc_lau_nam"` **AND** (`flood_frequency >= 0.5` **OR** `neighbor_flooded_pct > 70%`) → **KHÔNG ép trồng màu**, chuyển sang khuyến cáo **xả lũ đón phù sa 1 vụ** (làm 2 vụ/năm thay vì 3 vụ) + phân hủy rơm hiếu khí.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`chuan_bi` / `khan` – Làm lúa `>= 3–9 vụ` liền, đất thoát nước tốt):** Cày phơi ải đất tối thiểu `14 ngày` sau Đông Xuân (`2–3 tuần` lịch tỉnh; tích lũy `>= 60 ngày/năm` `[chưa xác minh]`), thu rơm khỏi ruộng, xem xét luân canh 1 vụ đậu xanh/bắp vụ Hè Thu hoặc Đông Xuân trên chân đất phù hợp. *Lời nông dân:* *"Ruộng nhà mình đã chạy lúa liên miên 3–9 vụ không nghỉ rồi, đất dễ bị chai và tích tụ ngộ độc rễ với lúa cỏ. Sau vụ này bà con cho đất phơi nghỉ ít nhất 2–3 tuần, hoặc nếu chân đất gò cao ráo thì đổi qua trồng thử 1 vụ đậu xanh cho đất hồi sức."*
   - **Bỏ qua:** Không hiển thị cảnh báo lịch sử đất trong lúc lúa đang giai đoạn nhạy cảm `lam_dong`–`tro_bong`; chỉ hiển thị ở giai đoạn `sau_gat` và `truoc_vu`.
5. **Giải quyết xung đột đa chỉ số:** Nếu hệ thống ghi `consecutive_rice_seasons = 5` vì không nhìn ra 1 vụ lúa–tôm hoặc 1 vụ màu ngắn bị mây che: cho phép nông dân xác nhận lại vụ xen canh gần nhất để đặt lại bộ đếm `soil_rest_status`.
6. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 3 (sau Đông Xuân giữ khô tối thiểu `14 ngày` / 2 tuần); `CV 1805/SNNMT-TTBVTV Vĩnh Long` (cách ly `2–3 tuần`); `NĐ 112/2024/NĐ-CP` Điều 6 (chuyển đổi cơ cấu cây trồng trên đất lúa); CLRRI (hệ thống 2 vụ lúa–1 vụ màu / xả lũ); `pipeline/indices/soil_log.py` & `rules.sample.json` (`rice_streak = 3`, `long_rice_streak = 9`, `enough_fallow_days = 60` `[chưa xác minh]`).

#### E.4. Chỉ số bổ trợ: Nền đất (phèn/sét) & Điểm cháy đốt rơm (FIRMS)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* (1) **Đốt rơm (FIRMS thermal anomaly):** Phát hiện điểm dị thường nhiệt ngay sau `harvest` (`sau_gat`). `QĐ 4043/QĐ-BNNMT` mục 3 nghiêm cấm đốt rơm ngoài đồng. (2) **Nền đất ĐBSCL:** Đất phèn tiềm tàng/hoạt động (`pH < 4,5–5,0`) và đất sét nặng giữ nước vs cát pha. Phải kết hợp với thủy nông AWD vì đất phèn khô nứt sâu sẽ oxy hóa tầng sinh phèn (`FeS₂` → `H₂SO₄`) gây chết rễ hàng loạt.
   - *Quy đổi nông dân:* "Báo cháy đốt rơm trên đồng" và "Tính chất đất phèn / đất sét / đất giồng cát của ruộng mình".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Đốt rơm (FIRMS) ở `sau_gat` | Đất phèn (`pH` nước/đất ruộng) |
   | :--- | :--- | :--- |
   | **Bình thường** | `0 điểm cháy`, thu rơm hoặc phân hủy hiếu khí | `pH >= 5,5` (an toàn) |
   | **Theo dõi** (`theo_doi`) | Có điểm cháy ở vùng lân cận (nhắc không đốt rơm) | `pH 5,0 – 5,4` (hơi chua nhẹ, theo dõi khi rút nước) |
   | **Chuẩn bị** (`chuan_bi`) | Xác nhận còn rơm ướt trên đồng chưa gom sau cắt 3 ngày | `pH 4,5 – 4,9` (bắt buộc bón lót Lân/vôi, giữ nước êm không để nứt nẻ) |
   | **Khẩn** (`khan`) | Phát hiện điểm cháy trực tiếp trên thửa ruộng (`sau_gat`) | **`pH < 4,5`** (xì phèn nặng → **CẤM rút khô AWD**, phải ém hoặc tháo rửa phèn ngay) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `nền đất == "phèn nặng"` (`pH < 4,5`) **AND** (`water_deficit_7d >= 20 mm` **OR** `stage == "de_nhanh"`) → **CẤM rút khô phơi ruộng AWD quá sâu**; luôn giữ tối thiểu lớp bùn bão hòa ẩm hoặc nước nông 2–3 cm.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`khan` – Phát hiện phèn `pH < 4,5` lúc `nay_mam`/`de_nhanh`):** Tháo xả lớp nước chua mặt ruộng, cấp nước ngọt mới (`< 1,0‰`), tham vấn khuyến nông địa phương bón vôi + Super Lân; ngưng phân Urê tới khi ra rễ trắng. *Lời nông dân:* *"Ruộng có dấu hiệu xì phèn chua (rễ bị vàng đỏ hoặc đen chóp, nước trong vắt có váng đỏ), bà con ĐỪNG rút khô phơi ruộng kẻo phèn xì nặng hơn; phải thay nước ngọt mới, rải thêm lân/vôi theo hướng dẫn xã và khoan bón Urê."*
   - **Bỏ qua:** Không áp dụng cảnh báo phèn nếu hồ sơ ruộng thuộc vùng phù sa ngọt trung tính (`pH >= 6,0`) ổn định nhiều năm.
5. **Giải quyết xung đột đa chỉ số:** Trên đất phèn nặng vùng Đồng Tháp Mười / Tứ giác Long Xuyên, xung đột giữa **quy trình 1P5G/AWD chuẩn (rút nước −15 cm)** và **nguy cơ xì phèn (`pH < 4,5`)**: **ưu tiên bảo vệ cây lúa khỏi xì phèn**, chỉ rút nước nông tối đa `−5 đến −10 cm` hoặc tháo–thay nước nhẹ thay vì để nứt toác.
6. **Nguồn trích dẫn uy tín:** `QĐ 4043/QĐ-BNNMT` mục 3 (cấm đốt rơm); CLRRI & ĐH Cần Thơ (ngưỡng độc phèn `pH < 4,5`, mục tiêu `>= 5,5`, cải tạo bằng ngâm–xả–vôi–Lân và không để khô nứt đất phèn); NASA FIRMS.


---

### Nhóm F: Nguy cơ sâu bệnh & Ngộ độc sinh lý (`disease_risk`)

*Nguyên tắc an toàn BVTV: Phần này tuyệt đối không kê tên thuốc thương mại hay liều lượng pha phun; chỉ nêu điều kiện khí tượng–đồng ruộng kích phát, biện pháp canh tác/thủy nông/dinh dưỡng (ngưng đạm, điều chỉnh nước) và thời điểm liên hệ cán bộ BVTV địa phương.*

#### F.1. Bệnh Đạo ôn lá & Đạo ôn cổ bông (`dao_on`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Gây ra bởi nấm *Pyricularia oryzae*. Hệ thống tính `disease_risk` dựa trên `T2M` (`20–28 °C`, tối thích `24–28 °C` / `20–27 °C`), `T2M_MIN` (`<= 20–22 °C`, đêm se lạnh nhiều sương mù, chênh lệch ngày–đêm lớn), `RH2M > 90%`, `PRECTOTCORR` (mưa phùn/ẩm rỉ rả), `days_in_condition` (số ngày liên tiếp đạt ngưỡng), `ndvi` cao vượt `normal` (dư đạm rậm lá) và đối chiếu bản tin BVTV tỉnh. Nguy hiểm nhất ở `de_nhanh` (đạo ôn lá) và `tro_bong` (đạo ôn cổ bông).
   - *Quy đổi nông dân:* "Trời mát ẩm sương mù nhiều ngày liên tiếp rất dễ làm nấm đạo ôn (đốm mắt én / thối cổ bông) bùng lên".
2. **Bảng ngưỡng 4 mức (`disease_risk.level` cho `dao_on`):**
   | Mức độ | Điều kiện kích phát (`T2M`, `RH2M`, `days_in_condition`, tán lá) | Giai đoạn mẫn cảm nhất |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | `RH2M < 80–85%` hoặc nắng ráo, `T2M > 30 °C`, `days_in_condition = 0`, hoặc `chin` (`<= 10–14 ngày` trước cắt — không phun thuốc) | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `T2M 20–28 °C` **AND** `RH2M 85–90%` `[chưa xác minh]` **AND** `days_in_condition 1–2 ngày` `[chưa xác minh]` | `de_nhanh`, `lam_dong` |
   | **Chuẩn bị** (`chuan_bi`) | `T2M 20–28 °C` (đêm `T2M_MIN <= 22 °C`) **AND** `RH2M > 90%` (sương mù/mưa phùn) **AND** `days_in_condition >= 3 ngày` `[chưa xác minh]` (tăng mạnh nếu `ndvi - normal >= +0,10` `[chưa xác minh]`) | `de_nhanh`, `lam_dong`, sát `tro_bong` |
   | **Khẩn** (`khan`) | `days_in_condition >= 5 ngày` `[chưa xác minh]` (`T2M 24–28 °C`, `RH2M > 90%`) ngay cửa sổ **`tro_bong`** (trước/sau trổ 5–7 ngày) **OR** bản tin BVTV tỉnh cảnh báo dịch cấp độ cao **OR** đã thấy đốm mắt én lan rộng trên lá đòng | `tro_bong`, `de_nhanh` (giống nhiễm) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `disease_risk(dao_on) >= chuan_bi` **AND** `ndvi` vượt `normal >= +0,10` → nguy cơ nổ dịch gấp đôi do lá non mềm dư đạm.
   - `disease_risk(dao_on) >= chuan_bi` **AND** `field_water == false` (khô hạn) → bệnh đạo ôn nặng thêm vì cây mất sức đề kháng và rễ hút Silic kém.
4. **Hành động / Phương án & Điều kiện bỏ qua / chặn:**
   - **Phương án 1 (`chuan_bi` / `khan` – Bắt buộc ngưng đạm & giữ nước):** **Ngưng hoàn toàn bón phân đạm (Urê) và phân bón lá giàu đạm**; **chặn rút khô AWD**, giữ mực nước mặt ruộng ổn định **3–5 cm**; liên hệ ngay cán bộ BVTV địa phương thăm đồng kiểm tra vết mắt én hoặc bảo vệ cổ bông đúng thời điểm. **Cấm phun xịt buổi sáng lúc lúa đang phơi màu (`tro_bong`)** (nếu cần xử lý theo chỉ định BVTV chỉ làm **chiều mát sau 15:00**); **cấm phun thuốc hóa học `< 10–14 ngày` trước thu hoạch.** *Lời nông dân:* *"Mấy bữa nay trời mát có sương mù, ẩm độ trên 90% kéo dài dễ nổ bệnh đạo ôn lắm. Bà con NGƯNG ngay phân Urê và phân bón lá, giữ đều 3–5 phân nước trên ruộng và đi vạch lá non coi có đốm mắt én không để báo cán bộ BVTV xã tới hướng dẫn xử lý kịp vào chiều mát."*
   - **Bỏ qua:** Thời tiết chuyển nắng ráo ấm áp (`T2M > 30 °C`, `RH2M < 80%`), ruộng sạch bệnh và lá màu xanh sáng cân đối; hoặc đã sát ngày gặt (`< 10–14 ngày`, cấm dùng thuốc hóa học).
5. **Giải quyết xung đột đa chỉ số:** Nếu đang đúng cửa sổ rút nước giữa vụ AWD (`de_nhanh`, 28–35 NSG) mà `disease_risk(dao_on) == khan`: **tạm HOÃN/CHẶN rút khô ruộng AWD**, giữ nước 3–5 cm để kìm bệnh đạo ôn ổn định trước rồi mới tính rút nước nếu còn trong cửa sổ.
6. **Nguồn trích dẫn uy tín:** Cục BVTV & IRRI Rice Knowledge Bank (`T2M` 20–27/28 °C, tối thích 24–28 °C, `RH > 90%`, sương mù/mưa phùn); Quy trình 1P5G (ngưng đạm & không rút cạn nước khi chớm đạo ôn) `[chưa xác minh số ngày streak 3/5 ngày]`.

#### F.2. Bệnh Bạc lá / Cháy bìa lá vi khuẩn (`bac_la`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Gây ra bởi vi khuẩn *Xanthomonas oryzae* pv. *oryzae*. Bùng phát mạnh sau **mưa giông + gió mạnh** (`PRECTOTCORR >= 25–30 mm/ngày` & `WS2M >= 5–6 m/s` `[chưa xác minh]` làm lá va đập trầy xước để vi khuẩn xâm nhập) kết hợp nền nhiệt ấm **25–34 °C (tối thích 25–30 °C)** và ẩm độ **`RH2M >= 85–90%`** kéo dài **`days_in_condition >= 2–3 ngày`** `[chưa xác minh]`, đặc biệt trên ruộng thừa đạm (`ndvi > normal`).
   - *Quy đổi nông dân:* "Trời ấm nóng lại gặp mưa giông gió giật dễ làm rách lá, vi khuẩn xâm nhập gây cháy bìa lá vi khuẩn".
2. **Bảng ngưỡng 4 mức (`disease_risk.level` cho `bac_la`):**
   | Mức độ | Điều kiện kích phát (`T2M`, `WS2M`, `PRECTOTCORR`, `RH2M`, `days_in_condition`) | Giai đoạn mẫn cảm nhất |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | Gió nhẹ (`WS2M < 3–4 m/s`), `RH2M < 75–80%`, `PRECTOTCORR == 0`, không mưa giông, tán thoáng | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `T2M 25–34 °C` (tối thích `25–30 °C`) **AND** `RH2M >= 85–90%` `[chưa xác minh]` **AND** có mưa rào giông nhẹ | `de_nhanh`, `lam_dong` |
   | **Chuẩn bị** (`chuan_bi`) | `T2M 25–34 °C` (tối thích `25–30 °C`) **AND** `RH2M >= 85–90%` **AND** (`PRECTOTCORR >= 25–30 mm/ngày` **AND/OR** `WS2M >= 5–6 m/s` `[chưa xác minh]`) trong `days_in_condition >= 2–3 ngày` `[chưa xác minh]` (tăng mạnh khi `ndvi > normal`) | `lam_dong`, `tro_bong` |
   | **Khẩn** (`khan`) | Mưa giông gió mạnh (`PRECTOTCORR >= 25–30 mm/ngày` + `WS2M >= 5–6 m/s` `[chưa xác minh]`) kéo dài `days_in_condition >= 2–3 ngày` `[chưa xác minh]` đúng `lam_dong`/`tro_bong` **OR** bản tin BVTV báo bạc lá + thực địa chóp/mép lá đòng có vết vàng gợn sóng, giọt dịch đục | `lam_dong`, `tro_bong` (đặc biệt Hè Thu, Thu Đông) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `PRECTOTCORR >= 25–30 mm/ngày` **AND** `WS2M >= 5–6 m/s` **AND** `stage IN ["lam_dong", "tro_bong"]` → kích hoạt cảnh báo thăm đồng ngay sau giông.
   - `disease_risk(bac_la) >= chuan_bi` **AND** đang lịch bón đón đòng → **bỏ hoàn toàn Urê** (vì bón đạm lúc này làm vi khuẩn bùng phát cháy trắng bộ lá đòng).
4. **Hành động / Phương án & Điều kiện bỏ qua / chặn:**
   - **Phương án 1 (`chuan_bi` / `khan` – Ngay sau giông gió hoặc chớm thấy cháy bìa lá):** **Cấm bón phân đạm (Urê) và phân bón lá giàu đạm**; **hạ bớt nước ngập sâu** (giữ mực nước vừa phải ổn định hoặc lưu thông nhẹ cho thoáng ruộng, tránh ngập sâu cổ lá); **cấm lội ruộng khi lá còn ướt sương/mưa** để tránh quẹt lây vi khuẩn sang bụi khác; liên hệ ngay cán bộ BVTV địa phương xác định đúng bệnh vi khuẩn để có hướng dẫn xử lý riêng (vì thuốc trừ nấm không trị được vi khuẩn). **Cấm phun xịt buổi sáng lúc lúa phơi màu (`tro_bong`)** (nếu xử lý chỉ làm **chiều mát sau 15:00**); **cấm phun thuốc hóa học `< 10–14 ngày` trước thu hoạch.** *Lời nông dân:* *"Sau cơn mưa giông gió mạnh, lá lúa cọ xát dễ bị vi khuẩn xâm nhập gây cháy bìa lá. Bà con ngưng bón đạm và phân bón lá liền, tháo bớt nước ngập sâu nếu có, hạn chế lội xuống ruộng lúc lá còn ướt và gọi cán bộ BVTV xã hướng dẫn xử lý đúng bệnh vi khuẩn vào chiều mát."*
   - **Bỏ qua:** Thời tiết khô ráo nắng ấm (`RH2M < 75%`, `PRECTOTCORR == 0`), gió nhẹ và bộ lá đòng nguyên vẹn xanh sáng; hoặc lúa đã sát ngày cắt (`< 10–14 ngày`, cấm thuốc hóa học).
5. **Giải quyết xung đột đa chỉ số:** Nếu ruộng có **cả dấu hiệu chớm khô vằn và cháy bìa lá** cùng lúc: hướng dẫn nông dân mang mẫu lá/bẹ ra gặp trực tiếp cán bộ BVTV xã để chẩn đoán phân biệt nấm vs vi khuẩn trước khi can thiệp, tuyệt đối không tự phối trộn thuốc hóa học.
6. **Nguồn trích dẫn uy tín:** Cục BVTV & IRRI (`T2M` 25–34 °C, tối thích 25–30 °C, `RH >= 85–90%`, mưa giông gió mạnh làm xây xát lá); CLRRI (ngưng đạm và không lội ruộng ướt khi có bạc lá vi khuẩn) `[chưa xác minh ngưỡng gió WS2M m/s và days_in_condition >= 2–3 ngày]`.

#### F.3. Bệnh Khô vằn / Đốm vằn (`kho_van`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Nấm *Rhizoctonia solani* lưu tồn trong đất/rơm. Phát triển cực mạnh ở điều kiện **nóng ẩm mưa nhiều** (`T2M` **28–32 °C**, `RH2M >= 85–90%`) trong ruộng sạ dày, bón thừa đạm (`ndvi > normal`), tán giao kín um tùm (`ndvi >= 0,70`).
   - *Quy đổi nông dân:* "Trời nóng ẩm oi bức, lúa sạ dày rậm gốc dễ bị nấm đốm vằn ăn từ bẹ gốc lên lá đòng".
2. **Bảng ngưỡng 4 mức (`disease_risk.level` cho `kho_van`):**
   | Mức độ | Điều kiện kích phát (`T2M`, `RH2M`, `days_in_condition`, tán lá `ndvi`) | Giai đoạn mẫn cảm nhất |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | Mật độ thoáng, `RH2M < 75–85%`, khô ráo | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `T2M 28–32 °C` **AND** `RH2M 85–90%` `[chưa xác minh]` (`1–2 ngày`) **AND** giai đoạn giao tán `ndvi >= 0,70` | Cuối `de_nhanh`, `lam_dong` |
   | **Chuẩn bị** (`chuan_bi`) | `T2M 28–32 °C` **AND** `RH2M > 90%` (hoặc `>= 85–90%`) kéo dài `days_in_condition >= 3 ngày` `[chưa xác minh]` kèm mưa rào nóng ẩm và tán rậm (`ndvi >= 0,70` / vượt `normal`) | `lam_dong`, `tro_bong` |
   | **Khẩn** (`khan`) | `days_in_condition >= 5 ngày` `[chưa xác minh]` xen mưa rào + nắng nóng tại `lam_dong`/`tro_bong` **OR** vết vằn da hổ đã leo quá 1/2 thân lên tới bẹ lá đòng/cổ bông | `lam_dong`, `tro_bong`, đầu `chin` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `T2M 28–32 °C` **AND** `RH2M >= 85–90%` **AND** `stage IN ["lam_dong", "tro_bong"]` **AND** nông dân từng giữ ngập nước sâu liên tục không AWD → bệ phóng mạnh cho khô vằn.
4. **Hành động / Phương án & Điều kiện bỏ qua / chặn:**
   - **Phương án 1 (`chuan_bi` / `khan` – Phát hiện vằn da hổ dưới bẹ gốc):** **Ngưng bón phân đạm (Urê) và phân bón lá giàu đạm**; **hạ mực nước ngập sâu** xuống nông 2–3 cm hoặc rút thoáng gốc (trừ khi đang đúng tuần `tro_bong` thì giữ ẩm vừa phải, không rút khô kiệt); rẽ hàng tạo thông thoáng gốc nếu có thể, dọn sạch cỏ bờ (ký chủ phụ); nếu vết bệnh leo quá 1/3–1/2 chiều cao thân lên gần lá đòng thì liên hệ cán bộ BVTV địa phương hướng dẫn xử lý kịp thời. **Cấm phun xịt buổi sáng lúc lúa phơi màu (`tro_bong`)** (nếu xử lý chỉ làm **chiều mát sau 15:00**); **cấm phun thuốc hóa học `< 10–14 ngày` trước thu hoạch.** *Lời nông dân:* *"Trời nóng ẩm mưa rào là nấm đốm vằn hay bò từ gốc lên. Bà con vạch bẹ gần mặt nước coi có đốm vằn da hổ không; nếu thấy bệnh bắt đầu leo cao thì ngưng đạm, tháo bớt nước sâu cho thoáng gốc và báo cán bộ BVTV xã chỉ cách chặn lại trước khi ăn tới lá đòng."*
   - **Bỏ qua:** Ruộng sạ thưa theo 1P5G (`70–100 kg/ha`), có rút nước AWD giữa vụ và gốc lúa sạch thoáng; hoặc lúa đã sát ngày gặt (`< 10–14 ngày`, cấm thuốc hóa học).
5. **Giải quyết xung đột đa chỉ số:** Khác với đạo ôn thích mát (`20–28 °C`), khô vằn thích nóng (`28–32 °C`). Khi `T2M` dao động quanh `28 °C` trong mùa mưa Hè Thu: cảnh báo thăm đồng kiểm tra **cả trên lá (đạo ôn/bạc lá) lẫn dưới bẹ gốc (khô vằn)** cùng một lượt.
6. **Nguồn trích dẫn uy tín:** Cục BVTV & IRRI (nhiệt độ tối thích khô vằn `28–32 °C`, ẩm độ bão hòa dưới tán kín); QĐ 145/QĐ-TT-CLT (giảm giống sạ 70–100 kg/ha và rút nước AWD giúp giảm mạnh bệnh khô vằn).

#### F.4. Bệnh Lem lép hạt (`lem_lep_hat`) giai đoạn trổ – ngậm sữa
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Do tổ hợp hơn 11–12 loài nấm và vi khuẩn (*Burkholderia glumae*) tấn công vỏ trấu ngay lúc hoa lúa mở phơi màu (`tro_bong`) và đầu vô gạo (`chin`) khi gặp **`RH2M >= 85%` kéo dài**, mưa dông xen nắng nóng (`T2M ~26–32 °C`) hoặc gió mạnh (`PRECTOTCORR >= 10–20 mm/ngày` & `WS2M >= 5 m/s` `[chưa xác minh]`) làm trầy xát vỏ trấu và đọng ẩm gié bông, cộng thêm nhện gié/bọ xít hôi. (Ghi chú đối chiếu schema: `app/assets/knowledge/catalog.json` hiện tại mới khai báo `disease_risk` cho 3 bệnh `dao_on`, `bac_la`, `kho_van`; `lem_lep_hat` đã được đồng bộ 1 mã duy nhất trên cả 3 báo cáo nghiên cứu để đề xuất bổ sung vào `catalog.json`).
   - *Quy đổi nông dân:* "Mưa gió ẩm ướt đúng lúc lúa trổ phơi màu dễ làm bông bị lem đen vỏ trấu và lép hạt".
2. **Bảng ngưỡng 4 mức (`disease_risk.level` cho `lem_lep_hat`):**
   | Mức độ | Điều kiện kích phát (`stage`, `T2M`, `RH2M`, `PRECTOTCORR`, `WS2M`, `days_in_condition`) | Giai đoạn áp dụng |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | Ngoài giai đoạn mẫn cảm (`nay_mam`, `de_nhanh`), hoặc lúc trổ nắng ráo (`RH2M < 75–80%`, không mưa lúc phơi màu), hoặc `chin` chắc hạt | `tro_bong` – đầu `chin` |
   | **Theo dõi** (`theo_doi`) | `stage IN ["lam_dong", "tro_bong"]` **AND** dự báo `RH2M >= 80–85%` `[chưa xác minh]` (hoặc vụ trước có tiền sử lem lép) | Sắp trổ (`lam_dong` muộn) |
   | **Chuẩn bị** (`chuan_bi`) | `stage == "tro_bong"` **AND** `T2M 26–32 °C` **AND** (`RH2M >= 85%` **AND/OR** `PRECTOTCORR >= 10–20 mm/ngày` hoặc `WS2M >= 5 m/s` `[chưa xác minh]`) trong `days_in_condition >= 2–3 ngày` `[chưa xác minh]` | `tro_bong` (trước & sau trổ) |
   | **Khẩn** (`khan`) | `stage == "tro_bong"` (đến đầu `chin`) **AND** mưa dông liên tiếp + `RH2M > 90%` `days_in_condition >= 2–3 ngày` `[chưa xác minh]` **OR** đồng thời `disease_risk(dao_on/bac_la) >= chuan_bi` / có nhện gié | `tro_bong` – đầu `chin` |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `stage == "tro_bong"` **AND** (`PRECTOTCORR` có mưa **OR** `RH2M >= 85%`) **AND** `disease_risk(dao_on/bac_la)` đang cao → nguy cơ **kép đạo ôn cổ bông + lem lép hạt** cực lớn.
4. **Hành động / Phương án & Điều kiện bỏ qua / chặn:**
   - **Phương án 1 (`chuan_bi` / `khan` – Dự báo mưa ẩm đúng tuần trổ bông):** Giữ mực nước ngọt **3–5 cm** ổn định (không rút khô AWD lúc trổ để cây khỏe chống lép); **cấm bón đạm (Urê) và phân bón lá giàu đạm** nuôi đòng muộn; **liên hệ cán bộ BVTV địa phương** để được hướng dẫn biện pháp bảo vệ bông trước trổ và sau trổ đều. **Cấm phun xịt buổi sáng lúc lúa đang mở vỏ trấu phơi màu (`tro_bong`)** (chỉ thực hiện **chiều mát sau 15:00** khi lúa đã khép vỏ trấu); **cấm phun thuốc hóa học `< 10–14 ngày` trước thu hoạch.** *Lời nông dân:* *"Tuần lúa trổ mà trời mưa gió ẩm cao từ 85% trở lên rất dễ làm lem đen lép hạt. Bà con đừng bón thêm đạm hay xịt phân kích thích lá gì nữa, giữ đều 3–5 phân nước, liên hệ cán bộ BVTV xã hướng dẫn phòng ngừa đúng hai cữ lúc mới lú trổ và sau trổ đều vào buổi chiều mát."*
   - **Bỏ qua:** Lúa trổ gặp nắng ráo nhẹ, gió êm, ẩm độ dưới 75–80% và đã qua pha ngậm sữa chắc xanh (`< 10–14 ngày` trước cắt cấm thuốc hóa học).
5. **Giải quyết xung đột đa chỉ số:** Nếu mưa dầm liên tục suốt 3 ngày đúng lúc lúa trổ (`chuan_bi`/`khan`): **KHÔNG cố ra ruộng phun xịt dưới trời mưa** (vừa trôi hết, vừa rửa hạt phấn tăng tỷ lệ lép); đợi ráo mặt bông vào **buổi chiều mát tạnh sau 15:00** mới thao tác theo hướng dẫn BVTV.
6. **Nguồn trích dẫn uy tín:** Cục BVTV, ĐH Cần Thơ (CTU) & Viện Lúa ĐBSCL CLRRI (`lem_lep_hat` phát triển mạnh ở `RH >= 85%`, mưa bão/gió mạnh lúc trổ; khuyến cáo cữ phòng trước trổ & sau trổ vào chiều mát).


#### F.5. Rầy nâu & Bệnh Vàng lùn – Lùn xoắn lá (`ray_nau`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Rầy nâu (*Nilaparvata lugens*) vừa chích hút gây "cháy rầy" vừa là môi giới truyền bệnh virus Vàng lùn – Lùn xoắn lá (VL–LXL). Phát triển thuận lợi ở `T2M` **25–30 °C**, `RH2M` cao (`>= 80–85%`), lúa bón thừa đạm (`ndvi > normal`), ruộng sạ rải rác không né rầy (nghỉ sau `harvest < 21 ngày`) hoặc khi ruộng xung quanh vừa thu hoạch hết (`neighbor_flooded_pct` tụt nhanh → rầy di trú dồn về). Ngưỡng phòng trừ Cục BVTV tham chiếu: trước trổ **`>= 1.000 con/m²`** (hoặc **2–3 con/tép**, rầy cám tuổi 1–3); sau trổ **`>= 2.000 con/m²`** `[chưa xác minh biến thiên theo giống kháng]`. (Ghi chú đối chiếu schema: `app/assets/knowledge/catalog.json` hiện tại mới khai báo `disease_risk` cho 3 bệnh `dao_on`, `bac_la`, `kho_van`; `ray_nau` là **mở rộng nông học đề xuất bổ sung vào `catalog.json`**).
   - *Quy đổi nông dân:* "Bà con vạch gốc lúa đếm xem có mấy con rầy cám trên một tép và theo dõi lịch rầy vào đèn của xã/tỉnh".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Điều kiện kích phát (`T2M`, `RH2M`, nghỉ đất `< 21d`, bản tin bẫy đèn, mật độ thực địa) | Giai đoạn mẫn cảm nhất |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | `< 1 con/tép`, thiên địch nhiều, tuân thủ sạ né rầy (cách ly `>= 21–30 ngày`), hoặc ruộng đang nghỉ sạch lúa chét | Toàn vụ |
   | **Theo dõi** (`theo_doi`) | `T2M 25–30 °C`, `RH2M >= 80%` `[chưa xác minh]` ở vùng có lịch sử rầy / `ndvi > normal` **OR** ruộng lân cận sắp/vừa `harvest` | `nay_mam`, `de_nhanh`, `chin` |
   | **Chuẩn bị** (`chuan_bi`) | Điều kiện trên **AND** (nghỉ sau `harvest < 21 ngày` `[chưa xác minh]` **OR** bản tin BVTV tỉnh báo rầy vào bẫy đèn rộ **OR** thực địa chạm **1–2 con/tép** `[chưa xác minh]` **OR** từng phun thuốc sớm `< 40 NSG`) | `de_nhanh`, `lam_dong`, `tro_bong` |
   | **Khẩn** (`khan`) | Bản tin Chi cục BVTV báo rầy di trú/rầy cám nở rộ **OR** thực địa đạt **`>= 2–3 con/tép`** (`>= 1.000 con/m²` trước trổ; `>= 2.000 con/m²` sau trổ, rầy tuổi 1–3) **OR** `ndvi` tụt cục bộ bất thường (nghi cháy rầy) | `tro_bong`, `chin` (cháy rầy); `nay_mam` (VL–LXL) |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - Bản tin BVTV báo rầy di trú rộ **AND** `stage == "sau_gat"`/`truoc_vu` → kích hoạt **né rầy**, giữ đất trống tối thiểu `21–30 ngày` trước khi sạ.
   - Rầy cao tại `de_nhanh`/`lam_dong` **AND** `ndvi` quá cao → ngưng phân đạm ngay và dâng nhẹ mực nước ngọt.
4. **Hành động / Phương án & Điều kiện bỏ qua / chặn:**
   - **Phương án 1 (`chuan_bi` / `khan` – Phát hiện rầy cám tuổi 1–3 chạm ngưỡng):** **Cấm phun thuốc trừ sâu phổ rộng sớm `< 40 NSG`** (bảo vệ thiên địch); **ngưng bón phân đạm (Urê) và phân bón lá giàu đạm**; **chặn rút khô AWD** khi rầy cao, dâng nhẹ mực nước ngọt **3–5 cm** che phần gốc rầy trú ẩn (giúp thiên địch ăn rầy và hạn chế rầy đẻ trứng vào bẹ); **liên hệ ngay cán bộ BVTV địa phương** kiểm tra tỷ lệ rầy mang virus và tuổi rầy để có hướng dẫn xử lý chọn lọc. **Cấm phun buổi sáng lúc lúa phơi màu (`tro_bong`)** (nếu xử lý chỉ làm chiều mát sau 15:00); **cấm phun thuốc hóa học `< 10–14 ngày` trước thu hoạch** (nếu sát ngày cắt, chuyển sang gặt chạy). *Lời nông dân:* *"Vạch gốc thấy 2–3 con rầy cám trên một tép lúa là đã tới ngưỡng cần xử lý sớm. Bà con ngưng đạm liền, giữ nước ngập gốc 3–5 phân và báo ngay cán bộ BVTV xã tới coi tuổi rầy để hướng dẫn xử lý chọn lọc đúng lúc, tuyệt đối không xịt thuốc phổ rộng sớm dưới 40 ngày hay phun sát ngày cắt dưới 10–14 ngày."*
   - **Bỏ qua:** Mật độ dưới 1 con/tép, rầy trưởng thành đã có nhiều thiên địch nhện/bọ rùa kiểm soát, hoặc lúa còn `< 10–14 ngày` nữa thu hoạch (cắt chạy thay vì phun thuốc vi phạm cách ly).
5. **Giải quyết xung đột đa chỉ số:** Nếu ruộng bị **nhẹ cả sâu cuốn lá (tuổi `< 40 NSG`) và có rầy nâu mật độ thấp (`< 1 con/tép`)**: **KHÔNG phun thuốc trừ sâu ăn lá phổ rộng** vì sẽ diệt hết thiên địch làm rầy nâu bùng phát dữ dội 2 tuần sau đó.
6. **Nguồn trích dẫn uy tín:** Cục BVTV (`T2M` 25–30 °C, ẩm cao; ngưỡng `1.000 con/m²` hoặc 2–3 con/tép trước trổ, `2.000 con/m²` sau trổ; quy trình sạ tập trung né rầy cách ly 21–30 ngày và bảo vệ thiên địch).

#### F.6. Sâu cuốn lá nhỏ (`sau_cuon_la`, `< 40 NSG` vs. giai đoạn giữ lá đòng)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Sâu non (*Cnaphalocrocis medinalis*) cuốn lá ăn diệp lục, thuận lợi ở `T2M 25–29 °C`, `RH2M >= 80%` và tán lá xanh rậm (`ndvi >= normal`). Theo quy trình "1 Phải 5 Giảm" & IPM của Cục BVTV: trong **40 ngày đầu sau gieo (`nay_mam`, `de_nhanh`)**, cây lúa đẻ nhánh và ra lá mới bù rất khỏe, hầu như **không ảnh hưởng năng suất** nếu sâu hại nhẹ–trung bình; chỉ thật sự nguy hiểm từ giai đoạn **làm đòng – trổ (`>= 40–45 NSG`)** khi sâu tấn công **3 lá đòng trên cùng** (sau rộ bướm 5–7 ngày). (Ghi chú đối chiếu schema: `app/assets/knowledge/catalog.json` hiện tại mới khai báo `disease_risk` cho 3 bệnh `dao_on`, `bac_la`, `kho_van`; `sau_cuon_la` là **mở rộng nông học đề xuất bổ sung vào `catalog.json`**).
   - *Quy đổi nông dân:* "Sâu cuốn lá dưới 40 ngày không đáng ngại bằng sâu ăn lá đòng lúc lúa ôm đòng".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Giai đoạn `0–40 NSG` (`nay_mam`, `de_nhanh`) | Giai đoạn `lam_dong` – `tro_bong` (`>= 40 NSG`, bảo vệ lá đòng) |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | Lá bị cuốn rải rác (`< 20–30 con/m²` `[chưa xác minh]` hoặc `< 20%` lá bị cuốn), thiên địch nhiều — áp dụng luật **Không phun `< 40 NSG`** | Sâu dưới `10–20 con/m²` `[chưa xác minh]` hoặc chưa ăn lên lá đòng; hoặc `chin` vàng lá |
   | **Theo dõi** (`theo_doi`) | `T2M 25–29 °C` + `RH2M >= 80%` `[chưa xác minh]` + `ndvi >= normal`, có bướm bay lác đác ngoài đồng | Bướm rộ đầu `lam_dong` (chuẩn bị kiểm tra trứng/sâu non 5–7 ngày sau) |
   | **Chuẩn bị** (`chuan_bi`) | Mật độ cao cục bộ (vẫn ưu tiên theo dõi khả năng tự đền bù của lúa và bảo vệ thiên địch) | `T2M 25–29 °C` + `RH2M >= 80%` kéo dài `3–5 ngày` `[chưa xác minh]` **OR** bướm rộ / sâu non tuổi 1–2 xuất hiện mật độ cao trên 3 lá trên cùng `[chưa xác minh ngưỡng cứng từng giống]` |
   | **Khẩn** (`khan`) | Chỉ khi mật độ cực lớn có nguy cơ ăn trắng toàn bộ ruộng mạ non không còn lá quang hợp `[chưa xác minh]` | `stage IN ["lam_dong", "tro_bong"]` (`>= 40 NSG`) + thời tiết nóng ẩm râm mát trùng tin bướm rộ `5–7 ngày` trước, sâu tuổi 1–2 đang ăn rách trắng **lá đòng** |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `NSG < 40` **AND** sâu cuốn lá dưới ngưỡng gây hại nghiêm trọng → **CẤM phun thuốc trừ sâu phổ rộng**.
   - `stage IN ["lam_dong", "tro_bong"]` (`>= 40 NSG`) **AND** `T2M 25–29 °C` + `RH2M >= 80%` + tin bướm rộ `5–7 ngày` trước → liên hệ BVTV bảo vệ 3 lá đòng.
4. **Hành động / Phương án & Điều kiện bỏ qua / chặn:**
   - **Phương án 1 (`theo_doi` – Giai đoạn `< 40 NSG`):** Giữ ruộng đủ ẩm/nước ổn định, cân đối phân bón (**ngưng bón thừa đạm Urê/phân bón lá giàu đạm**), để tự nhiên và thiên địch kiểm soát; **cấm phun thuốc trừ sâu phổ rộng `< 40 NSG`**. *Lời nông dân:* *"Lúa dưới 40 ngày bị sâu cuốn lá nhẹ thì bà con yên tâm đừng vội xịt thuốc trừ sâu; cây còn sung sẽ đẻ lá mới bù lại hết mà giữ được bầy thiên địch bắt rầy."*
   - **Phương án 2 (`chuan_bi` / `khan` – Giai đoạn `lam_dong`/`tro_bong` `>= 40 NSG` đe dọa lá đòng):** **Ngưng bón thừa đạm**, giữ nước ổn định **3–5 cm**, thăm đồng xác định đúng tuổi sâu non còn nhỏ (tuổi 1–2) và liên hệ cán bộ BVTV địa phương hướng dẫn biện pháp sinh học/chọn lọc an toàn thiên địch. **Cấm phun xịt buổi sáng lúc lúa phơi màu (`tro_bong`)** (chỉ làm **chiều mát sau 15:00**); **cấm phun thuốc hóa học `< 10–14 ngày` trước thu hoạch.** *Lời nông dân:* *"Lúa đang ôm đòng hoặc sắp trổ mà sâu cuốn lá ăn lên tới 3 lá trên cùng thì ảnh hưởng nặng tới hạt. Bà con ngưng đạm, thăm đồng coi tuổi sâu rồi báo cán bộ BVTV xã hướng dẫn xử lý kịp thời vào chiều mát."*
   - **Bỏ qua:** Toàn bộ các đợt sâu cuốn lá nhẹ ở `< 40 NSG`, hoặc lúa đã `chin` vàng lá (`< 10–14 ngày` trước thu hoạch cấm thuốc hóa học).
5. **Giải quyết xung đột đa chỉ số:** Nếu `ndvi` sụt nhẹ 0,06 ở 25 NSG do sâu cuốn lá ăn chóp lá nhưng thiên địch nhiều và trời sắp bón thúc xong: **bỏ qua phun thuốc trừ sâu**, tiếp tục chăm sóc dinh dưỡng cân đối để lúa phục hồi tán sau 10 ngày.
6. **Nguồn trích dẫn uy tín:** Cục BVTV & Quy trình "1 Phải 5 Giảm" / IPM (tuyệt đối không phun thuốc trừ sâu ăn lá trong 40 NSG đầu); IRRI & Plantwise (`T2M 25–29 °C`, `RH >= 80%`, khả năng đền bù lá của lúa giai đoạn đẻ nhánh).

#### F.7. Ngộ độc hữu cơ & Ngộ độc phèn (Rối loạn sinh lý rễ)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* **Ngộ độc hữu cơ** xảy ra khi vùi rơm rạ tươi trong điều kiện ngập nước yếm khí (nghỉ giữa 2 vụ ngắn `< 15–21 ngày`) tạo khí H₂S và axit hữu cơ làm **rễ đen thối, mùi hôi tanh, cây đứng chựng lùn**. **Ngộ độc phèn** xảy ra trên đất phèn bị rút khô nứt rồi mưa ngập lại (`pH < 4,5`), **rễ vàng nâu bám phèn sắt, chóp lá cháy đỏ**.
   - *Quy đổi nông dân:* "Bệnh thối rễ đen nghẹt rễ do rơm rạ chưa mục hoặc ruộng xì phèn vàng đọt".
2. **Bảng ngưỡng 4 mức:**
   | Mức độ | Ngộ độc hữu cơ (`nay_mam`, `de_nhanh`) | Ngộ độc phèn (`pH` nước ruộng) |
   | :--- | :--- | :--- |
   | **Bình thường** (`thap`) | Rễ trắng sáng, mùi bùn bình thường, đất nghỉ đủ `>= 21–30 ngày` | `pH >= 5,5`, rễ trắng khỏe |
   | **Theo dõi** (`theo_doi`) | Nghỉ giữa vụ ngắn (`< 21 ngày`) kèm vùi rơm tươi | `pH 5,0 – 5,4`, chớm ít rễ vàng |
   | **Chuẩn bị** (`chuan_bi`) | Một số rễ ngả nâu đen, bùn hơi hôi, lúa chựng đẻ nhánh (`ndvi` chậm tăng hơn `normal`) | `pH 4,5 – 4,9`, nhiều lá già vàng cam từ chóp |
   | **Khẩn** (`khan`) | **Nhổ bụi thấy rễ đen toàn bộ có mùi thối, đọt lá vàng vọt đứng cây** | **`pH < 4,5`**, nước trong vắt có váng phèn đỏ, rễ teo vàng đỏ không ra rễ trắng |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - Nghỉ giữa 2 vụ `< 21 ngày` (`soil_rest_status`) **AND** `field_water == true` liên tục đầu vụ **AND** `ndvi` chậm tăng → cảnh báo kiểm tra rễ xem có ngộ độc hữu cơ.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`khan` – Phát hiện rễ đen/xì phèn):** **CẤM BÓN PHÂN ĐẠM (Urê)** ngay lập tức (vì rễ hư không hút được, đạm càng làm ngộ độc nặng); tiến hành **tháo xả nước cũ ứ đọng độc chất rồi cấp nước ngọt mới (`< 1,0‰`)**, kết hợp tháo khô nhẹ mặt đất 2–3 ngày (chỉ với ngộ độc hữu cơ trên đất phù sa, **KHÔNG phơi nứt trên đất phèn nặng**) và tham vấn khuyến nông/BVTV bổ sung vôi/Super Lân kích rễ trắng mới trước khi bón phân lại. *Lời nông dân:* *"Nhổ bụi lúa thấy rễ bị đen thối hôi (do rơm rạ ngộp nước) hoặc vàng đỏ do phèn thì TUYỆT ĐỐI NGƯNG rải phân Urê. Phải tháo bỏ nước cũ, thay nước ngọt mới vô và hỏi cán bộ khuyến nông xã cách rải vôi/lân cho ra rễ trắng lại rồi mới bón phân."*
   - **Bỏ qua:** Nhổ bụi thấy đa số rễ trắng mập sáng và đẻ nhánh đều.
5. **Giải quyết xung đột đa chỉ số:** Trên đồng ruộng thường dễ nhầm ngộ độc hữu cơ/phèn (`vàng lá chựng cây`) với **thiếu đạm** nên nông dân hay rải thêm Urê → làm ruộng chết càng nhanh. Hệ thống bắt buộc nhắc quy tắc vàng: **"Thấy lá vàng mà `ndvi` tụt, phải nhổ rễ coi trước khi rải Urê"**.
6. **Nguồn trích dẫn uy tín:** CLRRI & ĐH Cần Thơ (cơ chế ngộ độc hữu cơ do vùi rơm ngập nước; quy trình tháo thay nước + vôi/Lân + ngưng Urê; ngưỡng `pH < 4,5` gây độc phèn).

---

### Nhóm G: Dị thường dữ liệu, Mây che & Độ tin cậy (`confidence`)

#### G.1. Mây che kéo dài (`modis_fill_gap_days = 32`, `max_gap_days = 60`, `max_image_age_days = 30` `[chưa xác minh]`)
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* Mùa mưa ĐBSCL (Hè Thu, Thu Đông) mây dày khiến ảnh quang học HLS/Sentinel-2 bị che khuyết nhiều tuần. Khi khoảng trống không ảnh vượt `30–32 ngày` hoặc `60 ngày`, các chỉ số quang học (`ndvi`, `sow_date_estimate`, quang học `field_water`, `neighbor_flooded_pct`) bị gián đoạn; hệ thống phải chuyển sang dùng Radar Sentinel-1 (`VH`, không xuyên được tán khi `>= -14 dB`), dữ liệu nhiệt/mưa POWER (trễ ~3 ngày, max lag 7 ngày) hoặc hạ `confidence`.
   - *Quy đổi nông dân:* "Trời nhiều mây lâu ngày hình vệ tinh chụp không rõ xuống mặt ruộng, độ chắc chắn của số liệu giảm xuống mức Thấp".
2. **Bảng ngưỡng 4 mức (theo thời gian khuyết ảnh & trễ dữ liệu):**
   | Mức độ | Tuổi ảnh vệ tinh quang học / dữ liệu nguồn | Trạng thái hệ thống (`confidence`) |
   | :--- | :--- | :--- |
   | **Bình thường** (`cao`) | Ảnh mới `<= 10–12 ngày` (`water.fresh_days = 12` `[chưa xác minh]`), WEATHER POWER trễ `<= 3 ngày` | `confidence == "cao"`, đầy đủ thông số |
   | **Theo dõi** (`vua`) | Khuyết ảnh quang học `13 – 24 ngày` (`event_max_gap_days = 24` `[chưa xác minh]`), vẫn có radar hỗ trợ | `confidence == "vua"` |
   | **Chuẩn bị** (`thap`) | Khuyết ảnh `25 – 59 ngày` (`max_image_age_days = 30` `[chưa xác minh]`), hoặc lúa đã giao tán `ndvi >= 0,70` che mặt nước | `confidence == "thap"`, ưu tiên hỏi nông dân xác nhận thực địa |
   | **Khẩn** (`confidence == "thap"`, `value == null`) | Khuyết ảnh `>= 60 ngày` (`max_gap_days = 60` `[chưa xác minh]`) hoặc POWER trễ quá `7 ngày` (`MAX_LAG_DAYS = 7`) | **Ngừng phát khuyến cáo tự động dựa trên chỉ số bị khuyết** (`null`), chuyển sang hướng dẫn thăm đồng thủ công |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `confidence == "thap"` **OR** `field_water == null` (`ndvi >= 0,70`) → hệ thống **KHÔNG tự ra lệnh bơm/tháo cứng**, mà chuyển sang câu hỏi xác minh 1 chạm với nông dân.
   - `measure_scope == "cum_ruong"` (`diện tích < 0,5 ha` hoặc `< 3` ô ảnh) → **LUÔN đính kèm nhãn `"kiểm theo cánh đồng"`** trong mọi lời giải thích độ xanh/nước.
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`theo_doi` / `chuan_bi` – `confidence == "thap"` hoặc dự báo đổi đột ngột):** Hệ thống hiển thị minh bạch lý do (*"Trời nhiều mây / lúa đã rậm che kín / ô đo theo vùng rộng 9 cây số"*), yêu cầu nông dân xác nhận bằng mắt thường (mực nước ống AWD, độ xanh bảng LCC, vị mặn/bút đo) trước khi làm theo gợi ý. *Lời nông dân:* *"Mấy tuần nay trời âm u nhiều mây (hoặc lúa đã giáp tán rậm quá), từ trên cao không nhìn rõ mặt ruộng. Bà con chịu khó ra đồng ngó ống đo nước và màu lá thật tại ruộng nhà mình trước khi quyết định bơm nước hay rải phân nhé."*
   - **Phương án 2 (Dự báo thời tiết/mặn đổi đột ngột trong 24–48 giờ):** Khi dự báo mới đảo chiều trái ngược bản tin hôm qua (ví dụ hôm qua báo nắng kéo dài, hôm nay báo bão lớn hoặc mặn về sớm 3 ngày): gửi thông báo cập nhật ưu tiên (high priority) giải thích rõ điều gì vừa thay đổi so với khuyến cáo cũ (như hoãn sạ, hoãn bón đạm, dời ngày cắt). *Lời nông dân:* *"Dự báo thời tiết và độ mặn hôm nay vừa đổi khác hẳn hôm qua. Bà con coi kỹ tin mới để kịp dời ngày sạ, hoãn bón phân hoặc tranh thủ cắt lúa cho an toàn nhé."*
   - **Bỏ qua:** Khi `confidence == "cao"` hoặc `"vua"` và dự báo thời tiết/mặn ổn định đồng nhất.
5. **Giải quyết xung đột đa chỉ số:** Nguyên tắc bất di bất dịch của hệ thống `FieldMate`: **Quan sát thực địa tại ruộng (mực nước thật, bút đo mặn, tim đèn, vết bệnh, ngày sạ thật) LUÔN thắng mọi chỉ số vệ tinh/mô hình có `confidence == "thap"` hoặc độ phân giải thô (`soil_moisture_anomaly` 9 km, `measure_scope == "cum_ruong"` 120 m).**
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`fresh_days = 12`, `event_max_gap_days = 24`, `max_image_age_days = 30`, `modis_fill_gap_days = 32`, `max_gap_days = 60`, `min_area_ha = 0.5` `[chưa xác minh]`); `pipeline/indices/weather.py` (`MAX_LAG_DAYS = 7`); `contracts/daily-indices.schema.json`.

#### G.2. `measure_scope == "cum_ruong"`, trễ dữ liệu POWER (`MAX_LAG_DAYS = 7`) & dự báo đảo chiều
1. **Ý nghĩa nông học & Cách quy đổi sang ngôn ngữ nông dân:**
   - *Kỹ thuật:* (1) **`measure_scope == "cum_ruong"`**: Ở ĐBSCL (đặc biệt Trà Cú, Tiền Giang, Bến Tre), nhiều thửa lúa chỉ rộng `0,2–0,4 ha` (2–4 công), nhỏ hơn ngưỡng `min_area_ha = 0,5 ha` hoặc chứa `< 3` ô ảnh sạch (`min_clean_cells = 3` trong `rules.sample.json` `[chưa xác minh]`). Hệ thống tự mở rộng vùng lấy mẫu sang **cụm ruộng bán kính `cluster_radius_m = 120 m`** (`~3–5 ha`, yêu cầu độ tương quan `cluster_min_corr >= 0,8` và `cluster_min_cells = 33` `[chưa xác minh]`) và gán nhãn `"kiểm theo cánh đồng"`. (2) **Trễ dữ liệu khí tượng POWER (`MAX_LAG_DAYS = 7 ngày`)**: Bình thường `weather.py` trễ ~3 ngày; nếu trễ vượt 7 ngày, các chỉ số tính từ POWER (`water_deficit_7d`, `gdd`, `disease_risk`) phải hạ `confidence == "thap"` hoặc trả `null`. (3) **Dự báo đảo chiều đột ngột (`forecast_flip`)**: Khi bản tin mưa/gió hoặc mặn (`salinity_forecast_max`) thay đổi trái ngược trong 24–48 giờ so với bản tin trước.
   - *Quy đổi nông dân:* "Ruộng nhỏ quá nên máy gom chung cả chòm ruộng xung quanh để đọc độ xanh và nước ('kiểm theo cánh đồng'); hoặc số liệu thời tiết mấy hôm nay về chậm / dự báo vừa đổi chiều gấp, bà con ra ruộng ngó lại cho chắc ăn".
2. **Bảng ngưỡng 4 mức (`confidence` & phạm vi đo):**
   | Mức độ | Phạm vi đo (`measure_scope`) & Trễ dữ liệu POWER (`lag_days`) | Biến động dự báo (`forecast`) | Trạng thái hệ thống & Hành động |
   | :--- | :--- | :--- | :--- |
   | **Bình thường** (`cao`) | Diện tích thửa `>= 0,5 ha` (`>= 3` ô sạch, `measure_scope == "thua"`); POWER trễ `<= 3 ngày` | Dự báo 3–7 ngày ổn định, không đảo chiều | `confidence == "cao"`, khuyến cáo bình thường theo thửa |
   | **Theo dõi** (`vua`) | `measure_scope == "cum_ruong"` nhưng đồng bộ cao (`cluster_min_corr >= 0,8`); hoặc POWER trễ `4–5 ngày` `[chưa xác minh]` | Dự báo mưa/mặn bắt đầu dịch chuyển biên độ nhẹ | `confidence == "vua"`, kèm nhãn **"kiểm theo cánh đồng"** |
   | **Chuẩn bị** (`thap`) | `measure_scope == "cum_ruong"` ở vùng sạ lệch lịch (tương quan thấp `< 0,8`) hoặc POWER trễ `6–7 ngày` | Dự báo thời tiết/mặn **đảo chiều mạnh** trong 24–48 giờ (ví dụ: từ nắng sang mưa bão hoặc mặn về sớm) | `confidence == "thap"` + gắn cờ ưu tiên cao giải thích sự thay đổi dự báo |
   | **Khẩn** (`confidence == "thap"`, `value == null`) | POWER trễ **`> 7 ngày`** (`MAX_LAG_DAYS = 7`) hoặc không tìm đủ `cluster_min_cells` sạch vì mây che | Bão/áp thấp đổ bộ khẩn cấp hoặc mặn thực đo miệng cống vượt dự báo | **Ngừng suy diễn tự động các chỉ số bị trễ (`null`)**, phát cảnh báo thực địa khẩn |
3. **Tương tác đa chỉ số & Quy tắc kết hợp:**
   - `measure_scope == "cum_ruong"` **AND** (`ndvi` hoặc `field_water` lệch cảm nhận nông dân) → giữ nguyên số liệu nhưng giải thích rõ đang đọc chung cả cụm `120 m` ("kiểm theo cánh đồng"), nhắc kiểm tra bằng bảng LCC và ống AWD tại ruộng mình.
   - `POWER lag > 7 ngày` **AND** `stage IN ["lam_dong", "tro_bong"]` → tạm dừng tự động hóa lịch `water_deficit_7d` / `gdd`, chuyển sang nhắc kiểm tra tim đèn 1–3 mm và mực nước 3–5 cm trực tiếp.
   - `forecast_flip == true` (mưa lớn/gió mạnh hoặc mặn `>= 1,5‰` về sớm hơn 3 ngày) → ghi đè thông báo cũ (hoãn sạ, hoãn bón phân, cắt chạy hoặc đóng cống ngay).
4. **Hành động / Phương án & Điều kiện bỏ qua:**
   - **Phương án 1 (`theo_doi` / `chuan_bi` – `measure_scope == "cum_ruong"`):** Hiển thị nhãn *"kiểm theo cánh đồng"*; nhắc nông hộ đối chiếu màu lá (LCC), mực nước ống AWD và lịch sạ riêng của thửa nhà mình nếu xung quanh sạ lệch ngày hoặc trồng xen cây khác. *Lời nông dân:* *"Thửa ruộng nhà mình hơi nhỏ nên hình chụp từ trên cao phải gộp chung với mấy ruộng sát vách trong cụm cánh đồng để đọc. Nếu nhà mình sạ sớm hay trễ hơn hàng xóm, bà con nhớ ngó màu lá và mực nước ngay trên ruộng mình để quyết định cho trúng nhé."*
   - **Phương án 2 (`chuan_bi` / `khan` – POWER trễ `> 5–7 ngày` hoặc dự báo đảo chiều gấp):** Thông báo thẳng phần số liệu nào đang cập nhật chậm và điều gì vừa đổi chiều so với hôm qua (dời ngày sạ, hoãn rải Urê, rút/trữ nước gấp). *Lời nông dân:* *"Tin thời tiết và mực mặn hôm nay vừa đổi khác hẳn hôm qua (hoặc số liệu đo đang về trễ hơn bình thường). Bà con khoan làm theo lịch cũ mà kiểm tra lại tin mới và ra đồng ngó thực tế ruộng mình trước khi bơm nước hay rải phân."*
   - **Bỏ qua:** Thửa lớn `>= 0,5 ha` (`measure_scope == "thua"`), POWER trễ `<= 3 ngày`, `confidence == "cao"` và dự báo ổn định.
5. **Giải quyết xung đột đa chỉ số:** Nếu `measure_scope == "cum_ruong"` báo `ndvi` tụt hoặc `field_water == false` nhưng ruộng nhà nông dân đã bơm nước riêng và lúa vẫn xanh tốt (vì hàng xóm xung quanh vừa cắt lúa hoặc phơi đất): **LUÔN ưu tiên xác nhận thực địa của nông hộ** và không tự phát lệnh bơm/bón phân dựa trên tín hiệu trộn của cụm `120 m`.
6. **Nguồn trích dẫn uy tín:** `pipeline/config/rules.sample.json` (`min_area_ha = 0.5`, `min_clean_cells = 3`, `cluster_radius_m = 120`, `cluster_min_corr = 0.8`, `cluster_min_cells = 33` `[chưa xác minh]`); `pipeline/indices/weather.py` (`MAX_LAG_DAYS = 7`); `docs/01-y-tuong/he-thong-hoa-y-tuong.md` mục 3.2 & 3.4.


---

## PHẦN 3: BẢNG TỔNG HỢP LUẬT LOGIC CHUẨN HÓA (RULE ENGINE)

*Ghi chú quy ước bảng:* Các ngưỡng thực nghiệm hoặc tham chiếu mẫu config chưa kiểm chứng riêng theo tiểu vùng/giống ĐBSCL giữ nguyên nhãn `[chưa xác minh]`. Toàn bộ lời hiển thị tới nông hộ từ bảng luật này tuân thủ danh sách từ cấm kỹ thuật trong `catalog.json`.

| Mã việc / cảnh báo | Giai đoạn (`stage`) | Điều kiện kích hoạt (`index + op + value`) | Điều kiện BỎ QUA / CHẶN (`Skip / Block`) | Mức cảnh báo | Phương án (1–3 + Bỏ qua) | Dấu hiệu kiểm vệ tinh | Nguồn trích dẫn |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `chuan_bi_mua_sa` | `truoc_vu` | `stage == "truoc_vu"` **AND** (`rain_onset != null` **OR** `rain_onset_15d_prob >= 70%` `[chưa xác minh]`) **AND** `salinity_forecast_max < 1,0‰` | **CHẶN** nếu `salinity_forecast_max >= 2,0‰` (`>= 1,0‰` cần rửa ngọt) **OR** khoảng cách từ `harvest` vụ trước `< 14 ngày` sau ĐX (`< 2–3 tuần` lịch tỉnh) **OR** `rain_onset_lag_days >= 15` & `prob < 40%` `[chưa xác minh]` | `chuan_bi` / `khan` | PA1: Rửa mặn/phèn & cày san phẳng; PA2: Hoãn sạ chờ ngọt & đủ `>= 14 ngày` (2–3 tuần); Bỏ qua: Đã sạ | `flooded` → `bare` → `green_up` | `QĐ 4043` mục 3, `CV 1805 Vĩnh Long`, `Đài KTTV Nam Bộ`, `climate.py` |
| `xu_ly_phen_man_truoc_vu` | `truoc_vu` | `stage == "truoc_vu"` **AND** (nền phèn `pH < 5,0` **OR** đất nhiễm mặn `>= 2,0‰`) **AND** có nguồn ngọt `< 1,0‰` | **CHẶN** mở cống nếu nguồn ngoài `>= 1,0–1,3‰` | `chuan_bi` | PA1: Ngâm 2–3 ngày xả rửa (2–3 lần); PA2: Bón lót Lân/vôi theo `pH_KCl` (`ĐH Cần Thơ`); Bỏ qua: Phù sa ngọt | `water_up` → `water_down` | CLRRI, ĐH Cần Thơ |
| `quan_ly_nuoc_nay_mam` | `nay_mam` | `NSG 0–6` **AND** (`field_water == true` sâu/mưa to `50–100 mm/24 giờ` `QĐ 18/2021` **OR** `field_water == false` nứt trắng ở 7–10 NSG) | **BỎ QUA** bơm nếu 1–6 NSG bùn còn đủ ẩm; **CHẶN** lấy nước nếu mặn `>= 1,3–2,0‰` (tốt nhất `< 1,0‰`) | `chuan_bi` / `khan` | PA1: Rút cạn mặt giữ ẩm 1–6 NSG; PA2: Nhử nước `2–3 cm` (tối đa `5 cm`) ở 7–10 NSG; Bỏ qua: Ẩm đều | `field_water` (`false` 1–6d → `water_up` 7–10d) | `QĐ 4043` mục 1.4a, `QĐ 18/2021`, CLRRI |
| `bon_thuc_1` | `nay_mam` | `NSG 7–10` (`gdd ~120–170` `[chưa xác minh]`) **AND** rễ trắng mới **AND** mặn `< 1,0‰` | **CHẶN** nếu rễ đen ngộ độc hữu cơ / `pH < 4,5` **OR** mặn `>= 1,3–2,0‰` **OR** sắp mưa ngập | `chuan_bi` | PA1: Bón Đạm+Lân cân đối (nước 2–3 cm); PA2: Hoãn Urê thay nước giải độc rễ; Bỏ qua: Mới mưa bão | `green_up` tăng `ndvi` 14–20 NSG | 1P5G, `QĐ 4043`, CLRRI |
| `bon_thuc_2` | `de_nhanh` | `NSG 18–22` (ngắn ngày; `22–25` dài ngày) **AND** `LCC < 4` **AND** `disease_risk(dao_on, bac_la) < chuan_bi` | **GIẢM/BỎ ĐẠM** nếu `LCC >= 4` / `ndvi > normal +0,10` `[chưa xác minh]`; **CHẶN** nếu đang có đạo ôn/bạc lá hoặc mặn cao | `chuan_bi` / `khan` | PA1: Bón cân đối theo LCC; PA2: Cắt Urê giữ nước 3–5 cm trị bệnh trước; Bỏ qua: Lá xanh đen/sắp bão | `ndvi` tăng đều không tụt chòm | CLRRI, 1P5G, Cục BVTV |
| `awd_rut_nuoc` | `de_nhanh` | `NSG 25–39` (sau thúc 2 `>= 5d`) **AND** `salinity_forecast_max < 1,0‰` (14d tới) **AND** `disease_risk(dao_on) < chuan_bi` **AND** `pH >= 5,0` | **CHẶN AWD** nếu mặn 7–14d tới `>= 1,0‰` (sắp đòng–trổ) **OR** đang đạo ôn lá **OR** đất phèn nặng `pH < 4,5` **OR** `neighbor_flooded_pct > 70%` `[chưa xác minh]` | `chuan_bi` / `khan` | PA1: Phơi `>= 3d` tới ống `−10..−15 cm`; PA2: Hủy AWD bơm trữ ngọt vì sắp mặn; PA3: Rút nhẹ theo ròng; Bỏ qua: Đủ chuẩn | `water_down >= 3d` → `water_up` | `QĐ 4043` 1.4b, IRRI AWD, `Chi cục Cần Thơ 2026` |
| `bon_don_dong` | `lam_dong` | `NSG 38–42` (`TGST − 50` ngày; `stage_by_heat == "lam_dong"`) **AND** tim đèn `1–3 mm` **AND** nước ngọt `3–5 cm` | **BỎ URÊ** (chỉ Kali) nếu `LCC >= 4` / `ndvi > normal +0,10`; **HOÃN** nếu chưa có tim đèn hoặc đang có đạo ôn/bạc lá/mặn `>= 1,0‰` | `chuan_bi` / `khan` | PA1: Bón Đạm+Kali chuẩn 1P5G; PA2: Bỏ Urê phòng bệnh; Bỏ qua: Chưa tim đèn/sắp giông | `ndvi` giữ ổn định vùng tán kín `>= 0,7` | `QĐ 4043`, CLRRI, 1P5G |
| `cho_nuoc` | `lam_dong`, `tro_bong` | `water_deficit_7d >= 20 mm` `[chưa xác minh]` **AND** `salinity_forecast_max < 1,0‰` **AND** ngoài kỳ AWD/rút chín | **CHẶN** nếu `salinity_forecast_max >= 1,0‰` **OR** ruộng thực tế còn `3–5 cm` (tối đa `5 cm`); **HẠ TIN CẬY** nếu `field_water == null` | `chuan_bi` / `khan` | PA1: Bơm cấp nước ngọt 3–5 cm (tối đa 5 cm); PA2: Xác minh ống đo AWD; Bỏ qua: Đã đủ nước/vừa mưa | `water_up` (nếu `ndvi < 0,7`); thực địa | `catalog.json`, FAO-56, `QĐ 4043` 1.4b, `Chi cục Cần Thơ 2026` |
| `tru_nuoc_ngot` | `lam_dong`, `tro_bong` | `salinity_forecast_max >= 1,0‰` (`Chi cục Cần Thơ 2026` – ngưỡng đơn) trong `7–14 ngày` tới **AND** kênh hiện còn `< 1,0‰` | **CHẶN mở cống** nếu kênh hiện tại đã `>= 1,0‰` ở `lam_dong`/`tro_bong` | `chuan_bi` / `khan` | PA1: Hủy AWD bơm trữ 3–5 cm (tối đa 5 cm) + đầy mương; PA2: Đóng chặt cống dùng ao trữ; Bỏ qua: Vùng ngọt hoàn toàn | Kiểm tra trước khi `ndvi >= 0,7` + bút đo mặn | `catalog.json`, `Chi cục Cần Thơ 2026 [toàn văn]`, `QĐ 4043` 1.4b |
| `block_bom_man` | Mọi giai đoạn | `salinity_forecast_max >= 1,0‰` tại `lam_dong`, `tro_bong` (`Chi cục Cần Thơ 2026`) **OR** `>= 1,3–2,0‰` tại `nay_mam` / vượt chuẩn `>= 4,0‰` `[mốc nhóm]` mọi giai đoạn | Cho phép mở cống thoáng qua CHỈ KHI đo thực địa miệng cống lúc ròng kiệt `< 1,0‰` | `khan` | PA1: Khóa chặt bọng/cống tuyệt đối, ngưng đạm; PA2: Dùng ao trữ ngọt cục bộ; Bỏ qua: Nước ngoài `< 1,0‰` | Không đo trực tiếp được độ mặn từ vệ tinh | `Chi cục Cần Thơ 2026`, `FAO-29 Bảng 4`, `QCVN 08:2023` |
| `han_nong_tro` | `tro_bong` (`lam_dong` muộn) | `stage == "tro_bong"` **AND** (`heat_days_35c >= 1 ngày` với `T2M_MAX >= 35 °C`) `[chưa xác minh]`; **nâng mức `khan`** khi kèm `RH2M >= 85%` (`Weerakoon 2008`) | **CHẶN bơm** nếu nguồn mặn `>= 1,0‰`; **CẤM phun** buổi sáng 8–12h lúc phơi màu | `chuan_bi` / `khan` (`RH2M >= 85%`) | PA1: Giữ nước ngọt 3–5 cm (tối đa 5 cm); PA2: Giữ kín ẩm tối đa nếu ngoài sông mặn; Bỏ qua: Đã có 3–5 cm ngọt | `ndvi` đạt đỉnh không suy sụp sớm | `Jagadish 2007 [tóm tắt]`, `Weerakoon 2008 [tóm tắt]`, `QĐ 18/2021`, `QĐ 4043` 1.4b |
| `ret_tro` | `nay_mam`, `tro_bong` | (`stage == "tro_bong"` **AND** `T2M_MIN < 18–20 °C`) **OR** (`stage IN ["nay_mam", "lam_dong"]` **AND** `T2M_MIN < 15–18 °C`) | **CHẶN ngập sâu** tràn đọt nếu `nay_mam` 0–5 NSG | `chuan_bi` / `khan` | PA1: Giữ mực nước ngọt 4–5 cm ấm gốc/đòng; PA2: Ngưng đạm chờ ấm; Bỏ qua: `T2M_MIN >= 21 °C` | Theo dõi `ndvi` phục hồi sau đợt lạnh | IRRI |
| `canh_bao_dao_on` | `de_nhanh`, `lam_dong`, `tro_bong` | `T2M 20–28 °C` (`T2M_MIN <= 22 °C`) **AND** `RH2M > 90%` **AND** `days_in_condition >= 3d` `[chưa xác minh]` (tăng cấp `khan` nếu `>= 5d` tại `tro_bong` / bản tin BVTV / `ndvi - normal >= +0,10`) | **BỎ QUA** khi `T2M > 30 °C` & `RH2M < 80%`, ruộng sạch; **CHẶN** bón Urê/lá giàu đạm; **CHẶN** rút khô AWD (giữ 3–5 cm); **CẤM** phun sáng khi phơi màu (`tro_bong`, chỉ chiều mát sau 15:00); **CẤM** phun `< 10–14d` trước gặt | `theo_doi` → `khan` | PA1: Ngưng Urê/lá, giữ nước 3–5 cm (hoãn AWD); PA2: Gọi BVTV xã xử lý chiều mát nếu cần; Bỏ qua: Khô ráo sạch bệnh | `ndvi` không sụt chòm; tránh dư đạm `ndvi` cao | Cục BVTV, IRRI, 1P5G |
| `canh_bao_bac_la` | `de_nhanh`, `lam_dong`, `tro_bong` | `T2M 25–34 °C` (tối thích `25–30 °C`) **AND** `RH2M >= 85–90%` **AND** (`PRECTOTCORR >= 25–30 mm/ngày` **AND/OR** `WS2M >= 5–6 m/s` `[chưa xác minh]`) trong `days_in_condition >= 2–3d` `[chưa xác minh]` | **BỎ QUA** nếu nắng ráo lặng gió sạch lá (`RH2M < 75%`); **CHẶN** bón Urê/lá giàu đạm; **CHẶN** ngập sâu (hạ mực nước ngập); **CẤM** lội ruộng ướt; **CẤM** phun sáng phơi màu (`tro_bong`, chỉ chiều mát sau 15:00); **CẤM** phun `< 10–14d` trước gặt | `theo_doi` → `khan` | PA1: Ngưng đạm, hạ nước ngập sâu, không lội ruộng ướt; PA2: Gọi BVTV chẩn đoán vi khuẩn xử lý chiều mát; Bỏ qua: Nắng ráo sạch bệnh | `ndvi` đỉnh giữ phẳng | Cục BVTV, IRRI, CLRRI |
| `canh_bao_kho_van` | `de_nhanh` muộn, `lam_dong`, `tro_bong`, đầu `chin` | `T2M 28–32 °C` **AND** `RH2M >= 85–90%` (khép tán `ndvi >= 0,70`) trong `days_in_condition >= 3d` (`khan` nếu `>= 5d` xen mưa nóng tại `lam_dong`/`tro_bong` hoặc leo `> 1/2` thân) `[chưa xác minh]` | **BỎ QUA** ở `nay_mam`, `RH2M < 75–85%`, sạ thưa thoáng gốc; **CHẶN** bón Urê/lá giàu đạm; **CHẶN** giữ ngập sâu (hạ nước thoáng gốc, trừ `tro_bong` không rút khô kiệt); **CẤM** phun sáng phơi màu (`tro_bong`); **CẤM** phun `< 10–14d` trước gặt | `theo_doi` → `khan` | PA1: Ngưng đạm, hạ nước ngập cho thoáng gốc, dọn cỏ bờ; PA2: Gọi BVTV nếu leo quá 1/2 thân (chiều mát); Bỏ qua: Thoáng sạch | `ndvi` tán ổn định không sụt sớm | Cục BVTV, IRRI, QĐ 145 |
| `canh_bao_lem_lep_hat` | `lam_dong` muộn, `tro_bong`, đầu `chin` | `stage == "tro_bong"` (hoặc sát trổ) **AND** `T2M 26–32 °C` **AND** (`RH2M >= 85%` + `PRECTOTCORR >= 10–20 mm/ngày` hoặc `WS2M >= 5 m/s` `[chưa xác minh]`) trong `days_in_condition >= 2–3d` `[chưa xác minh]` (tăng cấp `khan` nếu mưa dông + `RH2M > 90%` hoặc kèm `dao_on`/nhện gié) | **BỎ QUA** ngoài kỳ trổ hoặc nắng ráo `RH2M < 75–80%`; **CHẶN** bón đạm/lá muộn; **CHẶN** rút khô lúc trổ (giữ 3–5 cm); **HOÃN** phun khi đang mưa; **CẤM** phun sáng phơi màu (`tro_bong`, chỉ chiều mát sau 15:00); **CẤM** phun `< 10–14d` trước gặt | `theo_doi` → `khan` | PA1: Ngưng đạm, giữ nước 3–5 cm, kiểm tra nhện gié/bọ xít; PA2: Gọi BVTV bảo vệ bông 2 cữ chiều mát; Bỏ qua: Nắng ráo sạch bông | Theo dõi `ndvi` sau trổ không tụt gãy | Cục BVTV, CTU, CLRRI |
| `canh_bao_ray_nau` | Mọi giai đoạn (nhất là `nay_mam`, `tro_bong`, `chin`) | `T2M 25–30 °C` + `RH2M >= 80%` `[chưa xác minh]` + (nghỉ vụ `< 21d` **OR** bẫy đèn BVTV rộ **OR** hàng xóm vừa `harvest` **OR** thực địa `>= 2–3 con/tép` / `1.000–2.000 con/m²`) | **CẤM** phun thuốc trừ sâu phổ rộng `< 40 NSG` (bảo vệ thiên địch); **CHẶN** bón Urê/lá; **CHẶN** rút khô AWD khi rầy cao (dâng nhẹ 3–5 cm); **CẤM** phun sáng phơi màu (`tro_bong`); **CẤM** phun hóa học `< 10–14d` trước gặt; **BỎ QUA** nếu `< 1 con/tép` | `theo_doi` → `khan` | PA1: Ngưng đạm, giữ nước 3–5 cm, gọi BVTV xã coi tuổi 1–3; PA2: Gặt chạy sớm nếu `< 10–14d` trước cắt; Bỏ qua: Dưới ngưỡng | `ndvi` tụt cục bộ bất thường (nghi cháy rầy) | Cục BVTV, IRRI |
| `canh_bao_sau_cuon_la` | `nay_mam`, `de_nhanh`, `lam_dong`, `tro_bong` | - Nhánh A (`< 40 NSG`): phát hiện sâu cuốn lá ở `nay_mam`/`de_nhanh`.<br>- Nhánh B (`>= 40 NSG`): `stage IN ["lam_dong", "tro_bong"]` **AND** `T2M 25–29 °C` + `RH2M >= 80%` `[chưa xác minh]` + `ndvi >= normal` + tin bướm rộ `5–7d` trước / sâu non tuổi 1–2 hại 3 lá đòng | **Nhánh A (`< 40 NSG`): CẤM / BỎ QUA phun thuốc trừ sâu phổ rộng** (lúa tự bù lá, giữ thiên địch).<br>**Nhánh B (`>= 40 NSG`): CHẶN** bón Urê/lá giàu đạm; **CẤM** phun sáng phơi màu (`tro_bong`, chỉ chiều mát sau 15:00); **CẤM** phun `< 10–14d` trước gặt | `theo_doi` (`< 40 NSG`) / `chuan_bi`–`khan` (`>= 40 NSG`) | PA1 (`< 40 NSG`): Theo dõi tự bù lá & bảo vệ thiên địch; PA2 (`>= 40 NSG`): Ngưng đạm, gọi BVTV xử lý chọn lọc bảo vệ 3 lá đòng vào chiều mát; Bỏ qua: Dưới ngưỡng | `ndvi` phục hồi (`< 40d`) / giữ phẳng lá đòng | 1P5G, IPM, Cục BVTV, Plantwise |
| `ngo_doc_huu_co_phen` | `nay_mam`, `de_nhanh` | Rễ đen hôi / váng phèn (`pH < 4,5`) **OR** (`nghỉ vụ < 14 ngày` sau ĐX + ngập liên tục + `ndvi` tăng chậm bất thường) | **CẤM TUYỆT ĐỐI bón Urê** khi rễ đen/cháy phèn; **CẤM phơi khô nứt** trên đất phèn `pH < 4,5` | `khan` | PA1: Tháo xả nước độc thay nước ngọt mới (`< 1,0‰`); PA2: Tham vấn rải vôi/Lân kích rễ trắng; Bỏ qua: Rễ trắng khỏe | `ndvi` thấp hơn `normal >= 0,11` đầu vụ | CLRRI, ĐH Cần Thơ |
| `rut_nuoc_chot_gat` | `chin` | Còn `7–15 ngày` trước ngày cắt dự kiến (`85–90%` hạt vàng để cắt theo `QĐ 4043`; `80–85%` theo `IRRI RKB`; rút trước 7–15d) | **HOÃN rút nước** nếu hạt mới ngậm sữa (`> 18d` trước cắt); **CẤM phun BVTV** `< 10–14d` trước cắt; cắt chạy `80–85%` nếu sắp bão | `chuan_bi` / `khan` | PA1: Tháo kiệt nước cứng đất cho máy gặt; PA2: Chốt gặt 85–90% chín (80–85% theo `IRRI RKB`); Bỏ qua: Sớm/nắng an toàn | Sự kiện `harvest` (`ndvi` tụt sau cắt) | `QĐ 4043` 1.4c & 2a, 1P5G, `IRRI RKB Harvesting`, Cục BVTV |
| `xu_ly_rom_va_say` | `sau_gat` | Vừa ghi nhận `harvest` (`PRECTOTCORR` mưa ẩm cần sấy `<= 24h` theo `QĐ 4043` 2b; FIRMS báo nhiệt cháy đồng) | **CẤM đốt rơm ngoài đồng**; **CẤM cày vùi rơm tươi ngập nước** khi nghỉ `< 14 ngày` sau ĐX (`< 2–3 tuần`); **CẤM ủ lúa tươi ẩm quá 24 giờ** | `chuan_bi` / `khan` | PA1: Cuốn rơm khỏi ruộng hoặc ủ *Trichoderma* khô ráo; PA2: Sấy cơ giới về `<= 14%` ẩm (giống `<= 13,5%`); Bỏ qua: Cân tươi tại bờ | Không có điểm cháy FIRMS; `bare` sạch | `QĐ 4043` 2b–2c & 3, `ST145`, `TB 196 Hà Tĩnh`, `IRRI RKB Drying`, FIRMS |
| `quyet_dinh_luan_canh_dat` | `sau_gat` (trước vụ `>= 14d`) | `soil_rest_status IN ["lam_lien_tuc", "lam_lien_tuc_lau_nam"]` (`>= 3–9 vụ` lúa liên tiếp `[chưa xác minh]`) | **KHÓA giữ lúa (CẤM đổi màu)** nếu `flood_frequency >= 0,5` `[chưa xác minh]` **OR** `neighbor_flooded_pct > 70%` `[chưa xác minh]`; **BẮT BUỘC nghỉ `>= 14 ngày` sau ĐX / `2–3 tuần` lịch tỉnh** | `theo_doi` / `chuan_bi` | PA1: Nghỉ `>= 14d` (`2–3 tuần`) & xen 1 vụ đậu xanh/bắp nếu đất cao ráo; PA2: Giữ lúa/xả lũ nếu hay ngập; Bỏ qua: Vùng lũ sâu | `bare >= 14d`; `flood_frequency`, `neighbor_flooded_pct` | `catalog.json`, `soil_log.py`, `QĐ 4043` mục 3, `CV 1805 Vĩnh Long`, `NĐ 112/2024` |
| `xu_ly_do_tin_cay_thap` | Toàn vụ | `confidence == "thap"` (`cloud gap >= 25–60d` / POWER lag `> 7d` / `ndvi >= 0,7` che mặt nước) **OR** `measure_scope == "cum_ruong"` | **KHÔNG tự phát lệnh bơm/tháo cứng** dựa trên riêng `field_water == null` hoặc `soil_moisture_anomaly` (lưới 9 km) | `theo_doi` / `chuan_bi` (`confidence == "thap"`, `value == null`) | PA1: Gắn nhãn "kiểm theo cánh đồng" & nhắc xác minh ống AWD/LCC/bút mặn thực tế; Bỏ qua: `confidence cao/vua` | Ghi nhận khoảng trống ảnh > 24–60d | `rules.sample.json`, `weather.py`, `water.py` |


---

## PHẦN 4: GIAO THỨC GIẢI TRÌNH & ĐÁP ỨNG THẮC MẮC (Q&A PROTOCOL)

Mỗi khi nông hộ, khuyến nông viên hoặc kỹ sư dự án chất vấn một con số ngưỡng hay một khuyến cáo ("Làm" hoặc "Bỏ qua") từ hệ thống, trợ lý phải trả lời theo đúng 2 khung chuẩn dưới đây và trình bày song song hai lớp (Kỹ thuật & Nông dân ĐBSCL).

### 4.1. Khung Giải trình Ngưỡng (6 điểm bắt buộc)
1. **Nguồn gốc & Trạng thái xác minh:** Nêu rõ cơ quan ban hành/tài liệu gốc (CLRRI, `QĐ 4043/QĐ-BNNMT`, `Chi cục TT&BVTV TP Cần Thơ 2026`, `Jagadish 2007`, `Weerakoon 2008`, Cục BVTV, IRRI, FAO-29/FAO-56...) hoặc nói thẳng `[chưa xác minh]` kèm khoảng tham khảo thực nghiệm nếu chưa có số đo riêng cho giống/xã đó.
2. **Cơ chế sinh lý / thủy văn / bệnh lý:** Giải thích *tại sao* vượt con số đó thì cây lúa tổn thất (ví dụ: ở `tro_bong` hạt phấn bất dục từ `>= 33,7 °C` lúc phơi màu và rủi ro tăng mạnh khi `RH2M >= 85%`, hay giai đoạn làm đòng–trổ cần nước tưới `< 1,0‰`).
3. **Biên độ dung sai theo giống, vụ & nền đất:** Chỉ rõ con số có thể xê dịch bao nhiêu tùy giống (OM5451 88–95 ngày vs ST24/25 103–110 ngày), mùa vụ (ĐX lạnh vs HT nóng) và loại đất (phù sa vs phèn `pH < 4,5` hay vùng mặn Trà Cú).
4. **Tương tác bắt buộc với chỉ số khác:** Không bao giờ xét đơn lẻ 1 chỉ số — phải đọc kèm toán tử logic (`AND`/`OR`/`NOT`) với giai đoạn (`stage`), mặn, bệnh và trạng thái `confidence`.
5. **Dấu hiệu thực địa để nông dân tự kiểm chứng:** Đưa cách kiểm đơn giản bằng mắt/dụng cụ tại ruộng (xem tim đèn 1–3 mm, ngó ống AWD `−10..−15 cm`, so màu lá LCC, bấm bút đo mặn, nhổ bụi soi rễ trắng/đen, đếm rầy trên tép).
6. **Chuẩn hóa 2 lớp diễn đạt:**
   - *Lớp kỹ thuật:* Nêu chính xác mã biến, toán tử (`>=`, `<=`, `==`), đơn vị SI/kỹ thuật.
   - *Lớp nông dân ĐBSCL:* Dùng câu ngắn, thân thiện, đơn vị "phần ngàn", "công", "phân nước", "độ xanh X trên 10", **tuyệt đối không dùng các từ kỹ thuật cấm** trong danh sách hệ thống.

### 4.2. Khung Giải trình Hành động & Điều kiện Bỏ qua / Hoãn / Cấm
1. **Lý do thực hiện ngay:** Làm đúng thời điểm cứu được bao nhiêu phần năng suất / giảm được bao nhiêu chi phí phân, nước, thuốc.
2. **Lý do BỎ QUA / HOÃN / CẤM (vì sao "không làm" lại lợi hơn "cố làm"):** Chứng minh rủi ro nếu máy móc làm theo lịch (ví dụ: rải Urê khi trời mù đạo ôn → sụp lá; bơm nước mặn `>= 2,0‰` cứu khô lúc trổ → chết trắng bông; xịt thuốc sâu cuốn lá `< 40 NSG` → giết thiên địch gây nổ rầy cuối vụ).
3. **Nguyên tắc giải quyết xung đột vệ tinh vs. thực địa:** Khi có mâu thuẫn, **quan sát thực tế tại ruộng luôn là chân lý tối cao**, nhất là khi dữ liệu đạt `confidence == "thap"`, lưới vùng rộng (`soil_moisture_anomaly` 9 km) hoặc cụm đồng 120 m (`measure_scope == "cum_ruong"`).
4. **Ranh giới an toàn BVTV:** Khi giải thích phương án xử lý dịch hại, chỉ nêu giải pháp canh tác/nước/phân và thời điểm gọi cán bộ BVTV xã; **không tự kê tên thuốc thương mại hay liều lượng pha phun**.

---

### 4.3. Chín tình huống Q&A thực tế & liên thông vùng ĐBSCL (Lúa ↔ Cây màu ↔ Kho bệnh ↔ Nguồn Trà Cú)

#### Tình huống 1: Ruộng đang trổ khô cạn, nắng nóng `36 °C` nhưng sông ngoài mặn `2,2‰` (Trà Cú)
- **Câu hỏi của nông hộ:** *"Lúa đang trổ mà ruộng khô sắp nứt đất, trời nắng 36 độ nóng hừng hực. Nước ngoài sông đang 2 phần ngàn 2, tui bơm liều một nước vô cho mát bông rồi mai tính được không?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Kích hoạt xung đột:* `stage == "tro_bong"` **AND** (`T2M_MAX = 36 °C >= 35 °C`, `heat_days_35c >= 1`) **AND** `water_deficit_7d >= 20 mm` `[chưa xác minh]` **đối đầu** `salinity_forecast_max = 2,2‰ >= 1,0‰`.
  - *Quyết định (`khan` – `block_bom_man` / `tru_nuoc_ngot`):* **CẤM TUYỆT ĐỐI mở cống bơm nước `2,2‰`** (`Chi cục TT&BVTV TP Cần Thơ 2026 [toàn văn]`: giai đoạn `lam_dong`/`tro_bong` yêu cầu nước tưới `< 1,0‰`; theo `FAO-29 Bảng 4`, `1,3‰` là ngưỡng bắt đầu giảm năng suất tiềm năng toàn vụ). Khô nứt nhẹ ẩm bùn vẫn còn cơ hội hồi nếu có mưa/xả ngọt, còn đưa muối `2,2‰` vào vùng rễ nông thì ảnh hưởng nặng không rửa kịp trước khi thụ phấn.
  - *Kiểm chứng:* Dùng khúc xạ kế/bút đo ngay miệng cống vào đỉnh nước ròng kiệt (chỉ bơm chớp nhoáng nếu đo thực tế `< 1,0‰`, lý tưởng `< 0,8‰`).
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Tuyệt đối ĐỪNG bơm nước 2 phần ngàn 2 vô lúc này nha chú! Lúa đang trổ bông là lúc sợ mặn nhất: từ 1 phần ngàn trở lên là đã phải đóng cống giữ nước ngọt sẵn chứ đừng nói 2 phần ngàn rưỡi, đưa vào dễ làm lép trắng cả bông không cứu nổi đâu. Nếu bùn dưới chân vẫn còn hơi ẩm thì chú đóng chặt cống giữ kín độ ẩm đó lại, kiếm ao trữ ngọt trong vườn châm nhẹ nếu có, hoặc canh ngay con nước ròng kiệt đo tận miệng cống thấy ngọt xuống dưới 1 phần ngàn mới dám bơm chớp nhoáng một chút."*

#### Tình huống 2: Tới ngày thứ 30 lịch AWD nhưng dự báo 10 ngày tới mặn vượt `1,0–2,0‰` hoặc ruộng chớm đạo ôn
- **Câu hỏi của nông hộ:** *"Nghe khuyến nông dạy 1 Phải 5 Giảm tới 28–30 ngày phải rút nước phơi ruộng. Nay lúa tui đúng 30 ngày rồi mà sao trợ lý lại biểu giữ nước không cho tháo?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Cơ chế xung đột:* Đúng cửa sổ `de_nhanh` (`25–39 NSG`) cho `awd_rut_nuoc`, nhưng kích hoạt **điều kiện chặn (Block AWD)** do: (a) `salinity_forecast_max >= 1,0‰` trong `7–14 ngày` tới (đến lúc `lam_dong` cần bơm nước ngọt 3–5 cm trở lại thì ngoài sông đã vượt ngưỡng `< 1,0‰`, không còn nước đạt chuẩn để bơm) **OR** (b) `disease_risk(dao_on) >= chuan_bi` / thực địa có đốm mắt én (rút khô làm cây giảm sức đề kháng và nấm đạo ôn bùng nhanh hơn).
  - *Nguồn:* `QĐ 4043/QĐ-BNNMT` mục 1.4b & `Chi cục TT&BVTV TP Cần Thơ 2026` (AWD là tưới ướt–khô linh hoạt *khi nguồn nước bơm lại đạt ngọt `< 1,0‰` và ruộng khỏe*, không làm máy móc trên vùng sắp mặn hay đang nổ đạo ôn/xì phèn `pH < 4,5`).
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Rút nước phơi ruộng rất tốt để cứng cây, nhưng phải bảo đảm lúc bơm nước lại thì ngoài sông còn nước ngọt. Dự báo tuần tới ngoài sông lên mặn trên 2 phần ngàn rồi (hoặc ruộng mình đang chớm bệnh đạo ôn), nếu giờ tháo cạn ra thì tới lúc lúa ôm đòng sẽ không còn nước ngọt mà bơm lại nữa. Nên kỳ này mình hoãn phơi ruộng lại, giữ sẵn 3–5 phân nước ngọt trong ruộng và đóng kín cống cho an toàn qua đợt đòng–trổ nhé."*

#### Tình huống 3: Trợ lý báo cả vùng khô `-30%`, sao lại bắt nông dân tự ra nhìn ống nước thay vì ra lệnh bơm?
- **Câu hỏi của nông hộ:** *"Màn hình báo độ ẩm đất vùng khô hụt 30% so với mọi năm, sao phần nước mặt ruộng lại ghi 'tin cậy thấp' và biểu tui tự ra đồng coi ống đo nước?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Giải thích hai tầng dữ liệu:* (1) `soil_moisture_anomaly = -30%` đo trên ô lưới thô **9 km** nên luôn có `confidence = "thap"` (phản ánh hạn chung của cả xã/huyện chứ không biết riêng ruộng có đê bao đã bơm hôm qua chưa). (2) `field_water == null` (`confidence == "thap"`) vì hoặc tán lúa đã giao kín (`ndvi >= 0,70`, radar `VH >= -14 dB`) khiến cảm biến không xuyên xuống thấy mặt nước dưới tán, hoặc trời nhiều mây kéo dài `> 24–30 ngày`, hoặc ruộng nhỏ `< 0,5 ha` phải đọc theo cụm đồng `120 m` (`measure_scope = "cum_ruong"`).
  - *Quy tắc:* Không tự phát lệnh bơm máy móc khi không chắc mực nước thực tế tại ruộng để tránh tốn tiền dầu oan.
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Số liệu báo khô 30% kia là đo chung cả vùng rộng chừng 9 cây số quanh xã mình thôi, còn ruộng nhà mình có đê bao bơm riêng hay chưa thì máy không thấy chắc được — nhất là lúc lúa đã xanh rậm rạp che kín mặt đất hoặc mấy bữa nay trời nhiều mây quá. Trợ lý không muốn xúi bà con mở máy bơm tốn tiền dầu oan nếu trong ruộng vẫn còn 3–4 phân nước, nên nhờ bà con ra liếc ống đo nước tại ruộng mình cho chắc ăn 100%."*

#### Tình huống 4: Lúa 22 ngày lá hơi vàng / bị sâu cuốn lá mà trợ lý cấm rải Urê và cấm xịt thuốc sâu
- **Câu hỏi của nông hộ:** *"Lúa mới 22 ngày thấy lá hơi vàng và có sâu cuốn lá lai rai, hàng xóm kêu rải gấp bao Urê với xịt thuốc trừ sâu cho xanh mướt. Sao trợ lý lại cản?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Bẫy nhầm lẫn vàng lá (`nay_mam`/`de_nhanh`):* Nếu `ndvi` tụt bất thường ở ruộng nghỉ giữa vụ ngắn `< 21 ngày` hoặc đất phèn (`pH < 4,5`), nguyên nhân thường là **ngộ độc hữu cơ (rễ đen hôi)** hoặc **xì phèn**, KHÔNG phải thiếu đạm → rải thêm Urê khi rễ đã thối làm tăng ngộ độc và cháy rễ nặng hơn; hoặc nếu thời tiết đang `T2M 20–28 °C` + `RH2M > 90%` (`disease_risk(dao_on) >= chuan_bi`), rải Urê làm bùng phát đạo ôn lá.
  - *Quy tắc `< 40 NSG` với sâu cuốn lá (1P5G/IPM – Cục BVTV):* Trước 40 NSG cây lúa ra lá mới bù hoàn toàn; phun thuốc sâu phổ rộng sớm giết sạch nhện, bọ rùa, ong ký sinh → gây tái bộc phát rầy nâu cuối vụ.
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Thấy lá vàng ở lúa non, bà con ĐỪNG vội rải Urê liền mà hãy nhổ thử vài bụi lên coi bộ rễ trước: nếu rễ đen có mùi hôi (nghẹt rễ rơm rạ) hoặc đỏ quạch (xì phèn) mà rải Urê vô là rễ càng cháy hư luôn, phải thay nước ngọt với rải vôi lân giải độc trước. Còn sâu cuốn lá dưới 40 ngày tuổi thì kệ nó lai rai không sao hết, lúa tự ra lá mới bù kịp; mình mà xịt thuốc sâu sớm là chết sạch thiên địch, tới gần trổ rầy nâu nó bùng lên còn khổ gấp mấy lần."*

#### Tình huống 5: Làm lúa liên tiếp 5 vụ rồi sao trợ lý khóa không cho đổi qua trồng đậu xanh?
- **Câu hỏi của nông hộ:** *"Hệ thống báo ruộng tui làm lúa 5 vụ liền đất mệt rồi, nhưng tới khi tui bấm coi chuyển qua trồng đậu xanh vụ tới thì lại bị khóa 'giữ lúa'. Có mâu thuẫn không?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Hai lớp logic tách biệt (`soil_log.py` & `catalog.json`):* (1) Bộ đếm lịch sử đất ghi nhận `consecutive_rice_seasons = 5 >= rice_streak (4)` → `soil_rest_status = "lam_lien_tuc"` (khuyến nghị đất *cần* nghỉ/đổi cây trồng). (2) Tuy nhiên điều kiện thủy văn thực địa cho thấy `flood_frequency = 0,6 >= 0,5` `[chưa xác minh]` (hơn nửa số năm bị ngập tháng 8–11) **HOẶC** `neighbor_flooded_pct = 75% > 70%` `[chưa xác minh]` (xung quanh đang ngập nước thấm ngang). Cây màu (`dau_xanh`, `bap`) úng rễ là chết sạch chỉ sau 24–48 giờ ngập nước → khóa chuyển màu là để **bảo vệ nông hộ khỏi mất trắng vốn liếng**.
  - *Lối ra đúng:* Giữ mô hình lúa nhưng chuyển từ 3 vụ sang **2 vụ lúa + 1 vụ xả lũ nghỉ đất lấy phù sa** (hoặc nghỉ tối thiểu `>= 30–60 ngày/năm`), vẫn giải quyết bài toán mỏi đất mà an toàn thủy văn.
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Không mâu thuẫn đâu chú ơi: đúng là đất nhà mình làm lúa 5 vụ liền đã mệt rồi, nhưng đồng chỗ mình mấy năm nay mùa nước hay ngập sâu hoặc hơn 7 phần ruộng hàng xóm xung quanh đều đang ngâm nước. Đậu xanh với bắp chỉ chịu được đất khô ráo; trồng xuống đó nước ngoài ruộng hàng xóm thấm qua là úng chết sạch cây hết. Cách hay nhất cho vùng trũng này là mình vẫn giữ làm lúa nhưng bỏ bớt 1 vụ để xả lũ nghỉ đất 1–2 tháng đón phù sa tự nhiên, đất vừa khỏe lại mà không sợ mất vốn."*

#### Tình huống 6: Thửa nhỏ `< 0,5 ha` (`cum_ruong`) Trà Cú mùa mưa mây che (`field_water == null`, `confidence == "thap"`) đang `lam_dong` gặp mưa gió kích hoạt `bac_la` đúng lịch đón đòng
- **Câu hỏi của nông hộ:** *"Ruộng nhà tui ở Trà Cú có 3 công thôi, đang lúa Hè Thu 42 ngày đúng lịch đón đòng mà hôm qua mới mưa dông gió giật mạnh. Sao máy báo nước ruộng 'không thấy rõ / tin cậy thấp', gắn chữ 'kiểm theo cánh đồng' rồi lại cấm tui rải Urê đón đòng?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Liên thông Nhóm G (`G.1`, `G.2`) + Nhóm F (`F.2 bac_la`) + Việc 4.1 (`bon_don_dong`):* (1) Thửa 3 công (`0,3 ha < min_area_ha = 0,5 ha`) nên hệ thống chuyển sang `measure_scope == "cum_ruong"` (`cluster_radius_m = 120 m`, nhãn `"kiểm theo cánh đồng"`). (2) Mùa mưa Hè Thu mây dày và lúa `lam_dong` giao tán (`ndvi >= 0,70`) khiến `field_water == null` (`confidence == "thap"`), nên máy không tự khẳng định mực nước dưới tán. (3) Cùng lúc dữ liệu khí tượng kích hoạt `disease_risk(bac_la) >= chuan_bi` (`T2M 25–34 °C`, `RH2M >= 85–90%`, `PRECTOTCORR >= 25–30 mm/ngày`, `WS2M >= 5–6 m/s` `[chưa xác minh]`): gió làm lá cọ xát mở đường cho vi khuẩn *Xanthomonas oryzae*. Nếu rải Urê đón đòng ngay lúc này sẽ làm bộ lá đòng non mềm, vi khuẩn bùng phát cháy trắng lá đòng.
  - *Quyết định:* Thực địa thắng vệ tinh về mực nước (`3–5 cm` kiểm trực tiếp ống/chân ruộng), xé thân kiểm tim đèn `1–3 mm`, **chặn hoàn toàn Urê** (chỉ giữ Kali nếu lá không quá rậm và cần cứng cây), **không lội ruộng khi lá ướt** và gọi cán bộ BVTV xã kiểm tra vết cháy bìa lá.
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Ruộng mình 3 công hơi nhỏ lại đang mùa mưa nhiều mây và lúa đã giao tán rậm, nên hình trên cao phải đọc gộp theo chòm ruộng xung quanh ('kiểm theo cánh đồng') và báo độ tin cậy Thấp cho phần nước dưới gốc — chú chịu khó ra ngó ống đo nước tại ruộng cho chắc, giữ xăm xắp 3–5 phân nước ngọt. Riêng chuyện cấm rải phân Urê đón đòng là rất quan trọng nha chú: trận mưa dông gió mạnh hôm qua làm lá lúa cọ xát dễ bị vi khuẩn gây bệnh cháy bìa lá lắm. Bữa nay chú ngưng hẳn phân đạm Urê và phân bón lá, đừng lội xuống ruộng lúc lá còn ướt mưa sương, xé thân coi có tim đèn 1–3 ly chưa rồi báo cán bộ BVTV xã tới ngó lá đòng để hướng dẫn xử lý đúng bệnh vi khuẩn vào chiều mát."*

#### Tình huống 7: Ruộng làm 9 vụ lúa liền bị `ray_nau` & `dao_on` ở Trà Cú, mốc quyết định gặp `neighbor_flooded_pct = 45%` → chuyển 1 vụ `dau_xanh` cắt sâu bệnh + lên liếp cao + kiểm mặn `< 1,0‰`, và vụ lúa sau giảm 20–30% đạm đầu vụ
- **Câu hỏi của nông hộ:** *"Ruộng tui ở Trà Cú làm 9 vụ lúa liền rồi, vụ rồi bị rầy nâu với đạo ôn nặng quá. Sắp gặt xong tui tính đổi sang trồng 1 vụ đậu xanh, nhưng máy báo ruộng xung quanh còn ngập 45% và bắt lên liếp cao, kiểm mặn dưới 1 phần ngàn mới cho làm; rồi còn dặn vụ lúa sau phải bớt đạm. Làm vậy có rắc rối quá không?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Liên thông File 1 (Việc 7.3, `D.2`, `E.3`) ↔ File 2 (`A.1`, `A.2`, `C.2`, `R-CL-01`, `R-CL-02`, `R-DX-01`, `R-DX-02`) ↔ File 3 (`dao_on`, `ray_nau`):* (1) `consecutive_rice_seasons = 9 >= long_rice_streak (9)` → `soil_rest_status == "lam_lien_tuc_lau_nam"`. (2) Ở mốc quyết định `lead_days = 21 ngày`, `neighbor_flooded_pct = 45%` nằm trong dải `30–70%` (`flood_frequency < 0.5`) → `R-CL-01` **mở nhánh `lua -> dau_xanh` kèm `cautions`** (`lower_confidence: true`, nghỉ tối thiểu `7–10 ngày` để tháo ráo, lên liếp cao `20–30 cm`, đào rãnh quanh bờ `30–40 cm`). (3) Chuyển sang `dau_xanh` cắt 100% cầu nối `ray_nau` (không sống trên cây họ Đậu) và nấm `dao_on` lúa. (4) Đậu xanh cực nhạy mặn nên áp ngưỡng File 2: `< 0,5–0,8‰` an toàn (`0,5–0,99‰` hạn chế tưới dồn), `1,0–1,49‰` **CẤM mở cống lấy nước kênh tưới**, `>= 1,5‰` **CẤM TUYỆT ĐỐI xuống giống** nếu không có ao trữ ngọt độc lập. (5) Sau khi thu đậu và cày vùi thân lá (`dau_xanh -> lua`, `R-CL-02` nhánh C), đất nhận thêm `~30–50 kg N/ha` `[chưa xác minh]` nên vụ lúa kế tiếp **giảm 20–30% đạm Urê đầu vụ** để không tái bùng `dao_on`.
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Không rắc rối chút nào đâu chú, mà là cách cứu ruộng gọn nhất đó! Ruộng chú làm 9 vụ lúa liền nên rầy nâu với nấm đạo ôn tích tụ rất dày; đổi qua 1 vụ đậu xanh là cắt đứt sạch nguồn ăn của rầy nâu với bệnh đạo ôn của lúa. Tuy nhiên quanh ruộng chú vẫn còn gần phân nửa ruộng hàng xóm giữ nước (45%), nên chú phải rút ráo đất 7–10 ngày, lên liếp cao 2–3 tấc và đào rãnh thoát nước sâu quanh bốn bờ để rễ đậu không bị thấm úng. Cây đậu xanh cũng sợ mặn hơn cây lúa nhiều: nước kênh phải dưới 1 phần ngàn (tốt nhất dưới 0,5–0,8 phần ngàn) mới được bơm thấm rãnh, còn từ 1 phần ngàn trở lên là khóa cống (từ 1,5 phần ngàn trở lên thì đừng xuống giống nếu không có ao ngọt riêng). Thu đậu xong chú băm vùi dây lá xuống đất thì vụ lúa sau đất xốp hẳn và nhớ bớt 2–3 phần phân đạm đợt đầu kẻo lúa tốt lốp lại nổ đạo ôn nữa nhé."*

#### Tình huống 8: Phối hợp nguồn địa phương Trà Cú (SIWRR + Đài KTTV + lịch đóng mở cống triều Cty QLKT CTTL) với cảnh báo `lem_lep_hat` & `dao_on` cổ bông lúc `tro_bong`
- **Câu hỏi của nông hộ:** *"Lúa tui đang trổ bông lẹt xẹt ở Trà Cú, máy báo có mưa ẩm dễ bị lem lép hạt với đạo ôn cổ bông, mà ngoài sông lại đang kỳ nước mặn triều cường. Tui phải canh con nước cống thế nào và xử lý bông lúa giờ nào cho đúng?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Liên thông File 1 (`C.1`, `F.1`, `F.4`, Việc 5.1, 5.2) ↔ File 3 (`lem_lep_hat`, `dao_on`, Phần 3 `local-sources` Trà Cú):* (1) Vệ tinh NASA đo thời tiết/ẩm (`RH2M > 85–90%`, `T2M`, `PRECTOTCORR`) nhưng **không tự đo được độ mặn từng giờ triều của cống Trà Cú**. Hệ thống kết hợp bản tin nguồn nước ĐBSCL của **SIWRR**, bản tin 10 ngày + trạm mặn cửa sông của **Đài KTTV Nam Bộ** và **lịch vận hành đóng/mở cống theo giờ nước ròng–lớn của đơn vị QLKT CTTL địa phương** (kèm bút đo tại miệng cống). (2) Quy tắc thủy nông `tro_bong`: giữ `3–5 cm` nước ngọt; nếu kênh `>= 1,5–2,0‰` thì **đóng chặt cống**, chỉ mở lấy chớp nhoáng khi nước ròng kiệt đo thực tế `< 1,0‰`. (3) Quy tắc BVTV `lem_lep_hat` + `dao_on` cổ bông: ngưng đạm/lá giàu đạm, **cấm phun xịt buổi sáng lúc lúa đang mở vỏ trấu phơi màu**, chỉ gọi cán bộ BVTV xã hướng dẫn phòng trừ và thực hiện vào **buổi chiều mát sau 15:00** (hoãn nếu đang mưa), bảo đảm không phun `< 10–14 ngày` trước thu hoạch.
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Lúc lúa đang trổ bông mà vừa gặp trời mưa ẩm dễ sinh đạo ôn cổ bông, lem lép hạt, lại vừa vướng triều cường mặn ngoài sông, chú làm theo hai việc này cho chắc: Một là chuyện nước — chú theo dõi bản tin mặn tuần của viện thủy lợi và lịch đóng mở cống theo con nước của công ty thủy lợi huyện, nhưng quan trọng nhất là cầm máy đo ra ngay miệng cống lúc nước ròng kiệt: chừng nào nước ngọt xuống dưới 1 phần ngàn mới mở cống châm nhẹ cho đủ 3–5 phân nước trong ruộng rồi đóng chặt lại, từ 1,5 phần ngàn trở lên là khóa cống tuyệt đối. Hai là chuyện giữ bông — chú ngưng hẳn phân bón lá có đạm, tuyệt đối KHÔNG ra phun xịt gì vào buổi sáng khi bông lúa đang mở trấu phơi màu kẻo lép trắng hết; hãy gọi cán bộ BVTV xã hướng dẫn bảo vệ cổ bông và chỉ thực hiện vào buổi chiều mát sau 3 giờ chiều lúc trời tạnh ráo nhé."*

#### Tình huống 9: Chuyển sang `bap` vụ Đầu mùa mưa (tháng 4–5) khi `rain_onset` chưa xác lập, quản lý rơm không đốt (FIRMS), kiểm `sâu keo mùa thu` 3–8 lá `cay_con` và tháo rãnh nhanh khi mưa `>= 40–50 mm/ngày`
- **Câu hỏi của nông hộ:** *"Cuối tháng 4 tui mới gặt lúa Đông Xuân muộn xong, định chuyển qua trồng bắp vụ Đầu mùa mưa. Tui đốt bớt rơm cho lẹ rồi trỉa bắp liền được không, hay phải coi ngày vào mùa mưa với đề phòng mưa lớn, sâu keo thế nào?"*
- **Giải trình Lớp Kỹ thuật:**
  - *Liên thông File 1 (Việc 1.2, 7.1, `B.3`, `E.4` FIRMS) ↔ File 2 (`B.1`, `B.2.4`, `B.2.5`, `B.2.11`, `R-CL-01`, `R-CL-02`):* (1) **Rơm rạ (`QĐ 4043/QĐ-BNNMT` mục 3 & FIRMS):** **Cấm đốt rơm ngoài đồng** (gây mất hữu cơ, khói bụi và kích hoạt cảnh báo FIRMS); phải cuốn rơm khỏi ruộng hoặc xử lý *Trichoderma* trên nền ráo, giữ `min_fallow_days = 7 ngày` (`7–10 ngày` rút ráo mặt đất, cày sâu lên luống cao `20–30 cm` và đào rãnh tiêu nước sâu quanh bờ). (2) **Mùa mưa (`rain_onset`, `rain_onset_15d_prob`):** Cửa sổ Bắp Đầu mùa mưa (`04-01` đến `05-31` trong `catalog.json`), nếu `rain_onset == None` và `rain_onset_15d_prob < 40%` trong khi kênh ngoài còn mặn `> 2,0‰` (hoặc chưa có nước ngọt giữ ẩm nảy mầm `< 1,0–1,49‰`), **hoãn xuống giống** chờ mưa thật (chuẩn Đài KTTV Nam Bộ `SGGP 2020`, `Tuổi Trẻ 2025`: ngày mưa `> 5 mm`, 10 ngày tiếp theo `> 50 mm` với `>= 5` ngày mưa và không quá `5` ngày khô liên tiếp) hoặc đảm bảo nước ao ngọt nội đồng, tránh trỉa hụt sau mưa rào giả. (3) **Giai đoạn `cay_con` (0–29 NSG):** Bắp non rất sợ úng rễ (gặp mưa to `50–100 mm/24 giờ` theo `QĐ 18/2021` phải khơi thông rãnh thoát nước ngay trong `< 12–24 giờ`) và giai đoạn **3–8 lá (`10–28 NSG`)** là cao điểm **sâu keo mùa thu** (*Spodoptera frugiperda*) chui vào nõn — phải vạch nõn kiểm tra sáng sớm và gọi cán bộ BVTV xã hướng dẫn biện pháp sinh học/an toàn khi chớm ngưỡng (không kê tên thuốc/liều).
- **Trả lời Lớp Nông dân ĐBSCL:**
  > *"Chú đừng đốt rơm trên đồng nha! Đốt rơm vừa mất hết chất màu của đất vừa vi phạm quy chuẩn canh tác sạch. Chú gọi máy cuốn rơm chở ra khỏi ruộng (hoặc phun men vi sinh cho mục trên đất ráo), để đất ráo từ 7 đến 10 ngày rồi cày tơi, lên luống cao 2–3 tấc và đào rãnh thoát nước sâu nối ra mương tiêu. Cuối tháng 4 nếu ngoài đồng chưa thực sự vào mùa mưa đều mà mương ao nhà chưa có sẵn nước ngọt (dưới 1 đến dưới 1,5 phần ngàn) thì chú khoan trỉa hạt chạy theo một cơn mưa dông lẻ kẻo hụt nước chết mầm. Lúc bắp con mới lên, hễ gặp trận mưa to từ 50 ly một ngày trở lên là phải ra khơi rãnh tháo nước liền trong ngày kẻo úng thối rễ; và khi bắp được 3 đến 8 lá nhớ sáng sớm vạch nõn coi chừng sâu keo mùa thu, thấy ổ trứng hay sâu con thì báo ngay cán bộ BVTV xã hướng dẫn xử lý an toàn lúc sâu còn nhỏ nhé."*

---

## PHỤ LỤC A: DANH MỤC TỔNG HỢP CÁC NGƯỠNG `[chưa xác minh]` CẦN KIỂM CHỨNG ĐỊA PHƯƠNG

Trước khi đưa Rule Engine vào vận hành chính thức trên quy mô rộng tại Trà Cú và các tiểu vùng ĐBSCL, cần làm việc với **Viện Lúa ĐBSCL (CLRRI)**, **SIWRR** và **Trạm Khuyến nông / Chi cục Trồng trọt & BVTV tỉnh** để hiệu chỉnh chính thức các nhóm tham số sau:

| Nhóm | Thông số / Ngưỡng đang gắn `[chưa xác minh]` | Giá trị tham khảo hiện dùng | Đơn vị khuyến nghị kiểm chứng |
| :--- | :--- | :--- | :--- |
| **GDD & Giống** | Mốc `gdd` chuyển 5 giai đoạn & sai lệch `progress_lag_days` | `0 / 170 / 680 / 1020 / 1275`; cảnh báo `+/- 3..7 ngày` | CLRRI (hiệu chỉnh riêng cho OM5451, OM18, Đài Thơm 8, ST24/25) |
| **Nước & Hệ số cây** | Ngưỡng `water_deficit_7d` (`Kc` đã có nguồn `FAO-56 Bảng 12, 14`, còn hiệu chỉnh giống ĐBSCL) | `>= 20 mm/7 ngày`; `Kc` `1.05 / 1.20 / 0.90` | Viện KHTL miền Nam (SIWRR), FAO-56 hiệu chỉnh ĐBSCL |
| **Mùa mưa & Khí hậu** | Ngưỡng % `rain_10d`, ngưỡng gió `WS2M`, độ ẩm đất 9 km (`rain_onset` đã chuẩn hóa theo KTTV Nam Bộ) | `> 5 mm` + 10d `> 50 mm`; `WS2M >= 5–6 m/s`; ẩm đất `<= -21% / -35%` | Đài KTTV khu vực Nam Bộ |
| **Mặn & Thủy văn** | Dự báo mặn theo giờ triều ròng–lớn ở từng cống, mốc giai đoạn mặn & `flood_frequency` / `neighbor_flooded_pct` (mực nước tối đa chốt `<= 5 cm` theo `QĐ 4043`) | `>= 0.5`; `30% / 50% / 70%`; `<= 5 cm` | SIWRR & Chi cục Thủy lợi Trà Vinh/Vĩnh Long |
| **Sâu bệnh & Vệ tinh** | Số ngày liên tiếp `days_in_condition` kích phát bệnh, ngưỡng `ndvi` lệch `normal`, ngưỡng Radar `VH`, giới hạn tuổi ảnh & `rice_streak` | `>= 3 / 5 ngày`; `canopy_ndvi = 0.7`; `VH <= -20 dB`; `rice_streak = 3 / 9`; `60 ngày/năm` | Chi cục Trồng trọt & BVTV tỉnh + dữ liệu thực địa thí điểm |