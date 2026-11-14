"""NASA POWER reader, AG community, daily, single point.

API: https://power.larc.nasa.gov/api/temporal/daily/point (docs/02-nghien-cuu/du-lieu-nasa-field-shift.md).
No key needed. At most 20 parameters per call. Repeated calls for the same cell may be throttled, so responses are cached."""

from __future__ import annotations

import json
import ssl
import urllib.parse
import urllib.request
from datetime import date, datetime
from pathlib import Path

from core.series import Series, Table

API = "https://power.larc.nasa.gov/api/temporal/daily/point"

# Variables used by the weather and disease-risk indices (idea doc §3, §9.4).
DEFAULT_PARAMETERS = ("T2M", "T2M_MAX", "T2M_MIN", "RH2M", "WS2M", "PRECTOTCORR")

SOURCE = "NASA POWER"


def _ssl_context() -> ssl.SSLContext:
    """Use the certifi CA bundle when available: Python installed from python.org on macOS
    often lacks root certificates, and HTTPS calls then fail with CERTIFICATE_VERIFY_FAILED."""
    try:
        import certifi

        return ssl.create_default_context(cafile=certifi.where())
    except ImportError:
        return ssl.create_default_context()


def build_url(lat: float, lon: float, start: date, end: date, parameters: tuple[str, ...] = DEFAULT_PARAMETERS) -> str:
    if len(parameters) > 20:
        raise ValueError("POWER cho tối đa 20 tham số mỗi lần gọi")
    query = {
        "parameters": ",".join(parameters),
        "community": "AG",
        "longitude": f"{lon:.4f}",
        "latitude": f"{lat:.4f}",
        "start": start.strftime("%Y%m%d"),
        "end": end.strftime("%Y%m%d"),
        "format": "JSON",
    }
    return f"{API}?{urllib.parse.urlencode(query)}"


def parse(payload: dict) -> Table:
    """Convert POWER JSON into the shared table. Drop cells holding the fill value (usually -999).

    Layout read: properties.parameter.<VAR>.<YYYYMMDD>, parameters.<VAR>.units, header.fill_value
    [unverified that every key exists on real responses; parsing is lenient, missing keys are skipped]."""
    fill = (payload.get("header") or {}).get("fill_value", -999.0)
    meta = payload.get("parameters") or {}
    table: Table = {}
    for name, by_day in ((payload.get("properties") or {}).get("parameter") or {}).items():
        values: dict[date, float] = {}
        for key, v in (by_day or {}).items():
            if v is None or v == fill:
                continue
            try:
                values[datetime.strptime(key, "%Y%m%d").date()] = float(v)
            except ValueError:
                continue
        unit = (meta.get(name) or {}).get("units", "")
        table[name] = Series(name, unit, f"{SOURCE} {name}", values)
    return table


def _merge(tables: list[Table]) -> Table:
    out: Table = {}
    for t in tables:
        for name, ser in t.items():
            if name in out:
                out[name] = Series(name, out[name].unit or ser.unit, out[name].source, {**out[name].values, **ser.values})
            else:
                out[name] = ser
    return out


def _download(url: str, dest: Path, timeout: float) -> None:
    with urllib.request.urlopen(url, timeout=timeout, context=_ssl_context()) as res:
        data = res.read()
    tmp = dest.with_suffix(".part")
    tmp.write_bytes(data)
    tmp.replace(dest)


def fetch(
    lat: float,
    lon: float,
    start: date,
    end: date,
    *,
    cache_dir: Path,
    parameters: tuple[str, ...] = DEFAULT_PARAMETERS,
    timeout: float = 60,
    today: date | None = None,
) -> Table:
    """Call POWER year by year, cache raw responses in [cache_dir] (not committed), then merge and cut to [start, end].

    The cache is split by year (otherwise the full history would be downloaded again every day):
    - Past years (relative to [today]): download the whole year once and keep it. The 365-day demo build also downloads each year once.
    - Current year: download again on every call, because POWER adds a new day every day."""
    today = today or date.today()
    cache_dir.mkdir(parents=True, exist_ok=True)
    tag = f"{lat:.4f}_{lon:.4f}_{'-'.join(parameters)}"
    tables = []
    for year in range(start.year, end.year + 1):
        if year < today.year:
            y0, y1 = date(year, 1, 1), date(year, 12, 31)
            cached = cache_dir / f"power_{tag}_{year}.json"
            if not cached.exists():
                _download(build_url(lat, lon, y0, y1, parameters), cached, timeout)
        else:
            y0, y1 = date(year, 1, 1), min(end, today)
            cached = cache_dir / f"power_{tag}_{year}_current.json"
            _download(build_url(lat, lon, y0, y1, parameters), cached, timeout)
        tables.append(parse(json.loads(cached.read_text(encoding="utf-8"))))
    merged = _merge(tables)
    return {k: Series(v.variable, v.unit, v.source, v.between(start, end)) for k, v in merged.items()}
