"""Build the simulated forecast archive for the demo package: NASA POWER observations plus noise (idea doc §11.1).

The 2019–2020 demo year has no machine-readable archive of issued forecasts, so for each issue date D
the observations of the 5 days after D are taken and noise is added (ingest/forecast.py). The archive lives outside the package
folder and is an input of build_year (--forecast-archive), like a real forecast archive. On day D, run() only reads
the release issued on D.

Example (run inside pipeline/), Tra Cu field:
    .venv/bin/python -m demo.forecast_archive --start 2019-09-01 --end 2020-08-31 \\
        --out demo/du-bao/tra-cu-2019-2020.json"""

from __future__ import annotations

import argparse
import json
from datetime import date, timedelta
from pathlib import Path

from ingest import forecast, power, synthetic
from run_day import DEFAULT_FIELD, PIPELINE_DIR


def main(argv: list[str] | None = None) -> Path:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--start", required=True, type=date.fromisoformat)
    ap.add_argument("--end", required=True, type=date.fromisoformat)
    ap.add_argument("--field", type=Path, default=DEFAULT_FIELD)
    ap.add_argument("--source", choices=["synthetic", "power"], default="power")
    ap.add_argument("--cache-dir", type=Path, default=PIPELINE_DIR / "data" / "cache")
    ap.add_argument("--out", type=Path, required=True)
    args = ap.parse_args(argv)

    field = json.loads(args.field.read_text(encoding="utf-8"))
    last = args.end + timedelta(days=forecast.HORIZON)
    if args.source == "power":
        table = power.fetch(field["centroid"]["lat"], field["centroid"]["lon"], args.start, last, cache_dir=args.cache_dir)
    else:
        table = synthetic.weather(args.start, last)
    arch = forecast.simulate(table, args.start, args.end)
    forecast.write_archive(arch, args.out)
    print(f"Đã ghi kho dự báo mô phỏng {args.start} → {args.end}: {args.out}")
    return args.out


if __name__ == "__main__":
    main()
