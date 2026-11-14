"""Shared table between the data readers (ingest/) and the index computation (indices/).

Each NASA source has its own reader, but all of them return a Series. The index layer only knows Series,
so supporting another dataset only needs a new reader."""

from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date, timedelta
from typing import Literal

Level = Literal["cao", "vua", "thap"]


@dataclass(frozen=True)
class Series:
    """Daily series of one variable, e.g. NASA POWER T2M."""

    variable: str
    unit: str
    source: str
    values: dict[date, float] = field(default_factory=dict)

    def until(self, day: date) -> Series:
        """Keep data up to [day] only. Every index function calls this first (no-look-ahead rule)."""
        return Series(self.variable, self.unit, self.source, {d: v for d, v in self.values.items() if d <= day})

    def between(self, start: date, end: date) -> dict[date, float]:
        return {d: v for d, v in self.values.items() if start <= d <= end}

    def last_date(self, day: date | None = None) -> date | None:
        dates = [d for d in self.values if day is None or d <= day]
        return max(dates) if dates else None


Table = dict[str, Series]
"""Variable code → series. E.g. {"T2M": ..., "PRECTOTCORR": ...}."""


@dataclass(frozen=True)
class Confidence:
    level: Level
    reason: str


@dataclass(frozen=True)
class Indicator:
    """One indicator per hard rule 4: value, unit, confidence; plus the multi-year normal when available."""

    value: float | int | bool | str | None
    unit: str
    confidence: Confidence
    sources: tuple[str, ...] = ()
    normal: float | None = None

    def to_json(self) -> dict:
        out: dict = {
            "value": self.value,
            "unit": self.unit,
            "confidence": {"level": self.confidence.level, "reason": self.confidence.reason},
            "sources": list(self.sources),
        }
        if self.normal is not None:
            out["normal"] = self.normal
        return out


def days_back(day: date, n: int) -> list[date]:
    """n days ending at [day], [day] included."""
    return [day - timedelta(days=i) for i in range(n - 1, -1, -1)]


def same_day_in_year(day: date, year: int) -> date:
    """Same month and day in another year; Feb 29 falls back to Feb 28 in a non-leap year."""
    try:
        return day.replace(year=year)
    except ValueError:
        return day.replace(year=year, day=28)
