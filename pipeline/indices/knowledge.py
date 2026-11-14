"""Read agronomic thresholds. No thresholds are hard-coded (pipeline/README.md).

knowledge/crops/<crop>.json (filled in by Agronomy, with sources) comes first. Otherwise
pipeline/config/knowledge.sample.json is read, and every number in it is [unverified]."""

from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path

PIPELINE_DIR = Path(__file__).resolve().parents[1]
KNOWLEDGE_DIR = PIPELINE_DIR.parent / "knowledge" / "crops"
SAMPLE = PIPELINE_DIR / "config" / "knowledge.sample.json"


@dataclass(frozen=True)
class CropParams:
    crop: str
    base_temp_c: float
    kc_by_day: tuple[tuple[int, float], ...]
    heat_threshold_c: float
    stages: tuple[tuple[int, str], ...]
    from_sample: bool
    stages_gdd: tuple[tuple[float, str], ...] = ()
    # Fields the crop catalog marks with "<field>_status": "nhom" (team-set parameter, no source yet).
    team_fields: tuple[str, ...] = ()

    def kc_at(self, day_in_season: int) -> float:
        kc = self.kc_by_day[0][1]
        for start, value in self.kc_by_day:
            if day_in_season >= start:
                kc = value
        return kc

    def stage_at(self, day_in_season: int) -> str | None:
        stage = None
        for start, sid in self.stages:
            if day_in_season >= start:
                stage = sid
        return stage

    def stage_at_gdd(self, gdd: float) -> str | None:
        """Stage by accumulated heat (`stages_gdd` thresholds in the crop catalog)."""
        stage = None
        for start, sid in self.stages_gdd:
            if gdd >= start:
                stage = sid
        return stage


def load_crop(crop: str, *, knowledge_dir: Path = KNOWLEDGE_DIR, sample: Path = SAMPLE) -> CropParams:
    own = knowledge_dir / f"{crop}.json"
    if own.exists():
        raw, from_sample = json.loads(own.read_text(encoding="utf-8")), False
    else:
        crops = json.loads(sample.read_text(encoding="utf-8")).get("crops", {})
        if crop not in crops:
            raise KeyError(f"Chưa có ngưỡng cho cây '{crop}' trong {own} hay {sample}")
        raw, from_sample = crops[crop], True
    return CropParams(
        crop=crop,
        base_temp_c=float(raw["base_temp_c"]),
        kc_by_day=tuple((int(x["from_day"]), float(x["kc"])) for x in raw["kc_by_day"]),
        heat_threshold_c=float(raw["heat_threshold_c"]),
        stages=tuple((int(x["from_day"]), str(x["id"])) for x in raw.get("stages", [])),
        from_sample=from_sample,
        stages_gdd=tuple((float(x["from_gdd"]), str(x["id"])) for x in raw.get("stages_gdd", [])),
        team_fields=tuple(k.removesuffix("_status") for k, v in raw.items() if k.endswith("_status") and v == "nhom"),
    )
