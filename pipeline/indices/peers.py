"""Compare the field with the surrounding field area of the same crop group (idea doc §3.4, third use).

Every 30 m pixel within a radius around the field gets a crop group from indices/crop_type.py. A 30 m pixel (0.09 ha) is not a
field: farmer-facing text speaks of area (ha), never of "N fields". Three indicators:

- `peer_same_crop_pct`: share of the surrounding area (with a recent season and a detected crop group) in the same group as this field.
  Area marked "unknown" (usually few images early in the season) is excluded and only mentioned in the reason (on the Tra Cu series
  299 of 797 pixels were unknown; including them would drop the share from 100% to 62% although no field grew another crop).
- `peer_sync_sow_pct`: sowing synchrony of the 500 m field area: share of that same area in the same crop group AND sown in the same
  wave (season start within `peer_sow_window_days`). Synchronous sowing matters for avoiding planthoppers and for draining together.
- `peer_ndvi_gap`: greenness of this field minus the median greenness of same-crop, same-wave area, on the latest clear-sky image.
  Negative means this field is less green. For fields under `small_field.min_area_ha` (0.5 ha) every 30 m pixel of the field touches
  the dikes (mixed pixels), so the gap gets low confidence and is not used to raise disease warnings (run_day.py, indices/disease.py).

Only images up to [day] are used (hard rule 5). Thresholds are in config/rules.sample.json, crop_type section [unverified]."""

from __future__ import annotations

from datetime import date
from statistics import median

from core.series import Confidence, Indicator, Series
from indices.crop_type import GROUP_NAMES, CropCall, crop_history, recent_call
from indices.rules import load_rules

SOURCES = ("NASA HLS NDVI + NDMI",)


def pixel_series(stack, rc: tuple[int, int], name: str, day: date) -> Series:
    """Daily series of one pixel in the image stack, valid images up to [day] only."""
    vals = {}
    for d, (arr, ok) in stack.layers.items():
        if d <= day and ok[rc]:
            vals[d] = float(arr[rc])
    return Series(name, "", f"điểm ảnh {rc}", dict(sorted(vals.items())))


def field_series(stack, field_rc: list[tuple[int, int]], name: str, day: date) -> Series:
    """Daily mean over the field's cells."""
    h, w = stack.shape
    vals = {}
    for d, (arr, ok) in stack.layers.items():
        if d > day:
            continue
        good = [float(arr[p]) for p in field_rc if 0 <= p[0] < h and 0 <= p[1] < w and ok[p]]
        if good:
            vals[d] = sum(good) / len(good)
    return Series(name, "", "thửa", dict(sorted(vals.items())))


def _none(unit: str, why: str) -> Indicator:
    return Indicator(None, unit, Confidence("thap", why), SOURCES)


KEYS = ("peer_same_crop_pct", "peer_sync_sow_pct", "peer_ndvi_gap")
# Groups whose "season" is a whole year, not a sowing: sowing synchrony does not apply.
NO_SOWING = {"cay_lau_nam", "mat_nuoc", "dat_trong"}
SMALL_FIELD_REASON = "thửa nhỏ hơn {min} ha nên ô ảnh vệ tinh 30 m lẫn cả bờ và ruộng bên cạnh, số này chỉ để tham khảo"


def _ha(n_pixels: int, pixel_ha: float) -> str:
    """Area of [n_pixels] pixels in hectares, Vietnamese decimal comma (the app shows reasons as is)."""
    x = n_pixels * pixel_ha
    return (f"{x:.1f}" if x < 100 else f"{x:.0f}").replace(".", ",")


def _all_none(why: str) -> dict[str, Indicator]:
    return {"peer_same_crop_pct": _none("%", why), "peer_sync_sow_pct": _none("%", why), "peer_ndvi_gap": _none("độ xanh", why)}


def peer_comparison(
    ndvi_stack,
    field_rc: list[tuple[int, int]],
    day: date,
    *,
    lswi_stack=None,
    field_call: CropCall | None = None,
    field_area_ha: float | None = None,
    rules: dict | None = None,
) -> dict[str, Indicator]:
    """The indicators in KEYS. [field_call]: the field's crop group when already computed (large fields use the field's clear
    cells); otherwise computed from the mean of the field's cells. [field_area_ha]: below small_field.min_area_ha the gap has low confidence."""
    rules = rules or load_rules()
    r = rules["crop_type"]
    if not ndvi_stack or not ndvi_stack.layers or not field_rc:
        return _all_none("chưa có ảnh vệ tinh của vùng quanh ruộng")

    def calls_of(ndvi: Series, lswi: Series | None) -> list[CropCall]:
        return crop_history(ndvi, day, lswi=lswi, rules=rules)

    if field_call is None:
        lswi = field_series(lswi_stack, field_rc, "LSWI", day) if lswi_stack else None
        field_call = recent_call(calls_of(field_series(ndvi_stack, field_rc, "NDVI", day), lswi), day)
    if field_call is None or field_call.group == "chua_ro":
        return _all_none("chưa biết ruộng mình đang trồng nhóm cây gì")

    h, w = ndvi_stack.shape
    rad = max(1, int(r["peer_radius_m"] / ndvi_stack.pixel_size_m()))
    r0 = round(sum(p[0] for p in field_rc) / len(field_rc))
    c0 = round(sum(p[1] for p in field_rc) / len(field_rc))
    own = set(field_rc)
    total = same = unknown = 0
    peers: list[tuple[int, int]] = []
    for rr in range(max(0, r0 - rad), min(h, r0 + rad + 1)):
        for cc in range(max(0, c0 - rad), min(w, c0 + rad + 1)):
            if (rr, cc) in own or (rr - r0) ** 2 + (cc - c0) ** 2 > rad * rad:
                continue
            lswi = pixel_series(lswi_stack, (rr, cc), "LSWI", day) if lswi_stack else None
            call = recent_call(calls_of(pixel_series(ndvi_stack, (rr, cc), "NDVI", day), lswi), day)
            if call is None:
                continue
            if call.group == "chua_ro":
                unknown += 1
                continue
            total += 1
            if call.group == field_call.group:
                same += 1
                if abs((call.start - field_call.start).days) <= r["peer_sow_window_days"]:
                    peers.append((rr, cc))

    name = GROUP_NAMES.get(field_call.group, field_call.group)
    radius = r["peer_radius_m"]
    window = r["peer_sow_window_days"]
    px_ha = ndvi_stack.pixel_size_m() ** 2 / 10_000
    more = f"; {_ha(unknown, px_ha)} ha nữa chưa rõ trồng gì" if unknown else ""
    if total:
        share = Indicator(
            round(100 * same / total), "%",
            Confidence("vua", f"{_ha(same, px_ha)} trên {_ha(total, px_ha)} ha có vụ gần đây trong vòng {radius} m đang trồng {name}{more}"),
            SOURCES,
        )
        sync = Indicator(
            round(100 * len(peers) / total), "%",
            Confidence("vua", f"{_ha(len(peers), px_ha)} trên {_ha(total, px_ha)} ha có vụ gần đây trong vòng {radius} m trồng {name} "
                              f"và xuống giống lệch ruộng mình không quá {window} ngày{more}"),
            SOURCES,
        )
    elif unknown:
        why = f"{_ha(unknown, px_ha)} ha có vụ gần đây trong vòng {radius} m nhưng chưa rõ trồng gì"
        share, sync = _none("%", why), _none("%", why)
    else:
        why = f"chưa thấy vụ nào gần đây quanh ruộng trong vòng {radius} m"
        share, sync = _none("%", why), _none("%", why)
    if field_call.group in NO_SOWING:
        # Orchards, open water, bare land: there is no sowing wave to be in step with.
        sync = _none("%", f"ruộng mình là {name}, không có đợt xuống giống để so")

    small = field_area_ha is not None and field_area_ha < rules["small_field"]["min_area_ha"]
    gap = _none("độ xanh", f"chưa đủ {_ha(r['peer_min'], px_ha)} ha {name} gieo cùng đợt quanh đây để so")
    if len(peers) >= r["peer_min"]:
        for d in sorted((d for d in ndvi_stack.layers if d <= day), reverse=True):
            if (day - d).days > r["peer_max_image_age_days"]:
                gap = _none("độ xanh", f"không có ảnh trời quang trong {r['peer_max_image_age_days']} ngày qua")
                break
            arr, ok = ndvi_stack.layers[d]
            mine = [float(arr[p]) for p in field_rc if 0 <= p[0] < h and 0 <= p[1] < w and ok[p]]
            theirs = [float(arr[p]) for p in peers if ok[p]]
            if not mine or len(theirs) < r["peer_min"]:
                continue
            value = round(sum(mine) / len(mine) - median(theirs), 2)
            why = f"so với {_ha(len(theirs), px_ha)} ha {name} gieo cùng đợt trong vòng {radius} m, ảnh trời quang ngày {d.day}/{d.month}/{d.year}"
            level = "vua"
            if small:
                level = "thap"
                why += "; " + SMALL_FIELD_REASON.format(min=str(rules["small_field"]["min_area_ha"]).replace(".", ","))
            gap = Indicator(value, "độ xanh", Confidence(level, why), SOURCES)
            break
    return {"peer_same_crop_pct": share, "peer_sync_sow_pct": sync, "peer_ndvi_gap": gap}
