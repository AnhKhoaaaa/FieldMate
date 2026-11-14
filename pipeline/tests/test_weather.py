from datetime import date, timedelta

import pytest

from core.series import Series
from indices.knowledge import load_crop
from indices.weather import et0_hargreaves, extraterrestrial_radiation, gdd, heat_days, rain_sum, water_deficit

LUA = load_crop("lua")


def series(var, start, values, unit="C"):
    return Series(var, unit, f"test {var}", {start + timedelta(days=i): v for i, v in enumerate(values)})


def test_bang_fao56_vi_du_8():
    # FAO-56, example 8: 20° South, September 3 → Ra = 32.2 MJ/m²/day.
    assert extraterrestrial_radiation(-20, date(2026, 9, 3)) == pytest.approx(32.2, abs=0.1)


def test_et0_tang_theo_bien_do_nhiet():
    d = date(2026, 4, 1)
    assert 0 < et0_hargreaves(30, 24, 27, 10, d) < et0_hargreaves(34, 22, 28, 10, d)


def test_ngung_mau_doc_tu_file_mau_co_nhan(tmp_path):
    # Without knowledge/crops/lua.json the sample file is read.
    mau = load_crop("lua", knowledge_dir=tmp_path)
    assert mau.from_sample is True
    assert mau.base_temp_c == 10
    assert mau.kc_at(0) == 1.05 and mau.kc_at(50) == 1.20
    assert mau.stage_at(35) == "de_nhanh"


def test_kho_cay_lua_co_nguon_cho_tung_truong():
    import json

    from indices.knowledge import KNOWLEDGE_DIR

    raw = json.loads((KNOWLEDGE_DIR / "lua.json").read_text(encoding="utf-8"))
    assert LUA.from_sample is False
    assert LUA.base_temp_c == 10 and LUA.heat_threshold_c == 35
    assert LUA.kc_at(0) == 1.05 and LUA.kc_at(50) == 1.20
    for field in ("base_temp", "kc_by_day", "heat_threshold", "stages", "stages_gdd"):
        assert raw[f"{field}_status"] in ("nguon", "nhom")
        assert raw[f"{field}_source"]
        if raw[f"{field}_status"] == "nhom":
            assert raw[f"{field}_calibrate"]
    assert set(LUA.team_fields) == {"stages", "stages_gdd"}


def test_gdd_tinh_tay():
    # Base 10 °C: 20, 21, 22 → 10 + 11 + 12 = 33.
    t = series("T2M", date(2026, 10, 1), [20, 21, 22])
    ind = gdd(t, date(2026, 10, 1), date(2026, 10, 3), LUA)
    assert ind.value == 33 and ind.unit == "°C·ngày"
    assert ind.confidence.level == "vua"


def test_gdd_thieu_ngay_thi_ha_do_tin_cay():
    t = Series("T2M", "C", "test", {date(2026, 10, 1): 20})
    assert gdd(t, date(2026, 10, 1), date(2026, 10, 10), LUA).confidence.level == "thap"


def test_khong_nhin_truoc():
    start = date(2026, 9, 1)
    past = [25.0] * 31
    full = series("T2M", start, past + [40.0] * 30)
    cut = series("T2M", start, past)
    day = date(2026, 10, 1)
    assert gdd(full, start, day, LUA) == gdd(cut, start, day, LUA)
    tx_full = series("T2M_MAX", start, [30.0] * 31 + [40.0] * 30)
    tx_cut = series("T2M_MAX", start, [30.0] * 31)
    assert heat_days(tx_full, start, day, LUA) == heat_days(tx_cut, start, day, LUA)


def test_mua_so_voi_moi_nam_tinh_tay():
    day = date(2026, 10, 10)
    values = {}
    for back, per_day in [(0, 1.0), (1, 4.0), (2, 6.0)]:
        end = day.replace(year=day.year - back)
        for i in range(10):
            values[end - timedelta(days=i)] = per_day
    ind = rain_sum(Series("PRECTOTCORR", "mm/day", "test", values), day, years=2)
    assert ind.value == 10            # 10 days × 1 mm
    assert ind.normal == 50           # (40 + 60) / 2
    assert ind.confidence.level == "vua" and "2 năm" in ind.confidence.reason


def test_mua_thieu_ngay_thi_khong_dat_so():
    ind = rain_sum(Series("PRECTOTCORR", "mm/day", "test", {date(2026, 10, 10): 5.0}), date(2026, 10, 10))
    assert ind.value is None and ind.confidence.level == "thap"


def test_ngay_nong_va_moi_nam():
    sow, day = date(2026, 4, 1), date(2026, 4, 10)
    values = {sow + timedelta(days=i): (36.0 if i < 3 else 30.0) for i in range(10)}
    last_year = {d.replace(year=2025): (36.0 if d.day == 1 else 30.0) for d in values}
    ind = heat_days(Series("T2M_MAX", "C", "test", {**values, **last_year}), sow, day, LUA, years=1)
    assert ind.value == 3 and ind.normal == 1


def test_thieu_hut_nuoc_khong_mua():
    sow, day = date(2026, 3, 1), date(2026, 3, 20)
    n = (day - sow).days + 1
    table = {
        "T2M": series("T2M", sow, [28.0] * n),
        "T2M_MAX": series("T2M_MAX", sow, [33.0] * n),
        "T2M_MIN": series("T2M_MIN", sow, [24.0] * n),
        "PRECTOTCORR": series("PRECTOTCORR", sow, [0.0] * n, "mm/day"),
    }
    expected = sum(
        et0_hargreaves(33, 24, 28, 10, day - timedelta(days=i)) * LUA.kc_at((day - timedelta(days=i) - sow).days)
        for i in range(7)
    )
    ind = water_deficit(table, 10, sow, day, LUA)
    assert ind.value == round(expected)
    rainy = dict(table, PRECTOTCORR=series("PRECTOTCORR", sow, [50.0] * n, "mm/day"))
    assert water_deficit(rainy, 10, sow, day, LUA).value == 0


def test_mua_thieu_2_ngay_cuoi_van_co_so():
    """POWER lags a few days: the window moves back to the last day with data, and the normal uses exactly that window."""
    day = date(2026, 11, 10)
    last = date(2026, 11, 8)
    values = {last - timedelta(days=i): 2.0 for i in range(10)}
    values.update({last.replace(year=2025) - timedelta(days=i): 3.0 for i in range(10)})
    # Heavy rain on Nov 9–10, 2025: it must not enter the normal because this year's window stops on Nov 8.
    values[date(2025, 11, 9)] = 100.0
    values[date(2025, 11, 10)] = 100.0
    ind = rain_sum(Series("PRECTOTCORR", "mm/day", "test", values), day, years=1)
    assert ind.value == 20 and ind.normal == 30
    assert "tính tới ngày 8/11" in ind.confidence.reason and "2 ngày gần nhất chưa có số" in ind.confidence.reason


def test_mua_tre_qua_lau_thi_khong_dat_so():
    values = {date(2026, 10, 20) - timedelta(days=i): 1.0 for i in range(10)}
    ind = rain_sum(Series("PRECTOTCORR", "mm/day", "test", values), date(2026, 11, 10))
    assert ind.value is None and ind.confidence.level == "thap"


def test_mua_tre_van_khong_nhin_truoc():
    day = date(2026, 11, 10)
    base = {date(2026, 11, 8) - timedelta(days=i): 2.0 for i in range(10)}
    future = {**base, date(2026, 11, 11): 50.0, date(2026, 11, 12): 50.0}
    a = rain_sum(Series("PRECTOTCORR", "mm/day", "test", base), day)
    b = rain_sum(Series("PRECTOTCORR", "mm/day", "test", future), day)
    assert a == b


def test_thieu_hut_nuoc_va_ngay_nong_khi_tre_3_ngay():
    sow, day = date(2026, 3, 1), date(2026, 3, 20)
    n = (day - sow).days + 1 - 3  # the last 3 days have no data yet
    table = {
        "T2M": series("T2M", sow, [28.0] * n),
        "T2M_MAX": series("T2M_MAX", sow, [36.0] * n),
        "T2M_MIN": series("T2M_MIN", sow, [24.0] * n),
        "PRECTOTCORR": series("PRECTOTCORR", sow, [0.0] * n, "mm/day"),
    }
    wd = water_deficit(table, 10, sow, day, LUA)
    assert wd.value is not None and "3 ngày gần nhất chưa có số" in wd.confidence.reason
    hd = heat_days(table["T2M_MAX"], sow, day, LUA)
    assert hd.value == n and "3 ngày gần nhất chưa có số" in hd.confidence.reason


def test_gdd_dau_vu_tre_3_ngay_van_tin_vua():
    """Early season, 10 days, POWER lagging 3 days: this used to miss 30% of the days and give low confidence."""
    sow, day = date(2026, 11, 1), date(2026, 11, 10)
    t = series("T2M", sow, [27.0] * 7)  # data up to Nov 7
    ind = gdd(t, sow, day, LUA)
    assert ind.value == 7 * 17 and ind.confidence.level == "vua"
    assert "tính tới ngày 7/11, 3 ngày gần nhất chưa có số" in ind.confidence.reason


def test_gdd_tre_qua_lau_thi_khong_dat_so():
    sow = date(2026, 10, 1)
    t = series("T2M", sow, [27.0] * 10)
    ind = gdd(t, sow, date(2026, 11, 10), LUA)
    assert ind.value is None and ind.confidence.level == "thap"


def test_du_lieu_gia_ghi_ro_la_gia_khong_nhan_la_so_do():
    from ingest import synthetic

    table = synthetic.weather(date(2026, 8, 1), date(2026, 10, 1))
    sow, day = date(2026, 8, 27), date(2026, 10, 1)
    reasons = [
        gdd(table["T2M"], sow, day, LUA).confidence.reason,
        heat_days(table["T2M_MAX"], sow, day, LUA, years=0).confidence.reason,
        water_deficit(table, 10, sow, day, LUA).confidence.reason,
    ]
    for r in reasons:
        assert "giả" in r and "NASA" not in r and "ô lưới" not in r, r
    real = series("T2M", sow, [28.0] * 36)
    assert "giả" not in gdd(real, sow, day, LUA).confidence.reason


def test_chuoi_theo_tuan_tinh_tay_va_tuan_cuoi_chua_du_ngay():
    from indices.weather import weekly_series

    sow, day = date(2026, 8, 27), date(2026, 9, 10)  # 15 days: 2 full weeks and 1 day of week 3
    start = date(2016, 1, 1)
    n = (day - start).days + 1
    table = {
        "PRECTOTCORR": series("PRECTOTCORR", start, [2.0] * n, unit="mm/day"),
        "T2M": series("T2M", start, [30.0] * n),
    }
    rows = weekly_series(table, sow, day, LUA, years=3)
    assert [r["week"] for r in rows] == [1, 2, 3]
    # Rain 2 mm/day: a full week is 14 mm, the last week has only 1 day so 2 mm; the normal uses exactly as many days.
    assert [r["rain_mm"] for r in rows] == [14, 14, 2]
    assert [r["rain_normal_mm"] for r in rows] == [14, 14, 2]
    # Temperature 30 °C, base 10 °C: 20 degree-days per day, accumulated from sowing.
    assert [r["gdd"] for r in rows] == [140, 280, 300]
    assert rows[-1]["gdd_normal"] == 300


def test_chuoi_theo_tuan_khong_nhin_truoc_va_thieu_so_thi_de_trong():
    from indices.weather import weekly_series

    sow = date(2026, 8, 27)
    table = {
        "PRECTOTCORR": series("PRECTOTCORR", sow, [5.0] * 30, unit="mm/day"),
        "T2M": series("T2M", sow, [30.0] * 30),
    }
    rows = weekly_series(table, sow, sow + timedelta(days=6), LUA)
    assert len(rows) == 1, "chỉ tới ngày tính, không thêm tuần của tương lai"
    assert rows[0]["rain_mm"] == 35
    assert rows[0]["rain_normal_mm"] is None, "không có năm trước thì không có số mọi năm"
    assert weekly_series(table, sow, sow - timedelta(days=1), LUA) == []
