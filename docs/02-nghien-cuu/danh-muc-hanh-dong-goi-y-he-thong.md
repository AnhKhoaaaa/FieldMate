# Danh Mục Toàn Bộ Hành Động Hệ Thống Có Thể Gợi Ý

> **Mục đích:** Bảng tra cứu đầy đủ các hành động, cảnh báo, phương án lựa chọn, cổng chuyển đổi vụ và ranh giới trách nhiệm giữa phần **Dev1** (`pipeline/ingest/`, `pipeline/demo/`, `pipeline/indices/`) với **kho tri thức (`knowledge/`) & ứng dụng (`app/`)**.
>
> **Nguồn đối chiếu:** `app/assets/knowledge/catalog.json`, `app/lib/domain/{decision.dart,update_engine.dart,self_check.dart}`, `app/lib/platform/notification_plan.dart`, `docs/02-nghien-cuu/{bao-cao-quy-trinh-va-chi-so-lua-dbscl.md,bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md}` và biên bản bàn giao phần dữ liệu của Dev1.
>
> **Quy ước độ trung thực:** Mọi ngưỡng minh họa/đề xuất chưa có văn bản địa phương ĐBSCL xác nhận đều giữ nhãn `[chưa xác minh]`.

---

## 1. Hành động đang chạy thực tế trong code (`app/` & `catalog.json`)

| Lớp hệ thống | Mã / Thành phần | Kích hoạt / Cơ chế | Đầu ra hành động cho nông hộ |
|---|---|---|---|
| **Tác vụ ruộng** (`catalog.json`) | `cho_nuoc` *(Cho nước vào ruộng)* | `crop == "lua"`, `stages: ["lam_dong", "tro_bong"]`, `water_deficit_7d >= 20` `[chưa xác minh]` **AND** `field_water == false` (`level: chuan_bi`) | 3 nút: **Bơm nước vào hôm nay** (`water_up`, 7d) / **Chờ triều lên, mở cống lấy nước** (`water_up`, 7d) / **Không làm lần này** (`skip: true`) |
| **Tác vụ ruộng** (`catalog.json`) | `tru_nuoc_ngot` *(Trữ nước ngọt vào ruộng)* | `crop == "lua"`, `stages: ["lam_dong", "tro_bong"]`, `salinity_forecast_max >= 1` (`Chi cục Cần Thơ 2026`; `level: chuan_bi`) | 3 nút: **Bơm trữ nước hôm nay** (`water_up`, 5d) / **Đóng cống, giữ nước đang có** (`water_up`, 5d) / **Không làm lần này** (`skip: true`) |
| **Cảnh báo bệnh** (`update_engine.dart`, `catalog.json`) | `dao_on`, `bac_la`, `kho_van` | `diseaseRisk` ở mức `chuanBi` hoặc `khan` | Sắp xếp theo độ khẩn giảm dần và nêu tối đa **2 bệnh cao nhất/ngày** (`alerts.take(2)`) |
| **Mốc quyết định** (`decision.dart`, `catalog.json`) | `decision.lead_days = 21` `[chưa xác minh]`, 8 nhánh `transitions` + `fallback_plan` (5 biến thể `lua`) | Mở trong khoảng `[harvestOn - 21d, harvestOn)` nếu chưa có `decisionMade` | Trả 3 cách làm A/B/C (AI soạn hoặc fallback cố định); lọc nhánh chuyển đổi theo `BranchStatus`: `open`, `caution` (`neighbor_flooded_pct >= 30%`, `lowerConfidence: true`), `locked` (`flood_frequency >= 0.5` hoặc `neighbor_flooded_pct > 70%`) + `rotationHint` (`consecutive_rice_seasons >= 3`) |
| **Thông báo đẩy** (`notification_plan.dart`) | `NotifKind`: `brief(1)`, `urgent(2)`, `decision(3)`, `remind(4)`, `pinned(5)` | - `brief`: hẹn giờ `05:30` mỗi ngày<br>- `urgent`: có việc/bệnh `khan`<br>- `decision`: `decisionPending`<br>- `remind`: chưa chọn sau `remind_after_days = 3` và vệ tinh chưa thấy làm<br>- `pinned`: `salinity_forecast_max >= 1.0` | Chọn 1-chạm qua `chon|<taskId>|<optionId>` ngay trên thông báo; chạm để mở payload `viec:<id>`, `benh:<id>` hoặc `moc` |
| **Tự kiểm vệ tinh** (`self_check.dart`) | `CheckOutcome` (8 trạng thái) | So phương án đã chọn với `seasonEvents` trong cửa sổ kiểm (mặc định `7` ngày; không nhìn trước `today`) | `daLamChac`, `daLamTheoVeTinh`, `khacLuaChon`, `chuaKhop`, `khongLamChac`, `chuaRo`, `chuaKiem`, `khongKiemDuoc` |

---

## 2. Toàn bộ 31 luật trong Rule Engine đề xuất (từ 2 báo cáo nghiên cứu)

### 2.1. Nhóm Lúa — 23 luật chuẩn hóa (`bao-cao-quy-trinh-va-chi-so-lua-dbscl.md`, Phần 3)

| STT | Mã luật | Giai đoạn | Tóm tắt điều kiện kích hoạt (`IF`) | Cấm / Chặn / Bỏ qua | Mức & Phương án chính |
|---|---|---|---|---|---|
| 1 | `chuan_bi_mua_sa` | `truoc_vu` | `rain_onset != null` OR `rain_onset_15d_prob >= 70%` `[chưa xác minh]` AND `salinity < 1,0‰` | Chặn nếu mặn `>= 2,0‰` OR nghỉ sau ĐX `< 14d` (`QĐ 4043`; cách ly `2–3 tuần` theo Vĩnh Long) OR trễ mưa `>= 15d` & xác suất `< 40%` `[chưa xác minh]` | `chuan_bi`/`khan`: Rửa mặn/phèn & san phẳng; hoặc hoãn sạ chờ ngọt & đủ 2–3 tuần |
| 2 | `xu_ly_phen_man_truoc_vu` | `truoc_vu` | Phèn `pH_KCl < 5,0` OR mặn `>= 2,0‰` AND có nước ngọt `< 1,0‰` | Chặn mở cống nếu nguồn ngoài `>= 1,5–2,0‰` | `chuan_bi`: Ngâm 2–3d xả rửa (2–3 lần); bón vôi theo `pH_KCl` (`< 4,0`: 400–500; `4,0–5,0`: 200–300 kg CaO/ha; `> 5,0`: không bón; `QĐ 4043`) |
| 3 | `quan_ly_nuoc_nay_mam` | `nay_mam` | `0–6 NSG` ngập/mưa to (`PRECTOTCORR > 50 mm/24 giờ`, `QĐ 18/2021`) OR `7–10 NSG` khô nứt | Bỏ qua bơm nếu 1–6d đủ ẩm; chặn lấy nước `>= 1,5–2,0‰` | `chuan_bi`/`khan`: Rút giữ ẩm 1–6 NSG; nhử nước tối đa 5 cm (`QĐ 4043`) ở 7–10 NSG |
| 4 | `bon_thuc_1` | `nay_mam` | `7–10 NSS` (`gdd ~120–170` `[chưa xác minh]`), rễ trắng, mặn `< 1,5‰` | Chặn nếu rễ đen ngộ độc hữu cơ/`pH < 4,5`, mặn `>= 1,5–2,0‰`, sắp bão | `chuan_bi`: Bón Đạm+Lân (nước nông `<= 5 cm`); hoặc hoãn Urê thay nước giải độc |
| 5 | `bon_thuc_2` | `de_nhanh` | `18–22 NSS` (`QĐ 4043`; 22–25 với giống dài hơn), `LCC < 4`, không đạo ôn/bạc lá | Giảm/bỏ đạm nếu `LCC >= 4` / `ndvi > normal +0,10` `[chưa xác minh]`; chặn khi bệnh/mặn `> 3‰` | `chuan_bi`/`khan`: Bón theo LCC; hoặc cắt Urê giữ nước `<= 5 cm` trị bệnh trước |
| 6 | `awd_rut_nuoc` | `de_nhanh` | `25–39 NSS` (sau thúc 2 `5–7d`, `QĐ 4043`), mặn 14d `< 1,0‰`, `pH >= 5,0`, không đạo ôn | Chặn AWD nếu mặn 7–14d `>= 1,0‰` (làm đòng), đạo ôn lá, phèn `pH < 4,5`, `neighbor > 70%` `[chưa xác minh]` | `chuan_bi`/`khan`: Phơi `>= 3d` tới ống `−10..−15 cm`; hoặc hủy AWD trữ ngọt `<= 5 cm` |
| 7 | `bon_don_dong` | `lam_dong` | `38–42 NSS` (`QĐ 4043` / `TGST − 50`), tim đèn `1–3 mm`, nước `<= 5 cm` | Bỏ Urê (chỉ Kali) nếu `LCC >= 4`/`ndvi > normal +0,10`; hoãn nếu chưa tim đèn/bệnh/mặn `>= 1,0‰` | `chuan_bi`/`khan`: Bón Đạm+Kali chuẩn 1P5G; hoặc bỏ Urê phòng bệnh |
| 8 | `cho_nuoc` | `lam_dong`, `tro_bong` | `water_deficit_7d >= 20 mm` `[chưa xác minh]` AND mặn `< 1,0‰` AND ngoài kỳ AWD/rút chín | Chặn nếu mặn `>= 1,0‰` hoặc thực tế còn `<= 5 cm`; hạ tin cậy nếu `field_water == null` | `chuan_bi`/`khan`: Bơm ngọt tối đa `5 cm` (`QĐ 4043`); xác minh ống đo AWD |
| 9 | `tru_nuoc_ngot` | `lam_dong`, `tro_bong` | Mặn `7–14d` tới `>= 1,0‰` (`Chi cục Cần Thơ 2026`) AND kênh hiện `< 1,0‰` | Chặn mở cống nếu kênh hiện đã `>= 1,0‰` (đòng/trổ) hoặc `>= 1,3–2,0‰` (FAO-29) | `chuan_bi`/`khan`: Hủy AWD bơm trữ tối đa `5 cm` + đầy mương; hoặc đóng chặt cống dùng ao trữ |
| 10 | `block_bom_man` | Mọi giai đoạn | Mặn `>= 1,0‰` (`lam_dong`, `tro_bong` — Cần Thơ 2026) hoặc `>= 1,3–2,0‰` (FAO-29) OR `>= 4‰` (`[mốc nhóm]`) | Chỉ mở thoáng qua nếu đo trực tiếp miệng cống lúc ròng kiệt `< 1,0‰` | `khan`: Khóa chặt cống tuyệt đối, ngưng đạm; dùng ao ngọt cục bộ |
| 11 | `han_nong_tro` | `tro_bong` | `stage == "tro_bong"` AND `heat_days_35c >= 1d` (`T2M_MAX >= 35 °C`, Jagadish 2007; QĐ 18/2021); nâng mức nếu `RH2M >= 85%` (Weerakoon 2008) | Chặn bơm nếu mặn `>= 1,0‰`; **cấm phun 8–12h sáng** lúc phơi màu | `khan`: Giữ nước ngọt tối đa `5 cm` (`QĐ 4043`) hạ nhiệt tán; hoặc giữ kín ẩm nếu sông mặn |
| 12 | `ret_tro` | `nay_mam`, `tro_bong` | `tro_bong` & `T2M_MIN < 18–20 °C` OR `nay_mam`/`lam_dong` & `T2M_MIN < 15–18 °C` | Chặn ngập tràn đọt nếu `nay_mam` 0–5 NSG | `chuan_bi`/`khan`: Giữ nước ngọt 4–5 cm giữ ấm; ngưng đạm chờ ấm |
| 13 | `canh_bao_dao_on` | `de_nhanh`, `lam_dong`, `tro_bong` | `T2M 20–28 °C` (`T2M_MIN <= 22 °C`), `RH2M > 90%`, `days_in_condition >= 3d` (`khan` từ `5d` tại trổ) `[chưa xác minh]` | Bỏ qua nếu `T2M > 30 °C` & `RH2M < 80%`; chặn Urê/lá, chặn AWD; cấm phun sáng phơi màu & `< 10–14d` trước gặt | `theo_doi` → `khan`: Ngưng Urê, giữ nước 3–5 cm, báo BVTV xã xử lý chiều mát (sau 15:00) |
| 14 | `canh_bao_bac_la` | `de_nhanh`, `lam_dong`, `tro_bong` | `T2M 25–34 °C`, `RH2M >= 85–90%`, mưa `>= 25–30 mm/d` và/hoặc gió `WS2M >= 5–6 m/s` trong `2–3d` `[chưa xác minh]` | Chặn Urê, chặn ngập sâu, **cấm lội ruộng ướt**; cấm phun sáng phơi màu & `< 10–14d` trước gặt | `theo_doi` → `khan`: Ngưng đạm, hạ ngập sâu, báo BVTV chẩn đoán vi khuẩn |
| 15 | `canh_bao_kho_van` | `de_nhanh` muộn → đầu `chin` | `T2M 28–32 °C`, `RH2M >= 85–90%`, khép tán `ndvi >= 0,70`, `>= 3d` (`khan >= 5d`) `[chưa xác minh]` | Chặn Urê, hạ ngập thoáng gốc (trừ trổ không rút kiệt); cấm phun `< 10–14d` trước gặt | `theo_doi` → `khan`: Ngưng đạm, hạ nước thoáng gốc, gọi BVTV nếu leo `> 1/2` thân |
| 16 | `canh_bao_lem_lep_hat` | `lam_dong` muộn, `tro_bong`, đầu `chin` | `tro_bong`, `T2M 26–32 °C`, `RH2M >= 85%` + mưa `10–20 mm/d` hoặc gió `>= 5 m/s` trong `2–3d` `[chưa xác minh]` | Chặn đạm, chặn rút khô lúc trổ; hoãn phun khi đang mưa; cấm phun sáng phơi màu | `theo_doi` → `khan`: Giữ 3–5 cm, kiểm nhện gié/bọ xít, gọi BVTV xử lý chiều mát |
| 17 | `canh_bao_ray_nau` | Mọi giai đoạn | `T2M 25–30 °C`, `RH2M >= 80%` `[chưa xác minh]` + nghỉ `< 21d` / bẫy đèn rộ / hàng xóm gặt / `>= 2–3 con/tép` | **Cấm thuốc trừ sâu phổ rộng `< 40 NSG`**; chặn Urê/AWD; cấm phun hóa học `< 10–14d` trước gặt | `theo_doi` → `khan`: Giữ 3–5 cm, gọi BVTV coi rầy tuổi 1–3; cắt chạy nếu `< 10–14d` |
| 18 | `canh_bao_sau_cuon_la` | `nay_mam` → `tro_bong` | Nhánh A (`< 40 NSG`): phát hiện sâu; Nhánh B (`>= 40 NSG`): `25–29 °C`, `RH2M >= 80%` `[chưa xác minh]`, hại 3 lá đòng | **`< 40 NSG`: CẤM/BỎ QUA thuốc trừ sâu phổ rộng**; `>= 40 NSG` chặn Urê & cấm phun sáng phơi màu | `theo_doi` (`< 40d`) / `chuan_bi`–`khan` (`>= 40d`): Tự bù lá giữ thiên địch; hoặc BVTV bảo vệ 3 lá đòng |
| 19 | `ngo_doc_huu_co_phen` | `nay_mam`, `de_nhanh` | Rễ đen hôi / váng phèn `pH < 4,5` OR nghỉ `< 21d` + ngập liên tục + `ndvi` thấp bất thường | **Cấm Urê** khi rễ đen/cháy phèn; **cấm phơi nứt** trên đất phèn `pH < 4,5` | `khan`: Tháo xả thay nước ngọt `< 1,0‰`; tham vấn rải vôi/Lân kích rễ trắng |
| 20 | `rut_nuoc_chot_gat` | `chin` | Còn `7–15d` trước gặt (rút nước); `85–90%` hạt vàng (`QĐ 4043` 2a) | Hoãn rút nếu còn ngậm sữa (`> 18d` trước cắt); **cấm BVTV `< 10–14d`**; cắt chạy `80–85%` khi bão (`IRRI RKB Harvesting`) | `chuan_bi`/`khan`: Tháo kiệt cứng đất; chốt máy gặt & lò sấy |
| 21 | `xu_ly_rom_va_say` | `sau_gat` | Sau `harvest` (mưa ẩm cần sấy `<= 24h`, `QĐ 4043` 2b; FIRMS báo nhiệt cháy đồng) | **Cấm đốt rơm**; cấm vùi ngập nước (`QĐ 4043` mục 3); sau ĐX giữ khô `>= 14d`; cấm ủ lúa tươi ẩm `> 1–2d` | `chuan_bi`/`khan`: Cuốn rơm / *Trichoderma* nền ráo; sấy cơ giới `<= 14%` ẩm |
| 22 | `quyet_dinh_luan_canh_dat` | `sau_gat` (`>= 14d` sau ĐX) | `soil_rest_status` là `lam_lien_tuc` (`rice_streak >= 3`, `[ngưỡng nhóm]`) / `lam_lien_tuc_lau_nam` (`>= 9`, `[chưa xác minh]`) | **Khóa giữ lúa** nếu `flood_frequency >= 0.5` OR `neighbor_flooded_pct > 70%` `[chưa xác minh]` | `theo_doi`/`chuan_bi`: Sau ĐX giữ khô `>= 14d` (`QĐ 4043`; cách ly `2–3 tuần` theo Vĩnh Long, `60d/năm`) & xen Đậu xanh/Bắp nếu đất thoát tốt |
| 23 | `xu_ly_do_tin_cay_thap` | Toàn vụ | `confidence == "thap"` (mây `>= 25–60d` / POWER trễ `> 7d` / tán `ndvi >= 0,7`) OR `measure_scope == "cum_ruong"` | Không tự phát lệnh bơm/tháo cứng chỉ dựa trên `field_water == null` hay `soil_moisture_anomaly` 9 km | `theo_doi`/`chuan_bi`: Gắn nhãn kiểm theo cánh đồng, nhắc kiểm ống AWD / LCC / bút mặn |

### 2.2. Nhóm Cây luân canh & Cổng chuyển đổi — 8 luật (`bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md`, Phần D.1)

| STT | Mã luật | Đối tượng | Tóm tắt điều kiện (`IF`) & Đầu ra (`THEN`) |
|---|---|---|---|
| 24 | `R-DX-01` | Đậu xanh — mặn | `>= 1,5‰` `[chưa xác minh]` (không ao ngọt riêng): **KHẨN / CẤM TUYỆT ĐỐI** gieo `truoc_vu` hoặc lấy nước kênh; `1,0–1,49‰`: bật ghim, **CẤM mở cống kênh** |
| 25 | `R-DX-02` | Đậu xanh — tưới hạn | `cay_con`/`ra_hoa`/`tao_qua` & (`upland_water_stress < 0.50` OR `water_deficit_7d >= 15 mm` `[chưa xác minh]`) & mặn `< 1,0‰` → tưới rãnh nhẹ (`khan` nếu `< 0.25` hoặc `>= 25 mm` ở `ra_hoa`/`tao_qua`) |
| 26 | `R-DX-03` | Đậu xanh — sốc nhiệt | `ra_hoa` & `heat_days_35c >= 3d` (`chuan_bi` từ `1–2d`) với `T2M_MAX >= 35–38 °C` `[chưa xác minh]` → cảnh báo rụng hoa, tưới thấm rãnh sáng sớm/chiều mát |
| 27 | `R-BP-01` | Bắp — mặn / úng / nóng | `truoc_vu` mặn `> 2,0‰` (không ao riêng): **CẤM gieo** (`1,5–2,0‰` cấm mở cống); `neighbor > 70%`: khóa/hoãn gieo; `tro_co` + `heat_days_35c >= 3d` (`chuan_bi` `1–2d`): tưới rãnh chiều mát nếu `< 1,0‰` |
| 28 | `R-BP-02` | Bắp — tưới ẩm & ngưng tưới | Nhánh A (`cay_con`/`tro_co`/`chin < 75 NSG`, `water_deficit_7d >= 20–25 mm` hoặc `upland_water_stress < 0.50`, mặn `< 1,5‰`): tưới rãnh; Nhánh B (`10–15d` cuối `chin` bắp hạt): **ngưng tưới hoàn toàn** |
| 29 | `R-CL-01` | Cổng `lua -> dau_xanh` / `bap` | Tại mốc `21d`: `flood_frequency >= 0.5` OR `neighbor > 70%` → **KHÓA (`locks`)**; `neighbor 30–70%` → **MỞ + `cautions` + `lower_confidence`**; `neighbor < 30%` & `flood < 0.5` → **MỞ BÌNH THƯỜNG** |
| 30 | `R-CL-02` | Nghỉ tối thiểu & Đạo ôn sau đậu | Sau ĐX `lua->lua < 14d` (`QĐ 4043`; cách ly `2–3 tuần` theo Vĩnh Long); `lua->dau_xanh/bap < 7d` ép ráo `7–10d`; `dau_xanh->lua` gợi ý **giảm 20–30% Urê đợt 1** `[chưa xác minh]` ngừa đạo ôn |
| 31 | `R-CL-03` | Mây ECOSTRESS & Xung đột mặn–hạn | Mây/quá `MAX_AGE_DAYS = 16d` → hạ `confidence`, lùi về `water_deficit_7d` + `soil_moisture_anomaly`; mặn gặp hạn → **LUẬT MẶN THẮNG** (`Priority = 1`) |

---

## 3. Toàn bộ 33 đầu việc chi tiết theo lịch giai đoạn (bao gồm việc ngoài bảng 31 rule)

### 3.1. Lúa — 22 việc across 7 giai đoạn (`bao-cao-quy-trinh-va-chi-so-lua-dbscl.md`, Phần 1)
1. **Việc 1.1 (`truoc_vu`):** Sau Đông Xuân giữ khô tối thiểu `14d` (`QĐ 4043`; cách ly `2–3 tuần` theo Sở NN&MT Vĩnh Long), dọn lúa chét, phơi ải (phù sa) hoặc giữ ẩm (đất phèn — không phơi nứt sâu).
2. **Việc 1.2 (`truoc_vu`):** Thu cuốn rơm hoặc phun *Trichoderma* tháo ráo 5–7 ngày; cận sạ gom rơm lên bờ (cấm đốt, cấm vùi ngập).
3. **Việc 1.3 (`truoc_vu`):** San phẳng mặt ruộng `<= 5 cm`; ngâm xả rửa mặn (1–2d) / rửa phèn (2–3d) + bón vôi theo `pH_KCl` (`< 4,0`: 400–500; `4,0–5,0`: 200–300 kg CaO/ha; `> 5,0`: không bón; `QĐ 4043`) + Lân lót khi ngoài kênh `< 1,0‰`.
4. **Việc 1.4 (`truoc_vu` — *bổ sung ngoài 23 rule*):** Chọn giống xác nhận (`OM5451`, `OM18`, `Đài Thơm 8`, `ST24/25`), canh dự báo 3–5d êm trời mới ngâm `24–48 giờ` (thay nước sau `12 giờ`), ủ `12–24 giờ` tới mầm `0,5–1,0 mm` (`ST145` II.2d) trong nước `< 1,0‰`; né mặn/né rầy.
5. **Việc 2.1 (`nay_mam` — *bổ sung ngoài 23 rule*):** Tháo ráo mặt ruộng 6–12h trước sạ, đánh rãnh xương cá, gieo sạ giảm giống `70–100 kg/ha` (hoãn nếu mưa giông/gió mạnh).
6. **Việc 2.2 (`nay_mam`):** Giữ ẩm 1–6 NSG (rút úng nếu ngập lút `> 24–48h` `[chưa xác minh]`); nhử nước ngọt 2–3 cm ở 7–10 NSG (khóa cống nếu `>= 1,5‰`).
7. **Việc 2.3 (`nay_mam` — *bổ sung ngoài 23 rule*):** Lắp lưới chắn bọng, cắm cọc bắt ốc bươu vàng thủ công, nhử nước ém cỏ 7–10 NSG; liên hệ BVTV theo "4 đúng" nếu vượt ngưỡng.
8. **Việc 2.4 (`nay_mam` — *bổ sung ngoài 23 rule*):** Bón thúc đợt 1 (Lân+Đạm cân đối) lúc 7–10 NSG khi thấy rễ trắng + dặm tỉa lúc 10–15 NSG; ngưng Urê nếu rễ đen/xì phèn.
9. **Việc 3.1 (`de_nhanh`):** Bón thúc đợt 2 lúc 18–22 NSG (90–100d) hoặc 22–25 NSG (ST) theo bảng LCC; cắt Urê nếu lá xanh đen/chớm đạo ôn.
10. **Việc 3.2 (`de_nhanh`):** Rút nước AWD 25–39 NSG (`>= 3d` khô tới ống `−10..−15 cm`); hủy AWD bơm trữ 3–5 cm nếu sắp mặn `>= 2,0‰` trong 7–14d.
11. **Việc 3.3 (`de_nhanh`):** Giám sát đạo ôn, rầy nâu; giữ nguyên tắc **không phun thuốc trừ sâu ăn lá `< 40 NSG`**.
12. **Việc 4.1 (`lam_dong`):** Bón đón đòng theo `TGST − 50` kết hợp xé thân thấy tim đèn `1–3 mm` & lá vàng chanh; bỏ Urê nếu dư đạm/có bệnh/mặn.
13. **Việc 4.2 (`lam_dong`):** Giữ nước ngọt liên tục 3–5 cm nuôi đòng (cấm AWD 10d trước trổ); khóa chặt cống nếu ngoài kênh `>= 1,5–2,0‰`.
14. **Việc 4.3 (`lam_dong`):** Ngưng đạm & phân bón lá sau giông gió/ẩm nóng; gọi BVTV chẩn đoán phân biệt khô vằn, bạc lá, đạo ôn lá đòng.
15. **Việc 5.1 (`tro_bong`):** Giữ nước ngọt tối đa `5 cm` (`QĐ 4043` 1.4b, `ST145`) chống nóng `>= 35 °C` (`RH2M >= 85%` làm tăng nguy cơ lép, Weerakoon 2008) hoặc rét `< 18–20 °C`; **cấm phun/lội ruộng 8:00–12:00**; thoát ngập cao nếu mưa bão.
16. **Việc 5.2 (`tro_bong`):** Bảo vệ cổ bông/hạt non khi `RH2M > 90%`/từng có đạo ôn hoặc rầy cám tuổi nhỏ (báo BVTV, thao tác **sau 15:00**).
17. **Việc 6.1 (`chin`):** Duy trì ẩm pha ngậm sữa; rút cạn hoàn toàn `7–15 ngày` trước cắt ở pha chắc xanh–đỏ đuôi (khơi rãnh nếu mưa bão đọng nước).
18. **Việc 6.2 (`chin`):** Giám sát rầy cuối vụ; **cấm tuyệt đối phun thuốc `< 10–14d` trước gặt** (cắt chạy sớm nếu rầy/đổ ngã nặng ở `< 10d` và chín `>= 80–85%`).
19. **Việc 6.3 (`chin`):** Chốt ngày thu hoạch vàng ở **85–90% hạt chín** (`QĐ 4043` 2a; `80–85%` chạy bão theo `IRRI RKB Harvesting`) kèm đặt máy gặt & lò sấy.
20. **Việc 7.1 (`sau_gat`):** Cuốn gom rơm khỏi ruộng hoặc ủ *Trichoderma* trên nền đất ráo (cấm đốt đồng).
21. **Việc 7.2 (`sau_gat` — *bổ sung ngoài 23 rule*):** Sấy cơ giới trong 24h (`QĐ 4043` 2b) về ẩm độ `<= 14%` khi mưa ẩm, hoặc phơi nắng nhẹ đảo đều mỗi 2–3h (bỏ qua nếu cân tươi tại bờ trong ngày).
22. **Việc 7.3 (`sau_gat`):** Quyết định sau ĐX giữ khô `>= 14 ngày` (`QĐ 4043`), cách ly giữa 2 vụ `2–3 tuần` theo Sở NN&MT Vĩnh Long (`60d/năm`), chuyển 1 vụ Đậu xanh/Bắp nếu cao ráo, hoặc giữ lúa/xả lũ nếu hay ngập (`flood_frequency >= 0.5`).

*(Tổng cộng: **22 việc Lúa** gồm `1.1–1.4`, `2.1–2.4`, `3.1–3.3`, `4.1–4.3`, `5.1–5.2`, `6.1–6.3`, `7.1–7.3`; cộng **6 việc Đậu xanh** + **5 việc Bắp** = **33 việc** theo lịch giai đoạn).*

### 3.2. Cây luân canh — 6 việc Đậu xanh (`A1.1–A1.6`) & 5 việc Bắp (`B1.1–B1.5`)
- **Đậu xanh (`bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md`, `A1.1–A1.6`):**
  1. `A1.1` (`truoc_vu`): Lên liếp cao + đào rãnh thoát nước quanh bờ khi `neighbor 30–70%`; lên luống nhẹ khi `< 30%`; hoãn nếu đất nhão hoặc kênh `>= 1,0–1,5‰` không ao ngọt.
  2. `A1.2` (`nay_mam_cay_con`): Tưới phun nhẹ giữ ẩm; thăm đọt non & cổ rễ lúc 7–15 NSG (bọ trĩ/lở cổ rễ); khơi thoát rãnh khi mưa lớn.
  3. `A1.3` (`ra_hoa`): Tưới thấm rãnh sáng sớm/chiều mát (tránh giữa trưa); hãm đạm tăng Kali nếu tán rậm; đóng cống nếu kênh `>= 1,0‰`.
  4. `A1.4` (`tao_qua`): Giữ ẩm đều + bổ sung Kali 35–55 NSG; thăm sâu đục quả/rệp sáp/phấn trắng báo BVTV.
  5. `A1.5` (`chin`): Ngưng tưới 7–10d trước hái khi 70–80% trái đen/nâu; hoặc hái cuốn chiếu chạy mưa khi trái khô `>= 60–70%`.
  6. `A1.6` (`sau_gat`): Vùi trả thân lá đậu + ủ 7–14d rồi quay lại lúa (giảm đạm lót); hoặc chuyển sang Bắp nếu đất ráo.
- **Bắp (`bao-cao-cay-luan-canh-dau-xanh-bap-dbscl.md`, `B1.1–B1.5`):**
  1. `B1.1` (`truoc_vu`): Dọn rơm, cày tơi, lên luống cao 20–30 cm `[chưa xác minh]` + rãnh sâu tiêu úng khi `neighbor 30–70%`/Đầu mùa mưa; hoãn nếu nhão/mặn `> 2,0‰` không ao ngọt; cấm nếu `flood_freq >= 0.5` hoặc `neighbor > 70%`.
  2. `B1.2` (`cay_con`): Tưới rãnh, tỉa dặm 10–15 NSG, bón thúc xới vun gốc; thăm nõn sáng sớm bắt sâu keo mùa thu; khơi thoát ngập rãnh.
  3. `B1.3` (`tro_co`): Tưới rãnh đủ ẩm hạ nhiệt trước/trong trổ cờ–phun râu (không tưới ngập mặt luống, đóng cống nếu kênh `> 1,5–2,0‰`); bón thúc đón cờ 40–45 NSG.
  4. `B1.4` (`chin`): Giữ ẩm vào sữa–chín sáp (55–70 NSG); siết nước 7–10d trước thu & cắt chạy mưa khi hạt có chấm đen.
  5. `B1.5` (`sau_gat`): Thu thân lá làm thức ăn gia súc/ủ phân hữu cơ (không đốt đồng); hoặc chuyển sang Đậu xanh (`min_fallow_days = 7`).

---

## 4. Ranh giới hành động: Phần của Dev1 vs. `knowledge/` & `app/`

Căn cứ biên bản bàn giao phần dữ liệu của Dev1:

| Nhóm công việc | Thư mục / Thành phần | Vai trò tạo gợi ý hành động |
|---|---|---|
| **Dev1 (`Data` + `Demo` + phần `pipeline/indices/`)** | `pipeline/ingest/`, `pipeline/demo/`, `pipeline/indices/` (`weather.py`, `stage.py`, `climate.py`, `ecostress.py`, `water.py`, `neighbors.py`, `soil_log.py`) | Không soạn nội dung khuyến cáo nông học; tạo **chỉ số kích hoạt và bằng chứng tự kiểm** (`gdd`, `water_deficit`, `rain_sum`, `heat_days`, `stage_by_heat`, `progress_lag_days`, `rain_onset`, `rain_onset_lag_days`, `soil_moisture_anomaly`, `upland_water_stress`, `field_water`, `water_events`, `flood_frequency`, `measure_scope`, `surrounding_flooded_pct`, `season_events`, `consecutive_rice_seasons`, `fallow_days_per_year`, `cash_crop_seasons_5y`, `soil_rest_status`) + gói demo 365 ngày & bản web dự phòng |
| **Nông học (`knowledge/`)** | `knowledge/{crops,diseases,glossary,local-sources}/` | Chốt số liệu có nguồn (thay các ô `[chưa xác minh]`), bảng chuyển đổi, kho việc/phương án/dấu hiệu kiểm, kho bệnh lúa & nguồn SIWRR/BVTV |
| **App (`Dev3` + `Dev4`)** | `app/lib/`, `ai/`, `web-fallback/` | Nạp `catalog.json` & file chỉ số hằng ngày; chạy `UpdateEngine`, `checkChoice`, 5 loại `NotifKind`, 3 cách làm Gemini/fallback, widget và thanh tua |
