"""Readings of Mekong Rynan monitoring stations at sluice gates and communes (salinity, tide, water quality, light traps).

Satellites cannot measure canal salinity, tide or brown planthopper (BPH) counts. Local stations fill that gap
(three-layer data: NASA EO + Mekong Rynan + agronomy, TEAM_10H_SPRINT_ASSIGNMENT.md section 1).

Variables and units follow the Agronomy spec docs/02-nghien-cuu/rynan-iot-specs-tra-cu.md (lane A, 14/11/2026): salinity in ‰,
pH, alkalinity in mg/L CaCO3 (NSW DPI), electrical conductivity in dS/m (FAO-29 Table 1), light-trap count per night. Alert
thresholds (QĐ 829 gate rule at 1‰, FAO-29 pH and EC bands) are applied by the app (lane C), not here: the pipeline only reports
the numbers.

Reads knowledge/local-sources/rynan-*.json (owned by Agronomy, lane A). One file per station:

    {
      "publisher": "Mekong Rynan",
      "source_url": "https://...",
      "verified": false,
      "simulated": false,
      "station": {"id": "can-chong", "name": "cống Cần Chông", "lat": 9.70, "lon": 106.25},
      "max_distance_km": 15,
      "max_age_days": 3,
      "fresh_days": 1,
      "units": {"salinity_canal": "‰", "tide_level": "cm", "ph_canal": "pH", "ec_canal": "dS/m",
                "alkalinity_canal": "mg/L CaCO3", "bph_light_trap": "con/bẫy/đêm"},
      "readings": [
        {"date": "2020-03-20", "salinity_canal": 4.1, "tide_level": 152, "ph_canal": 7.2, "ec_canal": 6.8,
         "alkalinity_canal": 110, "bph_light_trap": 120}
      ]
    }

A reading may leave out any variable. `units` must match UNITS below (no silent conversion). `verified: false` caps
confidence at "low" (hard rule 2: numbers not yet checked against their source keep the [unverified] label).
`simulated: true` marks a series estimated rather than measured (the spec notes the Cần Chông station published no daily
2019–2020 series; a replay estimated from the 20/02/2020 river-mouth peaks must say so): confidence stays "low" and the reason
says the number is an estimate. `fresh_days` (optional, default FRESH_DAYS) is how old a reading may be and still have
"medium" confidence. A "low" indicator is never used to raise a disease warning (run_day.trusted_value).

Brown planthopper surge (`bph_surge_ratio`, spec section 4.2): the spec rules out absolute trap thresholds (the Plant Protection
Department warns that trap counts do not convert to field density) and uses the relative surge
    count of the night used today / mean count of the 7 nights before it.
It needs a count on each of those 7 nights; otherwise it is null with a reason.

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
    "ec_canal": "dS/m",
    "alkalinity_canal": "mg/L CaCO3",
    "bph_light_trap": "con/bẫy/đêm",
}
# Computed from bph_light_trap, never read from the file.
SURGE_KEY = "bph_surge_ratio"
SURGE_UNIT = "lần"
SURGE_NIGHTS = 7  # spec section 4.2 (lane A)
# Plain words for the reason (hard rule 9).
WHAT = {
    "salinity_canal": "độ mặn nước ở cống",
    "tide_level": "mực nước triều ở cống",
    "ph_canal": "độ chua nước ở cống",
    "ec_canal": "độ dẫn điện của nước ở cống (nước càng mặn số càng cao)",
    "alkalinity_canal": "độ kiềm của nước ở cống",
    "bph_light_trap": "rầy nâu vào bẫy đèn",
}
# [tham số nhóm] A reading at most this many days old keeps "medium" confidence; older (up to max_age_days) is "low".
# A station file may set its own `fresh_days`.
FRESH_DAYS = 1
NO_STATION = "chưa có số đo của trạm quan trắc ở cống gần ruộng"
UNVERIFIED = "số của trạm chưa được nhóm đối chiếu với nguồn gốc"
SIMULATED = "số ước tính theo diễn biến mặn năm đó, không phải số trạm đo thật"
SURGE_WHY = "rầy nâu vào bẫy đêm {d} so với trung bình {n} đêm trước đó"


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
    simulated: bool = False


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
    flags = {}
    for flag in ("verified", "simulated"):
        flags[flag] = raw.get(flag, False)
        if not isinstance(flags[flag], bool):
            raise ValueError(f"{name}: '{flag}' phải là true hoặc false, file ghi {flags[flag]!r}")
    st = raw["station"]
    return Station(
        st["id"], st["name"], float(st["lat"]), float(st["lon"]),
        float(raw["max_distance_km"]), int(raw["max_age_days"]), flags["verified"],
        tuple(sorted(readings, key=lambda x: x[0])),
        int(raw.get("fresh_days", FRESH_DAYS)),
        flags["simulated"],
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


def _surge(st: Station, trap: Indicator, trap_day: date | None, where: str) -> Indicator:
    """bph_surge_ratio from the trap count used today ([trap], dated [trap_day]) and the SURGE_NIGHTS nights before it."""
    if trap.value is None or trap_day is None:
        return Indicator(None, SURGE_UNIT, Confidence("thap", f"{where}; chưa có số rầy nâu vào bẫy đèn để so"), (SOURCE,))
    by_day = {d: v["bph_light_trap"] for d, v in st.readings if "bph_light_trap" in v}
    before = [by_day.get(date.fromordinal(trap_day.toordinal() - i)) for i in range(1, SURGE_NIGHTS + 1)]
    if any(x is None for x in before):
        why = f"{where}; bẫy đèn chưa có đủ số của {SURGE_NIGHTS} đêm liền trước để so"
        return Indicator(None, SURGE_UNIT, Confidence("thap", why), (SOURCE,))
    mean = sum(before) / SURGE_NIGHTS
    if mean == 0:
        why = f"{where}; {SURGE_NIGHTS} đêm trước bẫy đèn không bắt được con rầy nâu nào nên không so được"
        return Indicator(None, SURGE_UNIT, Confidence("thap", why), (SOURCE,))
    why = SURGE_WHY.format(d=_fmt(trap_day), n=SURGE_NIGHTS) + "; " + trap.confidence.reason
    return Indicator(round(trap.value / mean, 2), SURGE_UNIT, Confidence(trap.confidence.level, why), trap.sources)


def indicators(lat: float, lon: float, day: date, stations: tuple[Station, ...] | None = None) -> tuple[dict[str, Indicator], date | None]:
    """The station indicators for [day] (UNITS plus SURGE_KEY), plus the date of the latest reading used (for `data_as_of`)."""
    stations = load_stations() if stations is None else stations
    found = nearest(lat, lon, stations)
    if found is None:
        out = {k: Indicator(None, u, Confidence("thap", NO_STATION), (SOURCE,)) for k, u in UNITS.items()}
        out[SURGE_KEY] = Indicator(None, SURGE_UNIT, Confidence("thap", NO_STATION), (SOURCE,))
        return out, None
    st, km = found
    where = f"trạm đo ở {st.name}, cách ruộng chừng {_num(km)} km"
    out: dict[str, Indicator] = {}
    latest: date | None = None
    trap_day: date | None = None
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
        if st.simulated:
            level = "thap"
            parts.append(SIMULATED)
        if not st.verified:
            level = "thap"
            parts.append(UNVERIFIED)
        label = f"{SOURCE} {st.name}" + (" (số ước tính)" if st.simulated else "")
        out[key] = Indicator(round(v, 2), unit, Confidence(level, "; ".join(parts)), (label,))
        latest = d if latest is None or d > latest else latest
        if key == "bph_light_trap":
            trap_day = d
    out[SURGE_KEY] = _surge(st, out["bph_light_trap"], trap_day, where)
    return out, latest
