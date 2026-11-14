"""Per-field satellite images (ingest/field_sat.py) with fake local files instead of the NASA archives (no network needed)."""

import json
from datetime import date
from pathlib import Path

import numpy as np
import pytest

rasterio = pytest.importorskip("rasterio")
from rasterio.transform import from_origin  # noqa: E402
from rasterio.warp import transform  # noqa: E402

import run_daily  # noqa: E402
from ingest import appeears, field_sat, opera_rtc  # noqa: E402
from ingest.field_sat import Granule  # noqa: E402

FIELD = json.loads((Path(__file__).resolve().parents[2] / "contracts" / "field.example.json").read_text(encoding="utf-8"))
POINTS = [(c["lat"], c["lon"]) for c in FIELD["grid"]["cells"]]
CRS = "EPSG:32648"


def remote_tif(path: Path, value, *, dtype="int16", nodata=None, scale=None, size=100):
    """Fake 'whole tile' image: 30 m grid, 100 × 100 pixels, centered on the field center (covers the field box padded by 600 m)."""
    c = FIELD["centroid"]
    xs, ys = transform("EPSG:4326", CRS, [c["lon"]], [c["lat"]])
    tr = from_origin(round(xs[0] / 30) * 30 - size / 2 * 30, round(ys[0] / 30) * 30 + size / 2 * 30, 30, 30)
    path.parent.mkdir(parents=True, exist_ok=True)
    arr = np.full((size, size), value, dtype=dtype)
    with rasterio.open(path, "w", driver="GTiff", height=size, width=size, count=1, dtype=dtype, crs=CRS, transform=tr, nodata=nodata) as dst:
        dst.write(arr, 1)
        if scale:
            dst.scales = (scale,)
    return str(path)


def hls_granule(root: Path, ur: str, *, ndvi=7000, fmask=0) -> Granule:
    """One fake HLS VI granule: 4 index layers and Fmask, named as in the LP DAAC archive."""
    links = [remote_tif(root / ur / f"{ur}.{x}.tif", ndvi if x == "NDVI" else 2000, nodata=-19999, scale=0.0001) for x in field_sat.VI_LAYERS]
    links.append(remote_tif(root / ur / f"{ur.replace('HLS-VI', 'HLS')}.Fmask.tif", fmask, dtype="uint8", nodata=255))
    return Granule(ur, tuple(links))


def test_khung_thua_noi_600_m_va_bao_het_o_luoi():
    box = field_sat.field_box(FIELD)
    for lat, lon in POINTS:
        assert box.south < lat < box.north and box.west < lon < box.east
    assert (box.north - box.south) * 111_320 == pytest.approx(600 * 2 + 60, abs=5)
    only_center = field_sat.field_box({"centroid": FIELD["centroid"]}, margin_m=500)
    assert (only_center.north - only_center.south) * 111_320 == pytest.approx(1000, abs=2)


def test_ten_file_kieu_appeears_doc_lai_duoc():
    day, time = field_sat.hls_time("HLS-VI.S30.T48PXR.2026309T031919.v2.0")
    assert (day, time) == (date(2026, 11, 5), "031919")
    assert field_sat.hls_tile("HLS-VI.S30.T48PXR.2026309T031919.v2.0") == "T48PXR"
    info = appeears.parse_name(Path(field_sat.appeears_name("HLSS30_VI.020", "NDVI", day, time)))
    assert (info.product, info.layer, info.day, info.time) == ("HLSS30_VI.020", "NDVI", day, "031919")
    assert field_sat.burst_of("OPERA_L2_RTC-S1_T018-037534-IW1_20191203T224557Z_20250912T084511Z_S1A_30_v1.0") == "T018-037534-IW1"


def test_dong_bo_hls_ghi_anh_bo_may_giu_mot_o_luoi(tmp_path):
    g = [
        hls_granule(tmp_path / "kho", "HLS-VI.S30.T48PXR.2026300T031919.v2.0", ndvi=7000),
        hls_granule(tmp_path / "kho", "HLS-VI.L30.T48PXR.2026302T031418.v2.0", ndvi=6000),
        hls_granule(tmp_path / "kho", "HLS-VI.S30.T48PXR.2026305T031919.v2.0", fmask=0b0010),  # fully clouded
        hls_granule(tmp_path / "kho", "HLS-VI.S30.T48PYR.2026300T031919.v2.0"),  # another tile, fewer granules
        hls_granule(tmp_path / "kho", "HLS-VI.S30.T48PXR.2026320T031919.v2.0"),  # after the computation date
    ]
    asked = []

    def search(box, start, end):
        asked.append((start, end))
        return g

    out = tmp_path / "thua" / "hls"
    rep = field_sat.sync_hls(FIELD, out, date(2026, 11, 13), history_days=60, search=search, workers=2)
    assert (rep.seen, rep.new, rep.written, rep.cloudy, rep.failed) == (4, 3, 2, 1, [])
    ndvi = appeears.merge(*(appeears.read_layer(out, appeears.LAYERS[f"hls_{x}_ndvi"], points=POINTS) for x in ("s30", "l30")))
    assert ndvi.values == {date(2026, 10, 27): 0.7, date(2026, 10, 29): 0.6}
    assert appeears.read_stack(out, appeears.LAYERS["hls_s30_ndvi"]).skipped == 0
    assert not list(out.glob("*doy2026305*"))  # fully clouded granules leave no file

    state = json.loads((out / "state.json").read_text(encoding="utf-8"))
    assert state["tile"] == "T48PXR" and len(state["done"]) == 3
    assert (state["since"], state["until"]) == ("2026-09-14", "2026-11-13")

    # Next run: only goes back 20 days and does not reread granules already seen.
    rep2 = field_sat.sync_hls(FIELD, out, date(2026, 11, 14), history_days=60, search=search, workers=2)
    assert rep2.new == 0 and asked[-1] == (date(2026, 10, 24), date(2026, 11, 14))
    # When more history is needed than last time, go back the full range.
    field_sat.sync_hls(FIELD, out, date(2026, 11, 14), history_days=365, search=search, workers=2)
    assert asked[-1][0] == date(2025, 11, 14)


def test_luot_loi_mang_khong_ghi_la_da_xem(tmp_path):
    bad = Granule("HLS-VI.S30.T48PXR.2026300T031919.v2.0", tuple(f"{tmp_path}/khong-co.{x}.tif" for x in (*field_sat.VI_LAYERS, "Fmask")))
    out = tmp_path / "hls"
    rep = field_sat.sync_hls(FIELD, out, date(2026, 11, 13), history_days=30, search=lambda *a: [bad], workers=1)
    assert len(rep.failed) == 1
    assert json.loads((out / "state.json").read_text(encoding="utf-8"))["done"] == []


def test_dong_bo_radar_chon_dai_quet_nhieu_luot(tmp_path):
    def granule(burst, stamp, vh):
        ur = f"OPERA_L2_RTC-S1_{burst}_{stamp}Z_20250912T084511Z_S1A_30_v1.0"
        links = (
            remote_tif(tmp_path / "kho" / f"{ur}_VH.tif", vh, dtype="float32"),
            remote_tif(tmp_path / "kho" / f"{ur}_VV.tif", 0.1, dtype="float32"),
            remote_tif(tmp_path / "kho" / f"{ur}_mask.tif", 0, dtype="uint8"),
        )
        return Granule(ur, links)

    g = [
        granule("T018-037534-IW1", "20261101T224557", 0.01),
        granule("T018-037534-IW1", "20261107T224557", 0.1),
        granule("T026-053750-IW3", "20261104T111100", 0.5),
    ]
    out = tmp_path / "rtc"
    rep = field_sat.sync_radar(FIELD, out, date(2026, 11, 13), history_days=30, search=lambda *a: g, workers=2)
    assert (rep.new, rep.written) == (2, 2)
    vh = opera_rtc._read_vh_series(out, points=POINTS)
    assert vh.values == {date(2026, 11, 1): -20.0, date(2026, 11, 7): -10.0}
    assert json.loads((out / "state.json").read_text(encoding="utf-8"))["burst"] == "T018-037534-IW1"


def _field_file(tmp: Path, *, sow=None) -> Path:
    f = json.loads(json.dumps(FIELD))
    f["field_id"] = "uid-a"
    f["farmer_reported"].update({"crop_confirmed": "lua", "sow_date": sow})
    p = tmp / "fields" / "uid-a.json"
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(f), encoding="utf-8")
    return p


def test_chay_hang_ngay_truyen_thu_muc_anh_va_tim_ngay_gieo_tu_ve_tinh(tmp_path, monkeypatch):
    path = _field_file(tmp_path)
    hls, radar = tmp_path / "sat" / "uid-a" / "hls", tmp_path / "sat" / "uid-a" / "rtc-s1"
    for p in (hls / "HLSS30_VI.020_NDVI_doy2026300031919_aid0001.tif", radar / "x_VH.tif"):
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(b"")
    smap = tmp_path / "sat" / "uid-a" / "smap"
    monkeypatch.setattr(field_sat, "sync_field", lambda field, root, day: field_sat.FieldData(hls, radar, smap, None, {"hls": field_sat.SyncReport(written=1)}))
    seen = []
    monkeypatch.setattr(run_daily.run_day, "main", lambda argv: seen.append(argv) or tmp_path / "out.json")
    r = run_daily.run_field(path, date(2026, 11, 13), out=tmp_path / "out", source="synthetic", cache_dir=tmp_path, sat_root=tmp_path / "sat")
    assert r.ok
    argv = seen[0]
    assert "--sow-date" not in argv  # sowing dates taken from satellite
    assert argv[argv.index("--sat-dir") + 1] == str(hls) and argv[argv.index("--radar-dir") + 1] == str(radar)
    assert argv[argv.index("--smap-dir") + 1] == str(smap)


def test_chay_hang_ngay_chua_co_anh_va_chua_co_ngay_gieo_thi_bo_qua(tmp_path, monkeypatch):
    path = _field_file(tmp_path)
    monkeypatch.setattr(field_sat, "sync_field", lambda field, root, day: field_sat.FieldData(None, None, None, None, {}))
    r = run_daily.run_field(path, date(2026, 11, 13), out=tmp_path / "out", source="synthetic", cache_dir=tmp_path, sat_root=tmp_path / "sat")
    assert not r.ok and "ngày gieo" in r.note


def test_loi_mang_khi_cap_nhat_anh_van_tinh_chi_so_thoi_tiet(tmp_path, monkeypatch):
    path = _field_file(tmp_path, sow="2026-08-27")

    def boom(*a):
        raise ConnectionError("mất mạng")

    monkeypatch.setattr(field_sat, "sync_field", boom)
    seen = []
    monkeypatch.setattr(run_daily.run_day, "main", lambda argv: seen.append(argv) or tmp_path / "out.json")
    r = run_daily.run_field(path, date(2026, 11, 13), out=tmp_path / "out", source="synthetic", cache_dir=tmp_path, sat_root=tmp_path / "sat")
    assert r.ok and "mất mạng" in r.note and "--sat-dir" not in seen[0]


def test_bi_ngat_giua_chung_thi_khong_doc_lai_luot_da_co_file(tmp_path):
    g = hls_granule(tmp_path / "kho", "HLS-VI.S30.T48PXR.2026300T031919.v2.0")
    out = tmp_path / "hls"
    field_sat.sync_hls(FIELD, out, date(2026, 11, 13), history_days=30, search=lambda *a: [g], workers=1)
    (out / "state.json").unlink()  # as if interrupted before writing the state
    gone = Granule(g.ur, tuple(str(tmp_path / "khong-co" / Path(u).name) for u in g.links))  # network down
    rep = field_sat.sync_hls(FIELD, out, date(2026, 11, 13), history_days=30, search=lambda *a: [gone], workers=1)
    assert (rep.written, rep.failed) == (1, [])
    assert json.loads((out / "state.json").read_text(encoding="utf-8"))["done"] == [g.ur]


def test_duong_dan_radar_cu_doi_sang_kho_cumulus():
    n = "OPERA_L2_RTC-S1_T018-037534-IW1_20240204T224617Z_20240205T065935Z_S1A_30_v1.0"
    assert field_sat.cumulus_url(f"https://datapool.asf.alaska.edu/RTC/OPERA-S1/{n}_mask.tif") == (
        f"https://cumulus.asf.earthdatacloud.nasa.gov/OPERA/OPERA_L2_RTC-S1/{n}/{n}_mask.tif")
    new = f"https://cumulus.asf.earthdatacloud.nasa.gov/OPERA/OPERA_L2_RTC-S1/{n}/{n}_VH.tif"
    assert field_sat.cumulus_url(new) == new
    h5 = f"https://datapool.asf.alaska.edu/RTC/OPERA-S1/{n}.h5"
    assert field_sat.cumulus_url(h5) == h5


def test_moc_thoi_gian_du_cho_chi_so():
    # Cash-crop seasons count over 5 years, fallow days over 3 full years (indices/soil_log.py): the first run must go back more than 5 years.
    assert field_sat.HISTORY_DAYS > 5 * 365
    assert field_sat.ECOSTRESS_START == date(2018, 7, 9) and field_sat.SMAP_YEARS == 10


def test_dong_bo_ecostress_bo_luot_may_doc_duoc_bang_bo_doc_cu(tmp_path):
    def granule(ur, esi, cloud):
        return Granule(ur, (
            remote_tif(tmp_path / "kho" / f"{ur}_ESI.tif", esi, dtype="float32"),
            remote_tif(tmp_path / "kho" / f"{ur}_cloud.tif", cloud, dtype="uint8"),
            remote_tif(tmp_path / "kho" / f"{ur}_PET.tif", 1.0, dtype="float32"),
        ))

    g = [
        granule("ECOv002_L4T_ESI_46806_003_48PXR_20261006T233723_0713_02", 0.4, 0),
        granule("ECOv002_L4T_ESI_46900_001_48PXR_20261012T051000_0713_02", 0.9, 1),  # fully clouded
    ]
    assert field_sat.eco_time(g[0].ur) == ("48PXR", date(2026, 10, 6), "233723")
    out = tmp_path / "hls" / "ecostress"
    rep = field_sat.sync_ecostress(FIELD, out, date(2026, 11, 13), search=lambda *a: g, workers=1)
    assert (rep.written, rep.cloudy, rep.failed) == (1, 1, [])
    esi = appeears.read_layer(tmp_path / "hls", appeears.LAYERS["ecostress_esi"], points=POINTS)
    assert esi.values == {date(2026, 10, 6): 0.4}


class FakeAppeears:
    def __init__(self, csv_rows):
        self.csv_rows, self.tasks, self.state = csv_rows, [], {}

    def submit(self, task):
        self.tasks.append(task)
        tid = f"t{len(self.tasks)}"
        self.state[tid] = "pending"
        return tid

    def status(self, tid):
        return self.state[tid]

    def results(self, tid, dest):
        p = dest / f"{tid}-SPL4SMGP-008-results.csv"
        lines = ["ID,Date,SPL4SMGP_008_Geophysical_Data_sm_rootzone,SPL4SMGP_008_Geophysical_Data_sm_rootzone_pctl,SPL4SMGP_008_Geophysical_Data_sm_surface"]
        lines += [f"uid-a,{d}T01:30:00,{v},50,{v}" for d, v in self.csv_rows[tid]]
        p.write_text("\n".join(lines) + "\n", encoding="utf-8")
        return [p]


def test_smap_gui_yeu_cau_10_nam_lay_ket_qua_roi_chi_gui_phan_moi(tmp_path):
    f = json.loads(json.dumps(FIELD))
    f["field_id"] = "uid-a"
    api = FakeAppeears({"t1": [("2026-11-09", 0.30), ("2026-11-10", 0.32)], "t2": [("2026-11-11", 0.34)]})
    out = tmp_path / "smap"
    r1 = field_sat.sync_smap(f, out, date(2026, 11, 13), client=api)
    dates = api.tasks[0]["params"]["dates"][0]
    assert r1.submitted == "t1" and dates == {"startDate": "12-25-2015", "endDate": "11-13-2026"}
    assert api.tasks[0]["params"]["coordinates"][0]["latitude"] == FIELD["centroid"]["lat"]

    # Next day the request is still pending: submit nothing more.
    assert field_sat.sync_smap(f, out, date(2026, 11, 14), client=api).submitted is None and len(api.tasks) == 1
    # Done: collect the results, then request again from the day after the last day with data.
    api.state["t1"] = "done"
    r3 = field_sat.sync_smap(f, out, date(2026, 11, 15), client=api)
    assert r3.collected == 1 and r3.have_until == "2026-11-10"
    assert api.tasks[1]["params"]["dates"][0]["startDate"] == "11-11-2026"
    api.state["t2"] = "done"
    field_sat.sync_smap(f, out, date(2026, 11, 16), client=api)
    sm = appeears.read_smap(out)["SM_ROOTZONE"]
    assert sm.values == {date(2026, 11, 9): 0.30, date(2026, 11, 10): 0.32, date(2026, 11, 11): 0.34}


def test_smap_yeu_cau_loi_thi_gui_lai(tmp_path):
    api = FakeAppeears({})
    out = tmp_path / "smap"
    field_sat.sync_smap(FIELD, out, date(2026, 11, 13), client=api)
    api.state["t1"] = "error"
    r = field_sat.sync_smap(FIELD, out, date(2026, 11, 14), client=api)
    assert r.submitted == "t2" and "error" in r.note


def test_nasadem_ten_o_va_chi_tai_mot_lan(tmp_path):
    assert field_sat.dem_tile_name(9.7245, 106.225) == "n09e106"
    assert field_sat.dem_tile_name(-0.5, -60.2) == "s01w061"
    calls = []

    def download(name, folder):
        calls.append(name)
        (folder / f"{name}.hgt").write_bytes(b"\0")

    p = field_sat.sync_dem(FIELD, tmp_path / "nasadem", download=download)
    assert p.name == "n09e106.hgt" and field_sat.sync_dem(FIELD, tmp_path / "nasadem", download=download) == p
    assert calls == ["n09e106"]


def test_mot_nguon_loi_cac_nguon_khac_van_chay(tmp_path, monkeypatch):
    def boom(*a, **k):
        raise ConnectionError("AppEEARS không trả lời")

    monkeypatch.setattr(field_sat, "sync_hls", lambda f, folder, until, **k: field_sat.SyncReport(written=2))
    monkeypatch.setattr(field_sat, "sync_radar", lambda f, folder, until, **k: field_sat.SyncReport())
    monkeypatch.setattr(field_sat, "sync_ecostress", lambda f, folder, until, **k: field_sat.SyncReport())
    monkeypatch.setattr(field_sat, "sync_smap", boom)
    monkeypatch.setattr(field_sat, "sync_dem", lambda f, folder: folder / "n09e106.hgt")
    data = field_sat.sync_field(FIELD, tmp_path, date(2026, 11, 13))
    assert str(data.report["smap"]).startswith("lỗi") and data.report["hls"].written == 2
    assert data.dem_path.name == "n09e106.hgt" and data.sat_dir is None  # no real NDVI file yet
    assert "smap lỗi" in field_sat.describe(data.report)


def test_run_co_anh_ve_tinh_thi_co_nhom_cay_va_so_ruong_xung_quanh(tmp_path):
    """The shared engine (run_day.run) reads an AppEEARS-style image folder: has `crop_group`, `peer_*`, all 3 fields."""
    from datetime import timedelta

    import run_day
    from ingest import synthetic

    sat = tmp_path / "hls"
    t0 = date(2026, 6, 1)
    for i in range(0, 170, 5):
        d = t0 + timedelta(days=i)
        ndvi = 0.2 if i < 30 or i >= 130 else min(0.8, 0.2 + (i - 30) * 0.015)
        lswi = 0.5 if 15 <= i <= 35 else -0.2
        name = lambda prod, layer: sat / field_sat.appeears_name(prod, layer, d, "031919")  # noqa: E731
        remote_tif(name("HLSS30_VI.020", "NDVI"), int(ndvi * 10000), nodata=-19999, scale=0.0001)
        remote_tif(name("HLSS30_VI.020", "NDMI"), int(lswi * 10000), nodata=-19999, scale=0.0001)
        remote_tif(name("HLSS30.020", "Fmask"), 0, dtype="uint8", nodata=255)
    appeears.clear_cache()
    day = t0 + timedelta(days=100)
    f = json.loads(json.dumps(FIELD))
    doc = run_day.run(field=f, day=day, crop="lua", sow=t0 + timedelta(days=30), season_length=95,
                      table=synthetic.weather(date(2016, 1, 1), day), synthetic_data=True, sat_dir=sat)
    idx = doc["indices"]
    assert idx["crop_group"]["value"] == "lua"
    for k in ("crop_group", "peer_same_crop_pct", "peer_ndvi_gap"):
        assert {"value", "unit", "confidence"} <= set(idx[k]) and idx[k]["confidence"]["reason"]
    assert idx["peer_same_crop_pct"]["value"] == 100  # the whole fake area is one rice season
    assert idx["peer_ndvi_gap"]["value"] == 0.0
    # Season strip for the Soil Ledger: the current season is excluded; a separate key, not inside `indices`.
    assert "_season_history" not in idx and isinstance(doc.get("season_history", []), list)
