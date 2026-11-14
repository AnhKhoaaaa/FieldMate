"""Compare the field with surrounding fields of the same crop group (indices/peers.py, idea doc §3.4)."""

from datetime import date, timedelta

import numpy as np

from indices.crop_type import CropCall
from core.series import Confidence
from indices.peers import peer_comparison

T0 = date(2020, 1, 1)
N = 41
CENTER = (20, 20)


class FakeStack:
    def __init__(self, layers, shape, px=30.0):
        self.layers, self.shape, self._px = layers, shape, px

    def pixel_size_m(self):
        return self._px


def _rice(i: int, shift: int = 0) -> float:
    i -= shift
    if i < 30 or i >= 130:
        return 0.2
    if i < 70:
        return 0.2 + (i - 30) * 0.015
    return 0.8 - max(0, i - 100) * 0.01


def _flood(i: int, shift: int = 0) -> float:
    return 0.5 if 15 <= i - shift <= 35 else -0.2


def _stacks(*, field_drop: float = 0.0, east_orchard: bool = True, late_west: bool = False, days: int = 200):
    """A 41×41-cell area: rice sown on day 30; the east side (column ≥ 30) is an evergreen orchard. The field in the middle loses
    [field_drop] greenness from day 80. [late_west]: the west side (column < 12) is sown 30 days late."""
    ndvi, lswi = {}, {}
    ones = np.ones((N, N), dtype=bool)
    for i in range(0, days, 5):
        d = T0 + timedelta(days=i)
        a = np.full((N, N), _rice(i))
        b = np.full((N, N), _flood(i))
        if late_west:
            a[:, :12] = _rice(i, 30)
            b[:, :12] = _flood(i, 30)
        if east_orchard:
            a[:, 30:] = 0.72 if i % 20 else 0.66
            b[:, 30:] = -0.2
        if i >= 80:
            a[CENTER] -= field_drop
        ndvi[d] = (a, ones)
        lswi[d] = (b, ones)
    return FakeStack(ndvi, (N, N)), FakeStack(lswi, (N, N))


DAY = T0 + timedelta(days=95)  # rice at panicle initiation


def test_ruong_minh_kem_xanh_hon_ruong_lua_cung_dot():
    ndvi, lswi = _stacks(field_drop=0.2)
    out = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi)
    gap = out["peer_ndvi_gap"]
    assert gap.value == -0.2 and gap.unit == "độ xanh"
    assert "ha lúa gieo cùng đợt" in gap.confidence.reason and "5/4/2020" in gap.confidence.reason
    share = out["peer_same_crop_pct"]
    assert 75 <= share.value <= 95  # the east side (about 14% of the circle) is an orchard, a different crop group
    assert "đang trồng lúa" in share.confidence.reason


def test_ca_vung_nhu_nhau_thi_chenh_bang_0():
    ndvi, lswi = _stacks()
    assert peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi)["peer_ndvi_gap"].value == 0.0


def test_chi_so_voi_ruong_gieo_cung_dot():
    """The west side sown 30 days late is excluded from the comparison group, although it is also rice."""
    ndvi, lswi = _stacks(field_drop=0.2, late_west=True)
    gap = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi)["peer_ndvi_gap"]
    n_peers = _ha_in(gap.confidence.reason)
    _, lswi2 = _stacks()
    all_peers = _ha_in(peer_comparison(_stacks(field_drop=0.2)[0], [CENTER], DAY, lswi_stack=lswi2)["peer_ndvi_gap"].confidence.reason)
    assert n_peers < all_peers


def _ha_in(reason: str) -> float:
    """Area in ha right after "so với " in a reason (Vietnamese decimal comma)."""
    return float(reason.split("so với ")[1].split(" ")[0].replace(",", "."))


def test_khong_nhin_truoc():
    """Images after day D are not used: if the field loses greenness from day 100, the gap on day 95 is still 0."""
    ndvi, lswi = _stacks()
    for d, (a, ok) in ndvi.layers.items():
        if d > DAY:
            a[CENTER] = 0.0
    assert peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi)["peer_ndvi_gap"].value == 0.0


def test_chua_co_anh_hoac_chua_biet_cay_thi_khong_dat_so():
    out = peer_comparison(None, [CENTER], DAY)
    assert out["peer_ndvi_gap"].value is None and out["peer_same_crop_pct"].value is None
    ndvi, lswi = _stacks()
    unknown = CropCall("chua_ro", T0, DAY, Confidence("thap", "x"))
    out = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi, field_call=unknown)
    assert out["peer_ndvi_gap"].value is None and "chưa biết ruộng mình" in out["peer_ndvi_gap"].confidence.reason


def test_it_ruong_cung_cay_thi_khong_so():
    ndvi, lswi = _stacks()
    rules = __import__("indices.rules", fromlist=["load_rules"]).load_rules()
    rules = {**rules, "crop_type": {**rules["crop_type"], "peer_min": 10_000}}
    gap = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi, rules=rules)["peer_ndvi_gap"]
    assert gap.value is None and "chưa đủ" in gap.confidence.reason


def test_ly_do_khong_co_thuat_ngu():
    ndvi, lswi = _stacks(field_drop=0.2)
    for ind in peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi).values():
        for term in ("NDVI", "LSWI", "EVI", "pixel", "điểm ảnh"):
            assert term not in ind.confidence.reason


def test_ruong_chua_ro_khong_tinh_vao_ti_le_chi_neu_so_luong():
    """The west side is cloudy early in the season (no moisture images), so its crop is unknown: it must not pull down the same-crop share."""
    ndvi, lswi = _stacks(east_orchard=False)
    for d, (b, ok) in list(lswi.layers.items()):
        if (d - T0).days < 60:
            hidden = ok.copy()
            hidden[:, :12] = False
            lswi.layers[d] = (b, hidden)
    share = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi)["peer_same_crop_pct"]
    assert share.value == 100
    assert "chưa rõ trồng gì" in share.confidence.reason


def test_do_dong_pha_xuong_giong_chi_tinh_dien_tich_cung_dot():
    """The west side is rice too but sown 30 days late: it counts for same-crop share, not for sowing synchrony."""
    ndvi, lswi = _stacks(late_west=True, east_orchard=False)
    out = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi)
    share, sync = out["peer_same_crop_pct"], out["peer_sync_sow_pct"]
    assert share.value == 100 and sync.unit == "%"
    assert 60 <= sync.value < 100  # columns 0–11 of the circle are sown late
    assert "xuống giống lệch ruộng mình không quá 15 ngày" in sync.confidence.reason


def test_ly_do_noi_theo_dien_tich_khong_dem_ruong():
    """A 30 m pixel is not a field: reasons give hectares, never "N ruộng"."""
    import re

    ndvi, lswi = _stacks(field_drop=0.2)
    for ind in peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi).values():
        assert not re.search(r"\d+ ruộng", ind.confidence.reason), ind.confidence.reason
        assert " ha" in ind.confidence.reason


def test_thua_nho_thi_chenh_do_xanh_tin_cay_thap():
    ndvi, lswi = _stacks(field_drop=0.2)
    small = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi, field_area_ha=0.27)["peer_ndvi_gap"]
    big = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi, field_area_ha=2.0)["peer_ndvi_gap"]
    assert small.value == big.value == -0.2
    assert small.confidence.level == "thap" and "thửa nhỏ hơn 0,5 ha" in small.confidence.reason
    assert big.confidence.level == "vua" and "thửa nhỏ" not in big.confidence.reason


def test_khong_co_anh_thi_ca_ba_chi_so_deu_trong():
    out = peer_comparison(None, [CENTER], DAY)
    assert set(out) == {"peer_same_crop_pct", "peer_sync_sow_pct", "peer_ndvi_gap"}
    assert all(i.value is None for i in out.values())


def test_cay_lau_nam_khong_co_do_dong_pha():
    """An orchard has no sowing wave: sowing synchrony is empty with a reason, the same-crop share still counts."""
    ndvi, lswi = _stacks()
    orchard = CropCall("cay_lau_nam", T0, DAY, Confidence("vua", "x"))
    out = peer_comparison(ndvi, [CENTER], DAY, lswi_stack=lswi, field_call=orchard)
    assert out["peer_sync_sow_pct"].value is None and "không có đợt xuống giống" in out["peer_sync_sow_pct"].confidence.reason
    assert out["peer_same_crop_pct"].value is not None
