"""Relative elevation of the field versus surrounding fields, from NASADEM (reprocessed SRTM; SRTM entry in the
challenge Resources tab).

NASADEM_HGT v001 (NASA LP DAAC, doi:10.5067/MEASURES/NASADEM/NASADEM_HGT.001): 1 arc-second cells (about 30 m), the DEM layer
is elevation in meters, integer. Measured once in 2000 with meter-level vertical error, and the Mekong Delta has subsided since, so
only the **difference** between the field and nearby fields is used, never absolute elevation, and no meters are shown to farmers.
Not used by the field computation since 14/11/2026: integer meters with meter-level error, while high and low fields in the
Mekong Delta differ by only 15–30 cm. Crop-group detection uses the field's flood history (`flood_frequency`) instead.
Kept for reference and for ingest/field_sat.sync_dem."""

from __future__ import annotations

from pathlib import Path
from statistics import median

SOURCE = "NASA NASADEM"


def relative_elevation(dem_path: Path, field_points: list[tuple[float, float]], *, radius_m: float = 500) -> float | None:
    """Mean elevation of the field cells minus the median elevation of cells within [radius_m] around the field (field excluded), meters.
    [field_points]: (lat, lon) of the field cells. None when data is missing."""
    import numpy as np
    import rasterio
    from rasterio.warp import transform

    with rasterio.open(dem_path) as src:
        arr = src.read(1).astype("float64")
        valid = np.isfinite(arr)
        if src.nodata is not None:
            valid &= arr != src.nodata
        if src.crs.is_geographic:
            # Cells are in degrees: convert the radius to a number of cells along latitude (1 degree ≈ 111 km).
            px = abs(src.transform.e) * 111_320.0
        else:
            px = abs(src.transform.a)
        xs, ys = transform("EPSG:4326", src.crs, [p[1] for p in field_points], [p[0] for p in field_points])
        cells = {src.index(x, y) for x, y in zip(xs, ys)}
    h, w = arr.shape
    own = [arr[rc] for rc in cells if 0 <= rc[0] < h and 0 <= rc[1] < w and valid[rc]]
    if not own:
        return None
    rad = max(1, int(radius_m / px))
    r0 = round(sum(rc[0] for rc in cells) / len(cells))
    c0 = round(sum(rc[1] for rc in cells) / len(cells))
    ring = [
        arr[r, c]
        for r in range(max(0, r0 - rad), min(h, r0 + rad + 1))
        for c in range(max(0, c0 - rad), min(w, c0 + rad + 1))
        if (r, c) not in cells and (r - r0) ** 2 + (c - c0) ** 2 <= rad * rad and valid[r, c]
    ]
    if len(ring) < 10:
        return None
    return round(sum(own) / len(own) - median(ring), 1)
