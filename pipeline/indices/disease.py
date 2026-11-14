"""Daily rice disease risk (idea doc §9.4), following the `risk_rule` of each disease in knowledge/benh.json.

For each disease: count the consecutive days with weather favorable to it (NASA POWER temperature, humidity, rain), going back from
the last day with data. If the rice is in a susceptible stage, reaching `days_for_chuan_bi` means "prepare" and reaching
`days_for_khan` means "urgent". Nearly reaching it, or being in the usual season while the rice is in or about to enter a susceptible
stage, means "watch".

Three early-warning layers (idea doc §9.4): the usual season, the measurements of the past days, and the forecast for the coming days. When the favorable days
so far plus the consecutive favorable forecast days reach `days_for_chuan_bi`, the level rises to "prepare" (the forecast never raises it to "urgent").
A provincial plant protection (BVTV) bulletin reporting the disease raises the level by one more step (at least "prepare"), up to `bulletin_raises_to`;
without a bulletin the level is capped at `max_level_without_bulletin`.

Brown planthopper surge at the light trap (Mekong Rynan station, `bph_surge_ratio`, ingest/rynan.py): tonight's catch divided by
the mean of the 7 nights before. The Agronomy spec (docs/02-nghien-cuu/rynan-iot-specs-tra-cu.md section 4.2) uses this relative
surge instead of absolute counts, which do not convert to field density. When a disease in knowledge/benh.json has
`"risk_rule": {..., "light_trap_rule": {"theo_doi_from": 2.0, "chuan_bi_from": 3.5}}` (inside `risk_rule`; e.g. viruses
spread by brown planthoppers; `khan_from` is also accepted), a surge at or above a threshold during a susceptible stage sets
the level to at least that step (still capped by `max_level_without_bulletin`). Without that rule in the knowledge base the
surge does nothing: the pipeline does not invent thresholds (hard rule 2).

The greenness gap with same-crop fields nearby (`peer_ndvi_gap`) raises confidence by one step, except for fields under
`peer_min_area_ha` (0.5 ha): their 30 m pixels all touch the dikes, so the gap is not trusted for disease warnings.

Only data up to [day] is used (hard rule 5). Confidence reasons are written in words farmers understand (hard rule 9).
All thresholds live in knowledge/benh.json and are [unverified] (hard rule 2)."""

from __future__ import annotations

import json
from datetime import date, timedelta
from functools import lru_cache
from pathlib import Path

from core.series import Table
from indices.knowledge import CropParams
from ingest import synthetic
from ingest.bulletin import Bulletin
from ingest.forecast import DISEASE_KEYS

DISEASES = Path(__file__).resolve().parents[2] / "knowledge" / "benh.json"

LEVELS = ("thap", "theo_doi", "chuan_bi", "khan")

# Sowing month → season, to know whether it is "the usual season". Month windows follow Tra Vinh's sowing calendars of recent
# years (no 2019–2020 calendar found yet, so still [unverified] for the demo year):
# - Summer–Autumn 2023: wave 1 on April 1–15, wave 2 on May 1–31 (Bao Tin tuc, "Tra Vinh khuyen khich su dung 3 nhom giong lua
# cho vu He Thu 2023", dantocmiennui.baotintuc.vn/...-post332214.html).
# - Autumn–Winter 2024: August 5 to September 30, two main waves (thiennhienmoitruong.vn, "Tra Vinh: Xuong giong 68.000ha lua vu He Thu").
# - Winter–Spring 2025–2026 (new Vinh Long, including former Tra Vinh): Nov 14–Dec 16 and Dec 24, 2025–Jan 10, 2026 (baovinhlong.com.vn, 10/2025).
# Sowing dates outside the windows (late sowing, avoiding salinity) go to the season with the nearest window. To be replaced by a sourced calendar from Agronomy.
SEASON_BY_SOW_MONTH = {
    11: "dong_xuan", 12: "dong_xuan", 1: "dong_xuan", 2: "dong_xuan",
    3: "he_thu", 4: "he_thu", 5: "he_thu", 6: "he_thu",
    7: "thu_dong", 8: "thu_dong", 9: "thu_dong", 10: "thu_dong",
}

# "About to enter a susceptible stage" means within this many days (early-season notice, watch level) [unverified].
SEASON_NAMES = {"dong_xuan": "Đông Xuân", "he_thu": "Hè Thu", "thu_dong": "Thu Đông"}

UPCOMING_DAYS = 7
# Count back at most this many days; a longer run does not change the level.
MAX_LOOKBACK = 30

WEATHER_REASON = "tính từ thời tiết cả vùng, chưa biết ruộng nhà mình đã có bệnh"
FORECAST_REASON = "dự báo mấy ngày tới trời còn thuận cho bệnh"
SEASON_REASON = "mới dựa vào mùa hay gặp bệnh này, trời chưa thuận cho bệnh"
PEER_REASON = "ảnh vệ tinh thấy ruộng mình kém xanh hơn ruộng cùng cây quanh đây"
TRAP_REASON = "rầy nâu vào bẫy đèn của trạm gần ruộng tăng gấp {x} lần so với trung bình 7 đêm trước"
SYNTHETIC_REASON = "tính từ số giả để thử app, không phải số đo thật"


def bulletin_reason(b: Bulletin) -> str:
    return f"Cục Bảo vệ thực vật báo bệnh này đang có ở tỉnh mình (bản tin ngày {b.issued.day}/{b.issued.month})"


@lru_cache(maxsize=4)
def load_diseases(path: Path = DISEASES) -> tuple[dict, ...]:
    return tuple(json.loads(path.read_text(encoding="utf-8"))["diseases"])


def season_of(sow: date) -> str:
    return SEASON_BY_SOW_MONTH[sow.month]


def _meets(cond: dict, value: float) -> bool:
    if "between" in cond:
        low, high = cond["between"]
        return low <= value <= high
    op, limit = cond["op"], cond["value"]
    return {">=": value >= limit, "<=": value <= limit, ">": value > limit, "<": value < limit}[op]


def days_in_condition(table: Table, conditions: list[dict], day: date, *, not_before: date) -> int:
    """Number of consecutive days on which every condition holds, counting back from the last day with complete data (≤ [day]).
    A day missing any variable stops the count. Never counts before [not_before] (the sowing date)."""
    series = [table.get(c["variable"]) for c in conditions]
    if not conditions or any(s is None for s in series):
        return 0
    last = min((s.last_date(day) for s in series), key=lambda d: d or date.min)
    if last is None:
        return 0
    n = 0
    d = last
    while d >= not_before and n < MAX_LOOKBACK:
        values = [s.values.get(d) for s in series]
        if any(v is None for v in values) or not all(_meets(c, v) for c, v in zip(conditions, values)):
            break
        n += 1
        d -= timedelta(days=1)
    return n


def forecast_days_in_condition(forecast: dict | None, conditions: list[dict]) -> int:
    """Number of consecutive forecast days, from the first day of the forecast, on which every condition holds. Missing data stops the count."""
    if not forecast:
        return 0
    n = 0
    for d in forecast["days"]:
        values = [d.get(DISEASE_KEYS.get(c["variable"], "")) for c in conditions]
        if any(v is None for v in values) or not all(_meets(c, v) for c, v in zip(conditions, values)):
            break
        n += 1
    return n


def _cap(level: str, top: str) -> str:
    return level if LEVELS.index(level) <= LEVELS.index(top) else top


def _at_least(level: str, low: str) -> str:
    return level if LEVELS.index(level) >= LEVELS.index(low) else low


def _up(level: str) -> str:
    return LEVELS[min(LEVELS.index(level) + 1, len(LEVELS) - 1)]


def disease_risk(
    table: Table,
    *,
    sow: date,
    day: date,
    params: CropParams,
    diseases: tuple[dict, ...] | None = None,
    forecast: dict | None = None,
    bulletin: Bulletin | None = None,
    peer_gap: float | None = None,
    peer_gap_warn: float | None = None,
    field_area_ha: float | None = None,
    peer_min_area_ha: float | None = None,
    bph_surge: float | None = None,
) -> list[dict]:
    """Diseases at watch level or above, highest level first. Low levels are not listed (the app does not mention them).

    [forecast]: the `forecast` block for [day] (the release issued on [day]). [bulletin]: the latest BVTV bulletin
    of the field's province, signed up to [day]. [peer_gap]: the `peer_ndvi_gap` indicator (indices/peers.py), this field's greenness
    minus that of same-crop, same-wave fields nearby; at or below [peer_gap_warn] the field is doing worse on its own,
    which raises confidence by one step (idea doc §9.4: "the field's greenness drops abnormally"), unless [field_area_ha] is below
    [peer_min_area_ha]. [bph_surge]: the trusted `bph_surge_ratio` of the nearest station, or None."""
    if day < sow:
        return []
    diseases = load_diseases() if diseases is None else diseases
    day_in_season = (day - sow).days
    stage = params.stage_at(day_in_season)
    soon = {params.stage_at(day_in_season + i) for i in range(1, UPCOMING_DAYS + 1)}
    season = season_of(sow)
    fake = any(s.source.startswith(synthetic.SOURCE) for s in table.values())
    small = field_area_ha is not None and peer_min_area_ha is not None and field_area_ha < peer_min_area_ha
    use_peer = peer_gap is not None and peer_gap_warn is not None and not small
    out = []
    for item in diseases:
        rule = item.get("risk_rule")
        if not rule:
            continue
        stages = set(rule["stages"])
        in_stage = stage in stages
        upcoming = bool(stages & soon)
        in_season = season in (rule.get("seasons") or ())
        conditions = rule["daily_conditions"]
        n = days_in_condition(table, conditions, day, not_before=sow)
        ahead = forecast_days_in_condition(forecast, conditions)
        reported = bulletin is not None and item["id"] in bulletin.diseases
        level = "thap"
        if in_stage and n >= rule["days_for_khan"]:
            level = "khan"
        elif in_stage and n >= rule["days_for_chuan_bi"]:
            level = "chuan_bi"
        elif in_stage and n >= max(1, rule["days_for_chuan_bi"] - 1):
            level = "theo_doi"
        elif in_season and (in_stage or upcoming):
            level = "theo_doi"
        trap_rule = rule.get("light_trap_rule")
        by_trap = False
        if trap_rule and bph_surge is not None and in_stage:
            for step, key in (("khan", "khan_from"), ("chuan_bi", "chuan_bi_from"), ("theo_doi", "theo_doi_from")):
                if key in trap_rule and bph_surge >= trap_rule[key]:
                    by_trap = LEVELS.index(step) > LEVELS.index(level)
                    level = _at_least(level, step)
                    break
        by_forecast = in_stage and ahead > 0 and LEVELS.index(level) < LEVELS.index("chuan_bi") and n + ahead >= rule["days_for_chuan_bi"]
        if by_forecast:
            level = "chuan_bi"
        if reported and in_stage:
            level = _cap(_at_least(_up(level), "chuan_bi"), rule.get("bulletin_raises_to", "khan"))
        elif reported and upcoming:
            level = _at_least(level, "theo_doi")
        else:
            level = _cap(level, rule.get("max_level_without_bulletin", "khan"))
        if level == "thap":
            continue
        weather = in_stage and (n > 0 or by_forecast)
        if fake:
            reasons = [SYNTHETIC_REASON]
        else:
            reasons = [WEATHER_REASON] if weather else ([] if reported or by_trap else [SEASON_REASON])
            if by_forecast:
                reasons.append(FORECAST_REASON)
            if by_trap:
                reasons.append(TRAP_REASON.format(x=f"{bph_surge:.1f}".rstrip("0").rstrip(".").replace(".", ",")))
        if reported:
            reasons.append(bulletin_reason(bulletin))
        # POWER is a regional grid cell (idea doc §9.4): weather alone gives "medium"; with a BVTV bulletin it is "high".
        # Season alone gives "low".
        conf = "cao" if weather and reported else ("vua" if weather or reported or by_trap else "thap")
        weaker = use_peer and peer_gap <= peer_gap_warn and in_stage
        if weaker:
            conf = {"thap": "vua", "vua": "cao"}.get(conf, conf)
            reasons.append(PEER_REASON)
        risk = {
            "disease": item["id"],
            "level": level,
            "days_in_condition": n,
        }
        if forecast is not None:
            risk["forecast_days_in_condition"] = ahead
        if reported:
            risk["bulletin"] = {"issued": bulletin.issued.isoformat(), "url": bulletin.url}
        risk["confidence"] = {"level": conf, "reason": "; ".join(reasons)}
        out.append(risk)
    out.sort(key=lambda r: (-LEVELS.index(r["level"]), -r["days_in_condition"]))
    return out
