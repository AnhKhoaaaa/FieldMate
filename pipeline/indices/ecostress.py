"""Water stress of cash crops from ECOSTRESS (idea doc §3.3).

ESI (`ECO_L4T_ESI`) is the ratio of actual to potential evapotranspiration: close to 1 means the crop has enough water,
lower means drier. Used for cash crops only: over a flooded rice field the thermal image mostly measures the water surface.
A recent clear-sky image serves as the second piece of evidence for the water deficit index (raises its confidence to "high").

Images are very sparse: the Tra Cu field has only 4 ESI images from 7/2018 to 8/2020 (2019-01-13, 2019-09-27, 2020-02-12, 2020-03-30).
The value coding of the `cloud` layer is unverified (ingest/appeears.py, `ecostress_clear`)."""

from __future__ import annotations

from dataclasses import replace
from datetime import date

from core.series import Confidence, Indicator, Series

SRC = "NASA ECOSTRESS ESI"
RICE_REASON = "ruộng đang trồng lúa nước; ảnh nhiệt chủ yếu đo mặt nước nên không dùng cho lúa"
MAX_AGE_DAYS = 16  # older images no longer describe the current state [unverified]


def _fmt(d: date) -> str:
    return f"{d.day}/{d.month}/{d.year}"


def latest_esi(esi: Series | None, day: date, *, max_age: int = MAX_AGE_DAYS) -> tuple[date, float] | None:
    """Latest clear-sky ESI image up to [day], no older than [max_age] days."""
    if esi is None:
        return None
    last = esi.last_date(day)
    if last is None or (day - last).days > max_age:
        return None
    return last, esi.values[last]


def upland_water_stress(esi: Series | None, day: date, *, rice: bool) -> Indicator:
    """Field ESI on the latest clear-sky image, plus the mean of same-month images in earlier years. Left empty for rice."""
    unit = "chỉ số 0–1"
    if rice:
        return Indicator(None, unit, Confidence("vua", RICE_REASON), (SRC,))
    got = latest_esi(esi, day)
    if got is None:
        return Indicator(None, unit, Confidence("thap", f"không có ảnh nhiệt trời quang trong {MAX_AGE_DAYS} ngày qua"), (SRC,))
    d, v = got
    same_month = [x for k, x in esi.values.items() if k.month == d.month and k.year < d.year]
    normal = round(sum(same_month) / len(same_month), 2) if same_month else None
    why = f"ảnh nhiệt trời quang ngày {_fmt(d)}; ô ảnh 70 m, rộng hơn ruộng"
    if normal is None:
        why += "; chưa có ảnh cùng tháng các năm trước để so"
    return Indicator(round(v, 2), unit, Confidence("vua", why), (SRC,), normal=normal)


def confirm_deficit(deficit: Indicator, esi: Series | None, day: date, *, rice: bool) -> Indicator:
    """When the water deficit also has a recent clear-sky thermal image (cash crops), its confidence goes up to "high" (idea doc §3.3)."""
    if rice or deficit.value is None:
        return deficit
    got = latest_esi(esi, day)
    if got is None:
        return deficit
    d, _ = got
    reason = deficit.confidence.reason.replace("; chưa có ảnh nhiệt trời quang", "").replace("chưa có ảnh nhiệt trời quang", "").strip("; ")
    reason = f"{reason}; có ảnh nhiệt trời quang ngày {_fmt(d)} xác nhận" if reason else f"có ảnh nhiệt trời quang ngày {_fmt(d)} xác nhận"
    return replace(deficit, confidence=Confidence("cao", reason), sources=(*deficit.sources, SRC))
