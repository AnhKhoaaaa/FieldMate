"""Weather forecast for the next few days (idea doc §9.4, second layer of the early warning).

The forecast is an archive keyed by issue date: {issue date: [forecast days]}. On day D only the release issued
on day D is read (hard rule 5), so correcting observations after day D does not change day D's release.

- Live run: from Open-Meteo (open-meteo.com, no key needed, CC BY 4.0 license), today's release.
  Open-Meteo is not a local source; the idea doc names local sources [unverified that a machine-readable source exists].
- Demo package: there is no machine-readable historical forecast for 2019–2020, so the archive is built from NASA
  POWER observations plus noise (idea doc §11.1), marked simulated_from_observations = true. The submission must say so.

Each forecast day has the contract keys: rain_mm, t_min, t_max, plus t_mean, rh_mean (daily mean temperature, humidity)
for the disease risk. Missing values drop the key."""

from __future__ import annotations

import json
import random
import urllib.parse
import urllib.request
from datetime import date, timedelta
from pathlib import Path

from core.series import Table

HORIZON = 5
OPEN_METEO = "https://api.open-meteo.com/v1/forecast"
OPEN_METEO_SOURCE = "Open-Meteo"
SIMULATED_SOURCE = "NASA POWER cộng sai số (mô phỏng dự báo, mục 11.1)"

# Disease condition variables (knowledge/benh.json) → keys in a forecast day.
DISEASE_KEYS = {"T2M": "t_mean", "RH2M": "rh_mean", "PRECTOTCORR": "rain_mm"}

# Standard deviation of the simulated error, multiplied by the lead time in days [unverified: illustrative numbers, not compared with
# the real forecast error in the Mekong Delta].
NOISE_PER_LEAD = {"t": 0.4, "rh": 2.5, "rain_rel": 0.25, "rain_abs": 1.0}


def archive(issues: dict[date, list[dict]], *, source: str, simulated: bool) -> dict:
    return {
        "source": source,
        "simulated_from_observations": simulated,
        "issues": {d.isoformat(): days for d, days in sorted(issues.items())},
    }


def block(arch: dict | None, day: date) -> dict | None:
    """`forecast` block of the file for day [day]: exactly the release issued on [day]. None if there is none."""
    if not arch:
        return None
    days = arch["issues"].get(day.isoformat())
    if not days:
        return None
    return {
        "issued": day.isoformat(),
        "simulated_from_observations": arch["simulated_from_observations"],
        "source": arch["source"],
        "days": days,
    }


def simulate(table: Table, start: date, end: date, *, horizon: int = HORIZON) -> dict:
    """Simulated forecast archive for every issue date from [start] to [end], from observations plus noise.
    The noise is fixed per issue date (rebuilding gives the same numbers)."""
    issues: dict[date, list[dict]] = {}
    day = start
    while day <= end:
        rng = random.Random(f"du-bao-{day.isoformat()}")
        days = []
        for lead in range(1, horizon + 1):
            d = day + timedelta(days=lead)
            obs = {k: table[k].values.get(d) for k in ("T2M", "T2M_MIN", "T2M_MAX", "RH2M", "PRECTOTCORR") if k in table}
            out: dict = {"date": d.isoformat()}
            t_err = rng.gauss(0, NOISE_PER_LEAD["t"] * lead)
            if obs.get("PRECTOTCORR") is not None:
                rain = obs["PRECTOTCORR"] * (1 + rng.gauss(0, NOISE_PER_LEAD["rain_rel"] * lead)) + rng.gauss(0, NOISE_PER_LEAD["rain_abs"] * lead)
                out["rain_mm"] = round(max(0.0, rain), 1)
            for key, var in (("t_min", "T2M_MIN"), ("t_max", "T2M_MAX"), ("t_mean", "T2M")):
                if obs.get(var) is not None:
                    out[key] = round(obs[var] + t_err, 1)
            if obs.get("RH2M") is not None:
                out["rh_mean"] = round(min(100.0, max(0.0, obs["RH2M"] + rng.gauss(0, NOISE_PER_LEAD["rh"] * lead))), 1)
            if len(out) > 1:
                days.append(out)
        if days:
            issues[day] = days
        day += timedelta(days=1)
    return archive(issues, source=SIMULATED_SOURCE, simulated=True)


def parse_open_meteo(raw: dict, issued: date, *, horizon: int = HORIZON) -> list[dict]:
    daily = raw.get("daily") or {}
    keys = {
        "precipitation_sum": "rain_mm",
        "temperature_2m_min": "t_min",
        "temperature_2m_max": "t_max",
        "temperature_2m_mean": "t_mean",
        "relative_humidity_2m_mean": "rh_mean",
        "relative_humidity_2m_max": "rh_max",
    }
    days = []
    for i, ds in enumerate(daily.get("time", [])):
        d = date.fromisoformat(ds)
        if not issued < d <= issued + timedelta(days=horizon):
            continue
        out: dict = {"date": ds}
        for src, key in keys.items():
            v = (daily.get(src) or [None] * (i + 1))[i]
            if v is not None:
                out[key] = round(float(v), 1)
        days.append(out)
    return days


def fetch_open_meteo(lat: float, lon: float, issued: date, *, cache_dir: Path, timeout: float = 30) -> dict:
    """Forecast issued today [issued] for the field center. The raw response is cached in [cache_dir] (not committed)."""
    cache = cache_dir / f"open-meteo_{lat:.4f}_{lon:.4f}_{issued.isoformat()}.json"
    if cache.exists():
        raw = json.loads(cache.read_text(encoding="utf-8"))
    else:
        query = urllib.parse.urlencode({
            "latitude": lat,
            "longitude": lon,
            "daily": "precipitation_sum,temperature_2m_min,temperature_2m_max,temperature_2m_mean,relative_humidity_2m_mean,relative_humidity_2m_max",
            "timezone": "Asia/Bangkok",
            "forecast_days": HORIZON + 1,
        })
        from ingest.power import _ssl_context  # certifi CA bundle, as in the POWER reader (python.org Python on macOS)

        with urllib.request.urlopen(f"{OPEN_METEO}?{query}", timeout=timeout, context=_ssl_context()) as resp:
            raw = json.loads(resp.read().decode("utf-8"))
        cache_dir.mkdir(parents=True, exist_ok=True)
        cache.write_text(json.dumps(raw), encoding="utf-8")
    return archive({issued: parse_open_meteo(raw, issued)}, source=OPEN_METEO_SOURCE, simulated=False)


def load_archive(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def write_archive(arch: dict, path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    # One line per issue date, to keep the file compact and diffs readable.
    head = {k: v for k, v in arch.items() if k != "issues"}
    lines = [f"  {json.dumps(k)}: {json.dumps(v, ensure_ascii=False, separators=(',', ':'))}" for k, v in arch["issues"].items()]
    text = json.dumps(head, ensure_ascii=False, indent=1)[:-2] + ',\n "issues": {\n' + ",\n".join(lines) + "\n }\n}\n"
    assert json.loads(text) == arch
    path.write_text(text, encoding="utf-8")
