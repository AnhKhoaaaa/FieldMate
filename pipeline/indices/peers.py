"""Compare the field with surrounding fields of the same crop group (idea doc §3.4, third use).

Every pixel within a radius around the field gets a crop group from indices/crop_type.py. The field is only compared with pixels
of the same crop group and the same sowing wave (small difference in season start), so crops are at the same stage. Two indicators:

- `peer_same_crop_pct`: percentage of nearby fields (with a recent season and a detected crop group) in the same group as this field.
  Fields marked "unknown" (usually few images early in the season) are excluded and only counted in the reason (on the Tra Cu series:
  299 of 797 fields were unknown; including them would drop the same-crop share from 100% to 62% although no field grew another crop).
- `peer_ndvi_gap`: greenness of this field minus the median greenness of same-crop, same-wave fields, on the latest clear-sky
  image. Negative means this field is less green. When the whole area is poor (weather), the gap is near 0; when only this field
  is poor (pests, disease, water or nutrient shortage), the gap is clearly negative. Used to raise the disease warning level (idea doc §9.4).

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


def peer_comparison(
    ndvi_stack,
    field_rc: list[tuple[int, int]],
    day: date,
    *,
    lswi_stack=None,
    field_call: CropCall | None = None,
    rules: dict | None = None,
) -> dict[str, Indicator]:
    """The two indicators `peer_same_crop_pct`, `peer_ndvi_gap`. [field_call]: the field's crop group when already computed
    (large fields use the field's clear cells); otherwise computed from the mean of the field's cells."""
    rules = rules or load_rules()
    r = rules["crop_type"]
    if not ndvi_stack or not ndvi_stack.layers or not field_rc:
        why = "chưa có ảnh vệ tinh của vùng quanh ruộng"
        return {"peer_same_crop_pct": _none("%", why), "peer_ndvi_gap": _none("độ xanh", why)}

    def calls_of(ndvi: Series, lswi: Series | None) -> list[CropCall]:
        return crop_history(ndvi, day, lswi=lswi, rules=rules)

    if field_call is None:
        lswi = field_series(lswi_stack, field_rc, "LSWI", day) if lswi_stack else None
        field_call = recent_call(calls_of(field_series(ndvi_stack, field_rc, "NDVI", day), lswi), day)
    if field_call is None or field_call.group == "chua_ro":
        why = "chưa biết ruộng mình đang trồng nhóm cây gì"
        return {"peer_same_crop_pct": _none("%", why), "peer_ndvi_gap": _none("độ xanh", why)}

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
    more = f"; {unknown} ruộng nữa chưa rõ trồng gì" if unknown else ""
    if total:
        share = Indicator(
            round(100 * same / total), "%",
            Confidence("vua", f"{same} trên {total} ruộng có vụ gần đây trong vòng {radius} m đang trồng {name}{more}"),
            SOURCES,
        )
    elif unknown:
        share = _none("%", f"{unknown} ruộng có vụ gần đây trong vòng {radius} m nhưng chưa rõ trồng gì")
    else:
        share = _none("%", f"chưa thấy vụ nào gần đây quanh ruộng trong vòng {radius} m")

    gap = _none("độ xanh", f"chưa đủ {r['peer_min']} ruộng {name} gieo cùng đợt quanh đây để so")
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
            why = f"so với {len(theirs)} ruộng {name} gieo cùng đợt trong vòng {radius} m, ảnh trời quang ngày {d.day}/{d.month}/{d.year}"
            gap = Indicator(value, "độ xanh", Confidence("vua", why), SOURCES)
            break
    return {"peer_same_crop_pct": share, "peer_ndvi_gap": gap}
