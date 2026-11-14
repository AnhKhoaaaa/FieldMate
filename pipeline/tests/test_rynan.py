"""Mekong Rynan station readings (ingest/rynan.py) and how run_day.run uses them.

Station numbers here are test fixtures, not real readings."""

import json
from datetime import date

import pytest

import run_day
from ingest import rynan, synthetic

FIELD = json.loads((run_day.DEFAULT_FIELD).read_text(encoding="utf-8"))
LAT, LON = FIELD["centroid"]["lat"], FIELD["centroid"]["lon"]
UNITS = dict(rynan.UNITS)


def _station(readings, *, lat=LAT + 0.02, lon=LON, verified=True, max_age=3, max_km=15, units=None, name="cống thử"):
    return rynan.parse_station({
        "publisher": "Mekong Rynan",
        "verified": verified,
        "station": {"id": name, "name": name, "lat": lat, "lon": lon},
        "max_distance_km": max_km,
        "max_age_days": max_age,
        "units": UNITS if units is None else units,
        "readings": readings,
    })


R = [
    {"date": "2020-03-18", "salinity_canal": 3.2, "tide_level": 140, "ph_canal": 7.1, "ec_canal": 5.4, "bph_light_trap": 40},
    {"date": "2020-03-20", "salinity_canal": 4.1, "tide_level": 152},
    {"date": "2020-03-22", "salinity_canal": 6.0, "bph_light_trap": 900},
]


def test_doc_so_moi_nhat_toi_ngay_d_khong_nhin_truoc():
    st = (_station(R),)
    ind, last = rynan.indicators(LAT, LON, date(2020, 3, 20), st)
    assert ind["salinity_canal"].value == 4.1 and ind["salinity_canal"].unit == "‰"
    assert ind["tide_level"].value == 152
    # pH and the light trap were last measured on 18/3: 2 days old, still within max_age_days, lower confidence.
    assert ind["ph_canal"].value == 7.1 and ind["ph_canal"].confidence.level == "thap"
    assert ind["bph_light_trap"].value == 40  # the 900 of 22/3 is in the future
    assert ind["salinity_canal"].confidence.level == "vua" and "đo ngày 20/3/2020" in ind["salinity_canal"].confidence.reason
    assert last == date(2020, 3, 20)


def test_so_qua_cu_thi_trong_co_ly_do():
    ind, last = rynan.indicators(LAT, LON, date(2020, 3, 30), (_station(R),))
    assert all(i.value is None for i in ind.values()) and last is None
    assert "trong 3 ngày qua" in ind["salinity_canal"].confidence.reason


def test_khong_co_tram_gan_thi_du_5_chi_so_gia_tri_rong():
    far = _station(R, lat=LAT + 1.0)  # about 110 km away
    for stations in ((), (far,)):
        ind, last = rynan.indicators(LAT, LON, date(2020, 3, 20), stations)
        assert set(ind) == set(rynan.UNITS) and last is None
        for key, i in ind.items():
            assert i.value is None and i.unit == rynan.UNITS[key] and i.confidence.reason == rynan.NO_STATION


def test_chon_tram_gan_nhat():
    near = _station([{"date": "2020-03-20", "salinity_canal": 1.0}], lat=LAT + 0.01)
    far = _station([{"date": "2020-03-20", "salinity_canal": 9.0}], lat=LAT + 0.05, name="cống xa")
    ind, _ = rynan.indicators(LAT, LON, date(2020, 3, 20), (far, near))
    assert ind["salinity_canal"].value == 1.0 and "cống thử" in ind["salinity_canal"].confidence.reason


def test_so_chua_xac_minh_thi_tin_cay_thap():
    ind, _ = rynan.indicators(LAT, LON, date(2020, 3, 20), (_station(R, verified=False),))
    assert ind["salinity_canal"].confidence.level == "thap" and rynan.UNVERIFIED in ind["salinity_canal"].confidence.reason


def test_sai_don_vi_hoac_bien_la_thi_bao_loi():
    with pytest.raises(ValueError, match="đơn vị"):
        _station(R, units={**UNITS, "salinity_canal": "g/l"})
    with pytest.raises(ValueError, match="không biết"):
        _station([{"date": "2020-03-20", "do_duc": 3}])
    with pytest.raises(ValueError, match="chưa ghi đơn vị"):
        _station([{"date": "2020-03-20", "salinity_canal": 3}], units={})


def test_ly_do_khong_co_thuat_ngu():
    """Fresh, stale (null branch) and no-station reasons are all free of jargon."""
    st = (_station(R, verified=False),)
    reasons = []
    for day in (date(2020, 3, 20), date(2020, 3, 30)):
        reasons += [i.confidence.reason for i in rynan.indicators(LAT, LON, day, st)[0].values()]
    reasons += [i.confidence.reason for i in rynan.indicators(LAT, LON, date(2020, 3, 20), ())[0].values()]
    for reason in reasons:
        for term in ("EC", "pH", "BPH", "Rynan", "IoT"):
            assert term not in reason, (term, reason)


def test_kho_tri_thuc_khong_co_tram_thi_doc_rong():
    """Until Agronomy adds knowledge/local-sources/rynan-*.json, the shared loader returns no station (no made-up numbers)."""
    if any(rynan.SOURCES.glob("rynan-*.json")):
        pytest.skip("Nông học đã thêm file trạm")
    assert rynan.load_stations() == ()


def _write(folder, name, raw):
    (folder / name).write_text(json.dumps(raw, ensure_ascii=False), encoding="utf-8")


def test_file_tram_hong_thi_bo_qua_khong_lam_dung_ca_luot(tmp_path, capsys):
    good = {"station": {"id": "a", "name": "cống thử", "lat": LAT, "lon": LON}, "max_distance_km": 15, "max_age_days": 3,
            "verified": True, "units": UNITS, "readings": [{"date": "2020-03-20", "salinity_canal": 2.0}]}
    _write(tmp_path, "rynan-a.json", good)
    _write(tmp_path, "rynan-b.json", {k: v for k, v in good.items() if k != "max_age_days"})  # missing key
    _write(tmp_path, "rynan-c.json", {**good, "verified": "false"})  # a string, not a boolean
    (tmp_path / "rynan-d.json").write_text("{ hỏng", encoding="utf-8")
    stations = rynan.load_stations(tmp_path)
    assert [s.id for s in stations] == ["a"]
    err = capsys.readouterr().err
    assert all(f"rynan-{x}.json" in err for x in "bcd")


def test_fresh_days_cua_file_tram():
    ind, _ = rynan.indicators(LAT, LON, date(2020, 3, 20), (_station(R),))
    assert ind["ph_canal"].confidence.level == "thap"  # 2 days old, default FRESH_DAYS = 1
    st = rynan.parse_station({"station": {"id": "a", "name": "cống thử", "lat": LAT, "lon": LON}, "max_distance_km": 15,
                              "max_age_days": 3, "fresh_days": 2, "verified": True, "units": UNITS, "readings": R})
    assert rynan.indicators(LAT, LON, date(2020, 3, 20), (st,))[0]["ph_canal"].confidence.level == "vua"


def test_bay_den_chua_xac_minh_hay_cu_thi_khong_dung_de_bao_benh():
    fresh, _ = rynan.indicators(LAT, LON, date(2020, 3, 18), (_station(R),))
    unverified, _ = rynan.indicators(LAT, LON, date(2020, 3, 18), (_station(R, verified=False),))
    stale, _ = rynan.indicators(LAT, LON, date(2020, 3, 20), (_station(R),))  # last trap count is 2 days old
    assert run_day.trusted_value(fresh["bph_light_trap"]) == 40
    assert run_day.trusted_value(unverified["bph_light_trap"]) is None
    assert run_day.trusted_value(stale["bph_light_trap"]) is None
    assert unverified["bph_light_trap"].value == 40  # still shown, just not used to warn


def _run(day, stations):
    return run_day.run(
        field=FIELD, day=day, crop="lua", sow=date(2020, 1, 1), season_length=95,
        table=synthetic.weather(date(2010, 1, 1), day), synthetic_data=True, rynan_stations=stations,
    )


def test_run_xuat_chi_so_tram_va_ngay_so_lieu():
    doc = _run(date(2020, 3, 20), (_station(R),))
    idx = doc["indices"]
    for key in rynan.UNITS:
        assert {"value", "unit", "confidence"} <= set(idx[key])
    assert idx["salinity_canal"]["value"] == 4.1
    assert doc["data_as_of"]["mekong_rynan"] == "2020-03-20"


def test_run_khong_co_tram_thi_khong_ghi_ngay_so_lieu():
    doc = _run(date(2020, 3, 20), ())
    assert "mekong_rynan" not in doc["data_as_of"]
    assert doc["indices"]["salinity_canal"]["value"] is None
