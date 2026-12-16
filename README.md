# FieldMate: Space-Powered Cropping Assistant for Climate-Adaptive Agriculture

> ### 🌐 Try the live demo: **[field-mate-71055.web.app](https://field-mate-71055.web.app/?lang=en)**
> Opens in any browser, no install, no account. It replays one full year (Sep 2019 – Aug 2020) on a real field in Trà Cú, Mekong Delta.

[![Live Demo](https://img.shields.io/badge/Live%20Demo-Firebase%20Web-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://field-mate-71055.web.app/?lang=en)
[![CI](https://github.com/AnhKhoaaaa/FieldMate/actions/workflows/ci.yml/badge.svg)](https://github.com/AnhKhoaaaa/FieldMate/actions/workflows/ci.yml)
[![Deploy Web](https://github.com/AnhKhoaaaa/FieldMate/actions/workflows/web-deploy.yml/badge.svg)](https://github.com/AnhKhoaaaa/FieldMate/actions/workflows/web-deploy.yml)
[![NASA Space Apps Challenge](https://img.shields.io/badge/NASA%20Space%20Apps%20Challenge-2026-0B3D91?style=for-the-badge&logo=nasa&logoColor=white)](https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/)
[![Challenge](https://img.shields.io/badge/Challenge-Field%20Shift%3A%20Adapting%20Farms%20with%20NASA%20Data-107C41?style=for-the-badge)](https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.44+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](app/)
[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?style=for-the-badge&logo=python&logoColor=white)](pipeline/)
[![NASA Earthdata](https://img.shields.io/badge/NASA-Earthdata%20Integrated-0B3D91?style=for-the-badge&logo=nasa&logoColor=white)](https://earthdata.nasa.gov/)

> **FieldMate** is a proactive mobile assistant tailored for smallholder farmers in vulnerable agricultural deltas (demonstrated across the Mekong Delta, Vietnam). By synthesizing multi-mission NASA Earth observation data with local agronomic bulletins, FieldMate autonomously tracks crop phenology, issues early warnings for weather extremes and plant disease outbreaks, maintains a multi-season "Soil Health Ledger", and recommends 3 climate-adaptive crop rotation pathways before the end of each season.

---

## 🛰️ Challenge Alignment: Field Shift

* **Competition:** [NASA Space Apps Challenge 2026](https://www.spaceappschallenge.org/)
* **Challenge:** [Field Shift: Adapting Farms with NASA Data](https://www.spaceappschallenge.org/2026/challenges/adapting-farms-with-nasa-data/)
* **Target Users:** Smallholder farmers vulnerable to seasonal drought, saltwater intrusion, and climatic volatility. The current demo follows a rice field; the same engine covers other crops in its catalog (mung bean, corn and more).
* **Core Principle:** *"NASA Data First, Local Knowledge Grounded, Zero-Friction Input for Farmers."* Farmers do not manually enter complex parameters or take leaf photos; they simply drag a polygon boundary over satellite imagery during initial setup and passively receive actionable morning bulletins and lock-screen widget updates.

---

## 🌟 Key Capabilities & Architecture

```
  ┌─────────────────────────┐       ┌─────────────────────────┐       ┌─────────────────────────┐
  │   NASA Earthdata Hub    │ ────▶ │  Pipeline Pre-process   │ ────▶ │  Contracts JSON Schema  │
  │ (POWER/HLS/OPERA/SMAP)  │       │ (Historical 2019–2020)  │       │ (Version 0.1.1 Assets)  │
  └─────────────────────────┘       └─────────────────────────┘       └─────────────────────────┘
                                                                                   │
                                                                                   ▼
  ┌─────────────────────────┐       ┌─────────────────────────┐       ┌─────────────────────────┐
  │ 100% Responsive Flutter │ ◀──── │ Simulation Core Engine  │ ◀──── │  AI Crop Recommendation │
  │ (Firebase Web + Android)│       │ (Strict No-Lookahead)   │       │  (Gemini API + 6 Rules) │
  └─────────────────────────┘       └─────────────────────────┘       └─────────────────────────┘
```

1. **Adaptive Crop Rotation (3 Algorithmic AI Pathways):**
   * 3–4 weeks prior to harvest, FieldMate evaluates soil moisture, temperature accumulation, and historical risk to propose **3 clear pathways** (e.g., maintaining rice vs. shifting to green beans or sweet corn).
   * Recommendations are grounded in strict agronomic transition rules and validated by 6 algorithmic safety guardrails.
2. **Satellite-Derived "Soil Ledger" (*Sổ Đất*):**
   * Automatically reconstructs up to 15 seasons of plot history from optical (HLS) and SAR (OPERA RTC-S1) backscatter.
   * Tracks annual fallow days, cropping intensity, crop group classifications, and historical flood/dry frequencies.
3. **Pre-Emptive Disease & Extreme Weather Forecasts:**
   * Predicts fungal and bacterial risks (e.g., Rice Blast, Bacterial Leaf Blight, Sheath Blight) before symptoms emerge, combining NASA POWER microclimate trends, 5-day humidity forecasts, and local plant protection bulletins.
4. **Transparent, Zero-Slop Farmer Experience:**
   * Grounded, scientifically sound user interface without gimmicky "live AI badges" or animated fake numbers; all values cite exact NASA product provenance and confidence tiers.
   * Responsive Flutter interface co-existing seamlessly across desktop web browsers (for judges) and Android mobile screens (for farmers).
   * Android Glance home/lock-screen widgets (2×2, 4×2, and 4×3 formats) for glanceable status without opening the app.
   * Big-font mode (1.25x scaling) and simplified folk-language explanations for elderly farmers.

---

## 🌐 Live Cloud Demo & Deployment

* **Live Web Demonstration:** [`https://field-mate-71055.web.app/?lang=en`](https://field-mate-71055.web.app/?lang=en) (Hosted on Firebase Hosting)
* **Access Model:** Instant, browser-based evaluation for NASA Space Apps Challenge judges with zero installation or account requirements. Powered directly by Flutter Web compiled from the unified codebase.

---

## 📡 NASA Earth Observations & Datasets

| Dataset | Sensor / Platform | Spatial / Temporal Resolution | Project Application |
|---|---|---|---|
| **NASA POWER** | MERRA-2, GEOS FP-IT | 0.5° × 0.5° / Daily (30-year climate norm) | Daily precipitation, T2M, RH2M, solar radiation, growing degree days (GDD). |
| **HLS (Harmonized Landsat Sentinel)** | Landsat 8/9 OLI, Sentinel-2 MSI | 30 m / 2–3 days | NDVI, EVI, NDWI, LSWI phenology tracking, and green-up detection. |
| **OPERA RTC-S1** | Sentinel-1 SAR (C-band) | 30 m / 6–12 days | All-weather, cloud-penetrating radar backscatter (VV, VH) for flooding and rice water monitoring. |
| **SMAP L4** | Soil Moisture Active Passive | 9 km / 3-hourly | Root-zone soil moisture anomaly, water deficit, and drought stress assessment. |
| **ECOSTRESS** | ISS Thermal Radiometer | 70 m / Irregular (overpass) | Evaporative Stress Index (ESI) secondary validation for dry-season cash crops. |
| **NASADEM** | SRTM radar reprocessing | 30 m / Static elevation | Relative topographic elevation and micro-depression drainage profiling. |

---

## 🗂️ Project Modules & Team Division

The codebase is partitioned into decoupled modules adhering to standard data contracts, allowing parallel development:

```text
├── .github/                  # CI/CD Workflows & Pull Request templates
├── app/                      # Flutter Android client & Kotlin Glance widgets
├── pipeline/                 # Python NASA Earthdata ingestion & index engines
├── ai/                       # AI prompts, Gemini client specs, and 6-rule validation testbed
├── knowledge/                # Agronomic database: crop catalog, transition rules, disease library
├── contracts/                # Unified JSON Schemas & data contract examples (v0.1.1)
├── submission/               # Space Apps pitch deck, video scripts, project page assets
└── docs/                     # Comprehensive Vietnamese deep-dive technical specifications
```

| Module | Primary Directory | Lead Role | Core Responsibilities |
|---|---|---|---|
| **NASA Pipeline** | `pipeline/` | **Dev1** | Earthdata Login/AppEEARS integration, NASA POWER/HLS/OPERA/SMAP pre-processing for Trà Cú plot. |
| **Indices & Contracts**| `pipeline/indices/`, `contracts/` | **Dev2** | Phenology, disease risk, soil ledger computation, JSON schema maintenance (v0.1.1). |
| **App Core & Web** | `app/lib/`, `ai/` | **Dev3** | Responsive Flutter architecture, SimulationClock engine, Firebase Hosting deploy, Gemini API integration. |
| **UI & Widgets** | `app/lib/ui/`, `app/android/` | **Dev4** | 4-tab responsive UI (Desktop Web + Mobile), farm polygon selector, Android Glance widgets for APK. |
| **Agronomy Lead** | `knowledge/` | **Agronomy** | Crop catalog (7 crops), rotation matrix (12 rules), disease library (9 diseases), local Mekong Delta bulletins. |
| **Submission Lead** | `submission/` | **Submission** | Space Apps project page, 30s video script & production, live cloud demo testing, QA verification. |

---

## 📋 Data Contracts (v0.1.1)

To ensure seamless coordination between pipeline and mobile engineers, all inter-module boundaries are governed by formal JSON Schemas located in [`contracts/`](contracts/README.md):

* **[`daily-indices.schema.json`](contracts/daily-indices.schema.json)**: Daily plot payload containing 25+ indices, crop classification, peer group comparison, disease risk scores, and 5-day weather forecast.
* **[`field.example.json`](contracts/field.example.json)**: Boundary polygon geometry (`boundary.corners`), center coordinates, area, and farmer-reported priors.
* **[`plan-options.schema.json`](contracts/plan-options.schema.json)**: AI-generated 3 rotation strategies (`A`, `B`, `C`) with evidence citations, calendar, and soil benefits.
* **[`demo-manifest.schema.json`](contracts/demo-manifest.schema.json)**: 365-day historical replay manifest for the Trà Cú demo plot (historical 2019–2020 drought/salinity season).
* **[`web-snapshot.schema.json`](contracts/web-snapshot.schema.json)**: Per-day widget and notification snapshots of the demo year, used to lock the app output in tests.

---

## 🚀 Quickstart & Setup Guide

### 1. Prerequisites
* **Python**: 3.11+
* **Flutter**: 3.44+ (Dart 3.12+)
* **Android Studio**: Android SDK (API 26+), JDK 17+
* **NASA Earthdata Account**: Free registration at [urs.earthdata.nasa.gov](https://urs.earthdata.nasa.gov/)

### 2. Validating Contracts
Validate all JSON schemas and mock payloads locally:
```bash
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install jsonschema
python -c "
import json, jsonschema
schema = json.load(open('contracts/daily-indices.schema.json'))
data = json.load(open('contracts/daily-indices.example.json'))
jsonschema.validate(data, schema)
print('Contracts validated successfully!')
"
```

### 3. Module Development Guides
Refer to the dedicated documentation in each module:
* **Mobile Client**: Read [`app/README.md`](app/README.md)
* **Data Pipeline**: Read [`pipeline/README.md`](pipeline/README.md)
* **AI Evaluation**: Read [`ai/README.md`](ai/README.md)
* **Agronomic Knowledge**: Read [`knowledge/README.md`](knowledge/README.md)
* **Detailed Technical Specs (Vietnamese)**: Read [`docs/01-y-tuong/he-thong-hoa-y-tuong.md`](docs/01-y-tuong/he-thong-hoa-y-tuong.md)

---

## 🛠️ Contribution & Pull Request Workflow

We maintain a strict code collaboration model to guarantee build stability:
1. **Branch Naming**: `<module>/<feature-name>` (e.g., `pipeline/power-ingest`, `app/glance-widget`, `knowledge/rice-blast`).
2. **Commit Standard**: `[module] brief description in present tense` (e.g., `[pipeline] ingest T2M and RH2M from POWER`).
3. **No Secrets Policy**: Never commit `.env`, `.netrc`, keystores, or raw heavy HDF5/GeoTIFF files (enforced by [`.gitignore`](.gitignore)).
4. **Pull Requests**: Open PR against `main` using the [Pull Request Template](.github/pull_request_template.md).

For complete guidelines, see [**CONTRIBUTING.md**](CONTRIBUTING.md).

---

## ⚖️ License & Acknowledgments

* **Code License:** Distributed under the [MIT License](LICENSE).
* **Data Sources:** We gratefully acknowledge NASA Earth Science Division, NASA POWER Project, LP DAAC, ASF DAAC, GES DISC, and ESA Copernicus for open satellite data access.
* **Special Thanks:** Vietnam Southern Institute of Water Resources Research (SIWRR) and local agricultural extension centers across the Mekong Delta for ground-truth reference data.
