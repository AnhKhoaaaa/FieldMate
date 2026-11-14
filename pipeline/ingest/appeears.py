"""AppEEARS result reader: area GeoTIFFs (HLS, MODIS, ECOSTRESS) and point CSVs (SMAP).

Download: `python -m ingest.appeears download` fetches every finished task named `tra-cu-*` into
`data/raw/tra-cu/appeears-<A|B|C>/<task_name>/` (task_ids in docs/huong-dan-lay-du-lieu-earthdata.md, section 4).
Login uses ~/.netrc (urs.earthdata.nasa.gov); no password is written to any file.

Read: each layer becomes a daily Series (shared table in core/series.py). A day's value is the mean of
the valid pixels inside the field; cloud, cloud-shadow or bad pixels are dropped using each product's QA layer."""

from __future__ import annotations

import csv
import re
from collections import defaultdict
from dataclasses import dataclass
from datetime import date, datetime, timedelta
from pathlib import Path
from typing import Callable, Iterable

from core.series import Series

API = "https://appeears.earthdatacloud.nasa.gov/api"

_DOY_RE = re.compile(r"_doy(\d{4})(\d{3})(\d{6})?_aid\d+")
_PRODUCT_RE = re.compile(r"^([A-Za-z0-9_]+?\.\d{3})_")


@dataclass(frozen=True)
class TifInfo:
    path: Path
    product: str
    layer: str
    day: date
    time: str  # HHMMSS when present (HLS, ECOSTRESS), "" otherwise (MODIS)


def parse_name(path: Path) -> TifInfo | None:
    """Parse an AppEEARS file name, e.g.
    `ECO_L4T_ESI.002_2019182_to_2019365_ECO_L4T_ESI.002_ESI_doy2019270072946_aid0001_48N.tif`
    → product `ECO_L4T_ESI.002`, layer `ESI`, date 2019-09-27, time 07:29:46.
    `MOD13Q1.061__250m_16_days_NDVI_doy2019001_aid0001.tif` → layer `_250m_16_days_NDVI`."""
    name = path.name
    m_doy, m_prod = _DOY_RE.search(name), _PRODUCT_RE.match(name)
    if not m_doy or not m_prod:
        return None
    product = m_prod.group(1)
    head = name[: m_doy.start()]
    layer = head[head.rfind(product + "_") + len(product) + 1 :]
    day = date(int(m_doy.group(1)), 1, 1) + timedelta(days=int(m_doy.group(2)) - 1)
    return TifInfo(path, product, layer, day, m_doy.group(3) or "")


def list_tifs(folder: Path) -> list[TifInfo]:
    return [i for i in (parse_name(p) for p in sorted(folder.rglob("*.tif"))) if i]


# ---------- Pixel filtering by QA layer ----------

def hls_fmask_clear(fmask):
    """HLS v2.0 Fmask: bit 1 cloud, bit 2 adjacent to cloud, bit 3 cloud shadow → dropped. 255 means no data.
    (Per the HLS User Guide v2.0 Fmask table [unverified against the latest PDF].)"""
    import numpy as np

    f = fmask.astype("int64")
    return (f != 255) & ((f & 0b1110) == 0) & np.isfinite(fmask)


def modis_reliability_ok(rel):
    """MOD13Q1 pixel reliability: 0 good, 1 marginal; 2 snow, 3 cloud, −1 no data → dropped."""
    return (rel == 0) | (rel == 1)


def ecostress_clear(cloud):
    """ECO_L4T_ESI `cloud` layer: 1 is cloud → dropped [unverified value coding]."""
    return cloud == 0


@dataclass(frozen=True)
class LayerSpec:
    """A layer to read: product, layer name, scale factor, fill value, and the matching QA layer (if any)."""

    product: str
    layer: str
    unit: str
    scale: float = 1.0
    nodata: float | None = None
    valid_range: tuple[float, float] | None = None
    qa_product: str | None = None
    qa_layer: str | None = None
    qa_ok: Callable | None = None


# Scale factors: HLS VI v2.0 stores integers × 10000, MOD13Q1 NDVI × 10000, MOD16A2GF ET × 10 (0.1 kg/m²/8 days).
# Whether AppEEARS has already applied the scale: [unverified on real files]; the reader uses the scale in the file
# metadata when present, and only falls back to the numbers below when the file has none.
LAYERS: dict[str, LayerSpec] = {
    "hls_s30_ndvi": LayerSpec("HLSS30_VI.020", "NDVI", "", 0.0001, -19999, (-1, 1), "HLSS30.020", "Fmask", hls_fmask_clear),
    "hls_s30_evi": LayerSpec("HLSS30_VI.020", "EVI", "", 0.0001, -19999, (-1, 1), "HLSS30.020", "Fmask", hls_fmask_clear),
    "hls_s30_ndwi": LayerSpec("HLSS30_VI.020", "NDWI", "", 0.0001, -19999, (-1, 1), "HLSS30.020", "Fmask", hls_fmask_clear),
    "hls_s30_ndmi": LayerSpec("HLSS30_VI.020", "NDMI", "", 0.0001, -19999, (-1, 1), "HLSS30.020", "Fmask", hls_fmask_clear),
    # EVI for the Xiao 2005 flooding rule (crop-group detection, indices/crop_type.py). Part of HLS VI v2.0 (9 layers:
    # NDVI, EVI, SAVI, MSAVI, NDMI, NDWI, NBR, NBR2, TVI; doi:10.5067/HLS/HLSS30_VI.002). Value range [unverified].
    "hls_s30_evi": LayerSpec("HLSS30_VI.020", "EVI", "", 0.0001, -19999, (-1, 1), "HLSS30.020", "Fmask", hls_fmask_clear),
    "hls_l30_ndvi": LayerSpec("HLSL30_VI.020", "NDVI", "", 0.0001, -19999, (-1, 1), "HLSL30.020", "Fmask", hls_fmask_clear),
    "hls_l30_evi": LayerSpec("HLSL30_VI.020", "EVI", "", 0.0001, -19999, (-1, 1), "HLSL30.020", "Fmask", hls_fmask_clear),
    "hls_l30_ndwi": LayerSpec("HLSL30_VI.020", "NDWI", "", 0.0001, -19999, (-1, 1), "HLSL30.020", "Fmask", hls_fmask_clear),
    "hls_l30_ndmi": LayerSpec("HLSL30_VI.020", "NDMI", "", 0.0001, -19999, (-1, 1), "HLSL30.020", "Fmask", hls_fmask_clear),
    "hls_l30_evi": LayerSpec("HLSL30_VI.020", "EVI", "", 0.0001, -19999, (-1, 1), "HLSL30.020", "Fmask", hls_fmask_clear),
    "modis_ndvi": LayerSpec("MOD13Q1.061", "_250m_16_days_NDVI", "", 0.0001, -3000, (-1, 1), "MOD13Q1.061", "_250m_16_days_pixel_reliability", modis_reliability_ok),
    "modis_et": LayerSpec("MOD16A2GF.061", "ET_500m", "kg/m²/8 ngày", 0.1, None, (0, 3276.0)),
    "modis_pet": LayerSpec("MOD16A2GF.061", "PET_500m", "kg/m²/8 ngày", 0.1, None, (0, 3276.0)),
    "ecostress_esi": LayerSpec("ECO_L4T_ESI.002", "ESI", "", 1.0, None, (0, 2), "ECO_L4T_ESI.002", "cloud", ecostress_clear),
    "ecostress_et": LayerSpec("ECO_L3T_JET.002", "ETdaily", "mm/ngày", 1.0, None, (0, 30)),
}


def _pick(src, arr, points, box):
    """(row, col) indices of the pixels to read: the field's grid cell centers, or the whole box."""
    import numpy as np
    from rasterio.warp import transform, transform_bounds
    from rasterio.windows import from_bounds

    if points:
        xs, ys = transform("EPSG:4326", src.crs, [p[1] for p in points], [p[0] for p in points])
        rc = {src.index(x, y) for x, y in zip(xs, ys)}
        return [(r, c) for r, c in rc if 0 <= r < arr.shape[0] and 0 <= c < arr.shape[1]]
    if box:
        b = transform_bounds("EPSG:4326", src.crs, *box.as_tuple())
        w = from_bounds(*b, transform=src.transform).round_offsets().round_lengths()
        r0, c0 = max(0, int(w.row_off)), max(0, int(w.col_off))
        r1, c1 = min(arr.shape[0], r0 + int(w.height)), min(arr.shape[1], c0 + int(w.width))
        return [(r, c) for r in range(r0, r1) for c in range(c0, c1)]
    return [tuple(x) for x in np.argwhere(np.ones(arr.shape, dtype=bool))]


# Cache of image reads within one run: the 365-day demo build reads the same image folder every day.
# Only full series are cached; callers still cut with .until(day) or until=, so the no-look-ahead rule still holds.
_LAYER_CACHE: dict = {}
_STACK_CACHE: dict = {}


def clear_cache() -> None:
    _LAYER_CACHE.clear()
    _STACK_CACHE.clear()


def read_layer(folder: Path, spec: LayerSpec, *, points: list[tuple[float, float]] | None = None, box=None, min_clear: float = 0.5) -> Series:
    """Same as _read_layer, cached by (folder, layer, points, box)."""
    key = (str(Path(folder).resolve()), spec.product, spec.layer, tuple(points or ()), box, min_clear)
    if key not in _LAYER_CACHE:
        fast = _from_stack(folder, spec, points, min_clear) if points else None
        _LAYER_CACHE[key] = fast if fast is not None else _read_layer(folder, spec, points=points, box=box, min_clear=min_clear)
    return _LAYER_CACHE[key]


def _from_stack(folder: Path, spec: LayerSpec, points, min_clear: float) -> Series | None:
    """Take per-point series from the cached image stack without reopening files (the field cluster changes by day, so points change).
    Only used when all images share one grid and there is one scene per day; otherwise returns None so files are read as before."""
    import numpy as np

    st = read_stack(folder, spec)
    if st is None or st.skipped or st.same_day:
        return None
    h, w = st.shape
    rcs = sorted({st.rc_of(*p) for p in points})
    rcs = [rc for rc in rcs if 0 <= rc[0] < h and 0 <= rc[1] < w]
    if not rcs:
        return Series(spec.layer, spec.unit, f"NASA {spec.product} {spec.layer}", {})
    values = {}
    for d, (vals, ok) in st.layers.items():
        good = [vals[rc] for rc in rcs if ok[rc]]
        if len(good) >= max(1, min_clear * len(rcs)):
            values[d] = round(float(np.mean(good)), 4)
    return Series(spec.layer, spec.unit, f"NASA {spec.product} {spec.layer}", values)


def _read_layer(folder: Path, spec: LayerSpec, *, points: list[tuple[float, float]] | None = None, box=None, min_clear: float = 0.5) -> Series:
    """Daily series of one layer: mean of the valid pixels in [points] (lat, lon) or in [box].

    Days whose clear-pixel share is below [min_clear] (clouds over more than half the field) are dropped.
    Several scenes on the same day (e.g. two overpasses) are averaged."""
    import numpy as np
    import rasterio

    tifs = list_tifs(folder)
    qa_index: dict[tuple[date, str], Path] = {}
    if spec.qa_layer:
        for t in tifs:
            if t.product == spec.qa_product and t.layer == spec.qa_layer:
                qa_index[(t.day, t.time)] = t.path
                qa_index.setdefault((t.day, ""), t.path)
    by_day: dict[date, list[float]] = defaultdict(list)
    for t in tifs:
        if t.product != spec.product or t.layer != spec.layer:
            continue
        with rasterio.open(t.path) as src:
            raw = src.read(1).astype("float64")
            scale = src.scales[0] if src.scales and src.scales[0] not in (0, 1) else spec.scale
            nodata = src.nodata if src.nodata is not None else spec.nodata
            cells = _pick(src, raw, points, box)
        if not cells:
            continue
        valid = np.isfinite(raw)
        if nodata is not None:
            valid &= raw != nodata
        if spec.qa_layer:
            qa_path = qa_index.get((t.day, t.time)) or qa_index.get((t.day, ""))
            if qa_path is None:
                continue  # no QA layer means cloud cover is unknown: drop
            with rasterio.open(qa_path) as q:
                qa = q.read(1)
            if qa.shape == raw.shape:
                valid &= spec.qa_ok(qa)
        vals = raw * scale
        if spec.valid_range:
            valid &= (vals >= spec.valid_range[0]) & (vals <= spec.valid_range[1])
        good = [vals[r, c] for r, c in cells if valid[r, c]]
        if len(good) >= max(1, min_clear * len(cells)):
            by_day[t.day].append(float(np.mean(good)))
    values = {d: round(sum(v) / len(v), 4) for d, v in sorted(by_day.items())}
    return Series(spec.layer, spec.unit, f"NASA {spec.product} {spec.layer}", values)


def merge(*series: Series, name: str | None = None) -> Series:
    """Merge two series of the same variable (e.g. Sentinel-2 and Landsat NDVI in HLS). Same-day values are averaged."""
    acc: dict[date, list[float]] = defaultdict(list)
    for s in series:
        for d, v in s.values.items():
            acc[d].append(v)
    first = series[0]
    return Series(name or first.variable, first.unit, " + ".join(s.source for s in series), {d: round(sum(v) / len(v), 4) for d, v in sorted(acc.items())})


@dataclass(frozen=True)
class Stack:
    """Image stack of one layer on a single grid: date → (scaled values, valid mask)."""

    layers: dict
    transform: object
    crs: object
    shape: tuple[int, int]
    skipped: int = 0  # number of images dropped because of a different grid
    same_day: int = 0  # number of days with several scenes (the stack keeps only one)

    def rc_of(self, lat: float, lon: float) -> tuple[int, int]:
        from rasterio.transform import rowcol
        from rasterio.warp import transform

        xs, ys = transform("EPSG:4326", self.crs, [lon], [lat])
        r, c = rowcol(self.transform, xs[0], ys[0])
        return int(r), int(c)

    def pixel_size_m(self) -> float:
        return abs(self.transform.a)


def read_stack(folder: Path, spec: LayerSpec, *, until: date | None = None) -> Stack | None:
    """Same as _read_stack, cached. The whole stack is cached, then cut at [until]."""
    key = (str(Path(folder).resolve()), spec.product, spec.layer)
    if key not in _STACK_CACHE:
        _STACK_CACHE[key] = _read_stack(folder, spec)
    full = _STACK_CACHE[key]
    if full is None or until is None:
        return full
    return Stack({d: v for d, v in full.layers.items() if d <= until}, full.transform, full.crs, full.shape, full.skipped, full.same_day)


def _read_stack(folder: Path, spec: LayerSpec, *, until: date | None = None) -> Stack | None:
    """Read every image of one layer (up to [until]) into a stack on one grid, cloud-filtered by QA.
    Images whose grid size differs from the first image are dropped."""
    import numpy as np
    import rasterio

    tifs = list_tifs(folder)
    qa = {}
    if spec.qa_layer:
        for t in tifs:
            if t.product == spec.qa_product and t.layer == spec.qa_layer:
                qa.setdefault((t.day, t.time), t.path)
                qa.setdefault((t.day, ""), t.path)
    layers: dict = {}
    ref = None
    skipped = same_day = 0
    for t in tifs:
        if t.product != spec.product or t.layer != spec.layer or (until and t.day > until):
            continue
        with rasterio.open(t.path) as src:
            raw = src.read(1).astype("float64")
            scale = src.scales[0] if src.scales and src.scales[0] not in (0, 1) else spec.scale
            nodata = src.nodata if src.nodata is not None else spec.nodata
            if ref is None:
                ref = (src.transform, src.crs, raw.shape)
            elif raw.shape != ref[2] or src.transform != ref[0]:
                skipped += 1
                continue
        valid = np.isfinite(raw)
        if nodata is not None:
            valid &= raw != nodata
        if spec.qa_layer:
            qp = qa.get((t.day, t.time)) or qa.get((t.day, ""))
            if qp is None:
                continue
            with rasterio.open(qp) as q:
                qarr = q.read(1)
            if qarr.shape != raw.shape:
                continue
            valid &= spec.qa_ok(qarr)
        vals = raw * scale
        if spec.valid_range:
            valid &= (vals >= spec.valid_range[0]) & (vals <= spec.valid_range[1])
        if t.day in layers:
            same_day += 1
        layers[t.day] = (vals, valid)
    if ref is None:
        return None
    return Stack(dict(sorted(layers.items())), ref[0], ref[1], ref[2], skipped, same_day)


# ---------- Point CSV (SMAP) ----------

def read_point_csv(path: Path, layer: str, *, unit: str = "m³/m³", source: str | None = None) -> Series:
    """AppEEARS point CSV: one row per timestamp, a `Date` column and a column holding the layer name.
    SMAP L4 has 8 values per day (every 3 hours) → daily mean. Empty or negative cells (fill value −9999) are dropped."""
    acc: dict[date, list[float]] = defaultdict(list)
    with open(path, newline="", encoding="utf-8-sig") as fh:
        rows = csv.DictReader(fh)
        col = next((c for c in rows.fieldnames or [] if c.endswith(layer)), None)
        if col is None:
            raise KeyError(f"Không thấy cột kết thúc bằng '{layer}' trong {path.name}")
        date_col = next((c for c in rows.fieldnames or [] if c.lower() == "date"), "Date")
        for row in rows:
            raw, ds = row.get(col, ""), row.get(date_col, "")
            try:
                v = float(raw)
                d = datetime.fromisoformat(ds[:10]).date()
            except ValueError:
                continue
            if v < 0:
                continue
            acc[d].append(v)
    values = {d: round(sum(v) / len(v), 4) for d, v in sorted(acc.items())}
    return Series(layer, unit, source or f"NASA SMAP {layer}", values)


def read_smap(folder: Path) -> dict[str, Series]:
    """Read the 3 SMAP layers from AppEEARS CSVs: the demo package task `tra-cu-C-smap`, or the chained requests of
    one field in the daily run (ingest/field_sat.sync_smap). Several files are merged; on the same date the later file wins."""
    files = sorted(folder.rglob("*results.csv")) or sorted(folder.rglob("*.csv"))
    if not files:
        return {}
    layers = (("SM_ROOTZONE", "sm_rootzone", "m³/m³"), ("SM_ROOTZONE_PCTL", "sm_rootzone_pctl", "%"), ("SM_SURFACE", "sm_surface", "m³/m³"))
    out = {}
    for key, layer, unit in layers:
        parts = [read_point_csv(p, layer, unit=unit) for p in files]
        values = {}
        for s in parts:
            values.update(s.values)
        out[key] = Series(parts[0].variable, unit, parts[0].source, dict(sorted(values.items())))
    return out


# ---------- Download ----------

def _session():
    import netrc

    import requests

    user, _, pwd = netrc.netrc().authenticators("urs.earthdata.nasa.gov")
    tok = requests.post(f"{API}/login", auth=(user, pwd), headers={"Content-Type": "application/json"}, timeout=60).json()["token"]
    s = requests.Session()
    s.headers["Authorization"] = f"Bearer {tok}"
    return s


def _get_file(s, url: str, dest: Path, tries: int = 5) -> None:
    """Download one file, retrying when the server drops the connection."""
    import time

    import requests

    for i in range(tries):
        try:
            with s.get(url, stream=True, timeout=300) as r:
                r.raise_for_status()
                tmp = dest.with_suffix(dest.suffix + ".part")
                with open(tmp, "wb") as fh:
                    for chunk in r.iter_content(1 << 20):
                        fh.write(chunk)
                tmp.replace(dest)
                return
        except (requests.ConnectionError, requests.Timeout):
            if i == tries - 1:
                raise
            time.sleep(10 * (i + 1))


def download(root: Path, *, prefix: str = "tra-cu-", only: Iterable[str] | None = None) -> list[tuple[str, str, int, float]]:
    """Download every finished task whose name starts with [prefix]. Files already complete in size are skipped.
    Returns (task name, status, file count, MB) for the job log."""
    s = _session()
    report = []
    for t in s.get(f"{API}/task", timeout=60).json():
        name = t["task_name"]
        if not name.startswith(prefix) or (only and name not in only):
            continue
        if t["status"] != "done":
            report.append((name, t["status"], 0, 0.0))
            continue
        group = "appeears-" + name[len(prefix)][0]
        out = root / group / name
        out.mkdir(parents=True, exist_ok=True)
        files = s.get(f"{API}/bundle/{t['task_id']}", timeout=60).json()["files"]
        for f in files:
            dest = out / f["file_name"].replace("/", "_")
            if dest.exists() and dest.stat().st_size == f["file_size"]:
                continue
            _get_file(s, f"{API}/bundle/{t['task_id']}/{f['file_id']}", dest)
        report.append((name, "done", len(files), round(sum(f["file_size"] for f in files) / 1e6, 1)))
        print(*report[-1], flush=True)
    return report


if __name__ == "__main__":
    import sys

    sys.stdout.reconfigure(encoding="utf-8")
    root = Path(__file__).resolve().parents[1] / "data" / "raw" / "tra-cu"
    for row in download(root):
        print(*row)
