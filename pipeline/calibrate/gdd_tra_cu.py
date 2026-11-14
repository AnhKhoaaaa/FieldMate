"""Calibrate the heat-accumulation milestones (`stages_gdd` in knowledge/crops/lua.json) on the Tra Cu field, using NASA data only.

Run inside pipeline/:
    .venv/Scripts/python -m calibrate.gdd_tra_cu

Method:
1. Find the 2015–2020 rice seasons with the pipeline's own functions (find_seasons, season_sow): sowing date, NDVI peak date,
   first date the field is seen bare after the season (taken as the latest possible harvest date).
2. Heading date ≈ NDVI peak date on clear-sky HLS images. This is an estimate: NDVI peaks around panicle initiation – heading, then drops
   as leaves age. There is no EVI layer yet (needs a new AppEEARS task), so NDVI is used.
3. GDD from NASA POWER T2M, with the pipeline's formula (indices/stage.py): Σ max(0, T2M − base). A variant
   capped at 30 °C and a variant with an 8 °C base are also computed for comparison.

Results go to out/calibrate/gdd_tra_cu.json (not committed). lua.json is not modified."""

from __future__ import annotations

import json
import statistics
import sys
from datetime import date, timedelta
from pathlib import Path

PIPELINE_DIR = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PIPELINE_DIR))

from indices.knowledge import load_crop  # noqa: E402
from indices.neighbors import cluster_pixels, measure_scope  # noqa: E402
from indices.soil_log import find_seasons, optical_flood, season_sow  # noqa: E402
from ingest import appeears, opera_rtc, power  # noqa: E402

SAT_DIR = PIPELINE_DIR / "data/raw/tra-cu/appeears-A"
RADAR_DIR = PIPELINE_DIR / "data/raw/tra-cu/rtc-s1/clip"
CACHE_DIR = PIPELINE_DIR / "data/cache"
FIELD = PIPELINE_DIR.parent / "contracts/field.example.json"
OUT = PIPELINE_DIR / "out/calibrate/gdd_tra_cu.json"
LAST_DAY = date(2020, 12, 31)
PEAK_BRACKET_DAYS = 20  # a peak is trusted only with clear images on both sides within this many days
CURRENT = {"tro_bong": 1020, "chin": 1275}  # milestones currently used in lua.json


def ndvi_series(field: dict, day: date):
    """NDVI and NDMI series of the field, read like run_day.satellite_indicators (the whole field cluster if the field is small)."""
    scope, clean = measure_scope(field)
    points = [(c["lat"], c["lon"]) for c in (clean or field["grid"]["cells"])]
    if scope.value == "cum_ruong":
        stack = appeears.read_stack(SAT_DIR, appeears.LAYERS["hls_s30_ndvi"], until=day)
        if stack:
            from rasterio.transform import xy
            from rasterio.warp import transform as tr

            cluster = cluster_pixels(stack, [stack.rc_of(*p) for p in points])
            xs, ys = zip(*[xy(stack.transform, r, c) for r, c in cluster])
            lons, lats = tr(stack.crs, "EPSG:4326", list(xs), list(ys))
            points = list(zip(lats, lons))

    def hls(layer: str):
        parts = [appeears.read_layer(SAT_DIR, appeears.LAYERS[f"hls_{x}_{layer}"], points=points).until(day) for x in ("s30", "l30")]
        return appeears.merge(*[s for s in parts if s.values] or parts[:1], name=layer.upper())

    vh = opera_rtc.read_vh_series(RADAR_DIR, points=points).until(day) if RADAR_DIR.exists() else None
    return hls("ndvi"), hls("ndmi"), vh, scope.value, len(points)


def heat(t2m: dict[date, float], a: date, b: date, *, base: float, cap: float | None = None) -> tuple[float, int]:
    """Heat sum from a to b (both ends included) and the number of days with missing data."""
    total, missing, d = 0.0, 0, a
    while d <= b:
        v = t2m.get(d)
        if v is None:
            missing += 1
        else:
            total += max(0.0, (min(v, cap) if cap else v) - base)
        d += timedelta(days=1)
    return round(total, 1), missing


def season_kind(sow: date) -> str:
    """Season name by sowing month (Mekong Delta calendar: Winter–Spring sown 11–1, Summer–Autumn 4–6, Autumn–Winter 7–9)."""
    m = sow.month
    if m in (11, 12, 1, 2):
        return "Dong Xuan"
    if m in (3, 4, 5, 6):
        return "He Thu"
    return "Thu Dong"


def plot(ndvi, vh, rows, path: Path) -> None:
    """NDVI (HLS) and VH (radar) over time, marking each season's sowing date, NDVI peak and harvest window."""
    try:
        import matplotlib
    except ImportError:  # the pipeline venv has no matplotlib: skip the chart
        print("Không có matplotlib, bỏ qua biểu đồ", file=sys.stderr)
        return
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt

    fig, ax = plt.subplots(figsize=(13, 4.5))
    xs = sorted(ndvi.values)
    ax.plot(xs, [ndvi.values[d] for d in xs], "o-", color="#2a7d4f", ms=3, lw=1, label="NDVI (HLS, trời quang)")
    ax.set_ylim(-0.1, 1.0)
    ax.set_ylabel("NDVI")
    if vh and vh.values:
        ax2 = ax.twinx()
        vx = sorted(vh.values)
        ax2.plot(vx, [vh.values[d] for d in vx], ".", color="#6b6b9e", ms=3, alpha=0.6, label="VH radar (dB)")
        ax2.set_ylabel("VH (dB)")
    for r in rows:
        color = "#1f5fbf" if r["harvest_usable"] else "#b0b0b0"
        sow = date.fromisoformat(r["sow"])
        ax.axvline(sow, color=color, lw=1, ls="--")
        pk = date.fromisoformat(r["peak_ndvi_date"])
        ax.plot([pk], [r["peak_ndvi"]], "v", color="#c0392b" if r["usable"] else "#e8a09a", ms=8)
        lo, hi = (date.fromisoformat(x) for x in r["harvest_window"])
        ax.axvspan(lo, hi, color=color, alpha=0.25)
    ax.set_title("Thửa Trà Cú 2016–2020: nét đứt = ngày sạ, tam giác = đỉnh NDVI, dải = khoảng gặt (xanh: vụ dùng được)")
    ax.legend(loc="lower left", fontsize=8)
    fig.tight_layout()
    fig.savefig(path, dpi=130)
    plt.close(fig)


def main() -> dict:
    sys.stdout.reconfigure(encoding="utf-8")
    field = json.loads(FIELD.read_text(encoding="utf-8"))
    ndvi, ndmi, vh, scope, n_points = ndvi_series(field, LAST_DAY)
    flood = optical_flood(ndvi, ndmi)
    seasons = find_seasons(ndvi, LAST_DAY, flood=flood, vh=vh)
    c = field["centroid"]
    first = min(ndvi.values)
    t2m = power.fetch(c["lat"], c["lon"], date(first.year, 1, 1), LAST_DAY, cache_dir=CACHE_DIR)["T2M"].values
    crop = load_crop("lua")

    rows = []
    for s in seasons:
        sow, sow_why = season_sow(s)
        clear = sorted(d for d in ndvi.values if sow <= d <= s.end)
        reasons = []
        if not clear:
            continue
        # The peak comes from clear-sky optical images; s.peak may be a radar pass that find_seasons inserted as a "green point".
        peak = max(clear, key=lambda d: ndvi.values[d])
        if peak != s.peak:
            reasons_peak = f"find_seasons lấy đỉnh {s.peak.isoformat()} (radar), dùng ảnh quang học"
        else:
            reasons_peak = None
        before = [d for d in clear if d < peak]
        after = [d for d in clear if d > peak]
        bracket = bool(before and after and (peak - before[-1]).days <= PEAK_BRACKET_DAYS and (after[0] - peak).days <= PEAK_BRACKET_DAYS)
        if not s.rice:
            reasons.append("không thấy ruộng ngập đầu vụ" if s.rice is False else "không rõ có ngập đầu vụ")
        if s.ongoing:
            reasons.append("vụ chưa kết thúc trong dữ liệu")
        if not bracket:
            reasons.append(f"đỉnh NDVI không có ảnh sạch hai phía trong {PEAK_BRACKET_DAYS} ngày")
        if s.gap_warning:
            reasons.append("có quãng mây dài trong vụ")
        heading_days = (peak - sow).days
        harvest_days = (s.end - sow).days
        if not (45 <= heading_days <= 85):
            reasons.append(f"đỉnh ở ngày {heading_days}, ngoài khoảng 45–85 ngày của lúa 90–105 ngày")
        if not (75 <= harvest_days <= 130):
            reasons.append(f"ruộng trống lại ở ngày {harvest_days}, ngoài khoảng 75–130")
        g = {
            "tro_base10": heat(t2m, sow, peak, base=crop.base_temp_c),
            "tro_base10_cap30": heat(t2m, sow, peak, base=crop.base_temp_c, cap=30),
            "tro_base8": heat(t2m, sow, peak, base=8),
            "gat_base10": heat(t2m, sow, s.end, base=crop.base_temp_c),
            "gat_base10_cap30": heat(t2m, sow, s.end, base=crop.base_temp_c, cap=30),
            "gat_base8": heat(t2m, sow, s.end, base=8),
        }
        # The harvest date lies between the last time the crop is seen (optical or radar) and the first time the field is seen bare.
        seen = [d for d in clear if d < s.end] + ([d for d in vh.values if sow < d < s.end] if vh else [])
        harvest_lo = max(seen) if seen else sow
        radar_obs = len([d for d in vh.values if sow <= d <= s.end]) if vh else 0
        harvest_ok = bool(s.rice) and not s.ongoing and 75 <= harvest_days <= 130 and (s.end - harvest_lo).days <= 30
        rows.append({
            "vu": season_kind(sow),
            "sow": sow.isoformat(),
            "sow_why": sow_why,
            "peak_ndvi_date": peak.isoformat(),
            "peak_note": reasons_peak,
            "peak_ndvi": ndvi.values[peak],
            "peak_neighbors": [before[-1].isoformat() if before else None, after[0].isoformat() if after else None],
            "bare_after": s.end.isoformat(),
            "heading_days": heading_days,
            "harvest_days": harvest_days,
            "clear_images": len(clear),
            "radar_obs": radar_obs,
            "harvest_window": [harvest_lo.isoformat(), s.end.isoformat()],
            "harvest_window_days": [(harvest_lo - sow).days, harvest_days],
            "gdd_harvest_window_base10": [heat(t2m, sow, harvest_lo, base=crop.base_temp_c)[0], g["gat_base10"][0]],
            "gdd_per_day_to_bare": round(g["gat_base10"][0] / (harvest_days + 1), 2),
            "harvest_usable": harvest_ok,
            "rice": s.rice,
            "gdd": {k: v[0] for k, v in g.items()},
            "gdd_missing_days": max(v[1] for v in g.values()),
            "mean_t2m_to_peak": round(g["tro_base10"][0] / max(1, heading_days + 1) + crop.base_temp_c, 2),
            "usable": not reasons,
            "excluded_because": reasons,
        })

    ok = [r for r in rows if r["usable"]]

    def summary(key: str) -> dict | None:
        vals = sorted(r["gdd"][key] for r in ok)
        if not vals:
            return None
        return {"n": len(vals), "median": round(statistics.median(vals)), "min": round(vals[0]), "max": round(vals[-1]),
                "stdev": round(statistics.stdev(vals)) if len(vals) > 1 else None}

    def days_summary(key: str) -> dict | None:
        vals = sorted(r[key] for r in ok)
        return {"n": len(vals), "median": statistics.median(vals), "min": vals[0], "max": vals[-1]} if vals else None

    by_kind = {}
    for kind in sorted({r["vu"] for r in ok}):
        sub = [r for r in ok if r["vu"] == kind]
        by_kind[kind] = {"n": len(sub), "tro_base10_median": round(statistics.median(r["gdd"]["tro_base10"] for r in sub)),
                         "gat_base10_median": round(statistics.median(r["gdd"]["gat_base10"] for r in sub)),
                         "heading_days_median": statistics.median(r["heading_days"] for r in sub)}

    hv = [r for r in rows if r["harvest_usable"]]
    harvest = None
    if hv:
        lo = sorted(r["gdd_harvest_window_base10"][0] for r in hv)
        hi = sorted(r["gdd_harvest_window_base10"][1] for r in hv)
        harvest = {"n": len(hv), "lo_median": round(statistics.median(lo)), "hi_median": round(statistics.median(hi)),
                   "lo_min": round(lo[0]), "hi_max": round(hi[-1]),
                   "days_lo_median": statistics.median(r["harvest_window_days"][0] for r in hv),
                   "days_hi_median": statistics.median(r["harvest_window_days"][1] for r in hv)}
        # Does GDD make seasons more even than day counts: compare the coefficient of variation (std / mean).
        dh = [r["harvest_window_days"][1] for r in hv]
        gh = [r["gdd_harvest_window_base10"][1] for r in hv]
        harvest["cv_days_pct"] = round(100 * statistics.stdev(dh) / statistics.mean(dh), 1)
        harvest["cv_gdd_pct"] = round(100 * statistics.stdev(gh) / statistics.mean(gh), 1)
        harvest["peak_days_all_harvest_usable"] = [r["heading_days"] for r in hv]
        harvest["peak_gdd_all_harvest_usable"] = [r["gdd"]["tro_base10"] for r in hv]

    # The "17 °C·day per day" factor: mean daily GDD by month, POWER 2007–2025 (full years).
    t_all = power.fetch(c["lat"], c["lon"], date(2007, 1, 1), date(2025, 12, 31), cache_dir=CACHE_DIR)["T2M"].values
    by_month: dict[int, list[float]] = {}
    for d, v in t_all.items():
        by_month.setdefault(d.month, []).append(max(0.0, v - crop.base_temp_c))
    monthly = {m: round(statistics.mean(v), 2) for m, v in sorted(by_month.items())}
    yearly = round(statistics.mean(x for v in by_month.values() for x in v), 2)
    # The current day-based calendar (stages) converted to GDD by each sowing month's climate: day 60 (heading) and 75 (ripening).
    def clim_gdd(sow_month: int, days: int, base: float) -> float:
        tot = 0.0
        for y in range(2007, 2025):
            d0 = date(y, sow_month, 15)
            tot += heat(t_all, d0, d0 + timedelta(days=days - 1), base=base)[0]
        return round(tot / 18)
    clim = {m: {"d60": clim_gdd(m, 60, crop.base_temp_c), "d75": clim_gdd(m, 75, crop.base_temp_c), "d95": clim_gdd(m, 95, crop.base_temp_c)} for m in (1, 5, 6, 10, 12)}

    result = {
        "field": field.get("id", "thua-mau"),
        "measure_scope": scope,
        "points": n_points,
        "ndvi_images": len(ndvi.values),
        "ndvi_first": first.isoformat(),
        "ndvi_last": max(ndvi.values).isoformat(),
        "radar": bool(vh and vh.values),
        "seasons_found": len(rows),
        "seasons_usable": len(ok),
        "current": CURRENT,
        "summary": {k: summary(k) for k in rows[0]["gdd"]} if rows else {},
        "heading_days": days_summary("heading_days"),
        "harvest_days": days_summary("harvest_days"),
        "by_kind": by_kind,
        "harvest": harvest,
        "gdd_per_day_monthly_2007_2025": monthly,
        "gdd_per_day_mean_2007_2025": yearly,
        "climatology_gdd_from_sow_15th": clim,
        "seasons": rows,
        "series": {"ndvi": {d.isoformat(): v for d, v in sorted(ndvi.values.items())},
                   "vh": {d.isoformat(): v for d, v in sorted(vh.values.items())} if vh else {}},
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    plot(ndvi, vh, rows, OUT.with_name("ndvi_tra_cu.png"))
    OUT.write_text(json.dumps(result, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return result


if __name__ == "__main__":
    main()
