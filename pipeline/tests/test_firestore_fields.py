"""Read field files from Firestore (ingest/firestore_fields.py): decode REST values, convert to field files, read several pages."""

import json
from pathlib import Path

import pytest

from ingest import firestore_fields as ff

EXAMPLE = json.loads((Path(__file__).resolve().parents[2] / "contracts" / "field.example.json").read_text(encoding="utf-8"))


def _encode(v):
    """Inverse of decode_value, to build a fake Firestore document from the sample field file."""
    if v is None:
        return {"nullValue": None}
    if isinstance(v, bool):
        return {"booleanValue": v}
    if isinstance(v, int):
        return {"integerValue": str(v)}
    if isinstance(v, float):
        return {"doubleValue": v}
    if isinstance(v, str):
        return {"stringValue": v}
    if isinstance(v, list):
        return {"arrayValue": {"values": [_encode(x) for x in v]}}
    return {"mapValue": {"fields": {k: _encode(x) for k, x in v.items()}}}


def _doc(uid: str, data: dict) -> dict:
    return {"name": f"projects/p/databases/(default)/documents/fields/{uid}", "fields": {k: _encode(v) for k, v in data.items()}}


def test_giai_ma_dung_moi_kieu_gia_tri():
    assert ff.decode_value({"integerValue": "3"}) == 3
    assert ff.decode_value({"arrayValue": {}}) == []
    assert ff.decode_value({"mapValue": {}}) == {}
    assert ff.decode_value({"timestampValue": "2026-11-13T01:00:00Z"}) == "2026-11-13T01:00:00Z"
    with pytest.raises(ValueError):
        ff.decode_value({"kieuLa": 1})


def test_tai_lieu_thanh_file_thua_ma_thua_la_uid_bo_khoa_may_chu():
    data = {**{k: v for k, v in EXAMPLE.items() if not k.startswith("_")}, "owner_uid": "abc", "updated_at": "2026-11-13T01:00:00Z"}
    field = ff.to_field(_doc("abc", data))
    assert field["field_id"] == "abc"
    assert "owner_uid" not in field and "updated_at" not in field
    assert field["centroid"] == EXAMPLE["centroid"]
    assert field["farmer_reported"]["crop_confirmed"] == EXAMPLE["farmer_reported"]["crop_confirmed"]


def test_thieu_tam_thua_thi_bo_qua():
    assert ff.to_field(_doc("x", {"field_id": "x"})) is None


def test_doc_nhieu_trang_va_ghi_file(tmp_path):
    good = {k: v for k, v in EXAMPLE.items() if not k.startswith("_")}
    pages = [
        {"documents": [_doc("a", good)], "nextPageToken": "t2"},
        {"documents": [_doc("b", good), _doc("c", {"name": "thiếu tâm"})]},
    ]
    calls = []

    class Resp:
        def __init__(self, body):
            self.body = body

        def raise_for_status(self):
            pass

        def json(self):
            return self.body

    class Sess:
        def get(self, url, params=None, headers=None, timeout=None):
            calls.append((url, dict(params), headers["Authorization"]))
            return Resp(pages[len(calls) - 1])

    docs = ff.list_documents("du-an", "ma", session=Sess())
    assert len(docs) == 3 and calls[1][1]["pageToken"] == "t2"
    assert calls[0][0].endswith("/projects/du-an/databases/(default)/documents/fields")
    assert calls[0][2] == "Bearer ma"

    (tmp_path / "cu.json").write_text("{}", encoding="utf-8")  # field removed from Firestore
    paths = ff.write_fields(docs, tmp_path)
    assert sorted(p.name for p in paths) == ["a.json", "b.json"]
    assert not (tmp_path / "cu.json").exists()
    assert json.loads((tmp_path / "a.json").read_text(encoding="utf-8"))["field_id"] == "a"


def test_thieu_khoa_thi_bao_loi(monkeypatch, tmp_path):
    monkeypatch.delenv("GOOGLE_APPLICATION_CREDENTIALS", raising=False)
    with pytest.raises(SystemExit):
        ff.main(["--out", str(tmp_path)])
