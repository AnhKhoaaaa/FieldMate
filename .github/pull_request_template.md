## Description

<!-- Provide a concise summary of the changes proposed in this Pull Request (1-3 sentences). -->

## Module Affected

- [ ] `pipeline` (NASA Earthdata ingestion, indices, export)
- [ ] `app` (Flutter Android mobile core, widgets, UI)
- [ ] `ai` (Gemini prompts, 6-rule validation, evaluation testbed)
- [ ] `knowledge` (Agronomic crop catalog, disease rules, transition tables)
- [ ] `contracts` (JSON schemas and sample data contracts)
- [ ] `web` (Web fallback presentation mirror)
- [ ] `docs` (Documentation, roadmap, progress tracking)
- [ ] `submission` (Space Apps pitch deck, video script, project page)
- [ ] `ci` (GitHub Actions workflows, build scripts)

## Verification & Testing Checklist

- [ ] **Build & Tests:** Code compiles without errors and passes local tests (`pytest` / `flutter test`).
- [ ] **No Secrets:** Verified that no credentials, API keys, keystores, or raw satellite binaries are included.
- [ ] **Scientific Integrity:** New agronomic numbers or thresholds cite sources or are explicitly marked `[unverified]`.
- [ ] **Contracts Compatibility:** If modifying `contracts/`, both `*.schema.json` and `*.example.json` are updated and reviewed.
- [ ] **Zone Respect:** Changes are restricted to your assigned module, or coordination with the module lead was completed.
- [ ] **Task Tracking:** Updated the corresponding item in `docs/tien-do/bang-viec.md`.

## Demonstration / Screenshots

<!-- Attach screenshots, CLI output, or test logs demonstrating the change. -->
