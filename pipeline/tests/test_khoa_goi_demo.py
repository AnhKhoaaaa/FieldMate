"""Lock on the pipeline output: rebuilding the real Tra Cu 2019–2020 demo package must give exactly the committed package.

The package committed in pipeline/demo/goi/tra-cu-2019-2020/ is what the app and the web fallback use. A pipeline change
(or a merged branch) that changes any number, text or key makes this test fail, naming the file
and the first changed key. For an intended change, rebuild the package with the command at the top of demo/build_year.py and commit
the new package together with the change.

The build command is taken from the sample command at the top of demo/build_year.py, so that sample always produces the committed package.
Needs the raw NASA data (not committed) the command refers to, in pipeline/data/raw/tra-cu/, and the POWER cache in pipeline/data/cache/.
Set FIELDMATE_DATA_DIR to point at another data/ folder (e.g. when running in a worktree). Skipped when the data is missing."""

from __future__ import annotations

import json
import os
import shlex
from pathlib import Path

import pytest

PIPELINE = Path(__file__).resolve().parents[1]
PACK = PIPELINE / "demo" / "goi" / "tra-cu-2019-2020"
DATA = Path(os.environ.get("FIELDMATE_DATA_DIR", PIPELINE / "data"))
RAW = DATA / "raw" / "tra-cu"


def documented_command() -> list[str]:
    """Arguments of the sample command "Real build for the Tra Cu field" at the top of demo/build_year.py, with data/ paths pointing to [DATA]."""
    from demo import build_year

    doc = build_year.__doc__ or ""
    block = doc.split("Real build for the Tra Cu field", 1)[1]
    lines = []
    for line in block.splitlines()[1:]:
        if not line.startswith("    "):
            if lines:
                break
            continue
        lines.append(line.strip().removesuffix("\\").strip())
    args = shlex.split(" ".join(lines))
    args = args[args.index("demo.build_year") + 1:]
    return [str(DATA / a.removeprefix("data/")) if a.startswith("data/") else a for a in args]


def test_lenh_mau_co_du_nguon_cua_goi_da_commit():
    """The committed package records the data date of each source: the sample command must provide all of those sources."""
    args = documented_command()
    as_of = json.loads((PACK / "fields" / "thua-mau" / "2020-03-01.json").read_text(encoding="utf-8"))["data_as_of"]
    need = {"nasa_hls": "--sat-dir", "nasa_opera_rtc": "--radar-dir", "nasa_smap": "--smap-dir"}
    for source, flag in need.items():
        if source in as_of:
            assert flag in args, f"gói có {source} nhưng lệnh mẫu thiếu {flag}"
    assert "nasa_imerg" not in as_of and "--imerg-cache" not in args, "mưa chỉ lấy từ POWER"
    assert args[args.index("--source") + 1] == "power"


def _need_raw():
    pytest.importorskip("rasterio", reason="cần rasterio để đọc ảnh AppEEARS")
    args = documented_command()
    needed = [Path(a) for a in args if a.startswith(str(DATA))] + [DATA / "cache"]
    missing = [str(p) for p in needed if not p.exists()]
    if missing:
        pytest.skip("không có dữ liệu NASA thô: " + ", ".join(missing))


def _first_diff(a, b, path="") -> str | None:
    """Path of the first key that differs between two JSON documents, for a readable failure message."""
    if type(a) is not type(b):
        return f"{path or '/'}: {a!r} ≠ {b!r}"
    if isinstance(a, dict):
        for k in sorted(set(a) | set(b)):
            if k not in a or k not in b:
                return f"{path}/{k}: chỉ có ở {'bản dựng lại' if k in a else 'gói đã commit'}"
            d = _first_diff(a[k], b[k], f"{path}/{k}")
            if d:
                return d
        return None
    if isinstance(a, list):
        if len(a) != len(b):
            return f"{path}: dài {len(a)} ≠ {len(b)}"
        for i, (x, y) in enumerate(zip(a, b)):
            d = _first_diff(x, y, f"{path}[{i}]")
            if d:
                return d
        return None
    return None if a == b else f"{path}: {a!r} ≠ {b!r}"


def _load_all(root: Path) -> dict[str, object]:
    return {p.relative_to(root).as_posix(): json.loads(p.read_text(encoding="utf-8")) for p in sorted(root.rglob("*.json"))}


def test_dung_lai_goi_demo_that_ra_dung_goi_da_commit(tmp_path):
    _need_raw()
    from demo import build_year

    build_year.main(documented_command() + ["--cache-dir", str(DATA / "cache"), "--out", str(tmp_path)])

    rebuilt, committed = _load_all(tmp_path), _load_all(PACK)
    assert sorted(rebuilt) == sorted(committed), "danh sách file trong gói khác nhau"
    for name in committed:
        diff = _first_diff(rebuilt[name], committed[name])
        assert diff is None, f"{name} đổi so với gói đã commit: {diff}"
