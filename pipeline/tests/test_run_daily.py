"""Daily run for every field (run_daily.py) and the FCM data_updated message (export/fcm.py)."""

import json
from datetime import date
from pathlib import Path

import pytest

import run_daily
from export import fcm

EXAMPLE = json.loads((Path(__file__).resolve().parents[2] / "contracts" / "field.example.json").read_text(encoding="utf-8"))


def _field(tmp: Path, fid: str, *, crop="lua", reported=None, sow="2026-08-27") -> Path:
    f = json.loads(json.dumps(EXAMPLE))
    f["field_id"] = fid
    f["farmer_reported"].update({"crop_confirmed": crop, "reported_crop": reported, "sow_date": sow})
    p = tmp / f"{fid}.json"
    p.write_text(json.dumps(f, ensure_ascii=False), encoding="utf-8")
    return p


def _args(tmp: Path, *extra: str) -> list[str]:
    return ["--fields", str(tmp / "fields"), "--out", str(tmp / "out"), "--date", "2026-10-01", "--source", "synthetic", *extra]


def test_moi_thua_mot_file_thua_thieu_thong_tin_thi_bo_qua_co_ly_do(tmp_path):
    fields = tmp_path / "fields"
    fields.mkdir()
    _field(fields, "uid-a")
    _field(fields, "uid-b", sow=None)
    _field(fields, "uid-c", crop=None, reported="khac")
    runs = {r.field_id: r for r in run_daily.main(_args(tmp_path))}
    assert runs["uid-a"].ok and runs["uid-a"].path == tmp_path / "out" / "fields" / "uid-a" / "2026-10-01.json"
    assert (tmp_path / "out" / "fields" / "uid-a" / "latest.json").exists()
    assert not runs["uid-b"].ok and "ngày gieo" in runs["uid-b"].note
    assert not runs["uid-c"].ok and "cây" in runs["uid-c"].note
    doc = json.loads(runs["uid-a"].path.read_text(encoding="utf-8"))
    assert doc["field_id"] == "uid-a" and doc["season"]["sow_date"] == "2026-08-27"


def test_cay_nong_ho_bao_dung_khi_khong_xac_nhan_cay_ve_tinh():
    assert run_daily.crop_and_sow({"farmer_reported": {"crop_confirmed": None, "reported_crop": "dau_xanh", "sow_date": "2026-09-10"}}) == (
        "dau_xanh", date(2026, 9, 10))
    assert run_daily.crop_and_sow({}) == (None, None)


def test_khong_thua_nao_tinh_duoc_thi_bao_loi(tmp_path):
    fields = tmp_path / "fields"
    fields.mkdir()
    _field(fields, "uid-b", sow=None)
    with pytest.raises(SystemExit):
        run_daily.main(_args(tmp_path))


def test_gui_fcm_cho_thua_co_file_moi(tmp_path, monkeypatch):
    fields = tmp_path / "fields"
    fields.mkdir()
    _field(fields, "uid-a")
    _field(fields, "uid-b", sow=None)
    sent = []
    monkeypatch.setattr("ingest.firestore_fields.access_token", lambda key, scope="": ("ma", "du-an"))
    monkeypatch.setattr(fcm, "send", lambda project, token, fid, day, session=None: sent.append((project, fid, day)))
    run_daily.main(_args(tmp_path, "--fcm", "--key", str(tmp_path / "khoa.json")))
    assert sent == [("du-an", "uid-a", date(2026, 10, 1))]


def test_fcm_can_khoa():
    with pytest.raises(SystemExit):
        run_daily.main(["--fields", "x", "--fcm"])


def test_tin_fcm_dung_hop_dong():
    m = fcm.message("uid-a", date(2026, 10, 1))["message"]
    assert m["topic"] == "field-uid-a" and "notification" not in m
    assert m["data"] == {"type": "data_updated", "field_id": "uid-a", "date": "2026-10-01"}

    calls = []

    class Resp:
        def raise_for_status(self):
            pass

    class Sess:
        def post(self, url, json=None, headers=None, timeout=None):
            calls.append((url, json, headers))
            return Resp()

    fcm.send("du-an", "ma", "uid-a", date(2026, 10, 1), session=Sess())
    assert calls[0][0] == "https://fcm.googleapis.com/v1/projects/du-an/messages:send"
    assert calls[0][2]["Authorization"] == "Bearer ma"


def test_lenh_fcm_rieng_gui_cho_thua_co_file_cua_ngay(tmp_path, monkeypatch):
    for fid, d in (("a", "2026-10-01"), ("b", "2026-09-30")):
        f = tmp_path / "fields" / fid / f"{d}.json"
        f.parent.mkdir(parents=True)
        f.write_text("{}", encoding="utf-8")
    sent = []
    monkeypatch.setattr("ingest.firestore_fields.access_token", lambda key, scope="": ("ma", "du-an"))
    monkeypatch.setattr(fcm, "send", lambda project, token, fid, day, session=None: sent.append(fid))
    assert fcm.main(["--key", "k.json", "--out", str(tmp_path), "--date", "2026-10-01"]) == ["a"]
    assert sent == ["a"]


def test_chi_thua_moi_bo_qua_thua_da_co_file_ghi_bao_cao(tmp_path):
    fields = tmp_path / "fields"
    fields.mkdir()
    _field(fields, "uid-cu")
    _field(fields, "uid-moi")
    old = tmp_path / "out" / "fields" / "uid-cu" / "latest.json"
    old.parent.mkdir(parents=True)
    old.write_text("{}", encoding="utf-8")
    report = tmp_path / "moi.txt"
    runs = run_daily.main(_args(tmp_path, "--only-new", "--report", str(report)))
    assert [r.field_id for r in runs] == ["uid-moi"]
    assert report.read_text(encoding="utf-8") == "uid-moi\n"
    # No new field: no error, an empty report.
    assert run_daily.main(_args(tmp_path, "--only-new", "--report", str(report))) == []
    assert report.read_text(encoding="utf-8") == ""


def test_lenh_fcm_chi_gui_cho_thua_trong_bao_cao(tmp_path, monkeypatch):
    for fid in ("a", "b"):
        f = tmp_path / "fields" / fid / "2026-10-01.json"
        f.parent.mkdir(parents=True)
        f.write_text("{}", encoding="utf-8")
    only = tmp_path / "moi.txt"
    only.write_text("b\n", encoding="utf-8")
    sent = []
    monkeypatch.setattr("ingest.firestore_fields.access_token", lambda key, scope="": ("ma", "du-an"))
    monkeypatch.setattr(fcm, "send", lambda project, token, fid, day, session=None: sent.append(fid))
    assert fcm.main(["--key", "k.json", "--out", str(tmp_path), "--date", "2026-10-01", "--only", str(only)]) == ["b"]
    assert sent == ["b"]


def test_thua_tu_app_chi_co_ranh_thua_khong_co_o_luoi_van_tinh_duoc(tmp_path):
    """Regression from the first GitHub Actions run: field files uploaded by the app have no `grid` → KeyError 'grid'."""
    from ingest.geo import with_grid
    from indices.neighbors import interior_cells

    f = json.loads(json.dumps(EXAMPLE))
    f.pop("grid")
    # A box of about 150 × 150 m: many 30 m cells can be built, some fully inside.
    lat, lon, d = f["centroid"]["lat"], f["centroid"]["lon"], 0.00068
    f["boundary"] = {"corners": [{"lat": lat + d, "lon": lon - d}, {"lat": lat + d, "lon": lon + d},
                                 {"lat": lat - d, "lon": lon + d}, {"lat": lat - d, "lon": lon - d}]}
    g = with_grid(f)["grid"]
    assert 16 <= len(g["cells"]) <= 36 and interior_cells(g["cells"]) != []
    for c in g["cells"]:
        assert lat - d <= c["lat"] <= lat + d and lon - d <= c["lon"] <= lon + d
    # Very small boundary: use the field center. Existing grid cells (sample field): kept as is.
    tiny = {**f, "boundary": {"corners": [{"lat": lat, "lon": lon}, {"lat": lat, "lon": lon + 1e-5}, {"lat": lat - 1e-5, "lon": lon}]}}
    assert with_grid(tiny)["grid"]["cells"] == [{"lat": lat, "lon": lon}]
    assert with_grid(EXAMPLE) is EXAMPLE

    fields = tmp_path / "fields"
    fields.mkdir()
    f.update(field_id="uid-app")
    f["farmer_reported"].update({"crop_confirmed": "lua", "sow_date": "2026-08-27"})
    (fields / "uid-app.json").write_text(json.dumps(f, ensure_ascii=False), encoding="utf-8")
    runs = run_daily.main(_args(tmp_path))
    assert runs[0].ok, runs[0].note
