# NASA Data Pipeline (`pipeline/`)

* **Owners:** **Dev1** (NASA ingestion, demo package) and **Dev2** (indices, export)
* **Runtime:** Python 3.11+; libraries in `requirements.txt` (runtime) and `requirements-dev.txt` (tests)

The pipeline runs on a daily schedule, fetches NASA data for every field, computes the indices and writes one JSON file per field per day following `contracts/`. It is not run on the phone, because calling NASA APIs and computing NDVI and water indices is too heavy for it (idea doc §14).

```
ingest/ (one reader per source) → core/series.py (shared table) → indices/ (indicators) → export/ (files per contracts/)
```

## Layout

| Path | Owner | Role |
|---|---|---|
| `core/series.py` | Dev1 | Shared `Series` (variable, dates, values, unit, source) and `Indicator` (value, unit, confidence, normal) types |
| `ingest/power.py` | Dev1 | NASA POWER daily point API, cached per year in `data/cache/` |
| `ingest/appeears.py` | Dev1 | Download finished AppEEARS tasks (`python -m ingest.appeears`); read HLS, MODIS and ECOSTRESS GeoTIFFs into daily series with QA cloud masking; read SMAP point CSVs |
| `ingest/imerg.py` | Dev1 | IMERG Final rain for one cell via OPeNDAP, or a Giovanni CSV (kept for reference; rain currently comes from POWER only) |
| `ingest/opera_rtc.py` | Dev1 | OPERA RTC-S1 radar (VH, VV): search, download, clip to the field box, read as dB series |
| `ingest/dem.py` | Dev1 | NASADEM relative elevation; no longer used by the field computation (meter-level error, measured in 2000; replaced by `flood_frequency`) |
| `ingest/rynan.py` | Dev1 | Mekong Rynan station readings at the sluice gate (`salinity_canal`, `tide_level`, `ph_canal`, `ec_canal` in dS/m, `alkalinity_canal`, `bph_light_trap`, and `bph_surge_ratio` = tonight / mean of the 7 nights before) from `knowledge/local-sources/rynan-*.json`, units per `docs/02-nghien-cuu/rynan-iot-specs-tra-cu.md`; null until Agronomy adds the station file |
| `ingest/forecast.py` | Dev1 | Open-Meteo forecast for live runs; simulated forecast archive (observations plus noise) for the demo |
| `ingest/bulletin.py` | Dev1 | Provincial plant protection (BVTV) bulletins from `knowledge/local-sources/` |
| `ingest/firestore_fields.py` | Dev1 | Field files uploaded by the app to Cloud Firestore |
| `ingest/field_sat.py` | Dev1 | Per-field satellite sync for the daily run (HLS, radar, ECOSTRESS, SMAP, NASADEM) |
| `ingest/geo.py`, `ingest/synthetic.py` | Dev1 | Field box and grid cells; synthetic weather for tests |
| `indices/weather.py`, `stage.py`, `climate.py` | Dev2 | Accumulated heat, water deficit, rain and hot days versus normal; growth stage and progress lag; rainy-season onset and soil moisture anomaly |
| `indices/water.py`, `soil_log.py`, `neighbors.py` | Dev2 | Field water and flooding events; soil ledger (seasons, fallow days, cash-crop seasons, sowing date from satellite); small-field rule and surrounding flooded fields |
| `indices/crop_type.py`, `peers.py` | Dev2 | Crop-group detection from satellite (tier 1 rules); comparison with the same-crop field area within 500 m and sowing synchrony (`peer_sync_sow_pct`), in hectares, not "fields" |
| `indices/disease.py`, `ecostress.py` | Dev2 | Daily rice disease risk from weather, forecast and bulletins; ECOSTRESS water stress for cash crops |
| `indices/knowledge.py`, `rules.py`, `config/` | Dev2 | Thresholds read from `knowledge/` first, then the `[unverified]` samples in `config/`; `config/action_hash_table.json` is the rule table the app also uses |
| `export/daily.py`, `export/fcm.py` | Dev2 | Daily file and `latest.json` on the Firebase Hosting paths; FCM `data_updated` message |
| `run_day.py`, `run_daily.py` | Dev2 | One day of one field; every field every day (Firestore → satellite sync → indices → Hosting files → FCM) |
| `demo/` | Dev1 | 365-day demo builder, forecast archive and the committed Tra Cu 2019–2020 package (`demo/goi/README.md`) |
| `calibrate/` | Dev1 | GDD milestone calibration on the Tra Cu field (report only) |
| `tests/` | Dev1, Dev2 | Formula checks (FAO-56 example 8), no-look-ahead checks per indicator and for the whole package, schema checks, a lock test that rebuilds the demo package |

## Rules

- Every indicator has 3 fields: value, unit, confidence (level + reason, e.g. "clouds on 3 passes in a row").
- Agronomic thresholds (GDD, Kc, salinity, disease conditions) are read from `knowledge/` and never hard-coded.
- Demo mode: on simulated day D only data up to D is used. Without historical forecasts, observations plus noise are used and flagged in the output.
- The 9 km SMAP cell and the ~55 × 70 km POWER cell are regional context only, never per-field numbers.
- Farmer-facing reasons stay in Vietnamese, because the app shows them to farmers as is.

## Accounts and secrets

- **Earthdata Login** (free): https://urs.earthdata.nasa.gov/. Store it in `~/.netrc` (Windows: `%USERPROFILE%\_netrc`). Radar downloads need the ASF terms accepted on the account.
- The POWER API needs no key but is rate-limited; responses are cached, so avoid repeated calls for the same cell.
- The Firebase service account key stays outside the repo and is passed with `--key` or `GOOGLE_APPLICATION_CREDENTIALS`.
- Never commit `data/raw/`, `data/cache/`, `data/sat/` or `out/`.

## Commands

Run inside `pipeline/`. On Windows use `.venv/Scripts/python` and set `PYTHONUTF8=1`, otherwise Vietnamese output breaks.

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements-dev.txt    # once
.venv/bin/python -m pytest                                                 # tests

# one day, synthetic or real NASA POWER data
.venv/bin/python run_day.py --date 2026-10-01 --sow-date 2026-08-27 --source synthetic
.venv/bin/python run_day.py --date 2026-10-01 --sow-date 2026-08-27 --source power

# every field, daily (reads Firestore, syncs satellite data, writes out/ for Hosting, sends FCM)
.venv/bin/python run_daily.py --from-firestore --key <service-account.json> --fields data/fields --out out --satellite --fcm

# demo package for the Tra Cu field (full command and data notes at the top of demo/build_year.py)
.venv/bin/python -m demo.build_year --start 2019-09-01 --end 2020-08-31 --source power \
  --sat-dir data/raw/tra-cu/appeears-A-evi --radar-dir data/raw/tra-cu/rtc-s1-thua/clip \
  --smap-dir data/raw/tra-cu/appeears-C \
  --forecast-archive demo/du-bao/tra-cu-2019-2020.json --out demo/goi/tra-cu-2019-2020
```

`tests/test_khoa_goi_demo.py` rebuilds the demo package and compares it with the committed one. It needs the raw NASA data under `data/raw/tra-cu/` and the POWER cache; set `FIELDMATE_DATA_DIR` to use another `data/` folder. It is skipped when the data is missing.

## Data contracts

* Produces: `contracts/daily-indices.schema.json`, `contracts/demo-manifest.schema.json`.
* Reads: `contracts/field.example.json` (field files uploaded by the app).

Dataset details: `docs/02-nghien-cuu/du-lieu-nasa-field-shift.md`.
