# Bảng Quy Đổi & Ngưỡng Chính Thống (FAO-29 Rev. 1, QCVN 39:2011/BTNMT, FAO-56)

> **Mục đích:** Tài liệu tham chiếu chuẩn để **Dev1** (Data/Demo, `pipeline/indices/`) và team **Nông học** (`knowledge/`) thống nhất công thức quy đổi đơn vị, ngưỡng mặn, hệ số nước (`Kc`), và bảng chuyển đổi cây trồng trên cơ sở nguồn chính thống trước khi khóa số vào `knowledge/crops/<cây>.json`.
>
> **Nguyên tắc độ trung thực (`CLAUDE.md`):**
> - Mọi số lấy từ tài liệu gốc quốc tế/Việt Nam giữ nguyên đơn vị và điều kiện áp dụng.
> - Mọi ngưỡng hiệu chỉnh cho điều kiện thực địa ĐBSCL / thửa Trà Cú chưa có văn bản địa phương xác nhận đều giữ nguyên nhãn **`[chưa xác minh]`**.
> - **Lưu ý kỹ thuật trước khi điền `knowledge/crops/lua.json`:** Bài kiểm thử `test_ngung_mau_doc_tu_file_mau_co_nhan` trong `pipeline/tests/test_weather.py` đang kiểm tra `assert LUA.from_sample is True` (khi `knowledge/crops/lua.json` chưa tồn tại, `load_crop("lua")` trong `pipeline/indices/knowledge.py` đọc `pipeline/config/knowledge.sample.json`). Chỉ tạo `knowledge/crops/lua.json` khi Nông học chốt xong số liệu có nguồn và đồng bộ cập nhật test cùng Dev2.

---

## 1. Điều kiện hoàn tất trước khi lập bảng chuẩn cho kho `knowledge/`

Căn cứ `docs/tien-do/viec/knowledge-kho-cay.md`, `knowledge/README.md` và `docs/01-y-tuong/he-thong-hoa-y-tuong.md` (mục 5.2, 5.3), bảng ngưỡng chính thức chỉ được coi là khóa xong khi hội đủ 5 tiêu chuẩn:

1. **Có nguồn gốc chính thống cho mọi thông số sinh lý và thủy nông:** tách bạch nguồn gốc quốc tế (`FAO-29 Rev. 1`, `FAO-56`), quy chuẩn Việt Nam (`QCVN 39:2011/BTNMT`), và tài liệu ĐBSCL (Viện Lúa ĐBSCL — CLRRI, Viện KHTL Miền Nam — SIWRR, Viện KHKT Nông nghiệp Miền Nam — IAS, ĐH Cần Thơ — CTU, Cục Trồng trọt, Cục BVTV).
2. **Thống nhất hệ quy đổi đơn vị:** tách rõ `ECe` (độ dẫn điện dịch chiết đất bão hòa, $\text{dS/m}$), `ECw` (độ dẫn điện nước tưới, $\text{dS/m}$), `TDS` ($\text{mg/l}$), và độ mặn `‰` / *"phần ngàn"* ($\text{g/l}$) dùng trong `salinity_forecast_max` (`app/assets/knowledge/catalog.json`).
3. **Đủ bộ trường máy đọc cho từng cây:** theo `CropParams` (`pipeline/indices/knowledge.py`), mỗi cây (`lua`, `dau_xanh`, `bap`) phải có `base_temp_c`, `kc_by_day`, `heat_threshold_c`, `stages`, `stages_gdd`; đồng thời theo mục 5.2 tài liệu ý tưởng cần có thêm cửa sổ thời vụ, ngưỡng mặn theo giai đoạn, chi phí/giá bán tham khảo và điều kiện cần.
4. **Đủ ma trận chuyển đổi cây trồng (`transitions`):** có tối thiểu `min_fallow_days`, điều kiện khóa (`locks`), điều kiện thận trọng (`cautions`) theo `flood_frequency`, `neighbor_flooded_pct`, `salinity_forecast_max`, và lợi ích đất để lại.
5. **Gắn nhãn `[chưa xác minh]` trung thực:** không xóa nhãn `[chưa xác minh]` khi chưa đối chiếu xong lịch thời vụ địa phương (Trà Vinh/Trà Cú), hệ số quy đổi ion mặn địa phương hay ngưỡng tỷ lệ ruộng xung quanh (`30%` / `70%` / `flood_frequency >= 0.5`).

---

## 2. Nguồn chính thống gốc & Công thức quy đổi đơn vị

### 2.1. Công thức quy đổi chuẩn từ FAO-29 Rev. 1
Theo **FAO Irrigation and Drainage Paper No. 29 Rev. 1** (*Water quality for agriculture*, R.S. Ayers & D.W. Westcot, 1985 — mã `T0234E`), áp dụng cho đa số nước tưới có $EC_w < 5,0\text{ dS/m}$:

$$\text{TDS (mg/l)} \approx 640 \times EC_w\text{ (dS/m)}$$

$$EC_w\text{ (dS/m)} \approx \frac{EC_e\text{ (dS/m)}}{1,5} \quad \text{(dưới chế độ tưới thông thường có tỷ lệ rửa muối khoảng 15–20\%)}$$

Quy sang đơn vị $\text{g/l}$ (xấp xỉ đơn vị *"phần ngàn"* `‰` trong bản tin mặn & trường `salinity_forecast_max` của `catalog.json`):

$$\text{TDS (g/l)} = \frac{\text{TDS (mg/l)}}{1\,000} \approx 0,64 \times EC_w\text{ (dS/m)}$$

$$EC_w\text{ (dS/m)} \approx \frac{\text{TDS (mg/l)}}{640} \approx 1,5625 \times \text{TDS (g/l)}$$

> **Cảnh báo kỹ thuật `[chưa xác minh quy đổi ‰ nguồn nước ĐBSCL]`:** Hệ số tuyến tính $640$ (khi $EC \in 0,1 - 5,0\text{ dS/m}$; hoặc $800$ khi $EC > 5\text{ dS/m}$; quy đổi hiển thị $1‰ \approx 1\text{ g/l} \approx 1,25 - 1,56\text{ dS/m}$) lấy từ tài liệu **FAO T0667E** (không phải FAO-29). Nước sông/kênh cửa biển vùng ven biển ĐBSCL chịu ảnh hưởng triều mặn giàu ion $\text{Na}^+$, $\text{Cl}^-$ có thể khác hệ số thực nghiệm so với nước lục địa, cần đối chiếu thêm bản tin/hệ số đo của **SIWRR** hoặc **Đài KTTV Nam Bộ** khi triển khai thực tế tại từng cống.

### 2.2. Khung phân hạng chất lượng nước tưới tổng quát

| Nguồn chính thống | Thông số | Đơn vị | Không hạn chế / An toàn | Hạn chế nhẹ đến vừa | Hạn chế nặng / Vượt quy chuẩn |
|---|---|---|---|---|---|
| **FAO-29 Rev. 1 (Bảng 1)** | $EC_w$ *(Salinity)* | $\text{dS/m}$ | $< 0,7$ | $0,7 - 3,0$ | $> 3,0$ |
| **FAO-29 Rev. 1 (Bảng 1)** | $\text{TDS}$ *(Salinity)* | $\text{mg/l}$ | $< 450$ ($\approx 0,45\text{ g/l}$) | $450 - 2\,000$ ($\approx 0,45 - 2,0\text{ g/l}$) | $> 2\,000$ ($\approx 2,0\text{ g/l}$) |
| **QCVN 39:2011/BTNMT** *(hiệu lực cần kiểm trên vbpl.vn)* | Tổng chất rắn hòa tan ($\text{TDS}$) | $\text{mg/l}$ | — | Giới hạn tối đa cho phép: **$\le 2\,000$** ($\le 2,0\text{ g/l}$) | $> 2\,000$ |
| **QCVN 39:2011/BTNMT** *(hiệu lực cần kiểm trên vbpl.vn)* | Clorua ($\text{Cl}^-$) | $\text{mg/l}$ | — | Giới hạn tối đa cho phép: **$\le 350$** | $> 350$ |

> *Ghi chú pháp lý:* Văn bản **QCVN 39:2011/BTNMT** (*Quy chuẩn kỹ thuật quốc gia về chất lượng nước dùng cho tưới tiêu*) hiện **cần kiểm hiệu lực trên vbpl.vn** (`thuvienphapluat` ghi "Hết hiệu lực", nhưng Thông tư 01/2023/BTNMT Điều 2 không bãi bỏ Thông tư 43/2011/BTNMT). Quy định hai ngưỡng **TDS ($\le 2\,000\text{ mg/l}$)** và **Clorua ($\le 350\text{ mg/l}$)** khớp nguồn; riêng ý *"EC không nằm trong danh mục 15 thông số giới hạn bắt buộc"* giữ `[chưa xác minh khi chưa mở lại toàn văn 15 chỉ tiêu]`.

---

## 3. Bảng ngưỡng chịu mặn theo cây trồng (FAO-29 $\rightarrow$ Quy đổi $\rightarrow$ Ngưỡng App)

### 3.1. Tham số gốc theo FAO-29 Rev. 1 (Bảng 4) & Mô hình Maas–Hoffman
Mô hình suy giảm năng suất tương đối ($Y_r$, %) theo độ dẫn điện dịch chiết đất bão hòa ($EC_e$, $\text{dS/m}$):

$$Y_r = 100 - b(EC_e - a)$$

Trong đó: $a$ là ngưỡng tối đa không giảm năng suất ($100\%$ yield potential, $\text{dS/m}$); $b$ là độ dốc giảm năng suất ($\%$ mỗi $\text{dS/m}$ vượt ngưỡng $a$).

| Cây trồng | Ngưỡng đất bão hòa $EC_e$ (`a`, $\text{dS/m}$) | Ngưỡng nước tưới $EC_w$ ($\text{dS/m}$) | Quy đổi toán học $0,64 \times EC_w$ ($\text{g/l}$) | Độ dốc giảm năng suất (`b`, $\% / \text{dS/m}$) | Mất trắng ($0\%$ yield, $EC_e$ $\text{dS/m}$) | Nguồn gốc |
|---|---|---|---|---|---|---|
| **Lúa** (*Oryza sativa*) | $3,0$ | $2,0$ | $\approx 1,28$ | $12\%$ *(suy từ Bảng 4 ≈ 11,9%/dS/m; Maas–Hoffman 12%)* | $EC_e = 11$; $EC_w = 7,6$ | FAO-29 Rev. 1, Bảng 4 |
| **Bắp / Ngô** (*Zea mays*) | $1,7$ | $1,1$ | $\approx 0,70$ | $12\%$ | $10$ | FAO-29 Rev. 1, Bảng 4 |
| **Đậu khô tham chiếu** (*Phaseolus vulgaris*) | $1,0$ | $0,7$ | $\approx 0,45$ | $19\%$ | $6,3$ | FAO-29 Rev. 1, Bảng 4 |
| **Đậu tằm tham chiếu** (*Vicia faba*) | $1,5$ | $1,1$ | $\approx 0,70$ | $9,6\%$ | $12$ | FAO-29 Rev. 1, Bảng 4 |
| **Đậu xanh** (*Vigna radiata*, năng suất hạt) | $\approx 1,8$ | $\approx 1,2$ *(ước theo $EC_e/1,5$)* | $\approx 0,77$ | $\approx 20,7\%$ | *(nhóm Sensitive — S)* | Cập nhật Maas–Hoffman (Minhas et al., 1990 / Maas & Grattan; một số chỉ tiêu sinh trưởng thân lá ghi $0,75 - 1,0\text{ dS/m}$) |

### 3.2. Ánh xạ sang bảng vận hành 4 mức của `salinity_forecast_max` (`‰` tại cống gần ruộng)

Đối chiếu với `notifications.pinned_salinity_from = 1.0`, tác vụ `tru_nuoc_ngot` (`>= 1` cho `lam_dong`, `tro_bong` theo Chi cục Cần Thơ 2026), ranh giới xâm nhập mặn `1‰` và `4‰` theo **QĐ 18/2021/QĐ-TTg** (Điều 5 khoản 23, Điều 49) và **FAO-29 Bảng 4** *(mốc chia theo từng giai đoạn dưới đây là ngưỡng vận hành do nhóm đặt `[chưa xác minh]`)*:

| Cây & Giai đoạn | Bình thường (An toàn) | `theo_doi` (Bắt đầu cảnh báo / Lợ nhẹ) | `chuan_bi` (Khóa mở cống / Trữ ngọt) | `khan` (Cấm tuyệt đối lấy nước kênh / Cấm gieo) | Tài liệu đối chiếu |
|---|---|---|---|---|---|
| **Lúa — `nay_mam`** *(0–9 NSG)* | $< 1,0‰$ | $\ge 1,0‰$ *(ranh mặn 1‰ QĐ 18; ghim cảnh báo $\ge 1,0‰$)* | $\ge \text{khoảng } 1,3‰$ *(FAO-29 Bảng 4 $EC_w = 2,0\text{ dS/m}$)* `[mốc giai đoạn do nhóm đặt]` | $\ge \text{khoảng } 4,0‰$ *(`[mốc nhóm]`, quanh mốc mất 50% năng suất $3,1 - 3,8‰$ của FAO-29 Bảng 4)* | FAO-29 Bảng 4; QĐ 18/2021 |
| **Lúa — `de_nhanh` & `chin`** | $< 1,0‰$ | $\ge 1,0‰$ *(ranh mặn 1‰ QĐ 18; ghim $\ge 1,0‰$)* | $\ge \text{khoảng } 1,3‰$ *(FAO-29 Bảng 4 $EC_w = 2,0\text{ dS/m}$; tránh tích muối)* `[mốc giai đoạn do nhóm đặt]` | $\ge \text{khoảng } 4,0‰$ *(`[mốc nhóm]` theo ranh 4‰ QĐ 18 và quanh mốc mất 50% năng suất FAO-29 Bảng 4 — bỏ cụm "chịu ngắn hạn 3–4‰")* | FAO-29 Bảng 4; QĐ 18/2021 |
| **Lúa — `lam_dong` & `tro_bong`** *(Mẫn cảm nhất)* | $< 1,0‰$ | $\ge 1,0‰$ *(ghim $\ge 1,0‰$, theo dõi sát triều ròng)* | **$\ge 1,0‰$** *(Chi cục Trồng trọt & BVTV Cần Thơ 2026: lúc trổ chỉ dùng nước $< 1‰$; kích hoạt `tru_nuoc_ngot`)* | **$\ge \text{khoảng } 4,0‰$** *(`[mốc nhóm]`; ở $3,1 - 3,8‰$ FAO-29 ghi quanh mức mất 50% năng suất)* `[mốc chia theo giai đoạn do nhóm đặt]` | Chi cục Cần Thơ 2026; FAO-29 Bảng 4; QĐ 18/2021 |
| **Đậu xanh (`dau_xanh`)** *(`truoc_vu`, `cay_con`, `ra_hoa`, `tao_qua`)* | $< 0,5 - 0,8‰$ `[chưa xác minh]` | $0,5 - 0,99‰$ `[chưa xác minh]` *(tưới thưa, không tưới dồn)* | **$1,0 - 1,49‰$** `[chưa xác minh]` *(bật ghim $\ge 1,0‰$, **CẤM mở cống kênh**, chỉ dùng ao ngọt riêng)* | **$\ge 1,5‰$** `[chưa xác minh]` *(**KHẨN — CẤM TUYỆT ĐỐI** nước kênh & cấm gieo `truoc_vu` nếu không có ao ngọt độc lập — luật `R-DX-01`)* | `bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md` (`A.2.6`, `D.1`) |
| **Bắp (`bap`)** *(`truoc_vu`, `cay_con`, `tro_co`)* | $< 1,0‰$ `[chưa xác minh]` | $1,0 - 1,49‰$ `[chưa xác minh]` *(bật ghim $\ge 1,0‰$, hạn chế tưới dồn)* | **$1,5 - 2,0‰$** `[chưa xác minh]` *(**CẤM mở cống kênh**, chỉ dùng ao ngọt riêng)* | **$> 2,0‰$** `[chưa xác minh]` *(**KHẨN — CẤM TUYỆT ĐỐI** nước kênh & cấm gieo `truoc_vu` nếu không có ao ngọt độc lập — luật `R-BP-01`)* | `bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md` (`B.2.7`, `D.1`) |

---

## 4. Bảng hệ số cây trồng `Kc` & Giai đoạn sinh trưởng (`FAO-56 Bảng 12` $\rightarrow$ `pipeline/`)

Dùng cho công thức nhu cầu nước $ET_c = K_c \times ET_0$ và chỉ số `water_deficit_7d` (`pipeline/indices/weather.py`). Giá trị chuẩn **FAO-56 Bảng 12** áp dụng cho khí hậu bán ẩm chuẩn ($RH_{\min} \approx 45\%$, tốc độ gió $u_2 \approx 2\text{ m/s}$); cần hiệu chỉnh độ dài giai đoạn (`from_day`, `stages_gdd`) theo giống ngắn ngày thực tế ở ĐBSCL.

| Cây trồng | Nhóm FAO-56 (Bảng 12) | $K_{c\text{ ini}}$ | $K_{c\text{ mid}}$ | $K_{c\text{ end}}$ | Độ dài giai đoạn FAO-56 *(Bảng 11; Init / Dev / Mid / Late — ngày)* | Chiều cao tối đa ($h$, $\text{m}$) | Thông số đang có trong repo (`[chưa xác minh]` cho ĐBSCL) |
|---|---|---|---|---|---|---|---|
| **Lúa** (`lua`) | *Rice (Puddled / Flooded)* | **$1,05$** *(chỉnh theo Bảng 14: bán ẩm–ẩm 1,05/1,10/1,15; rất ẩm 1,00/1,05/1,10)* | **$1,20$** | **$0,60 - 0,90$** | $30 / 30 / 60 / 30$ *(150 ngày, Bảng 11)* | $1,0$ | `knowledge.sample.json`: `base_temp_c = 10`, `heat_threshold_c = 35`, `kc_by_day`: `0 -> 1.05`, `40 -> 1.20`, `75 -> 0.90`; `catalog.json`: `length_days = [85, 110]` (`nay_mam 0`, `de_nhanh 10`, `lam_dong 40`, `tro_bong 60`, `chin 75` `[chưa xác minh]`) |
| **Đậu xanh** (`dau_xanh`) | *Beans (Dry) / Pulses (Mungbean)* | **$0,40$** | **$1,05 - 1,15$** *(Dry beans: $1,15$)* | **$0,30 - 0,35$** *(Dry beans: $0,35$)* | $20 / 30 / 30 - 40 / 20$ *(100–110 ngày)* | $0,4 - 0,6$ | Chưa có trong `knowledge.sample.json`; `catalog.json`: `length_days = [55, 80]` (`cay_con 0`, `ra_hoa 20`, `tao_qua 35`, `chin 58`) |
| **Bắp hạt** (`bap`) | *Maize / Corn (Grain)* | **$0,30$** | **$1,20$** | **$0,35 - 0,60$** | $30 / 50 / 40 / 30$ *(150 ngày)* | $2,0$ | Chưa có trong `knowledge.sample.json`; `catalog.json`: `length_days = [80, 105]` (`cay_con 0`, `tro_co 30`, `chin 55`) |

---

## 5. Bảng chuyển đổi cây trồng `from -> to` (`transitions`)

Đối chiếu `app/assets/knowledge/catalog.json` (8 nhánh), `docs/01-y-tuong/he-thong-hoa-y-tuong.md` (mục 5.3) và `docs/02-nghien-cuu/bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md` (Phần C.2):

| STT | Nhánh (`from -> to`) | `min_fallow_days` (`catalog.json` vs. Nông học) | Điều kiện **KHÓA (`locks`)** | Điều kiện **THẬN TRỌNG (`cautions` / `rotation_hint`)** | Tác động đất & sâu bệnh để lại cho vụ sau |
|---|---|---|---|---|---|
| 1 | `lua -> lua` | Sau ĐX `min_fallow_days = 14` *(giữ khô tối thiểu 2 tuần theo QĐ 4043, mục Quản lý rơm rạ)*; các vụ khác: cách ly **2–3 tuần** theo khuyến cáo **Sở NN&MT Vĩnh Long** *(bỏ "21–30 ngày theo Cục BVTV")* | Không khóa trong `catalog.json` (Cách A luôn giữ làm mốc so sánh); Rule Engine chặn sạ sau ĐX `< 14` ngày hoặc khi mặn $\ge 2,0‰$ | `consecutive_rice_seasons >= 3` (`rotation_hint`, `[mốc nhóm]`): nhắc đổi cây giúp đất nghỉ (Linh 2016); từ `>= 4` (`lam_lien_tuc`) / `>= 9` (`lam_lien_tuc_lau_nam`) `[chưa xác minh]` cảnh báo đất chai, ngộ độc hữu cơ | Không cắt được sâu bệnh/lúa cỏ; phải thu rơm hoặc vùi gốc rạ giữ khô sau ĐX $\ge 14$ ngày (`QĐ 4043` mục 3) |
| 2 | `lua -> dau_xanh` | `7` ngày `[chưa xác minh]` \| **Làm liếp thực tế:** $7 - 10$ ngày `[chưa xác minh]` | `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` `[chưa xác minh]` *(báo cáo màu đề xuất thêm: `salinity_forecast_max >= 1,5‰` nếu không có ao ngọt riêng)* | `neighbor_flooded_pct` ở mức $30 - 70\%$ `[chưa xác minh]`: **mở kèm `lower_confidence: true`**, bắt buộc lên liếp cao + đào rãnh thoát nước quanh bờ | Cắt rầy nâu, vàng lùn–lùn xoắn lá, đạo ôn, lúa cỏ; đặt lại bộ đếm `consecutive_rice_seasons`; đậu xanh cố định đạm sinh học $58 - 109\text{ kg N/ha}$ (Van Haeften 2023; Nair 2013) *(phần trả lại cho lúa vụ sau ở ĐBSCL `[chưa xác minh]`)* |
| 3 | `lua -> bap` | `7` ngày `[chưa xác minh]` \| **Làm luống thực tế:** $7 - 10$ ngày `[chưa xác minh]` | `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` `[chưa xác minh]` *(báo cáo màu đề xuất thêm: `salinity_forecast_max > 2,0‰` nếu không có ao ngọt riêng)* | `neighbor_flooded_pct` ở mức $30 - 70\%$ `[chưa xác minh]`: **mở kèm `lower_confidence: true`**, bắt buộc lên luống cao + rãnh thoát quanh bờ | Cắt rầy nâu (canh tác cạn), đạo ôn, ốc bươu vàng; đất nghỉ khỏi ngập nước, giảm $\text{H}_2\text{S}$ và phát thải $\text{CH}_4$ |
| 4 | `dau_xanh -> lua` | `3` ngày `[chưa xác minh]` \| **Nông học:** $3 - 7$ ngày | Ven biển chưa vào `rain_onset` và kênh còn mặn $\ge 1,5 - 2,0‰$ | Giảm ~20–30% đạm (Urê) bón đầu vụ lúa `[chưa xác minh]` để tránh thừa đạm nổ đạo ôn | **Được ưu tiên trong `catalog.json`:** đất tơi thoáng; đậu xanh cố định $58 - 109\text{ kg N/ha}$ (Van Haeften 2023; Nair 2013), lúa vụ sau tăng tới $8\%$ *(phần N trả lại cụ thể ở ĐBSCL `[chưa xác minh]`)* |
| 5 | `bap -> lua` | `3` ngày `[chưa xác minh]` \| **Nếu vùi thân tươi:** $\ge 7 - 15$ ngày `[chưa xác minh]` | Không ngập sạ ngay trong 3 ngày nếu vùi nhiều thân bắp tươi; kiểm tra mặn đầu vụ | Thu dọn hoặc ủ hoai thân bắp + cày diệt nhộng sâu keo mùa thu trước khi dẫn nước | Đưa nước ngập tiêu diệt nhộng sâu keo mùa thu, sâu đục thân và nấm hại cạn |
| 6 | `dau_xanh -> bap` | `3` ngày `[chưa xác minh]` | `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` OR `salinity_forecast_max > 2,0‰` không ao ngọt | Theo dõi mưa đầu mùa cần khơi sâu rãnh thoát nước; bật ghim mặn từ $\ge 1,0‰$ | Đổi họ thực vật (Đậu $\rightarrow$ Hòa thảo cạn), bắp tận dụng đạm sinh học do đậu để lại |
| 7 | `bap -> dau_xanh` | `3` ngày `[chưa xác minh]` | `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` OR `salinity_forecast_max >= 1,5‰` không ao ngọt | Kiểm soát mặn khắt khe hơn vụ bắp ($< 0,5 - 0,8‰$ an toàn `[chưa xác minh]`) | Cắt sâu keo mùa thu / sâu đục thân của bắp; đậu xanh bồi đắp lại đạm cho đất |
| 8 | `dau_xanh -> dau_xanh` | `3` ngày `[chưa xác minh]` \| **Khuyến cáo:** $10 - 15$ ngày + xử lý vôi | Ngập lũ / `neighbor > 70%` / mặn vượt ngưỡng / lở cổ rễ nặng vụ trước | `lower_confidence: true`: *"Trồng đậu liền vụ dễ tích tụ sâu bệnh [chưa xác minh]."* | Không khuyến khích; tăng nguy cơ lở cổ rễ *Rhizoctonia*, gỉ sắt, sâu đục quả và mỏi đất họ Đậu |
| 9 | **Bỏ trống có chủ đích** (`nghi_dat`) | Sau ĐX giữ khô tối thiểu $14$ ngày (`QĐ 4043`); cách ly $2 - 3$ tuần (Sở NN&MT Vĩnh Long) hoặc nghỉ trọn vụ (`enough_fallow_days = 60` ngày/năm `[chưa xác minh]`) | Không khóa *(phương án an toàn cuối cùng)* | Kích hoạt khi `salinity_forecast_max >= 2,0 - 4,0‰` kéo dài không có nước ngọt HOẶC `flood_frequency >= 0.5` + `>= 9` vụ lúa liền | Cắt 100% chu kỳ sâu bệnh/rầy/lúa cỏ; đón phù sa rửa chua phèn (nếu vùng lũ); tránh mất trắng vốn |

---

## 6. Danh sách ô `[chưa xác minh]` cần Nông học duyệt trước khi nạp vào `knowledge/crops/*.json`

Khi team Nông học rà soát xong tài liệu này, có thể điền các file `knowledge/crops/lua.json`, `knowledge/crops/dau_xanh.json`, `knowledge/crops/bap.json` đúng 5 khóa mà `load_crop()` (`pipeline/indices/knowledge.py`) đọc:

1. **Hệ số quy đổi mặn địa phương:** Xác nhận dùng hệ số FAO T0667E ($640$ khi $EC \in 0,1 - 5\text{ dS/m}$; $800$ khi $EC > 5$; hiển thị $1‰ \approx 1,25 - 1,56\text{ dS/m}$) hay bảng quy đổi riêng của SIWRR tại Trà Cú (nhất là biên an toàn Đậu xanh `< 0,5–0,8‰` và Bắp `< 1,0‰`).
2. **Độ dài giai đoạn & `stages_gdd` cho giống ĐBSCL:** Co mốc `stages` và `kc_by_day` từ chuẩn dài ngày của FAO-56 (Bảng 11, 150 ngày) về giống thực tế tại vùng demo (Lúa 85–110 ngày, Đậu xanh 60–75 ngày, Bắp 80–105 ngày) và xác nhận `base_temp_c` của Đậu xanh ($8 - 10\text{ °C}$) và Bắp.
3. **Ngưỡng thủy văn chuyển đổi (`rules.sample.json` & `catalog.json`):** Duyệt các ngưỡng đang gắn `[chưa xác minh]`: `neighbor_flooded_pct` (`30%` / `70%`), `flood_frequency >= 0.5`, `rice_streak = 3`, `long_rice_streak = 9`, `enough_fallow_days = 60`, `min_fallow_days` (`3 / 7` ngày trong sample so với `14` ngày sau ĐX theo QĐ 4043 và cách ly `2–3 tuần` theo Sở NN&MT Vĩnh Long).

---

## 7. Khung JSON mẫu copy-paste cho `knowledge/crops/*.json`

Các khối dưới đây khớp đúng trường mà `load_crop()` trong `pipeline/indices/knowledge.py` đọc (`base_temp_c`, `kc_by_day`, `heat_threshold_c`, `stages`, `stages_gdd`), đồng thời giữ trường nguồn và nhãn `[chưa xác minh]` để team Nông học duyệt rồi chép sang `knowledge/crops/lua.json`, `knowledge/crops/dau_xanh.json`, `knowledge/crops/bap.json`. *(Lưu ý: chỉ tạo `knowledge/crops/lua.json` sau khi chốt xong số và đồng bộ cập nhật `test_ngung_mau_doc_tu_file_mau_co_nhan` trong `pipeline/tests/test_weather.py`).*

### 7.1. Mẫu `knowledge/crops/lua.json`
```json
{
  "_note": "Bản nháp đối chiếu FAO-29/FAO-56/CLRRI [chưa xác minh ngưỡng hiệu chỉnh ĐBSCL].",
  "base_temp_c": 10,
  "base_temp_source": "Mote 2015 (dẫn Thomas 1957); ORYZA2000 dùng 8 °C, tối ưu 30 °C, tối đa 42 °C",
  "kc_by_day": [
    { "from_day": 0, "kc": 1.05 },
    { "from_day": 40, "kc": 1.2 },
    { "from_day": 75, "kc": 0.9 }
  ],
  "kc_source": "FAO-56 Bảng 12, 14 (Rice, puddled/flooded); độ dài tham khảo Bảng 11 (150 ngày) [mốc ngày co cho giống ĐBSCL chưa xác minh]",
  "heat_threshold_c": 35,
  "heat_threshold_source": "QĐ 18/2021 Điều 5, 47 (> 35 °C); Jagadish 2007 (~34 °C lúc phơi màu) [Satake & Yoshida 1978 chưa đọc bản gốc]",
  "stages": [
    { "id": "nay_mam", "from_day": 0 },
    { "id": "de_nhanh", "from_day": 10 },
    { "id": "lam_dong", "from_day": 40 },
    { "id": "tro_bong", "from_day": 60 },
    { "id": "chin", "from_day": 75 }
  ],
  "stages_source": "lam_dong từ ngày 40 theo QĐ 4043 (đón đòng 38–42 NSS); các mốc khác do nhóm đặt [chưa xác minh cho giống cụ thể]",
  "stages_gdd": [
    { "id": "nay_mam", "from_gdd": 0 },
    { "id": "de_nhanh", "from_gdd": 170 },
    { "id": "lam_dong", "from_gdd": 680 },
    { "id": "tro_bong", "from_gdd": 1020 },
    { "id": "chin", "from_gdd": 1275 }
  ],
  "stages_gdd_source": "knowledge.sample.json [chưa xác minh; cần số theo giống lúa thật]",
  "salinity_fao29": {
    "ece_threshold_ds_m": 3.0,
    "ecw_threshold_ds_m": 2.0,
    "ece_zero_yield_ds_m": 11.0,
    "ecw_zero_yield_ds_m": 7.6,
    "slope_pct_per_ds_m": 12.0,
    "source": "FAO-29 Rev. 1, Bảng 4 (Oryza sativa, suy độ dốc ≈ 11,9%/dS/m; Maas–Hoffman 12%); hiển thị 1‰ ≈ 1,25–1,56 dS/m theo FAO T0667E [hệ số địa phương chưa xác minh]"
  }
}
```

### 7.2. Mẫu `knowledge/crops/dau_xanh.json`
```json
{
  "_note": "Bản nháp từ A.0 bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md + catalog.json [chưa xác minh cho ĐBSCL].",
  "base_temp_c": 8.0,
  "base_temp_source": "Tài liệu sinh lý Vigna radiata / FAO (phổ biến 8,0–10,0 °C) [chưa xác minh hiệu chỉnh ĐBSCL]",
  "kc_by_day": [
    { "from_day": 0, "kc": 0.4 },
    { "from_day": 20, "kc": 1.15 },
    { "from_day": 58, "kc": 0.35 }
  ],
  "kc_source": "FAO-56 Bảng 12 (Beans, dry / Pulses); ánh xạ theo mốc from_day trong catalog.json [chưa xác minh cho ĐBSCL]",
  "heat_threshold_c": 35,
  "heat_threshold_source": "Ngưỡng sốc nhiệt ra hoa 35–40 °C (bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md A.0) [chưa xác minh]",
  "stages": [
    { "id": "cay_con", "from_day": 0 },
    { "id": "ra_hoa", "from_day": 20 },
    { "id": "tao_qua", "from_day": 35 },
    { "id": "chin", "from_day": 58 }
  ],
  "stages_source": "catalog.json [chưa xác minh mốc NSG riêng từng giống ĐBSCL]",
  "stages_gdd": [
    { "id": "cay_con", "from_gdd": 0 },
    { "id": "ra_hoa", "from_gdd": 380 },
    { "id": "tao_qua", "from_gdd": 665 },
    { "id": "chin", "from_gdd": 1100 }
  ],
  "stages_gdd_source": "Ước tính từ bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md A.0 [chưa xác minh hoàn toàn cho giống ĐBSCL]",
  "salinity_fao29": {
    "ece_threshold_ds_m": 1.8,
    "slope_pct_per_ds_m": 20.7,
    "reference_dry_bean_ece_ds_m": 1.0,
    "reference_dry_bean_ecw_ds_m": 0.7,
    "source": "Cập nhật Maas–Hoffman cho Vigna radiata (1,8 dS/m) & FAO-29 Bảng 4 cho Phaseolus vulgaris (ECe 1,0 / ECw 0,7); quy đổi ‰ [chưa xác minh]"
  }
}
```

### 7.3. Mẫu `knowledge/crops/bap.json`
```json
{
  "_note": "Bản nháp từ B.0 bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md + catalog.json [chưa xác minh cho ĐBSCL].",
  "base_temp_c": 10.0,
  "base_temp_source": "Tài liệu sinh lý Zea mays / FAO (T_base = 10,0 °C) [chưa xác minh hiệu chỉnh ĐBSCL]",
  "kc_by_day": [
    { "from_day": 0, "kc": 0.3 },
    { "from_day": 30, "kc": 1.2 },
    { "from_day": 55, "kc": 0.6 }
  ],
  "kc_source": "FAO-56 Bảng 12 (Maize, grain: Kc_ini 0,30, Kc_mid 1,20, Kc_end 0,35–0,60); ánh xạ mốc from_day của catalog.json [chưa xác minh cho ĐBSCL]",
  "heat_threshold_c": 35,
  "heat_threshold_source": "Nghiên cứu sức sống phấn ngô (35–38 °C) (bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md B.0) [chưa xác minh]",
  "stages": [
    { "id": "cay_con", "from_day": 0 },
    { "id": "tro_co", "from_day": 30 },
    { "id": "chin", "from_day": 55 }
  ],
  "stages_source": "catalog.json [chưa xác minh mốc NSG riêng từng giống lai/nếp]",
  "stages_gdd": [
    { "id": "cay_con", "from_gdd": 0 },
    { "id": "tro_co", "from_gdd": 510 },
    { "id": "chin", "from_gdd": 935 }
  ],
  "stages_gdd_source": "Ước tính từ bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md B.0 [chưa xác minh hoàn toàn cho giống ĐBSCL]",
  "salinity_fao29": {
    "ece_threshold_ds_m": 1.7,
    "ecw_threshold_ds_m": 1.1,
    "slope_pct_per_ds_m": 12.0,
    "source": "FAO-29 Rev. 1, Bảng 4 (Zea mays); quy đổi địa phương ‰ [chưa xác minh]"
  }
}
```

