# Committed demo package

Prebuilt 365-day demo package, read by the app (demo mode, timeline scrubber) and by the web fallback without running the pipeline or calling any API during the presentation.

| Folder | Field | Date range | Day files | Size |
|---|---|---|---|---|
| `tra-cu-2019-2020/` | `thua-mau`, Tra Cu, former Tra Vinh province (`contracts/field.example.json`) | 2019-09-01 → 2020-08-31 | 366 | 3.1 MB |

Layout follows the "365-day demo package" contract in `contracts/README.md`: `manifest.json` at the package root (`contracts/demo-manifest.schema.json`), day files in `fields/<field_id>/<YYYY-MM-DD>.json` (`contracts/daily-indices.schema.json`). There is no `latest.json`. Every file follows the no-look-ahead rule (idea doc §11.1).

The package uses real NASA data: POWER (weather and rain), SMAP soil moisture, HLS and ECOSTRESS images via AppEEARS, OPERA RTC-S1 radar. NASADEM is no longer used (since 14/11/2026). Mekong Rynan station indicators are present with value null until Agronomy adds `knowledge/local-sources/rynan-*.json`. The sowing date of each season comes from satellite and is listed in `manifest.json`. Only processed JSON is committed, no raw data (hard rule 8).

## Rebuild

Rebuild and recommit whenever index code or input data changes; `tests/test_khoa_goi_demo.py` fails until you do. Run inside `pipeline/`, with the raw data downloaded to `data/raw/tra-cu/` (see `docs/huong-dan-lay-du-lieu-earthdata.md`). The command is the one documented at the top of `demo/build_year.py`, plus `--out`:

```bash
PYTHONUTF8=1 .venv/Scripts/python -m demo.build_year --start 2019-09-01 --end 2020-08-31 --source power \
  --sat-dir data/raw/tra-cu/appeears-A-evi --radar-dir data/raw/tra-cu/rtc-s1-thua/clip \
  --smap-dir data/raw/tra-cu/appeears-C \
  --forecast-archive demo/du-bao/tra-cu-2019-2020.json \
  --out demo/goi/tra-cu-2019-2020
```

To publish, upload the whole package folder to Firebase Hosting.
