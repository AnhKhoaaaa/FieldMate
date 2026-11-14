"""Rainy-season onset, its probability from earlier years (NASA POWER rain), and soil moisture anomaly (SMAP). Idea doc §3.

- Rainy-season onset of year Y: from day [from] of year Y, the first day on which [window_days] consecutive days of rain
  reach [min_mm]. Only rain up to the computation date is used; no peeking ahead to rule out "false onsets" (hard rule 5).
- Climatological probability: among earlier years that had not entered the rainy season by this date, how many got rain
  within the next [prob_days] days. Salinity risk ("salt arrives before Feb 1") is not computed yet: it needs local historical salinity data.
- Soil moisture anomaly: SMAP L4 root-zone soil moisture averaged over 7 days, minus the mean of the same 7 days in earlier years.
  A SMAP cell is 9 km wide, so this is regional drought context, not the field itself.

Thresholds are in config/rules.sample.json [unverified]."""

from __future__ import annotations

from datetime import date, timedelta

from core.series import Confidence, Indicator, Series, days_back, same_day_in_year
from indices.rules import load_rules
from indices.weather import MAX_LAG_DAYS, _effective_end, _join, _lag_reason


def _fmt(d: date) -> str:
    return f"{d.day}/{d.month}"


def onset_of_year(rain: Series, year: int, until: date, *, rules: dict | None = None) -> date | None:
    """Rainy-season onset of [year], considering rain up to [until] only (Southern Regional Hydro-Meteorological Center criterion).

    Day D qualifies when rain on D > start_min_mm (5 mm) and the next [window_days] days (D+1..D+10) have:
    a total > min_mm (50 mm), at least min_rain_days (5) rainy days (> 0 mm), and no consecutive dry spell
    longer than max_dry_run_days (5 days). Only checked up to [until] (D + window_days <= last) to avoid looking ahead (hard rule 5)."""
    o = (rules or load_rules())["rain_onset"]
    d = date(year, *o["from"])
    last = min(until, date(year, *o["until"]))
    n = o["window_days"]
    while d + timedelta(days=n) <= last:
        day0 = rain.values.get(d)
        if day0 is not None and day0 > o["start_min_mm"]:
            vals = [rain.values.get(d + timedelta(days=i)) for i in range(1, n + 1)]
            if all(v is not None for v in vals) and sum(vals) > o["min_mm"]:
                rain_days = sum(1 for v in vals if v > 0)
                dry = max_dry = 0
                for v in vals:
                    dry = 0 if v > 0 else dry + 1
                    max_dry = max(max_dry, dry)
                if rain_days >= o["min_rain_days"] and max_dry <= o["max_dry_run_days"]:
                    return d
        d += timedelta(days=1)
    return None


def _season_open(year: int, o: dict) -> tuple[date, date]:
    return date(year, *o["from"]), date(year, *o["until"])


def _past_onsets(rain: Series, day: date, rules: dict) -> list[tuple[int, date | None]]:
    """Rainy-season onset of the years before [day] that have rain data for the whole season (None: that year never met the threshold)."""
    o = rules["rain_onset"]
    years = sorted({d.year for d in rain.values if d.year < day.year})
    out = []
    for y in years:
        a, b = _season_open(y, o)
        have = sum(1 for d in rain.values if a <= d <= b)
        if have < ((b - a).days + 1) * 0.9:
            continue
        out.append((y, onset_of_year(rain, y, b, rules=rules)))
    return out


def _doy(d: date) -> int:
    return d.timetuple().tm_yday


def rain_onset(rain: Series, day: date, *, rules: dict | None = None) -> dict[str, Indicator]:
    """`rain_onset` (onset date this year), `rain_onset_lag_days` (how many days later than normal),
    `rain_onset_15d_prob` (probability that rain arrives in the coming days, before the rainy season has started)."""
    rules = rules or load_rules()
    o = rules["rain_onset"]
    past = rain.until(day)
    src = (rain.source,)
    end = _effective_end(day, past, max_lag=MAX_LAG_DAYS)
    lag_txt = _lag_reason(day, end, "mưa") if end else None
    history = _past_onsets(past, day, rules)
    found = [d for _, d in history if d is not None]
    normal_doy = round(sum(_doy(d) for d in found) / len(found)) if found else None
    normal_date = date(day.year, 1, 1) + timedelta(days=normal_doy - 1) if normal_doy else None
    n = len(history)
    normal_txt = f"mọi năm ({n} năm) thường vào mùa mưa khoảng ngày {_fmt(normal_date)}" if normal_date else None
    open_from, open_until = _season_open(day.year, o)
    prob_name = "rain_onset_15d_prob"
    out: dict[str, Indicator] = {}

    if day < open_from:
        why = f"chưa tới mùa mưa năm nay (tính từ ngày {_fmt(open_from)})"
        out["rain_onset"] = Indicator(None, "ngày", Confidence("vua", _join(why, normal_txt)), src)
        out["rain_onset_lag_days"] = Indicator(None, "ngày", Confidence("vua", why), src)
        out[prob_name] = Indicator(None, "%", Confidence("vua", why), src)
        return out
    if end is None:
        why = "thiếu số liệu mưa mấy ngày qua"
        for k, unit in (("rain_onset", "ngày"), ("rain_onset_lag_days", "ngày"), (prob_name, "%")):
            out[k] = Indicator(None, unit, Confidence("thap", why), src)
        return out

    onset = onset_of_year(past, day.year, end, rules=rules)
    level = "vua" if n >= 10 else "thap"
    if onset:
        why_on = f"mưa trên {o['start_min_mm']:g} mm và {o['window_days']} ngày sau tổng trên {o['min_mm']:g} mm"
        out["rain_onset"] = Indicator(onset.isoformat(), "ngày", Confidence(level, _join(why_on, normal_txt, lag_txt)), src)
        if normal_doy:
            lag = _doy(onset) - normal_doy
            out["rain_onset_lag_days"] = Indicator(lag, "ngày", Confidence(level, _join(normal_txt, "số dương là mưa đến muộn")), src)
        else:
            out["rain_onset_lag_days"] = Indicator(None, "ngày", Confidence("thap", "chưa có năm trước để so"), src)
        out[prob_name] = Indicator(None, "%", Confidence("vua", "năm nay đã vào mùa mưa"), src)
        return out

    late = day > open_until
    why = "năm nay mưa chưa đạt ngưỡng vào mùa" if not late else "hết mùa mà mưa chưa đạt ngưỡng vào mùa"
    out["rain_onset"] = Indicator(None, "ngày", Confidence(level, _join(why, normal_txt, lag_txt)), src)
    out["rain_onset_lag_days"] = Indicator(None, "ngày", Confidence(level, _join(why, normal_txt)), src)
    if late:
        out[prob_name] = Indicator(None, "%", Confidence("thap", why), src)
        return out
    # Earlier years that had not entered the rainy season by the same date: how many got rain within [prob_days] days.
    k = o["prob_days"]
    still, came = 0, 0
    for y, d in history:
        same = same_day_in_year(end, y)
        if d is not None and d <= same:
            continue
        still += 1
        if d is not None and d <= same + timedelta(days=k):
            came += 1
    if still == 0:
        out[prob_name] = Indicator(None, "%", Confidence("thap", "mọi năm trước tới ngày này đều đã vào mùa mưa"), src)
    else:
        why = f"trong {still} năm trước chưa có mưa vào mùa tới ngày này, {came} năm mưa đến trong {k} ngày sau"
        out[prob_name] = Indicator(round(100 * came / still), "%", Confidence("vua" if still >= 5 else "thap", _join(why, lag_txt)), src)
    return out


SMAP_REASON = "vệ tinh đo ẩm đất theo ô rộng 9 km, là độ ẩm đất của cả vùng, không đo riêng ruộng nhà mình"


def soil_moisture_anomaly(sm: Series, day: date, *, window: int = 7, years: int = 10) -> Indicator:
    """Root-zone soil moisture over the last [window] days versus the mean of the same window in earlier years, in percent
    (contracts: `soil_moisture_anomaly`, unit %). Negative means drier than normal."""
    past = sm.until(day)
    unit = "%"
    src = (sm.source,)
    end = _effective_end(day, past)
    if end is None:
        return Indicator(None, unit, Confidence("thap", "thiếu số liệu ẩm đất mấy ngày qua"), src)

    def mean(e: date) -> float | None:
        vals = [past.values.get(d) for d in days_back(e, window)]
        got = [v for v in vals if v is not None]
        return sum(got) / len(got) if len(got) >= window * 0.7 else None

    now = mean(end)
    prev = [m for m in (mean(same_day_in_year(end, end.year - b)) for b in range(1, years + 1)) if m is not None]
    if now is None or not prev:
        return Indicator(None, unit, Confidence("thap", _join("chưa có năm trước để so", SMAP_REASON)), src)
    normal = sum(prev) / len(prev)
    if normal <= 0:
        return Indicator(None, unit, Confidence("thap", _join("số mọi năm bằng 0, không so được", SMAP_REASON)), src)
    why = _join(f"so với {len(prev)} năm trước", SMAP_REASON, _lag_reason(day, end, "số"))
    return Indicator(round(100 * (now - normal) / normal), unit, Confidence("thap", why), src)
