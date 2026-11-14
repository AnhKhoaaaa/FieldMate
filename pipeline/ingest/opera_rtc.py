"""Terrain-corrected Sentinel-1 radar: OPERA L2 RTC-S1 (V1), VH channel.

Downloaded with `earthaccess` (AppEEARS does not offer RTC-S1). Each pass is a 30 m COG covering the whole burst,
so it is clipped to the field box right after download and only the small file is kept.
A fixed burst `T018-037534-IW1` is used so every pass has the same viewing geometry
(docs/huong-dan-lay-du-lieu-earthdata.md, section 5).

Values are linear γ⁰; convert to dB with 10·log10(x)."""

from __future__ import annotations

import math
import re
from datetime import date, datetime
from pathlib import Path

from core.series import Series
from ingest.geo import TRA_CU_BOX, BBox, earthdata_login

SHORT_NAME = "OPERA_L2_RTC-S1_V1"
BURST = "T018-037534-IW1"
SOURCE = "NASA OPERA RTC-S1"

_DATE_RE = re.compile(r"_(\d{8})T\d{6}Z_")


def acquisition_date(name: str) -> date | None:
    """Acquisition date from the file name, e.g. OPERA_L2_RTC-S1_T018-037534-IW1_20191203T224530Z_..._VH.tif."""
    m = _DATE_RE.search(name)
    return datetime.strptime(m.group(1), "%Y%m%d").date() if m else None


def search(start: date, end: date, box: BBox = TRA_CU_BOX, burst: str = BURST):
    import earthaccess

    earthdata_login()
    return earthaccess.search_data(
        short_name=SHORT_NAME,
        granule_name=f"OPERA_L2_RTC-S1_{burst}_*",
        temporal=(start.isoformat(), end.isoformat()),
        bounding_box=box.as_tuple(),
    )


def clip_to_box(src_path: Path, dst_path: Path, box: BBox = TRA_CU_BOX) -> None:
    """Clip a COG to the box (box reprojected to the file's CRS) and write a small GeoTIFF."""
    import rasterio
    from rasterio.warp import transform_bounds
    from rasterio.windows import from_bounds

    with rasterio.open(src_path) as src:
        bounds = transform_bounds("EPSG:4326", src.crs, *box.as_tuple())
        win = from_bounds(*bounds, transform=src.transform).round_offsets().round_lengths()
        data = src.read(1, window=win)
        profile = src.profile | {
            "height": data.shape[0],
            "width": data.shape[1],
            "transform": src.window_transform(win),
            "driver": "GTiff",
            "compress": "deflate",
            "tiled": False,
        }
        profile.pop("blockxsize", None)
        profile.pop("blockysize", None)
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        with rasterio.open(dst_path, "w", **profile) as dst:
            dst.write(data, 1)


def download_clipped(start: date, end: date, out_dir: Path, *, keep_original: bool = False) -> list[Path]:
    """Download VH and mask for passes in [start, end], clip to the box, save to out_dir/clip/.

    Passes that already have a clip are skipped. Returns the list of new clips. Prints the source file size to estimate a full-series download."""
    import earthaccess

    granules = search(start, end)
    # VV is used for crop-group detection (tall crops, buildings, open water; indices/crop_type.py).
    # OPERA RTC-S1 ships one GeoTIFF per polarization (usually VV and VH; ASF, OPERA RTC-S1 Product Guide).
    urls = [u for g in granules for u in g.data_links() if u.endswith(("_VH.tif", "_VV.tif", "_mask.tif"))]
    clip_dir = out_dir / "clip"
    todo = [u for u in urls if not (clip_dir / Path(u).name).exists()]
    print(f"{len(granules)} lượt, {len(urls)} file, cần tải {len(todo)}")
    made = []
    batch = 16  # download in parallel batches (one file at a time takes about 30 seconds per pass)
    for i in range(0, len(todo), batch):
        chunk = todo[i : i + batch]
        got = []
        for attempt in range(3):
            try:
                got = earthaccess.download(chunk, str(out_dir / "orig"), threads=batch, show_progress=False)
                break
            except Exception as e:  # noqa: BLE001 — network error, retry the whole batch
                print(f"  lô {i // batch + 1} lỗi ({e}), thử lại")
        for p in map(Path, got):
            if not p.exists():
                continue
            dst = clip_dir / p.name
            try:
                clip_to_box(p, dst)
            except Exception as e:  # noqa: BLE001 — partial download, the next run fetches it again
                print(f"  BỎ QUA {p.name}: cắt không được ({e})")
                p.unlink(missing_ok=True)
                continue
            made.append(dst)
            if not keep_original:
                p.unlink()
        print(f"  xong {min(i + batch, len(todo))}/{len(todo)} file", flush=True)
    return made


def _db(x: float) -> float:
    return 10 * math.log10(x)


_VH_CACHE: dict = {}


def read_vh_series(clip_dir: Path, *, points: list[tuple[float, float]] | None = None, box: BBox | None = None) -> Series:
    """Same as _read_vh_series, cached. Callers cut with .until(day)."""
    return _cached("VH", clip_dir, points, box)


def read_vv_series(clip_dir: Path, *, points: list[tuple[float, float]] | None = None, box: BBox | None = None) -> Series:
    """VV series (dB), read the same way as VH. An empty series when the folder has no VV files yet."""
    return _cached("VV", clip_dir, points, box)


def _cached(pol: str, clip_dir: Path, points, box) -> Series:
    key = (pol, str(Path(clip_dir).resolve()), tuple(points or ()), box)
    if key not in _VH_CACHE:
        _VH_CACHE[key] = _read_vh_series(clip_dir, points=points, box=box, pol=pol)
    return _VH_CACHE[key]


def _read_vh_series(clip_dir: Path, *, points: list[tuple[float, float]] | None = None, box: BBox | None = None, pol: str = "VH") -> Series:
    """Daily [pol] series (dB): mean of the valid pixels in [points] (lat, lon) or in [box].

    The mean is taken on linear γ⁰ before converting to dB. Masked pixels (radar shadow, layover) are dropped."""
    import numpy as np
    import rasterio
    from rasterio.warp import transform

    values: dict[date, float] = {}
    for vh_path in sorted(clip_dir.glob(f"*_{pol}.tif")):
        day = acquisition_date(vh_path.name)
        if day is None:
            continue
        with rasterio.open(vh_path) as src:
            arr = src.read(1).astype("float64")
            nodata = src.nodata
            mask_path = vh_path.with_name(vh_path.name.replace(f"_{pol}.tif", "_mask.tif"))
            valid = np.isfinite(arr) & (arr > 0)
            if nodata is not None:
                valid &= arr != nodata
            if mask_path.exists():
                with rasterio.open(mask_path) as m:
                    valid &= m.read(1) == 0
            if points:
                xs, ys = transform("EPSG:4326", src.crs, [p[1] for p in points], [p[0] for p in points])
                picks = []
                for x, y in zip(xs, ys):
                    r, c = src.index(x, y)
                    if 0 <= r < arr.shape[0] and 0 <= c < arr.shape[1] and valid[r, c]:
                        picks.append(arr[r, c])
            else:
                picks = list(arr[valid])
        if picks:
            values[day] = round(_db(float(np.mean(picks))), 2)
    return Series(pol, "dB", f"{SOURCE} {pol}", values)


if __name__ == "__main__":
    import argparse

    ap = argparse.ArgumentParser(description="Tải OPERA RTC-S1 cho thửa Trà Cú, cắt theo khung")
    ap.add_argument("--start", type=date.fromisoformat, required=True)
    ap.add_argument("--end", type=date.fromisoformat, required=True)
    ap.add_argument("--out", type=Path, default=Path(__file__).resolve().parents[1] / "data" / "raw" / "tra-cu" / "rtc-s1")
    ap.add_argument("--keep-original", action="store_true")
    a = ap.parse_args()
    download_clipped(a.start, a.end, a.out, keep_original=a.keep_original)
