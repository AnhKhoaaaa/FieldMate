"""365-day demo package: matches the contract and the no-look-ahead rule (hard rule 5)."""

import json
from dataclasses import replace
from datetime import date, timedelta
from pathlib import Path

import jsonschema

import run_day
from demo import build_year
from demo.build_year import Season, build
from ingest import synthetic

CONTRACTS = Path(__file__).resolve().parents[2] / "contracts"
FIELD = json.loads((CONTRACTS / "field.example.json").read_text(encoding="utf-8"))
START, END = date(2026, 9, 1), date(2026, 9, 20)
SEASONS = [Season("lua", date(2026, 8, 27), 95)]


def _schema(name):
    return json.loads((CONTRACTS / name).read_text(encoding="utf-8"))


def _table():
    return synthetic.weather(date(START.year - 10, 1, 1), END)


def _build(table, out):
    return build(field=FIELD, start=START, end=END, seasons=SEASONS, table=table, source="synthetic", out_dir=out)


def _day_files(out):
    folder = out / "fields" / FIELD["field_id"]
    return {p.name: p.read_text(encoding="utf-8") for p in sorted(folder.glob("*.json"))}


def test_file_mau_manifest_dung_schema():
    jsonschema.validate(_schema("demo-manifest.example.json"), _schema("demo-manifest.schema.json"))


def test_goi_demo_moi_ngay_mot_ban_dung_schema(tmp_path):
    manifest_path = _build(_table(), tmp_path)
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    jsonschema.validate(manifest, _schema("demo-manifest.schema.json"))
    assert manifest_path == tmp_path / "manifest.json"
    assert (manifest["start"], manifest["end"], manifest["days"]) == ("2026-09-01", "2026-09-20", 20)
    assert "Dữ liệu giả" in manifest["_note"]

    files = _day_files(tmp_path)
    assert list(files) == [f"{START + timedelta(days=i)}.json" for i in range(20)]  # no latest.json
    daily = _schema("daily-indices.schema.json")
    for name, text in files.items():
        doc = json.loads(text)
        jsonschema.validate(doc, daily)
        assert f"{doc['date']}.json" == name


def test_khong_nhin_truoc_sua_du_lieu_sau_ngay_d_thi_ban_ngay_d_khong_doi(tmp_path):
    cut = date(2026, 9, 10)
    table = _table()
    _build(table, tmp_path / "a")

    # Change all data after day D: 100 mm more rain, 5 °C hotter.
    changed = dict(table)
    for key, delta in {"PRECTOTCORR": 100.0, "T2M": 5.0, "T2M_MAX": 5.0, "T2M_MIN": 5.0}.items():
        s = table[key]
        changed[key] = replace(s, values={d: v + delta if d > cut else v for d, v in s.values.items()})
    _build(changed, tmp_path / "b")

    a, b = _day_files(tmp_path / "a"), _day_files(tmp_path / "b")
    for name in a:
        if date.fromisoformat(name[:10]) <= cut:
            assert a[name] == b[name], name
    # Days after D must change, otherwise this test checks nothing.
    assert a[f"{END}.json"] != b[f"{END}.json"]


def test_ban_trong_goi_trung_ban_chay_rieng_tung_ngay(tmp_path):
    """One engine (hard rule 6): the package spans two years, including January 1."""
    start, end = date(2026, 12, 25), date(2027, 1, 5)
    seasons = [Season("lua", date(2026, 12, 1), 95)]
    build(
        field=FIELD, start=start, end=end, seasons=seasons,
        table=synthetic.weather(date(start.year - 10, 1, 1), end), source="synthetic", out_dir=tmp_path / "goi",
    )
    pack = _day_files(tmp_path / "goi")
    for day in (start, date(2026, 12, 31), date(2027, 1, 2), end):
        one = run_day.main(["--date", day.isoformat(), "--sow-date", "2026-12-01", "--source", "synthetic", "--out", str(tmp_path / "le")])
        assert pack[f"{day}.json"] == one.read_text(encoding="utf-8"), day


def test_file_ngay_co_du_bao_thi_ghi_dung_ngay_phat_hanh(tmp_path):
    """Hard rule 5, second half: forecasts exactly as released on day D. The pipeline does not export forecasts yet,
    so the manifest has no place that uses observations plus noise."""
    manifest = json.loads(_build(_table(), tmp_path).read_text(encoding="utf-8"))
    for text in _day_files(tmp_path).values():
        doc = json.loads(text)
        if "forecast" in doc:
            assert doc["forecast"]["issued"] == doc["date"]
    assert manifest["forecast_substitutes"] == []


def test_dung_lai_thi_xoa_ban_ngay_ngoai_khoang_moi(tmp_path):
    table = _table()
    _build(table, tmp_path)
    (tmp_path / "fields" / FIELD["field_id"] / "latest.json").write_text("{}", encoding="utf-8")
    build(field=FIELD, start=START, end=date(2026, 9, 5), seasons=SEASONS, table=table, source="synthetic", out_dir=tmp_path)
    assert len(_day_files(tmp_path)) == 5


def test_nhieu_vu_moi_ngay_lay_vu_gieo_gan_nhat(tmp_path):
    seasons = [Season("lua", date(2026, 8, 27), 95), Season("lua", date(2026, 9, 15), 95)]
    build(field=FIELD, start=START, end=END, seasons=seasons, table=_table(), source="synthetic", out_dir=tmp_path)
    files = _day_files(tmp_path)
    assert json.loads(files["2026-09-14.json"])["season"]["sow_date"] == "2026-08-27"
    assert json.loads(files["2026-09-15.json"])["season"]["sow_date"] == "2026-09-15"
    assert json.loads(files["2026-09-15.json"])["season"]["day_in_season"] == 0


def test_lenh_chay_tai_du_lieu_mot_lan_cho_ca_khoang(tmp_path, monkeypatch):
    calls = []

    def fake_load(source, field, day, cache_dir, *, first_day=None, imerg_cache=None, smap_dir=None):
        calls.append((source, day, first_day))
        return synthetic.weather(first_day, day)

    monkeypatch.setattr(build_year, "load_table", fake_load)
    build_year.main(["--start", "2026-09-01", "--end", "2026-09-03", "--sow-date", "2026-08-27", "--out", str(tmp_path)])
    assert calls == [("synthetic", date(2026, 9, 3), date(2016, 1, 1))]
    assert len(_day_files(tmp_path)) == 3


REPO = Path(__file__).resolve().parents[2]
# The app copy is only checked once the app module is in the repo.
COMMITTED_PACKS = [p for p in (REPO / "pipeline" / "demo" / "goi" / "tra-cu-2019-2020", REPO / "app" / "assets" / "demo") if p.exists()]


def test_goi_demo_da_commit_khong_ngay_nao_qua_han():
    """No day of the committed demo package shows "day 127/95": past the season length + overdue_close_days the
    pipeline has closed the season (soil_log.close_overdue). The copy in app/assets/demo must match the one in pipeline."""
    from indices.rules import load_rules

    slack = load_rules()["seasons"]["overdue_close_days"]
    packs = []
    for root in COMMITTED_PACKS:
        files = sorted((root / "fields" / "thua-mau").glob("*.json"))
        assert len(files) == 366, root
        packs.append({f.name: f.read_bytes() for f in files})
        over = []
        for f in files:
            s = json.loads(f.read_text(encoding="utf-8")).get("season", {})
            if "day_in_season" in s and s["day_in_season"] > s["expected_length_days"] + slack:
                over.append((f.stem, s["day_in_season"]))
        assert not over, (root, over[:5], len(over))
    assert all(p == packs[0] for p in packs)
