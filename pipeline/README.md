# NASA Data Pipeline Module (`pipeline/`)

* **Lead Role:** **Dev1** (Earthdata Login, AppEEARS, Raw Ingestion) & **Dev2** (Phenology, Indices, Daily Export Engine)
* **Runtime:** Python 3.11+
* **Core Libraries:** `requests`, `numpy`, `xarray`, `rasterio`, `shapely`, `pyproj`

---

## 🛰️ Module Overview & Responsibilities

1. **NASA Earthdata Ingestion (`pipeline/ingest/`):**
   * **NASA POWER API:** Automated retrieval of daily T2M, TMAX, TMIN, RH2M, PRECTOTCORR, ALLSKY_SFC_SW_DWN for target coordinates.
   * **AppEEARS Integration:** Point/polygon extractions for HLS (HLSL30/HLSS30 30m NDVI, EVI, NDWI, LSWI) and SMAP L4 (9km root-zone soil moisture).
   * **OPERA RTC-S1:** Sentinel-1 radar backscatter (VV, VH) processing for all-weather flood and standing water detection.
   * **NASADEM:** Topographic elevation extraction for local drainage depression assessment.
2. **Index & Agronomic Computation (`pipeline/indices/`):**
   * Crop group classification (Rule-based Layer 1: rice, cash crop, perennial, water, fallow).
   * Peer plot comparative analysis (`peer_same_crop_pct`, `peer_ndvi_gap`).
   * Disease risk calculation (Rice blast, bacterial leaf blight, sheath blight).
   * Historical soil ledger accumulation (15 seasons of cropping intensity, annual fallow days).
3. **Export Engine (`pipeline/export/`):**
   * Serialization into `contracts/daily-indices.schema.json` (v0.1.1).
   * Firebase Hosting deployment and FCM signaling.

---

## 🔗 Data Contracts Produced
* Outputs: `contracts/daily-indices.schema.json`, `contracts/demo-manifest.schema.json`.
