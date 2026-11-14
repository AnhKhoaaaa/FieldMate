"""Water on the field, flooding / draining events, flood frequency (idea doc §3, §8.2).

Each satellite observation is classified as one of three kinds:
- wet: the optical image shows LSWI + 0.05 ≥ NDVI (Xiao 2005), or radar VH ≤ the flooding threshold;
- dry: the optical image shows no water and the canopy has not closed, or radar VH lies between the flooding and dense-rice thresholds;
- unknown: the rice canopy has closed (high NDVI, or VH ≥ the dense-rice threshold). Water under the canopy cannot be seen
  from satellite, so such an observation says nothing about water on the field.
When an optical image and a radar pass are close together (within [radar_bare_gap_days]), the optical image wins, as in the soil ledger.

Thresholds are in config/rules.sample.json [unverified]. Only images up to [day] are used (hard rule 5)."""

from __future__ import annotations

from dataclasses import dataclass
from datetime import date, timedelta

from core.series import Confidence, Indicator, Series
from indices.rules import load_rules

WET, DRY, CANOPY = "co_nuoc", "kho", "giao_tan"
SRC_OPT, SRC_RADAR = "NASA HLS", "NASA OPERA RTC-S1"


@dataclass(frozen=True)
class Obs:
    day: date
    state: str  # WET, DRY or CANOPY
    by: str  # "anh" (optical image) or "radar"


def observations(day: date, *, ndvi: Series | None, flood: Series | None, vh: Series | None, rules: dict | None = None) -> list[Obs]:
    """Satellite observations up to [day], classified as wet / dry / closed canopy."""
    rules = rules or load_rules()
    r, w = rules["seasons"], rules["water"]
    out: list[Obs] = []
    if flood is not None:
        nd = ndvi.values if ndvi is not None else {}
        for d, v in flood.until(day).values.items():
            if v >= 0.5:
                out.append(Obs(d, WET, "anh"))
            elif nd.get(d) is not None and nd[d] >= w["canopy_ndvi"]:
                out.append(Obs(d, CANOPY, "anh"))
            else:
                out.append(Obs(d, DRY, "anh"))
    if vh is not None:
        opt_days = [o.day for o in out]
        gap = r["radar_bare_gap_days"]
        for d, v in vh.until(day).values.items():
            if any(abs((d - x).days) <= gap for x in opt_days):
                continue  # an optical image is nearby: trust the optical image
            if v <= r["flood_vh_db"]:
                state = WET
            elif v >= r["green_vh_db"]:
                state = CANOPY
            else:
                state = DRY
            out.append(Obs(d, state, "radar"))
    return sorted(out, key=lambda o: o.day)


def _fmt(d: date) -> str:
    return f"{d.day}/{d.month}/{d.year}"


def _sources(by: str) -> tuple[str, ...]:
    return (SRC_RADAR,) if by == "radar" else (SRC_OPT,)


def field_water(obs: list[Obs], day: date, *, rules: dict | None = None) -> Indicator:
    """Whether the field has water now (True) or not (False), from the latest satellite observation up to [day].
    Empty when the rice canopy has closed or there is no recent observation (contracts: `field_water` is boolean)."""
    w = (rules or load_rules())["water"]
    unit = ""
    past = [o for o in obs if o.day <= day]
    if not past:
        return Indicator(None, unit, Confidence("thap", "chưa có ảnh vệ tinh của ruộng"), (SRC_OPT, SRC_RADAR))
    last = past[-1]
    age = (day - last.day).days
    if age > w["max_age_days"]:
        return Indicator(None, unit, Confidence("thap", f"không có lượt vệ tinh nào trong {w['max_age_days']} ngày qua"), (SRC_OPT, SRC_RADAR))
    by = "radar vệ tinh" if last.by == "radar" else "ảnh vệ tinh trời quang"
    if last.state == CANOPY:
        # C-band radar (OPERA RTC-S1) bounces off a closed rice canopy; optical images cannot see through leaves either.
        blind = "sóng radar không xuyên qua lớp lá lúa dày" if last.by == "radar" else "ảnh thường không nhìn xuyên qua lá"
        why = f"{by} ngày {_fmt(last.day)} thấy lúa đã giao tán, {blind} nên không biết dưới gốc còn nước hay không"
        return Indicator(None, unit, Confidence("thap", why), _sources(last.by))
    seen = "thấy ruộng có nước" if last.state == WET else "thấy ruộng không ngập nước"
    level = "vua" if age <= w["fresh_days"] else "thap"
    return Indicator(last.state == WET, unit, Confidence(level, f"{by} ngày {_fmt(last.day)} {seen}"), _sources(last.by))


EVENT_LOOKBACK_DAYS = 400  # same as the season events in indices/soil_log.py


def water_events(obs: list[Obs], seasons: list, day: date, *, rules: dict | None = None) -> list[dict]:
    """Flooding (`water_up`) and draining (`water_down`) events within each rice season, up to [day].

    Only wet or dry observations count (closed-canopy observations are skipped). A state change between two consecutive observations
    records one event on the date of the later one. The first flooding at the start of the season is already the `flooded` event and is not repeated."""
    r = (rules or load_rules())
    window = r["seasons"]["flood_window_days"]
    gap_ok = r["water"]["event_max_gap_days"]
    since = day - timedelta(days=EVENT_LOOKBACK_DAYS)
    out: list[dict] = []
    ordered = sorted(seasons, key=lambda x: x.start)
    for i, s in enumerate(ordered):
        if not s.rice:
            continue
        lo = s.start - timedelta(days=window)
        if i > 0:
            lo = max(lo, ordered[i - 1].end)  # do not spill into the previous season; the previous season's harvest date belongs to this season
        # Harvested season: the observation on [end] is the first bare-field sighting after harvest and belongs to the start of the next season.
        hi = min(s.end if s.ongoing else s.end - timedelta(days=1), day)
        seq = [o for o in obs if lo <= o.day <= hi and o.state != CANOPY]
        for a, b in zip(seq, seq[1:]):
            if a.state == b.state or b.day < since:
                continue
            kind = "water_up" if b.state == WET else "water_down"
            if kind == "water_up" and s.flood_date and b.day <= s.flood_date:
                continue  # that is the start-of-season flooding event
            if kind == "water_up" and not any(o.state == WET for o in seq if o.day < b.day):
                continue  # first water sighting of the season: the `flooded` event
            far = (b.day - a.day).days > gap_ok
            what = "cho nước vào ruộng" if kind == "water_up" else "rút nước khỏi ruộng"
            reason = f"vệ tinh thấy {what} trong khoảng {_fmt(a.day)} – {_fmt(b.day)}"
            if far:
                reason += "; hai lượt chụp cách xa nên ngày có thể lệch"
            out.append({
                "type": kind,
                "date": b.day.isoformat(),
                "confidence": {"level": "thap" if far else "vua", "reason": reason},
                "sources": sorted({*_sources(a.by), *_sources(b.by)}),
            })
    return out


def flood_frequency(obs: list[Obs], seasons: list, day: date, *, rules: dict | None = None) -> Indicator:
    """Flood-season flooding frequency (contracts: `flood_frequency`): the number of flood seasons in which the field was flooded outside a rice season,
    divided by the number of flood seasons with enough images (full years before [day]). E.g. 0.25 is 1 year out of 4.

    Provisional counting rule: within months [months] of the year, at least [min_wet_obs] wet observations outside every rice season
    (during a rice season the field is flooded on purpose, so it does not count). Years with too few observations are skipped.
    The definition of "unwanted flooding" has not been checked by Agronomy yet [unverified]."""
    r = (rules or load_rules())
    f = r["flood_freq"]
    window = r["seasons"]["flood_window_days"]
    unit = ""
    src = (SRC_OPT, SRC_RADAR)
    m0, m1 = f["months"]
    rice = [(s.start - timedelta(days=window), s.end) for s in seasons if s.rice]
    years_seen, years_wet = [], []
    first_year = min((o.day.year for o in obs), default=day.year)
    for y in range(first_year, day.year + 1):
        end = date(y, m1 + 1, 1) - timedelta(days=1) if m1 < 12 else date(y, 12, 31)
        if end >= day:
            break  # this year's flood season is not over yet
        start = date(y, m0, 1)
        seq = [o for o in obs if start <= o.day <= end and o.state != CANOPY]
        if len(seq) < f["min_obs"]:
            continue
        years_seen.append(y)
        wet_off = [o for o in seq if o.state == WET and not any(a <= o.day <= b for a, b in rice)]
        if len(wet_off) >= f["min_wet_obs"]:
            years_wet.append(y)
    caveat = "cách đếm ngập ngoài vụ chưa được kiểm"
    if not years_seen:
        return Indicator(None, unit, Confidence("thap", f"chưa đủ ảnh vệ tinh mùa lũ các năm trước; {caveat}"), src)
    span = f"{years_seen[0]}–{years_seen[-1]}" if len(years_seen) > 1 else str(years_seen[0])
    why = f"{len(years_wet)} trong {len(years_seen)} mùa lũ ({span}) ruộng ngập lúc không có vụ lúa, đếm từ ảnh vệ tinh; {caveat}"
    return Indicator(round(len(years_wet) / len(years_seen), 2), unit, Confidence("thap", why), src)
