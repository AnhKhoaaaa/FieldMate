"""Synthetic weather data, in the same shared table format as the real readers.

Used to run and test the pipeline before the province, sample field and real data are available.
Never used in the submission: output files carry a "synthetic data" note."""

from __future__ import annotations

import math
import random
from datetime import date, timedelta

from core.series import Series, Table

SOURCE = "dữ liệu giả"


def weather(start: date, end: date, *, seed: int = 7) -> Table:
    """Mekong Delta style weather: rainy season roughly May–November, hottest in April [illustrative].

    Each day has its own seed, so a day's numbers do not depend on the first day of the table:
    the demo build loads one long table and run_day.py loads a short one, and both get the same numbers for the same day."""
    t2m, tmax, tmin, rh, rain = {}, {}, {}, {}, {}
    d = start
    while d <= end:
        rng = random.Random(seed * 1_000_003 + d.toordinal())
        doy = d.timetuple().tm_yday
        season = math.sin(2 * math.pi * (doy - 30) / 365)  # peak around April
        wet = 0.5 + 0.5 * math.sin(2 * math.pi * (doy - 120) / 365 + math.pi / 2 - 0.6)
        mean = 27.5 + 1.8 * season + rng.gauss(0, 0.6)
        spread = 7.5 - 2.0 * wet + rng.gauss(0, 0.5)
        t2m[d] = round(mean, 2)
        tmax[d] = round(mean + spread / 2, 2)
        tmin[d] = round(mean - spread / 2, 2)
        rh[d] = round(min(98.0, 72 + 18 * wet + rng.gauss(0, 3)), 1)
        rain[d] = round(max(0.0, rng.expovariate(1 / (1 + 9 * wet)) - 0.5), 1) if rng.random() < 0.25 + 0.5 * wet else 0.0
        d += timedelta(days=1)
    return {
        "T2M": Series("T2M", "C", f"{SOURCE} T2M", t2m),
        "T2M_MAX": Series("T2M_MAX", "C", f"{SOURCE} T2M_MAX", tmax),
        "T2M_MIN": Series("T2M_MIN", "C", f"{SOURCE} T2M_MIN", tmin),
        "RH2M": Series("RH2M", "%", f"{SOURCE} RH2M", rh),
        "PRECTOTCORR": Series("PRECTOTCORR", "mm/day", f"{SOURCE} PRECTOTCORR", rain),
    }
