"""Crop-group detection, tier 1 (idea doc §3.4): growth-cycle rules on synthetic series."""

from datetime import date, timedelta

from core.series import Series
from indices import crop_type
from indices.crop_type import classify_land, crop_history, current_crop
from indices.rules import load_rules

RULES = load_rules()
T0 = date(2020, 1, 1)


def _series(name: str, f, start: date = T0, days: int = 400, step: int = 5) -> Series:
    vals = {}
    for i in range(0, days, step):
        d = start + timedelta(days=i)
        v = f(i)
        if v is not None:
            vals[d] = v
    return Series(name, "", "thử", vals)


def _rice_ndvi(i: int) -> float:
    """Bare until day 30, greening up to day 70, ripe and harvested on day 130, then bare."""
    if i < 30 or i >= 130:
        return 0.2
    if i < 70:
        return 0.2 + (i - 30) * 0.015
    return 0.8 - max(0, i - 100) * 0.01


def _flooded_start(i: int) -> float:
    """LSWI above NDVI around days 15–35 (field flooded at sowing), below it otherwise."""
    return 0.5 if 15 <= i <= 35 else -0.2


def _vh_rice(i: int) -> float:
    return -22.0 if 15 <= i <= 35 else (-12.0 if 50 <= i <= 120 else -16.0)


def _vh_dry(i: int) -> float:
    return -15.0


DAY = T0 + timedelta(days=200)


def test_lua_hai_nguon_cung_thay_ngap_thi_tin_cay_cao():
    calls = crop_history(_series("NDVI", _rice_ndvi), DAY, lswi=_series("LSWI", _flooded_start), vh=_series("VH", _vh_rice, step=12))
    rice = [c for c in calls if c.group == "lua"]
    assert len(rice) == 1 and rice[0].confidence.level == "cao"
    assert "ngập nước" in rice[0].confidence.reason


def test_lua_chi_anh_thuong_thay_ngap_thi_tin_cay_vua():
    calls = crop_history(_series("NDVI", _rice_ndvi), DAY, lswi=_series("LSWI", _flooded_start))
    assert [c.confidence.level for c in calls if c.group == "lua"] == ["vua"]


def test_ngap_ma_khong_xanh_len_kip_thi_chua_ro():
    """Temporary rainy-season flooding: water seen, then green only 60 days later (Xiao 2005 requires within about 40 days)."""
    def ndvi(i):
        if i < 90 or i >= 190:
            return 0.2
        return 0.2 + min(0.6, (i - 90) * 0.02)
    lswi = _series("LSWI", lambda i: 0.5 if 20 <= i <= 30 else -0.2)
    calls = crop_history(_series("NDVI", ndvi), T0 + timedelta(days=260), lswi=lswi)
    assert calls and calls[0].group == "chua_ro" and calls[0].confidence.level == "thap"


def test_radar_co_chup_ma_khong_thay_ngap_thi_cay_mau():
    def ndvi(i):
        return 0.65 if 40 <= i < 100 else 0.2
    calls = crop_history(_series("NDVI", ndvi), DAY, lswi=_series("LSWI", lambda i: -0.2), vh=_series("VH", _vh_dry, step=12))
    assert [c.group for c in calls] == ["cay_mau"]
    assert "đậu" in calls[0].confidence.reason


def test_cay_mau_moi_len_duoi_3_tuan_thi_chua_ro():
    def ndvi(i):
        return 0.65 if i >= 180 else 0.2
    day = T0 + timedelta(days=190)
    calls = crop_history(_series("NDVI", ndvi), day, lswi=_series("LSWI", lambda i: -0.2), vh=_series("VH", _vh_dry, step=12))
    assert calls[-1].group == "chua_ro" and calls[-1].ongoing
    assert "3 tuần" in calls[-1].confidence.reason


def test_khong_du_anh_dau_vu_thi_chua_ro():
    calls = crop_history(_series("NDVI", _rice_ndvi), DAY)
    assert [c.group for c in calls] == ["chua_ro"]


def test_ca_nam_xanh_on_dinh_la_cay_lau_nam():
    call = classify_land(_series("NDVI", lambda i: 0.7 + (0.05 if i % 30 == 0 else 0)), DAY, rules=RULES)
    assert call is not None and call.group == "cay_lau_nam"


def test_mat_nuoc_quanh_nam_va_dat_trong():
    ndvi = _series("NDVI", lambda i: 0.05)
    water = classify_land(ndvi, DAY, ndwi=_series("NDWI", lambda i: 0.3), rules=RULES)
    assert water is not None and water.group == "mat_nuoc"
    bare = classify_land(ndvi, DAY, vv=_series("VV", lambda i: -4.0, step=12), rules=RULES)
    assert bare is not None and bare.group == "dat_trong" and "nhà cửa" in bare.confidence.reason


def test_vuon_cay_lau_nam_khong_tach_duoc_vu_thi_lay_ket_qua_ca_nam():
    calls = crop_history(_series("NDVI", lambda i: 0.72 if i % 20 else 0.66), DAY)
    assert [c.group for c in calls] == ["cay_lau_nam"]


def test_it_anh_trong_nam_thi_khong_ket_luan_ca_nam():
    assert classify_land(_series("NDVI", lambda i: 0.7, step=60), DAY, rules=RULES) is None


def test_khong_nhin_truoc():
    """Changing data after day D does not change the result for day D (hard rule 5)."""
    day = T0 + timedelta(days=150)
    base = crop_history(_series("NDVI", _rice_ndvi), day, lswi=_series("LSWI", _flooded_start), vh=_series("VH", _vh_rice, step=12))
    later = crop_history(
        _series("NDVI", lambda i: _rice_ndvi(i) if i <= 150 else 0.9), day,
        lswi=_series("LSWI", lambda i: _flooded_start(i) if i <= 150 else 0.9),
        vh=_series("VH", lambda i: _vh_rice(i) if i <= 150 else -25.0, step=12),
    )
    assert base == later


def test_luat_ngap_dung_evi_khi_co():
    """EVI is lower than NDVI right after sowing: with EVI the Xiao rule (LSWI + 0.05 ≥ EVI) catches flooding that NDVI misses."""
    lswi = _series("LSWI", lambda i: 0.3 if 15 <= i <= 35 else -0.2)
    ndvi = _series("NDVI", lambda i: 0.4 if 15 <= i <= 35 else _rice_ndvi(i))
    evi = _series("EVI", lambda i: 0.25 if 15 <= i <= 35 else _rice_ndvi(i))
    without = [c.group for c in crop_history(ndvi, DAY, lswi=lswi)]
    with_evi = [c.group for c in crop_history(ndvi, DAY, evi=evi, lswi=lswi)]
    assert "lua" not in without and "lua" in with_evi


def test_chi_so_nhom_cay_cua_vu_gan_nhat():
    calls = crop_history(_series("NDVI", _rice_ndvi), DAY, lswi=_series("LSWI", _flooded_start), vh=_series("VH", _vh_rice, step=12))
    ind = current_crop(calls, T0 + timedelta(days=160))
    assert ind.value == "lua" and ind.unit == "nhóm cây"
    assert current_crop(calls, T0 + timedelta(days=400)).value is None


def test_moi_nhom_deu_nam_trong_danh_sach_va_ly_do_khong_co_thuat_ngu():
    import json
    from pathlib import Path

    import pytest

    catalog = Path(__file__).resolve().parents[2] / "app/assets/knowledge/catalog.json"
    if not catalog.exists():
        pytest.skip("needs app/assets/knowledge/catalog.json from the app module")
    banned = json.loads(catalog.read_text(encoding="utf-8"))["banned_terms"]
    cases = [
        crop_history(_series("NDVI", _rice_ndvi), DAY, lswi=_series("LSWI", _flooded_start), vh=_series("VH", _vh_rice, step=12)),
        crop_history(_series("NDVI", lambda i: 0.65 if 40 <= i < 100 else 0.2), DAY, vh=_series("VH", _vh_dry, step=12)),
        crop_history(_series("NDVI", _rice_ndvi), DAY),
    ]
    for calls in cases:
        for c in calls:
            assert c.group in crop_type.GROUPS
            for term in [*banned, "LSWI", "EVI", "VH", "VV", "radar"]:
                assert term not in c.confidence.reason, (term, c.confidence.reason)


def test_nguong_co_nguon():
    src = RULES["crop_type"]["_source"]
    assert "Xiao" in src and "Nguyen" in src


# --- Flood history (`flood_frequency`): secondary evidence, only adjusts confidence (replaces NASADEM) ---

from core.series import Confidence  # noqa: E402
from indices.crop_type import CropCall, apply_flood_history  # noqa: E402


def _call(group: str, level: str) -> CropCall:
    return CropCall(group, T0, DAY, Confidence(level, "lý do gốc"))


def test_ruong_hay_ngap_hop_lua_thi_nang_toi_da_vua():
    up = apply_flood_history(_call("lua", "thap"), 0.75, RULES)
    assert (up.group, up.confidence.level) == ("lua", "vua")
    assert "đất trũng" in up.confidence.reason and up.confidence.reason.startswith("lý do gốc")
    # Already "medium" does not go up to "high": the flood count is weak evidence.
    assert apply_flood_history(_call("mat_nuoc", "vua"), 1.0, RULES).confidence.level == "vua"


def test_ruong_hay_ngap_trai_cay_trong_can_thi_ha_mot_bac_khong_doi_nhom():
    down = apply_flood_history(_call("cay_mau", "cao"), 0.5, RULES)
    assert (down.group, down.confidence.level) == ("cay_mau", "vua")
    assert "ít giống cây màu" in down.confidence.reason
    assert apply_flood_history(_call("mia", "vua"), 0.6, RULES).confidence.level == "thap"
    assert apply_flood_history(_call("cay_lau_nam", "vua"), 0.9, RULES).confidence.level == "thap"


def test_it_ngap_hay_khong_co_so_thi_giu_nguyen():
    """A field that rarely floods may just have dikes: no evidence either way."""
    c = _call("cay_mau", "vua")
    assert apply_flood_history(c, 0.25, RULES) == c
    assert apply_flood_history(c, 0.0, RULES) == c
    assert apply_flood_history(c, None, RULES) == c
    assert apply_flood_history(_call("chua_ro", "thap"), 1.0, RULES) == _call("chua_ro", "thap")


def test_crop_history_dung_tan_suat_ngap_khong_con_do_cao():
    """Rice with flooding seen by one source only (medium): a flood-prone field keeps it medium, never above."""
    calls = crop_history(_series("NDVI", _rice_ndvi), DAY, lswi=_series("LSWI", _flooded_start), flood_freq=1.0)
    rice = [c for c in calls if c.group == "lua"]
    assert len(rice) == 1 and rice[0].confidence.level == "vua" and "đất trũng" in rice[0].confidence.reason
    assert "elev_high_m" not in RULES["crop_type"] and "flood_prone_min" in RULES["crop_type"]


def _drop(s: Series, lo: int, hi: int) -> Series:
    """Drop images from day lo to hi (counted from T0): cloud cover."""
    return Series(s.variable, s.unit, s.source, {d: v for d, v in s.values.items() if not lo <= (d - T0).days <= hi})


def test_may_che_giua_ngap_va_xanh_thi_van_la_lua_tin_cay_vua():
    """Flooded on days 15–35, then cloudy until day 85 when an image shows green: green-up time unknown, not rejected."""
    def ndvi(i):
        if i < 30 or i >= 150:
            return 0.2
        return min(0.8, 0.2 + (i - 30) * 0.015)
    nd = _drop(_series("NDVI", ndvi), 36, 84)
    lswi = _drop(_series("LSWI", _flooded_start), 36, 84)
    calls = crop_history(nd, T0 + timedelta(days=220), lswi=lswi)
    rice = [c for c in calls if c.group == "lua"]
    assert len(rice) == 1 and rice[0].confidence.level == "vua" and "mây che" in rice[0].confidence.reason


def test_vu_dai_bat_thuong_co_dau_hieu_lua_thi_lua_tin_cay_thap():
    """Two back-to-back seasons that cannot be split because of clouds in between: 220 days from sowing."""
    def ndvi(i):
        if i < 30 or i >= 260:
            return 0.2
        return min(0.8, 0.2 + (i - 30) * 0.015)
    calls = crop_history(_series("NDVI", ndvi, days=400), T0 + timedelta(days=380), lswi=_series("LSWI", _flooded_start, days=400))
    rice = [c for c in calls if c.group == "lua"]
    assert len(rice) == 1 and rice[0].confidence.level == "thap" and "dài bất thường" in rice[0].confidence.reason


def test_ngay_gieo_nam_giua_luc_ruong_trong_va_lan_cuoi_thay_ngap():
    """Bare from day 0, last flooded sighting right at green-up (day 60), harvest on day 140: counted from the last
    flooded sighting it is at most 80 days, but counted from the bare sighting it is long enough: still rice."""
    def ndvi(i):
        if i < 55 or i >= 140:
            return 0.2
        return min(0.8, 0.2 + (i - 55) * 0.03)
    lswi = _series("LSWI", lambda i: 0.5 if 40 <= i <= 60 else -0.2)
    calls = crop_history(_series("NDVI", ndvi), T0 + timedelta(days=220), lswi=lswi)
    assert [c.group for c in calls if c.group != "chua_ro"] == ["lua"]


def test_vu_ngan_bat_thuong_thi_chua_ro_ly_do_dung():
    def ndvi(i):
        if i < 30 or i >= 75:
            return 0.2
        return 0.6
    calls = crop_history(_series("NDVI", ndvi), T0 + timedelta(days=200), lswi=_series("LSWI", _flooded_start))
    assert calls[0].group == "chua_ro" and "ngắn hơn vụ lúa" in calls[0].confidence.reason


def _c(group, start, end, level="vua", ongoing=False):
    from core.series import Confidence
    return crop_type.CropCall(group, start, end, Confidence(level, "lý do"), ongoing)


def test_dai_vu_cho_so_dat_ten_vu_va_nhom_cay():
    calls = [
        _c("lua", date(2023, 11, 20), date(2024, 3, 1)),   # sown 11/2023 → ĐX 2024
        _c("lua", date(2024, 4, 10), date(2024, 7, 20)),
        _c("cay_mau", date(2024, 8, 5), date(2024, 10, 30)),
        _c("chua_ro", date(2024, 11, 2), date(2025, 1, 10), "thap"),
        _c("dat_trong", date(2025, 1, 1), date(2025, 12, 31)),
        _c("lua", date(2026, 7, 19), date(2026, 11, 13), ongoing=True),  # running season: not included
    ]
    h = crop_type.season_history(calls)
    assert [x["label"] for x in h] == ["ĐX 2024", "HT 2024", "TĐ 2024", "ĐX 2025", "Năm 2025"]
    assert [x["crop"] for x in h] == ["lua", "lua", "cay_mau", "chua_ro", "bo_trong"]
    assert h[3]["confidence"] == {"level": "thap", "reason": "lý do"}
    assert all("straw_burned" not in x for x in h)  # no FIRMS fire points yet, so nothing is recorded


def test_dai_vu_toi_da_15_vu_gan_nhat():
    calls = [_c("lua", date(2015, 1, 1) + timedelta(days=120 * i), date(2015, 1, 1) + timedelta(days=120 * i + 100)) for i in range(20)]
    h = crop_type.season_history(calls)
    assert len(h) == 15 and h[-1]["label"] == crop_type.season_label(calls[-1])


def test_moi_nhom_cay_deu_co_gia_tri_trong_hop_dong():
    import json
    from pathlib import Path
    schema = json.loads((Path(__file__).resolve().parents[2] / "contracts" / "daily-indices.schema.json").read_text(encoding="utf-8"))
    allowed = schema["properties"]["season_history"]["items"]["properties"]["crop"]["enum"]
    assert set(crop_type.HISTORY_CROP) == set(crop_type.GROUPS)
    assert set(crop_type.HISTORY_CROP.values()) <= set(allowed)
