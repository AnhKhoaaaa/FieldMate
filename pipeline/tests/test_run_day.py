import json

import run_day


def test_chay_mot_ngay_ghi_ban_cua_ngay_va_latest(tmp_path):
    path = run_day.main(["--date", "2026-10-01", "--sow-date", "2026-08-27", "--source", "synthetic", "--out", str(tmp_path)])
    folder = tmp_path / "fields" / "thua-mau"
    assert path == folder / "2026-10-01.json"
    assert (folder / "latest.json").read_text(encoding="utf-8") == path.read_text(encoding="utf-8")
    doc = json.loads(path.read_text(encoding="utf-8"))
    assert doc["date"] == "2026-10-01"
    assert doc["data_as_of"]["nasa_power"] == "2026-10-01"


def test_khong_ngay_gieo_va_khong_anh_ve_tinh_thi_bao_loi():
    import pytest
    from datetime import date

    from ingest import synthetic

    field = json.loads((run_day.DEFAULT_FIELD).read_text(encoding="utf-8"))
    with pytest.raises(ValueError):
        run_day.run(field=field, day=date(2026, 10, 1), crop="lua", sow=None, season_length=95,
                    table=synthetic.weather(date(2016, 1, 1), date(2026, 10, 1)), synthetic_data=True)


def test_mua_chi_lay_tu_power_ke_ca_khi_co_imerg(tmp_path):
    """Every rain indicator comes from POWER, so the demo and the live app compute it the same way."""
    from datetime import date, timedelta

    from core.series import Series
    from ingest import synthetic

    day = date(2020, 1, 20)
    table = synthetic.weather(date(2010, 1, 1), day)
    table["PRECIP_IMERG"] = Series("PRECIP_IMERG", "mm/day", "NASA GPM IMERG Final precipitation",
                                   {day - timedelta(days=i): 5.0 for i in range(3650)})
    table["PRECIP_IMERG_CLIM"] = table["PRECIP_IMERG"]
    field = json.loads((run_day.DEFAULT_FIELD).read_text(encoding="utf-8"))
    doc = run_day.run(field=field, day=day, crop="lua", sow=date(2019, 12, 1), season_length=95, table=table, synthetic_data=True)
    power_src = [table["PRECTOTCORR"].source]
    for key in ("rain_10d", "rain_onset", "rain_onset_lag_days", "rain_onset_15d_prob"):
        assert doc["indices"][key]["sources"] == power_src, key
    assert "nasa_imerg" not in doc["data_as_of"]
    without = {k: v for k, v in table.items() if not k.startswith("PRECIP_IMERG")}
    same = run_day.run(field=field, day=day, crop="lua", sow=date(2019, 12, 1), season_length=95, table=without, synthetic_data=True)
    assert doc["indices"] == same["indices"] and doc["weekly_series"] == same["weekly_series"]


def test_nguon_tre_vai_ngay_thi_tinh_toi_ngay_moi_nhat_co_so(tmp_path):
    """POWER lags a few days: indicators still have values, data_as_of records the data date, date stays the computation date."""
    from datetime import date

    from ingest import synthetic

    day, lag_day = date(2026, 10, 10), date(2026, 10, 7)
    table = {k: s.until(lag_day) for k, s in synthetic.weather(date(2016, 1, 1), day).items()}
    field = json.loads(run_day.DEFAULT_FIELD.read_text(encoding="utf-8"))
    doc = run_day.run(field=field, day=day, crop="lua", sow=date(2026, 8, 27), season_length=95, table=table, synthetic_data=True)
    assert doc["date"] == "2026-10-10"
    assert doc["data_as_of"] == {"nasa_power": "2026-10-07"}
    assert doc["season"]["day_in_season"] == 44
    assert doc["indices"]["rain_10d"]["value"] is not None
    assert doc["indices"]["water_deficit_7d"]["value"] is not None

    same = run_day.run(field=field, day=lag_day, crop="lua", sow=date(2026, 8, 27), season_length=95, table=table, synthetic_data=True)
    # Numbers identical to a run on the day the data exists; the reason sentence adds the date the numbers run to.
    assert {k: v["value"] for k, v in doc["indices"].items()} == {k: v["value"] for k, v in same["indices"].items()}
    assert "tính tới ngày 7/10, 3 ngày gần nhất chưa có số" in doc["indices"]["rain_10d"]["confidence"]["reason"]
    assert doc["weekly_series"] == same["weekly_series"]
