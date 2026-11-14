# Mobile Application Module (`app/`)

* **Lead Role:** **Dev3** (Core, State Management, Background Tasks, SQLite) & **Dev4** (UI, 4-Tab Screens, Android Glance Widgets)
* **Framework:** Flutter 3.44+ (Dart 3.12+)
* **Target Platform:** Android (minSdk 26, targeting Android 8.0+)
* **Package Identifier:** `vn.fieldmate.app`

---

## 📱 Module Overview & Responsibilities

1. **4-Tab Navigation & Daily Dashboard:**
   * **Today (`Hôm nay`):** Current crop stage, weather forecast summary, decision milestone countdown, active action cards, and plant disease risk indicators.
   * **Season Plan (`Sơ đồ vụ`):** Linear timeline of completed actions, current phenology stage, next steps, and rotation branches.
   * **Crop Condition (`Tình trạng cây`):** Weekly comparative charts (GDD, rain, NDVI vs. 10-year historical climate norm).
   * **Soil Ledger (`Sổ đất`):** Interactive satellite plot map, 3-tier soil status, historical fallow days, and 15-season cropping history.
2. **Setup Flow & Interactive Plot Selection:**
   * One-touch farm boundary setup using `flutter_map` with Esri World Imagery satellite basemap.
   * Draggable polygon frame (`boundary.corners`) matching 30 m HLS pixel bounds.
3. **Android Glance Home Screen Widgets:**
   * Responsive native Kotlin widgets (2×2, 4×2, and 4×3 formats) built with Jetpack Glance via `home_widget`.
4. **Offline-First Storage & Background Sync:**
   * SQLite (`sqflite`) local caching for full offline accessibility.
   * Scheduled background synchronization via `workmanager`.
   * Data-only FCM push signal listener to trigger instantaneous index refresh.

---

## 🔗 Data Contracts Consumed
* Inputs: `contracts/daily-indices.schema.json` (daily plot payload), `contracts/plan-options.schema.json` (AI rotation options).
* Outputs: `contracts/field.example.json` (submitted to Cloud Firestore at `fields/{field_id}`).
