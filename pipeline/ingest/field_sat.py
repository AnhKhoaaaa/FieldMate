"""Per-field satellite data for the live run (runs daily, for every field the app uploads).

AppEEARS suits one-off bulk downloads (the Tra Cu demo package), but each request waits for hours, so it is not used for daily images.
Images are read straight from the COG files in NASA archives, fetching only the patch around the field (field box padded by [MARGIN_M] to include neighbors):
- HLS vegetation indices v2.0 (`HLSS30_VI`, `HLSL30_VI`, LP DAAC): NDVI, NDMI, NDWI, EVI, plus that granule's Fmask.
- OPERA RTC-S1 radar (ASF): VH, VV, mask.
- ECOSTRESS ESI v002 (`ECO_L4T_ESI`, LP DAAC, same MGRS tiles as HLS): ESI, cloud.
Two sources cannot be read patch by patch:
- SMAP L4 (`SPL4SMGP`): global 3-hourly HDF5 files → submit an AppEEARS point request for the field center and collect
  the result on the next run (a one-day lag for soil moisture is fine: this index always has low confidence, 9 km pixels).
- NASADEM (`NASADEM_HGT`): one 1° × 1° tile, downloaded once and shared by every field in the tile.

History fetched on the first run (later runs only fetch what is new):
- HLS, radar: [HISTORY_DAYS] = 5 years + 120 days. Cash-crop seasons are counted over 5 years, fallow days over 3 full years
  (indices/soil_log.py); the extra 120 days let the first season of the 5-year window be separated.
- ECOSTRESS: from the first day with data [ECOSTRESS_START]; water stress versus the same month in earlier years (indices/ecostress.py).
- SMAP: 10 years (compared with the previous 10 years, indices/climate.soil_moisture_anomaly), not before [SMAP_START].
- NASA POWER weather is not fetched here: run_day.py fetches 10 years itself, plus a 30-year climate baseline.

Clipped files are named **like AppEEARS** (HLS) or keep their original names (OPERA), so run_day.py reads them with the same readers
via --sat-dir and --radar-dir (hard rule 6: two modes, one engine). Each field has its own folder with a `state.json` listing
the granules already seen: the first run fetches [history_days] days, later runs only ask for new granules (looking back [RECHECK_DAYS] days,
because NASA may publish older granules a few days late).

Granules whose clouds cover the whole field box only have their Fmask read and are marked as seen; the other 4 layers are skipped.
A field uses only one HLS tile (MGRS) and one radar burst: mixing tiles or viewing geometries would misalign the image stack.

Earthdata login via ~/.netrc (GDAL reads it and keeps cookies in the cache folder). Radar needs an account that has accepted
the ASF terms (docs/huong-dan-lay-du-lieu-earthdata.md section 4).

Example (run inside pipeline/):
    .venv/bin/python -m ingest.field_sat --field ../contracts/field.example.json --out data/sat --date 2026-11-15"""

from __future__ import annotations

import json
import math
import re
from collections import Counter
from concurrent.futures import ThreadPoolExecutor, as_completed
from dataclasses import dataclass, field as dc_field
from datetime import date, datetime, timedelta
from pathlib import Path
from typing import Callable

from ingest.geo import BBox

MARGIN_M = 600  # the 500 m radius of the neighbor indices, plus a little
RECHECK_DAYS = 20
HISTORY_DAYS = 5 * 365 + 120  # see the module docstring
ECOSTRESS_START = date(2018, 7, 9)
SMAP_START = date(2015, 3, 31)
SMAP_YEARS = 10

VI_LAYERS = ("NDVI", "NDMI", "NDWI", "EVI")
# CMR product id → product name in AppEEARS-style file names (ingest/appeears.LAYERS).
HLS = {
    "HLSS30_VI": ("HLSS30_VI.020", "HLSS30.020"),
    "HLSL30_VI": ("HLSL30_VI.020", "HLSL30.020"),
}
OPERA = "OPERA_L2_RTC-S1_V1"
RADAR_FILES = ("_VH.tif", "_VV.tif", "_mask.tif")

_HLS_RE = re.compile(r"\.(T\d{2}[A-Z]{3})\.(\d{4})(\d{3})T(\d{6})\.")
_BURST_RE = re.compile(r"_(T\d{3}-\d{6}-IW\d)_")


@dataclass(frozen=True)
class Granule:
    """One granule: granule id (GranuleUR) and its file URLs."""

    ur: str
    links: tuple[str, ...]


@dataclass
class SyncReport:
    seen: int = 0  # granules found
    new: int = 0  # granules not seen yet
    written: int = 0  # granules with images written
    cloudy: int = 0  # granules fully clouded over the field box
    failed: list[str] = dc_field(default_factory=list)


# ---------- Box, file names ----------

def field_box(field: dict, margin_m: float = MARGIN_M) -> BBox:
    """Bounding box of the field's grid cells (or center), padded by [margin_m] meters on each side."""
    pts = [(c["lat"], c["lon"]) for c in (field.get("grid") or {}).get("cells") or []]
    pts += [(c["lat"], c["lon"]) for c in (field.get("boundary") or {}).get("corners") or []]
    if not pts:
        pts = [(field["centroid"]["lat"], field["centroid"]["lon"])]
    lats, lons = [p[0] for p in pts], [p[1] for p in pts]
    dlat = margin_m / 111_320.0
    dlon = margin_m / (111_320.0 * math.cos(math.radians(sum(lats) / len(lats))))
    return BBox(round(min(lons) - dlon, 6), round(min(lats) - dlat, 6), round(max(lons) + dlon, 6), round(max(lats) + dlat, 6))


def hls_tile(ur: str) -> str | None:
    m = _HLS_RE.search(ur + ".")
    return m.group(1) if m else None


def hls_time(ur: str) -> tuple[date, str] | None:
    """Acquisition date and time from an HLS granule id, e.g. HLS-VI.S30.T48PXR.2026309T031919.v2.0 → (2026-11-05, "031919")."""
    m = _HLS_RE.search(ur + ".")
    if not m:
        return None
    return date(int(m.group(2)), 1, 1) + timedelta(days=int(m.group(3)) - 1), m.group(4)


def appeears_name(product: str, layer: str, day: date, time: str) -> str:
    """AppEEARS-style file name that ingest/appeears.parse_name can read."""
    return f"{product}_{layer}_doy{day.year}{day.timetuple().tm_yday:03d}{time}_aid0001.tif"


def burst_of(ur: str) -> str | None:
    m = _BURST_RE.search(ur)
    return m.group(1) if m else None


# ---------- Reading image patches over the network ----------

def gdal_env(cookie_dir: Path):
    """GDAL environment for reading COGs on Earthdata: log in via ~/.netrc, keep cookies, no directory listing."""
    import rasterio

    cookie_dir.mkdir(parents=True, exist_ok=True)
    ck = str(cookie_dir / "earthdata-cookies.txt")
    return rasterio.Env(
        GDAL_HTTP_NETRC="YES",
        GDAL_HTTP_COOKIEFILE=ck,
        GDAL_HTTP_COOKIEJAR=ck,
        GDAL_DISABLE_READDIR_ON_OPEN="EMPTY_DIR",
        CPL_VSIL_CURL_ALLOWED_EXTENSIONS=".tif",
        GDAL_HTTP_MAX_RETRY="4",
        GDAL_HTTP_RETRY_DELAY="3",
    )


def _remote(url: str) -> str:
    return url if "://" not in url else "/vsicurl/" + url


def clip(src_path: str, dst: Path, box: BBox):
    """Read the patch of [src_path] (file path or URL) inside [box], write a small GeoTIFF, return the array read.
    Parts of the box outside the image are filled with the fill value, so every granule on a tile has the same size."""
    import rasterio
    from rasterio.warp import transform_bounds
    from rasterio.windows import from_bounds

    with rasterio.open(_remote(src_path)) as src:
        bounds = transform_bounds("EPSG:4326", src.crs, *box.as_tuple())
        win = from_bounds(*bounds, transform=src.transform).round_offsets().round_lengths()
        fill = src.nodata if src.nodata is not None else 0
        data = src.read(1, window=win, boundless=True, fill_value=fill)
        profile = {
            "driver": "GTiff",
            "height": data.shape[0],
            "width": data.shape[1],
            "count": 1,
            "dtype": data.dtype,
            "crs": src.crs,
            "transform": src.window_transform(win),
            "nodata": src.nodata,
        }
        scales, offsets = src.scales, src.offsets
    dst.parent.mkdir(parents=True, exist_ok=True)
    tmp = dst.with_suffix(".part")
    with rasterio.open(tmp, "w", **profile) as out:
        out.write(data, 1)
        out.scales, out.offsets = scales, offsets
    tmp.replace(dst)
    return data


# ---------- State ----------

def _load_state(folder: Path) -> dict:
    p = folder / "state.json"
    return json.loads(p.read_text(encoding="utf-8")) if p.exists() else {}


def _save_state(folder: Path, state: dict) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "state.json").write_text(json.dumps(state, ensure_ascii=False, indent=1, sort_keys=True) + "\n", encoding="utf-8")


def _window_start(state: dict, until: date, history_days: int) -> date:
    """First date to query: on the first run (or when more history is needed than last time) go back the full [history_days];
    later runs only go back [RECHECK_DAYS] days from the previous run."""
    first = until - timedelta(days=history_days)
    since, last = state.get("since"), state.get("until")
    if not last or not since or date.fromisoformat(since) > first:
        return first
    return max(first, date.fromisoformat(last) - timedelta(days=RECHECK_DAYS))


def _covered(state: dict, start: date, until: date) -> dict:
    since = min(filter(None, (state.get("since"), start.isoformat())))
    return {"since": since, "until": max(filter(None, (state.get("until"), until.isoformat())))}


SAVE_EVERY = 20  # write state.json every this many granules: an interrupted run does not start over next time


def _run_all(todo: list[Granule], one, rep: SyncReport, done: set, save, *, workers: int, cookie_dir: Path) -> None:
    """Run [one] for each granule in parallel. Failed granules are not marked as seen (retried next time)."""

    def safe(g: Granule) -> tuple[str, str]:
        try:
            return one(g)
        except Exception as e:  # noqa: BLE001 — network error on one granule
            return g.ur, f"lỗi: {e}"

    with gdal_env(cookie_dir), ThreadPoolExecutor(max_workers=workers) as pool:
        for i, fut in enumerate(as_completed([pool.submit(safe, g) for g in todo]), 1):
            ur, what = fut.result()
            if what.startswith("lỗi"):
                rep.failed.append(f"{ur}: {what}")
            else:
                rep.written += what in ("ghi", "đã có")
                rep.cloudy += what == "mây"
                done.add(ur)
            if i % SAVE_EVERY == 0:
                save()
    save()


# ---------- HLS ----------

def search_hls(box: BBox, start: date, end: date) -> list[Granule]:
    """HLS VI granules (Sentinel-2 and Landsat) covering [box] within [start, end]."""
    import earthaccess

    from ingest.geo import earthdata_login

    earthdata_login()
    out = []
    for short in HLS:
        for g in earthaccess.search_data(short_name=short, bounding_box=box.as_tuple(), temporal=(start.isoformat(), end.isoformat())):
            out.append(Granule(g["umm"]["GranuleUR"], tuple(g.data_links())))
    return out


def _hls_product(ur: str) -> tuple[str, str] | None:
    if ".S30." in ur:
        return HLS["HLSS30_VI"]
    if ".L30." in ur:
        return HLS["HLSL30_VI"]
    return None


def _clear_any(fmask) -> bool:
    from ingest.appeears import hls_fmask_clear

    return bool(hls_fmask_clear(fmask).any())


def sync_hls(
    field: dict,
    folder: Path,
    until: date,
    *,
    history_days: int = HISTORY_DAYS,
    search: Callable[[BBox, date, date], list[Granule]] = search_hls,
    workers: int = 8,
    cookie_dir: Path | None = None,
) -> SyncReport:
    """Update the field's HLS image folder up to [until]. Writes AppEEARS-style files into [folder]."""
    box = field_box(field)
    state = _load_state(folder)
    start = _window_start(state, until, history_days)
    granules = [g for g in search(box, start, until) if hls_time(g.ur) and hls_time(g.ur)[0] <= until]
    rep = SyncReport(seen=len(granules))
    tile = state.get("tile")
    if tile is None and granules:
        # The tile covering the field in the most granules (where two tiles overlap, keep one).
        tile = Counter(hls_tile(g.ur) for g in granules).most_common(1)[0][0]
    done = set(state.get("done", []))
    todo = [g for g in granules if hls_tile(g.ur) == tile and g.ur not in done]
    rep.new = len(todo)

    def one(g: Granule) -> tuple[str, str]:
        day, time = hls_time(g.ur)
        vi_product, qa_product = _hls_product(g.ur)
        links = {u.rsplit(".", 2)[-2]: u for u in g.links if u.endswith(".tif")}
        if "Fmask" not in links or any(x not in links for x in VI_LAYERS):
            return g.ur, "thiếu file"
        fmask_dst = folder / appeears_name(qa_product, "Fmask", day, time)
        vi_dst = [folder / appeears_name(vi_product, x, day, time) for x in VI_LAYERS]
        if fmask_dst.exists() and all(p.exists() for p in vi_dst):
            return g.ur, "đã có"  # the previous run was interrupted before writing state.json
        fmask = clip(links["Fmask"], fmask_dst, box)
        if not _clear_any(fmask):
            fmask_dst.unlink(missing_ok=True)
            return g.ur, "mây"
        for layer, dst in zip(VI_LAYERS, vi_dst):
            clip(links[layer], dst, box)
        return g.ur, "ghi"

    def save() -> None:
        if tile:
            # The full [start, until] range is complete only when no granule failed; otherwise keep the old range so the next run asks again.
            covered = _covered(state, start, until) if not rep.failed and todo_set <= done else {}
            _save_state(folder, {**state, "tile": tile, "done": sorted(done), **covered})

    todo_set = {g.ur for g in todo}
    _run_all(todo, one, rep, done, save, workers=workers, cookie_dir=cookie_dir or folder)
    return rep


# ---------- Radar OPERA RTC-S1 ----------

def search_radar(box: BBox, start: date, end: date) -> list[Granule]:
    import earthaccess

    from ingest.geo import earthdata_login

    earthdata_login()
    res = earthaccess.search_data(short_name=OPERA, bounding_box=box.as_tuple(), temporal=(start.isoformat(), end.isoformat()))
    return [Granule(g["umm"]["GranuleUR"], tuple(cumulus_url(u) for u in g.data_links())) for g in res]


CUMULUS = "https://cumulus.asf.earthdatacloud.nasa.gov/OPERA/OPERA_L2_RTC-S1"


def cumulus_url(url: str) -> str:
    """Older OPERA granules (before about mid-2024) only list datapool.asf.alaska.edu URLs, and patch reads through GDAL return 403.
    The same file exists in the cumulus archive (that granule's S3 URL) and can be read: switch to it."""
    if "datapool.asf.alaska.edu" not in url or not url.endswith(RADAR_FILES):
        return url
    name = url.rsplit("/", 1)[-1]
    return f"{CUMULUS}/{name.rsplit('_', 1)[0]}/{name}"


def sync_radar(
    field: dict,
    folder: Path,
    until: date,
    *,
    history_days: int = HISTORY_DAYS,
    search: Callable[[BBox, date, date], list[Granule]] = search_radar,
    workers: int = 8,
    cookie_dir: Path | None = None,
) -> SyncReport:
    """Update the field's radar folder up to [until]; original file names are kept (ingest/opera_rtc reads by name)."""
    from ingest.opera_rtc import acquisition_date

    box = field_box(field)
    state = _load_state(folder)
    start = _window_start(state, until, history_days)
    granules = [g for g in search(box, start, until)
                if (d := acquisition_date(g.ur + "_")) is None or d <= until]
    rep = SyncReport(seen=len(granules))
    burst = state.get("burst")
    if burst is None and granules:
        # The burst with the most granules: denser, and the series keeps a single viewing geometry.
        burst = Counter(burst_of(g.ur) for g in granules).most_common(1)[0][0]
    done = set(state.get("done", []))
    todo = [g for g in granules if burst_of(g.ur) == burst and g.ur not in done]
    rep.new = len(todo)

    def one(g: Granule) -> tuple[str, str]:
        links = [u for u in g.links if u.endswith(RADAR_FILES)]
        if not any(u.endswith("_VH.tif") for u in links):
            return g.ur, "thiếu file"
        dsts = [folder / u.rsplit("/", 1)[-1] for u in links]
        if all(p.exists() for p in dsts):
            return g.ur, "đã có"
        for u, dst in zip(links, dsts):
            clip(u, dst, box)
        return g.ur, "ghi"

    def save() -> None:
        if burst:
            covered = _covered(state, start, until) if not rep.failed and todo_set <= done else {}
            _save_state(folder, {**state, "burst": burst, "done": sorted(done), **covered})

    todo_set = {g.ur for g in todo}
    _run_all(todo, one, rep, done, save, workers=workers, cookie_dir=cookie_dir or folder)
    return rep


# ---------- ECOSTRESS ESI ----------

ECOSTRESS = ("ECO_L4T_ESI", "002", "ECO_L4T_ESI.002")  # CMR id, version, product name in file names (appeears.LAYERS)
ECOSTRESS_FILES = ("ESI", "cloud")
_ECO_RE = re.compile(r"_(\d{2}[A-Z]{3})_(\d{8})T(\d{6})_")


def eco_time(ur: str) -> tuple[str, date, str] | None:
    """(tile, date, time) from a granule id, e.g. ECOv002_L4T_ESI_46806_003_48PXR_20261006T233723_0713_02."""
    m = _ECO_RE.search(ur + "_")
    if not m:
        return None
    return m.group(1), datetime.strptime(m.group(2), "%Y%m%d").date(), m.group(3)


def search_ecostress(box: BBox, start: date, end: date) -> list[Granule]:
    import earthaccess

    from ingest.geo import earthdata_login

    earthdata_login()
    short, version, _ = ECOSTRESS
    res = earthaccess.search_data(short_name=short, version=version, bounding_box=box.as_tuple(), temporal=(start.isoformat(), end.isoformat()))
    return [Granule(g["umm"]["GranuleUR"], tuple(g.data_links())) for g in res]


def sync_ecostress(
    field: dict,
    folder: Path,
    until: date,
    *,
    search: Callable[[BBox, date, date], list[Granule]] = search_ecostress,
    workers: int = 8,
    cookie_dir: Path | None = None,
) -> SyncReport:
    """Update the field's ESI images (AppEEARS-style names, so run_day reads them from the same image folder as HLS)."""
    box = field_box(field)
    state = _load_state(folder)
    start = _window_start(state, until, (until - ECOSTRESS_START).days)
    granules = [g for g in search(box, start, until) if (t := eco_time(g.ur)) and t[1] <= until]
    rep = SyncReport(seen=len(granules))
    tile = state.get("tile") or (Counter(eco_time(g.ur)[0] for g in granules).most_common(1)[0][0] if granules else None)
    done = set(state.get("done", []))
    todo = [g for g in granules if eco_time(g.ur)[0] == tile and g.ur not in done]
    rep.new = len(todo)
    product = ECOSTRESS[2]

    def one(g: Granule) -> tuple[str, str]:
        _, day, time = eco_time(g.ur)
        links = {u.rsplit("_", 1)[-1][:-4]: u for u in g.links if u.endswith(".tif")}
        if any(x not in links for x in ECOSTRESS_FILES):
            return g.ur, "thiếu file"
        dst = {x: folder / appeears_name(product, x, day, time) for x in ECOSTRESS_FILES}
        if all(p.exists() for p in dst.values()):
            return g.ur, "đã có"
        cloud = clip(links["cloud"], dst["cloud"], box)
        if not (cloud == 0).any():  # appeears.ecostress_clear: 0 means no cloud
            dst["cloud"].unlink(missing_ok=True)
            return g.ur, "mây"
        clip(links["ESI"], dst["ESI"], box)
        return g.ur, "ghi"

    def save() -> None:
        if tile:
            covered = _covered(state, start, until) if not rep.failed and todo_set <= done else {}
            _save_state(folder, {**state, "tile": tile, "done": sorted(done), **covered})

    todo_set = {g.ur for g in todo}
    _run_all(todo, one, rep, done, save, workers=workers, cookie_dir=cookie_dir or folder)
    return rep


# ---------- SMAP via AppEEARS point requests ----------

SMAP_LAYERS = ("Geophysical_Data_sm_rootzone", "Geophysical_Data_sm_rootzone_pctl", "Geophysical_Data_sm_surface")


class AppeearsClient:
    """Call the AppEEARS API with the ~/.netrc account (ingest/appeears._session)."""

    def __init__(self):
        from ingest.appeears import API, _session

        self.api, self.s = API, _session()

    def submit(self, task: dict) -> str:
        r = self.s.post(f"{self.api}/task", json=task, timeout=120)
        r.raise_for_status()
        return r.json()["task_id"]

    def status(self, task_id: str) -> str:
        r = self.s.get(f"{self.api}/task/{task_id}", timeout=60)
        if r.status_code == 404:
            return "missing"
        r.raise_for_status()
        return r.json().get("status", "?")

    def results(self, task_id: str, dest: Path) -> list[Path]:
        """Download the task's result CSV files into [dest]."""
        from ingest.appeears import _get_file

        files = self.s.get(f"{self.api}/bundle/{task_id}", timeout=60).json()["files"]
        out = []
        for f in files:
            if f["file_name"].endswith("results.csv"):
                p = dest / f"{task_id}-{f['file_name'].replace('/', '_')}"
                _get_file(self.s, f"{self.api}/bundle/{task_id}/{f['file_id']}", p)
                out.append(p)
        return out


@dataclass
class SmapReport:
    collected: int = 0  # task finished, results collected
    submitted: str | None = None  # task just submitted
    pending: int = 0
    have_until: str | None = None
    note: str = ""


def _last_smap_day(folder: Path) -> date | None:
    from ingest.appeears import read_smap

    s = read_smap(folder).get("SM_ROOTZONE")
    return max(s.values) if s and s.values else None


def sync_smap(field: dict, folder: Path, until: date, *, client=None) -> SmapReport:
    """Collect the results of finished SMAP requests; if no request is pending, submit one for the missing range
    (the first time, [SMAP_YEARS] years). Results arrive after minutes to hours, so the numbers usually show up on the next run."""
    folder.mkdir(parents=True, exist_ok=True)
    client = client or AppeearsClient()
    state = _load_state(folder)
    rep = SmapReport()
    pending = []
    for t in state.get("pending", []):
        st = client.status(t["task_id"])
        if st == "done":
            client.results(t["task_id"], folder)
            rep.collected += 1
        elif st in ("error", "missing", "deleted", "expired"):
            rep.note = f"yêu cầu {t['task_id']} {st}, sẽ gửi lại"
        else:
            pending.append(t)
    last = _last_smap_day(folder)
    first = max(SMAP_START, date(until.year - SMAP_YEARS, 1, 1) - timedelta(days=7))
    start = last + timedelta(days=1) if last else first
    if not pending and start <= until - timedelta(days=1):
        c = field["centroid"]
        task = {"task_type": "point", "task_name": f"field-{field['field_id']}-smap-{start.isoformat()}",
                "params": {"dates": [{"startDate": start.strftime("%m-%d-%Y"), "endDate": until.strftime("%m-%d-%Y")}],
                           "layers": [{"product": "SPL4SMGP.008", "layer": x} for x in SMAP_LAYERS],
                           "coordinates": [{"id": field["field_id"], "latitude": c["lat"], "longitude": c["lon"]}]}}
        tid = client.submit(task)
        pending.append({"task_id": tid, "start": start.isoformat(), "end": until.isoformat()})
        rep.submitted = tid
    rep.pending, rep.have_until = len(pending), last.isoformat() if last else None
    _save_state(folder, {"pending": pending, "have_until": rep.have_until})
    return rep


# ---------- NASADEM ----------

def dem_tile_name(lat: float, lon: float) -> str:
    """Name of the 1° NASADEM tile containing a point, e.g. (9.72, 106.22) → n09e106 (south-west corner of the tile)."""
    la, lo = math.floor(lat), math.floor(lon)
    return f"{'n' if la >= 0 else 's'}{abs(la):02d}{'e' if lo >= 0 else 'w'}{abs(lo):03d}"


def sync_dem(field: dict, folder: Path, *, download: Callable[[str, Path], None] | None = None) -> Path | None:
    """NASADEM tile containing the field center, downloaded once into [folder] (shared by all fields). None when there is no tile (outside SRTM coverage, sea)."""
    c = field["centroid"]
    name = dem_tile_name(c["lat"], c["lon"])
    hgt = folder / f"{name}.hgt"
    if hgt.exists():
        return hgt
    folder.mkdir(parents=True, exist_ok=True)
    (download or _download_dem)(name, folder)
    return hgt if hgt.exists() else None


def _download_dem(name: str, folder: Path) -> None:
    import zipfile

    import earthaccess

    from ingest.geo import earthdata_login

    earthdata_login()
    res = earthaccess.search_data(short_name="NASADEM_HGT", version="001", granule_name=f"NASADEM_HGT_{name}")
    for z in earthaccess.download(res, str(folder), show_progress=False):
        with zipfile.ZipFile(z) as zf:
            zf.extract(f"{name}.hgt", folder)
        Path(z).unlink()


# ---------- Whole field ----------

@dataclass
class FieldData:
    """Data folders of one field for run_day.py. None: no data yet."""

    sat_dir: Path | None
    radar_dir: Path | None
    smap_dir: Path | None
    dem_path: Path | None
    report: dict


def _has(folder: Path | None, pattern: str) -> Path | None:
    return folder if folder is not None and folder.exists() and any(folder.rglob(pattern)) else None


def sync_field(field: dict, root: Path, until: date, *, history_days: int = HISTORY_DAYS, radar: bool = True) -> FieldData:
    """Update one field's data under root/<field id>/: hls/ (HLS at the top, ECOSTRESS in hls/ecostress/; run_day reads
    the whole tree), rtc-s1/, smap/; NASADEM in root/nasadem/. One failing source does not stop the others."""
    base = root / field["field_id"]
    hls_dir, radar_dir, smap_dir = base / "hls", base / "rtc-s1", base / "smap"
    report: dict = {}
    dem = None
    steps = [
        ("hls", lambda: sync_hls(field, hls_dir, until, history_days=history_days, cookie_dir=root)),
        ("ecostress", lambda: sync_ecostress(field, hls_dir / "ecostress", until, cookie_dir=root)),
        ("smap", lambda: sync_smap(field, smap_dir, until)),
        ("nasadem", lambda: sync_dem(field, root / "nasadem")),
    ]
    if radar:
        steps.insert(1, ("radar", lambda: sync_radar(field, radar_dir, until, history_days=history_days, cookie_dir=root)))
    for name, step in steps:
        try:
            report[name] = step()
        except Exception as e:  # noqa: BLE001 — one failing source (network, account) does not stop the others
            report[name] = f"lỗi: {e}"
    if isinstance(report.get("nasadem"), Path):
        dem = report["nasadem"]
    return FieldData(
        sat_dir=_has(hls_dir, "*_NDVI_*.tif"),
        radar_dir=_has(radar_dir, "*_VH.tif") if radar else None,
        smap_dir=_has(smap_dir, "*results.csv"),
        dem_path=dem,
        report=report,
    )


def describe(report: dict) -> str:
    """One summary line for the daily run log."""
    parts = []
    for k, r in report.items():
        if isinstance(r, SyncReport):
            parts.append(f"{k} mới {r.written}, lỗi {len(r.failed)}")
        elif isinstance(r, SmapReport):
            parts.append(f"smap có tới {r.have_until or 'chưa có'}, chờ {r.pending}" + (f" ({r.note})" if r.note else ""))
        elif isinstance(r, Path):
            parts.append(f"{k} {r.name}")
        else:
            parts.append(f"{k} {str(r)[:120]}")
    return "; ".join(parts)


def main(argv: list[str] | None = None):
    import argparse
    import sys

    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--field", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True, help="Thư mục gốc, mỗi thửa một thư mục con (không commit)")
    ap.add_argument("--date", type=date.fromisoformat, default=None)
    ap.add_argument("--history-days", type=int, default=HISTORY_DAYS)
    ap.add_argument("--no-radar", action="store_true")
    a = ap.parse_args(argv)
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    field = json.loads(a.field.read_text(encoding="utf-8"))
    until = a.date or datetime.now().date()
    data = sync_field(field, a.out, until, history_days=a.history_days, radar=not a.no_radar)
    for k, r in data.report.items():
        if isinstance(r, SyncReport):
            print(f"{k}: {r.seen} lượt, mới {r.new}, ghi {r.written}, mây kín {r.cloudy}, lỗi {len(r.failed)}")
            for f in r.failed[:5]:
                print("  ", f[:200])
        else:
            print(f"{k}: {describe({k: r})}")
    return data


if __name__ == "__main__":
    main()
