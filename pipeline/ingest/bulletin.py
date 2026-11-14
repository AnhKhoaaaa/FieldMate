"""Pest and disease bulletins from the plant protection agency (idea doc §9.4: signal that raises level and confidence).

Reads knowledge/local-sources/bvtv-*.json. Each file is one province's bulletins, with a bounding
box to tell which province a field belongs to. On day D only bulletins signed up to day D are used (hard rule 5)."""

from __future__ import annotations

import json
from dataclasses import dataclass
from datetime import date, timedelta
from functools import lru_cache
from pathlib import Path

SOURCES = Path(__file__).resolve().parents[2] / "knowledge" / "local-sources"


@dataclass(frozen=True)
class Bulletin:
    no: int
    issued: date
    url: str
    diseases: frozenset[str]
    publisher: str


@dataclass(frozen=True)
class Area:
    province: str
    bbox: tuple[float, float, float, float]  # south, west, north, east
    max_age_days: int
    bulletins: tuple[Bulletin, ...]

    def covers(self, lat: float, lon: float) -> bool:
        s, w, n, e = self.bbox
        return s <= lat <= n and w <= lon <= e


@lru_cache(maxsize=4)
def load_areas(folder: Path = SOURCES) -> tuple[Area, ...]:
    areas = []
    for path in sorted(folder.glob("bvtv-*.json")):
        raw = json.loads(path.read_text(encoding="utf-8"))
        items = tuple(
            Bulletin(b["no"], date.fromisoformat(b["issued"]), b["url"], frozenset(b["diseases"]), raw["publisher"])
            for b in raw["bulletins"]
        )
        areas.append(Area(raw["area"]["province"], tuple(raw["area"]["bbox"]), raw["max_age_days"], items))
    return tuple(areas)


def latest(lat: float, lon: float, day: date, areas: tuple[Area, ...] | None = None) -> Bulletin | None:
    """Latest bulletin of the field's province, signed up to [day] and not expired. None if there is none."""
    areas = load_areas() if areas is None else areas
    best = None
    for area in areas:
        if not area.covers(lat, lon):
            continue
        for b in area.bulletins:
            if b.issued <= day and day - b.issued <= timedelta(days=area.max_age_days):
                if best is None or b.issued > best.issued:
                    best = b
    return best
