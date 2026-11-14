# Dữ liệu NASA cho đề Field Shift

Danh mục và phân tích dữ liệu NASA cho đề Field Shift: Adapting Farms with NASA Data. Ba hướng đi cho ĐBSCL và Tây Nguyên nằm ở [field-shift-ba-huong-di.md](field-shift-ba-huong-di.md).

> **⚠️ Lưu ý quan trọng trước khi dùng báo cáo này**
> Tại thời điểm nghiên cứu (6/11/2026), **tab "Resources" của cả 14 trang đề chưa mở**. Mỗi tab chỉ ghi "Resources will be available on Friday, November 13." ([ví dụ trang Field Shift](https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/?tab=resources)). Vì vậy, **mọi bộ dữ liệu dưới đây do nhóm nghiên cứu tự chọn**, dựa trên phần mô tả đề (một số đề có nêu tên dữ liệu) và trên kiểm tra trực tiếp các API/catalog của NASA (chủ yếu CMR) trong ngày 5–6/11/2026. **Vào thứ Sáu giai đoạn khởi động, một ngày trước hackathon 14–15/11, đội phải mở lại tab Resources của đề đã chọn** và đối chiếu với danh sách này: thêm những bộ BTC đưa ra, giữ những bộ ở đây mà BTC không nhắc tới nếu vẫn hữu ích. Ngoài ra, **hãy đăng ký Earthdata Login (miễn phí) ngay từ bây giờ**, vì phần lớn dữ liệu Trái Đất ở đây cần tài khoản này.

**Thang điểm "mức độ áp dụng".** Mỗi bộ dữ liệu được chấm 1–5 theo ba tiêu chí, tổng tối đa 15:

| Tiêu chí | 5 điểm | 3 điểm | 1 điểm |
|---|---|---|---|
| **(a) Độ khớp với đề** | Đề nêu đích danh, hoặc dữ liệu trả lời trực tiếp yêu cầu cốt lõi | Hữu ích nhưng chỉ gián tiếp, hoặc chỉ là lớp phụ | Gần như không liên quan |
| **(b) Dễ truy cập & xử lý trong 48 giờ** | API/CSV/JSON, không cần đăng nhập, có dữ liệu trong vài phút | Cần Earthdata Login; file HDF/NetCDF vài trăm MB; hoặc bảng PDF phải chép tay | Phải xin phép (có khi mất nhiều tháng), hoặc cần pipeline xử lý nặng |
| **(c) Độ phân giải/độ phủ không gian–thời gian** | Đủ chi tiết và đủ dài cho câu hỏi của đề | Dùng được nhưng thô, ngắn hoặc chỉ một điểm | Quá thô hoặc quá ngắn |

Riêng **Field Shift**, tiêu chí (c) được hiểu là **mức phù hợp với nông hộ nhỏ ở Việt Nam**: ruộng nhỏ, mây mùa mưa, nhiều mặt nước ở ĐBSCL. Điểm số là đánh giá của người nghiên cứu, dựa trên thông số đã kiểm chứng. Nên chấm lại sau theo thiết kế.

**Quy ước.** "Đăng nhập" nghĩa là Earthdata Login miễn phí, trừ khi ghi khác. **[chưa xác minh]** nghĩa là thông tin lấy từ kiến thức nền, chưa được kiểm tra trên trang nguồn trong phiên nghiên cứu. **(bổ trợ)** đánh dấu dữ liệu không phải của NASA, hoặc sản phẩm NASA làm từ dữ liệu vệ tinh của cơ quan khác. Tên bộ dữ liệu, tên biến, tên API và URL được giữ nguyên như trong nguồn.

---

## 1. Field Shift: NASA POWER là xương sống, nhưng ruộng Việt Nam nhỏ hơn hầu hết pixel vệ tinh

**Trang đề:** https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/ (mức Advanced, Intermediate). Slug `field-shift-adapting-farms-with-nasa-data` trả về 404.

**Tóm tắt đề.** Đội xây công cụ giúp nông dân thích ứng bằng cách so sánh **ít nhất ba chiến lược luân canh** (một trong số đó là luân canh hiện tại). Với mỗi chiến lược, công cụ nêu bằng chứng, lợi ích, khoảng trống thông tin và rủi ro; chỉ ra thời điểm ruộng bỏ trống; giải thích các khái niệm như bốc thoát hơi, dị thường ẩm đất, NDVI, nguy cơ sương giá; thể hiện độ bất định và chỗ cần chuyên gia địa phương kiểm chứng. Đề gợi ý hợp nhất (harmonize) dữ liệu về một lưới chung. Các biến cần phân tích: nhiệt độ, sốc nhiệt, mưa, ẩm đất, bốc hơi, sương giá, mưa cực đoan, stress thực vật và xu hướng nước dài hạn. Phần mô tả đã nêu tên **SMAP, ECOSTRESS, GPM, Landsat, MODIS, NASA POWER, GRACE/GRACE-FO, SRTM** cùng các sản phẩm độ cao khác, và **GEDI** ([trang đề](https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/)). Ảnh minh họa trên trang là một nông dân trồng cỏ alfalfa ở Nevada, tức đề được viết với bối cảnh miền Tây nước Mỹ. Vì thế BTC có thể đưa OpenET vào Resources, nhưng OpenET chỉ phủ Mỹ (và Brazil), không có Việt Nam ([DRI](https://www.dri.edu/tag/nasa)).

| Bộ dữ liệu | Mã | Thời gian khảo sát | Độ phân giải | Định dạng | Đăng nhập? | a | b | c (VN) | Tổng |
|---|---|---|---|---|---|---|---|---|---|
| NASA POWER, cộng đồng AG, ngày | REST API `power.larc.nasa.gov/api/temporal/daily` | 1981-01-01 → gần thời gian thực (trễ vài ngày); ngày | khí tượng ½° × ⅝°; bức xạ 1° | JSON/CSV/NetCDF/ASCII/ICASA | **Không** | 5 | 5 | 3 | **13** |
| GPM IMERG ngày | `GPM_3IMERGDL` / `GPM_3IMERGDF` V07 | 1998-01-01 → nay (Late); Final dừng 2025-09-30; ngày | 0,1° (~11 km) | netCDF4, 25–31 MB/ngày | Có | 4 | 4 | 4 | **12** |
| SMAP L4 ẩm đất (+ L3 Enhanced) | `SPL4SMGP` V008; `SPL3SMP_E` V006 | 2015-03-31 → nay (trễ ~3–4 ngày); 3 giờ/ngày | 9 km EASE-Grid 2.0 | HDF5; 145 MB/3 giờ, 634 MB/ngày | Có | 5 | 3 | 3 | **11** |
| MODIS / VIIRS chỉ số thực vật | `MOD13Q1` V061; `VNP13A1` V002 | 2000-02-18 / 2012-01-17 → nay; 16 ngày | 250 m / 500 m | HDF-EOS2 / HDF5 | Có | 4 | 4 | 3 | **11** |
| HLS (Landsat + Sentinel-2) | `HLSL30`, `HLSS30` v2.0 | 2013-04-11 / 2015-11-28 → nay; ~2–3 ngày **[chưa xác minh]** | 30 m | COG trên ô MGRS | Có | 5 | 2 | 4 | **11** |
| MODIS bốc thoát hơi | `MOD16A2GF` V061 | 2000-01-01 → 2025-12 (trễ ~1 năm); 8 ngày | 500 m | HDF-EOS2, ~3 MB/ô | Có | 4 | 4 | 3 | **11** |
| FLDAS Noah toàn cầu tháng | `FLDAS_NOAH01_C_GL_M` V001 | 1982-01 → nay (09/2026); tháng | 0,1° | NetCDF, ~124 MB | Có | 4 | 4 | 3 | **11** |
| SRTM / NASADEM | `SRTMGL1` V003; `NASADEM_HGT` V001 | tĩnh (thu 2/2000) | 30 m | HGT/ZIP | Có | 3 | 5 | 3 | **11** |
| ECOSTRESS ET & ESI | `ECO_L3T_JET`, `ECO_L4T_ESI` V003 (và V002) | 2018-07 → nay; không đều (quỹ đạo ISS) | 70 m | COG trên ô MGRS | Có | 4 | 3 | 2 | **9** |
| GRACE/GRACE-FO; GRACE-DA | mascon RL06.3 v04; `GRACEDADM_CLSM025GL_7D` V3.0 | 2002-04 / 2003-02 → 2026-08; tháng/tuần | ~300 km thực (lưới 0,5°/0,25°) | NetCDF | Có | 3 | 4 | 2 | **9** |
| *Lớp phụ NASA:* GLDAS, `MCD12Q1`, OPERA `DSWx-HLS`, `MOD11A2`, GEDI, NISAR | xem chi tiết | — | — | — | Có | — | — | — | không chấm |
| *(bổ trợ)* SoilGrids, HWSD v2.0, ESA WorldCover, Sentinel-1, CHIRPS, ESA CCI SM, FAO ECOCROP/GAEZ | xem chi tiết | — | — | — | Tùy | — | — | — | không chấm |

Phần lớn thông số ở bảng này được kiểm tra trực tiếp trên CMR ngày 5–6/11/2026 ([NSIDC SPL4SMGP](https://nsidc.org/data/spl4smgp/versions/8); [NSIDC SPL3SMP_E](https://nsidc.org/data/spl3smp_e/versions/6); [POWER Methodology](https://power.larc.nasa.gov/docs/methodology/)).

#### NASA POWER (Prediction Of Worldwide Energy Resources), cộng đồng Agroclimatology
Nguồn dữ liệu gốc: khí tượng lấy từ MERRA-2 (từ 1981), nối tiếp bằng GEOS FP-IT/GEOS-IT đến gần thời gian thực; bức xạ lấy từ GEWEX SRB, CERES SYN1deg và FLASHFlux. POWER còn có các nguồn độ phân giải cao: IMERG 0,1° (từ 1998-06-01), SMAP L4 ~0,09° (từ 2015-03-31) và NEX-GDDP-CMIP6 ~0,25° cho giai đoạn 2015–2100 ([POWER Methodology](https://power.larc.nasa.gov/docs/methodology/)). Truy vấn một điểm, không cần khóa: `https://power.larc.nasa.gov/api/temporal/daily/point?parameters=T2M,PRECTOTCORR&community=AG&longitude=..&latitude=..&start=YYYYMMDD&end=YYYYMMDD&format=JSON`. Mỗi lần gọi lấy được tối đa 20 tham số. Truy vấn vùng chỉ cho 1 tham số mỗi lần. Gọi lặp lại cùng một ô có thể bị chặn ([POWER daily API](https://power.larc.nasa.gov/docs/services/api/temporal/daily/)). Danh sách đầy đủ ~250 tham số có tại [parameter manager](https://power.larc.nasa.gov/api/system/manager/parameters?community=AG&temporal=daily). Các tham số liên quan nông nghiệp (đã kiểm tra):

| Mã | Đơn vị | Ý nghĩa cho luân canh |
|---|---|---|
| `T2M` | °C | Nhiệt độ trung bình; độ-ngày sinh trưởng, độ dài mùa vụ |
| `T2M_MAX` | °C | Số ngày sốc nhiệt, ví dụ >35 °C khi lúa trổ |
| `T2M_MIN` | °C | Rét, nhiệt độ đêm |
| `PRECTOTCORR` | mm/ngày | Mưa đã hiệu chỉnh sai số (MERRA-2), dùng cho cân bằng nước |
| `RH2M` | % | Độ ẩm tương đối; chỉ báo áp lực bệnh (đạo ôn, nấm) |
| `QV2M` | g/kg | Độ ẩm riêng |
| `T2MDEW` | °C | Điểm sương; chỉ báo lá ướt |
| `TS` | °C | Nhiệt độ bề mặt |
| `ALLSKY_SFC_SW_DWN` | MJ/m²/ngày | Bức xạ sóng ngắn tới mặt đất, đầu vào cho ET₀ |
| `ALLSKY_SFC_PAR_TOT` | MJ/m²/ngày | Bức xạ quang hợp (PAR), tiềm năng năng suất |
| `WS2M` | m/s | Gió 2 m, đầu vào ET₀ Penman–Monteith |
| `GWETTOP` / `GWETROOT` / `GWETPROF` | 0–1 | Độ ướt đất: tầng mặt 5 cm / vùng rễ ~0–100 cm / toàn phẫu diện |
| `EVPTRNS` | MJ/m²/ngày | Bốc thoát hơi dạng thông lượng năng lượng (chia ~2,45 MJ/kg để ra mm) |
| `EVLAND` | mm/ngày | Bốc hơi trên đất |
| `FROST_DAYS` | ngày | Sương giá; gần như bằng 0 ở vùng thấp Việt Nam |
| `CLRSKY_DAYS` | ngày | Số ngày mây ban ngày <10% |

**Áp dụng (13/15):** gần như mọi biến khí hậu mà đề liệt kê đều có, qua API không khóa, dùng được trong một giờ. Ô lưới ~55 × 70 km không phân biệt được từng thửa ruộng. Nhưng chuỗi từ 1981 rất hợp để vẽ lịch mùa vụ, tìm cửa sổ sốc nhiệt và so sánh luân canh nhiều thập kỷ.

#### GPM IMERG ngày V07
File ngày có 13 biến (`precipitation` mm/ngày, `MWprecipitation`, `randomError`, `probabilityLiquidPrecipitation`, …) ([CMR](https://cmr.earthdata.nasa.gov/search/granules.json?short_name=GPM_3IMERGDL&version=07&sort_key=-start_date&page_size=1)). **Thời gian:** bản Final `GPM_3IMERGDF` chạy 1998-01-01 → 2025-09-30 và **đã dừng**. Bản Late `GPM_3IMERGDL` chạy 1998 → nay (hạt mới nhất 2026-11-04). V08 Final dự kiến "mùa hè 2026" nhưng chưa có trên CMR ngày 5/11/2026 ([GPM V08 schedule](https://gpm.nasa.gov/data/news/imerg-v08-transition-schedule)). **Áp dụng (12/15):** thời điểm và cường độ mưa quyết định có nên làm lúa vụ 3 hay chuyển sang màu mùa khô. Dữ liệu không bị mây che, và 0,1° đủ cho quy mô huyện. Đội phải nối Final (đến 9/2025) với Late (sau đó), hoặc lấy mưa qua POWER.

#### SMAP `SPL4SMGP` V008 và `SPL3SMP_E` V006
`SPL4SMGP` có 53 biến trong nhóm `Geophysical_Data`. Các biến chính: `sm_surface` (m³/m³, 0–5 cm); `sm_rootzone` (m³/m³, 0–100 cm); `sm_profile` (m³/m³); `sm_surface_wetness`, `sm_rootzone_wetness`, `sm_profile_wetness` (không thứ nguyên); **`sm_rootzone_pctl`, `sm_profile_pctl` (%, phân vị hạn hán, rất tiện để tính dị thường)**; `soil_temp_layer1`…`soil_temp_layer6` (K); `precipitation_total_surface_flux` và `land_evapotranspiration_flux` (kg m⁻² s⁻¹). Danh sách đầy đủ ở SMAP L4_SM Product Specification, có link từ [trang NSIDC](https://nsidc.org/data/spl4smgp/versions/8). `SPL3SMP_E` (nhóm `Soil_Moisture_Retrieval_Data_AM`, có nhóm `_PM` song song **[hậu tố chưa xác minh]**) gồm: `soil_moisture` (cm³/cm³, thuật toán DCA mặc định); `soil_moisture_scah`, `soil_moisture_scav`; `soil_moisture_error`; `retrieval_qual_flag` (bit 0 = chất lượng khuyến nghị); `surface_flag`; `static_water_body_fraction` và `radar_water_body_fraction` (rất quan trọng ở ĐBSCL); `surface_temperature` (K); `vegetation_water_content` **[tên chưa xác minh]**; `clay_fraction`, `bulk_density`; `tb_h_corrected`, `tb_v_corrected` (K); các trường tọa độ ([NSIDC](https://nsidc.org/data/spl3smp_e/versions/6)). **Thời gian:** 2015-03-31 → đang tiếp tục. L4 theo 3 giờ, L3 theo ngày với hai lượt 6 giờ sáng và 6 giờ chiều. **NSIDC báo lỗi định vị ảnh hưởng dữ liệu 14/5 → 28/7/2026, đang xử lý lại.** **Áp dụng (11/15):** ẩm vùng rễ và phân vị của nó chính là "dị thường ẩm đất" mà đề yêu cầu, và băng L xuyên được mây gió mùa. Hạn chế: pixel 9 km trộn nhiều thửa; ở ĐBSCL, mặt nước và ruộng ngập làm giảm chất lượng truy xuất. L4 (có đồng hóa mô hình) ổn định hơn L3.

#### MODIS `MOD13Q1` V061 / VIIRS `VNP13A1` V002
`MOD13Q1` có 12 lớp, liệt kê đủ (hệ số 0,0001) **[tên lớp từ kiến thức nền]**: "250m 16 days NDVI", "… EVI", "… VI Quality", "… red reflectance", "… NIR reflectance", "… blue reflectance", "… MIR reflectance", "… view zenith angle", "… sun zenith angle", "… relative azimuth angle", "… composite day of the year", "… pixel reliability". Trang catalog: [lpcloud-mod13q1-061](https://www.earthdata.nasa.gov/data/catalog/lpcloud-mod13q1-061). **Thời gian:** 2000-02-18 → đang tiếp tục (hạt mới nhất 2026-10-16), 16 ngày. VIIRS `VNP13A1` chạy từ 2012-01-17, có thêm `VJ113A1` (NOAA-20) và `VJ213A1` (NOAA-21), tất cả 500 m. **Không có sản phẩm VI 250 m cho VIIRS**, nên chuyển từ MODIS sang VIIRS sẽ mất độ phân giải. **Áp dụng (11/15):** chuỗi 25 năm, 16 ngày một lần, rất hợp để chỉ ra giai đoạn ruộng trống, đếm số vụ lúa mỗi năm (2 hay 3) và phát hiện stress. Pixel 250 m (6,25 ha) vẫn trộn nhiều nông hộ, và ảnh tổng hợp mùa mưa vẫn dính mây (cần kiểm tra lớp `pixel reliability`).

#### HLS v2.0 (`HLSL30` + `HLSS30`)
Lớp dữ liệu (kiểm tra từ danh sách file thực): L30 có `B01`–`B07`, `B09` (cirrus), `B10`, `B11` (nhiệt), `Fmask`, `SZA`, `SAA`, `VZA`, `VAA`. S30 có `B01`–`B12`, `B8A`, `Fmask`, `SZA`, `SAA`, `VZA`, `VAA`. NDVI tính bằng (B05−B04)/(B05+B04) cho L30 và (B8A−B04)/(B8A+B04) cho S30 **[ánh xạ băng chưa xác minh]**. `Fmask` đánh bit mây, bóng mây, nước và tuyết. Hướng dẫn: [HLS User Guide V2](https://lpdaac.usgs.gov/documents/1698/HLS_User_Guide_V2.pdf) **[URL chưa xác minh]**. **Thời gian:** L30 từ 2013-04-11, S30 từ 2015-11-28, đang tiếp tục (hạt mới nhất 2026-11-02). **Áp dụng (11/15):** đây là sản phẩm quang học NASA duy nhất đủ mịn (30 m) để nhìn từng thửa ở ĐBSCL và Tây Nguyên. Hạn chế: mây khoảng tháng 5–11 tạo khoảng trống dài, và xử lý ô ảnh kèm mặt nạ mây trong 48 giờ là nặng nếu không dùng GEE hoặc AppEEARS.

#### MODIS ET `MOD16A2GF` V061
Có 5 lớp, liệt kê đủ **[từ kiến thức nền]**: `ET_500m` (kg/m²/8 ngày, hệ số 0,1); `LE_500m` (J/m²/ngày); `PET_500m`; `PLE_500m`; `ET_QC_500m`. **Thời gian:** 2000-01-01 → 2025-12-27 (bản lấp khoảng trống ra mỗi năm một lần, nên chưa có dữ liệu 2026). Bản thường `MOD16A2` có từ 2021 ([CMR](https://cmr.earthdata.nasa.gov/search/granules.json?short_name=MOD16A2GF)). **Áp dụng (11/15):** tỷ số ET/PET là chỉ số stress nước nhất quán trong 25 năm và lấy dễ qua AppEEARS. Hạn chế: thô so với ruộng nhỏ và trễ 1 năm.

#### FLDAS Noah `FLDAS_NOAH01_C_GL_M`
Có 28 biến dữ liệu, gồm: `SoilMoi00_10cm_tavg`, `SoilMoi10_40cm_tavg`, `SoilMoi40_100cm_tavg`, `SoilMoi100_200cm_tavg` (m³/m³); `SoilTemp00_10cm_tavg`… (K); `Evap_tavg` (kg m⁻² s⁻¹); `Rainf_f_tavg` (kg m⁻² s⁻¹); `Qs_tavg`, `Qsb_tavg` (dòng chảy mặt và ngầm); `Tair_f_tavg` (K); `Qair_f_tavg` (kg/kg); `SWdown_f_tavg`, `LWdown_f_tavg`, `Swnet_tavg`, `Lwnet_tavg`, `Qle_tavg`, `Qh_tavg`, `Qg_tavg` (W/m²); `Wind_f_tavg` (m/s); `Psurf_f_tavg` (Pa); `RadT_tavg` (K); cùng các biến tuyết. **Thời gian:** 1982-01 → đang tiếp tục (09/2026), theo tháng. **Áp dụng (11/15):** chuỗi ẩm đất nhiều tầng không khoảng trống từ 1982, ở ~10 km. Đây là đầu ra mô hình, nên khi trình bày phải giải thích độ bất định.

#### SRTM / NASADEM
Lớp chính là độ cao (m) ở 1 giây cung (~30 m), dữ liệu tĩnh thu tháng 2/2000. **Áp dụng (11/15):** hữu ích cho độ dốc và nguy cơ xói mòn ở Tây Nguyên. Ở ĐBSCL, phần lớn đất chỉ cao ~0–3 m **[chưa xác minh]**, nên sai số đứng của SRTM khiến nó yếu cho bài toán ngập hay xâm nhập mặn.

#### ECOSTRESS `ECO_L3T_JET` và `ECO_L4T_ESI` V003
`ECO_L3T_JET` V003 có 14 lớp, liệt kê đủ: `PTJPLSMinst`, `PTJPLSMdaily`, `STICJPLinst`, `STICJPLdaily`, `BESSJPLdaily`, `PMJPLdaily`, `ETdaily` (trung bình tổ hợp mô hình), `ETuncertainty`, `PTJPLSMcanopy`, `STICJPLcanopy`, `PTJPLSMsoil`, `PTJPLSMinterception`, `cloud`, `water`. ETdaily thường tính bằng mm/ngày, các lớp tức thời bằng W/m² **[đơn vị chưa xác minh]**. `ECO_L4T_ESI` có 4 lớp, liệt kê đủ: `ESI` (0–1, chỉ số stress bốc hơi), `PET`, `cloud`, `water`. Ngoài ra có `ECO_L2T_LSTE` cho nhiệt độ bề mặt. **Thời gian:** 2018-07 → đang tiếp tục (V003 mới nhất 2026-10-28). Vùng phủ 52°N–52°S, tức trọn Việt Nam. Thời điểm chụp không đều do quỹ đạo ISS. **Áp dụng (9/15):** ET và stress ở 70 m là lý tưởng về mặt khoa học cho câu hỏi "cây nào tốn ít nước". Nhưng mây gió mùa cộng lịch chụp không đều làm ảnh trời quang rất thưa. Nên dùng như lớp trình diễn, không làm xương sống.

#### GRACE/GRACE-FO và GRACE-DA
JPL mascon RL06.3 v04 có 12 biến, biến chính là `lwe_thickness` (cm, dị thường độ dày nước tương đương) kèm `uncertainty` (cm); toàn bộ chuỗi 2002-04 → 08/2026 là một file 44 MB, có khoảng trống ~1 năm giữa GRACE và GRACE-FO ([CMR](https://cmr.earthdata.nasa.gov/search/collections.umm_json?concept_id=C3195527175-POCLOUD)). `GRACEDADM_CLSM025GL_7D` V3.0 có 6 biến, liệt kê đủ: `gws_inst` (% phân vị trữ lượng nước ngầm); `rtzsm_inst` (% phân vị ẩm vùng rễ); `sfsm_inst` (% phân vị ẩm mặt); `lat`; `lon`; `time`. **Thời gian:** 2003-02-03 → đang tiếp tục (mới nhất 2026-08-31), theo tuần, ~2 MB/file ([CMR C2283200566-GES_DISC](https://cmr.earthdata.nasa.gov/search/collections.umm_json?concept_id=C2283200566-GES_DISC)). **Áp dụng (9/15):** câu chuyện nước ngầm suy giảm rất mạnh ở cả hai vùng, và file phân vị dùng cực dễ. Độ phân giải thực hàng trăm km nên chỉ cho bối cảnh vùng.

#### Lớp phụ NASA và dữ liệu bổ trợ
GLDAS Noah V2.1 `GLDAS_NOAH025_M` (0,25°, theo tháng, trễ 3–4 tháng; có `Evap_tavg`, `PotEvap_tavg`, ẩm đất 4 tầng, `RootMoist_inst`). `MCD12Q1` V061 (lớp phủ 500 m theo năm, 2001–2025, các lớp `LC_Type1`–`LC_Type5` **[từ kiến thức nền]**). OPERA `DSWx-HLS` V1 (mặt nước 30 m từ 2016, giúp phát hiện ruộng ngập nhưng bị mây che). `MOD11A2` (nhiệt độ bề mặt 1 km, 8 ngày). GEDI (sinh khối ~1 km, ít liên quan đến cây hằng năm). NISAR `SME2` 200 m và `GCOV` (radar xuyên mây, đã phủ ĐBSCL nhưng mới ở mức Provisional, file HDF5 1–6 GB; xem mục 2 bên dưới). Dữ liệu **(bổ trợ)**, chưa kiểm tra trực tiếp trong phiên: ISRIC **SoilGrids 2.0** (250 m, 6 tầng; `soc`, `phh2o`, `bdod`, `cec`, tỷ lệ sét/cát/limon; REST API tại https://rest.isric.org), **FAO HWSD v2.0** (~1 km), **ESA WorldCover** (10 m, có lớp đất canh tác, tốt hơn MCD12Q1 cho ruộng nhỏ), **Sentinel-1 SAR** (10 m, xuyên mây, công cụ chuẩn để lập bản đồ lúa ĐBSCL), **CHIRPS**, **ESA CCI Soil Moisture**, **FAO ECOCROP/GAEZ v4** (đặc tính cây trồng), cùng các nguồn Việt Nam như bản đồ đất NIAPP, dự báo mặn SIWRR/NCHMF và trạm mưa của Tổng cục KTTV.

Bộ dữ liệu tối thiểu cho 48 giờ gồm: POWER API; trích từ AppEEARS các bộ MOD13Q1, SPL4SMGP và MOD16A2GF; IMERG qua POWER hoặc Giovanni; SoilGrids. Chiến lược chống mây: chuỗi thời gian dựa vào các sản phẩm không bị mây che (SMAP, IMERG, POWER, FLDAS, GRACE). Ảnh quang học (HLS, MODIS, ECOSTRESS) dùng chủ yếu trong mùa khô (ĐBSCL khoảng tháng 12–4; Tây Nguyên khoảng tháng 11–4 **[chưa xác minh]**) hoặc qua ảnh tổng hợp.
---

## 2. Cảnh báo về độ cập nhật dữ liệu (tính đến 6/11/2026)

Chỉ giữ các dòng liên quan đến dữ liệu của đề này.

| Vấn đề | Tình trạng | Ảnh hưởng | Nguồn |
|---|---|---|---|
| **VIIRS trên S-NPP ngừng** | Dừng cung cấp lúc 13:00 UTC ngày 2/11/2026; bắt đầu hạ quỹ đạo từ 1/12 | Hồ sơ S-NPP đóng ở 2012-01-20 → 2026-11-02; dữ liệu mới phải lấy từ NOAA-20/21; lớp GIBS `VIIRS_SNPP_*` dừng cập nhật | [Earthdata](https://www.earthdata.nasa.gov/data/alerts-outages/suomi-npp-observations-cease-november-2-2026); [FIRMS](https://firms.modaps.eosdis.nasa.gov/download/) |
| **IMERG Final V07 dừng ở 9/2025** | V08 Final dự kiến "hè 2026", sau đó lùi thành "nhiều khả năng mùa thu 2026"; CMR chưa có V08 ngày 5–6/11 | Chuỗi Final kết thúc ở 2025-09-30; bản Late/Early (hybrid V07) vẫn chạy | [GPM Aug 2026](https://gpm.nasa.gov/data/news/update-imerg-v08-transition-schedule-aug-2026) |
| **Terra/Aqua MODIS (và AIRS, CERES) sắp kết thúc** | Vẫn cho dữ liệu đến 5/11/2026 nhưng đang trôi quỹ đạo. Mốc dự kiến mâu thuẫn: NASA ghi Terra 2/2027, Aqua 9/2027; Earthdata ghi "cuối 2026/đầu 2027"; Wikipedia từng ghi Aqua 8/2026 | Thời điểm bay qua bị lệch; nên nhắc đến tính liên tục với VIIRS khi pitch | [NASA](https://science.nasa.gov/science-research/earth-science/terra-the-end-of-an-era/); [Earthdata](https://www.earthdata.nasa.gov/data/alerts-outages/transition-from-modis-viirs) |
| **NISAR mới ở mức Provisional** | Provisional từ 17/6/2026; các bộ "Validated" có 0 hạt; BETA chưa hiệu chỉnh đầy đủ; khoảng trống 27/7–10/8/2026 | Ứng dụng phải ghi "Provisional"; cẩn trọng khi so sánh bức xạ giữa BETA và Provisional; dữ liệu cũ sẽ được xử lý lại trước cuối 2026 | [ASF](https://nisar-docs.asf.alaska.edu/availability-overview/) |
| SMAP lỗi định vị | Ảnh hưởng 14/5–28/7/2026, sản phẩm L4 đang được xử lý lại | Kiểm tra lại dữ liệu trong khoảng này | [NSIDC](https://nsidc.org/data/spl4smgp/versions/8) |
| Các phiên bản cùng tồn tại hoặc đã kết thúc | ECOSTRESS V002 và V003 (dùng V003); EMIT v001 dừng 2026-08-31 (dùng v002); GLDAS-2.0 kết thúc 2014; GPCP v3.3 đến 12/2025; MOD16A2GF trễ 1 năm; VIIRS không có VI 250 m; AMSR2 `AU_SI12` chỉ đến 8/2025 trong CMR | Chọn đúng phiên bản và ghi rõ khoảng thời gian | CMR (các mục ở trên) |

---

## 3. Danh mục đối chiếu các bộ dữ liệu NASA chính thức

Dữ liệu chính thức từ cổng NASA Earthdata và tài nguyên đề Field Shift (https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/?tab=resources). Danh sách gồm 22 mục "NASA Data & Resources" và 2 mục của ESA, tổng 24 mục: 6 mục dự án đã dùng, 5 mục chưa dùng mà dùng được cho ĐBSCL, 13 mục chỉ có ở Mỹ. Danh sách này chỉ của đề Field Shift; mỗi đề có tab Resources riêng. Trang ghi có thể thêm tài nguyên trước hackathon, nên cần xem lại ngày 14/11.

**Dữ liệu ban tổ chức nêu mà dự án đã dùng:**

| Mục của ban tổ chức | Dự án dùng thế nào |
|---|---|
| NASA POWER | Xương sống thời tiết: nhiệt, ẩm, mưa, gió (pipeline/ingest/power.py) |
| SMAP | Ẩm đất so với mọi năm, bản L4 `SPL4SMGP` |
| GPM & IMERG | Đã đọc được; mưa lấy từ POWER cho thống nhất (IMERG Final trễ vài tháng) |
| Landsat; Copernicus Sentinel-2 (ESA) | Dùng qua HLS (Landsat + Sentinel-2 đã hợp nhất, 30 m): NDVI, EVI, NDMI, NDWI |
| MODIS / VIIRS | MODIS NDVI lấp chỗ mây; MODIS ET (`MOD16A2GF`) |
| ECOSTRESS | ESI xác nhận stress nước của cây màu (mục 3.3 tài liệu ý tưởng) |

**Dữ liệu ban tổ chức nêu mà dự án chưa dùng, dùng được cho ĐBSCL:**

| Mục | Có thể dùng vào đâu |
|---|---|
| SRTM (độ cao) | ĐBSCL thấp và phẳng, nhưng vài mét chênh lệch quyết định ruộng trũng hay ngập lâu, ruộng gần biển dễ nhiễm mặn. Có thể thêm vào điều kiện khóa nhánh cây màu (ruộng trũng) và sổ đất |
| NLDAS/GLDAS (một mục; NLDAS chỉ phủ Bắc Mỹ, GLDAS toàn cầu) | Ẩm đất, bốc thoát hơi toàn cầu 0,25°, liên tục. Lớp nền thay SMAP khi thiếu số; thô hơn SMAP |
| FAO GAEZ | Mức thích nghi của từng cây theo khí hậu và đất, toàn cầu. Bằng chứng có nguồn cho bảng luân canh: đậu xanh, bắp có hợp vùng không (cột "Được gì", "Cần chuẩn bị") |
| ERA5 (ECMWF, ESA) | Thời tiết toàn cầu theo giờ, bổ trợ POWER khi cần ẩm độ, gió, nhiệt đất chi tiết hơn |
| GEDI | Chiều cao tán, sinh khối; chủ yếu cho rừng. Có thể dùng tách vườn cây lâu năm với lúa khi nhận diện nhóm cây; giá trị thấp |

**Dữ liệu dự án dùng mà ban tổ chức không nêu:** OPERA RTC-S1 (radar Sentinel-1, xuyên mây; lấy qua ASF và Earthdata), Open-Meteo (dự báo, không phải NASA), bản tin sâu bệnh của Cục BVTV. Vẫn giữ: radar là cách duy nhất thấy ruộng trong mùa mưa nhiều mây (mục 8.2 tài liệu ý tưởng). GRACE/GRACE-FO có trong phần mô tả đề nhưng không có trong tab Resources.

**Chỉ có ở Mỹ, không dùng được cho Việt Nam (13 mục):** USDA Ag Data Commons, Web Soil Survey, Cropland Data Layer (CropScape), PRISM, SSURGO/STATSGO2, NAIP, NLCD, CoCoRaHS, USGS NWIS, USDA AMS Market News, USDA NASS QuickStats, OpenET (miền Tây nước Mỹ), USFS LANDFIRE. Riêng Cropland Data Layer là bản đồ cây trồng có nhãn nhưng chỉ phủ Mỹ, nên không làm nhãn huấn luyện cho tầng 2 nhận diện nhóm cây ở ĐBSCL được (docs/02-nghien-cuu/nhan-dien-nhom-cay.md).
