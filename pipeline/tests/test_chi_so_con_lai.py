"""Field water, flooding/draining events, flood frequency, rainy season, climate baseline, soil moisture, ECOSTRESS, L30 merge."""

from datetime import date, timedelta
from types import SimpleNamespace

import numpy as np

import run_day
from core.series import Confidence, Indicator, Series
from indices.climate import onset_of_year, rain_onset, soil_moisture_anomaly
from indices.ecostress import confirm_deficit, upland_water_stress
from indices.soil_log import Season
from indices.water import CANOPY, DRY, WET, Obs, field_water, flood_frequency, observations, water_events


def s(name, vals):
    return Series(name, "", f"test {name}", dict(sorted(vals.items())))


# ---------- Classifying satellite observations ----------

def test_xep_loai_luot_ve_tinh():
    d = date(2020, 1, 1)
    flood = s("F", {d: 1.0, d + timedelta(days=20): 0.0, d + timedelta(days=40): 0.0})
    ndvi = s("NDVI", {d: 0.2, d + timedelta(days=20): 0.4, d + timedelta(days=40): 0.85})
    vh = s("VH", {d + timedelta(days=3): -12.0, d + timedelta(days=60): -22.0, d + timedelta(days=80): -16.0, d + timedelta(days=100): -11.0})
    obs = observations(d + timedelta(days=100), ndvi=ndvi, flood=flood, vh=vh)
    got = [(o.day - d).days for o in obs], [o.state for o in obs], [o.by for o in obs]
    # Radar pass on day 3 right next to an optical image on day 0: trust the optical image, drop the radar.
    assert got[0] == [0, 20, 40, 60, 80, 100]
    assert got[1] == [WET, DRY, CANOPY, WET, DRY, CANOPY]
    assert got[2] == ["anh", "anh", "anh", "radar", "radar", "radar"]


def test_xep_loai_khong_nhin_truoc():
    d = date(2020, 1, 1)
    vh = s("VH", {d: -22.0, d + timedelta(days=12): -16.0})
    assert observations(d + timedelta(days=5), ndvi=None, flood=None, vh=vh) == [Obs(d, WET, "radar")]


# ---------- Field water ----------

def test_nuoc_tren_ruong():
    d = date(2020, 3, 1)
    obs = [Obs(d, WET, "radar"), Obs(d + timedelta(days=12), DRY, "anh")]
    ind = field_water(obs, d + timedelta(days=5))
    assert ind.value is True and ind.confidence.level == "vua" and "radar" in ind.confidence.reason
    ind = field_water(obs, d + timedelta(days=14))
    assert ind.value is False and "1/3" not in ind.confidence.reason and "13/3/2020" in ind.confidence.reason
    # Images older than fresh_days give low confidence; older than max_age_days give no number.
    assert field_water(obs, d + timedelta(days=30)).confidence.level == "thap"
    assert field_water(obs, d + timedelta(days=60)).value is None


def test_nuoc_tren_ruong_lua_giao_tan_thi_khong_biet():
    d = date(2020, 3, 1)
    ind = field_water([Obs(d, WET, "anh"), Obs(d + timedelta(days=5), CANOPY, "anh")], d + timedelta(days=6))
    assert ind.value is None and "giao tán" in ind.confidence.reason


def test_nuoc_tren_ruong_chua_co_anh():
    assert field_water([], date(2020, 1, 1)).value is None


# ---------- Flooding / draining events ----------

def _season(start, end, rice=True, flood_date=None, ongoing=False):
    return Season(start, start + timedelta(days=40), end, rice, False, start + timedelta(days=15), flood_date, "anh", ongoing)


def test_moc_cho_nuoc_rut_nuoc():
    d0 = date(2020, 1, 6)
    seasons = [_season(d0, date(2020, 4, 30), flood_date=d0)]
    obs = [
        Obs(d0, WET, "anh"),  # start-of-season flooding: the flooded event, no water_up
        Obs(date(2020, 1, 16), DRY, "anh"),  # drained for sowing
        Obs(date(2020, 1, 28), WET, "radar"),  # flooded again
        Obs(date(2020, 2, 20), CANOPY, "anh"),  # closed canopy: skipped
        Obs(date(2020, 3, 30), DRY, "radar"),  # drained, previous observation far away
    ]
    ev = water_events(obs, seasons, date(2020, 4, 10))
    assert [(e["type"], e["date"]) for e in ev] == [("water_down", "2020-01-16"), ("water_up", "2020-01-28"), ("water_down", "2020-03-30")]
    assert ev[0]["confidence"]["level"] == "vua" and ev[2]["confidence"]["level"] == "thap"
    assert ev[1]["sources"] == ["NASA HLS", "NASA OPERA RTC-S1"]
    # No look-ahead: on Jan 20 there is only the Jan 16 draining event.
    assert [e["date"] for e in water_events(obs, seasons, date(2020, 1, 20))] == ["2020-01-16"]


def test_moc_nuoc_chi_cho_vu_lua():
    d0 = date(2020, 1, 6)
    obs = [Obs(d0, DRY, "anh"), Obs(date(2020, 1, 20), WET, "anh"), Obs(date(2020, 2, 5), DRY, "anh")]
    assert water_events(obs, [_season(d0, date(2020, 3, 30), rice=False)], date(2020, 3, 1)) == []
    # Rice season whose first water sighting is not on the flooded date: still no water_up for that first sighting.
    ev = water_events(obs, [_season(d0, date(2020, 3, 30))], date(2020, 3, 1))
    assert [e["type"] for e in ev] == ["water_down"]


def test_moc_nuoc_hop_dong():
    """New events are within the `season_events.type` enum of contracts/daily-indices.schema.json."""
    import json
    from pathlib import Path

    schema = json.loads((Path(__file__).resolve().parents[2] / "contracts" / "daily-indices.schema.json").read_text(encoding="utf-8"))
    enum = schema["properties"]["season_events"]["items"]["properties"]["type"]["enum"]
    assert {"water_up", "water_down"} <= set(enum)


# ---------- Flood frequency ----------

def test_tan_suat_ngap():
    obs, seasons = [], []
    for y in (2016, 2017, 2018, 2019):
        for m in (8, 9, 10, 11):
            wet = y in (2017, 2019) and m in (9, 10)  # flooded twice outside a season in 2017 and 2019
            obs.append(Obs(date(y, m, 10), WET if wet else DRY, "radar"))
    # In 2019 the flooded observations fall inside a rice season: not counted.
    seasons.append(_season(date(2019, 9, 1), date(2019, 12, 20)))
    ind = flood_frequency(obs, seasons, date(2020, 1, 15))
    assert ind.value == 0.25 and ind.unit == "" and ind.confidence.level == "thap"
    assert "1 trong 4 mùa lũ (2016–2019)" in ind.confidence.reason
    # This year's flood season is not over, so this year is not counted yet.
    assert flood_frequency(obs, seasons, date(2019, 10, 1)).confidence.reason.count("2016–2018") == 1


def test_tan_suat_ngap_thieu_anh():
    assert flood_frequency([Obs(date(2019, 9, 1), WET, "anh")], [], date(2020, 1, 1)).value is None


# ---------- Rainy season and climate baseline ----------

def rain_years(onsets, last_day):
    """0 mm of rain every day, except the onset day > 5 mm and 60 mm over the next 10 days (meets the Southern Hydro-Met criterion)."""
    vals = {}
    d = date(min(onsets) if onsets else last_day.year, 1, 1)
    while d <= last_day:
        vals[d] = 0.0
        d += timedelta(days=1)
    for y, on in onsets.items():
        if on is None:
            continue
        if on <= last_day:
            vals[on] = 8.0
        for i in range(1, 11):
            x = on + timedelta(days=i)
            if x <= last_day:
                vals[x] = 6.0
    return s("RAIN", vals)


def test_ngay_vao_mua_mua():
    rain = rain_years({2019: date(2019, 5, 10)}, date(2019, 9, 30))
    assert onset_of_year(rain, 2019, date(2019, 9, 30)) == date(2019, 5, 10)
    assert onset_of_year(rain, 2019, date(2019, 5, 19)) is None  # not enough of the next 10 days without looking ahead
    assert onset_of_year(rain, 2019, date(2019, 5, 20)) == date(2019, 5, 10)
    # A 6-day dry spell in a row (> 5 days) does not count.
    broken = {d: 0.0 for d in rain.values}
    broken[date(2019, 5, 10)] = 10.0
    for i in (1, 8, 9, 10):
        broken[date(2019, 5, 10) + timedelta(days=i)] = 15.0  # 4 rainy days and a 6-day dry spell (days 2..7)
    assert onset_of_year(s("RAIN", broken), 2019, date(2019, 9, 30)) is None


def test_ngay_vao_mua_mua_so_moi_nam_va_xac_suat():
    onsets = {y: date(y, 5, 1) + timedelta(days=(y % 4) * 10) for y in range(2005, 2020)}  # 1/5, 11/5, 21/5, 31/5
    onsets[2020] = date(2020, 6, 15)
    rain = rain_years(onsets, date(2020, 8, 1))
    out = rain_onset(rain, date(2020, 8, 1))
    assert out["rain_onset"].value == "2020-06-15"
    assert out["rain_onset_lag_days"].value > 20  # later than normal
    assert "15 năm" in out["rain_onset_lag_days"].confidence.reason
    assert out["rain_onset_15d_prob"].value is None
    # May 20: no onset this year yet. Earlier years without onset by May 20: 8 years started on May 21 or May 31, all within 15 days.
    early = rain_onset(rain, date(2020, 5, 20))
    assert early["rain_onset"].value is None
    assert early["rain_onset_15d_prob"].value == 100
    assert "trong 8 năm" in early["rain_onset_15d_prob"].confidence.reason


def test_mua_mua_truoc_thang_4():
    out = rain_onset(rain_years({2019: date(2019, 5, 1)}, date(2020, 2, 1)), date(2020, 2, 1))
    assert out["rain_onset"].value is None and "chưa tới mùa mưa" in out["rain_onset"].confidence.reason


# ---------- Soil moisture ----------

def test_di_thuong_am_dat():
    vals = {}
    for y in range(2015, 2020):
        for i in range(30):
            vals[date(y, 3, 1) + timedelta(days=i)] = 0.30
    for i in range(30):
        vals[date(2020, 3, 1) + timedelta(days=i)] = 0.25
    ind = soil_moisture_anomaly(s("SM", vals), date(2020, 3, 20))
    assert ind.value == -17 and ind.unit == "%" and ind.normal is None and ind.confidence.level == "thap"  # (0,25 − 0,30) / 0,30
    assert "5 năm" in ind.confidence.reason and "9 km" in ind.confidence.reason


def test_di_thuong_am_dat_khong_co_nam_truoc():
    vals = {date(2020, 3, 1) + timedelta(days=i): 0.2 for i in range(20)}
    assert soil_moisture_anomaly(s("SM", vals), date(2020, 3, 15)).value is None


# ---------- ECOSTRESS ----------

def test_stress_cay_mau():
    esi = s("ESI", {date(2019, 2, 10): 0.8, date(2020, 2, 12): 0.42})
    assert upland_water_stress(esi, date(2020, 2, 20), rice=True).value is None
    ind = upland_water_stress(esi, date(2020, 2, 20), rice=False)
    assert ind.value == 0.42 and ind.normal == 0.8
    assert upland_water_stress(esi, date(2020, 4, 1), rice=False).value is None  # old image


def test_thieu_hut_nuoc_co_anh_nhiet_thi_tin_cay_cao():
    esi = s("ESI", {date(2020, 2, 12): 0.42})
    deficit = Indicator(12, "mm", Confidence("vua", "ước tính từ nắng, nhiệt và mưa của cả vùng; chưa có ảnh nhiệt trời quang"), ("POWER",))
    up = confirm_deficit(deficit, esi, date(2020, 2, 15), rice=False)
    assert up.confidence.level == "cao" and "12/2/2020" in up.confidence.reason and "chưa có ảnh" not in up.confidence.reason
    assert confirm_deficit(deficit, esi, date(2020, 2, 15), rice=True) == deficit
    assert confirm_deficit(deficit, esi, date(2020, 5, 1), rice=False) == deficit


# ---------- Merging HLS L30 into the surrounding-field image stack ----------

class FakeStack(SimpleNamespace):
    pass


def test_gop_l30_vao_chong_anh_ngap():
    shape = (2, 2)
    ok = np.ones(shape, dtype=bool)
    half = np.array([[True, False], [True, False]])
    d1, d2, d3 = date(2020, 1, 1), date(2020, 1, 5), date(2020, 1, 9)
    data = {
        "hls_s30_evi": {d1: (np.full(shape, 0.3), ok), d2: (np.full(shape, 0.3), half)},
        "hls_s30_ndmi": {d1: (np.full(shape, 0.1), ok), d2: (np.full(shape, 0.1), half)},
        "hls_l30_evi": {d2: (np.full(shape, 0.2), ok), d3: (np.full(shape, 0.5), ok)},  # d3 EVI > 0.35 → not flooded
        "hls_l30_ndmi": {d2: (np.full(shape, 0.2), ok), d3: (np.full(shape, 0.6), ok)},
    }

    def read_stack(_folder, spec, until=None):
        layers = {d: v for d, v in data[spec].items() if until is None or d <= until}
        return FakeStack(layers=layers, shape=shape, transform="T", crs="C")

    fake = SimpleNamespace(LAYERS={k: k for k in data}, read_stack=read_stack, Stack=lambda layers, transform, crs, shape: FakeStack(layers=layers, shape=shape, transform=transform, crs=crs))
    st = run_day._flood_stack(fake, None, d3)
    assert list(st.layers) == [d1, d2, d3]
    v2, ok2 = st.layers[d2]
    # Left column clear in both: mean (−0.15 + 0.05) / 2; right column clear in L30 only: 0.05.
    assert np.allclose(v2[:, 0], -0.05) and np.allclose(v2[:, 1], 0.05) and ok2.all()
    assert (st.layers[d3][0] < 0).all()
    assert list(run_day._flood_stack(fake, None, d2).layers) == [d1, d2]  # no look-ahead


def test_moc_nuoc_khong_lay_luot_o_ngay_gat():
    """The observation on the season's end date is the first bare-field sighting after harvest and belongs to the start of the next season (seen on 2019-09-16 at Tra Cu)."""
    old = _season(date(2019, 5, 11), date(2019, 9, 16), flood_date=date(2019, 5, 11))
    new = _season(date(2019, 9, 16), date(2020, 1, 1), flood_date=date(2019, 9, 16))
    obs = [Obs(date(2019, 5, 11), WET, "anh"), Obs(date(2019, 8, 20), DRY, "radar"), Obs(date(2019, 9, 16), WET, "anh")]
    ev = water_events(obs, [old, new], date(2019, 9, 20))
    assert [(e["type"], e["date"]) for e in ev] == [("water_down", "2019-08-20")]
