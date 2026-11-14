# Application Module (`app/`)

* **Lead Role:** **Dev3** (Core, State Management, Simulation Engine, Web Build) & **Dev4** (UI, Responsive 4-Tab Screens, Android Glance Widgets)
* **Framework:** Flutter 3.44+ (Dart 3.12+)
* **Target Platforms:** 
  * **Flutter Web:** Deployed directly to Firebase Hosting (`https://field-mate.web.app`) for instant browser evaluation by judges.
  * **Android Native:** `minSdk 26` (Android 8.0+) with native Jetpack Glance widgets for 30s demonstration video.
* **Package Identifier:** `vn.fieldmate.app`

---

## 📱 Module Overview & Responsibilities

1. **Responsive 4-Tab Navigation (Desktop Web & Mobile):**
   * **Today (`Hôm nay`):** Current crop phenology, weather summary, milestone countdown, action cards, and disease risk indicators.
   * **Season Plan (`Sơ đồ vụ`):** Chronological progress timeline, stage milestones, next operations, and adaptive rotation branches.
   * **Crop Condition (`Tình trạng cây`):** Weekly comparative charts (GDD, rainfall, NDVI against historical climate norms).
   * **Soil Ledger (`Sổ đất`):** Interactive satellite plot map, 3-tier soil status, fallow day count, and 15-season cropping intensity history.
2. **Setup Flow & Farm Boundary Selection:**
   * Interactive satellite map using `flutter_map` with Esri World Imagery basemap.
   * Draggable polygon frame (`boundary.corners`) matching 30 m HLS pixel bounds.
3. **Android Glance Home Screen Widgets (APK only):**
   * Native Kotlin widgets (2×2, 4×2, and 4×3 formats) built with Jetpack Glance via `home_widget`.
4. **Zero-Backend Offline Simulation Engine:**
   * Packaged pre-processed NASA dataset for the Trà Cú plot (2019–2020) loaded locally from `assets/demo/`.
   * `SimulationClock` guarantees strict adherence to the No-Lookahead Rule during time navigation.
   * **Clean UI Philosophy:** Zero "AI slop" or fake animated tickers; all figures explicitly display units, confidence ratings, and official NASA data provenance.

---

## 🔗 Data Contracts Consumed
* Inputs: Pre-processed 365-day package adhering to `contracts/daily-indices.schema.json` and `contracts/demo-manifest.schema.json`.
* AI Options: Grounded in `contracts/plan-options.schema.json` validated by 6 algorithmic safety guardrails.
