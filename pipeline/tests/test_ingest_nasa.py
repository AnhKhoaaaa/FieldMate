"""AppEEARS, IMERG and OPERA readers with small files created in the test (no network needed)."""

from datetime import date
from pathlib import Path

import numpy as np
import pytest

rasterio = pytest.importorskip("rasterio")
from rasterio.transform import from_origin  # noqa: E402
from rasterio.warp import transform  # noqa: E402

from ingest import appeears, imerg, opera_rtc  # noqa: E402
from ingest.geo import TRA_CU_BOX, TRA_CU_CENTER  # noqa: E402

CRS = "EPSG:32648"  # UTM 48N, like real HLS files (suffix _48N)


def write_tif(path: Path, arr, *, nodata=None, size=30.0):
    """Write a 6×6 grid of 30 m cells centered on the Tra Cu field center."""
    xs, ys = transform("EPSG:4326", CRS, [TRA_CU_CENTER[1]], [TRA_CU_CENTER[0]])
    h, w = arr.shape
    tr = from_origin(xs[0] - w / 2 * size, ys[0] + h / 2 * size, size, size)
    path.parent.mkdir(parents=True, exist_ok=True)
    with rasterio.open(path, "w", driver="GTiff", height=h, width=w, count=1, dtype=arr.dtype, crs=CRS, transform=tr, nodata=nodata) as dst:
        dst.write(arr, 1)


def test_doc_ten_file_appeears():
    i = appeears.parse_name(Path("ECO_L4T_ESI.002_2019182_to_2019365_ECO_L4T_ESI.002_ESI_doy2019270072946_aid0001_48N.tif"))
    assert (i.product, i.layer, i.day, i.time) == ("ECO_L4T_ESI.002", "ESI", date(2019, 9, 27), "072946")
    m = appeears.parse_name(Path("MOD13Q1.061__250m_16_days_NDVI_doy2019001_aid0001.tif"))
    assert (m.product, m.layer, m.day, m.time) == ("MOD13Q1.061", "_250m_16_days_NDVI", date(2019, 1, 1), "")
    h = appeears.parse_name(Path("HLSS30_VI.020_NDVI_doy2019340032541_aid0001_48N.tif"))
    assert (h.product, h.layer, h.day) == ("HLSS30_VI.020", "NDVI", date(2019, 12, 6))
    assert appeears.parse_name(Path("README.md")) is None


def test_hls_bo_diem_anh_may_va_bo_ngay_may_qua_nua(tmp_path):
    ndvi = np.full((6, 6), 7000, dtype="int16")  # × 0,0001 = 0,70
    ndvi[0, 0] = 1000
    clear = np.zeros((6, 6), dtype="uint8")
    clear[0, 0] = 0b0010  # cloud: pixel 0,10 is dropped
    write_tif(tmp_path / "HLSS30_VI.020_NDVI_doy2019340032541_aid0001_48N.tif", ndvi, nodata=-19999)
    write_tif(tmp_path / "HLSS30.020_Fmask_doy2019340032541_aid0001_48N.tif", clear, nodata=255)
    cloudy = np.full((6, 6), 0b1000, dtype="uint8")  # cloud shadow everywhere
    write_tif(tmp_path / "HLSS30_VI.020_NDVI_doy2019345032541_aid0001_48N.tif", ndvi, nodata=-19999)
    write_tif(tmp_path / "HLSS30.020_Fmask_doy2019345032541_aid0001_48N.tif", cloudy, nodata=255)
    s = appeears.read_layer(tmp_path, appeears.LAYERS["hls_s30_ndvi"])
    assert s.values == {date(2019, 12, 6): pytest.approx(0.70)}
    assert "HLSS30_VI.020" in s.source


def test_hls_lay_dung_cac_o_cua_thua(tmp_path):
    ndvi = np.full((6, 6), 2000, dtype="int16")
    ndvi[2:4, 2:4] = 8000  # the 4 middle cells are the field
    write_tif(tmp_path / "HLSS30_VI.020_NDVI_doy2019340032541_aid0001_48N.tif", ndvi, nodata=-19999)
    write_tif(tmp_path / "HLSS30.020_Fmask_doy2019340032541_aid0001_48N.tif", np.zeros((6, 6), dtype="uint8"), nodata=255)
    s = appeears.read_layer(tmp_path, appeears.LAYERS["hls_s30_ndvi"], points=[TRA_CU_CENTER])
    assert s.values[date(2019, 12, 6)] == pytest.approx(0.80)


def test_modis_bo_diem_anh_tin_cay_thap(tmp_path):
    ndvi = np.full((6, 6), 5000, dtype="int16")
    rel = np.zeros((6, 6), dtype="int8")
    rel[:2, :] = 3  # cloud over the first 2 rows
    ndvi[:2, :] = 100
    write_tif(tmp_path / "MOD13Q1.061__250m_16_days_NDVI_doy2019001_aid0001.tif", ndvi, nodata=-3000)
    write_tif(tmp_path / "MOD13Q1.061__250m_16_days_pixel_reliability_doy2019001_aid0001.tif", rel, nodata=-1)
    s = appeears.read_layer(tmp_path, appeears.LAYERS["modis_ndvi"])
    assert s.values[date(2019, 1, 1)] == pytest.approx(0.50)


def test_gop_s30_va_l30():
    from core.series import Series

    a = Series("NDVI", "", "S30", {date(2020, 1, 1): 0.6, date(2020, 1, 3): 0.7})
    b = Series("NDVI", "", "L30", {date(2020, 1, 1): 0.8})
    m = appeears.merge(a, b)
    assert m.values == {date(2020, 1, 1): pytest.approx(0.7), date(2020, 1, 3): 0.7}


def test_smap_csv_trung_binh_ngay(tmp_path):
    p = tmp_path / "tra-cu-C-smap-SPL4SMGP-008-results.csv"
    p.write_text(
        "ID,Latitude,Longitude,Date,SPL4SMGP_008_Geophysical_Data_sm_rootzone,SPL4SMGP_008_Geophysical_Data_sm_rootzone_pctl,SPL4SMGP_008_Geophysical_Data_sm_surface\n"
        "tra-cu,9.7245,106.225,2020-01-01T01:30:00,0.30,40,0.25\n"
        "tra-cu,9.7245,106.225,2020-01-01T04:30:00,0.40,60,0.35\n"
        "tra-cu,9.7245,106.225,2020-01-02T01:30:00,-9999,-9999,-9999\n",
        encoding="utf-8",
    )
    t = appeears.read_smap(tmp_path)
    assert t["SM_ROOTZONE"].values == {date(2020, 1, 1): pytest.approx(0.35)}
    assert t["SM_ROOTZONE_PCTL"].values[date(2020, 1, 1)] == pytest.approx(50)


def test_imerg_o_cua_thua():
    assert imerg.cell_index(9.7245, 106.2250) == (imerg.LON_INDEX, imerg.LAT_INDEX)
    url = imerg.opendap_url(date(2020, 1, 1))
    assert "3B-DAY.MS.MRG.3IMERG.20200101-S000000-E235959.V07B.nc4" in url
    assert ".ascii?precipitation[0:0][2862:2862][997:997]" in url


# Real OPeNDAP response for 2019-09-15.
ASCII_REAL = (
    "Dataset: 3B-DAY.MS.MRG.3IMERG.20190915-S000000-E235959.V07B.nc4\n"
    "precipitation.lat, 9.75\n"
    "precipitation.precipitation[precipitation.time=14502][precipitation.lon=106.25], 16.025\n"
)


def test_imerg_doc_phan_hoi_ascii():
    assert imerg.parse_ascii(ASCII_REAL) == (16.025, 9.75, 106.25)


def test_imerg_sai_o_thi_bao_loi():
    class Resp:
        status_code = 200
        text = ASCII_REAL.replace("lat, 9.75", "lat, 10.05")

        def raise_for_status(self):
            pass

    class Sess:
        def get(self, url, timeout=None):
            return Resp()

    import pytest as _pytest

    with _pytest.raises(ValueError):
        imerg._one_day(Sess(), date(2019, 9, 15))


def test_imerg_cache_khong_goi_lai(tmp_path):
    calls = []

    class Resp:
        status_code = 200
        text = ASCII_REAL.replace("16.025", "3.0")

        def raise_for_status(self):
            pass

    class Sess:
        def get(self, url, timeout=None):
            calls.append(url)
            return Resp()

    imerg.fetch_opendap(date(2020, 1, 1), date(2020, 1, 3), cache_dir=tmp_path, session=Sess())
    s = imerg.fetch_opendap(date(2020, 1, 1), date(2020, 1, 4), cache_dir=tmp_path, session=Sess())
    assert len(calls) == 4
    assert s.values[date(2020, 1, 4)] == 3.0 and s.unit == "mm/day"


def test_imerg_csv_giovanni(tmp_path):
    p = tmp_path / "g.csv"
    p.write_text(
        "Title:,Area-Averaged Time Series\nUser Start Date:,1998-01-01\n\n"
        "time,mean_GPM_3IMERGDF_07_precipitation\n1998-01-01,0.5\n1998-01-02,-9999.9\n1998-01-03,12\n",
        encoding="utf-8",
    )
    s = imerg.read_giovanni_csv(p)
    assert s.values == {date(1998, 1, 1): 0.5, date(1998, 1, 3): 12.0}


def test_opera_ngay_va_vh_db(tmp_path):
    name = "OPERA_L2_RTC-S1_T018-037534-IW1_20191203T224530Z_20201231T000000Z_S1A_30_v1.0_VH.tif"
    assert opera_rtc.acquisition_date(name) == date(2019, 12, 3)
    vh = np.full((6, 6), 0.01, dtype="float32")  # −20 dB
    write_tif(tmp_path / name, vh)
    write_tif(tmp_path / name.replace("_VH.tif", "_mask.tif"), np.zeros((6, 6), dtype="uint8"))
    s = opera_rtc.read_vh_series(tmp_path, points=[TRA_CU_CENTER])
    assert s.values == {date(2019, 12, 3): pytest.approx(-20.0)}


def test_opera_doc_vv_rieng_voi_vh(tmp_path):
    """VV (used for crop-group detection) is read the same way as VH, without mixing the two channels."""
    name = "OPERA_L2_RTC-S1_T018-037534-IW1_20191203T224530Z_20201231T000000Z_S1A_30_v1.0_VH.tif"
    write_tif(tmp_path / name, np.full((6, 6), 0.01, dtype="float32"))  # VH −20 dB
    write_tif(tmp_path / name.replace("_VH.tif", "_VV.tif"), np.full((6, 6), 0.1, dtype="float32"))  # VV −10 dB
    write_tif(tmp_path / name.replace("_VH.tif", "_mask.tif"), np.zeros((6, 6), dtype="uint8"))
    vv = opera_rtc.read_vv_series(tmp_path, points=[TRA_CU_CENTER])
    vh = opera_rtc.read_vh_series(tmp_path, points=[TRA_CU_CENTER])
    assert vv.variable == "VV" and vv.values == {date(2019, 12, 3): pytest.approx(-10.0)}
    assert vh.values == {date(2019, 12, 3): pytest.approx(-20.0)}


def test_lop_evi_cua_hls_vi():
    assert appeears.LAYERS["hls_s30_evi"].layer == "EVI" and appeears.LAYERS["hls_l30_evi"].product == "HLSL30_VI.020"


def test_opera_cat_theo_khung(tmp_path):
    big = np.arange(400 * 400, dtype="float32").reshape(400, 400)
    write_tif(tmp_path / "src.tif", big)
    opera_rtc.clip_to_box(tmp_path / "src.tif", tmp_path / "clip.tif", TRA_CU_BOX)
    with rasterio.open(tmp_path / "clip.tif") as c:
        assert 35 <= c.width <= 45 and 35 <= c.height <= 45  # a 1.2 km box ≈ 40 cells of 30 m


def test_do_cao_tuong_doi_cua_thua(tmp_path):
    """Fake NASADEM grid: the field in the middle is 3 m high, its surroundings 1 m: a +2 m difference."""
    from ingest import dem

    arr = np.full((41, 41), 1, dtype="int16")
    arr[20, 20] = 3
    write_tif(tmp_path / "dem.tif", arr)
    assert dem.relative_elevation(tmp_path / "dem.tif", [TRA_CU_CENTER], radius_m=300) == 2.0
    arr[:, :] = -9999
    write_tif(tmp_path / "trong.tif", arr, nodata=-9999)
    assert dem.relative_elevation(tmp_path / "trong.tif", [TRA_CU_CENTER]) is None
