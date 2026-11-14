"""Package the indices into the daily file per contracts/daily-indices.schema.json, and write it to the
Firebase Hosting paths (contracts/README.md): fields/<field_id>/<date>.json and latest.json."""

from __future__ import annotations

import json
from datetime import date
from pathlib import Path

from core.series import Indicator

SCHEMA_VERSION = "0.1.2"


def build_daily(
    *,
    field_id: str,
    day: date,
    indicators: dict[str, Indicator],
    data_as_of: dict[str, date],
    season: dict | None = None,
    weekly: list[dict] | None = None,
    note: str | None = None,
    season_events: list[dict] | None = None,
    disease_risk: list[dict] | None = None,
    forecast: dict | None = None,
    season_history: list[dict] | None = None,
) -> dict:
    doc: dict = {
        "schema_version": SCHEMA_VERSION,
        "field_id": field_id,
        "date": day.isoformat(),
    }
    if note:
        doc["_note"] = note
    doc["data_as_of"] = {k: v.isoformat() for k, v in data_as_of.items()}
    if season:
        doc["season"] = season
    doc["indices"] = {k: ind.to_json() for k, ind in indicators.items()}
    if disease_risk is not None:
        doc["disease_risk"] = disease_risk
    if season_events is not None:
        doc["season_events"] = season_events
    if weekly:
        doc["weekly_series"] = weekly
    if season_history:
        doc["season_history"] = season_history
    if forecast:
        doc["forecast"] = forecast
    return doc


def write_daily(doc: dict, out_dir: Path, *, latest: bool = True) -> Path:
    """Write the file for the day and update latest.json. Returns the path of the day file.

    The demo package sets [latest] = False: latest.json would be the last day's file, i.e. future data
    for every earlier day (hard rule 5)."""
    folder = out_dir / "fields" / doc["field_id"]
    folder.mkdir(parents=True, exist_ok=True)
    text = json.dumps(doc, ensure_ascii=False, indent=2) + "\n"
    dated = folder / f"{doc['date']}.json"
    # newline="\n": write LF on Windows too, so a rebuild there does not rewrite every line of the committed package.
    dated.write_text(text, encoding="utf-8", newline="\n")
    if latest:
        (folder / "latest.json").write_text(text, encoding="utf-8", newline="\n")
    return dated
