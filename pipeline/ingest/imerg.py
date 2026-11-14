"""IMERG Final daily rainfall, V07 (`GPM_3IMERGDF`), one 0.1° cell.

The Tra Cu field lies in the cell centered at 9.75, 106.25 (lon index 2862, lat index 997 on the grid −179.95 + 0.1·i;
docs/huong-dan-lay-du-lieu-earthdata.md, section 6). Final covers the whole demo year; Late is not used.

Two ways to fetch, both returning a Series:
- `fetch_opendap`: one OPeNDAP call per day for exactly one cell (needs Earthdata Login via ~/.netrc), cached per day.
- `read_giovanni_csv`: read a CSV downloaded by hand from Giovanni (Time Series, Area-Averaged)."""

from __future__ import annotations

import csv
import json
import re
from datetime import date, datetime, timedelta
from pathlib import Path

from core.series import Series

SOURCE = "NASA GPM IMERG Final"
COLLECTION = "C2723754864-GES_DISC"  # GPM_3IMERGDF V07 on Earthdata Cloud [unverified that it is still current]
LON_INDEX, LAT_INDEX = 2862, 997
CELL_CENTER = (9.75, 106.25)


def cell_index(lat: float, lon: float) -> tuple[int, int]:
    """(lon, lat) index of the 0.1° cell containing the point. IMERG grid: lon −179.95…179.95; lat −89.95…89.95."""
    return int((lon + 180) // 0.1), int((lat + 90) // 0.1)


def opendap_url(day: date, version: str = "V07B", lon_i: int = LON_INDEX, lat_i: int = LAT_INDEX) -> str:
    """OPeNDAP URL for one cell on one day. Tested for 1998, 2019 and 2020 with the V07B suffix."""
    gran = f"GPM_3IMERGDF.07%3A3B-DAY.MS.MRG.3IMERG.{day:%Y%m%d}-S000000-E235959.{version}.nc4"
    # The DAP4 .dap.csv form returns an empty rain cell when only one cell is requested, so DAP2 .ascii is used.
    ce = f"precipitation[0:0][{lon_i}:{lon_i}][{lat_i}:{lat_i}]"
    return f"https://opendap.earthdata.nasa.gov/collections/{COLLECTION}/granules/{gran}.ascii?{ce}"


_LAT_RE = re.compile(r"^precipitation\.lat\s*,\s*(-?[\d.]+)")
_VAL_RE = re.compile(r"^precipitation\.precipitation\[.*?lon=(-?[\d.]+)\]\s*,\s*(-?[\d.eE+]+)")


def parse_ascii(text: str) -> tuple[float | None, float | None, float | None]:
    """Parse the OPeNDAP .ascii (DAP2) response, of the form
    `precipitation.lat, 9.75` and `precipitation.precipitation[precipitation.time=14605][precipitation.lon=106.25], 3.2`.
    Returns (rain mm/day, lat, lon)."""
    rain = lat = lon = None
    for line in text.splitlines():
        line = line.strip()
        if m := _LAT_RE.match(line):
            lat = float(m.group(1))
        elif m := _VAL_RE.match(line):
            lon, rain = float(m.group(1)), float(m.group(2))
    return rain, lat, lon


def _one_day(session, d: date, tries: int = 3) -> tuple[str, float | None] | None:
    """Rain for one day. Returns None on network errors (nothing cached, the next run retries)."""
    import time

    for i in range(tries):
        try:
            r = session.get(opendap_url(d), timeout=120)
            if r.status_code == 404:
                return d.isoformat(), None
            r.raise_for_status()
            rain, lat, lon = parse_ascii(r.text)
            if (lat is not None and abs(lat - CELL_CENTER[0]) > 0.01) or (lon is not None and abs(lon - CELL_CENTER[1]) > 0.01):
                raise ValueError(f"Sai ô IMERG: nhận {lat}, {lon}")
            if rain is None:
                raise ValueError(f"Không đọc được mưa ngày {d}")
            return d.isoformat(), rain
        except ValueError:
            raise
        except Exception:  # noqa: BLE001 — network error, retry
            time.sleep(5 * (i + 1))
    return None


def fetch_opendap(start: date, end: date, *, cache_dir: Path, session=None, workers: int = 8) -> Series:
    """Fetch daily rain, cached in `imerg_<lon>_<lat>.json`. Days already cached are not fetched again.
    Runs [workers] threads in parallel; days that hit a network error are skipped, rerunning the command fills them in."""
    from concurrent.futures import ThreadPoolExecutor

    cache_dir.mkdir(parents=True, exist_ok=True)
    cache = cache_dir / f"imerg_{LON_INDEX}_{LAT_INDEX}.json"
    data: dict[str, float | None] = json.loads(cache.read_text(encoding="utf-8")) if cache.exists() else {}
    if session is None:
        import earthaccess

        from ingest.geo import earthdata_login

        earthdata_login()
        session = earthaccess.get_requests_https_session()
    todo = []
    d = start
    while d <= end:
        if d.isoformat() not in data:
            todo.append(d)
        d += timedelta(days=1)
    failed = 0
    with ThreadPoolExecutor(max_workers=workers) as pool:
        for n, res in enumerate(pool.map(lambda x: _one_day(session, x), todo), 1):
            if res is None:
                failed += 1
            else:
                data[res[0]] = res[1]
            if n % 200 == 0:
                cache.write_text(json.dumps(data), encoding="utf-8")
                print(f"  {n}/{len(todo)} ngày", flush=True)
    cache.write_text(json.dumps(data), encoding="utf-8")
    if failed:
        print(f"  {failed} ngày lỗi mạng, chạy lại lệnh để lấy nốt")
    return from_cache(cache)


def from_cache(path: Path) -> Series:
    raw = json.loads(path.read_text(encoding="utf-8"))
    values = {date.fromisoformat(k): float(v) for k, v in raw.items() if v is not None and v >= 0}
    return Series("PRECIP_IMERG", "mm/day", f"{SOURCE} precipitation", dict(sorted(values.items())))


_DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}")


def read_giovanni_csv(path: Path) -> Series:
    """Giovanni CSV: a few description lines first, then `time,mean_GPM_3IMERGDF_07_precipitation`.
    Only lines with a date in the first column are read; empty values (−9999.9) are dropped."""
    values: dict[date, float] = {}
    with open(path, newline="", encoding="utf-8-sig") as fh:
        for row in csv.reader(fh):
            if len(row) < 2 or not _DATE_RE.match(row[0].strip()):
                continue
            try:
                v = float(row[1])
            except ValueError:
                continue
            if v < 0:
                continue
            values[datetime.fromisoformat(row[0].strip()[:10]).date()] = v
    return Series("PRECIP_IMERG", "mm/day", f"{SOURCE} precipitation", dict(sorted(values.items())))


if __name__ == "__main__":
    import argparse
    import sys

    sys.stdout.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description="Lấy mưa IMERG Final một ô qua OPeNDAP")
    ap.add_argument("--start", type=date.fromisoformat, default=date(1998, 1, 1))
    ap.add_argument("--end", type=date.fromisoformat, default=date(2020, 8, 31))
    ap.add_argument("--cache-dir", type=Path, default=Path(__file__).resolve().parents[1] / "data" / "raw" / "tra-cu" / "imerg")
    a = ap.parse_args()
    s = fetch_opendap(a.start, a.end, cache_dir=a.cache_dir)
    print(f"{len(s.values)} ngày có số, từ {min(s.values)} tới {max(s.values)}")
