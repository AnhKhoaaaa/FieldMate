"""The field's soil ledger (idea doc §3.1), built automatically from satellite history. The farmer enters nothing.

From the greenness series (HLS NDVI, with MODIS filling cloudy gaps) and flooding signs (optical images and radar VH):
1. Find the seasons: a green-up stretch (NDVI ≥ green threshold) between two bare-field sightings (NDVI ≤ bare threshold).
2. Rice or cash crop: flooding seen around the start of the season means paddy rice. Flooding signs:
   - Optical: LSWI + 0.05 ≥ EVI with EVI ≤ 0.35 and LSWI > 0.05 (Xiao et al., 2005, Remote Sensing of
     Environment 95: 480–492; Zhao et al., 2026; LSWI is HLS NDMI). Checked on the Tra Cu field: it catches
     the bare flooded fields at the start of the seasons on 2019-05-11, 2019-09-16 and 2020-01-06. NDWI ≥ 0 (Green–NIR) was dropped per D3.
   - Radar: VH ≤ threshold (cloud-penetrating, for the rainy season).
3. Count: the latest run of consecutive rice seasons, fallow days per year, cash-crop seasons in 5 years.
4. Three-level status: "nghi_du" (soil rested enough), "lam_lien_tuc", "lam_lien_tuc_lau_nam".

No soil health score: satellites cannot measure the organic matter or nitrogen of each field (idea doc §3.1).
Straw burning (FIRMS) and soil properties (SoilGrids) are not done yet: no data.
Thresholds are in config/rules.sample.json [unverified]. Only data up to [day] is used (hard rule 5)."""

from __future__ import annotations

from dataclasses import dataclass, replace
from datetime import date, timedelta

from core.series import Confidence, Indicator, Series
from indices.rules import load_rules

REASON_BASE = "đếm từ ảnh vệ tinh các năm trước"


@dataclass(frozen=True)
class Season:
    start: date  # last bare-field sighting before green-up
    peak: date
    end: date  # first bare-field sighting after the green stretch
    rice: bool | None  # None: not enough images to tell whether the field was flooded
    gap_warning: bool  # there is a long gap without images within the season
    green_up: date | None = None  # first green sighting
    flood_date: date | None = None  # first flooded sighting around the start of the season
    flood_by: str | None = None  # "radar" or "anh" (optical image)
    ongoing: bool = False  # season not finished on the computation date: [end] is just the last image date
    last_flood_date: date | None = None  # last flooded sighting before green-up
    closed_reason: str | None = None  # season closed by the overdue rule (close_overdue): [end] is the estimated harvest date

    @property
    def days(self) -> int:
        return (self.end - self.start).days


def optical_flood(evi: Series, lswi: Series, *, rules: dict | None = None) -> Series:
    """Daily 0/1 series: 1 when the image shows a flooded field by the rule LSWI + offset ≥ EVI, EVI ≤ threshold, LSWI > threshold (Xiao 2005; Zhao 2026)."""
    r = (rules or load_rules())["seasons"]
    off, evi_max, lswi_min = r["lswi_offset"], r["flood_evi_max"], r["flood_lswi_min"]
    vals = {
        d: (1.0 if (lswi.values[d] + off >= v and v <= evi_max and lswi.values[d] > lswi_min) else 0.0)
        for d, v in evi.values.items()
        if d in lswi.values
    }
    return Series("FLOOD_OPTICAL", "có/không", f"{evi.source} + {lswi.source}", dict(sorted(vals.items())))


def fill_gaps(hls: Series, modis: Series, *, rules: dict | None = None) -> Series:
    """Add MODIS images to stretches where HLS has no clear-sky image for longer than the threshold (rainy-season clouds).
    MODIS 250 m mixes in neighboring fields, so it is only used to see seasons rise and fall, never to replace HLS images."""
    gap = (rules or load_rules())["seasons"]["modis_fill_gap_days"]
    dates = sorted(hls.values)
    out = dict(hls.values)
    for d, v in modis.values.items():
        before = max((x for x in dates if x <= d), default=None)
        after = min((x for x in dates if x >= d), default=None)
        if before is None or after is None or (after - before).days > gap:
            if all(abs((d - x).days) > 8 for x in (before, after) if x is not None):
                out[d] = v
    return Series(hls.variable, hls.unit, f"{hls.source} + {modis.source}", dict(sorted(out.items())))


def find_seasons(ndvi: Series, day: date, *, water: Series | None = None, vh: Series | None = None, flood: Series | None = None, rules: dict | None = None) -> list[Season]:
    """Seasons that ended before, or are running on, [day]. A running season has end = last image date."""
    r = (rules or load_rules())["seasons"]
    obs = sorted(ndvi.until(day).values.items())
    if vh is not None:
        # Radar sees through clouds and is used when there is no optical image nearby:
        # - low VH (flooded field) counts as a bare-field sighting at the start of a season, so seasons are not merged when clouds cover sowing;
        # - high VH (dense rice) counts as a green sighting, so no season is missed when clouds last the whole rainy season.
        # A radar pass is only dropped when an optical image nearby already gives the same information. In-between images (e.g. NDVI 0.48
        # on 2019-01-21, while radar saw the field flooded) do not tell bare from green, so they do not mask the radar.
        gap = r["radar_bare_gap_days"]
        bare_opt = [d for d, v in obs if v <= r["bare_ndvi"]]
        green_opt = [d for d, v in obs if v >= r["green_ndvi"]]
        # When radar contradicts a nearby optical image, trust the optical image: the VH −20.04 dB pass on 2019-11-21 falls in
        # the greenest stretch (NDVI 0.91 on 2019-11-12) and is noise; counting it as bare would split the season in two.
        def far(d, dates):
            return all(abs((d - x).days) > gap for x in dates)

        for d, v in vh.until(day).values.items():
            if v <= r["flood_vh_db"] and far(d, bare_opt) and far(d, green_opt):
                obs.append((d, r["bare_ndvi"]))
            elif v >= r["green_vh_db"] and far(d, green_opt) and far(d, bare_opt):
                obs.append((d, r["green_ndvi"]))
        obs.sort()
    seasons: list[Season] = []

    last_bare: date | None = None
    green: list[tuple[date, float]] = []
    gap_warn = False
    prev: date | None = None
    for d, v in obs:
        if prev and (d - prev).days > r["max_gap_days"] and green:
            gap_warn = True
        prev = d
        if v >= r["green_ndvi"]:
            green.append((d, v))
        elif v <= r["bare_ndvi"]:
            if green and last_bare is not None:
                peak = max(green, key=lambda x: x[1])[0]
                rice, fdate, fby, flast = _flood_evidence(last_bare, green[0][0], water, vh, flood, r, day)
                s = Season(last_bare, peak, d, rice, gap_warn, green[0][0], fdate, fby, last_flood_date=flast)
                if s.days >= r["min_season_days"]:
                    seasons.append(s)
            last_bare, green, gap_warn = d, [], False
    if green and last_bare is not None:
        peak = max(green, key=lambda x: x[1])[0]
        rice, fdate, fby, flast = _flood_evidence(last_bare, green[0][0], water, vh, flood, r, day)
        seasons.append(Season(last_bare, peak, obs[-1][0], rice, gap_warn, green[0][0], fdate, fby, ongoing=True, last_flood_date=flast))
    return seasons


def _is_rice(bare: date, first_green: date, water: Series | None, vh: Series | None, flood: Series | None, r: dict, day: date) -> bool | None:
    return _flood_evidence(bare, first_green, water, vh, flood, r, day)[0]


def _flood_evidence(bare: date, first_green: date, water: Series | None, vh: Series | None, flood: Series | None, r: dict, day: date) -> tuple[bool | None, date | None, str | None, date | None]:
    """Whether the field was seen flooded between [bare − window] and [first_green]. Only images up to [day] count.

    True: flooding signs (optical or radar). False (cash crop): only when radar has passes in that window
    without flooding. Sparse optical images (a few per season) that show no water are not enough to call the field dry: None.
    Returns (rice or not, first flooded date, source that saw flooding, last flooded date before green-up)."""
    lo, hi = bare - timedelta(days=r["flood_window_days"]), min(first_green, day)
    radar_seen = False
    checks = (
        (flood, lambda v: v >= 0.5, False, "anh"),
        (vh, lambda v: v <= r["flood_vh_db"], True, "radar"),
    )
    hits: list[tuple[date, str]] = []
    for series, wet, decisive, name in checks:
        if series is None:
            continue
        vals = series.between(lo, hi)
        hits += [(d, name) for d, v in vals.items() if wet(v)]
        if vals and decisive:
            radar_seen = True
    if hits:
        first = min(hits)
        return True, first[0], first[1], max(hits)[0]
    return (False if radar_seen else None), None, None, None


EVENT_LOOKBACK_DAYS = 400  # season events of the latest 3–4 seasons, enough to self-check the running season and the previous one


def season_events(seasons: list[Season], day: date) -> list[dict]:
    """Season events seen by satellite (contracts/daily-indices.schema.json, `season_events`), up to [day].

    - flooded: first flooded sighting around the start of the season (rice seasons only).
    - green_up: first green sighting.
    - harvest: first bare-field sighting after the season (finished seasons only). For a season closed by the overdue rule
      ([close_overdue]) it is the estimated harvest date, with low confidence.
    Dates are image dates; the real work may be a few days earlier, especially after long cloud cover."""
    out: list[dict] = []
    since = day - timedelta(days=EVENT_LOOKBACK_DAYS)

    def add(kind: str, when: date | None, level: str, reason: str, sources: list[str]) -> None:
        if when is None or when > day or when < since:
            return
        out.append({"type": kind, "date": when.isoformat(), "confidence": {"level": level, "reason": reason}, "sources": sources})

    for s in seasons:
        cloudy = "; ảnh bị mây lâu nên ngày có thể lệch" if s.gap_warning else ""
        lvl = "thap" if s.gap_warning else "vua"
        if s.rice and s.flood_date:
            if s.flood_by == "radar":
                add("flooded", s.flood_date, lvl, "radar vệ tinh thấy mặt ruộng có nước" + cloudy, ["NASA OPERA RTC-S1"])
            else:
                add("flooded", s.flood_date, lvl, "ảnh vệ tinh trời quang thấy ruộng có nước" + cloudy, ["NASA HLS"])
        add("green_up", s.green_up, lvl, "ảnh vệ tinh thấy cây xanh lên" + cloudy, ["NASA HLS", "NASA OPERA RTC-S1"])
        if s.closed_reason:
            add("harvest", s.end, "thap", s.closed_reason, ["NASA HLS", "NASA OPERA RTC-S1"])
        elif not s.ongoing:
            add("harvest", s.end, lvl, "ảnh vệ tinh thấy ruộng trống lại sau vụ" + cloudy, ["NASA HLS", "NASA OPERA RTC-S1"])
    return sorted(out, key=lambda e: (e["date"], e["type"]))


def season_sow(s: Season, *, rules: dict | None = None) -> tuple[date, str]:
    """Sowing date of a season, estimated from satellite, with the reason.

    - Usually the first flooded sighting around the start of the season (rice is broadcast right after flooding and draining); without flooding,
      the last bare-field sighting before green-up.
    - When the first water sighting is earlier than the last flooded sighting before green-up (optical or radar, including radar passes
      [find_seasons] dropped for being close to a green image) by more than [sow_flood_max_lead_days], that first sighting is usually fallow or land-preparation water: take the last one.
      Summer–Autumn 2019 at Tra Cu: water seen 2019-05-11, radar flooded 2019-06-06, green 2019-06-15, harvest 2019-09-16.
      With a smaller gap keep the first one: the later flooding is usually water let in after sowing (season 10/2019: water
      seen 2019-10-03, radar flooded again 2019-10-16, harvest around 2020-01-01)."""
    r = (rules or load_rules())["seasons"]
    late = s.last_flood_date
    if s.flood_date and late and (late - s.flood_date).days > r["sow_flood_max_lead_days"]:
        return late, (
            f"đoán từ lần cuối vệ tinh thấy ruộng ngập trước khi cây xanh lên; lần thấy nước đầu tiên "
            f"({s.flood_date.strftime('%d/%m')}) sớm hơn {(late - s.flood_date).days} ngày, coi là nước lúc ruộng nghỉ hoặc làm đất"
        )
    if s.flood_date:
        return s.flood_date, "đoán từ ngày vệ tinh thấy ruộng có nước đầu vụ"
    return s.start, "đoán từ lần cuối vệ tinh thấy ruộng trống"


def close_overdue(seasons: list[Season], day: date, *, ndvi: Series, vh: Series | None = None, expected_length: int, rules: dict | None = None) -> list[Season]:
    """Close a running season that is overdue while the satellite has not seen the harvest yet.

    [find_seasons] only closes a season when an image shows the field bare again. With long cloud cover (or in the dry season, when radar VH of
    dry stubble and ripe rice look the same) the season keeps running and the screen shows "day 127/95". Rule: a running season whose
    [day] − sowing date > [expected_length] + [overdue_close_days], with no optical image after the expected harvest
    date (sowing date + [expected_length]), is treated as probably harvested around the expected harvest date: [end] is that date,
    [closed_reason] records why. If an optical image after the expected harvest date shows the field still not bare, the crop is still there:
    not closed. Only data up to [day] is used."""
    r = (rules or load_rules())["seasons"]
    live = [s for s in seasons if s.start <= day and s.ongoing]
    if not live:
        return seasons
    s = live[-1]
    sow, _ = season_sow(s, rules=rules)
    due = sow + timedelta(days=expected_length)
    if (day - sow).days <= expected_length + r["overdue_close_days"]:
        return seasons
    if any(due < d <= day for d in ndvi.values):
        return seasons
    why = f"quá {expected_length} ngày của vụ mà mây che, chưa có ảnh vệ tinh thấy ruộng sau ngày gặt dự kiến; có thể đã gặt quanh ngày này"
    recent = [v for d, v in (vh.until(day).values.items() if vh is not None else ()) if d > due]
    if recent and max(recent) >= r["green_vh_db"]:
        why += "; radar vẫn thấy cây rậm, nhưng rạ và lúa chín cho tín hiệu radar gần như nhau"
    closed = replace(s, end=due, ongoing=False, closed_reason=why)
    return [closed if x is s else x for x in seasons]


def current_sow(seasons: list[Season], day: date, *, flood: Series | None = None, vh: Series | None = None, rules: dict | None = None, expected_length: int | None = None) -> tuple[date, Confidence] | None:
    """Sowing date of the season running on [day], estimated from satellite (see [season_sow]). With no running season but water on the field
    after the previous season, take that first water sighting. None for a fallow field.
    With [expected_length]: once that water sighting is more than [expected_length] + [overdue_close_days] days old without any green
    sighting, it no longer counts as a running season (same rule as [close_overdue])."""
    live = [s for s in seasons if s.start <= day and s.ongoing]
    if not live:
        # After the previous season, the field has water but no green yet: a new season has just started.
        r = (rules or load_rules())["seasons"]
        after = max((s.end for s in seasons if s.end <= day), default=None)
        hits = []
        if flood is not None:
            hits += [d for d, v in flood.until(day).values.items() if v >= 0.5 and (after is None or d > after)]
        if vh is not None:
            hits += [d for d, v in vh.until(day).values.items() if v <= r["flood_vh_db"] and (after is None or d > after)]
        # Take the first flooded sighting after the previous season (not just the latest): when clouds last the whole rainy season there can be
        # 50–60 days without any green sighting, and the sowing date must not jump forward (seen in the 7/2020 season).
        live_hits = [d for d in hits if (day - d).days <= r["pending_max_days"]]
        if not live_hits:
            return None
        first = min(live_hits)
        if expected_length is not None and (day - first).days > expected_length + r["overdue_close_days"]:
            return None
        if (day - first).days <= 30:
            why = "đoán từ ngày vệ tinh thấy ruộng có nước, cây chưa lên"
        else:
            why = "đoán từ ngày vệ tinh thấy ruộng có nước đầu vụ; mây che nên chưa có ảnh thấy cây xanh"
        return first, Confidence("vua" if (day - first).days <= 30 else "thap", why)
    s = live[-1]
    sow, why = season_sow(s, rules=rules)
    if s.gap_warning:
        why += "; ảnh bị mây lâu nên có thể lệch vài ngày"
    return sow, Confidence("thap" if s.gap_warning else "vua", why)


GREEN_MAX_AGE_DAYS = 30  # older images no longer describe the current greenness [unverified]
GREEN_NORMAL_WINDOW_DAYS = 15  # normal: images within ± this many days around the same date [unverified]


def greenness(ndvi: Series, day: date) -> Indicator:
    """Field greenness (contracts: `ndvi`) on the latest clear-sky image up to [day], with the normal for the same time:
    the mean of images in earlier years within ± GREEN_NORMAL_WINDOW_DAYS days around the same date."""
    past = ndvi.until(day)
    src = (past.source,)
    last = past.last_date(day)
    if last is None or (day - last).days > GREEN_MAX_AGE_DAYS:
        return Indicator(None, "", Confidence("thap", f"không có ảnh vệ tinh trời quang trong {GREEN_MAX_AGE_DAYS} ngày qua"), src)
    same = []
    for d, v in past.values.items():
        if d.year >= last.year:
            continue
        try:
            ref = last.replace(year=d.year)
        except ValueError:
            ref = last.replace(year=d.year, day=28)
        if abs((d - ref).days) <= GREEN_NORMAL_WINDOW_DAYS:
            same.append(v)
    normal = round(sum(same) / len(same), 2) if same else None
    age = (day - last).days
    why = f"ảnh vệ tinh trời quang ngày {last.day}/{last.month}/{last.year}"
    if not same:
        why += "; chưa có ảnh cùng lúc các năm trước để so"
    return Indicator(round(past.values[last], 2), "", Confidence("vua" if age <= 10 else "thap", why), src, normal=normal)


def _fallow_days_per_year(seasons: list[Season], day: date, years: int = 3) -> tuple[float | None, int]:
    """Mean number of days not inside any season, over the [years] full years before [day]."""
    out = []
    for y in range(day.year - years, day.year):
        y0, y1 = date(y, 1, 1), date(y, 12, 31)
        busy = set()
        for s in seasons:
            a, b = max(s.start, y0), min(s.end, y1)
            d = a
            while d <= b:
                busy.add(d)
                d += timedelta(days=1)
        if any(s.start <= y1 and s.end >= y0 for s in seasons):
            out.append((y1 - y0).days + 1 - len(busy))
    return (sum(out) / len(out), len(out)) if out else (None, 0)


def soil_log(ndvi: Series, day: date, *, water: Series | None = None, vh: Series | None = None, flood: Series | None = None, rules: dict | None = None) -> dict[str, Indicator]:
    """Soil ledger rows, each one indicator with all 3 fields. Key names follow contracts/daily-indices.example.json:
    `consecutive_rice_seasons`, `fallow_days_per_year` (rest days per year), `cash_crop_seasons_5y`; plus `soil_rest_status`."""
    rules = rules or load_rules()
    seasons = find_seasons(ndvi, day, water=water, vh=vh, flood=flood, rules=rules)
    src = tuple(s.source for s in (ndvi, water, vh, flood) if s is not None)
    if not seasons:
        none = Confidence("thap", "chưa đủ ảnh vệ tinh để đếm vụ")
        return {
            "consecutive_rice_seasons": Indicator(None, "vụ", none, src),
            "fallow_days_per_year": Indicator(None, "ngày", none, src),
            "cash_crop_seasons_5y": Indicator(None, "vụ", none, src),
            "soil_rest_status": Indicator(None, "mức", none, src),
        }
    unknown = sum(1 for s in seasons if s.rice is None)
    gaps = sum(1 for s in seasons if s.gap_warning)
    level = "vua" if unknown + gaps <= len(seasons) // 3 else "thap"
    caveat = []
    if gaps:
        caveat.append(f"{gaps} vụ có quãng dài ảnh bị mây, có thể sót vụ")
    if unknown:
        caveat.append(f"{unknown} vụ không rõ có ngập nước hay không")
    reason = "; ".join([REASON_BASE, *caveat])

    streak = 0
    for s in reversed(seasons):
        if s.rice:
            streak += 1
        else:
            break
    since = day - timedelta(days=5 * 365)
    upland = sum(1 for s in seasons if s.start >= since and s.rice is False)
    fallow, n_years = _fallow_days_per_year(seasons, day)

    r = rules["soil_rest"]
    if streak >= r["long_rice_streak"]:
        status = "lam_lien_tuc_lau_nam"
    elif streak >= r["rice_streak"] and (fallow is None or fallow < r["enough_fallow_days"]):
        status = "lam_lien_tuc"
    else:
        status = "nghi_du"
    first = seasons[0].start
    since_txt = f"từ {first.month}/{first.year}"
    return {
        "consecutive_rice_seasons": Indicator(streak, "vụ", Confidence(level, f"{reason}; {since_txt}"), src),
        "fallow_days_per_year": Indicator(
            None if fallow is None else round(fallow),
            "ngày",
            Confidence(level if n_years >= 2 else "thap", f"trung bình {n_years} năm gần nhất; {reason}" if n_years else "chưa đủ năm để tính"),
            src,
        ),
        "cash_crop_seasons_5y": Indicator(upland, "vụ", Confidence(level, f"{reason}; {since_txt}"), src),
        "soil_rest_status": Indicator(status, "mức", Confidence(level, f"xếp theo số vụ lúa liền nhau và số ngày ruộng nghỉ; {reason}"), src),
    }


def weekly_greenness(weekly: list[dict], ndvi: Series, sow: date, day: date, *, years: int = 5) -> list[dict]:
    """Add `ndvi`, `ndvi_normal` to the season's weekly series (contracts: weekly_series; Crop Condition tab, idea doc §7.5).
    Weekly greenness: mean of the clear-sky images in the week (same series as the `ndvi` indicator). Normal: mean of
    images on the same days in the previous [years] years, like rain and accumulated heat. Weeks without images are None,
    never filled in. Only images up to [day] are used (hard rule 5)."""
    from core.series import same_day_in_year

    past = ndvi.until(day)

    def mean(start: date, end: date) -> float | None:
        vals = list(past.between(start, end).values())
        return sum(vals) / len(vals) if vals else None

    def normal(start: date, end: date) -> float | None:
        found = []
        for back in range(1, years + 1):
            v = mean(same_day_in_year(start, start.year - back), same_day_in_year(end, end.year - back))
            if v is not None:
                found.append(v)
        return sum(found) / len(found) if found else None

    def r(v: float | None) -> float | None:
        return None if v is None else round(v, 2)

    out = []
    for w in weekly:
        start = sow + timedelta(days=7 * (w["week"] - 1))
        end = min(start + timedelta(days=6), day)
        out.append({**w, "ndvi": r(mean(start, end)), "ndvi_normal": r(normal(start, end))})
    return out

