"""Run the pipeline every day for every field (docs/kien-truc.md section 6: the run host is not fixed yet; this script runs on
GitHub Actions or on a team member's machine).

1. (Optional) Read the field files the app uploaded to Firestore into [--fields] (ingest/firestore_fields.py).
2. For each field: compute today's index file (Vietnam time) with run_day.py, write it to
   [--out]/fields/<field id>/<date>.json and latest.json, the exact paths Firebase Hosting serves (firebase.json).
3. (Optional) Send the FCM data_updated message for every field with a new file (export/fcm.py).

Crop and sowing date come from the farmer-reported part of the field file (farmer_reported). With --satellite each field updates
its HLS and OPERA radar images (ingest/field_sat.py, needs an Earthdata ~/.netrc) and computes the satellite indicators too,
through the same path as the demo package (--sat-dir, --radar-dir of run_day.py); fields without a sowing date take it
from satellite. Without --satellite, fields without a sowing date are skipped.

Example (run inside pipeline/):
    .venv/bin/python run_daily.py --from-firestore --key ~/secrets/firebase-pipeline.json --fields data/fields --out out --satellite --fcm"""

from __future__ import annotations

import argparse
import json
import sys
from dataclasses import dataclass
from datetime import date, datetime
from pathlib import Path
from zoneinfo import ZoneInfo

import run_day
from indices.knowledge import load_crop

VN = ZoneInfo("Asia/Ho_Chi_Minh")
CROPS = ("lua", "dau_xanh", "bap")


@dataclass(frozen=True)
class FieldRun:
    field_id: str
    ok: bool
    note: str
    path: Path | None = None


def today_vn() -> date:
    return datetime.now(VN).date()


def crop_and_sow(field: dict) -> tuple[str | None, date | None]:
    """Crop confirmed (or reported) by the farmer and the farmer-reported sowing date. None when the crop is unknown."""
    fr = field.get("farmer_reported") or {}
    crop = fr.get("crop_confirmed") or fr.get("reported_crop")
    sow = fr.get("sow_date")
    return (crop if crop in CROPS else None), (date.fromisoformat(sow) if sow else None)


def satellite_data(field: dict, day: date, sat_root: Path):
    """Update the field's satellite data (ingest/field_sat.py: HLS, radar, ECOSTRESS, SMAP, NASADEM).
    Returns (FieldData or None, note). Network errors do not stop the run: the field still gets the weather indicators."""
    from ingest import field_sat

    try:
        data = field_sat.sync_field(field, sat_root, day)
    except Exception as e:  # noqa: BLE001
        return None, f"không cập nhật được dữ liệu vệ tinh: {e}"
    return data, field_sat.describe(data.report)


def field_id_of(path: Path) -> str:
    """Field id of a field file (the field_id key, or the file name when missing)."""
    try:
        return json.loads(path.read_text(encoding="utf-8")).get("field_id") or path.stem
    except (OSError, ValueError):
        return path.stem


def run_field(path: Path, day: date, *, out: Path, source: str, cache_dir: Path, sat_root: Path | None = None) -> FieldRun:
    field = json.loads(path.read_text(encoding="utf-8"))
    fid = field.get("field_id") or path.stem
    field["field_id"] = fid
    crop, sow = crop_and_sow(field)
    if crop is None:
        return FieldRun(fid, False, "chưa biết cây đang trồng")
    sat_dir = radar_dir = smap_dir = dem_path = None
    sat_note = ""
    if sat_root is not None:
        data, sat_note = satellite_data(field, day, sat_root)
        if data is not None:
            sat_dir, radar_dir, smap_dir, dem_path = data.sat_dir, data.radar_dir, data.smap_dir, data.dem_path
    if sow is None and sat_dir is None:
        return FieldRun(fid, False, "chưa có ngày gieo, và chưa có ảnh vệ tinh để tìm ngày gieo" + (f" ({sat_note})" if sat_note else ""))
    try:
        load_crop(crop)
    except Exception as e:  # noqa: BLE001 — crop not in the knowledge base yet
        return FieldRun(fid, False, f"chưa có thông số cây {crop}: {e}")
    try:
        argv = [
            "--date", day.isoformat(), "--crop", crop,
            "--field", str(path), "--source", source, "--cache-dir", str(cache_dir), "--out", str(out),
        ]
        if sow is not None:
            argv += ["--sow-date", sow.isoformat()]
        if sat_dir is not None:
            argv += ["--sat-dir", str(sat_dir)]
        if radar_dir is not None:
            argv += ["--radar-dir", str(radar_dir)]
        if smap_dir is not None:
            argv += ["--smap-dir", str(smap_dir)]
        if dem_path is not None and sat_dir is not None:
            argv += ["--dem", str(dem_path)]
        written = run_day.main(argv)
    except Exception as e:  # noqa: BLE001 — one failing field does not stop the others
        return FieldRun(fid, False, f"lỗi khi tính: {e}")
    return FieldRun(fid, True, "đã ghi" + (f" ({sat_note})" if sat_note else ""), written)


def main(argv: list[str] | None = None) -> list[FieldRun]:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--fields", type=Path, required=True, help="Thư mục file thửa (mỗi thửa một .json)")
    ap.add_argument("--out", type=Path, default=run_day.PIPELINE_DIR / "out", help="Thư mục Firebase Hosting đẩy lên")
    ap.add_argument("--date", type=date.fromisoformat, default=None, help="Ngày tính; mặc định hôm nay theo giờ Việt Nam")
    ap.add_argument("--source", choices=["synthetic", "power"], default="power")
    ap.add_argument("--cache-dir", type=Path, default=run_day.PIPELINE_DIR / "data" / "cache")
    ap.add_argument("--from-firestore", action="store_true", help="Đọc file thửa từ Firestore vào --fields trước")
    ap.add_argument("--fcm", action="store_true", help="Gửi tin FCM data_updated cho thửa có file mới")
    ap.add_argument("--satellite", action="store_true", help="Cập nhật ảnh HLS, radar quanh từng thửa và tính chỉ số vệ tinh (cần ~/.netrc Earthdata)")
    ap.add_argument("--sat-root", type=Path, default=run_day.PIPELINE_DIR / "data" / "sat", help="Thư mục ảnh theo thửa (không commit)")
    ap.add_argument("--key", type=Path, default=None, help="Khóa tài khoản dịch vụ Firebase (bí mật, ngoài repo); cần cho --from-firestore, --fcm")
    ap.add_argument("--only-new", action="store_true", help="Chỉ tính thửa chưa có file chỉ số nào trong --out (lượt chạy mỗi giờ cho thửa mới cài)")
    ap.add_argument("--report", type=Path, default=None, help="Ghi mã các thửa vừa có file mới, mỗi dòng một mã (cho bước gửi FCM sau khi đẩy Hosting)")
    a = ap.parse_args(argv)
    if (a.from_firestore or a.fcm) and a.key is None:
        ap.error("--from-firestore và --fcm cần --key")
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    if a.from_firestore:
        from ingest import firestore_fields

        firestore_fields.main(["--key", str(a.key), "--out", str(a.fields)])
    day = a.date or today_vn()
    sat_root = a.sat_root if a.satellite else None
    paths = sorted(a.fields.glob("*.json"))
    if a.only_new:
        # New field: no latest.json in the Hosting upload folder yet. The app is showing "reading satellite images".
        paths = [p for p in paths if not (a.out / "fields" / field_id_of(p) / "latest.json").exists()]
    runs = [run_field(p, day, out=a.out, source=a.source, cache_dir=a.cache_dir, sat_root=sat_root) for p in paths]
    for r in runs:
        print(f"  {r.field_id}: {r.note}")

    if a.fcm:
        from export import fcm
        from ingest.firestore_fields import access_token

        token, project = access_token(a.key, fcm.SCOPE)
        for r in runs:
            if r.ok:
                fcm.send(project, token, r.field_id, day)
    done = sum(r.ok for r in runs)
    if a.report is not None:
        a.report.write_text("".join(f"{r.field_id}\n" for r in runs if r.ok), encoding="utf-8")
    print(f"Ngày {day}: {done}/{len(runs)} thửa có file mới")
    if runs and done == 0:
        sys.exit(1)
    return runs


if __name__ == "__main__":
    main()
