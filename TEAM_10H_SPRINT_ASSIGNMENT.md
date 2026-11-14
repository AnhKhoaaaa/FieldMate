# FieldMate: Kế hoạch Tác chiến 10 Tiếng & Phân công "0% Conflict" (5 Luồng Độc Lập)

> **Tài liệu lưu hành nội bộ cho team trước giờ nước rút Hackathon (10 tiếng).**  
> **Nguyên tắc tối thượng:** Không ép cứng số người (dù team có 2, 3, 4 Dev hay phối hợp cùng Coding Agent). Chia việc theo **5 Luồng Độc Lập (Conflict-Free Lanes)** dựa trên **ranh giới thư mục/file riêng biệt**, đảm bảo chạy song song không đụng code và không chờ nhau.

---

## 1. Tuyên ngôn Định hướng Mới (Chốt 10 tiếng cuối)

### Hai tính năng cốt lõi của sản phẩm
1. **Tính năng 1 — Gợi ý Luân canh Đa nguồn (Data-Driven Crop Rotation):**
   - Hợp nhất **3 nguồn dữ liệu**:
     1. **NASA EO:** Lịch sử đất từ vệ tinh (`consecutive_rice_seasons`, `fallow_days_per_year`, `flood_frequency`), độ ẩm nền vùng (`SMAP`), khí hậu/bốc thoát hơi nước (`NASA POWER`), mức độ giữ nước cánh đồng lân cận (`HLS`).
     2. **Trạm quan trắc địa phương Mekong Rynan IoT (tại cống/xã):** Độ mặn & thủy triều (`salinity_canal`, `tide_level`), chất lượng nước (`pH`, `EC`, `alkalinity`), và mật độ rầy nâu từ bẫy đèn thông minh (`bph_light_trap`).
     3. **Tri thức Nông học ĐBSCL (Viện Lúa ĐBSCL / FAO-56 / Sở NN):** Nhu cầu nước từng cây ($m^3/\text{ha}$), tác động đạm cho đất ($\pm\text{kg N/ha}$), ngưỡng chịu mặn ($\text{‰}$), chi phí & giá bán tham khảo.
   - **Mở khóa Luân canh 365 ngày:** Gỡ bỏ rào cản *"chỉ mở trước thu hoạch 21 ngày"*. Ban Giám Khảo (BGK) và nông dân có thể mở màn hình Luân canh vào **bất kỳ ngày nào trong năm** để mô phỏng và so sánh 3 chiến lược (chưa tới mốc 21 ngày sẽ hiển thị nhãn dự phóng theo dữ liệu tính tới hôm nay).
2. **Tính năng 2 — Đồng hành cùng vụ Lúa (Field-Mate Rice Companion):**
   - Trong bản demo 10 tiếng này, **dồn 100% nguồn lực làm thật sâu và chuẩn cho cây Lúa** (các cây màu khác để ở mục hướng phát triển mở rộng).
   - Bổ sung đầy đủ chuỗi nhiệm vụ hằng ngày bám sát 5 giai đoạn của lúa (`nay_mam`, `de_nhanh`, `lam_dong`, `tro_bong`, `chin`): mở cống lấy nước ngọt khi triều rút & mặn thấp, đóng cống khẩn khi mặn Rynan $> 2\text{‰}$, bón phân đón đòng theo nhiệt tích lũy GDD, rút nước phơi ruộng (AWD), rút nước trước gặt, chuẩn bị đất cho cây luân canh vụ tới, cảnh báo sớm bệnh + sâu rầy, và giữ lại vũ khí ăn điểm **"Vệ tinh tự kiểm tra (`self-check`)"**.

### Quyết định kỹ thuật chốt cứng
* **Bỏ hẳn LLM (Google Gemini):** Không gọi LLM sinh văn bản nữa. Thay bằng **Công thức Chấm điểm Đa tiêu chí (MCDA — Multi-Criteria Decision Analysis)** chạy trực tiếp bằng code dựa trên trọng số ưu tiên của nông dân (`an_toan` vs `loi_nhieu`) + **Sinh ngôn ngữ có kiểm soát (Deterministic Template NLG)**.
* **Lợi ích thực chiến:** Tốc độ tải **0 ms**, **0% rủi ro bịa số**, **0 đồng API token**, chạy **offline/WebAssembly 100% ổn định** khi BGK chấm bài.

---

## 2. Bảng Kiểm toán Độ phân giải NASA & Sự thật Khoa học (Cả team phải thống nhất)

> Thửa mẫu Trà Cú (`contracts/field.example.json`) có diện tích **$0.27\text{ ha}$ ($3$ pixels $30\text{ m}$ xếp hình chữ L)**. Nếu thuyết trình sai về độ phân giải vật lý, BGK NASA sẽ đánh rớt ngay. Toàn đội thống nhất xử lý đúng như bảng dưới:

| Bộ dữ liệu / Chỉ số | Độ phân giải & Giới hạn vật lý thật | Vấn đề trên nhánh `main` hiện tại | Hành động Sửa chuẩn Khoa học |
|---|---|---|---|
| **NASA HLS v2.0**<br>(`HLSS30` + `HLSL30`) | **30 m × 30 m**<br>(Mùa mưa ĐBSCL mây che nhiều) | Thửa $0.27\text{ ha}$ có $0$ pixel lõi (cả 3 pixel đều chạm bờ, bị nhiễu biên *Mixed Pixel*). | **GIỮ:** Đo ở cấp **Cụm cánh đồng đồng nhất (Homogeneous Field Cluster $3\text{–}5\text{ ha}$, bán kính $120\text{ m}$)** để tính `NDVI`, `LSWI`, Sổ đất (`consecutive_rice_seasons`, `fallow_days_per_year`), và ghi rõ trên UI: *"Kiểm theo cụm ruộng"*. |
| **NASA OPERA RTC-S1**<br>(Radar Sentinel-1 VH/VV) | **30 m × 30 m**<br>Xuyên mây 100% | Khi lúa giao tán (`NDVI >= 0.7`), radar C-band bị tán lá chặn nên `field_water = null`. | **GIỮ LÀM VŨ KHÍ SỐ 1:** Dùng xuyên mây để phát hiện ngập đầu vụ & tự kiểm tra (`self-check`) bơm/rút nước. Khi giao tán trả `null` kèm giải thích trung thực về giới hạn tia C-band. |
| **NASA POWER**<br>(`T2M`, `RH2M`, `PRECTOTCORR`) | **~50 km × 60 km**<br>Độ trễ ~3 ngày | Đang dùng đơn độc để gánh cả thời tiết tại thửa ruộng. | **GIỮ CHO NỀN KHÍ HẬU & LỊCH SỬ:** Dùng tính `GDD`, `ET0` (FAO-56) và chuẩn lịch sử 10 năm. Kết hợp trạm **Mekong Rynan** cho mưa/ẩm/mặn cục bộ tại xã. |
| **NASA SMAP L4**<br>(`SPL4SMGP` Root-zone) | **9 km × 9 km**<br>($8,100\text{ ha/pixel}$) | Độ phân giải quá thô, không phản ánh từng ruộng có bờ bao giữ nước. | **SỬA VAI TRÒ:** Chỉ dùng làm **Chỉ số khô hạn nền toàn huyện (`soil_moisture_anomaly`)** để chấm điểm rủi ro khô hạn trong công thức Luân canh; cấm dùng để phán ruộng lúa đang khô hay ướt. |
| **NASADEM / SRTM**<br>(`NASADEM_HGT`) | **30 m**, cao độ tính bằng **số nguyên mét ($\pm 1\text{–}5\text{ m}$)**, đo năm **2000** | `rules.sample.json` dùng ngưỡng `±1.0 m` để phân biệt ruộng gò hay ruộng trũng. | **LOẠI BỎ KHỎI PHÉP ĐO THỬA:** Ở ĐBSCL chênh lệch ruộng cao–trũng chỉ $15\text{–}30\text{ cm}$, đồng thời ĐBSCL đã sụt lún nhiều từ năm 2000. Thay bằng **Tần suất ngập thực tế từ vệ tinh (`flood_frequency`)**. |
| **NASA ECOSTRESS**<br>(`ECO_L4T_ESI`) | **70 m × 70 m**<br>Quỹ đạo ISS không đều | 2 năm 2018–2020 ở Trà Cú chỉ có **4 ảnh sạch mây**, và luôn `null` trên ruộng lúa ngập nước. | **HẠ CẤP:** Không hiển thị chỉ số này trên màn hình theo dõi Lúa (tránh hiện `null` vô nghĩa). Chỉ nhắc trong kiến trúc mở rộng cho cây màu mùa khô. |
| **`peer_ndvi_gap` & `peer_same_crop_pct`** | Mỗi pixel $30\text{ m} \ne 1$ thửa ruộng | Code cũ gọi 446 pixels là *"446 ruộng"* và lấy 3 pixel biên của thửa $0.27\text{ ha}$ trừ trung vị vùng để kích hoạt cảnh báo bệnh lúa! | **SỬA BẢN CHẤT:**<br>1. Bỏ hẳn việc dùng `peer_ndvi_gap` kích hoạt cảnh báo bệnh cho thửa $< 0.5\text{ ha}$.<br>2. Đổi `peer_same_crop_pct` thành **"Độ đồng pha xuống giống cánh đồng $500\text{ m}$"** (% diện tích cùng nhóm cây, cùng đợt sạ) phục vụ cảnh báo né rầy và rút nước chung. |

---

## 3. Nguyên tắc Phân việc "0% Conflict": Chia theo 5 Luồng Độc Lập

Để không bao giờ xảy ra Git merge conflict dù nhóm có bao nhiêu người, chúng ta **chia ranh giới sở hữu theo thư mục (File Ownership Matrix)**. Một người hoặc 1 Coding Agent chỉ được sửa đúng các file trong Luồng của mình:

| Luồng | Tên Luồng | Thư mục / File SỞ HỮU ĐỘC QUYỀN | Người / Agent CẤM ĐỤNG VÀO |
|---|---|---|---|
| **Luồng A** | **Nông học, Dữ liệu Rynan & Công thức Khoa học** | • `knowledge/` (`luan-canh/`, `crops/`, `benh.json`, `local-sources/`)<br/>• `docs/02-nghien-cuu/` | Không sửa file trong `pipeline/`, `app/`, `contracts/`, `submission/` |
| **Luồng B** | **Python Pipeline, Độ phân giải NASA & Gói Demo 366 ngày** | • `pipeline/` (`ingest/`, `indices/`, `export/`, `demo/`, `config/`, `tests/`)<br/>• `contracts/daily-indices.schema.json`, `contracts/daily-indices.example.json`<br/>• `app/assets/demo/` *(chỉ xuất output cuối sau khi build gói)* | Không sửa `app/lib/`, `knowledge/`, `submission/` |
| **Luồng C** | **App Logic: Công thức MCDA Luân canh & Nhiệm vụ Lúa** | • `app/lib/domain/`, `app/lib/ai/`, `app/lib/data/`, `app/lib/knowledge/`, `app/lib/app/providers.dart`<br/>• `app/assets/knowledge/catalog.json`<br/>• `app/test/` *(trừ widget test thuần UI nếu cần)* | Không sửa `app/lib/ui/`, `app/lib/l10n/`, `pipeline/`, `contracts/` |
| **Luồng D** | **Flutter UI/UX: Ma trận Luân canh, Thẻ Khoa học & Đồng hành** | • `app/lib/ui/` (`screens/`, `tabs/`, `widgets/`, `theme/`)<br/>• `app/lib/l10n/` (`app_vi.arb`, `app_localizations*.dart`) | Không sửa `app/lib/domain/`, `app/lib/ai/`, `app/lib/data/`, `pipeline/` |
| **Luồng E** | **Bài nộp, Kịch bản 30s, Slide & Kiểm thử End-to-End** | • `submission/` (`kich-ban-thuyet-trinh.*`, `presentation.html`)<br/>• `README.md`, `TEAM_*` | Không sửa `pipeline/`, `app/lib/` |

### Quy tắc Giao tiếp Hợp đồng (Tránh chờ nhau)
1. **Giờ 0 → Giờ 2 (Điểm đồng bộ 1):** **Luồng A** giao bảng thông số 3 phương án luân canh + mẫu dữ liệu Mekong Rynan; **Luồng B** chốt tên key JSON mới trong `contracts/daily-indices.schema.json` (ví dụ: `salinity_canal`, `tide_level`, `ph_canal`, `ec_canal`, `bph_light_trap`) để **Luồng C** đọc sẵn không cần đợi pipeline chạy xong.
2. **Giờ 2 → Giờ 5 (Điểm đồng bộ 2):** **Luồng C** chốt xong class/model `PlanOption` & `RotationScoreBreakdown` trong `app/lib/ai/plan_options.dart` và gỡ khóa 21 ngày ở mức provider/domain (nhưng giữ tương thích API để **Luồng D** vẽ UI song song trên dữ liệu mock hoặc provider).
3. **Giờ 7 → Giờ 8 (Tích hợp):** Merge lần lượt theo thứ tự: `Luồng A` $\rightarrow$ `Luồng B` (kèm `app/assets/demo/`) $\rightarrow$ `Luồng C` $\rightarrow$ `Luồng D` $\rightarrow$ `Luồng E`.

---

## 4. Phiếu Giao Việc Chi Tiết Từng Luồng (Copy-Paste gửi thẳng cho Team / Agent)

---

### 📋 PHIẾU LUỒNG A — Nông học, Dữ liệu Mekong Rynan & Công thức MCDA
* **Nhánh Git:** `git switch -c knowledge/rynan-mcda-specs`
* **Phạm vi file được phép sửa:** `knowledge/**`, `docs/02-nghien-cuu/**`
* **Checklist công việc:**
  - **Giờ 1–2 (Chốt thông số Luân canh Lúa tại Trà Cú):**
    1. Chuẩn hóa 4 phương án ứng viên sau lúa Thu Đông tại Trà Cú (với đầy đủ nguồn trích dẫn Viện Lúa ĐBSCL / FAO-56 / Sở NN):
       - `lua_nhu_cu` (Lúa Đông Xuân như cũ - mốc A bắt buộc).
       - `lua_chiu_man_som` (Lúa ngắn ngày / giống chịu mặn gieo sớm).
       - `dau_xanh` (Đậu xanh ngắn ngày chịu hạn).
       - `bo_trong_cai_tao` hoặc `bap` (Phương án dự phòng khi mặn/úng vượt ngưỡng).
    2. Chốt số liệu định lượng cho từng phương án:
       - Lượng nước cần ($m^3/\text{ha}$).
       - Tác động đạm/đất ($\pm\text{kg N/ha}$, cắt vòng rầy/bệnh).
       - Ngưỡng chịu mặn tối đa tại cống ($\text{‰}$) và ngưỡng ngập cánh đồng lân cận (`neighbor_flooded_pct`).
       - Chi phí đầu tư & biên lợi nhuận tham khảo (triệu đồng/công $1,000\text{ m}^2$).
    3. Chốt **Công thức MCDA** tính điểm $S_i \in [0, 100]$ theo 4 trục ($C_{\text{nước}}, C_{\text{mặn}}, C_{\text{đất}}, C_{\text{lợi nhuận}}$) và 2 bộ trọng số: `an_toan` vs `loi_nhieu`.
  - **Giờ 2–4 (Chuẩn hóa dữ liệu trạm Mekong Rynan 2019–2020 & Nhiệm vụ Lúa):**
    1. Xây dựng bảng dữ liệu lịch sử đồng bộ kịch bản hạn mặn 2019–2020 tại Trà Cú (cống Cần Chông / trạm Rynan Trà Vinh) gồm: độ mặn theo ngày ($\text{‰}$), đỉnh triều, $\text{pH}$, độ kiềm, $\text{EC}$, và mật độ rầy nâu bẫy đèn.
    2. Bổ sung danh sách **6–8 nhiệm vụ đồng hành suốt vụ Lúa** theo từng giai đoạn trong `knowledge/` (mở cống lấy nước ngọt khi triều rút & mặn $< 1\text{‰}$, đóng bọng khẩn khi mặn $> 2\text{‰}$, bón thúc theo GDD, rút nước phơi ruộng AWD, rút nước trước gặt 10 ngày, cày ải chuẩn bị cho cây luân canh đã chọn).
  - **Giờ 5–6:** Bàn giao toàn bộ JSON/Markdown specs cho Luồng B và Luồng C; phối hợp với Luồng E kiểm tra câu chữ tiếng Việt dễ hiểu cho nông dân.
* **Definition of Done:** Toàn bộ thông số đều ghi rõ nguồn thực tế hoặc đánh dấu `[chưa xác minh]` đúng luật; công thức MCDA tính ra điểm hợp lý khi thử tay trên ngày hạn mặn Trà Cú (`2019-12-16` và `2020-03-20`).

---

### 📋 PHIẾU LUỒNG B — Python Pipeline, Sửa Độ phân giải NASA & Gói Demo 366 Ngày
* **Nhánh Git:** `git switch -c pipeline/nasa-audit-and-rynan`
* **Phạm vi file được phép sửa:** `pipeline/**`, `contracts/daily-indices.schema.json`, `contracts/daily-indices.example.json`, `app/assets/demo/**`
* **Checklist công việc:**
  - **Giờ 1–2 (Chốt Contract & Sửa lỗi độ phân giải NASA):**
    1. Cập nhật `contracts/daily-indices.schema.json` và `contracts/daily-indices.example.json` bổ sung nhóm chỉ số trạm Mekong Rynan (`salinity_canal`, `tide_level`, `ph_canal`, `ec_canal`, `bph_light_trap`) với đủ 3 trường `value`, `unit`, `confidence`.
    2. **Sửa `pipeline/indices/peers.py`:** Sửa wording/ngữ nghĩa từ đếm *"ruộng"* (thực chất là pixel $30\text{ m}$) sang *"Độ đồng pha xuống giống trên diện tích cánh đồng bán kính $500\text{ m}$"*. Bỏ việc dùng `peer_ndvi_gap` kích hoạt nâng cấp cảnh báo bệnh cho thửa nhỏ $< 0.5\text{ ha}$ trong `pipeline/indices/disease.py` và `pipeline/run_day.py`.
    3. **Loại bỏ NASADEM (`dem.py`):** Gỡ việc dùng độ cao SRTM sai số mét (`±1 m`) trong `pipeline/run_day.py` (`crop_indicators`) và `pipeline/indices/crop_type.py`; thay bằng `flood_frequency` thực tế.
    4. **Cập nhật lý do độ tin cậy (Confidence Reasons):** Làm rõ giới hạn độ phân giải của SMAP ($9\text{ km}$ — bối cảnh khô hạn huyện), NASA POWER ($50\text{ km}$ — khí hậu nền vùng), HLS ($30\text{ m}$ — cụm ruộng $3\text{–}5\text{ ha}$), và OPERA RTC-S1 (radar không xuyên qua tán lúa khi giao tán).
  - **Giờ 3–5 (Nạp chuỗi Mekong Rynan & Tái tạo gói 366 ngày):**
    1. Viết `pipeline/ingest/rynan.py` đọc dữ liệu lịch sử Mekong Rynan đã đồng bộ từ Luồng A (tuyệt đối tuân thủ *No-Lookahead Rule*: ngày $D$ chỉ đọc số đo tính tới ngày $D$).
    2. Đưa biến mặn cống (`salinity_canal`) và bẫy đèn rầy nâu (`bph_light_trap`) vào `pipeline/run_day.py` (kết hợp cảnh báo rầy nâu/bệnh).
    3. Chạy lại `pipeline/demo/build_year.py` xuất toàn bộ 366 ngày cho `tra-cu-2019-2020`, đồng bộ sang `app/assets/demo/`.
  - **Giờ 6–7 (Kiểm thử):** Cập nhật và chạy test toàn bộ `pipeline/tests/`.
* **Definition of Done:**
  - `flake8 pipeline/ --count --select=E9,F63,F7,F82 --show-source --statistics` đạt 0 lỗi.
  - `cd pipeline && pytest tests/` pass 100%.
  - File mẫu `contracts/daily-indices.example.json` khớp schema `daily-indices.schema.json`.

---

### 📋 PHIẾU LUỒNG C — App Domain, Bỏ LLM $\rightarrow$ MCDA Engine & Nhiệm vụ Lúa
* **Nhánh Git:** `git switch -c app/mcda-rotation-engine`
* **Phạm vi file được phép sửa:** `app/lib/domain/**`, `app/lib/ai/**`, `app/lib/data/**`, `app/lib/knowledge/**`, `app/lib/app/providers.dart`, `app/assets/knowledge/catalog.json`, `app/test/**`
* **Checklist công việc:**
  - **Giờ 1–2 (Gỡ bỏ hoàn toàn LLM):**
    1. Trong `app/lib/app/providers.dart` và `app/lib/ai/plan_composer.dart`: Loại bỏ nhánh gọi mạng `GeminiAiClient` và các cờ `AI_API_KEY`. `PlanComposer` chuyển 100% sang **Deterministic Rotation Engine** (0ms latency, không bao giờ rớt mạng hay timeout).
    2. Gỡ bỏ cơ chế `banned_terms` cực đoan trong `app/assets/knowledge/catalog.json` và `app/lib/ai/plan_validator.dart`, thay bằng từ điển thuật ngữ khoa học NASA (`NDVI`, `LSWI`, `SMAP`, `ET0`, `OPERA Radar`) để UI gắn Tooltip giải thích.
  - **Giờ 3–5 (Xây dựng Công thức MCDA & Mở khóa 365 ngày):**
    1. Trong `app/lib/ai/plan_options.dart` & `app/lib/ai/fallback_plan.dart` (hoặc module mới `app/lib/domain/rotation_engine.dart`):
       - Parse thêm dữ liệu định lượng của từng cây trong `catalog.json` (lượng nước $m^3/\text{ha}$, đạm $\pm\text{kg N/ha}$, ngưỡng chịu mặn $\text{‰}$, lợi nhuận ước tính).
       - Cài đặt công thức chấm điểm $S_i \in [0, 100]$ dựa trên: Dữ liệu NASA (`consecutive_rice_seasons`, `soil_moisture_anomaly`, `water_deficit_7d`, `neighbor_flooded_pct`) + Dữ liệu Mekong Rynan (`salinity_canal`, `bph_light_trap`) + Trọng số `priority` (`an_toan` vs `loi_nhieu`).
       - Khi `salinity_canal >= 4.0‰`, tự động khóa hoặc giáng điểm mạnh phương án `lua_nhu_cu` (nhưng vẫn giữ mốc A làm đối chứng với cảnh báo rủi ro mất trắng rõ ràng), đồng thời đẩy phương án chịu mặn / cây ngắn ngày lên B, C.
       - Xuất kèm `scoreBreakdown` (điểm từng trục Nước / Mặn / Đất / Lợi nhuận) trong `PlanOption` để Luồng D vẽ bảng so sánh.
    2. **Mở khóa màn hình Luân canh:** Trong `app/lib/domain/decision.dart` & `app/lib/app/providers.dart`, đảm bảo `planProvider` **luôn trả về 3 chiến lược luân canh vào mọi ngày trong năm** (không trả `null` khi ngoài cửa sổ 21 ngày; đính kèm cờ `isSimulationPreview = true` nếu chưa tới mốc 21 ngày trước thu hoạch).
  - **Giờ 5–7 (Mở rộng Kho Nhiệm vụ Lúa & Cầu nối Luân canh):**
    1. Cập nhật `app/assets/knowledge/catalog.json` và `app/lib/domain/rules.dart`: Bổ sung đầy đủ luật sinh nhiệm vụ Lúa kết hợp GDD + Mặn/Thủy triều Rynan + Mật độ rầy nâu + Nhiệm vụ chuẩn bị đất cho cây luân canh đã chọn ở vụ tới.
    2. Đảm bảo việc chọn phương án trên tab Hôm nay và đổi `priority` trên màn hình Luân canh cập nhật lại state ngay lập tức.
* **Definition of Done:**
  - `cd app && flutter analyze --no-fatal-infos` đạt 0 lỗi.
  - `cd app && flutter test` pass 100% (cập nhật các test cũ vốn test cơ chế khóa 21 ngày hoặc Gemini HTTP client).

---

### 📋 PHIẾU LUỒNG D — Flutter UI/UX: Ma trận Luân canh, Thẻ Khoa học & Đồng hành
* **Nhánh Git:** `git switch -c ui/rotation-matrix-and-science-cards`
* **Phạm vi file được phép sửa:** `app/lib/ui/**`, `app/lib/l10n/**`
* **Checklist công việc:**
  - **Giờ 1–3 (Thiết kế & Chuẩn bị UI trên dữ liệu hiện có):**
    1. **Mở khóa `PlanScreen` (`app/lib/ui/screens/plan_screen.dart`) & `FlowTab` (`app/lib/ui/tabs/flow_tab.dart`):**
       - Xóa bỏ màn hình trống *"Chưa tới mốc chọn cách làm"* và nút nhảy demo gượng ép.
       - Hiển thị rõ banner trạng thái: Nếu đang ở trước mốc 21 ngày, hiện chip *"Chế độ mô phỏng luân canh — Dự phóng theo số liệu tới hôm nay"*; nếu trong 21 ngày cuối vụ, hiện *"Mốc quyết định chính thức cho vụ tới"*.
    2. **Thêm nút chuyển nhanh Ưu tiên ("An toàn là chính" $\leftrightarrow$ "Lời nhiều là chính")** ngay trên đầu `PlanScreen` để BGK bấm đổi và thấy điểm số + thứ tự xếp hạng B, C nhảy trực tiếp không cần quay ra màn hình Settings.
  - **Giờ 4–6 (Bảng So Sánh Định Lượng & Thẻ Giải Thích Khoa Học):**
    1. **Widget Bảng Đối chiếu 3 Chiến lược (Trade-off Matrix)** ở phần trên của `PlanScreen`: So sánh ngang hàng 3 cột A, B, C theo 5 dòng trực quan:
       - Điểm thích ứng tổng thể ($0\text{–}100$).
       - Nhu cầu nước ($m^3/\text{ha}$).
       - Sức khỏe đất & Đạm ($\pm\text{kg N/ha}$).
       - Rủi ro mặn / ngập (`Mặn cống Rynan` + `HLS xung quanh`).
       - Chi phí / Lợi nhuận dự kiến.
    2. **Thẻ Minh bạch Độ phân giải & Khoa học NASA (`info_sheet.dart`, `term_text.dart`):**
       - Hiển thị nhãn nguồn rõ ràng trên từng chỉ số ở `TodayTab`, `StatusTab`, `SoilTab`, `PlanScreen`: phân biệt rạch ròi `[NASA HLS 30m - Cụm ruộng]`, `[NASA OPERA Radar 30m]`, `[NASA SMAP 9km - Vùng]`, `[NASA POWER 50km]`, và `[Trạm Mekong Rynan - Cống địa phương]`.
       - Khi chạm vào thuật ngữ (`NDVI`, `ET0`, `OPERA Radar`, `SMAP`, `EC/pH`), mở sheet giải thích bình dị + giải thích trung thực giới hạn độ phân giải.
  - **Giờ 7–8 (Hoàn thiện hiển thị Nhiệm vụ Lúa & Dữ liệu Rynan trên `TodayTab`):**
    1. Hiển thị thẻ tóm tắt nhanh số đo cống Mekong Rynan (Độ mặn $\text{‰}$, Triều, Rầy nâu bẫy đèn) bên cạnh thời tiết NASA trên `TodayTab`.
    2. Đảm bảo giao diện Responsive mượt mà trên cả Desktop Web (BGK mở bằng Chrome) và Mobile (Android quay video), giữ nguyên phong cách mộc mạc, chữ to rõ, không thêm hiệu ứng "Live AI/Live Data" giả tạo.
* **Definition of Done:**
  - `cd app && flutter analyze --no-fatal-infos` pass.
  - `cd app && flutter build web --release` build ra bản web thành công không lỗi.

---

### 📋 PHIẾU LUỒNG E — Bài nộp, Kịch bản 30s, Slide & Tổng kiểm thử
* **Nhánh Git:** `git switch -c submission/final-pitch-sync`
* **Phạm vi file được phép sửa:** `submission/**`, `README.md`
* **Checklist công việc:**
  - **Giờ 1–4 (Viết lại câu chuyện Pitch chuẩn 100% thực tế):**
    1. Sửa `submission/thuyet-trinh/kich-ban-thuyet-trinh.json`, `.md` và `presentation.html`:
       - Bỏ toàn bộ đoạn quảng cáo *"Dùng AI Gemini viết lời khuyên"* $\rightarrow$ Đổi sang thông điệp đắt giá hơn: *"Thuật toán nông học xác thực (MCDA) kết hợp Viễn thám đa tầng NASA + Trạm IoT Mekong Rynan + Kiểm soát văn bản tuyệt đối an toàn cho nông dân (0% AI hallucination)"*.
       - Đưa slide/phân cảnh **Trung thực Độ phân giải** vào bài trình bày: Giải thích rõ vì sao ruộng 3 công ($0.27\text{ ha}$) dùng HLS 30m theo cụm ruộng, dùng SMAP 9km cho bối cảnh hạn vùng, và dùng Mekong Rynan để lấp đúng khoảng trống độ mặn tại cống mà vệ tinh không đo được.
       - Làm nổi bật tính năng **Đồng hành vụ Lúa** với vòng lặp **Vệ tinh tự kiểm (`OPERA RTC-S1`)** trong 10 giây cuối của video 30s.
  - **Giờ 5–7:** Chuẩn bị trang mô tả dự án nộp trên portal NASA Space Apps Challenge (liệt kê đúng các bộ dữ liệu NASA đã dùng: HLS, OPERA RTC-S1, POWER, SMAP L4; ghi rõ giới hạn của ECOSTRESS & NASADEM).
  - **Giờ 8–10 (Tích hợp cuối, Chốt Web & Quay Video):**
    1. Sau khi merge đủ Luồng A–D vào `main`, kiểm tra bản web trên Firebase Hosting (`https://field-mate.web.app`) với 3 kịch bản: Đổi ưu tiên An toàn $\leftrightarrow$ Lời nhiều, Kéo thanh tua tới ngày mặn cao `2020-03-20`, Kiểm tra bấm chọn phương án ở tab Hôm nay.
    2. Quay video demo 30s khớp 100% số liệu trên Web App và Slide.

---

## 5. Cách ghép người linh hoạt theo quân số thực tế của Team

Bạn không cần có đủ 5–6 người mới chạy được kế hoạch trên. Hãy áp dụng bảng ghép sau tùy vào nhân lực đang ngồi cùng bạn lúc này:

| Quân số hiện có | Cách ghép Luồng tối ưu (Không conflict) |
|---|---|
| **Trường hợp 1: 2 người (1 Dev + 1 Nông học/Pitch) + Coding Agent** | • **Nông học/Pitch:** Chạy **Luồng A** (Giờ 1–4) $\rightarrow$ sang **Luồng E** (Giờ 5–10).<br/>• **Dev + Agent 1:** Chạy **Luồng B** (Giờ 1–4).<br/>• **Dev + Agent 2:** Chạy **Luồng C** (Giờ 2–6) $\rightarrow$ sang **Luồng D** (Giờ 6–9).<br/>• Giờ 9–10: Merge, deploy Firebase, quay video. |
| **Trường hợp 2: 3 người (2 Dev + 1 Nông học/Pitch) + Coding Agents** | • **Nông học/Pitch:** Giữ **Luồng A** (Giờ 1–4) $\rightarrow$ **Luồng E** (Giờ 5–10).<br/>• **Dev 1 (Python/Data):** Giữ trọn **Luồng B**, hỗ trợ Luồng A viết script chuẩn hóa dữ liệu Rynan.<br/>• **Dev 2 (Flutter/Fullstack):** Làm **Luồng C** (cùng Agent) trong Giờ 1–5 $\rightarrow$ Làm **Luồng D** (cùng Agent) trong Giờ 5–9. |
| **Trường hợp 3: 4 Dev + 1–2 Non-dev (Quân số đầy đủ)** | • Mỗi người/Agent giữ đúng **1 Luồng độc lập** (A, B, C, D, E).<br/>• Luồng C & Luồng D chạy song song ngay từ Giờ 1 dựa trên contract JSON đã chốt ở Luồng B.<br/>• Hoàn thành trước Giờ 8 để có 2 tiếng tổng duyệt và test chéo trên máy thật. |

---

## 6. Thứ tự Merge an toàn vào `main` (Giờ 7–9)

Để không làm gãy CI (`.github/workflows/ci.yml`), merge từng PR theo đúng thứ tự:
1. **PR 1 (`Luồng A`):** Knowledge specs & Bảng dữ liệu Rynan lịch sử.
2. **PR 2 (`Luồng B`):** Pipeline sửa độ phân giải, tích hợp Rynan, cập nhật `contracts/`, đóng gói lại `app/assets/demo/`. *(Chạy `pytest` xanh).*
3. **PR 3 (`Luồng C`):** Gỡ Gemini, chạy MCDA Engine, mở khóa 365 ngày, bổ sung nhiệm vụ Lúa. *(Chạy `flutter test` xanh).*
4. **PR 4 (`Luồng D`):** UI Ma trận so sánh, Thẻ độ phân giải, UI đồng hành & Rynan trên `TodayTab`. *(Chạy `flutter analyze`, `flutter test`, `flutter build web --release` xanh).*
5. **PR 5 (`Luồng E`):** Cập nhật `submission/`, `README.md`, và chạy workflow deploy lên Firebase Hosting.

