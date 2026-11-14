# Cloud Web Deployment & Fallback Simulator (`web-fallback/`)

* **Lead Role:** **Dev3** (Web Build & Firebase Hosting) & **Dev4** (Responsive UI & Widget Simulation)
* **Deployment Platform:** **Firebase Hosting** (`https://field-mate.web.app`)
* **Core Technology:** 100% Responsive Flutter Web (`flutter build web`) with optional zero-dependency HTML5 fallback mirror.

---

## 💻 Module Overview & Purpose

1. **Live Cloud Access for Judges:**
   * Provides an instant, publicly accessible web demonstration deployed on Firebase Hosting. Judges can interact with the complete user journey directly in desktop or mobile browsers with zero installation required.
2. **Unified Codebase with Mobile Core:**
   * Powered by the shared Flutter Dart codebase, ensuring 100% visual and logical parity with the Android APK.
3. **Simulated Android Widget & Lock-Screen Frame:**
   * On desktop viewports, displays an integrated device preview frame showing how native Android Glance widgets and lock-screen notification cards update dynamically as the simulation timeline advances.
4. **Offline Resilience:**
   * All assets and 365-day Trà Cú NASA observations are packaged into static client bundles, eliminating server backend dependencies and ensuring sub-second response times.
