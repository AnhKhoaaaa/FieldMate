"""Read thresholds for satellite indices, the soil ledger and small fields. No thresholds are hard-coded.

knowledge/rules.json (filled in by Agronomy, with sources) comes first; otherwise pipeline/config/rules.sample.json [unverified] is read."""

from __future__ import annotations

import json
from functools import lru_cache
from pathlib import Path

PIPELINE_DIR = Path(__file__).resolve().parents[1]
OWN = PIPELINE_DIR.parent / "knowledge" / "rules.json"
SAMPLE = PIPELINE_DIR / "config" / "rules.sample.json"


@lru_cache(maxsize=4)
def load_rules(path: Path | None = None) -> dict:
    src = path or (OWN if OWN.exists() else SAMPLE)
    d = json.loads(src.read_text(encoding="utf-8"))
    d["_from_sample"] = src == SAMPLE
    return d
