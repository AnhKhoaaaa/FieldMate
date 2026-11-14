# Lấy dữ liệu Earthdata cho thửa mẫu Trà Cú

Hướng dẫn cho Dev1 (Data + Demo). Mục tiêu: tải đủ dữ liệu vệ tinh NASA cho thửa mẫu và năm demo để làm các việc `pipeline-ingest-appeears`, `pipeline-ingest-thoi-tiet`, `pipeline-radar`.

Đã kiểm trên CMR và AppEEARS, tạo `_netrc` và thử được: đăng nhập AppEEARS API, tải một file ECOSTRESS. Các script dưới đây chưa chạy trọn; chỗ nào chưa chạy thử thì ghi **[chưa chạy thử]**.

## 1. Thửa và khoảng thời gian

| | Giá trị | Ghi chú |
|---|---|---|
| Thửa | Xã Tân Sơn, huyện Trà Cú, Trà Vinh cũ (nay thuộc Vĩnh Long) | Đã chốt |
| Tâm thửa | lat **9.7245**, lon **106.2250** | |
| Khung tải | lon **106.2195 – 106.2305**, lat **9.7190 – 9.7300** | Ô vuông khoảng 1,2 × 1,2 km quanh tâm. Đủ cho thửa, cụm ruộng 3–5 ha (mục 3.2) và bán kính 300–500 m của chỉ số "ruộng xung quanh còn ngập" |
| Năm demo | **1/9/2019 – 31/8/2020** | |
| Lịch sử | Từ ngày đầu của từng bộ tới **31/8/2020** | Để tính "so với mọi năm", sổ đất, ký ức thiệt hại. Không cần tải sau 8/2020: luật không nhìn trước chỉ cho dùng dữ liệu tới ngày D |

`contracts/field.example.json` vẫn đang là tọa độ tạm ở Cần Thơ. Ranh thửa thật vẽ sau khi có ảnh HLS mùa khô (bước 6).

## 2. Cần lấy gì

| Bộ dữ liệu (mã) | Lớp cần lấy | Số cảnh phủ tâm thửa, 9/2019–8/2020 | Lấy bằng | Dùng cho chỉ số |
|---|---|---|---|---|
| HLS chỉ số thực vật `HLSS30_VI.020`, `HLSL30_VI.020` | `NDVI`, `NDMI`, `NDWI` | 54 (S30) + 20 (L30), chưa lọc mây | AppEEARS, yêu cầu A | Độ xanh, dị thường NDVI, nước trên ruộng, mốc vụ, đoán lúa hay cây màu |
| HLS ảnh gốc `HLSS30.020`, `HLSL30.020` | `Fmask` | như trên | AppEEARS, yêu cầu A | Lọc mây, bóng mây (lớp VI không có `Fmask`) |
| ECOSTRESS `ECO_L4T_ESI.002`, `ECO_L3T_JET.002` | `ESI`, `ETdaily`, `cloud`, `water` | **10** | AppEEARS, yêu cầu A | Stress nước cây màu, xác nhận thiếu hụt nước (mục 3.3) |
| MODIS NDVI `MOD13Q1.061` | `_250m_16_days_NDVI`, `_250m_16_days_pixel_reliability` | 24 | AppEEARS, yêu cầu B | Chuỗi dài từ 2000: ký ức thiệt hại, tần suất ngập, bù khi HLS bị mây |
| MODIS ET `MOD16A2GF.061` | `ET_500m`, `PET_500m`, `ET_QC_500m` | 47 | AppEEARS, yêu cầu B | Nền ET liên tục khi thiếu ảnh ECOSTRESS |
| SMAP `SPL4SMGP.008` | `Geophysical_Data_sm_rootzone`, `..._sm_rootzone_pctl`, `..._sm_surface` | 2.929 (3 giờ một lần) | AppEEARS, yêu cầu C (điểm) | Dị thường ẩm đất, bối cảnh vùng (pixel 9 km) |
| Radar OPERA `OPERA_L2_RTC-S1_V1` | file `_VH.tif`, `_mask.tif` | 89 (2 dải quét) | `earthaccess` (bước 4) | Nước trên ruộng và mốc vụ trong mùa mưa (mục 8.2) |
| Mưa IMERG `GPM_3IMERGDF` V07 | `precipitation` | 366 (mỗi ngày một file) | Giovanni hoặc OPeNDAP (bước 5) | Mưa 0,1° riêng cho vùng ven biển, ngày bắt đầu mùa mưa, nguy cơ bệnh |

Ghi chú:

- **ECOSTRESS năm 2019–20 chỉ có bản V002.** V003 không có cảnh nào phủ thửa trong năm này, và AppEEARS chỉ mở `.002`. Chỉ có 10 cảnh ESI và JET (con số 28 trong `docs-chot-4-chi-tiet-demo.md` là của `ECO_L2T_LSTE`). Mùa khô (12–4) chỉ có 5 cảnh: 19/1, 4/2, 12/2, 30/3, 7/4/2020; còn mây hay không phải xem lớp `cloud`. Đủ làm "bằng chứng thứ hai", không đủ làm chuỗi.
- **IMERG Final `GPM_3IMERGDF` phủ đủ năm demo** (Final dừng ở 30/9/2025). Dùng Final, không dùng Late.
- **`DSWx-S1` không có cảnh nào cho năm 2019–20**, nên phải tự đọc `RTC-S1`. `OPERA_L3_DSWX-HLS_V1` có 144 cảnh (bản đồ nước làm sẵn từ HLS, vẫn bị mây che), có thể dùng để so với chỉ số nước tự tính.
- **Không lấy ở Earthdata:** NASA POWER (đã có `pipeline/ingest/power.py`, không cần đăng nhập), dự báo mặn SIWRR, SoilGrids (ISRIC, không phải NASA).

## 3. Bước 0: tài khoản (một lần)

1. Đăng ký Earthdata Login: https://urs.earthdata.nasa.gov/
2. Tạo file `_netrc` ở `C:\Users\DELL\_netrc` (Windows đọc tên có gạch dưới; Git Bash và `earthaccess` đọc cả `.netrc`, nên tạo cả hai cho chắc):
   ```bash
   printf 'machine urs.earthdata.nasa.gov login TÊN password MẬT_KHẨU\n' > ~/_netrc
   cp ~/_netrc ~/.netrc
   ```
   Không để file này trong repo (luật cứng 7).
3. Đăng nhập một lần vào AppEEARS để chấp nhận điều khoản: https://appeears.earthdatacloud.nasa.gov/
4. Cài thư viện vào venv của pipeline (chỉ để tải, chưa cần thêm vào `requirements.txt` cho tới khi viết bộ đọc thật):
   ```bash
   cd pipeline
   .venv/Scripts/python -m pip install earthaccess requests rasterio
   ```
5. Kiểm thử đăng nhập:
   ```bash
   .venv/Scripts/python -c "import earthaccess; print(earthaccess.login(strategy='netrc').authenticated)"
   ```
   Ra `True` là được. Đánh dấu dòng "Earthdata Login và `~/.netrc`" trong `bang-viec.md`.

## 4. Bước 1: gửi 3 yêu cầu AppEEARS (làm sớm nhất)

AppEEARS xử lý trong vài giờ **[chưa xác minh thời gian chờ]**, nên gửi trước rồi làm bước 4, 5 trong lúc chờ.

| Yêu cầu | Loại | Ngày (AppEEARS ghi tháng-ngày-năm) | Lớp |
|---|---|---|---|
| **A**: ảnh mịn | Area, khung tải ở mục 1 | `11-28-2015` → `08-31-2020` | HLS VI (S30, L30): `NDVI`, `NDMI`, `NDWI`; HLS gốc (S30, L30): `Fmask`; `ECO_L4T_ESI.002`: `ESI`, `cloud`, `water`; `ECO_L3T_JET.002`: `ETdaily` |
| **B**: MODIS dài hạn | Area, cùng khung | `02-18-2000` → `08-31-2020` | `MOD13Q1.061`: NDVI, pixel reliability; `MOD16A2GF.061`: `ET_500m`, `PET_500m`, `ET_QC_500m` |
| **C**: SMAP | Point, tâm thửa | `03-31-2015` → `08-31-2020` | `SPL4SMGP.008`: `sm_rootzone`, `sm_rootzone_pctl`, `sm_surface` |

Yêu cầu A bắt đầu từ 28/11/2015 vì `HLSS30` có từ ngày đó và tài liệu ý tưởng lấy chuỗi NDVI "từ 2015" (mục 2.2). ECOSTRESS trong cùng yêu cầu chỉ trả từ 7/2018.

**Cách bấm trên web:** Extract → Area → Start a new request. Tải khung bằng file GeoJSON bên dưới (hoặc vẽ ô vuông). Ở mục Output Options chọn **GeoTIFF** và phép chiếu **Native Projection**: giữ đúng lưới UTM 30 m của HLS, để ô lưới của thửa trùng điểm ảnh (`contracts/field.example.json` ghi "trùng điểm ảnh 30 m của HLS"). Yêu cầu C: Extract → Point, nhập `9.7245, 106.2250`, ra CSV.

**Hoặc gửi bằng script** (lưu ngoài repo hoặc trong `pipeline/ingest/`, không ghi mật khẩu vào file) **[chưa chạy thử]**:

```python
import json, netrc, requests

API = "https://appeears.earthdatacloud.nasa.gov/api"
user, _, pwd = netrc.netrc().authenticators("urs.earthdata.nasa.gov")
# Thiếu Content-Type thì AppEEARS trả 415 (đã gặp khi thử bằng curl)
token = requests.post(f"{API}/login", auth=(user, pwd),
                      headers={"Content-Type": "application/json"}).json()["token"]
H = {"Authorization": f"Bearer {token}"}

box = {"type": "FeatureCollection", "features": [{"type": "Feature", "properties": {},
  "geometry": {"type": "Polygon", "coordinates": [[
    [106.2195, 9.7190], [106.2305, 9.7190], [106.2305, 9.7300],
    [106.2195, 9.7300], [106.2195, 9.7190]]]}}]}

def L(product, *layers):
    return [{"product": product, "layer": x} for x in layers]

task_a = {"task_type": "area", "task_name": "tra-cu-A-hls-ecostress",
  "params": {
    "dates": [{"startDate": "11-28-2015", "endDate": "08-31-2020"}],
    "layers": L("HLSS30_VI.020", "NDVI", "NDMI", "NDWI")
            + L("HLSL30_VI.020", "NDVI", "NDMI", "NDWI")
            + L("HLSS30.020", "Fmask") + L("HLSL30.020", "Fmask")
            + L("ECO_L4T_ESI.002", "ESI", "cloud", "water")
            + L("ECO_L3T_JET.002", "ETdaily"),
    "output": {"format": {"type": "geotiff"}, "projection": "native"},
    "geo": box}}

task_b = {"task_type": "area", "task_name": "tra-cu-B-modis",
  "params": {
    "dates": [{"startDate": "02-18-2000", "endDate": "08-31-2020"}],
    "layers": L("MOD13Q1.061", "_250m_16_days_NDVI", "_250m_16_days_pixel_reliability")
            + L("MOD16A2GF.061", "ET_500m", "PET_500m", "ET_QC_500m"),
    "output": {"format": {"type": "geotiff"}, "projection": "native"},
    "geo": box}}

task_c = {"task_type": "point", "task_name": "tra-cu-C-smap",
  "params": {
    "dates": [{"startDate": "03-31-2015", "endDate": "08-31-2020"}],
    "layers": L("SPL4SMGP.008", "Geophysical_Data_sm_rootzone",
                "Geophysical_Data_sm_rootzone_pctl", "Geophysical_Data_sm_surface"),
    "coordinates": [{"id": "tra-cu", "latitude": 9.7245, "longitude": 106.2250}]}}

for t in (task_a, task_b, task_c):
    r = requests.post(f"{API}/task", json=t, headers=H)
    print(t["task_name"], r.status_code, r.json())   # ghi lại task_id
```

**Giới hạn kích thước:** AppEEARS từ chối yêu cầu A gộp chung ("vượt số file tối đa 70,5%"). Gửi riêng ECOSTRESS cả đoạn 2018–2020 cũng bị từ chối ("vượt dung lượng tối đa 56,3%"). Phải tách như bảng dưới. B và C gửi nguyên được.

**Các yêu cầu đã gửi** (tài khoản Earthdata của Dev1):

| Tên | task_id | Nội dung |
|---|---|---|
| `tra-cu-A1-hls-s30-2015-2017` | `8fdfac07-b975-4188-89b9-80d788ce78cf` | HLS S30: NDVI, NDMI, NDWI, Fmask; 28/11/2015 – 31/12/2017 |
| `tra-cu-A2-hls-s30-2018-2020` | `1380104c-94e6-42d3-bd6d-baef984ecb50` | HLS S30, cùng lớp; 1/1/2018 – 31/8/2020 |
| `tra-cu-A3-hls-l30` | `91cfe349-4821-4bd2-9030-e5b9bc94a156` | HLS L30, cùng lớp; 28/11/2015 – 31/8/2020 |
| `tra-cu-A4a-ecostress-2018-07-2019-06` | `17f557f2-28a5-4a37-b7e5-3504799bd28c` | ESI, cloud, water, ETdaily; 9/7/2018 – 30/6/2019 |
| `tra-cu-A4b-ecostress-2019-07-2019-12` | `8e8037f1-1352-43ce-bb1b-6f275d4b9bca` | như trên; 1/7 – 31/12/2019 |
| `tra-cu-A4c-ecostress-2020-01-2020-08` | `a68f3433-f946-4eb6-b0e6-89b095e04fdd` | như trên; 1/1 – 31/8/2020 |
| `tra-cu-B-modis` | `9e8f6571-6102-4448-a0a1-e302f3d2c87d` | MOD13Q1, MOD16A2GF; 18/2/2000 – 31/8/2020 |
| `tra-cu-C-smap` | `5be5f7f1-7505-409a-b34b-2d04afb685ab` | SPL4SMGP, điểm tâm thửa; 31/3/2015 – 31/8/2020 |

**Các yêu cầu gửi lại** (tài khoản Earthdata của nhóm; A1–A3 thêm lớp `EVI` cho nhận diện nhóm cây, các yêu cầu khác giữ như trên):

| Tên | task_id |
|---|---|
| `tra-cu-A1-hls-s30-2015-2017` | `7aa18bf4-e610-4e16-8a6b-812c83d09f00` |
| `tra-cu-A2-hls-s30-2018-2020` | `a2b11207-880a-4154-8c9a-aa27f79ce2f3` |
| `tra-cu-A3-hls-l30` | `c4f93e6a-8db0-43a8-8dbb-037deb208789` |
| `tra-cu-A4a-ecostress-2018-07-2019-06` | `53ca303b-3f7b-4389-b4bb-40ec5cf5d101` |
| `tra-cu-A4b-ecostress-2019-07-2019-12` | `b87402d4-577f-46c7-927a-6f5577232784` |
| `tra-cu-A4c-ecostress-2020-01-2020-08` | `cc220339-63d5-40ae-ac47-dca493af723d` |
| `tra-cu-B-modis` | `912ffcca-606c-449b-955a-c33e82dc04ac` |
| `tra-cu-C-smap` | `ce84bd30-d23b-4f94-a13d-f32eca23dd21` |

Tài khoản mới còn phải tự bấm hai việc: radar OPERA báo "Eula Acceptance Failure" thì đăng nhập https://search.asf.alaska.edu/ một lần và chấp nhận điều khoản; IMERG qua OPeNDAP báo 403 thì vào Earthdata Login, mục Applications → Authorized Apps, duyệt "NASA GESDISC DATA ARCHIVE".

Khi xong, AppEEARS gửi email. Tải về bằng nút Download trên web, hoặc qua API: `GET /bundle/<task_id>` lấy danh sách file, rồi `GET /bundle/<task_id>/<file_id>` từng file.

## 5. Bước 2: radar Sentinel-1 (OPERA RTC-S1)

AppEEARS không có RTC-S1, nên tải bằng `earthaccess`. Thửa nằm trong 2 dải quét:

| Dải quét (burst) | Vệ tinh năm demo | Nhịp |
|---|---|---|
| **`T018-037534-IW1`** (khoảng 22:45 UTC, tức 5:45 sáng giờ VN) | Sentinel-1A và 1B | khoảng 6 ngày |
| `T026-053750-IW3` (khoảng 11:11 UTC) | chỉ Sentinel-1A | khoảng 12 ngày |

**Dùng `T018-037534-IW1`.** Dày hơn, và một chuỗi chỉ nên có một góc nhìn: trộn hai dải quét thì tín hiệu lệch nhau vì góc chiếu khác. Từ 2016 tới 8/2020, dải này có 243 lượt trên CMR (đếm cả lượt không phủ tâm thửa **[chưa lọc]**).

Mỗi lượt có file `_VH.tif`, `_VV.tif`, `_mask.tif` (COG, 30 m, cả dải quét). Chỉ tải VH và mask, rồi cắt theo khung **[chưa chạy thử; chưa biết dung lượng mỗi file]**:

```python
import earthaccess
earthaccess.login(strategy="netrc")
res = earthaccess.search_data(
    short_name="OPERA_L2_RTC-S1_V1",
    granule_name="OPERA_L2_RTC-S1_T018-037534-IW1_*",
    temporal=("2016-04-01", "2020-08-31"),
    bounding_box=(106.2195, 9.7190, 106.2305, 9.7300))
urls = [u for g in res for u in g.data_links()
        if u.endswith(("_VH.tif", "_mask.tif"))]
print(len(res), "lượt,", len(urls), "file")
earthaccess.download(urls, "data/raw/tra-cu/rtc-s1")
```

Thử trước với `temporal=("2019-12-01", "2019-12-31")` để biết dung lượng một file rồi mới tải cả chuỗi. Sau đó cắt từng file theo khung (rasterio, chuyển khung sang UTM của file) và xóa file gốc nếu ổ đầy.

Giá trị trong file là γ⁰ dạng tuyến tính; đổi sang dB bằng `10 * log10(x)`. Ruộng ngập cho VH rất thấp **[chưa xác minh ngưỡng cho ĐBSCL]**; ngưỡng đặt bằng các kỳ mùa khô có cả ảnh HLS trời quang (mục 8.2).

## 6. Bước 3: mưa IMERG

Thửa nằm trong ô IMERG 0,1° có tâm lat **9.75**, lon **106.25** (ô từ 106.2 tới 106.3, từ 9.7 tới 9.8). Cần chuỗi ngày từ **1/1/1998** (ngày đầu của IMERG V07) tới **31/8/2020** cho số "mọi năm".

**Cách nhanh (bấm tay): Giovanni** https://giovanni.gsfc.nasa.gov/giovanni/
1. Plot type: **Time Series, Area-Averaged**.
2. Biến: tìm `GPM_3IMERGDF`, chọn `precipitation` bản V07.
3. Khung: `106.2, 9.7, 106.3, 9.8` (đúng một ô).
4. Ngày: 1998-01-01 → 2020-08-31. Chạy rồi tải CSV.

Giovanni có giới hạn độ dài chuỗi hay không: **[chưa xác minh]**. Bị chặn thì chia làm vài đoạn.

**Cách bằng script (để chạy hằng ngày về sau): OPeNDAP**, mỗi ngày lấy đúng một ô thay vì tải file 25–31 MB. Trong file ngày, `precipitation` có chiều `[time][lon][lat]`; ô của thửa ở chỉ số lon **2862**, lat **997** (tính từ lưới −179,95 + 0,1 × i). Mẫu đường dẫn cho ngày 1/1/2020:

```
https://opendap.earthdata.nasa.gov/collections/C2723754864-GES_DISC/granules/GPM_3IMERGDF.07%3A3B-DAY.MS.MRG.3IMERG.20200101-S000000-E235959.V07B.nc4.dap.nc4?dap4.ce=/precipitation[0][2862][997];/lat[997];/lon[2862]
```

Lấy kèm `lat`, `lon` như trên để kiểm lại đúng ô (phải ra 9.75 và 106.25) **[chưa chạy thử; cách viết `dap4.ce` và hậu tố `V07B` cho mọi năm chưa xác minh]**. Gọi bằng phiên đăng nhập của `earthaccess` (`earthaccess.get_requests_https_session()`).

## 7. Bước 4 (nếu còn giờ): điểm cháy cho "đốt rơm sau gặt"

NASA FIRMS, VIIRS 375 m: https://firms.modaps.eosdis.nasa.gov/download/ → chọn vùng (nới khung ra khoảng 3 km), nguồn VIIRS S-NPP, ngày 2016 → 8/2020. FIRMS gửi file qua email. Bắt được đám cháy rơm nhỏ hay không vẫn **[chưa xác minh]** (mục 3, bảng chỉ số).

## 8. Lưu file ở đâu

```
pipeline/data/raw/tra-cu/
  appeears-A/   appeears-B/   appeears-C/
  rtc-s1/
  imerg/
  firms/
```

`data/raw/` không commit (luật cứng 8). Chỉ commit file đã xử lý, nhỏ, cần cho demo. Ghi lại `task_id` AppEEARS và ngày tải vào mục "Đã làm" của file việc, để người khác tải lại được.

## 9. Kiểm sau khi tải

- [ ] Mở vài ảnh HLS NDVI mùa khô (1–4/2020) có `Fmask` sạch: khu quanh tâm thửa có đúng là ruộng lúa năm đó không. Nếu không phải ruộng lúa thì chuyển sang thửa dự phòng (`docs-chot-4-chi-tiet-demo.md`)
- [ ] Vẽ ranh thửa trên lưới 30 m của HLS, cập nhật `contracts/field.example.json` (ô lưới, tâm, diện tích; bỏ `_note` "tọa độ tạm"). Sửa contracts thì mở PR riêng, nhờ bên app (Dev3) duyệt
- [ ] Đếm số kỳ HLS dùng được sau khi lọc mây theo từng tháng; ghi vào file việc. Tháng nào trống thì đó là chỗ radar phải gánh
- [ ] So vài kỳ mùa khô có cả HLS và radar (cách nhau ≤ 3 ngày) để đặt ngưỡng VH cho ruộng ngập
- [ ] Ghi độ trễ và khoảng ngày thật của từng nguồn vào `pipeline/README.md`
- [ ] Đánh dấu trong `bang-viec.md` các dòng đã xong thật

## 10. Thứ tự gợi ý trong ngày

1. Bước 0 (tài khoản), khoảng 15 phút
2. Bước 1: gửi 3 yêu cầu AppEEARS
3. Bước 2: tải thử radar một tháng, rồi cả chuỗi
4. Bước 3: mưa IMERG qua Giovanni
5. Có kết quả AppEEARS thì làm mục 9
