"""Checks on the rule hash table pipeline/config/action_hash_table.json.

No code reads the table yet (suggest_actions comes later), so these tests keep the table self-consistent:
farmer-facing text contains no banned jargon, every rule has an index entry, there are no orphan ids,
and all 22 rice tasks and the 9 diseases in knowledge/benh.json have rules."""

import json
import re
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
TABLE = json.loads((ROOT / "pipeline" / "config" / "action_hash_table.json").read_text(encoding="utf-8"))
BENH = json.loads((ROOT / "knowledge" / "benh.json").read_text(encoding="utf-8"))
CATALOG_PATH = ROOT / "app" / "assets" / "knowledge" / "catalog.json"
CATALOG = json.loads(CATALOG_PATH.read_text(encoding="utf-8")) if CATALOG_PATH.exists() else None

RULES = TABLE["rules_table"]
BUCKETS = TABLE["hash_buckets"]
LEVELS = list(TABLE["level_rank"])

VIEC_LUA = ["1.1", "1.2", "1.3", "1.4", "2.1", "2.2", "2.3", "2.4", "3.1", "3.2", "3.3",
            "4.1", "4.2", "4.3", "5.1", "5.2", "6.1", "6.2", "6.3", "7.1", "7.2", "7.3"]


def norm_index(ix):
    if "." in ix:
        head = ix.split(".", 1)[0]
        return "disease_risk" if head == "disease_risk" else head + ".*"
    return ix


def walk_clauses(node):
    """Every leaf clause (with 'index') in a condition block."""
    if isinstance(node, dict):
        if "index" in node:
            yield node
        for key in ("clauses", "branches"):
            for child in node.get(key) or []:
                yield from walk_clauses(child)
    elif isinstance(node, list):
        for child in node:
            yield from walk_clauses(child)


def rule_clauses(rule):
    for key in ("when", "escalate_when", "block_when", "skip_when"):
        yield from walk_clauses(rule.get(key))
    for option in rule.get("options", []):
        yield from walk_clauses(option.get("show_when"))


def farmer_texts():
    """(location, text) for every farmer-facing field."""
    for rid, rule in RULES.items():
        for key in ("farmer_title", "farmer_reason", "farmer_action", "field_check"):
            yield f"{rid}.{key}", rule[key]
        for option in rule["options"]:
            yield f"{rid}.options.{option['id']}", option["label"]
    for sig, entry in BUCKETS["by_state_signature"].items():
        yield f"signature {sig}", entry["summary"]
    for rid, entry in TABLE["conflict_matrix"].items():
        yield f"conflict {rid}.constraint", entry["constraint_on_overridden"]
        yield f"conflict {rid}.explanation", entry["explanation_farmer"]


def test_phien_ban():
    assert TABLE["schema_version"] == "1.0.3"


def test_khong_lot_thuat_ngu_cam():
    pats = [(t, re.compile(rf"(?<![A-Za-z0-9]){re.escape(t)}(?![A-Za-z0-9₀])")) for t in TABLE["banned_terms"]]
    loi = [(where, t) for where, text in farmer_texts() for t, p in pats if p.search(text)]
    assert loi == []


def test_khong_ke_lieu_thuoc():
    """Farmer-facing text never prescribes pesticide doses (ml, cc, g per tank/liter/ha)."""
    lieu = re.compile(r"\d+\s*(ml|cc|g|gam)\s*/\s*(bình|lít|ha|công)", re.IGNORECASE)
    assert [where for where, text in farmer_texts() if lieu.search(text)] == []


def test_khoa_luat_khop_rule_id():
    for rid, rule in RULES.items():
        assert rule["rule_id"] == rid
        assert rule["base_level"] in LEVELS
        # At most one "Not this time" button; the gate rule (R-CL-01) has none.
        assert sum(1 for o in rule["options"] if o.get("skip")) <= 1, rid


def test_moi_luat_lua_co_trong_by_crop_stage():
    cs = BUCKETS["by_crop_stage"]
    for rid, rule in RULES.items():
        if rule["crop"] == "lua":
            for stage in rule["stages"]:
                key = "lua|*" if stage == "*" else f"lua|{stage}"
                assert rid in cs.get(key, []), (rid, key)
        else:
            assert any(rid in ids for ids in cs.values()), rid


def test_by_indicator_du_chi_so():
    bi = BUCKETS["by_indicator"]
    for rid, rule in RULES.items():
        for clause in rule_clauses(rule):
            key = norm_index(clause["index"])
            assert rid in bi.get(key, []), (rid, clause["index"])


def test_khong_ma_mo_coi():
    ids = set(RULES)
    for name in ("by_crop_stage", "by_indicator"):
        for key, lst in BUCKETS[name].items():
            assert set(lst) <= ids, (name, key, set(lst) - ids)
    for sig, entry in BUCKETS["by_state_signature"].items():
        assert set(entry["rule_ids"]) | set(entry["blocked_rules"]) | {entry["dominant_rule"]} <= ids, sig
        assert entry["resolved_level"] in LEVELS, sig
    for rid, entry in TABLE["conflict_matrix"].items():
        assert rid in ids
        assert set(entry["overrides_rules"]) <= ids, rid
    for rid, rule in RULES.items():
        assert set(rule.get("linked_rules", [])) <= ids, rid
        target = (rule.get("block_when") or {}).get("target_options", [])
        assert set(target) <= {o["id"] for o in rule["options"]}, rid


def test_catalog_task_id_co_that():
    if CATALOG is None:
        pytest.skip("needs app/assets/knowledge/catalog.json from the app module")
    benh = CATALOG["diseases"]
    co = {t["id"] for t in CATALOG["tasks"]} | (set(benh) if isinstance(benh, dict) else {x["id"] for x in benh})
    co |= set(CATALOG)  # reference to a whole section, e.g. R-CL-01 -> "transitions"
    for rid, rule in RULES.items():
        if rule["catalog_task_id"] is not None:
            assert rule["catalog_task_id"] in co, rid


def test_nguong_chua_xac_minh_co_ghi_lai():
    for rid, rule in RULES.items():
        if any(c.get("unverified") for c in rule_clauses(rule)):
            assert rule["_unverified_params"], rid
            assert rule["_verification_status"] != "verified", rid
        assert rule["_source"], rid


def test_du_22_viec_lua():
    viec = TABLE["_meta"]["coverage_lua"]["viec"]
    assert list(viec) == VIEC_LUA
    for so, entry in viec.items():
        assert entry["rules"], so
        assert set(entry["rules"]) <= set(RULES), so


@pytest.mark.parametrize("benh", BENH["diseases"], ids=lambda b: b["id"])
def test_luat_benh_khop_benh_json(benh):
    rid = TABLE["_meta"]["coverage_lua"]["benh"][benh["id"]]
    rule = RULES[rid]
    rr = benh["risk_rule"]
    assert set(rr["stages"]) <= set(rule["stages"]), rid
    if rule.get("disease_id") is None:
        return  # the 3 disease rules present since 1.0.1 (dao_on, bac_la, kho_van), with their own thresholds per the report
    assert rule["disease_id"] == benh["id"]
    assert rule["max_level_without_bulletin"] == rr["max_level_without_bulletin"]
    days = {c["value"] for c in rule_clauses(rule) if c["index"] == f"days_in_condition.{benh['id']}"}
    want = {rr["days_for_chuan_bi"]} | ({rr["days_for_khan"]} if rr["max_level_without_bulletin"] == "khan" else set())
    assert days == want, rid
    var = {"T2M": "t2m", "RH2M": "rh2m", "PRECTOTCORR": "rain_24h"}
    when = list(walk_clauses(rule["when"]))
    for cond in rr["daily_conditions"]:
        vals = {c["value"] for c in when if c["index"] == var[cond["variable"]]}
        assert vals == set(cond.get("between") or [cond["value"]]), (rid, cond)
    assert LEVELS.index(rule["base_level"]) <= LEVELS.index(rr["max_level_without_bulletin"])
