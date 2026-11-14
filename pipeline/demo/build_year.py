"""Build the 365-day demo package: run the exact run() of run_day.py for every day (hard rule 6).

Example (run inside pipeline/):
    .venv/bin/python -m demo.build_year --start 2026-08-27 --end 2027-08-26 --sow-date 2026-08-27 --source synthetic

Real build for the Tra Cu field, demo year 9/2019 – 8/2020, sowing dates taken from satellite (the exact command
behind the committed package in demo/goi/tra-cu-2019-2020/; tests/test_khoa_goi_demo.py checks that it matches):
    .venv/bin/python -m demo.build_year --start 2019-09-01 --end 2020-08-31 --source power \
        --sat-dir data/raw/tra-cu/appeears-A-evi --radar-dir data/raw/tra-cu/rtc-s1-thua/clip \
        --smap-dir data/raw/tra-cu/appeears-C --dem data/raw/tra-cu/nasadem/n09e106.hgt \
        --forecast-archive demo/du-bao/tra-cu-2019-2020.json
Data for this command: appeears-A-evi holds AppEEARS requests A1–A4 resubmitted with the EVI layer
(docs/huong-dan-lay-du-lieu-earthdata.md section 4, downloaded with `python -m ingest.appeears`, then the appeears-A
folder renamed); rtc-s1-thua/clip holds VH, VV and mask radar for 4/2016–8/2020 fetched with ingest/field_sat.sync_radar using
the box of contracts/field.example.json; nasadem/n09e106.hgt is fetched with ingest/field_sat.sync_dem.
Rain comes from NASA POWER only, so --imerg-cache is not needed. The simulated forecast archive
(observations plus noise, idea doc §11.1) is built once with demo.forecast_archive and kept outside the package folder.

The package is written with the same paths as Firebase Hosting (contracts/README.md), so the app and the web fallback read
the demo package exactly like the live data:
    <out>/manifest.json
    <out>/fields/<field_id>/<YYYY-MM-DD>.json

The data table is loaded once for the whole range, plus 10 years of history. Each day D gets exactly the part of the table
that run_day.py sees when run for day D alone (from history_start(D)), so the packaged file matches a live run.
On day D, run() only uses data up to D (hard rule 5); tests/test_demo.py checks both properties."""

from __future__ import annotations

import argparse
import json
import re
import sys
from dataclasses import dataclass
from datetime import date, timedelta
from pathlib import Path

from core.series import Series, Table
from export.daily import SCHEMA_VERSION, write_daily
from ingest.forecast import load_archive
from run_day import CLIMATE_KEYS, DEFAULT_FIELD, PIPELINE_DIR, climate_start, history_start, load_table, run

MANIFEST_VERSION = "0.1.0"
DAY_FILE = re.compile(r"^\d{4}-\d{2}-\d{2}\.json$")


@dataclass(frozen=True)
class Season:
    crop: str
    sow: date
    length_days: int


def season_on(seasons: list[Season], day: date) -> Season | None:
    """Season running on [day]: the season with the latest sowing date not after [day]."""
    if not seasons:
        return None  # sowing dates taken from satellite
    found = [s for s in seasons if s.sow <= day]
    if not found:
        raise ValueError(f"Chưa có vụ nào gieo trước ngày {day.isoformat()}")
    return max(found, key=lambda s: s.sow)


def _from(table: Table, first: date, clim_first: date) -> Table:
    """Drop the part of the table before [first] (climate baseline series: before [clim_first]), to match the table run_day.py
    loads when running a single day."""
    out = {}
    for k, s in table.items():
        lo = clim_first if k in CLIMATE_KEYS else first
        out[k] = Series(s.variable, s.unit, s.source, {d: v for d, v in s.values.items() if d >= lo})
    return out


def build(
    *,
    field: dict,
    start: date,
    end: date,
    seasons: list[Season],
    table: Table,
    source: str,
    out_dir: Path,
    sat_dir: Path | None = None,
    radar_dir: Path | None = None,
    dem_path: Path | None = None,
    crop: str = "lua",
    season_length: int = 95,
    forecast_archive: dict | None = None,
) -> Path:
    """Write one file per day from [start] to [end] plus manifest.json. Returns the manifest path."""
    if end < start:
        raise ValueError("Ngày cuối phải sau ngày đầu")
    seasons = sorted(seasons, key=lambda s: s.sow)
    if not seasons and sat_dir is None:
        raise ValueError("Không có ngày gieo: ghi --sow-date, hoặc cho --sat-dir để lấy từ vệ tinh")
    season_on(seasons, start)  # fail early if the first day has no season
    seen_sows: dict[str, None] = {}

    synthetic_data = source == "synthetic"
    folder = out_dir / "fields" / field["field_id"]
    # Delete the day files of the previous build so the package holds no days outside the new range. Also delete latest.json
    # if present: it belongs to a later day, and the demo app reading it would look ahead (hard rule 5).
    if folder.exists():
        for old in folder.iterdir():
            if DAY_FILE.match(old.name) or old.name == "latest.json":
                old.unlink()

    tables: dict[date, Table] = {}  # history_start only changes by year, so the table is cut once per year
    day = start
    count = 0
    while day <= end:
        s = season_on(seasons, day)
        first = history_start(day)
        if first not in tables:
            tables[first] = _from(table, first, climate_start(day))
        doc = run(
            field=field,
            day=day,
            crop=s.crop if s else crop,
            sow=s.sow if s else None,
            season_length=s.length_days if s else season_length,
            table=tables[first],
            synthetic_data=synthetic_data,
            sat_dir=sat_dir,
            radar_dir=radar_dir,
            dem_path=dem_path,
            forecast_archive=forecast_archive,
        )
        if doc.get("season", {}).get("sow_date"):
            seen_sows[doc["season"]["sow_date"]] = None
        write_daily(doc, out_dir, latest=False)
        count += 1
        day += timedelta(days=1)

    manifest = {
        "schema_version": MANIFEST_VERSION,
        "daily_schema_version": SCHEMA_VERSION,
        "field_id": field["field_id"],
        "start": start.isoformat(),
        "end": end.isoformat(),
        "days": count,
        "path": f"fields/{field['field_id']}/<YYYY-MM-DD>.json",
        "data_source": source,
        "seasons": [
            {"crop": s.crop, "sow_date": s.sow.isoformat(), "expected_length_days": s.length_days} for s in seasons
        ] or [
            # Sowing dates from satellite: list the sowing dates used in the package, in order.
            {"crop": crop, "sow_date": d, "expected_length_days": season_length} for d in seen_sows
        ],
        # Idea doc §11.1: without historical forecasts, use observations plus noise, and say so here.
        "forecast_substitutes": [
            {
                "field": "forecast",
                "method": "quan trắc cộng sai số",
                "note": f"{forecast_archive['source']}: không có bản dự báo đã phát hành ở từng ngày của năm demo ở dạng máy đọc được. Mỗi ngày D lấy NASA POWER đo được của 5 ngày sau D rồi cộng sai số tăng theo số ngày đi trước (ingest/forecast.py). Nguy cơ bệnh có dùng khối này.",
            }
        ] if forecast_archive and forecast_archive.get("simulated_from_observations") else [],
    }
    if synthetic_data:
        manifest["_note"] = "Dữ liệu giả, không dùng cho bài nộp."
    path = out_dir / "manifest.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return path


def main(argv: list[str] | None = None) -> Path:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--start", required=True, type=date.fromisoformat, help="Ngày đầu của gói, YYYY-MM-DD")
    ap.add_argument("--end", required=True, type=date.fromisoformat, help="Ngày cuối của gói, YYYY-MM-DD")
    ap.add_argument(
        "--sow-date",
        action="append",
        type=date.fromisoformat,
        help="Ngày gieo của từng vụ, ghi nhiều lần nếu có nhiều vụ. Mặc định: ngày đầu",
    )
    ap.add_argument("--crop", default="lua")
    ap.add_argument("--season-length", type=int, default=95)
    ap.add_argument("--field", type=Path, default=DEFAULT_FIELD, help="File thửa theo contracts/field.example.json")
    ap.add_argument("--source", choices=["synthetic", "power"], default="synthetic")
    ap.add_argument("--cache-dir", type=Path, default=PIPELINE_DIR / "data" / "cache")
    ap.add_argument("--sat-dir", type=Path, default=None, help="Thư mục ảnh AppEEARS; có thì tính chỉ số vệ tinh, và lấy ngày gieo từ vệ tinh khi không ghi --sow-date")
    ap.add_argument("--radar-dir", type=Path, default=None, help="Thư mục bản cắt OPERA RTC-S1")
    ap.add_argument("--dem", type=Path, default=None, help="File ô NASADEM (.hgt) chứa thửa, cho nhận diện nhóm cây")
    ap.add_argument("--imerg-cache", type=Path, default=None, help="File cache mưa IMERG. Hiện không dùng: mưa chỉ lấy từ POWER")
    ap.add_argument("--smap-dir", type=Path, default=None, help="Thư mục CSV SMAP của AppEEARS")
    ap.add_argument("--forecast-archive", type=Path, default=None, help="Kho dự báo theo ngày phát hành; dựng bằng demo.forecast_archive")
    ap.add_argument("--out", type=Path, default=PIPELINE_DIR / "out" / "demo")
    args = ap.parse_args(argv)

    field = json.loads(args.field.read_text(encoding="utf-8"))
    if args.sow_date:
        seasons = [Season(args.crop, d, args.season_length) for d in args.sow_date]
    elif args.sat_dir:
        seasons = []  # taken from satellite
    else:
        seasons = [Season(args.crop, args.start, args.season_length)]
    # Load once for the whole range: from history_start(first day) to the last day.
    table = load_table(args.source, field, args.end, args.cache_dir, first_day=history_start(args.start), imerg_cache=args.imerg_cache, smap_dir=args.smap_dir)
    path = build(
        field=field, start=args.start, end=args.end, seasons=seasons, table=table, source=args.source, out_dir=args.out,
        sat_dir=args.sat_dir, radar_dir=args.radar_dir, dem_path=args.dem, crop=args.crop, season_length=args.season_length,
        forecast_archive=load_archive(args.forecast_archive) if args.forecast_archive else None,
    )
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    print(f"Đã ghi gói demo {args.start} → {args.end}: {path}")
    return path


if __name__ == "__main__":
    main()
