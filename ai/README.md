# AI Recommendation & Evaluation Module (`ai/`)

* **Lead Role:** **Dev3** (Prompt Engineering, Client Specs) & **Agronomy Lead** (Validation Rules & Domain Alignment)
* **Engine:** Google Gemini API (`gemini-2.5-flash` or current stable Gemini model)

---

## 🤖 Module Overview & Responsibilities

1. **Rotation Strategy Prompting (`ai/prompts/`):**
   * Consumes plot soil status, historical satellite phenology, and upcoming seasonal climate context.
   * Formulates exactly **3 strategic options** (`A`: current practice, `B` & `C`: diversified or soil-improving alternatives).
2. **Algorithmic 6-Rule Validation Guardrails (`ai/eval/`):**
   * **Rule 1:** Recommended crop must exist in the agronomic catalog (`knowledge/crops/`).
   * **Rule 2:** Fallow gap must satisfy minimum soil rest thresholds.
   * **Rule 3:** Sowing date must fall within provincially permitted planting windows.
   * **Rule 4:** No hallucinated numbers; all evidence must reference valid index IDs from `daily-indices`.
   * **Rule 5:** Option A must represent the farmer's current practice.
   * **Rule 6:** Plain, accessible folk language without confusing academic jargon.
3. **Deterministic Fallback Engine:**
   * If API calls timeout or validation fails, system gracefully serves curated rule-based templates.

---

## 🔗 Data Contracts Governed
* Outputs: `contracts/plan-options.schema.json`.
