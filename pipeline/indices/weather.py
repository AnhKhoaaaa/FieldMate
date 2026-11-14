"""Weather indices (idea doc §3): accumulated heat, water deficit, rain and hot days versus a normal year.

Every function takes the computation date [day] and only uses data up to [day] (hard rule 5).
Confidence reasons are written in words farmers understand, because the app shows the sentence as is (hard rule 9)."""

from __future__ import annotations

import math
from datetime import date, timedelta

from core.series import Confidence, Indicator, Series, days_back, same_day_in_year
from indices.knowledge import CropParams
from ingest import synthetic

REGION_REASON = "số đo chung cho cả vùng, không riêng ruộng nhà mình"
SYNTHETIC_REASON = "số giả để thử app, không phải số đo thật"


def _region_reason(series: Series) -> str:
    """"Medium" reason for weather numbers. Synthetic data must say it is synthetic and never pass for measurements
    (presenting synthetic numbers as NASA data is fabrication, hard rule 1). No jargon (hard rule 9)."""
    return SYNTHETIC_REASON if series.source.startswith(synthetic.SOURCE) else REGION_REASON


def _coverage(values: dict[date, float], start: date, end: date) -> float:
    total = (end - start).days + 1
    return len(values) / total if total > 0 else 0.0


def gdd(t2m: Series, sow: date, day: date, crop: CropParams) -> Indicator:
    """Accumulated heat from sowing to [day]: sum of max(0, mean T − base temperature)."""
    if day < sow:
        return Indicator(0, "°C·ngày", Confidence("vua", _region_reason(t2m)), (t2m.source,))
    past = t2m.until(day)
    end = _effective_end(day, past)
    if end is None:
        return Indicator(None, "°C·ngày", Confidence("thap", "thiếu số liệu nhiệt độ mấy ngày qua"), (t2m.source,))
    if end < sow:
        return Indicator(0, "°C·ngày", Confidence("vua", _join(_region_reason(t2m), _lag_reason(day, end, "số"))), (t2m.source,))
    # Computed up to the last day with data (POWER lags about 3 days), like rain and the water deficit.
    window = past.between(sow, end)
    total = sum(max(0.0, v - crop.base_temp_c) for v in window.values())
    cover = _coverage(window, sow, end)
    lag = _lag_reason(day, end, "số")
    if cover >= 0.9:
        conf = Confidence("vua", _join(_region_reason(t2m), lag))
    else:
        conf = Confidence("thap", _join(f"thiếu số liệu {round((1 - cover) * 100)}% số ngày", lag))
    return Indicator(round(total), "°C·ngày", conf, (t2m.source,))


def extraterrestrial_radiation(lat_deg: float, day: date) -> float:
    """Extraterrestrial radiation Ra (MJ/m²/day), FAO-56 equation 21."""
    j = day.timetuple().tm_yday
    phi = math.radians(lat_deg)
    dr = 1 + 0.033 * math.cos(2 * math.pi * j / 365)
    delta = 0.409 * math.sin(2 * math.pi * j / 365 - 1.39)
    ws = math.acos(max(-1.0, min(1.0, -math.tan(phi) * math.tan(delta))))
    return 24 * 60 / math.pi * 0.0820 * dr * (ws * math.sin(phi) * math.sin(delta) + math.cos(phi) * math.cos(delta) * math.sin(ws))


def et0_hargreaves(tmax: float, tmin: float, tmean: float, lat_deg: float, day: date) -> float:
    """Reference evapotranspiration (mm/day) by Hargreaves, FAO-56 equation 52.
    Needs temperature only; switch to Penman–Monteith once radiation, wind and humidity are all available [unverified which formula to choose]."""
    return max(0.0, 0.0023 * (tmean + 17.8) * math.sqrt(max(0.0, tmax - tmin)) * 0.408 * extraterrestrial_radiation(lat_deg, day))


# POWER lags about 3 days (measured at Tra Cu). A longer lag than this counts as missing data.
MAX_LAG_DAYS = 7


def _effective_end(day: date, *series: Series, max_lag: int = MAX_LAG_DAYS) -> date | None:
    """Last day, up to [day], on which every series has data. Returns None when the lag exceeds [max_lag] days.

    In the daily run POWER always lags a few days, so the computation window ends on this day instead of
    ending on [day] (otherwise the window would silently include days without data)."""
    common: set[date] | None = None
    for s in series:
        dates = {d for d in s.values if d <= day}
        common = dates if common is None else common & dates
    if not common:
        return None
    end = max(common)
    return end if (day - end).days <= max_lag else None


def _lag_reason(day: date, end: date, what: str) -> str | None:
    """Plain-language sentence for when the numbers only run up to a day earlier than [day]."""
    lag = (day - end).days
    if lag <= 0:
        return None
    return f"{what} tính tới ngày {end.day}/{end.month}, {lag} ngày gần nhất chưa có số"


def _join(*parts: str | None) -> str:
    return "; ".join(p for p in parts if p)


def water_deficit(table: dict[str, Series], lat: float, sow: date, day: date, crop: CropParams, *, window: int = 7) -> Indicator:
    """Water deficit over the last [window] days: max(0, Σ ET₀ × Kc − Σ rain). The window ends on the last day with complete data."""
    t, tx, tn, rain = (table[k].until(day) for k in ("T2M", "T2M_MAX", "T2M_MIN", "PRECTOTCORR"))
    end = _effective_end(day, t, tx, tn, rain)
    need = got = 0.0
    used = 0
    dates = [d for d in days_back(end, window) if d >= sow] if end else []
    for d in dates:
        if d in t.values and d in tx.values and d in tn.values and d in rain.values:
            need += et0_hargreaves(tx.values[d], tn.values[d], t.values[d], lat, d) * crop.kc_at((d - sow).days)
            got += rain.values[d]
            used += 1
    if not dates or used < len(dates) * 0.7:
        return Indicator(None, "mm", Confidence("thap", "thiếu số liệu thời tiết mấy ngày qua"), (t.source, rain.source))
    return Indicator(
        round(max(0.0, need - got)),
        "mm",
        Confidence(
            "vua",
            _join(
                SYNTHETIC_REASON if t.source.startswith(synthetic.SOURCE)
                else "ước tính từ nắng, nhiệt và mưa của cả vùng; chưa có ảnh nhiệt trời quang",
                _lag_reason(day, end, "số"),
            ),
        ),
        (t.source, rain.source),
    )


def _window_sum(series: Series, day: date, window: int) -> float | None:
    vals = [series.values.get(d) for d in days_back(day, window)]
    return None if any(v is None for v in vals) else sum(vals)  # type: ignore[arg-type]


def _normal(series: Series, day: date, window: int, years: int, value_fn) -> tuple[float | None, int]:
    """Mean of [value_fn] over the same date range in the years before [day]. Returns (mean, number of usable years)."""
    found = []
    for back in range(1, years + 1):
        v = value_fn(series, same_day_in_year(day, day.year - back), window)
        if v is not None:
            found.append(v)
    return (sum(found) / len(found), len(found)) if found else (None, 0)


def rain_sum(rain: Series, day: date, *, window: int = 10, years: int = 10) -> Indicator:
    """Rain over the last [window] days, with the normal for the same period.

    The window ends on the last day with data (up to [day]); the normal is computed over exactly that window so
    the two numbers are comparable. Summing the available days while keeping the old window would understate the total."""
    past = rain.until(day)
    end = _effective_end(day, past)
    value = _window_sum(past, end, window) if end else None
    normal, n = _normal(past, end, window, years, _window_sum) if end else (None, 0)
    lag = _lag_reason(day, end, "mưa") if end else None
    if value is None:
        conf = Confidence("thap", "thiếu số liệu mưa mấy ngày qua")
    elif n < 5:
        conf = Confidence("vua", _join(f"mới có {n} năm để so", lag))
    else:
        conf = Confidence("cao", _join(f"so với {n} năm trước", lag))
    return Indicator(
        None if value is None else round(value),
        "mm",
        conf,
        (rain.source,),
        normal=None if normal is None else round(normal),
    )


def heat_days(tmax: Series, sow: date, day: date, crop: CropParams, *, years: int = 10) -> Indicator:
    """Number of days whose maximum temperature exceeds the crop's threshold, from sowing to [day], with the normal for the same period."""
    past = tmax.until(day)
    length = (day - sow).days + 1
    if length <= 0:
        return Indicator(0, "ngày", Confidence("vua", _region_reason(tmax)), (tmax.source,))

    def count(s: Series, end: date, n: int) -> float | None:
        vals = [s.values.get(end - timedelta(days=i)) for i in range(n)]
        if sum(v is None for v in vals) > n * 0.1:
            return None
        return float(sum(1 for v in vals if v is not None and v > crop.heat_threshold_c))

    end = _effective_end(day, past)
    n_days = (end - sow).days + 1 if end else 0
    value = count(past, end, n_days) if end and n_days > 0 else None
    normal, _ = _normal(past, end, n_days, years, count) if value is not None else (None, 0)
    lag = _lag_reason(day, end, "số") if end else None
    return Indicator(
        None if value is None else int(value),
        "ngày",
        Confidence("vua", _join(_region_reason(tmax), lag)) if value is not None else Confidence("thap", "thiếu số liệu nhiệt độ"),
        (tmax.source,),
        normal=None if normal is None else round(normal),
    )


def rh2m(rh: Series, day: date) -> Indicator:
    """Mean relative humidity on the latest day up to [day], used by the heat–humidity rule at flowering (Weerakoon 2008)."""
    past = rh.until(day)
    end = _effective_end(day, past)
    if end is None:
        return Indicator(None, "%", Confidence("thap", "thiếu số liệu ẩm không khí mấy ngày qua"), (rh.source,))
    lag = _lag_reason(day, end, "số")
    return Indicator(round(past.values[end]), "%", Confidence("vua", _join(_region_reason(rh), lag)), (rh.source,))


def weekly_series(table: dict[str, Series], sow: date, day: date, crop: CropParams, *, years: int = 10) -> list[dict]:
    """Weekly series of the season for the Crop Condition tab (idea doc §7.5): each week from sowing to [day] has
    the week's rain and the heat accumulated to the end of the week, plus the mean of the same week over the previous [years] years.
    The last week may have fewer than 7 days; the normal uses exactly as many days so the comparison is fair.
    Only data up to [day] is used (hard rule 5). Missing values stay None and are never filled in."""
    if day < sow:
        return []
    rain, t2m = table["PRECTOTCORR"].until(day), table["T2M"].until(day)

    def rain_sum(start: date, end: date) -> float | None:
        vals = [rain.values.get(start + timedelta(days=i)) for i in range((end - start).days + 1)]
        return None if any(v is None for v in vals) else sum(vals)  # type: ignore[arg-type]

    def gdd_sum(start: date, end: date) -> float | None:
        vals = t2m.between(start, end)
        total = (end - start).days + 1
        if total <= 0 or len(vals) < total * 0.9:
            return None
        return sum(max(0.0, v - crop.base_temp_c) for v in vals.values())

    def normal(fn, start: date, end: date) -> float | None:
        found = []
        for back in range(1, years + 1):
            v = fn(same_day_in_year(start, start.year - back), same_day_in_year(end, end.year - back))
            if v is not None:
                found.append(v)
        return sum(found) / len(found) if found else None

    def r(v: float | None) -> int | None:
        return None if v is None else round(v)

    out = []
    for w in range((day - sow).days // 7 + 1):
        start = sow + timedelta(days=7 * w)
        end = min(start + timedelta(days=6), day)
        out.append({
            "week": w + 1,
            "rain_mm": r(rain_sum(start, end)),
            "rain_normal_mm": r(normal(rain_sum, start, end)),
            "gdd": r(gdd_sum(sow, end)),
            "gdd_normal": r(normal(gdd_sum, sow, end)),
        })
    return out
