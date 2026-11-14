"""Readings of Mekong Rynan monitoring stations at sluice gates and communes (salinity, tide, water quality, light traps).

Satellites cannot measure canal salinity, tide or brown planthopper (BPH) counts. Local stations fill that gap
(three-layer data: NASA EO + Mekong Rynan + agronomy, TEAM_10H_SPRINT_ASSIGNMENT.md section 1).

Reads knowledge/local-sources/rynan-*.json (owned by Agronomy, lane A). One file per station:

    {
      "publisher": "Mekong Rynan",
      "source_url": "https://...",
      "verified": false,
      "station": {"id": "can-chong", "name": "cống Cần Chông", "lat": 9.70, "lon": 106.25},
      "max_distance_km": 15,
      "max_age_days": 3,
      "fresh_days": 1,
      "units": {"salinity_canal": "‰", "tide_level": "cm", "ph_canal": "pH", "ec_canal": "mS/cm", "bph_light_trap": "con/bẫy/đêm"},
      "readings": [
        {"date": "2020-03-20", "salinity_canal": 4.1, "tide_level": 152, "ph_canal": 7.2, "ec_canal": 6.8, "bph_light_trap": 120}
      ]
    }

A reading may leave out any variable. `units` must match UNITS below (no silent conversion). `verified: false` caps
confidence at "low" (hard rule 2: numbers not yet checked against their source keep the [unverified] label), and a
"low" light-trap count is not used to raise disease warnings (run_day.py). `fresh_days` (optional, default FRESH_DAYS)
is how old a reading may be and still have "medium" confidence.

On day D only readings dated up to D are used, and only if no older than `max_age_days` (hard rule 5).
Without a station near the field, every indicator is present with value null and a reason (hard rule 4)."""

from __future__ import annotations

import json
import math
import sys
from dataclasses import dataclass
from datetime import date
from functools import lru_cache
from pathlib import Path

from core.series import Confidence, Indicator

SOURCES = Path(__file__).resolve().parents[2] / "knowledge" / "local-sources"
SOURCE = "Mekong Rynan"

# Indicator key → unit in contracts/daily-indices.schema.json.
UNITS = {
    "salinity_canal": "‰",
    "tide_level": "cm",
    "ph_canal": "pH",
    "ec_canal": "mS/cm",
    "bph_light_trap": "con/bẫy/đêm",
}
# Plain words for the reason (hard rule 9).
WHAT = {
    "salinity_canal": "độ mặn nước ở cống",
    "tide_level": "mực nước triều ở cống",
    "ph_canal": "độ chua nước ở cống",
    "ec_canal": "độ dẫn điện của nước ở cống (nước càng mặn số càng cao)",
    "bph_light_trap": "rầy nâu vào bẫy đèn",
}
# [tham số nhóm] A reading at most this many days old keeps "medium" confidence; older (up to max_age_days) is "low".
# A station file may set its own `fresh_days`.
FRESH_DAYS = 1
NO_STATION = "chưa có số đo của trạm quan trắc ở cống gần ruộng"
UNVERIFIED = "số của trạm chưa được nhóm đối chiếu với nguồn gốc"


@dataclass(frozen=True)
class Station:
    id: str
    name: str
    lat: float
    lon: float
    max_distance_km: float
    max_age_days: int
    verified: bool
    readings: tuple[tuple[date, dict[str, float]], ...]  # oldest first
    fresh_days: int = 1


def _km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    """Great-circle distance (haversine), km."""
    p1, p2 = math.radians(lat1), math.radians(lat2)
    dp, dl = p2 - p1, math.radians(lon2 - lon1)
    a = math.sin(dp / 2) ** 2 + math.cos(p1) * math.cos(p2) * math.sin(dl / 2) ** 2
    return 2 * 6371.0 * math.asin(math.sqrt(a))


def parse_station(raw: dict, *, name: str = "?") -> Station:
    """One station file. Raises ValueError on a unit that differs from UNITS or an unknown variable."""
    units = raw.get("units", {})
    for key, unit in units.items():
        if key not in UNITS:
            raise ValueError(f"{name}: biến không biết '{key}'")
        if unit != UNITS[key]:
            raise ValueError(f"{name}: '{key}' phải có đơn vị {UNITS[key]}, file ghi {unit}")
    readings = []
    for r in raw["readings"]:
        day = date.fromisoformat(r["date"])
        values = {}
        for k, v in r.items():
            if k == "date" or v is None:
                continue
            if k not in UNITS:
                raise ValueError(f"{name}: biến không biết '{k}' ngày {r['date']}")
            if k not in units:
                raise ValueError(f"{name}: '{k}' chưa ghi đơn vị trong 'units'")
            values[k] = float(v)
        readings.append((day, values))
    verified = raw.get("verified", False)
    if not isinstance(verified, bool):
        raise ValueError(f"{name}: 'verified' phải là true hoặc false, file ghi {verified!r}")
    st = raw["station"]
    return Station(
        st["id"], st["name"], float(st["lat"]), float(st["lon"]),
        float(raw["max_distance_km"]), int(raw["max_age_days"]), verified,
        tuple(sorted(readings, key=lambda x: x[0])),
        int(raw.get("fresh_days", FRESH_DAYS)),
    )


@lru_cache(maxsize=4)
def load_stations(folder: Path = SOURCES) -> tuple[Station, ...]:
    """Every readable station file. A malformed file is skipped with a message on stderr, so one bad file from
    Agronomy does not stop the run for every field (its indicators then read "no station")."""
    out = []
    for p in sorted(folder.glob("rynan-*.json")):
        try:
            out.append(parse_station(json.loads(p.read_text(encoding="utf-8")), name=p.name))
        except (ValueError, KeyError, TypeError) as e:  # json.JSONDecodeError is a ValueError
            print(f"Bỏ qua file trạm {p.name}: {e!r}", file=sys.stderr)
    return tuple(out)


def nearest(lat: float, lon: float, stations: tuple[Station, ...]) -> tuple[Station, float] | None:
    """Closest station within its own max_distance_km of the field. None if there is none."""
    best = None
    for s in stations:
        d = _km(lat, lon, s.lat, s.lon)
        if d <= s.max_distance_km and (best is None or d < best[1]):
            best = (s, d)
    return best


def _fmt(d: date) -> str:
    return f"{d.day}/{d.month}/{d.year}"


def _num(x: float) -> str:
    return f"{x:.1f}".rstrip("0").rstrip(".").replace(".", ",")


def indicators(lat: float, lon: float, day: date, stations: tuple[Station, ...] | None = None) -> tuple[dict[str, Indicator], date | None]:
    """The five station indicators for [day], plus the date of the latest reading used (for `data_as_of`)."""
    stations = load_stations() if stations is None else stations
    found = nearest(lat, lon, stations)
    if found is None:
        return {k: Indicator(None, u, Confidence("thap", NO_STATION), (SOURCE,)) for k, u in UNITS.items()}, None
    st, km = found
    where = f"trạm đo ở {st.name}, cách ruộng chừng {_num(km)} km"
    out: dict[str, Indicator] = {}
    latest: date | None = None
    for key, unit in UNITS.items():
        # Latest reading of this variable dated up to [day] (no look-ahead).
        hit = next(((d, v[key]) for d, v in reversed(st.readings) if d <= day and key in v), None)
        if hit is None or (day - hit[0]).days > st.max_age_days:
            why = f"{where}; trạm chưa có số {WHAT[key]} trong {st.max_age_days} ngày qua"
            out[key] = Indicator(None, unit, Confidence("thap", why), (SOURCE,))
            continue
        d, v = hit
        age = (day - d).days
        level = "vua" if age <= st.fresh_days else "thap"
        parts = [f"{where}, đo ngày {_fmt(d)}", "số của cống, không đo riêng trong ruộng"]
        if not st.verified:
            level = "thap"
            parts.append(UNVERIFIED)
        out[key] = Indicator(round(v, 2), unit, Confidence(level, "; ".join(parts)), (f"{SOURCE} {st.name}",))
        latest = d if latest is None or d > latest else latest
    return out, latest
