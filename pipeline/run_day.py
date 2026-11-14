"""Run the pipeline for one day of one field and write the index file per contracts/.

Example (run inside pipeline/):
    .venv/bin/python run_day.py --date 2026-10-01 --sow-date 2026-08-27 --source synthetic
    .venv/bin/python run_day.py --date 2026-10-01 --sow-date 2026-08-27 --source power

The same [run] function serves the daily run and the 365-day demo package (hard rule 6)."""

from __future__ import annotations

import argparse
import json
import sys
from datetime import date
from pathlib import Path

from core.series import Table
from export.daily import build_daily, write_daily
from indices.climate import rain_onset, soil_moisture_anomaly
from indices.disease import SEASON_NAMES, disease_risk, season_of
from indices.ecostress import confirm_deficit, upland_water_stress
from indices.knowledge import load_crop
from indices.neighbors import cluster_pixels, field_area_ha, measure_scope, surrounding_flooded
from indices.rules import load_rules
from core.series import Confidence, Indicator
from indices.soil_log import close_overdue, current_sow, find_seasons, greenness, optical_flood, season_events, soil_log
from indices.stage import progress_lag, stage_by_heat
from indices.water import field_water, flood_frequency, observations, water_events
from indices.weather import _effective_end, gdd, heat_days, rain_sum, rh2m, water_deficit, weekly_series
from ingest import bulletin, forecast, imerg, power, rynan, synthetic

PIPELINE_DIR = Path(__file__).resolve().parent
DEFAULT_FIELD = PIPELINE_DIR.parent / "contracts" / "field.example.json"

# Years of history for the "normal year" comparison.
HISTORY_YEARS = 10
# IMERG climate-baseline series goes back [CLIMATE_YEARS] years (currently unused: rain comes from POWER only).
CLIMATE_YEARS = 30
# Series in the table that are not from NASA POWER: they do not count toward the `nasa_power` date of data_as_of.
NOT_POWER = ("PRECIP_IMERG", "PRECIP_IMERG_CLIM", "SM_ROOTZONE")
# Series fetched back to climate_start instead of history_start.
CLIMATE_KEYS = ("PRECIP_IMERG_CLIM",)


def satellite_indicators(field: dict, day: date, sat_dir: Path, radar_dir: Path | None = None, expected_length: int | None = None) -> tuple[dict, dict, list, object, object, list, object]:
    """Soil ledger, field water, flood frequency and surrounding fields from the AppEEARS images in [sat_dir]. Only images up to [day] are used.
    With [expected_length] (season length): an overdue running season hidden by clouds is closed by the overdue rule (soil_log.close_overdue).
    Returns (indicators, latest image date per source, seasons found, optical flooding series, VH series,
    satellite observations classified for water, ECOSTRESS ESI series)."""
    from ingest import appeears

    scope, clean = measure_scope(field)
    points = [(c["lat"], c["lon"]) for c in (clean or field["grid"]["cells"])]

    def hls(layer: str, pts) -> object:
        parts = [appeears.read_layer(sat_dir, appeears.LAYERS[f"hls_{x}_{layer}"], points=pts).until(day) for x in ("s30", "l30")]
        return appeears.merge(*[s for s in parts if s.values] or parts[:1], name=layer.upper())

    if scope.value == "cum_ruong":
        stack = appeears.read_stack(sat_dir, appeears.LAYERS["hls_s30_ndvi"], until=day)
        if stack:
            # Read the series over the whole field cluster (centers of the cluster's pixels).
            from rasterio.transform import xy
            from rasterio.warp import transform as tr

            cluster = cluster_pixels(stack, [stack.rc_of(*p) for p in points])
            xs, ys = zip(*[xy(stack.transform, r, c) for r, c in cluster])
            lons, lats = tr(stack.crs, "EPSG:4326", list(xs), list(ys))
            points = list(zip(lats, lons))
    evi, ndvi, lswi = hls("evi", points), hls("ndvi", points), hls("ndmi", points)
    flood = optical_flood(evi, lswi)
    vh = None
    if radar_dir is not None and radar_dir.exists():
        from ingest import opera_rtc

        vh = opera_rtc.read_vh_series(radar_dir, points=points).until(day)
    out = dict(soil_log(ndvi, day, flood=flood, vh=vh))
    seasons = find_seasons(ndvi, day, flood=flood, vh=vh)
    if expected_length is not None:
        seasons = close_overdue(seasons, day, ndvi=ndvi, vh=vh, expected_length=expected_length)
    out["measure_scope"] = scope
    obs = observations(day, ndvi=ndvi, flood=flood, vh=vh)
    out["field_water"] = field_water(obs, day)
    out["flood_frequency"] = flood_frequency(obs, seasons, day)
    out["ndvi"] = greenness(ndvi, day)
    out["_ndvi_series"] = ndvi  # for greenness in the weekly series (not an indicator, not exported)
    esi = appeears.read_layer(sat_dir, appeears.LAYERS["ecostress_esi"], points=points).until(day)
    flood_stack = _flood_stack(appeears, sat_dir, day)
    c = field["centroid"]
    if flood_stack:
        center = flood_stack.rc_of(c["lat"], c["lon"])
        own = [flood_stack.rc_of(*p) for p in points]
        out["neighbor_flooded_pct"] = surrounding_flooded(flood_stack, center, day, exclude=own)
    else:
        out["neighbor_flooded_pct"] = surrounding_flooded(None, (0, 0), day)
    out.update(crop_indicators(field, day, sat_dir, radar_dir, points=points, ndvi=ndvi, lswi=lswi, vh=vh, hls=hls,
                               flood_freq=out["flood_frequency"].value))
    if scope.value == "cum_ruong":
        # Small field: these numbers come from the surrounding field cluster, not from the field's own pixels (idea doc §3.2).
        for key in CLUSTER_KEYS:
            if key in out and out[key].value is not None:
                out[key] = _with_reason(out[key], CLUSTER_REASON)
    as_of = {}
    if ndvi.values:
        as_of["nasa_hls"] = max(ndvi.values)
    if vh is not None and vh.values:
        as_of["nasa_opera_rtc"] = max(vh.values)
    if esi.values:
        as_of["nasa_ecostress"] = max(esi.values)
    return out, as_of, seasons, flood, vh, obs, esi


def crop_indicators(field: dict, day: date, sat_dir: Path, radar_dir: Path | None, *, points, ndvi, lswi, vh, hls, flood_freq: float | None = None) -> dict:
    """Crop group of the field (`crop_group`, indices/crop_type.py) and comparison with the surrounding field area of the same group
    (`peer_same_crop_pct`, `peer_sync_sow_pct`, `peer_ndvi_gap`, indices/peers.py). The flood history ([flood_freq], `flood_frequency`)
    only adjusts confidence; NASADEM elevation is no longer used (meter-level error, measured in 2000).
    Without EVI, NDWI or VV (older demo downloads lack them) the rules use NDVI and skip those signs."""
    from indices.crop_type import crop_history, current_crop, recent_call
    from indices.peers import peer_comparison
    from ingest import appeears

    evi, ndwi = hls("evi", points), hls("ndwi", points)
    vv = None
    if radar_dir is not None and radar_dir.exists():
        from ingest import opera_rtc

        vv = opera_rtc.read_vv_series(radar_dir, points=points).until(day)
    calls = crop_history(
        ndvi, day,
        evi=evi if evi.values else None, lswi=lswi, vh=vh, vv=vv if vv is not None and vv.values else None,
        ndwi=ndwi if ndwi.values else None, flood_freq=flood_freq,
    )
    from indices.crop_type import season_history

    out = {"crop_group": current_crop(calls, day), "_season_history": season_history(calls)}
    ndvi_stack = appeears.read_stack(sat_dir, appeears.LAYERS["hls_s30_ndvi"], until=day)
    lswi_stack = appeears.read_stack(sat_dir, appeears.LAYERS["hls_s30_ndmi"], until=day)
    field_rc = [ndvi_stack.rc_of(c["lat"], c["lon"]) for c in field["grid"]["cells"]] if ndvi_stack else []
    out.update(peer_comparison(ndvi_stack, field_rc, day, lswi_stack=lswi_stack, field_call=recent_call(calls, day), field_area_ha=field_area_ha(field)))
    return out


def _flood_stack(appeears, sat_dir: Path, day: date):
    """Per-pixel flooding index stack: LSWI + 0.05 − EVI (≥ 0 when EVI ≤ 0.35 and LSWI > 0.05; Xiao 2005, Zhao 2026).

    Merges HLS S30 (Sentinel-2) and L30 (Landsat) when both share a grid (Tra Cu field: both 42 × 42 pixels
    UTM 48N). On days with both, pixels clear in both are averaged, pixels clear in one
    product take that product. With different grids only S30 is used."""
    import numpy as np

    r = load_rules()["seasons"]
    off, evi_max, lswi_min = r["lswi_offset"], r["flood_evi_max"], r["flood_lswi_min"]

    def one(sensor: str):
        ev = appeears.read_stack(sat_dir, appeears.LAYERS[f"hls_{sensor}_evi"], until=day)
        lw = appeears.read_stack(sat_dir, appeears.LAYERS[f"hls_{sensor}_ndmi"], until=day)
        if not ev or not lw or ev.shape != lw.shape:
            return None
        layers = {}
        for d, (v, ok) in ev.layers.items():
            if d in lw.layers:
                lv, lok = lw.layers[d]
                score = np.where((v <= evi_max) & (lv > lswi_min), lv + off - v, -1.0)
                layers[d] = (score, ok & lok)
        return appeears.Stack(layers, ev.transform, ev.crs, ev.shape)

    s30, l30 = one("s30"), one("l30")
    if s30 is None:
        return l30
    if l30 is None or l30.shape != s30.shape or l30.transform != s30.transform:
        return s30
    layers = dict(l30.layers)
    for d, (v, ok) in s30.layers.items():
        if d in layers:
            lv, lok = layers[d]
            both = ok & lok
            merged = np.where(both, (v + lv) / 2, np.where(ok, v, lv))
            layers[d] = (merged, ok | lok)
        else:
            layers[d] = (v, ok)
    return appeears.Stack(dict(sorted(layers.items())), s30.transform, s30.crs, s30.shape)


FALLOW_REASON = "ruộng đang nghỉ, vệ tinh chưa thấy vụ mới"
# Indicators read from the field's points; for a small field those points are the surrounding field cluster.
CLUSTER_KEYS = ("ndvi", "field_water", "flood_frequency", "consecutive_rice_seasons", "fallow_days_per_year", "cash_crop_seasons_5y", "soil_rest_status")
CLUSTER_REASON = "đo chung cho cụm ruộng quanh thửa vì mỗi ô ảnh vệ tinh rộng 30 m, lớn so với thửa"


def trusted_value(ind: Indicator) -> float | None:
    """Value of a station indicator that may drive a warning: only at "medium" confidence or above, i.e. a recent reading
    from a station file marked verified (ingest/rynan.py). Unverified or stale counts stay visible but warn nothing (hard rule 2)."""
    return ind.value if ind.confidence.level in ("vua", "cao") else None


def _with_reason(ind: Indicator, extra: str) -> Indicator:
    from dataclasses import replace

    return replace(ind, confidence=Confidence(ind.confidence.level, f"{ind.confidence.reason}; {extra}"))


def run(
    *,
    field: dict,
    day: date,
    crop: str,
    sow: date | None,
    season_length: int,
    table: Table,
    synthetic_data: bool,
    sat_dir: Path | None = None,
    radar_dir: Path | None = None,
    forecast_archive: dict | None = None,
    rynan_stations: tuple | None = None,
) -> dict:
    """Compute the indicators of [day] from the shared table [table] (and the satellite images in [sat_dir] when present). Only data up to [day] is used.

    [sow] None: take the sowing date from satellite (needs [sat_dir]). For a fallow field the season-based indicators stay empty.
    [forecast_archive]: forecast archive keyed by issue date (ingest/forecast.py); only the release issued on [day] is read.
    [rynan_stations]: Mekong Rynan stations (ingest/rynan.py); None reads knowledge/local-sources/rynan-*.json."""
    params = load_crop(crop)
    # Field files uploaded by the app only have a boundary and no grid cells: build 30 m grid cells inside the boundary.
    from ingest.geo import with_grid

    field = with_grid(field)
    lat = field["centroid"]["lat"]
    indicators: dict = {}
    events: list | None = None
    sat_as_of: dict = {}
    sow_source = None
    esi = None
    rice = crop == "lua"
    if sat_dir is not None:
        sat, sat_as_of, seasons, flood, vh, obs, esi = satellite_indicators(field, day, sat_dir, radar_dir, season_length)
        # The 15-season strip in the Soil Ledger tab is not an indicator (no value, no unit), so it is exported as its own key.
        history = sat.pop("_season_history", None)
        ndvi_series = sat.pop("_ndvi_series", None)
        events = sorted(season_events(seasons, day) + water_events(obs, seasons, day), key=lambda e: (e["date"], e["type"]))
        live = [s for s in seasons if s.ongoing and s.start <= day]
        if live and live[-1].rice:
            rice = True
        if sow is None:
            found = current_sow(seasons, day, flood=flood, vh=vh, expected_length=season_length)
            if found:
                sow, conf = found
                sow_source = "satellite"
                indicators["sow_date_estimate"] = Indicator(sow.isoformat(), "ngày", conf, ("NASA HLS", "NASA OPERA RTC-S1"))
            else:
                indicators["sow_date_estimate"] = Indicator(None, "ngày", Confidence("vua", FALLOW_REASON), ("NASA HLS", "NASA OPERA RTC-S1"))
    elif sow is None:
        raise ValueError("Không có ngày gieo: ghi --sow-date, hoặc cho --sat-dir để lấy từ vệ tinh")

    # Rain comes from NASA POWER only: IMERG Final lags by a few months, so the daily run
    # would never have it, only the demo package would. One source for every rain indicator (10-day rain, rainy-season
    # onset, weekly series) keeps the demo and the live app on the same computation. Normals use [HISTORY_YEARS] years.
    rain = table["PRECTOTCORR"]
    indicators["rain_10d"] = rain_sum(rain, day)
    indicators.update(rain_onset(rain, day))
    if "RH2M" in table:
        indicators["rh2m"] = rh2m(table["RH2M"], day)
    if "SM_ROOTZONE" in table:
        indicators["soil_moisture_anomaly"] = soil_moisture_anomaly(table["SM_ROOTZONE"], day)
    else:
        indicators["soil_moisture_anomaly"] = Indicator(None, "%", Confidence("thap", "chưa có số liệu ẩm đất từ vệ tinh"), ("NASA SMAP",))

    if sow is not None:
        indicators.update({
            "gdd": gdd(table["T2M"], sow, day, params),
            "water_deficit_7d": confirm_deficit(water_deficit(table, lat, sow, day, params), esi, day, rice=rice),
            "heat_days_35c": heat_days(table["T2M_MAX"], sow, day, params),
            "stage_by_heat": stage_by_heat(table["T2M"], sow, day, params),
            "progress_lag_days": progress_lag(table["T2M"], sow, day, params),
        })
    else:
        fallow = Confidence("vua", FALLOW_REASON)
        for key, unit in (("gdd", "°C·ngày"), ("water_deficit_7d", "mm"), ("heat_days_35c", "ngày"), ("stage_by_heat", "giai đoạn"), ("progress_lag_days", "ngày"), ("upland_water_stress", "chỉ số 0–1")):
            indicators[key] = Indicator(None, unit, fallow, ("NASA ECOSTRESS ESI",) if key == "upland_water_stress" else ())
    if sow is not None:
        indicators["upland_water_stress"] = upland_water_stress(esi, day, rice=rice)
    if sat_dir is not None:
        indicators.update(sat)
    else:
        indicators["measure_scope"] = measure_scope(field)[0]
    # Local station at the sluice gate (salinity, tide, water quality, light trap): what satellites cannot measure. Readings up to [day] only.
    station, station_day = rynan.indicators(lat, field["centroid"]["lon"], day, rynan_stations)
    indicators.update(station)

    season: dict = {"crop": crop}
    if sow is not None:
        day_in_season = (day - sow).days
        if crop == "lua":
            # The season name shows in the Season Plan and Crop Condition tabs; the app uses it to know which diseases are common this season (idea doc §9.1).
            season["season_name"] = f"Lúa {SEASON_NAMES[season_of(sow)]}"
        season.update({
            "sow_date": sow.isoformat(),
            "expected_length_days": season_length,
            "day_in_season": day_in_season,
        })
        if sow_source:
            season["sow_date_source"] = sow_source
        stage = params.stage_at(day_in_season)
        if stage:
            season["stage"] = stage

    # Disease risk (idea doc §9.4): the disease catalog only has rice diseases for now. The forecast is the release issued on [day],
    # and BVTV bulletins are only those signed up to [day] (hard rule 5).
    fc = forecast.block(forecast_archive, day)
    news = bulletin.latest(lat, field["centroid"]["lon"], day)
    # When this field is less green than same-crop, same-wave fields nearby, raise the confidence of the warning (idea doc §9.4);
    # not for fields under 0.5 ha, whose 30 m pixels all touch the dikes. The light-trap surge (bph_surge_ratio) raises the level only for
    # diseases with a risk_rule.light_trap_rule in knowledge/benh.json, and only when it is trusted (see trusted_value).
    peer = sat.get("peer_ndvi_gap") if sat_dir is not None else None
    rules = load_rules()
    risks = (
        disease_risk(table, sow=sow, day=day, params=params, forecast=fc, bulletin=news,
                     peer_gap=peer.value if peer is not None else None,
                     peer_gap_warn=rules["crop_type"]["peer_gap_warn"],
                     field_area_ha=field_area_ha(field), peer_min_area_ha=rules["small_field"]["min_area_ha"],
                     bph_surge=trusted_value(station[rynan.SURGE_KEY]))
        if crop == "lua" and sow is not None
        else None
    )

    last = min((d for d in (s.last_date(day) for k, s in table.items() if k not in NOT_POWER) if d is not None), default=None)
    notes = []
    if synthetic_data:
        notes.append("Dữ liệu giả, không dùng cho bài nộp.")
    if params.from_sample:
        notes.append("Ngưỡng nông học lấy từ pipeline/config/knowledge.sample.json [chưa xác minh].")
    elif params.team_fields:
        notes.append(f"Ngưỡng nông học: {', '.join(params.team_fields)} là tham số nhóm, chưa có nguồn (knowledge/crops/{params.crop}.json).")
    if load_rules()["_from_sample"]:
        notes.append("Ngưỡng vệ tinh, sổ đất, thửa nhỏ lấy từ pipeline/config/rules.sample.json [chưa xác minh].")
    as_of = {"nasa_power": last} if last else {}
    if "SM_ROOTZONE" in table and table["SM_ROOTZONE"].last_date(day):
        as_of["nasa_smap"] = table["SM_ROOTZONE"].last_date(day)
    as_of.update(sat_as_of)
    if station_day is not None:
        as_of["mekong_rynan"] = station_day
    return build_daily(
        field_id=field["field_id"],
        day=day,
        indicators=indicators,
        data_as_of=as_of,
        season=season,
        disease_risk=risks,
        # The weekly series (Crop Condition tab) runs to the last day with POWER data, like the weather indicators.
        # A fallow field has no season to split into weeks.
        weekly=_weekly(table, sow, last or day, params, ndvi_series if sat_dir is not None else None) if sow is not None else None,
        note=" ".join(notes) or None,
        season_events=events,
        forecast=fc,
        season_history=history if sat_dir is not None else None,
    )


def _weekly(table: Table, sow: date, end: date, params, ndvi) -> list[dict]:
    """Weekly series: rain and accumulated heat (NASA POWER); greenness is added when satellite images exist."""
    weekly = weekly_series(table, sow, end, params)
    if ndvi is None or not weekly:
        return weekly
    from indices.soil_log import weekly_greenness

    return weekly_greenness(weekly, ndvi, sow, end)


def history_start(day: date) -> date:
    """First day of the data table when computing [day]: start of the year, [HISTORY_YEARS] years back."""
    return date(day.year - HISTORY_YEARS, 1, 1)


def climate_start(day: date) -> date:
    """First day of the climate-baseline series (CLIMATE_KEYS) when computing [day]."""
    return date(day.year - CLIMATE_YEARS, 1, 1)


def load_table(
    source: str,
    field: dict,
    day: date,
    cache_dir: Path,
    *,
    first_day: date | None = None,
    imerg_cache: Path | None = None,
    smap_dir: Path | None = None,
) -> Table:
    """Data table from [first_day] (default history_start(day)) to [day]. The demo package loads it once for the whole range.

    [imerg_cache]: cache file of ingest/imerg.py; when given, the IMERG rain series (`PRECIP_IMERG`) is added to the table,
    plus a longer series (`PRECIP_IMERG_CLIM`, CLIMATE_YEARS years back). run() does not use it at the moment: rain comes
    from POWER only. Kept so it can be switched back on.
    [smap_dir]: AppEEARS SMAP CSV folder; when given, root-zone soil moisture (`SM_ROOTZONE`) is added."""
    start = first_day or history_start(day)
    if source == "synthetic":
        table = synthetic.weather(start, day)
    elif source == "power":
        c = field["centroid"]
        table = power.fetch(c["lat"], c["lon"], start, day, cache_dir=cache_dir)
    else:
        raise ValueError(f"Nguồn không biết: {source}")
    if imerg_cache is not None:
        s = imerg.from_cache(imerg_cache)
        table["PRECIP_IMERG"] = type(s)(s.variable, s.unit, s.source, s.between(start, day))
        clim_from = date(start.year - (CLIMATE_YEARS - HISTORY_YEARS), 1, 1)
        table["PRECIP_IMERG_CLIM"] = type(s)(s.variable, s.unit, s.source, s.between(clim_from, day))
    if smap_dir is not None:
        from ingest import appeears

        sm = appeears.read_smap(smap_dir).get("SM_ROOTZONE")
        if sm is not None:
            table["SM_ROOTZONE"] = type(sm)(sm.variable, sm.unit, "NASA SMAP SPL4SMGP", sm.between(start, day))
    return table


def forecast_archive_for(path: Path | None, source: str, field: dict, day: date, cache_dir: Path, *, today: date | None = None) -> dict | None:
    """Forecast archive for the run: the archive file when given; a POWER run for today itself uses Open-Meteo
    (which only has today's release); otherwise there is no forecast."""
    if path is not None:
        return forecast.load_archive(path)
    if source == "power" and day == (today or date.today()):
        c = field["centroid"]
        try:
            return forecast.fetch_open_meteo(c["lat"], c["lon"], day, cache_dir=cache_dir)
        except OSError as e:
            print(f"Không lấy được dự báo Open-Meteo, chạy tiếp không có dự báo: {e}", file=sys.stderr)
    return None


def main(argv: list[str] | None = None) -> Path:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--date", required=True, type=date.fromisoformat, help="Ngày tính, YYYY-MM-DD")
    ap.add_argument("--sow-date", type=date.fromisoformat, default=None, help="Ngày gieo, YYYY-MM-DD. Bỏ trống thì lấy từ vệ tinh (cần --sat-dir)")
    ap.add_argument("--crop", default="lua")
    ap.add_argument("--season-length", type=int, default=95)
    ap.add_argument("--field", type=Path, default=DEFAULT_FIELD, help="File thửa theo contracts/field.example.json")
    ap.add_argument("--source", choices=["synthetic", "power"], default="synthetic")
    ap.add_argument("--cache-dir", type=Path, default=PIPELINE_DIR / "data" / "cache")
    ap.add_argument("--radar-dir", type=Path, default=None, help="Thư mục bản cắt OPERA RTC-S1 (ví dụ data/raw/tra-cu/rtc-s1/clip), dùng để nhận ruộng ngập khi có mây")
    ap.add_argument("--sat-dir", type=Path, default=None, help="Thư mục ảnh AppEEARS (ví dụ data/raw/tra-cu/appeears-A); bỏ trống thì không tính sổ đất, ruộng xung quanh")
    ap.add_argument("--imerg-cache", type=Path, default=None, help="File cache mưa IMERG. Hiện không dùng: mưa chỉ lấy từ POWER")
    ap.add_argument("--smap-dir", type=Path, default=None, help="Thư mục CSV SMAP của AppEEARS (ví dụ data/raw/tra-cu/appeears-C)")
    ap.add_argument("--forecast-archive", type=Path, default=None, help="Kho dự báo theo ngày phát hành (gói demo: demo/du-bao/<gói>.json). Bỏ trống mà chạy POWER cho hôm nay thì lấy dự báo Open-Meteo")
    ap.add_argument("--out", type=Path, default=PIPELINE_DIR / "out")
    args = ap.parse_args(argv)

    field = json.loads(args.field.read_text(encoding="utf-8"))
    arch = forecast_archive_for(args.forecast_archive, args.source, field, args.date, args.cache_dir)
    table = load_table(args.source, field, args.date, args.cache_dir, imerg_cache=args.imerg_cache, smap_dir=args.smap_dir)
    doc = run(
        field=field,
        day=args.date,
        crop=args.crop,
        sow=args.sow_date,
        season_length=args.season_length,
        table=table,
        synthetic_data=args.source == "synthetic",
        sat_dir=args.sat_dir,
        radar_dir=args.radar_dir,
        forecast_archive=arch,
    )
    path = write_daily(doc, args.out)
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")  # the Windows console defaults to cp1252 and breaks Vietnamese output
    print(f"Đã ghi {path}")
    return path


if __name__ == "__main__":
    main()
