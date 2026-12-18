# Current handoff — M3.2 functional availability and denominator trace

- **Updated:** 2026-12-18
- **Repository:** `maicel1978/hcesfort`
- **Working branch:** `desarrollo-v0.1`
- **Remote HEAD at this handoff:** `09a8e4379b3a0e299d593968a8273f72ed2928ff`
- **Canonical detailed review record:** [`docs/report-review-notes.md`](report-review-notes.md), especially §§9–14.
- **Operational roadmap:** `ROADMAP.md`; M3.2 is the only ACTIVE task. M2.2 remains PAUSED under D-012.
- **Local synchronization:** not checked. Before local work, inspect `git status --short --branch`; pull with `git pull --ff-only origin desarrollo-v0.1` only if the working tree is clean. Do not overwrite local changes.

## 1. Active task and exact point reached

**M3.2 — Data lineage and functional availability — ACTIVE.**

M3.0 and M3.1 are complete. Do not repeat their broad deliberation or structural HTML/source inventory. The first lineage trace is in notes §11; denominator and availability findings are in §12; core design/domain rules are in §13; the static adapter trace is in §14.

The generic core and ENGIH adapter have now been compared for design and domain fields. This is reconstruction of current behavior, not redesign or implementation.

## 2. Findings already established — do not repeat

1. Denominators vary by result; R1 coverage, R1 quantity, risk, paired scenario differences and R4.1 do not necessarily share a population or denominator definition. See notes §12.1.
2. Estimators retain some missing/effective denominator information that is not automatically passed to report tables. See §12.2.
3. Retained records, households with estimated intake and nutrient-specific coverage are distinct availability levels. See §12.3.
4. Missing domain columns, partial missingness and logical domain flags have different behavior. See §§12.4 and 13.3.
5. The readiness inventory is not full contract validation. Essential design variables `weight`, `stratum` and `psu` are required and do not accept NA. See §§12.5 and 13.1–13.2.
6. In `by` disaggregation, missing domain values can form a separate cell; in logical domain flags, NA is outside the domain. See §13.3.
7. The ENGIH adapter requires its design/domain source columns, converts blank expansion weights to NA, derives area from the stratum label, checks expected category counts, and then passes standard tables to core validation. See §14.
8. No runtime behavior, numerical defect, material bias or scientific inadequacy has been established by these static findings.

## 3. Single next action

Inspect the **presentation layer for domain results** to determine how NA domain cells are labelled and displayed, and what information lets a reader identify their effective population. Inspect only the relevant constructors/labels in:

- `inst/report/_tables.R`;
- `inst/report/_results.R`;
- the corresponding terms/label resources.

Do not rerender or repeat the general HTML structural review. Record exact paths/symbols and distinguish what is calculated, what is displayed and what remains unclear.

## 4. Boundaries

- Read-only inspection only.
- Do not modify core or adapter code, methods, API, contracts, templates, source data or report outputs.
- Do not execute R, tests, scripts or renders.
- Do not access, request or transfer household-level ENGIH microdata.
- Do not design new functions/mechanisms or convert findings into development tasks.
- Do not modify `main`; work only on `desarrollo-v0.1`.
- Do not claim a behavior was runtime-tested when it was only inferred from static source inspection.

## 5. Open questions that must not displace the next action

- The ENGIH adapter does not provide `food_module_response` to the core household table. This does not establish whether the questionnaire contains a response indicator or why a household has no food records.
- Original-analysis denominators differ by analytical block; their full reconciliation with current outputs remains pending.
- Energy exclusions and readiness domain-cell checks occur at different points in the flow; reader-facing explanation remains to be assessed.
- The number of real ENGIH households affected by missing design/domain values and any resulting bias are not determinable without evidence not currently inspected.

## 6. Session and local safety

Remote branch `desarrollo-v0.1` was verified at the HEAD above. The local working tree and local branch synchronization have not been verified. This checkpoint used static source/documentation inspection only; no R, tests, renders or microdata.

At the next session:
1. Read `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff and notes §14.
2. Verify remote HEAD; if it differs, inspect intervening commits before proceeding.
3. Verify local status before pulling or editing locally.
4. Resume only the single next action in §3.
5. At close, append durable findings to `docs/report-review-notes.md` and update this handoff. Do not create a parallel continuity document.
