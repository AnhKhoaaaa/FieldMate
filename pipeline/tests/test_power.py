import json
from datetime import date
from pathlib import Path
from urllib.parse import parse_qs, urlparse

import pytest

from ingest import power

FIXTURE = Path(__file__).parent / "fixtures" / "power_daily_sample.json"


def test_url_theo_tai_lieu():
    url = power.build_url(10.0311, 105.7685, date(2026, 9, 1), date(2026, 10, 1))
    q = parse_qs(urlparse(url).query)
    assert url.startswith("https://power.larc.nasa.gov/api/temporal/daily/point?")
    assert q["community"] == ["AG"]
    assert q["start"] == ["20260901"] and q["end"] == ["20261001"]
    assert q["parameters"] == ["T2M,T2M_MAX,T2M_MIN,RH2M,WS2M,PRECTOTCORR"]


def test_toi_da_20_tham_so():
    with pytest.raises(ValueError):
        power.build_url(0, 0, date(2026, 1, 1), date(2026, 1, 2), tuple(f"P{i}" for i in range(21)))


def test_doc_phan_hoi_bo_o_trong():
    table = power.parse(json.loads(FIXTURE.read_text(encoding="utf-8")))
    t2m = table["T2M"]
    assert t2m.unit == "C"
    assert t2m.values == {date(2026, 9, 29): 27.4, date(2026, 9, 30): 28.1}
    assert table["PRECTOTCORR"].values[date(2026, 10, 1)] == 3.2


def test_doc_de_tinh_khi_thieu_khoa():
    assert power.parse({}) == {}


class FakeResponse:
    def __init__(self, body: bytes):
        self.body = body

    def read(self):
        return self.body

    def __enter__(self):
        return self

    def __exit__(self, *a):
        return False


def test_fetch_doc_lai_ban_luu_khong_goi_mang(tmp_path, monkeypatch):
    def no_network(*a, **k):
        raise AssertionError("không được gọi mạng khi đã có bản lưu")

    lat, lon = 10.0311, 105.7685
    params = ("T2M", "PRECTOTCORR")
    (tmp_path / f"power_{lat:.4f}_{lon:.4f}_T2M-PRECTOTCORR_2026.json").write_text(FIXTURE.read_text(encoding="utf-8"), encoding="utf-8")
    monkeypatch.setattr(power.urllib.request, "urlopen", no_network)
    table = power.fetch(lat, lon, date(2026, 9, 29), date(2026, 10, 1), cache_dir=tmp_path, parameters=params, today=date(2027, 3, 1))
    assert len(table["T2M"].values) == 2


def test_chay_hai_lan_nam_cu_khong_goi_lai(tmp_path, monkeypatch):
    """Past years are downloaded once; the current year is downloaded again on every run."""
    calls = []

    def fake(url, **k):
        calls.append(parse_qs(urlparse(url).query)["start"][0][:4])
        return FakeResponse(FIXTURE.read_bytes())

    monkeypatch.setattr(power.urllib.request, "urlopen", fake)
    today = date(2026, 11, 11)
    for _ in range(2):
        power.fetch(9.7245, 106.2250, date(2024, 1, 1), today, cache_dir=tmp_path, today=today)
    assert calls.count("2024") == 1 and calls.count("2025") == 1
    assert calls.count("2026") == 2


def test_nam_cu_tai_tron_nam_va_cat_theo_khoang_hoi(tmp_path, monkeypatch):
    urls = []

    def fake(url, **k):
        urls.append(parse_qs(urlparse(url).query))
        return FakeResponse(FIXTURE.read_bytes())

    monkeypatch.setattr(power.urllib.request, "urlopen", fake)
    table = power.fetch(10.0311, 105.7685, date(2026, 9, 30), date(2026, 9, 30), cache_dir=tmp_path, today=date(2027, 1, 5))
    assert urls[0]["start"] == ["20260101"] and urls[0]["end"] == ["20261231"]
    assert list(table["T2M"].values) == [date(2026, 9, 30)]
