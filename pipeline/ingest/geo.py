"""Field bounding box and points, shared by the satellite image readers."""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class BBox:
    """Lat/lon bounding box (WGS84)."""

    west: float
    south: float
    east: float
    north: float

    def as_tuple(self) -> tuple[float, float, float, float]:
        return (self.west, self.south, self.east, self.north)


# Download box of the Tra Cu sample field, about 1.2 × 1.2 km around the center 9.7245, 106.2250
# (docs/huong-dan-lay-du-lieu-earthdata.md, section 1).
TRA_CU_BOX = BBox(106.2195, 9.7190, 106.2305, 9.7300)
TRA_CU_CENTER = (9.7245, 106.2250)  # (lat, lon)


def earthdata_login(tries: int = 6, wait_s: float = 10):
    """Log in to Earthdata via ~/.netrc, with retries because urs.earthdata.nasa.gov sometimes fails to connect
    (intermittent timeouts)."""
    import time

    import earthaccess

    last = None
    for i in range(tries):
        try:
            auth = earthaccess.login(strategy="netrc")
            if auth and auth.authenticated:
                return auth
        except Exception as e:  # noqa: BLE001 — requests network error, retry
            last = e
        time.sleep(wait_s * (i + 1))
    raise ConnectionError(f"Không đăng nhập được Earthdata sau {tries} lần: {last}")


GRID_CELL_M = 30.0  # 30 m grid cell, the HLS pixel size (contracts/field.example.json)


def _inside(lat: float, lon: float, poly: list[tuple[float, float]]) -> bool:
    """Point in polygon (edge-crossing count)."""
    inside = False
    n = len(poly)
    for i in range(n):
        (y1, x1), (y2, x2) = poly[i], poly[(i + 1) % n]
        if (y1 > lat) != (y2 > lat) and lon < x1 + (lat - y1) * (x2 - x1) / (y2 - y1):
            inside = not inside
    return inside


def with_grid(field: dict, cell_m: float = GRID_CELL_M) -> dict:
    """Field files uploaded by the app only carry the boundary (`boundary.corners`) and the center, no grid cells (`grid.cells`, only
    the hand-written sample field has them). Without grid cells, build [cell_m]-meter cells inside the boundary, on the same grid as
    indices/neighbors.interior_cells; a boundary too small to contain a whole cell falls back to the field center. Existing grid cells are kept as is."""
    import math

    if (field.get("grid") or {}).get("cells"):
        return field
    poly = [(c["lat"], c["lon"]) for c in (field.get("boundary") or {}).get("corners") or []]
    c = field.get("centroid") or {}
    lat0 = c.get("lat", sum(p[0] for p in poly) / len(poly) if poly else 0.0)
    cells: list[dict] = []
    if len(poly) >= 3:
        step_lat = cell_m / 111_320.0
        step_lon = cell_m / (111_320.0 * math.cos(math.radians(lat0)))
        lats, lons = [p[0] for p in poly], [p[1] for p in poly]
        for i in range(math.floor(min(lats) / step_lat), math.ceil(max(lats) / step_lat) + 1):
            for j in range(math.floor(min(lons) / step_lon), math.ceil(max(lons) / step_lon) + 1):
                la, lo = i * step_lat, j * step_lon
                if _inside(la, lo, poly):
                    cells.append({"lat": round(la, 6), "lon": round(lo, 6)})
    if not cells and c:
        cells = [{"lat": c["lat"], "lon": c["lon"]}]
    return {**field, "grid": {"cell_size_m": cell_m, "cells": cells, "_note": "dựng từ ranh thửa (ingest/geo.with_grid)"}}
