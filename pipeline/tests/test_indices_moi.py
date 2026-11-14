"""Stage by heat, progress lag, soil ledger, small fields, surrounding fields."""

import math
from datetime import date, timedelta

import numpy as np

from core.series import Series
from indices.knowledge import load_crop
from indices.neighbors import (
    CHECK_BY_CLUSTER,
    CHECK_BY_FIELD,
    check_label,
    cluster_pixels,
    interior_cells,
    measure_scope,
    surrounding_flooded,
)
from indices.soil_log import find_seasons, soil_log
from indices.stage import progress_lag, stage_by_heat

LUA = load_crop("lua")


def temps(start, end, value, years=()):
    """Constant T2M [value] from start to end, plus earlier years (same date range) with another temperature."""
    vals = {}
    d = start
    while d <= end:
        vals[d] = value
        d += timedelta(days=1)
    for y, v in years:
        d = start.replace(year=y)
        while d <= end.replace(year=y) + timedelta(days=60):
            vals[d] = v
            d += timedelta(days=1)
    return Series("T2M", "C", "test T2M", vals)


# ---------- Stage and progress lag ----------

def test_giai_doan_theo_nhiet():
    sow = date(2020, 1, 1)
    t = temps(sow, date(2020, 4, 1), 27.0)  # 17 °C·day per day
    assert stage_by_heat(t, sow, date(2020, 1, 5), LUA).value == "nay_mam"  # 85
    assert stage_by_heat(t, sow, date(2020, 1, 15), LUA).value == "de_nhanh"  # 255
    assert stage_by_heat(t, sow, date(2020, 2, 20), LUA).value == "lam_dong"  # 51 × 17 = 867
    assert LUA.stage_at_gdd(1100) == "tro_bong"


def test_giai_doan_thieu_so_lieu():
    sow = date(2020, 1, 1)
    ind = stage_by_heat(Series("T2M", "C", "t", {}), sow, date(2020, 1, 20), LUA)
    assert ind.value is None and ind.confidence.level == "thap"


def test_lech_tien_do_nam_nong_thi_nhanh():
    sow, day = date(2020, 1, 1), date(2020, 2, 9)  # 40 days
    hot = temps(sow, day, 30.0, years=[(y, 27.0) for y in range(2010, 2020)])  # 20 versus 17 °C·day/day
    ind = progress_lag(hot, sow, day, LUA)
    # This year 40 × 20 = 800; a normal year needs 800 / 17 ≈ 47.06 → day 48 → 8 days ahead.
    assert ind.value == 8 and ind.unit == "ngày"
    assert ind.confidence.level == "vua" and "10 năm" in ind.confidence.reason


def test_lech_tien_do_nam_lanh_thi_cham_va_khong_nhin_truoc():
    sow, day = date(2020, 1, 1), date(2020, 2, 9)
    cold = temps(sow, day, 24.0, years=[(y, 27.0) for y in range(2010, 2020)])
    ind = progress_lag(cold, sow, day, LUA)
    assert ind.value < 0
    future = Series("T2M", "C", "test T2M", {**cold.values, date(2020, 2, 10): 40.0, date(2020, 2, 11): 40.0})
    assert progress_lag(future, sow, day, LUA) == ind


def test_lech_tien_do_khong_co_nam_truoc():
    sow, day = date(2020, 1, 1), date(2020, 2, 9)
    ind = progress_lag(temps(sow, day, 27.0), sow, day, LUA)
    assert ind.value is None and ind.confidence.level == "thap"


# ---------- Soil ledger ----------

def ndvi_cycles(start, gaps, *, wet=True):
    """NDVI series with one image every 10 days and start-of-season flooding: each season lasts 100 days (bare → green → bare), followed by [gap] fallow days."""
    ndvi, flood = {}, {}
    d = start
    for gap in gaps:
        for k, v in enumerate([0.2, 0.3, 0.5, 0.7, 0.8, 0.8, 0.75, 0.6, 0.4, 0.25]):
            ndvi[d + timedelta(days=10 * k)] = v
            if k == 0 and wet:
                flood[d + timedelta(days=10 * k)] = 1.0
            else:
                flood[d + timedelta(days=10 * k)] = 0.0
        d += timedelta(days=100 + gap)
    return Series("NDVI", "", "test NDVI", ndvi), Series("FLOOD_OPTICAL", "có/không", "test FLOOD", flood)


def test_dem_vu_lua_lien_nhau():
    ndvi, flood = ndvi_cycles(date(2016, 1, 1), [10] * 12)
    seasons = find_seasons(ndvi, date(2020, 12, 31), flood=flood)
    assert len(seasons) == 12 and all(s.rice for s in seasons)
    log = soil_log(ndvi, date(2020, 12, 31), flood=flood)
    assert log["consecutive_rice_seasons"].value == 12
    assert log["soil_rest_status"].value == "lam_lien_tuc_lau_nam"
    assert log["cash_crop_seasons_5y"].value == 0


def test_vu_cay_mau_cat_chuoi_lua():
    a_ndvi, a_flood = ndvi_cycles(date(2018, 1, 1), [10, 10])
    b_ndvi, b_flood = ndvi_cycles(date(2018, 8, 1), [80], wet=False)
    c_ndvi, c_flood = ndvi_cycles(date(2019, 3, 1), [10, 10])
    ndvi = Series("NDVI", "", "t", {**a_ndvi.values, **b_ndvi.values, **c_ndvi.values})
    flood = Series("FLOOD_OPTICAL", "có/không", "t", {**a_flood.values, **b_flood.values, **c_flood.values})
    # Radar on the same day as the start-of-season bare sighting: the rice season shows flooding (−23 dB), the cash-crop season does not (−16 dB).
    vh = Series(
        "VH", "dB", "t",
        {d: (-23.0 if flood.values[d] >= 0.5 else -16.0) for d, v in ndvi.values.items() if v <= 0.25},
    )
    log = soil_log(ndvi, date(2020, 1, 1), flood=flood, vh=vh)
    assert log["consecutive_rice_seasons"].value == 2
    assert log["cash_crop_seasons_5y"].value == 1
    assert log["soil_rest_status"].value == "nghi_du"


def test_so_dat_khong_nhin_truoc_va_thieu_anh():
    ndvi, flood = ndvi_cycles(date(2016, 1, 1), [10] * 6)
    day = date(2017, 1, 1)
    assert soil_log(ndvi, day, flood=flood) == soil_log(ndvi.until(day), day, flood=flood.until(day))
    empty = soil_log(Series("NDVI", "", "t", {}), day)
    assert empty["consecutive_rice_seasons"].value is None and empty["consecutive_rice_seasons"].confidence.level == "thap"


def test_khong_ro_ngap_thi_ha_do_tin_cay():
    ndvi, _ = ndvi_cycles(date(2016, 1, 1), [10] * 4)
    log = soil_log(ndvi, date(2017, 6, 1))
    assert log["consecutive_rice_seasons"].confidence.level == "thap"
    assert "không rõ có ngập nước" in log["consecutive_rice_seasons"].confidence.reason


# ---------- Small fields ----------

def grid(n_rows, n_cols, lat0=9.7245, lon0=106.2250):
    step_lat = 30 / 111_320
    step_lon = 30 / (111_320 * math.cos(math.radians(lat0)))
    return [{"lat": lat0 + i * step_lat, "lon": lon0 + j * step_lon} for i in range(n_rows) for j in range(n_cols)]


def test_o_khong_giap_bo():
    assert len(interior_cells(grid(3, 3))) == 1
    assert len(interior_cells(grid(5, 6))) == 12
    assert interior_cells(grid(1, 3)) == []


def test_thua_nho_lay_cum_ruong():
    small = {"grid": {"cell_size_m": 30, "cells": grid(3, 3)}, "area_ha": 0.27}
    ind, _ = measure_scope(small)
    assert ind.value == "cum_ruong" and check_label(ind) == CHECK_BY_CLUSTER
    big = {"grid": {"cell_size_m": 30, "cells": grid(8, 8)}, "area_ha": 0.58}
    ind, clean = measure_scope(big)
    assert ind.value == "thua" and len(clean) == 36 and check_label(ind) == CHECK_BY_FIELD


def test_thua_du_lon_nhung_it_o_sach():
    thin = {"grid": {"cell_size_m": 30, "cells": grid(2, 40)}, "area_ha": 0.72}
    ind, clean = measure_scope(thin)
    assert ind.value == "cum_ruong" and clean == [] and "không giáp bờ" in ind.confidence.reason


class FakeStack:
    def __init__(self, layers, shape, px=30.0):
        self.layers, self.shape, self._px = layers, shape, px

    def pixel_size_m(self):
        return self._px


def test_cum_ruong_chi_lay_diem_anh_cung_duong_do_xanh():
    days = [date(2019, 1, 1) + timedelta(days=16 * i) for i in range(10)]
    base = np.array([0.2, 0.4, 0.7, 0.8, 0.6, 0.3, 0.2, 0.5, 0.8, 0.4])
    layers = {}
    for k, d in enumerate(days):
        arr = np.full((21, 21), base[k])
        arr[:, 13:] = 0.9 - base[k]  # east side: fields on another calendar
        layers[d] = (arr, np.ones((21, 21), dtype=bool))
    cl = cluster_pixels(FakeStack(layers, (21, 21)), [(10, 10)])
    assert (10, 10) in cl and (10, 12) in cl
    assert all(c < 13 for _, c in cl)


def test_ruong_xung_quanh_con_ngap():
    day = date(2020, 1, 20)
    wet = np.full((41, 41), -0.3)
    wet[:20, :] = 0.3  # northern half still has water
    later = np.full((41, 41), 0.5)
    ones = np.ones((41, 41), dtype=bool)
    stack = FakeStack({date(2020, 1, 15): (wet, ones), date(2020, 1, 25): (later, ones)}, (41, 41))
    ind = surrounding_flooded(stack, (20, 20), day)
    assert 40 <= ind.value <= 55 and ind.unit == "%"
    assert "15/1/2020" in ind.confidence.reason  # the Jan 25 image is not used, it is after the computation date


def test_ruong_xung_quanh_anh_qua_cu():
    ones = np.ones((41, 41), dtype=bool)
    stack = FakeStack({date(2019, 10, 1): (np.zeros((41, 41)), ones)}, (41, 41))
    ind = surrounding_flooded(stack, (20, 20), date(2020, 1, 20))
    assert ind.value is None and ind.confidence.level == "thap"


# ---------- Flooding signs: Xiao rule, radar, MODIS gap filling ----------

from indices.soil_log import fill_gaps, optical_flood  # noqa: E402


def test_luat_xiao_va_zhao_evi_lswi():
    d1, d2, d3, d4 = date(2019, 9, 16), date(2019, 11, 12), date(2019, 11, 20), date(2019, 11, 25)
    # d1: real Tra Cu values on 2019-09-16 (EVI 0.105; LSWI 0.3017 → flooded).
    # d2: dense rice canopy (EVI > 0.35) despite high LSWI → not flooded.
    # d3: LSWI <= 0.05 → not flooded despite low EVI.
    # d4: LSWI + 0.05 < EVI → not flooded.
    evi = Series("EVI", "", "t", {d1: 0.105, d2: 0.55, d3: 0.08, d4: 0.25})
    lswi = Series("NDMI", "", "t", {d1: 0.3017, d2: 0.60, d3: 0.05, d4: 0.15})
    f = optical_flood(evi, lswi)
    assert f.values == {d1: 1.0, d2: 0.0, d3: 0.0, d4: 0.0}


def test_d2_tra_cu_luat_ngap_evi_bat_dung_3_lan_ruong_trong():
    import json
    import os
    from pathlib import Path

    import pytest

    pytest.importorskip("rasterio")
    from ingest import appeears

    data = Path(os.environ.get("FIELDMATE_DATA_DIR", Path(__file__).resolve().parents[1] / "data"))
    sat_dir = data / "raw" / "tra-cu" / "appeears-A"
    if not (sat_dir / "tra-cu-A5-hls-evi").exists():
        pytest.skip("không có dữ liệu HLS EVI thô của Trà Cú")

    field = json.loads((Path(__file__).resolve().parents[2] / "contracts" / "field.example.json").read_text(encoding="utf-8"))
    scope, clean = measure_scope(field)
    points = [(c["lat"], c["lon"]) for c in (clean or field["grid"]["cells"])]
    if scope.value == "cum_ruong":
        stack = appeears.read_stack(sat_dir, appeears.LAYERS["hls_s30_ndvi"], until=date(2020, 8, 31))
        if stack:
            from rasterio.transform import xy
            from rasterio.warp import transform as tr

            cluster = cluster_pixels(stack, [stack.rc_of(*p) for p in points])
            xs, ys = zip(*[xy(stack.transform, r, c) for r, c in cluster])
            lons, lats = tr(stack.crs, "EPSG:4326", list(xs), list(ys))
            points = list(zip(lats, lons))

    def merged(layer):
        parts = [appeears.read_layer(sat_dir, appeears.LAYERS[f"hls_{s}_{layer}"], points=points).until(date(2020, 8, 31)) for s in ("s30", "l30")]
        return appeears.merge(*[p for p in parts if p.values], name=layer.upper())

    flood = optical_flood(merged("evi"), merged("ndmi"))
    for d in (date(2019, 5, 11), date(2019, 9, 16), date(2020, 1, 6)):
        assert flood.values.get(d) == 1.0, d


def test_vu_lua_nhan_bang_luat_xiao():
    ndvi, _ = ndvi_cycles(date(2018, 1, 1), [10, 10, 10])
    evi = Series("EVI", "", "t", {d: (0.15 if v <= 0.25 else 0.55) for d, v in ndvi.values.items()})
    lswi = Series("NDMI", "", "t", {d: (0.35 if v <= 0.25 else 0.25) for d, v in ndvi.values.items()})
    flood = optical_flood(evi, lswi)
    seasons = find_seasons(ndvi, date(2019, 6, 1), flood=flood)
    assert seasons and all(s.rice for s in seasons)


def test_radar_tach_vu_bi_gop_vi_may():
    # Two seasons, but clouds hide the bare sighting in between: only optical images at the green stage.
    ndvi = Series("NDVI", "", "t", {
        date(2019, 1, 1): 0.2, date(2019, 2, 10): 0.8, date(2019, 3, 10): 0.8,
        date(2019, 5, 20): 0.8, date(2019, 6, 20): 0.8, date(2019, 8, 1): 0.2,
    })
    one = find_seasons(ndvi, date(2019, 9, 1))
    assert len(one) == 1
    vh = Series("VH", "dB", "t", {date(2019, 4, 15): -24.0, date(2019, 4, 21): -15.0})
    two = find_seasons(ndvi, date(2019, 9, 1), vh=vh)
    assert len(two) == 2
    assert two[0].rice is None  # no radar pass yet around the start of season 1: unknown
    assert two[1].rice is True  # radar sees the field flooded on Apr 15: a rice season
    assert two[0].end == date(2019, 4, 15)


def test_radar_khong_nhin_truoc():
    ndvi, _ = ndvi_cycles(date(2019, 1, 1), [10])
    vh = Series("VH", "dB", "t", {date(2019, 5, 1): -25.0})
    day = date(2019, 4, 20)
    assert find_seasons(ndvi, day, vh=vh) == find_seasons(ndvi, day)


def test_modis_chi_bu_vao_quang_hls_thieu_anh():
    hls = Series("NDVI", "", "hls", {date(2019, 1, 1): 0.3, date(2019, 1, 11): 0.5, date(2019, 4, 1): 0.6})
    modis = Series("NDVI", "", "modis", {date(2019, 1, 5): 0.9, date(2019, 2, 18): 0.7, date(2019, 3, 30): 0.4})
    out = fill_gaps(hls, modis)
    assert date(2019, 2, 18) in out.values  # inside the 80-day stretch without HLS
    assert date(2019, 1, 5) not in out.values  # HLS already has an image nearby
    assert date(2019, 3, 30) not in out.values  # less than 8 days from the Apr 1 HLS image
    assert out.values[date(2019, 1, 1)] == 0.3


def test_chi_anh_quang_hoc_khong_thay_nuoc_thi_khong_ket_luan_cay_mau():
    ndvi, flood = ndvi_cycles(date(2018, 1, 1), [10], wet=False)
    seasons = find_seasons(ndvi, date(2018, 6, 1), flood=flood)
    assert seasons and seasons[0].rice is None


def test_radar_thay_lua_xanh_khi_may_che_ca_mua():
    # Only optical images while the field is bare; clouds all season, radar sees dense rice (high VH).
    ndvi = Series("NDVI", "", "t", {date(2019, 5, 1): 0.2, date(2019, 9, 1): 0.2})
    vh = Series("VH", "dB", "t", {date(2019, 5, 20): -23.0, date(2019, 7, 1): -12.0, date(2019, 7, 20): -11.0})
    seasons = find_seasons(ndvi, date(2019, 10, 1), vh=vh)
    assert len(seasons) == 1 and seasons[0].rice is True


# ---------- Season events and sowing date from satellite ----------

from indices.soil_log import current_sow, season_events  # noqa: E402


def _two_seasons():
    ndvi, flood = ndvi_cycles(date(2019, 1, 1), [10, 10], wet=False)  # season 1: Jan 1 – Apr 1; season 2 from Apr 11
    vh = Series("VH", "dB", "t", {date(2019, 1, 1): -23.0, date(2019, 4, 11): -24.0})
    return ndvi, flood, vh


def test_moc_vu_ngap_xanh_gat_va_khong_nhin_truoc():
    ndvi, flood, vh = _two_seasons()
    day = date(2019, 6, 1)
    seasons = find_seasons(ndvi, day, flood=flood, vh=vh)
    ev = season_events(seasons, day)
    kinds = [(e["type"], e["date"]) for e in ev]
    assert ("flooded", "2019-01-01") in kinds and ("green_up", "2019-01-31") in kinds
    assert ("harvest", "2019-04-01") in kinds
    assert ("flooded", "2019-04-11") in kinds
    assert not any(e["type"] == "harvest" and e["date"] > "2019-06-01" for e in ev)  # season 2 is running
    assert all(e["date"] <= day.isoformat() for e in ev)
    radar = next(e for e in ev if e["type"] == "flooded" and e["date"] == "2019-01-01")
    assert radar["sources"] == ["NASA OPERA RTC-S1"] or radar["sources"] == ["NASA HLS"]


def test_moc_vu_dung_schema():
    import json

    import jsonschema

    from tests.test_contracts import CONTRACTS

    schema = json.loads((CONTRACTS / "daily-indices.schema.json").read_text(encoding="utf-8"))
    ndvi, flood, vh = _two_seasons()
    ev = season_events(find_seasons(ndvi, date(2019, 6, 1), flood=flood, vh=vh), date(2019, 6, 1))
    doc = {"schema_version": "0.1.0", "field_id": "x", "date": "2019-06-01", "data_as_of": {}, "indices": {}, "season_events": ev}
    jsonschema.validate(doc, schema)


def test_ngay_gieo_tu_ve_tinh():
    ndvi, flood, vh = _two_seasons()
    day = date(2019, 6, 1)
    sow, conf = current_sow(find_seasons(ndvi, day, flood=flood, vh=vh), day, vh=vh)
    assert sow == date(2019, 4, 11) and conf.level == "vua"


def test_ngay_gieo_khi_moi_cho_nuoc_chua_xanh():
    ndvi, flood = ndvi_cycles(date(2019, 1, 1), [10])  # season 1 harvested on Apr 1
    vh = Series("VH", "dB", "t", {date(2019, 4, 15): -24.0})
    day = date(2019, 4, 20)
    seasons = find_seasons(ndvi, day, flood=flood, vh=vh)
    assert not any(s.ongoing for s in seasons)
    sow, conf = current_sow(seasons, day, vh=vh)
    assert sow == date(2019, 4, 15) and "chưa lên" in conf.reason


def test_ruong_nghi_thi_khong_co_ngay_gieo():
    ndvi, flood = ndvi_cycles(date(2019, 1, 1), [10])
    day = date(2019, 6, 1)
    assert current_sow(find_seasons(ndvi, day, flood=flood), day) is None


def test_ngay_gieo_khong_nhay_khi_may_che_lau():
    """Season 7/2020: flooding seen on Jul 6 and Jul 12, then more than 50 cloudy days. The sowing date must stay Jul 6."""
    ndvi, flood = ndvi_cycles(date(2020, 1, 1), [10])  # the previous season was harvested on Apr 1
    vh = Series("VH", "dB", "t", {date(2020, 7, 6): -23.0, date(2020, 7, 12): -22.0})
    for day in (date(2020, 7, 20), date(2020, 8, 26), date(2020, 9, 30)):
        seasons = find_seasons(ndvi, day, flood=flood, vh=vh)
        sow, conf = current_sow(seasons, day, vh=vh)
        assert sow == date(2020, 7, 6), day
    assert "mây che" in conf.reason and conf.level == "thap"


# ---------- Sowing date when the first water sighting is too early; closing overdue seasons ----------

from indices.soil_log import close_overdue  # noqa: E402


def _he_thu_2019():
    """Like the Tra Cu field cluster in Summer–Autumn 2019: the May 11 image shows a bare field with water, radar sees flooding on Jun 6
    (dropped from the series for being close to the Jun 15 green image), green on Jun 15, then clouds."""
    ndvi = Series("NDVI", "", "t", {date(2019, 1, 1): 0.2, date(2019, 2, 1): 0.7, date(2019, 3, 1): 0.8, date(2019, 4, 21): 0.57,
                                    date(2019, 5, 11): 0.30, date(2019, 6, 15): 0.72, date(2019, 7, 10): 0.86})
    flood = Series("FLOOD_OPTICAL", "", "t", {date(2019, 1, 1): 1.0, date(2019, 5, 11): 1.0, date(2019, 6, 15): 0.0, date(2019, 7, 10): 0.0})
    vh = Series("VH", "dB", "t", {date(2019, 6, 6): -20.7, date(2019, 8, 29): -14.4, date(2019, 9, 16): -13.0})
    return ndvi, flood, vh


def test_ngay_gieo_lay_lan_cuoi_thay_ngap_khi_lan_dau_qua_som():
    ndvi, flood, vh = _he_thu_2019()
    for day in (date(2019, 6, 10), date(2019, 6, 15), date(2019, 7, 20)):  # before and after the green sighting: no jump
        sow, conf = current_sow(find_seasons(ndvi, day, flood=flood, vh=vh), day, flood=flood, vh=vh)
        assert sow == date(2019, 6, 6), day
    assert "11/05" in conf.reason and "làm đất" in conf.reason


def test_dong_vu_qua_han_khi_may_che():
    ndvi, flood, vh = _he_thu_2019()
    due = date(2019, 6, 6) + timedelta(days=95)  # 9/9
    # Day 106 (95 + 11): not closed yet.
    day = date(2019, 9, 20)
    seasons = close_overdue(find_seasons(ndvi, day, flood=flood, vh=vh), day, ndvi=ndvi, vh=vh, expected_length=95)
    assert seasons[-1].ongoing
    # Day 111 (> 95 + 15): closed, estimated harvest on the expected harvest date, low confidence, field fallow.
    day = date(2019, 9, 25)
    seasons = close_overdue(find_seasons(ndvi, day, flood=flood, vh=vh), day, ndvi=ndvi, vh=vh, expected_length=95)
    assert not seasons[-1].ongoing and seasons[-1].end == due
    harvest = [e for e in season_events(seasons, day) if e["type"] == "harvest" and e["date"] == due.isoformat()]
    assert harvest and harvest[0]["confidence"]["level"] == "thap"
    assert "mây che" in harvest[0]["confidence"]["reason"] and "radar vẫn thấy cây rậm" in harvest[0]["confidence"]["reason"]
    assert current_sow(seasons, day, flood=flood, vh=vh, expected_length=95) is None
    assert all(e["date"] <= day.isoformat() for e in season_events(seasons, day))


def test_khong_dong_vu_khi_co_anh_thay_cay_sau_ngay_gat_du_kien():
    ndvi, flood, vh = _he_thu_2019()
    ndvi = Series("NDVI", "", "t", {**ndvi.values, date(2019, 9, 15): 0.7})
    day = date(2019, 9, 25)
    seasons = close_overdue(find_seasons(ndvi, day, flood=flood, vh=vh), day, ndvi=ndvi, vh=vh, expected_length=95)
    assert seasons[-1].ongoing


def test_cho_nuoc_qua_han_ma_chua_thay_cay_thi_khong_con_la_vu_dang_chay():
    ndvi, flood = ndvi_cycles(date(2020, 1, 1), [10])
    vh = Series("VH", "dB", "t", {date(2020, 7, 6): -23.0})
    day = date(2020, 7, 6) + timedelta(days=111)
    seasons = find_seasons(ndvi, day, flood=flood, vh=vh)
    assert current_sow(seasons, day, vh=vh) is not None  # no season length given: unchanged behavior
    assert current_sow(seasons, day, vh=vh, expected_length=95) is None


def test_do_xanh_theo_tuan_trung_binh_anh_trong_tuan_va_cung_tuan_cac_nam_truoc():
    from datetime import date, timedelta

    from core.series import Series
    from indices.soil_log import weekly_greenness

    sow, day = date(2026, 8, 1), date(2026, 8, 20)
    vals = {date(2026, 8, 3): 0.30, date(2026, 8, 5): 0.40, date(2026, 8, 16): 0.60, date(2026, 8, 25): 0.9}  # Aug 25 is after the computation date
    vals.update({date(2025, 8, 2): 0.20, date(2024, 8, 4): 0.40})  # same week 1 in earlier years
    ndvi = Series("NDVI", "", "thử", vals)
    weekly = [{"week": w} for w in (1, 2, 3)]
    out = weekly_greenness(weekly, ndvi, sow, day)
    assert [w["ndvi"] for w in out] == [0.35, None, 0.6]
    assert out[0]["ndvi_normal"] == 0.3 and out[1]["ndvi_normal"] is None
    assert out[2]["week"] == 3  # keep the week's existing keys


def test_rice_streak_3_bat_lam_lien_tuc():
    ndvi, flood = ndvi_cycles(date(2019, 1, 1), [10, 10, 10])
    log = soil_log(ndvi, date(2019, 12, 5), flood=flood)
    assert log["consecutive_rice_seasons"].value == 3
    assert log["soil_rest_status"].value == "lam_lien_tuc"
