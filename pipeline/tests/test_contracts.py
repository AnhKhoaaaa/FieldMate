"""Contract sample files and pipeline output files must all match their schemas."""

import json
from datetime import date, timedelta
from pathlib import Path

import jsonschema

import run_day
from ingest import synthetic

CONTRACTS = Path(__file__).resolve().parents[2] / "contracts"


def load(name):
    return json.loads((CONTRACTS / name).read_text(encoding="utf-8"))


def test_file_mau_dung_schema():
    jsonschema.validate(load("daily-indices.example.json"), load("daily-indices.schema.json"))
    jsonschema.validate(load("plan-options.example.json"), load("plan-options.schema.json"))


WEB_SNAPSHOTS = CONTRACTS.parent / "web-fallback" / "data" / "snapshots.json"


def test_ban_chup_cho_web_dung_schema():
    """Sample files and the app's export for the web fallback (web-fallback/data/) all match the contracts."""
    schema = load("web-snapshot.schema.json")
    jsonschema.validate(load("web-snapshot.example.json"), schema)
    if WEB_SNAPSHOTS.exists():
        jsonschema.validate(json.loads(WEB_SNAPSHOTS.read_text(encoding="utf-8")), schema)


APP_CATALOG = CONTRACTS.parent / "app" / "assets" / "knowledge" / "catalog.json"


def _banned_in(text):
    import re

    if not APP_CATALOG.exists():
        import pytest

        pytest.skip("needs app/assets/knowledge/catalog.json from the app module")
    terms = json.loads(APP_CATALOG.read_text(encoding="utf-8"))["banned_terms"]
    return [t for t in terms if re.search(rf"(?<![^\W\d_]){re.escape(t)}(?![^\W\d_])", text, re.IGNORECASE)]


def test_ly_do_do_tin_cay_khong_co_chu_cam():
    """The app shows reasons to farmers as is (hard rule 9). Uses the same banned-word list as the app."""
    day = date(2026, 10, 1)
    doc = run_day.run(
        field=load("field.example.json"), day=day, crop="lua", sow=date(2026, 8, 27), season_length=95,
        table=synthetic.weather(date(2016, 1, 1), day), synthetic_data=True,
    )
    for key, ind in list(doc["indices"].items()) + list(load("daily-indices.example.json")["indices"].items()):
        assert _banned_in(ind["confidence"]["reason"]) == [], key


def test_file_pipeline_xuat_dung_schema():
    day = date(2026, 10, 1)
    doc = run_day.run(
        field=load("field.example.json"),
        day=day,
        crop="lua",
        sow=date(2026, 8, 27),
        season_length=95,
        table=synthetic.weather(date(2016, 1, 1), day),
        synthetic_data=True,
    )
    jsonschema.validate(doc, load("daily-indices.schema.json"))
    assert doc["season"]["day_in_season"] == 35 and doc["season"]["stage"] == "de_nhanh"
    assert "Dữ liệu giả" in doc["_note"]
    for ind in doc["indices"].values():
        assert set(ind) >= {"value", "unit", "confidence"}


def test_khoa_trung_ten_voi_file_mau_cung_kieu_va_don_vi():
    """Indicators exported by the pipeline that share a name with the sample file must have the same value type and unit: the app reads by the sample file.
    (Regression: `field_water` was exported as a string while the contract says boolean, so the app never enabled the water rule.)"""
    from indices.climate import soil_moisture_anomaly
    from indices.soil_log import Season, greenness, soil_log
    from indices.water import Obs, WET, field_water, flood_frequency
    from core.series import Series

    day = date(2020, 3, 1)
    sm = Series("SM", "", "t", {date(y, 2, 20) + timedelta(days=i): 0.3 for y in range(2016, 2021) for i in range(12)})
    nd = Series("NDVI", "", "t", {date(2019, 2, 25): 0.6, date(2020, 2, 25): 0.7})
    made = {
        "field_water": field_water([Obs(date(2020, 2, 28), WET, "radar")], day),
        "flood_frequency": flood_frequency([Obs(date(2019, m, 5), WET, "radar") for m in (8, 9, 10, 11)], [], day),
        "soil_moisture_anomaly": soil_moisture_anomaly(sm, day),
        "ndvi": greenness(nd, day),
    }
    made.update(soil_log(nd, day))
    example = load("daily-indices.example.json")["indices"]
    for key, ind in made.items():
        if key not in example or ind.value is None:
            continue
        want = example[key]
        assert ind.unit == want["unit"], key
        kinds = {bool: (bool,), int: (int,), float: (float, int), str: (str,)}[type(want["value"])]
        assert isinstance(ind.value, kinds) and not (isinstance(ind.value, bool) and not isinstance(want["value"], bool)), key
