"""Weekly series (weekly_series) on the real Tra Cu 2019–2020 demo package.

Checks the integration point: the weekly series runs to the last day with POWER data, like the weather indicators,
so the accumulated heat of the last week must equal the gdd indicator of the same day. Reads the committed package, no raw
NASA data needed."""

import json
from datetime import date
from pathlib import Path

import jsonschema

ROOT = Path(__file__).resolve().parents[2]
DAYS = sorted((ROOT / "pipeline" / "demo" / "goi" / "tra-cu-2019-2020" / "fields" / "thua-mau").glob("*.json"))
SCHEMA = json.loads((ROOT / "contracts" / "daily-indices.schema.json").read_text(encoding="utf-8"))


def _docs():
    return [json.loads(p.read_text(encoding="utf-8")) for p in DAYS]


def test_moi_ngay_cua_goi_that_dung_schema_moi():
    assert len(DAYS) == 366
    for doc in _docs():
        jsonschema.validate(doc, SCHEMA)
        assert doc["schema_version"] == "0.1.1"


def test_chuoi_tuan_toi_ngay_cuoi_power_co_so_va_khop_gdd():
    checked = 0
    for doc in _docs():
        season = doc.get("season", {})
        if "sow_date" not in season:
            continue
        weeks = doc["weekly_series"]
        sow = date.fromisoformat(season["sow_date"])
        as_of = date.fromisoformat(doc["data_as_of"]["nasa_power"])
        assert [w["week"] for w in weeks] == list(range(1, (as_of - sow).days // 7 + 2)), doc["date"]
        gdd = doc["indices"]["gdd"]["value"]
        if gdd is not None and weeks[-1]["gdd"] is not None:
            assert weeks[-1]["gdd"] == gdd, doc["date"]
            checked += 1
    assert checked > 200, "gói thật phải có đủ ngày trong vụ để so"


def test_ruong_dang_nghi_thi_khong_co_chuoi_tuan():
    fallow = [d for d in _docs() if "sow_date" not in d.get("season", {})]
    assert fallow, "năm demo có những đợt ruộng nghỉ giữa các vụ"
    assert all("weekly_series" not in d for d in fallow)
