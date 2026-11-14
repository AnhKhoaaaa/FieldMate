# Contributing Guidelines & Team Collaboration Standards

Welcome to the **FieldMate** project! Our team operates across 6 distinct roles (4 engineers, 1 agronomist, 1 submission lead). The primary goal of these standards is to ensure zero merge conflicts, reliable reproducible builds, and an always-demoable `main` branch.

---

## 1. Domain Ownership ("Every Member Owns a Zone")

To prevent team members from overwriting each other's work, each top-level module has a designated owner:

* `pipeline/ingest/`, `pipeline/demo/` ➔ **Dev1** (NASA Earthdata Ingestion)
* `pipeline/indices/`, `pipeline/export/` ➔ **Dev2** (Phenology & Disease Indices)
* `app/lib/` (Core, Data, Logic), `ai/` ➔ **Dev3** (App Core & AI Engine)
* `app/lib/ui/`, `app/android/` (Glance widgets), `web-fallback/` ➔ **Dev4** (UI & Widgets)
* `knowledge/` ➔ **Agronomy Lead** (Agronomic Rules & Thresholds)
* `submission/` ➔ **Submission Lead** (Pitch, Slides, Video, Documentation)
* `contracts/` ➔ **Jointly Owned by Dev2 & Dev3**

> **Rule:** You have full authority to modify files within your assigned zone. If you need changes in another member's zone, coordinate with them first or request their review on your PR.

The interface between pipeline and application is formally specified in [`contracts/`](contracts/README.md). Any schema modification requires **mutual sign-off** from both data producer and data consumer.

---

## 2. Branching & Pull Request Workflow

### Step-by-Step Guide
1. **Sync with Main**:
   ```bash
   git switch main
   git pull origin main
   ```
2. **Create a Topic Branch**:
   Use standard prefixes: `<module>/<short-description>`
   ```bash
   git switch -c pipeline/power-api
   git switch -c app/glance-widget-2x2
   git switch -c knowledge/rice-blast-rules
   ```
3. **Commit Small & Often**:
   Adhere to the commit formatting rules outlined in Section 3.
4. **Push Branch to GitHub**:
   ```bash
   git push -u origin <branch-name>
   ```
5. **Open a Pull Request**:
   Create a PR via GitHub Web UI or GitHub CLI:
   ```bash
   gh pr create --base main --fill
   ```
   * Fill out the required checklist from the [PR Template](.github/pull_request_template.md).
   * Request review from the owner of the affected module.
6. **Merge & Delete Branch**:
   Once approved and CI checks pass, merge into `main` and delete the feature branch.

> **Non-Coding Collaborators:** Agronomy and Submission contributors can edit Markdown/JSON files directly on the GitHub web editor by clicking the pencil icon and selecting *"Create a new branch and start a pull request"*.

---

## 3. Commit Message Convention

Format all commit messages as follows:
```text
[module] concise description in present tense
```

Valid module tags:
* `[pipeline]` - NASA data ingestion, processing, indices calculation
* `[app]` - Flutter mobile code, state management, background sync
* `[ai]` - Prompt templates, evaluation scripts, Gemini client
* `[knowledge]` - Crop database, transition matrices, disease catalog
* `[contracts]` - JSON schemas and example payloads
* `[web]` - Web fallback presentation mirror
* `[docs]` - Architecture, research, guides, task tracking
* `[submission]` - Space Apps project page, script, presentation slides
* `[ci]` - GitHub Actions workflows, build scripts

**Examples:**
* `[pipeline] add NASA POWER T2M and RH2M parsing for sample coordinates`
* `[knowledge] add Rice Blast (dao on) thresholds with literature citation`
* `[contracts] bump daily-indices schema to 0.1.1 with peer group fields`
* `[app] implement 4x2 glance widget for Android lock screen`

---

## 4. Absolute Security & Hygiene ("Never Commit")

The following artifacts must **NEVER** be committed to the repository (enforced by [`.gitignore`](.gitignore)):
1. **Credentials & Secrets**:
   * Earthdata Login passwords, NASA API keys, Google Gemini API keys, Firebase service account keys, Android keystores.
   * Store credentials exclusively in `~/.netrc`, `.env`, `local.properties`, or GitHub repository secrets.
2. **Heavy Raw Satellite Rasters**:
   * HDF5, NetCDF, GeoTIFF, and raw HGT files. Store raw downloads in `pipeline/data/raw/` or `pipeline/data/cache/`.
3. **Large Media & Binaries**:
   * Video files (upload to YouTube/Drive and record links in `submission/`).
   * Compiled APK/AAB binaries (distribute via GitHub Releases if necessary).

*If secrets are accidentally committed, notify the team immediately, rotate the compromised key, and rewrite the commit history.*

---

## 5. Agronomic Integrity & Source Attribution

* **Cite Every Number:** Every meteorological threshold, planting calendar window, and soil parameter must cite an authoritative scientific or local extension source.
* **Mark Hypotheses:** Any threshold or number not yet verified against primary sources must be tagged with **`[unverified]`**. Never remove this tag until ground-truth validation is confirmed.
* **Resolve Conflicting Evidence:** When literature sources disagree, cite both perspectives with references.

---

## 6. Contract Modification Protocol

All cross-module interfaces are strictly governed by JSON Schemas in `contracts/`:
1. Open a standalone PR that exclusively updates the schema (`*.schema.json`) and sample payload (`*.example.json`).
2. Document the breaking change and state which modules are affected.
3. Both producer (Dev2) and consumer (Dev3) must approve the PR prior to merging.

---

## 7. AI-Assisted Development (Coding Agents & LLMs)

When collaborating with AI agents (e.g., Claude Code, Antigravity, Copilot):
* **Task Board Tracking:** Check off tasks in [`docs/tien-do/bang-viec.md`](docs/tien-do/bang-viec.md) in the same PR where work is delivered.
* **Explicit Role Prompting:** State your active role (e.g., "I am acting as Dev1 on pipeline") so the agent restricts edits to your zone.
* **Human Accountability:** Thoroughly review all AI-generated code, prompt outputs, and schema changes before opening a PR. You are solely responsible for your PR.
