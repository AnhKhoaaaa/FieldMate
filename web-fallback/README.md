# Web Fallback Presentation Simulator (`web-fallback/`)

* **Lead Role:** **Dev4** (UI / Frontend)
* **Technology:** Lightweight static HTML5, CSS3, Vanilla JavaScript (Zero build step, offline-capable)

---

## 💻 Module Overview & Purpose

1. **Zero-Failure Presentation Mirror:**
   * Designed as an immediate fallback during hackathon demo pitches in case of mobile screen-mirroring lags or connectivity failures.
2. **Data Parity with Mobile Core:**
   * Reads serialized snapshot frames from `web-fallback/data/snapshots.json` generated directly by the Flutter test engine (`web_export_test.dart`).
   * Adheres strictly to `contracts/web-snapshot.schema.json`.
3. **Simulated Mobile Shell:**
   * Accurately reproduces the Android lock-screen, Glance widget updates, and morning notification banners for any simulated calendar day.
