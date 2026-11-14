# Nhận diện nhóm cây từ vệ tinh: cách phối chỉ số và nguồn

Ghi chú nghiên cứu cho tính năng nhận diện nhóm cây (tài liệu ý tưởng mục 3.4). Code: `pipeline/indices/crop_type.py`. Ngưỡng: `pipeline/config/rules.sample.json`, mục `crop_type`.

## 1. Các nghiên cứu nói gì

| Kết quả | Nguồn |
|---|---|
| Ở ĐBSCL, chuỗi radar Sentinel-1 kênh VH theo thời gian, cộng cây quyết định theo chu kỳ sinh trưởng, nhận ra ruộng lúa với độ đúng 87,2% (kappa 0,71). Diện tích lúa tính ra khớp số thống kê cấp tỉnh (R² = 0,98). | Nguyen và cộng sự (2016), *Mapping rice extent and cropping scheme in the Mekong Delta using Sentinel-1A data*, Remote Sensing Letters 7, trang 1209. https://ui.adsabs.harvard.edu/abs/2016RSL.....7.1209N/abstract |
| Dùng các chỉ số chu kỳ sinh trưởng từ tỉ số VH/VV của Sentinel-1 nhận ra lúa với độ đúng 86,2% (kappa 0,72). | *Rice crop mapping using Sentinel-1A phenological metrics*, ISPRS Archives XLI-B8 (2016): 863. https://isprs-archives.copernicus.org/articles/XLI-B8/863/2016/isprs-archives-XLI-B8-863-2016.pdf |
| Ruộng lúa lúc gieo cấy là nước lẫn mạ, nên chỉ số nước LSWI vượt chỉ số xanh. Luật ngập: LSWI + 0,05 ≥ EVI hoặc NDVI. Coi là lúa khi sau lần ngập đó, EVI đạt nửa đỉnh trong 5 kỳ 8 ngày (khoảng 40 ngày). | Xiao, X. và cộng sự (2005), *Mapping paddy rice agriculture in southern China using multi-temporal MODIS images*, Remote Sensing of Environment 95(4): 480–492, doi:10.1016/j.rse.2004.12.009. https://scholars.unh.edu/earthsci_facpub/315 |
| Điểm yếu của luật ngập: mùa mưa có ngập tạm thời làm ruộng không phải lúa cũng "giống lúa"; lúa nhờ mưa không ngập rõ lúc gieo. Các bản sau phối thêm radar VH để tìm dấu hiệu ngập. | *Improved phenology-based rice mapping algorithm by integrating optical and radar data*, Remote Sensing of Environment (2024). https://www.sciencedirect.com/science/article/abs/pii/S0034425724004863 ; *Mapping rice paddy and cropping intensity by integrating phenology, machine learning, and multi-source satellite images in East and Southeast Asia* (2026), doi:10.1080/17538947.2026.2616932 |
| Với nhiều loại cây trên ruộng nhỏ, phối radar Sentinel-1 với ảnh quang học Sentinel-2 cho kết quả tốt hơn dùng riêng từng loại. Các nghiên cứu dùng Random Forest đạt khoảng 82–83%; cặp chỉ số quan trọng nhất hay là NDVI, NDRE và VV, VH. | *Integration of Sentinel optical and radar data for mapping smallholder coffee production systems in Vietnam*, Remote Sensing of Environment (2021). https://www.sciencedirect.com/science/article/abs/pii/S0034425721004296 ; *Using Sentinel-1, Sentinel-2, and Planet Imagery to Map Crop Type of Smallholder Farms* (2021). https://www.researchgate.net/publication/351505089 ; *Integration of Time Series Sentinel-1 and Sentinel-2 Imagery for Crop Type Mapping over Oasis Agricultural Areas* (2020). https://www.researchgate.net/publication/338371304 |
| Có sẵn bản đồ lúa 30 m cho Nam và Đông Nam Á, 1995–2024, kèm số vụ mỗi năm. Dùng để chấm điểm phần nhận diện lúa. | *Mapping paddy rice distribution and cropping intensity in South and Southeast Asia (1995–2024) at 30 m resolution*, Earth System Science Data 18: 5583 (2026). https://essd.copernicus.org/articles/18/5583/2026/ |

Kết quả của các bài trên là độ đúng trên vùng và năm của bài đó, không phải độ đúng của app. App phải tự chấm điểm (mục 4).

## 2. Dữ liệu NASA dùng được

| Dữ liệu | Có gì | Nguồn |
|---|---|---|
| HLS VI v2.0 (`HLSS30_VI`, `HLSL30_VI`), 30 m | 9 lớp: NDVI, EVI, SAVI, MSAVI, NDMI (chính là LSWI), NDWI, NBR, NBR2, TVI. HLSS30_VI có từ 12/2015, HLSL30_VI từ 4/2013. | LP DAAC, doi:10.5067/HLS/HLSS30_VI.002. https://data.nasa.gov/dataset/hls-sentinel-2-multi-spectral-instrument-vegetation-indices-daily-global-30-m-v2-0-90ed0 ; https://www.earthdata.nasa.gov/data/catalog/lpcloud-hlsl30-vi-2.0 |
| OPERA L2 RTC-S1 V1, 30 m | Mỗi kênh phân cực (thường VV và VH) là một GeoTIFF riêng; lưu ở ASF DAAC. | ASF, *OPERA RTC for Sentinel-1 Product Guide*. https://hyp3-docs.asf.alaska.edu/guides/opera_rtc_product_guide/ |

Dự án đã đọc NDVI, NDMI, NDWI của HLS và VH của OPERA, thêm lớp EVI của HLS VI và kênh VV của OPERA (`pipeline/ingest/appeears.py`, `pipeline/ingest/opera_rtc.py`). MNDWI (cần dải Green và SWIR) chưa cần: NDWI (McFeeters, 1996) có sẵn trong HLS VI cũng chỉ ra mặt nước khi lớn hơn 0.

## 3. Cách phối: hai tầng

**Tầng 1: luật theo chu kỳ sinh trưởng.** Không cần mẫu huấn luyện.

| Nhóm | Luật | Độ tin cậy |
|---|---|---|
| Lúa nước | Ngập đầu vụ (LSWI + 0,05 ≥ EVI, hay NDVI khi chưa có EVI; hoặc radar VH ≤ −20 dB). Sau lần ngập cuối, cây xanh lên trong 40 ngày. Vụ dài 80–125 ngày, hoặc vụ đang chạy. | Cao khi ảnh quang học và radar cùng thấy ngập; vừa khi một nguồn |
| Lúa, mây che quãng giữa | Giữa lần cuối thấy ngập và lần đầu thấy xanh không có ảnh trời quang nào: không biết xanh lên lúc nào, không loại | Tối đa vừa |
| Lúa, vụ dài bất thường | Đủ dấu hiệu lúa nhưng cả khoảng độ dài vụ dài hơn 125 ngày (thường là hai vụ liền nhau bị mây che) | Thấp |
| Ngập mà không xanh lên kịp | Có thể là ngập tạm mùa mưa | Chưa rõ, thấp |
| Vụ ngắn bất thường | Ngập rồi xanh nhưng cả khoảng độ dài vụ ngắn hơn 80 ngày (mây che làm tách nhầm vụ) | Chưa rõ, thấp |
| Cây màu | Radar có chụp đầu vụ mà không thấy ngập; vụ 45–130 ngày | Vừa |
| Mía | Không ngập, vụ từ 270 ngày | Vừa |
| Cây mới lên dưới 3 tuần | Chưa xếp nhóm | Chưa rõ, thấp |
| Mặt nước | Cả năm: NDWI > 0 hoặc VV ≤ −18 dB ở ≥ 70% số lượt chụp, NDVI cao nhất < 0,3 | Vừa |
| Cây lâu năm | Cả năm: NDVI thấp (phân vị 10) ≥ 0,5, biên độ < 0,25 | Vừa |
| Đất trống, đất ở | Cả năm: NDVI cao (phân vị 90) < 0,3; VV trung vị ≥ −6 dB thì ghi có dấu hiệu nhà cửa | Vừa |

Nhóm theo cả năm chỉ dùng khi trong năm không tách được vụ nào.

**Độ dài vụ là một khoảng.** Ngày gieo nằm đâu đó giữa lúc ruộng trống và lần cuối thấy ngập, nên độ dài vụ ngắn nhất tính từ lần cuối thấy ngập, dài nhất từ lúc ruộng trống. Chỉ coi là dài hay ngắn bất thường khi cả khoảng nằm ngoài 80–125 ngày.

**Chạy thử trên chuỗi thật.** Thửa Trà Cú, HLS có EVI và radar OPERA 11/2021–11/2026 (lấy theo từng thửa, `pipeline/ingest/field_sat.py`), độ cao NASADEM. Luật gốc chỉ xếp được 7 trên 14 vụ là lúa: mùa mưa mây che nên thấy xanh muộn (vụ hiện tại: ngập 19/7, ảnh trời quang tiếp theo 3/9, 46 ngày), và độ dài vụ đo từ lúc ruộng trống. Sau hai chỉnh ở trên (không đổi ngưỡng): 12 trên 14 vụ là lúa (6 cao, 6 vừa hoặc thấp), 2 vụ ngắn bất thường 54 và 77 ngày ghi chưa rõ. Vụ hiện tại: lúa, tin cậy vừa. Trong 500 m quanh thửa: 491 ruộng nhận ra đều là lúa, 298 ruộng chưa rõ vì đầu vụ ít ảnh; ruộng chưa rõ không tính vào `peer_same_crop_pct`. Chưa phải chấm điểm (mục 5): chỉ khớp với hiểu biết vùng này làm 3 vụ lúa.

**Độ cao tương đối (bằng chứng phụ).** Độ cao thửa trừ trung vị độ cao các ô trong 500 m, từ NASADEM_HGT v001 (NASA LP DAAC, doi:10.5067/MEASURES/NASADEM/NASADEM_HGT.001; SRTM xử lý lại, ô khoảng 30 m, độ cao theo mét số nguyên; https://www.earthdata.nasa.gov/data/catalog/lpcloud-nasadem-hgt-001). Đây là mục SRTM trong tab Resources của đề. Không đổi nhóm cây, chỉ chỉnh độ tin cậy (`indices/crop_type.apply_elevation`):

| Nhóm | Cao hơn xung quanh ≥ 1 m | Trũng hơn ≥ 1 m |
|---|---|---|
| Cây màu, cây lâu năm, mía | Hợp: "thấp" lên "vừa" | Trái: hạ một bậc |
| Lúa, mặt nước | Trái: hạ một bậc | Hợp: "thấp" lên "vừa" |

Không nâng quá "vừa" vì SRTM đo năm 2000, sai số theo chiều cao cỡ mét, ĐBSCL sụt lún từ đó. Không dùng để đo mức nước trên ruộng (nước ruộng vài phân, nhỏ hơn sai số rất nhiều), không hiện số mét cho nông hộ. Ngưỡng 1 m **[chưa xác minh]**. Mọi ngưỡng **[chưa xác minh cho ĐBSCL]**, trừ ngưỡng VH đã đo trên chuỗi radar của thửa Trà Cú (mục `seasons` của `rules.sample.json`).

**Tầng 2: Random Forest (lộ trình sau thi; tài liệu ý tưởng mục 15.2, D6).** Không làm trước hackathon: vướng ở nhãn (ESSD chỉ cho lúa hay không lúa; cây màu, vườn, ao cần Nông học đánh dấu vài trăm điểm, khoảng 1–2 ngày), tổng khoảng 2–3 ngày; lấy kết quả tầng 1 làm nhãn thì máy chỉ học lại luật, không có số độ đúng. Thửa demo trồng lúa, tầng 1 nhận lúa tốt và giải thích được bằng lời thường (luật cứng 9). Cho phần tầng 1 ghi "chưa rõ", và để tách cây màu thân thấp (đậu) với thân cao (bắp).
- Đặc trưng mỗi vụ: NDVI, EVI, NDRE (dải red-edge, chỉ có ở HLS S30), tỉ số SWIR1/Red; VH, VV, VH − VV. Mỗi chỉ số lấy lớn nhất, nhỏ nhất, trung bình, độ dốc lên xanh. Thêm độ dài vụ, ngày đạt đỉnh, có ngập đầu vụ không.
- Nhãn: bản đồ lúa ESSD (mục 1), ESA WorldCereal **[chưa xác minh vùng phủ ĐBSCL]**, vài chục điểm Nông học xác nhận.
- Xác suất dưới khoảng 0,6 **[chưa xác minh]** thì ghi "chưa rõ" để app hỏi nông hộ.

**Xử lý chuỗi trước khi tính (chưa làm):** gộp theo 10 ngày lấy trung vị, làm mượt (Savitzky–Golay hoặc HANTS), dùng MODIS lấp chỗ mây (đã có ở `soil_log.fill_gaps`).

## 4. So với ruộng xung quanh cùng cây (gắn vào bản chạy hằng ngày)

`pipeline/indices/peers.py`: xếp nhóm cây cho từng điểm ảnh trong vòng 500 m quanh thửa bằng tầng 1, rồi:
- `peer_same_crop_pct`: phần trăm ruộng có vụ gần đây, đã nhận ra nhóm cây, cùng nhóm cây với ruộng mình. Số ruộng chưa rõ nêu trong lý do. Ruộng xung quanh chỉ xếp bằng NDVI và LSWI của HLS S30 (chưa có radar từng điểm ảnh, vì lưới radar lệch lưới HLS), nên nhiều ruộng chưa rõ hơn thửa chính.
- `peer_ndvi_gap`: độ xanh ruộng mình trừ trung vị của các ruộng cùng nhóm cây và **cùng đợt gieo** (ngày bắt đầu vụ lệch không quá 15 ngày), trên ảnh trời quang gần nhất trong 20 ngày. Cần ít nhất 10 ruộng như vậy.

Cả vùng cùng kém (do thời tiết) thì chênh gần 0; ruộng mình kém riêng thì chênh âm. Từ −0,1 trở xuống **[chưa xác minh]**, cảnh báo bệnh đang ở giai đoạn dễ nhiễm được tăng độ tin cậy một bậc (`indices/disease.py`, tài liệu ý tưởng mục 9.4). App dùng `crop_group` ở bước cài đặt: lúa thì hỏi xác nhận lúa; cây màu thì chuyển thẳng sang chọn đậu hay bắp; ao, vườn, mía, đất trống thì hỏi lại ruộng đã chọn đúng chưa (`app/lib/domain/crop_guess.dart`).

**Kiểm lại cây đã chọn.** Sau mốc quyết định, app biết cây nông hộ chọn và ngày gieo dự kiến (`app/lib/domain/plan_check.dart`). Từ 15 ngày trước ngày gieo tới hôm nay: chọn lúa thì cần thấy mốc "ruộng ngập"; chọn cây màu thì cần không ngập mà cây lên (hay `crop_group` là cây màu). Dấu hiệu trái lại thì ghi "khác với đã chọn"; quá ngày gieo 30 ngày mà chưa thấy gì thì ghi "chưa thấy ruộng được gieo". Hai số ngày ở kho tri thức (`decision.check_early_days`, `check_late_days`) **[chưa xác minh]**.

## 5. Chấm điểm (chưa làm)

1. Chạy tầng 1 cho mọi điểm ảnh trong khung quanh thửa Trà Cú, các năm 2016–2020.
2. So phần "lúa" với bản đồ ESSD cùng năm: tỉ lệ đúng, số vụ mỗi năm.
3. Chọn ngẫu nhiên vài trăm điểm, Nông học xem ảnh vệ tinh rõ (Google Earth) để xác nhận cây màu, vườn, ao.
4. Ghi tỉ lệ đúng vào bài nộp. Không có số chấm điểm thì bài nộp chỉ được nói "theo luật của Xiao 2005 và Nguyen 2016", không nói độ đúng.
