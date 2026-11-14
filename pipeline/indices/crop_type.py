"""Crop-group detection from satellite, tier 1: rules based on the growth cycle (idea doc §3.4).

Groups: paddy rice, cash crop, perennial, sugarcane, open water, bare land, unknown. No training samples needed; tier 2
(Random Forest for groups that are hard to separate) comes once labels exist.

Method:
1. Whole year (365 days up to the computation date): open water (NDWI > 0, McFeeters 1996, or low radar VV), perennials and
   bare land have clear year-round signatures. Only used when no season can be separated within the year.
2. Per season (seasons split by indices/soil_log.find_seasons):
   - Rice: flooding at the start of the season (optical: LSWI + 0.05 ≥ EVI or NDVI; low radar VH), then green-up
     within about 40 days, and a rice-like season length. After Xiao et al. 2005, Remote Sensing of Environment
     95: 480–492. Flooding without a timely green-up may be temporary rainy-season flooding: "unknown".
     Adjusted for rainy-season clouds (tested on the real Tra Cu series, thresholds unchanged):
     with no clear-sky image between the last flooded sighting and the first green sighting, the green-up time is unknown,
     so the season is not rejected (confidence at most "medium"); the sowing date lies somewhere between the bare sighting and the last flooded sighting,
     so the season length is a range, and it is only abnormally long or short when the whole range falls outside rice season lengths; a season
     longer than rice with all rice signs is still rice, with "low" confidence (usually two back-to-back seasons hidden by clouds).
   - Cash crop: radar has passes at the start of the season without flooding; classified by season length.
   - Sugarcane: one very long season.
   When both sources (optical and radar) see flooding, confidence is "high".

Only data up to the computation date is used (hard rule 5). Thresholds are in config/rules.sample.json, crop_type section, [unverified].
Reasons are written in plain words (hard rule 9)."""

from __future__ import annotations

from dataclasses import dataclass, replace
from datetime import date, timedelta

from core.series import Confidence, Indicator, Series
from indices.rules import load_rules
from indices.soil_log import Season, find_seasons, optical_flood

GROUPS = ("lua", "cay_mau", "cay_lau_nam", "mia", "mat_nuoc", "dat_trong", "chua_ro")

# Group names as written in the farmer-facing text.
GROUP_NAMES = {
    "lua": "lúa",
    "cay_mau": "cây màu",
    "cay_lau_nam": "cây lâu năm",
    "mia": "mía",
    "mat_nuoc": "mặt nước",
    "dat_trong": "đất trống",
    "chua_ro": "chưa rõ",
}


@dataclass(frozen=True)
class CropCall:
    """Result for one season (or for the whole year, for non-seasonal groups)."""

    group: str
    start: date
    end: date
    confidence: Confidence
    ongoing: bool = False


def _pct(values: list[float], q: float) -> float:
    v = sorted(values)
    i = min(len(v) - 1, max(0, round(q * (len(v) - 1))))
    return v[i]


def classify_land(
    ndvi: Series,
    day: date,
    *,
    vv: Series | None = None,
    ndwi: Series | None = None,
    rules: dict | None = None,
) -> CropCall | None:
    """Non-seasonal group over the whole year up to [day]: open water, perennial, bare land. None when nothing matches."""
    r = (rules or load_rules())["crop_type"]
    lo = day - timedelta(days=r["year_days"])
    green = list(ndvi.between(lo, day).values())
    if len(green) < r["min_obs_year"]:
        return None
    p10, p90 = _pct(green, 0.1), _pct(green, 0.9)
    wet: list[bool] = []
    if ndwi is not None:
        wet += [v > 0 for v in ndwi.between(lo, day).values()]
    if vv is not None:
        wet += [v <= r["water_vv_db"] for v in vv.between(lo, day).values()]
    if wet and sum(wet) / len(wet) >= r["water_frac"] and p90 < r["water_ndvi_max"]:
        return CropCall("mat_nuoc", lo, day, Confidence("vua", "ảnh vệ tinh thấy mặt nước gần như quanh năm, không có cây"))
    if p10 >= r["perennial_ndvi_low"] and p90 - p10 < r["perennial_amplitude"]:
        return CropCall("cay_lau_nam", lo, day, Confidence("vua", "cây xanh quanh năm, không có lúc ruộng trống"))
    if p90 < r["bare_ndvi_high"]:
        built = vv is not None and vv.between(lo, day) and _pct(list(vv.between(lo, day).values()), 0.5) >= r["built_vv_db"]
        why = "cả năm không thấy cây xanh" + (", có dấu hiệu nhà cửa" if built else "")
        return CropCall("dat_trong", lo, day, Confidence("vua", why))
    return None


def _flood_sources(s: Season, flood: Series | None, vh: Series | None, rules: dict, day: date) -> set[str]:
    """Which sources saw flooding around the start of the season: "anh" (optical image), "radar"."""
    seas = rules["seasons"]
    lo = s.start - timedelta(days=seas["flood_window_days"])
    hi = min(s.green_up or s.peak, day)
    out = set()
    if flood is not None and any(v >= 0.5 for v in flood.between(lo, hi).values()):
        out.add("anh")
    if vh is not None and any(v <= seas["flood_vh_db"] for v in vh.between(lo, hi).values()):
        out.add("radar")
    return out


def _hidden_by_cloud(ndvi: Series | None, flood_day: date, green_up: date) -> bool:
    """No clear-sky image between the last flooded sighting and the first green sighting."""
    return ndvi is not None and not any(flood_day < d < green_up for d in ndvi.values)


def classify_season(
    s: Season,
    day: date,
    *,
    flood: Series | None = None,
    vh: Series | None = None,
    ndvi: Series | None = None,
    rules: dict | None = None,
) -> CropCall:
    """Crop group of one season split by find_seasons. [ndvi]: the clear-sky image series, to know which stretches were cloudy."""
    rules = rules or load_rules()
    r = rules["crop_type"]
    end = s.end if not s.ongoing else day
    length = (end - s.start).days
    call = lambda g, lvl, why: CropCall(g, s.start, end, Confidence(lvl, why), s.ongoing)  # noqa: E731

    if s.rice:
        sources = _flood_sources(s, flood, vh, rules, day)
        flood_day = s.last_flood_date or s.flood_date
        green_in_time = s.green_up is not None and flood_day is not None and (s.green_up - flood_day).days <= r["green_after_flood_days"]
        hidden = not green_in_time and s.green_up is not None and flood_day is not None and _hidden_by_cloud(ndvi, flood_day, s.green_up)
        if not (green_in_time or hidden):
            return call("chua_ro", "thap", "có thấy ruộng ngập nhưng cây không xanh lên như lúa, có thể là ngập tạm mùa mưa")
        # Season length: the shortest counts from the last flooded sighting, the longest from the bare-field sighting (the sowing date lies in between).
        shortest = (end - flood_day).days if flood_day > s.start else length
        longest = length
        both = {"anh", "radar"} <= sources
        why = "ảnh vệ tinh thấy ruộng ngập nước đầu vụ rồi cây xanh lên" + (", cả ảnh thường và ảnh xuyên mây cùng thấy" if both else "")
        level = "cao" if both else "vua"
        if hidden:
            why += ", nhưng mây che quãng giữa nên không rõ cây xanh lên lúc nào"
            level = "vua"
        if not s.ongoing and shortest > r["rice_max_days"]:
            return call("lua", "thap", f"{why}; vụ dài bất thường, có thể là hai vụ liền nhau bị mây che")
        if not s.ongoing and longest < r["rice_min_days"]:
            return call("chua_ro", "thap", "có thấy ruộng ngập rồi cây xanh lên nhưng vụ ngắn hơn vụ lúa, có thể mây che làm tách nhầm vụ")
        return call("lua", level, why)
    if s.rice is None:
        return call("chua_ro", "thap", "đầu vụ ít ảnh vệ tinh, chưa biết ruộng có ngập nước không")
    # Radar has passes at the start of the season without flooding: an upland crop.
    if s.ongoing and s.green_up is not None and (day - s.green_up).days < r["young_days"]:
        return call("chua_ro", "thap", "cây mới lên, chờ khoảng 3 tuần mới biết là cây gì")
    if length >= r["cane_min_days"]:
        return call("mia", "vua", "ruộng không ngập, cây xanh gần cả năm mới thu hoạch")
    if s.ongoing or r["short_crop_min_days"] <= length <= r["long_crop_max_days"]:
        short = length <= r["short_crop_max_days"]
        why = "ruộng không ngập nước đầu vụ, cây xanh lên" + (", vụ ngắn như đậu, rau" if short and not s.ongoing else "")
        return call("cay_mau", "vua", why)
    return call("chua_ro", "thap", "vụ dài hay ngắn khác thường, chưa xếp được nhóm cây")


# Flood history (`flood_frequency`, indices/water.py): secondary evidence, never changes the group. A field that floods most flood
# seasons outside its rice seasons is low-lying: that fits paddy rice and open water, not upland crops. Replaces NASADEM elevation
# (removed 14/11/2026: integer meters measured in 2000, while high and low fields in the Mekong Delta differ by only 15–30 cm and
# the delta has subsided since). A field that rarely floods says little (dikes), so it is not used as evidence for upland crops.
_LOW_FITS = {"lua", "mat_nuoc"}
_LOW_MISFITS = {"cay_mau", "cay_lau_nam", "mia"}
_DOWN = {"cao": "vua", "vua": "thap", "thap": "thap"}


def apply_flood_history(call: CropCall, flood_freq: float | None, rules: dict) -> CropCall:
    """Adjust confidence by how often the field floods outside rice seasons. Flood-prone and the group fits: raise "low" to
    "medium" (never above "medium": the flood count itself has low confidence). Flood-prone and the group does not fit: lower one
    step. Adds one sentence to the reason."""
    if flood_freq is None or flood_freq < rules["crop_type"]["flood_prone_min"]:
        return call
    if call.group not in _LOW_FITS | _LOW_MISFITS:
        return call
    where = "ruộng hay ngập mùa lũ lúc không có vụ lúa, là đất trũng"
    level = call.confidence.level
    if call.group in _LOW_FITS:
        level = "vua" if level == "thap" else level
        why = f"{call.confidence.reason}; {where}, hợp với {GROUP_NAMES[call.group]}"
    else:
        level = _DOWN[level]
        why = f"{call.confidence.reason}; nhưng {where}, ít giống {GROUP_NAMES[call.group]}"
    return replace(call, confidence=Confidence(level, why))


def crop_history(
    ndvi: Series,
    day: date,
    *,
    evi: Series | None = None,
    lswi: Series | None = None,
    vh: Series | None = None,
    vv: Series | None = None,
    ndwi: Series | None = None,
    flood_freq: float | None = None,
    rules: dict | None = None,
) -> list[CropCall]:
    """Crop group of each season up to [day], oldest first. When the last year is open water, perennial or bare land,
    that year is one result. The flooding rule uses EVI when available (as in the original Xiao 2005 paper), NDVI otherwise."""
    rules = rules or load_rules()
    ndvi, evi, lswi, vh, vv, ndwi = (x.until(day) if x is not None else None for x in (ndvi, evi, lswi, vh, vv, ndwi))
    flood = optical_flood(evi if evi is not None else ndvi, lswi, rules=rules) if lswi is not None else None
    land = classify_land(ndvi, day, vv=vv, ndwi=ndwi, rules=rules)
    seasons = find_seasons(ndvi, day, flood=flood, vh=vh, rules=rules)
    calls = [classify_season(s, day, flood=flood, vh=vh, ndvi=ndvi, rules=rules) for s in seasons]
    # Whole-year groups are only used when no season can be separated in that year: a field fallow most of the year and then sown
    # still has low year-round greenness, but the rising season must be kept.
    if land is not None and not any(c.end >= land.start for c in calls):
        calls = calls + [land]
    # Flood history of the field (`flood_frequency`): only adjusts confidence, never changes the group.
    return [apply_flood_history(c, flood_freq, rules) for c in calls]


GROUP_SOURCES = ("NASA HLS", "NASA OPERA RTC-S1")


RECENT_DAYS = 60


def recent_call(calls: list[CropCall], day: date) -> CropCall | None:
    """The running season, or the latest season that ended within [RECENT_DAYS] days."""
    recent = [c for c in calls if c.ongoing or (day - c.end).days <= RECENT_DAYS]
    return recent[-1] if recent else None


def current_crop(calls: list[CropCall], day: date) -> Indicator:
    """The `crop_group` indicator: crop group of the running season (or the latest one within 60 days). None if there is none."""
    recent = [c for c in calls if c.ongoing or (day - c.end).days <= RECENT_DAYS]
    if not recent:
        return Indicator(None, "nhóm cây", Confidence("thap", "chưa thấy vụ nào gần đây trên ảnh vệ tinh"), GROUP_SOURCES)
    c = recent[-1]
    return Indicator(c.group, "nhóm cây", c.confidence, GROUP_SOURCES)


# Crop group → `crop` value of `season_history` (contracts/daily-indices.schema.json). Tier 1 cannot tell
# beans from corn, so it records `cay_mau`; without enough signs it records `chua_ro` instead of guessing.
HISTORY_CROP = {
    "lua": "lua",
    "cay_mau": "cay_mau",
    "chua_ro": "chua_ro",
    "dat_trong": "bo_trong",
    "mia": "khac",
    "cay_lau_nam": "khac",
    "mat_nuoc": "khac",
}
SEASON_SHORT = {"dong_xuan": "ĐX", "he_thu": "HT", "thu_dong": "TĐ"}
HISTORY_LIMIT = 15


def season_label(c: CropCall) -> str:
    """Short season name by season start month, e.g. "ĐX 2024". Winter–Spring seasons sown in November–December carry the harvest year."""
    from indices.disease import SEASON_BY_SOW_MONTH

    if c.group in ("mat_nuoc", "dat_trong", "cay_lau_nam") and (c.end - c.start).days >= 300:
        return f"Năm {c.end.year}"
    key = SEASON_BY_SOW_MONTH[c.start.month]
    year = c.start.year + 1 if key == "dong_xuan" and c.start.month >= 11 else c.start.year
    return f"{SEASON_SHORT[key]} {year}"


def season_history(calls: list[CropCall], *, limit: int = HISTORY_LIMIT) -> list[dict]:
    """The `season_history` key for the 15-season strip in the Soil Ledger tab (idea doc §3.1, §3.4): finished seasons, oldest
    first, excluding the running season. Each season: name, crop group, confidence with reason. Straw burning (`straw_burned`) needs
    FIRMS fire points; not done yet, so it is not written (hard rule 1: no number without a measurement)."""
    done = [c for c in calls if not c.ongoing][-limit:]
    return [
        {"label": season_label(c), "crop": HISTORY_CROP[c.group], "confidence": {"level": c.confidence.level, "reason": c.confidence.reason}}
        for c in done
    ]

