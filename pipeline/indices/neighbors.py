"""Small fields and surrounding fields (idea doc §3.2).

- Small-field rule: only use grid cells fully inside the field, away from the edge (all 4 neighboring cells also belong to the field).
  Fields under 0.5 ha, or with too few clear cells left, use the mean of the homogeneous field cluster around them
  (same greenness curve over many years), and the self-check must say "checked at field-cluster level".
- Surrounding fields still flooded: percentage of pixels within a radius around the field showing flooding (LSWI + 0.05 − EVI ≥ 0
  with EVI ≤ 0.35 and LSWI > 0.05; Xiao 2005, Zhao 2026), on the latest clear-sky image up to the computation date. A condition of the transition table toward cash crops (idea doc §5.3).

Thresholds are in config/rules.sample.json [unverified]. Only images up to [day] are used (hard rule 5)."""

from __future__ import annotations

import math
from datetime import date

from core.series import Confidence, Indicator
from indices.rules import load_rules

CHECK_BY_FIELD = "kiểm theo thửa"
CHECK_BY_CLUSTER = "kiểm theo cánh đồng"

M_PER_DEG_LAT = 111_320.0


def _key(lat: float, lon: float, step_lat: float, step_lon: float) -> tuple[int, int]:
    return round(lat / step_lat), round(lon / step_lon)


def interior_cells(cells: list[dict], cell_size_m: float = 30.0) -> list[dict]:
    """Grid cells away from the edge: all 4 neighboring cells (north, south, east, west) belong to the field."""
    if not cells:
        return []
    lat0 = sum(c["lat"] for c in cells) / len(cells)
    step_lat = cell_size_m / M_PER_DEG_LAT
    step_lon = cell_size_m / (M_PER_DEG_LAT * math.cos(math.radians(lat0)))
    keys = {_key(c["lat"], c["lon"], step_lat, step_lon) for c in cells}
    out = []
    for c in cells:
        i, j = _key(c["lat"], c["lon"], step_lat, step_lon)
        if all(k in keys for k in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1))):
            out.append(c)
    return out


def _vn(x: float) -> str:
    """Vietnamese-style decimal: 0,27 instead of 0.27 (the app shows the sentence to farmers as is)."""
    return f"{x:.2f}".rstrip("0").rstrip(".").replace(".", ",")


def field_area_ha(field: dict) -> float:
    """Field area: `area_ha` of the field file, otherwise the number of 30 m grid cells times the cell area."""
    area = field.get("area_ha")
    if area is not None:
        return float(area)
    size = float(field.get("grid", {}).get("cell_size_m", 30))
    return len(field.get("grid", {}).get("cells", [])) * size * size / 10_000


def measure_scope(field: dict, *, rules: dict | None = None) -> tuple[Indicator, list[dict]]:
    """Measure at field level or at cluster level. Returns (indicator, the usable clear cells)."""
    r = (rules or load_rules())["small_field"]
    cells = field.get("grid", {}).get("cells", [])
    size = float(field.get("grid", {}).get("cell_size_m", 30))
    clean = interior_cells(cells, size)
    area = field_area_ha(field)
    if area < r["min_area_ha"]:
        why = f"thửa {_vn(area)} ha, nhỏ hơn {_vn(r['min_area_ha'])} ha nên lấy số của cả cụm ruộng xung quanh"
        return Indicator("cum_ruong", "phạm vi", Confidence("vua", why)), clean
    if len(clean) < r["min_clean_cells"]:
        why = f"chỉ có {len(clean)} ô không giáp bờ nên lấy số của cả cụm ruộng xung quanh"
        return Indicator("cum_ruong", "phạm vi", Confidence("vua", why)), clean
    return Indicator("thua", "phạm vi", Confidence("vua", f"dùng {len(clean)} ô nằm trọn trong thửa, không giáp bờ")), clean


def check_label(scope: Indicator) -> str:
    """Label shown next to the self-check result (idea doc §8): cluster-level numbers are not enough to prove the field's own work."""
    return CHECK_BY_CLUSTER if scope.value == "cum_ruong" else CHECK_BY_FIELD


def _corr(a: list[float], b: list[float]) -> float | None:
    n = len(a)
    if n < 4:
        return None
    ma, mb = sum(a) / n, sum(b) / n
    va = sum((x - ma) ** 2 for x in a)
    vb = sum((y - mb) ** 2 for y in b)
    if va == 0 or vb == 0:
        return None
    return sum((x - ma) * (y - mb) for x, y in zip(a, b)) / math.sqrt(va * vb)


def cluster_pixels(stack, field_rc: list[tuple[int, int]], *, rules: dict | None = None) -> list[tuple[int, int]]:
    """Homogeneous field cluster around the field: pixels within the radius whose multi-year greenness curve resembles the field's
    (correlation ≥ threshold). Always includes the field's own cells."""
    r = (rules or load_rules())["small_field"]
    if not stack or not stack.layers or not field_rc:
        return list(field_rc)
    rad = max(1, int(r["cluster_radius_m"] / stack.pixel_size_m()))
    h, w = stack.shape
    r0 = sum(p[0] for p in field_rc) / len(field_rc)
    c0 = sum(p[1] for p in field_rc) / len(field_rc)
    days = list(stack.layers)
    ref = {}
    for d in days:
        vals, ok = stack.layers[d]
        good = [vals[p] for p in field_rc if 0 <= p[0] < h and 0 <= p[1] < w and ok[p]]
        if good:
            ref[d] = sum(good) / len(good)
    out = set(field_rc)
    for rr in range(max(0, int(r0) - rad), min(h, int(r0) + rad + 1)):
        for cc in range(max(0, int(c0) - rad), min(w, int(c0) + rad + 1)):
            if (rr - r0) ** 2 + (cc - c0) ** 2 > rad * rad:
                continue
            a, b = [], []
            for d, v in ref.items():
                vals, ok = stack.layers[d]
                if ok[rr, cc]:
                    a.append(v)
                    b.append(float(vals[rr, cc]))
            cor = _corr(a, b)
            if cor is not None and cor >= r["cluster_min_corr"]:
                out.add((rr, cc))
    return sorted(out)


def surrounding_flooded(water_stack, center_rc: tuple[int, int], day: date, *, exclude: list[tuple[int, int]] = (), rules: dict | None = None) -> Indicator:
    """Percentage of wet pixels within a radius around the field, on the latest clear-sky image up to [day].
    Images less than half clear over the area are skipped in favor of the previous one. No number when the image is older than [max_image_age_days]."""
    r = (rules or load_rules())["surrounding"]
    src = ("NASA HLS EVI + NDMI",)
    if not water_stack or not water_stack.layers:
        return Indicator(None, "%", Confidence("thap", "chưa có ảnh vệ tinh của vùng quanh ruộng"), src)
    rad = max(1, int(r["radius_m"] / water_stack.pixel_size_m()))
    h, w = water_stack.shape
    ex = set(exclude)
    ring = [
        (rr, cc)
        for rr in range(max(0, center_rc[0] - rad), min(h, center_rc[0] + rad + 1))
        for cc in range(max(0, center_rc[1] - rad), min(w, center_rc[1] + rad + 1))
        if (rr - center_rc[0]) ** 2 + (cc - center_rc[1]) ** 2 <= rad * rad and (rr, cc) not in ex
    ]
    for d in sorted((d for d in water_stack.layers if d <= day), reverse=True):
        age = (day - d).days
        if age > r["max_image_age_days"]:
            break
        vals, ok = water_stack.layers[d]
        good = [p for p in ring if ok[p]]
        if len(good) < len(ring) * 0.5:
            continue
        wet = sum(1 for p in good if vals[p] >= r["flood_index_min"])
        pct = round(100 * wet / len(good))
        reason = f"ảnh trời quang ngày {d.day}/{d.month}/{d.year}, trong vòng {r['radius_m']} m quanh ruộng"
        return Indicator(pct, "%", Confidence("vua" if age <= 10 else "thap", reason), src)
    return Indicator(None, "%", Confidence("thap", f"không có ảnh trời quang trong {r['max_image_age_days']} ngày qua"), src)
