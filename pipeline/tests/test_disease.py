"""Disease risk (idea doc §9.4): favorable-day count, susceptible stage, usual season, cap without a BVTV bulletin."""

import json
from datetime import date, timedelta
from pathlib import Path

import jsonschema

import run_day
from core.series import Series
from indices import disease
from indices.knowledge import load_crop
from ingest import synthetic

PARAMS = load_crop("lua")
SOW = date(2020, 1, 1)  # Winter–Spring
POWER = "NASA POWER"
REPO = Path(__file__).resolve().parents[2]


def _table(start: date, end: date, *, t2m=30.0, rh=70.0, rain=0.0, wet: dict[date, tuple[float, float, float]] | None = None):
    days = [start + timedelta(days=i) for i in range((end - start).days + 1)]
    wet = wet or {}
    pick = lambda d, i, base: wet[d][i] if d in wet else base
    return {
        "T2M": Series("T2M", "C", POWER, {d: pick(d, 0, t2m) for d in days}),
        "RH2M": Series("RH2M", "%", POWER, {d: pick(d, 1, rh) for d in days}),
        "PRECTOTCORR": Series("PRECTOTCORR", "mm/day", POWER, {d: pick(d, 2, rain) for d in days}),
    }


def _rule(**kw):
    rule = {
        "seasons": ["dong_xuan"],
        "stages": ["de_nhanh"],
        "daily_conditions": [{"variable": "RH2M", "op": ">=", "value": 90}, {"variable": "T2M", "between": [23, 28]}],
        "days_for_chuan_bi": 3,
        "days_for_khan": 5,
        "max_level_without_bulletin": "khan",
    }
    rule.update(kw)
    return ({"id": "thu", "risk_rule": rule},)


def _wet(day: date, n: int) -> dict:
    """[n] consecutive cool, humid days up to [day]."""
    return {day - timedelta(days=i): (25.0, 95.0, 2.0) for i in range(n)}


def _risk(table, day, rule=None):
    return disease.disease_risk(table, sow=SOW, day=day, params=PARAMS, diseases=rule or _rule())


DAY = SOW + timedelta(days=20)  # tillering


def test_dem_ngay_thuan_lien_nhau_tu_ngay_cuoi():
    table = _table(SOW, DAY, wet=_wet(DAY, 4))
    assert disease.days_in_condition(table, _rule()[0]["risk_rule"]["daily_conditions"], DAY, not_before=SOW) == 4


def test_ngay_thieu_so_thi_dung_dem():
    table = _table(SOW, DAY, wet=_wet(DAY, 6))
    del table["RH2M"].values[DAY - timedelta(days=2)]
    assert disease.days_in_condition(table, _rule()[0]["risk_rule"]["daily_conditions"], DAY, not_before=SOW) == 2


def test_du_so_ngay_thi_chuan_bi_roi_khan():
    assert _risk(_table(SOW, DAY, wet=_wet(DAY, 3)), DAY)[0]["level"] == "chuan_bi"
    risk = _risk(_table(SOW, DAY, wet=_wet(DAY, 5)), DAY)[0]
    assert risk["level"] == "khan" and risk["days_in_condition"] == 5
    assert risk["confidence"]["level"] == "vua"


def test_gan_du_ngay_thi_theo_doi():
    rule = _rule(seasons=None)
    assert _risk(_table(SOW, DAY, wet=_wet(DAY, 2)), DAY, rule)[0]["level"] == "theo_doi"
    assert _risk(_table(SOW, DAY, wet=_wet(DAY, 1)), DAY, rule) == []


def test_sai_giai_doan_thi_troi_thuan_cung_khong_bao():
    day = SOW + timedelta(days=50)  # panicle initiation
    assert _risk(_table(SOW, day, wet=_wet(day, 8)), day, _rule(seasons=None)) == []


def test_dung_mua_hay_gap_thi_theo_doi_khi_sap_vao_giai_doan_de_nhiem():
    day = SOW + timedelta(days=5)  # germination, tillering in 5 more days
    risk = _risk(_table(SOW, day), day)
    assert [r["level"] for r in risk] == ["theo_doi"]
    assert risk[0]["confidence"]["level"] == "thap"
    # Off-season (sown in Summer–Autumn): no early-season notice.
    sow = date(2020, 4, 1)
    day = sow + timedelta(days=5)
    assert disease.disease_risk(_table(sow, day), sow=sow, day=day, params=PARAMS, diseases=_rule()) == []


def test_chua_co_ban_tin_thi_chan_o_muc_toi_da():
    risk = _risk(_table(SOW, DAY, wet=_wet(DAY, 8)), DAY, _rule(max_level_without_bulletin="theo_doi"))
    assert risk[0]["level"] == "theo_doi"


def test_khong_nhin_truoc():
    """Changing the weather after day D does not change the result for day D (hard rule 5)."""
    end = DAY + timedelta(days=10)
    dry = _risk(_table(SOW, end), DAY)
    wet_after = _risk(_table(SOW, end, wet={DAY + timedelta(days=i): (25.0, 95.0, 2.0) for i in range(1, 10)}), DAY)
    assert dry == wet_after


def test_truoc_ngay_gieo_khong_dem():
    table = _table(SOW - timedelta(days=20), DAY, wet=_wet(DAY, 40))
    assert disease.days_in_condition(table, _rule()[0]["risk_rule"]["daily_conditions"], DAY, not_before=SOW) == 21


def test_muc_cao_truoc():
    rules = _rule() + ({"id": "khac", "risk_rule": {**_rule()[0]["risk_rule"], "days_for_chuan_bi": 2, "days_for_khan": 10}},)
    risk = _risk(_table(SOW, DAY, wet=_wet(DAY, 5)), DAY, rules)
    assert [(r["disease"], r["level"]) for r in risk] == [("thu", "khan"), ("khac", "chuan_bi")]


def test_kho_benh_that_doc_duoc_va_du_khoa():
    items = disease.load_diseases()
    assert len(items) >= 9
    for item in items:
        rule = item["risk_rule"]
        assert set(rule["stages"]) <= {s for _, s in PARAMS.stages}, item["id"]
        assert rule["days_for_chuan_bi"] < rule["days_for_khan"], item["id"]
        assert rule["max_level_without_bulletin"] in disease.LEVELS
        for c in rule["daily_conditions"]:
            assert c["variable"] in ("T2M", "RH2M", "PRECTOTCORR"), item["id"]
            assert "between" in c or c["op"] in (">=", "<=", ">", "<")
        for s in rule["seasons"] or ():
            assert s in disease.SEASON_BY_SOW_MONTH.values()


def test_ly_do_khong_co_thuat_ngu():
    """Reasons are shown to farmers as is (hard rule 9)."""
    path = REPO / "app" / "assets" / "knowledge" / "catalog.json"
    if not path.exists():
        import pytest

        pytest.skip("needs app/assets/knowledge/catalog.json from the app module")
    catalog = json.loads(path.read_text(encoding="utf-8"))
    for reason in (disease.WEATHER_REASON, disease.SEASON_REASON, disease.SYNTHETIC_REASON):
        for term in [*catalog["banned_terms"], "POWER", "RH2M", "T2M"]:
            assert term not in reason, (term, reason)


def test_run_ghi_disease_risk_dung_schema():
    schema = json.loads((REPO / "contracts" / "daily-indices.schema.json").read_text(encoding="utf-8"))
    field = json.loads(run_day.DEFAULT_FIELD.read_text(encoding="utf-8"))
    day = date(2020, 2, 20)
    doc = run_day.run(field=field, day=day, crop="lua", sow=date(2020, 1, 1), season_length=95,
                      table=synthetic.weather(date(2010, 1, 1), day), synthetic_data=True)
    jsonschema.validate(doc, schema)
    assert isinstance(doc["disease_risk"], list)
    for r in doc["disease_risk"]:
        assert r["confidence"]["reason"].startswith(disease.SYNTHETIC_REASON)
    keys = list(doc)
    assert keys.index("indices") < keys.index("disease_risk")


# --- Forecast and BVTV bulletins (idea doc §9.4) ---

from ingest import bulletin as bulletin_mod  # noqa: E402
from ingest import forecast as forecast_mod  # noqa: E402


def _fc(days: int, *, t=25.0, rh=95.0, rain=2.0, start: date = DAY) -> dict:
    return {"issued": start.isoformat(), "simulated_from_observations": True, "source": "thử",
            "days": [{"date": (start + timedelta(days=i)).isoformat(), "t_mean": t, "rh_mean": rh, "rain_mm": rain} for i in range(1, days + 1)]}


def _bulletin(diseases=("thu",), issued=DAY - timedelta(days=2)):
    return bulletin_mod.Bulletin(32, issued, "https://www.ppd.gov.vn/x.doc", frozenset(diseases), "Cục Bảo vệ thực vật")


def test_da_thuan_cong_du_bao_con_thuan_du_ngay_thi_chuan_bi():
    table = _table(SOW, DAY, wet=_wet(DAY, 1))
    rule = _rule(seasons=None)
    assert _risk(table, DAY, rule) == []
    risk = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=rule, forecast=_fc(2))[0]
    assert risk["level"] == "chuan_bi" and risk["forecast_days_in_condition"] == 2
    assert disease.FORECAST_REASON in risk["confidence"]["reason"]


def test_du_bao_khong_day_len_khan():
    table = _table(SOW, DAY, wet=_wet(DAY, 3))
    risk = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule(), forecast=_fc(5))[0]
    assert risk["level"] == "chuan_bi"


def test_du_bao_kho_thi_khong_doi_muc():
    table = _table(SOW, DAY, wet=_wet(DAY, 1))
    rule = _rule(seasons=None)
    assert disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=rule, forecast=_fc(5, rh=60.0)) == []


def test_ban_tin_bao_benh_thi_len_mot_muc_va_tin_cay_cao():
    table = _table(SOW, DAY, wet=_wet(DAY, 3))
    risk = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule(), bulletin=_bulletin())[0]
    assert risk["level"] == "khan" and risk["confidence"]["level"] == "cao"
    assert risk["bulletin"]["url"].startswith("https://")
    assert "Cục Bảo vệ thực vật" in risk["confidence"]["reason"]


def test_ban_tin_mo_khoa_muc_toi_da_va_khong_co_troi_thuan_van_chuan_bi():
    rule = _rule(seasons=None, max_level_without_bulletin="theo_doi")
    risk = disease.disease_risk(_table(SOW, DAY), sow=SOW, day=DAY, params=PARAMS, diseases=rule, bulletin=_bulletin())[0]
    assert risk["level"] == "chuan_bi" and risk["confidence"]["level"] == "vua"
    # A bulletin about another disease changes nothing.
    assert disease.disease_risk(_table(SOW, DAY), sow=SOW, day=DAY, params=PARAMS, diseases=rule, bulletin=_bulletin(("khac",))) == []


def test_ban_tin_ngoai_giai_doan_de_nhiem_khong_bao():
    day = SOW + timedelta(days=50)
    assert disease.disease_risk(_table(SOW, day), sow=SOW, day=day, params=PARAMS, diseases=_rule(seasons=None), bulletin=_bulletin(issued=day)) == []


def test_ban_tin_chi_lay_ban_ky_toi_ngay_d_va_con_han():
    area = bulletin_mod.Area("Trà Vinh", (9.5, 105.95, 10.1, 106.65), 10, (
        _bulletin(issued=date(2020, 2, 7)), _bulletin(("khac",), issued=date(2020, 2, 14)),
    ))
    assert bulletin_mod.latest(9.72, 106.22, date(2020, 2, 13), (area,)).issued == date(2020, 2, 7)
    assert bulletin_mod.latest(9.72, 106.22, date(2020, 2, 14), (area,)).issued == date(2020, 2, 14)
    assert bulletin_mod.latest(9.72, 106.22, date(2020, 2, 6), (area,)) is None
    assert bulletin_mod.latest(9.72, 106.22, date(2020, 2, 25), (area,)) is None
    assert bulletin_mod.latest(10.5, 106.22, date(2020, 2, 10), (area,)) is None


def test_file_ban_tin_that_doc_duoc_co_link_va_ma_benh_dung():
    areas = bulletin_mod.load_areas()
    assert areas and areas[0].covers(9.7245, 106.225)
    ids = {d["id"] for d in disease.load_diseases()}
    for b in areas[0].bulletins:
        assert b.url.startswith("https://www.ppd.gov.vn/") and b.diseases <= ids


def test_du_bao_mo_phong_co_dinh_va_chi_lay_ban_phat_hanh_ngay_d():
    table = synthetic.weather(date(2020, 1, 1), date(2020, 2, 10))
    a = forecast_mod.simulate(table, date(2020, 1, 1), date(2020, 2, 1))
    assert a == forecast_mod.simulate(table, date(2020, 1, 1), date(2020, 2, 1))
    blk = forecast_mod.block(a, date(2020, 1, 15))
    assert blk["issued"] == "2020-01-15" and blk["simulated_from_observations"] is True
    assert [d["date"] for d in blk["days"]] == [f"2020-01-{16 + i}" for i in range(forecast_mod.HORIZON)]
    assert forecast_mod.block(a, date(2020, 3, 1)) is None


def test_doc_du_bao_open_meteo():
    raw = {"daily": {"time": ["2026-11-12", "2026-11-13", "2026-11-14"], "temperature_2m_mean": [26.3, 26.6, None],
                     "relative_humidity_2m_mean": [89, 90, 91], "precipitation_sum": [14.6, 9.6, 8.7]}}
    days = forecast_mod.parse_open_meteo(raw, date(2026, 11, 12))
    assert days == [{"date": "2026-11-13", "rain_mm": 9.6, "t_mean": 26.6, "rh_mean": 90.0},
                    {"date": "2026-11-14", "rain_mm": 8.7, "rh_mean": 91.0}]


def test_kho_du_bao_ghi_ra_doc_lai_dung(tmp_path):
    a = forecast_mod.simulate(synthetic.weather(date(2020, 1, 1), date(2020, 1, 20)), date(2020, 1, 1), date(2020, 1, 10))
    forecast_mod.write_archive(a, tmp_path / "k.json")
    assert forecast_mod.load_archive(tmp_path / "k.json") == a


def test_run_co_kho_du_bao_thi_ghi_khoi_forecast_dung_schema():
    schema = json.loads((REPO / "contracts" / "daily-indices.schema.json").read_text(encoding="utf-8"))
    field = json.loads(run_day.DEFAULT_FIELD.read_text(encoding="utf-8"))
    day = date(2020, 2, 20)
    table = synthetic.weather(date(2010, 1, 1), day + timedelta(days=10))
    arch = forecast_mod.simulate(table, day, day)
    doc = run_day.run(field=field, day=day, crop="lua", sow=date(2020, 1, 1), season_length=95,
                      table={k: s.until(day) for k, s in table.items()}, synthetic_data=True, forecast_archive=arch)
    jsonschema.validate(doc, schema)
    assert doc["forecast"]["issued"] == "2020-02-20" and list(doc)[-1] == "forecast"


def test_chay_power_hom_nay_khong_lay_duoc_du_bao_thi_chay_tiep(tmp_path, monkeypatch):
    def boom(*a, **k):
        raise OSError("mất mạng")
    monkeypatch.setattr(forecast_mod, "fetch_open_meteo", boom)
    field = json.loads(run_day.DEFAULT_FIELD.read_text(encoding="utf-8"))
    today = date(2026, 11, 12)
    assert run_day.forecast_archive_for(None, "power", field, today, tmp_path, today=today) is None
    assert run_day.forecast_archive_for(None, "power", field, date(2026, 11, 1), tmp_path, today=today) is None
    assert run_day.forecast_archive_for(None, "synthetic", field, today, tmp_path, today=today) is None


def test_run_ghi_ten_vu_theo_ngay_gieo():
    field = json.loads(run_day.DEFAULT_FIELD.read_text(encoding="utf-8"))
    for sow, name in ((date(2020, 1, 6), "Lúa Đông Xuân"), (date(2020, 4, 20), "Lúa Hè Thu"), (date(2019, 10, 3), "Lúa Thu Đông")):
        day = sow + timedelta(days=10)
        doc = run_day.run(field=field, day=day, crop="lua", sow=sow, season_length=95,
                          table=synthetic.weather(date(2009, 1, 1), day), synthetic_data=True)
        assert doc["season"]["season_name"] == name
        assert list(doc["season"])[:2] == ["crop", "season_name"]


def test_ruong_kem_xanh_hon_ruong_ben_canh_thi_tang_do_tin_cay():
    """Idea doc §9.4: when the field's greenness drops versus same-crop fields nearby, the warning gets one step more confident."""
    table = _table(SOW, DAY, wet=_wet(DAY, 3))
    base = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule())[0]
    weaker = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule(), peer_gap=-0.2, peer_gap_warn=-0.1)[0]
    assert (base["confidence"]["level"], weaker["confidence"]["level"]) == ("vua", "cao")
    assert disease.PEER_REASON in weaker["confidence"]["reason"] and weaker["level"] == base["level"]
    same = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule(), peer_gap=-0.05, peer_gap_warn=-0.1)[0]
    assert same == base
    # Not used outside the susceptible stage.
    day = SOW + timedelta(days=5)
    assert disease.disease_risk(_table(SOW, day), sow=SOW, day=day, params=PARAMS, diseases=_rule(), peer_gap=-0.3, peer_gap_warn=-0.1)[0]["confidence"]["level"] == "thap"


def test_thua_nho_khong_dung_chenh_do_xanh_de_bao_benh():
    """Fields under 0.5 ha: every 30 m pixel touches the dikes, so the greenness gap does not raise disease confidence."""
    table = _table(SOW, DAY, wet=_wet(DAY, 3))
    kw = dict(sow=SOW, day=DAY, params=PARAMS, diseases=_rule(), peer_gap=-0.3, peer_gap_warn=-0.1, peer_min_area_ha=0.5)
    small = disease.disease_risk(table, field_area_ha=0.27, **kw)[0]
    big = disease.disease_risk(table, field_area_ha=1.2, **kw)[0]
    assert small["confidence"]["level"] == "vua" and disease.PEER_REASON not in small["confidence"]["reason"]
    assert big["confidence"]["level"] == "cao" and disease.PEER_REASON in big["confidence"]["reason"]


def test_bay_den_chi_nang_muc_khi_kho_tri_thuc_co_nguong():
    """The light-trap surge (tonight / mean of 7 nights before, Agronomy spec section 4.2) raises the level only with a
    light_trap_rule in the knowledge base (no invented thresholds)."""
    table = _table(SOW, DAY)  # dry weather: in season and in stage → "watch"
    base = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule())[0]
    assert disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=_rule(), bph_surge=9.0)[0] == base
    rule = _rule(light_trap_rule={"theo_doi_from": 2.0, "chuan_bi_from": 3.5})
    mid = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=rule, bph_surge=4.1)[0]
    assert mid["level"] == "chuan_bi" and "tăng gấp 4,1 lần so với trung bình 7 đêm trước" in mid["confidence"]["reason"]
    assert disease.SEASON_REASON not in mid["confidence"]["reason"] and mid["confidence"]["level"] == "vua"
    low = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=rule, bph_surge=1.5)[0]
    assert low == disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=rule)[0]
    # Out of the usual season the base level is "low" (not listed): a surge of 2 lifts it to "watch".
    off = _rule(light_trap_rule={"theo_doi_from": 2.0, "chuan_bi_from": 3.5}, seasons=[])
    assert disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=off) == []
    watch = disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=off, bph_surge=2.0)[0]
    assert watch["level"] == "theo_doi" and "gấp 2 lần" in watch["confidence"]["reason"]
    # khan_from is accepted, and the level is still capped without a bulletin.
    strong = _rule(light_trap_rule={"chuan_bi_from": 3.5, "khan_from": 6.0})
    assert disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=strong, bph_surge=6.0)[0]["level"] == "khan"
    capped = _rule(light_trap_rule={"chuan_bi_from": 3.5, "khan_from": 6.0}, max_level_without_bulletin="chuan_bi")
    assert disease.disease_risk(table, sow=SOW, day=DAY, params=PARAMS, diseases=capped, bph_surge=8.0)[0]["level"] == "chuan_bi"
    # Outside the susceptible stage the trap does nothing.
    early = SOW + timedelta(days=5)
    assert disease.disease_risk(_table(SOW, early), sow=SOW, day=early, params=PARAMS, diseases=rule, bph_surge=8.0)[0]["level"] == "theo_doi"


def test_vang_lun_trong_kho_tri_thuc_dung_ty_le_ray_vao_bay():
    """knowledge/benh.json: vàng lùn (spread by brown planthoppers) has light_trap_rule 2.0 / 3.5 from the Rynan spec; without a
    BVTV bulletin it stays at "watch" (max_level_without_bulletin)."""
    vang_lun = tuple(d for d in disease.load_diseases() if d["id"] == "vang_lun")
    assert vang_lun[0]["risk_rule"]["light_trap_rule"] == {"theo_doi_from": 2.0, "chuan_bi_from": 3.5}
    table = _table(SOW, DAY)
    kw = dict(sow=SOW, day=DAY, params=PARAMS, diseases=vang_lun)
    assert disease.disease_risk(table, **kw) == []
    assert disease.disease_risk(table, bph_surge=1.9, **kw) == []
    watch = disease.disease_risk(table, bph_surge=2.0, **kw)[0]
    assert watch["level"] == "theo_doi" and "gấp 2 lần" in watch["confidence"]["reason"]
    assert disease.disease_risk(table, bph_surge=4.1, **kw)[0]["level"] == "theo_doi"
