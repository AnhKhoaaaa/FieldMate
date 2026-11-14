"""Growth stage by accumulated heat, and progress lag versus a normal year (idea doc §3).

- Stage by heat: compare the heat accumulated since sowing with the crop catalog's `stages_gdd` thresholds.
- Progress lag: how many days a normal year would need to reach the heat accumulated so far.
  The result is in days: positive means the crop is ahead of a normal year, negative means behind. For example, in a hot year 40 days
  reach the heat a normal year needs 44 days for, so the crop is 4 days ahead.

Only data up to [day] is used (hard rule 5). NDVI checks of the stage will be added once the satellite series is wired in."""

from __future__ import annotations

from datetime import date, timedelta

from core.series import Confidence, Indicator, Series, same_day_in_year
from indices.knowledge import CropParams
from indices.weather import _effective_end, _join, _lag_reason

STAGE_NAMES = {
    "nay_mam": "nảy mầm",
    "de_nhanh": "đẻ nhánh",
    "lam_dong": "làm đòng",
    "tro_bong": "trổ bông",
    "chin": "chín",
}


def _heat_sum(t2m: Series, start: date, end: date, crop: CropParams) -> tuple[float, int]:
    """Heat sum and the number of days with data in [start, end]."""
    vals = t2m.between(start, end)
    return sum(max(0.0, v - crop.base_temp_c) for v in vals.values()), len(vals)


def stage_by_heat(t2m: Series, sow: date, day: date, crop: CropParams) -> Indicator:
    """Stage by accumulated heat. The value is a stage code (e.g. `de_nhanh`); the app turns it into text."""
    past = t2m.until(day)
    end = _effective_end(day, past)
    if not crop.stages_gdd or end is None or end < sow:
        return Indicator(None, "giai đoạn", Confidence("thap", "thiếu số liệu nhiệt độ"), (t2m.source,))
    total, n = _heat_sum(past, sow, end, crop)
    expected_days = (end - sow).days + 1
    if n < expected_days * 0.9:
        return Indicator(None, "giai đoạn", Confidence("thap", "thiếu số liệu nhiệt độ nhiều ngày"), (t2m.source,))
    reason = _join("đoán theo nhiệt độ của cả vùng, chưa đối chiếu ảnh vệ tinh", _lag_reason(day, end, "số"))
    return Indicator(crop.stage_at_gdd(total), "giai đoạn", Confidence("vua", reason), (t2m.source,))


def _days_to_reach(t2m: Series, sow: date, target: float, crop: CropParams, limit: int) -> int | None:
    """Days from [sow] until the accumulated heat reaches [target]. Returns None when more than 10% of the data is missing."""
    acc = 0.0
    missing = 0
    for i in range(limit):
        d = sow + timedelta(days=i)
        v = t2m.values.get(d)
        if v is None:
            missing += 1
            if missing > limit * 0.1:
                return None
            continue
        acc += max(0.0, v - crop.base_temp_c)
        if acc >= target:
            return i + 1
    return None


def progress_lag(t2m: Series, sow: date, day: date, crop: CropParams, *, years: int = 10) -> Indicator:
    """Progress lag (days) versus a normal year. Positive: ahead of a normal year; negative: behind.

    For each earlier year, sown on the same month and day, count the days needed to reach this year's accumulated heat;
    average them, then subtract the days elapsed this year."""
    past = t2m.until(day)
    end = _effective_end(day, past)
    if end is None or end < sow:
        return Indicator(None, "ngày", Confidence("thap", "thiếu số liệu nhiệt độ"), (t2m.source,))
    now_days = (end - sow).days + 1
    total, n = _heat_sum(past, sow, end, crop)
    if n < now_days * 0.9 or total <= 0:
        return Indicator(None, "ngày", Confidence("thap", "thiếu số liệu nhiệt độ nhiều ngày"), (t2m.source,))
    found = []
    for back in range(1, years + 1):
        sow_y = same_day_in_year(sow, sow.year - back)
        need = _days_to_reach(past, sow_y, total, crop, limit=now_days * 2 + 30)
        if need is not None:
            found.append(need)
    if not found:
        return Indicator(None, "ngày", Confidence("thap", "chưa có số mọi năm để so"), (t2m.source,))
    normal_days = sum(found) / len(found)
    lag = round(normal_days - now_days)
    level = "vua" if len(found) >= 5 else "thap"
    reason = _join(f"so với nhiệt độ {len(found)} năm trước của cả vùng", _lag_reason(day, end, "số"))
    return Indicator(lag, "ngày", Confidence(level, reason), (t2m.source,))
