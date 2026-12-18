# Current handoff — M3.2 functional availability and denominator trace

- **Updated:** 2026-12-18
- **Repository:** `maicel1978/hcesfort`
- **Working branch:** `desarrollo-v0.1`
- **Remote HEAD:** the commit that updates this handoff on `desarrollo-v0.1` (see this file's commit metadata; the handoff cannot embed its own commit hash).
- **Canonical detailed review record:** [`docs/report-review-notes.md`](report-review-notes.md), especially §§9–16.
- **Operational roadmap:** `ROADMAP.md`; M3.2 is the only ACTIVE task. M2.2 remains PAUSED under D-012.
- **Local synchronization:** not checked. Before local work, inspect `git status --short --branch`; pull with `git pull --ff-only origin desarrollo-v0.1` only if the working tree is clean. Do not overwrite local changes.

## 1. Active task and exact point reached

**M3.2 — Data lineage and functional availability — ACTIVE.**

M3.0 and M3.1 are complete. Do not repeat their broad deliberation or structural HTML/source inventory. The first lineage trace is in notes §11; denominator and availability findings are in §12; core design/domain rules are in §13; the static adapter trace is in §14; report treatment of missing domain values is in §15; rendered denominator comparison is in §16.

A concrete rendered-output contrast is now documented: R1.4 has 7,996 contributing households across its quintile cells, whereas R2.2 and R3.4 have 7,988. The eight-household difference matches the D3 count of households with all records lost and is consistent with vehicle coverage not requiring nutrient-composition linkage. This is a convergent explanation, not household-level confirmation and not a demonstrated defect.

## 2. Findings already established — do not repeat

1. Denominators vary by result; R1 coverage, R1 quantity, risk, paired scenario differences and R4.1 do not necessarily share a population or denominator definition. See notes §12.1.
2. Estimators retain some missing/effective denominator information that is not automatically passed to report tables. See §12.2.
3. Retained records, households with estimated intake and nutrient-specific coverage are distinct availability levels. See §12.3.
4. Missing domain columns, partial missingness and logical domain flags have different behavior. See §§12.4 and 13.
5. The readiness inventory is not full contract validation. Essential design variables `weight`, `stratum` and `psu` are required and do not accept NA. See §13.
6. In `by` disaggregation, missing domain values can form a separate cell; the report labels it «Sin dato» / “No data”. See §§13.3 and 15.
7. The ENGIH adapter requires its design/domain source columns, converts blank expansion weights to NA, derives area from the stratum label, checks expected category counts, and then passes standard tables to core validation. See §14.
8. The report tables show `n` by domain cell but do not automatically show `n_missing` or `n_effective`. See §§15.2–15.3.
9. R1.4's 7,996 versus R2.2/R3.4's 7,988 is consistent with the eight D3 households whose records were all lost; exact household identity is not verified. See §16.
10. No numerical defect, material bias or scientific inadequacy has been established.

## 3. Single next action

Synthesize a compact denominator matrix for blocks **R1, R0/R2, R3 and R4**, using only evidence already recorded in notes §§11–16. For each block, distinguish:

- analytical population/denominator definition;
- observed count, where available;
- what the rendered report shows;
- remaining interpretive limitation.

Do not open another code or microdata investigation. Use the matrix to decide whether M3.2 can close or whether one narrowly defined question remains. Do not create a new development task from the findings.

## 4. Boundaries

- Read-only synthesis; no new code or data inspection.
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
- The eight-household difference is not linked at household level; no microdata were inspected.

## 6. Session and local safety

Remote branch `desarrollo-v0.1` was verified at the HEAD above. The local working tree and local branch synchronization have not been verified. This checkpoint used static source/documentation inspection and the already-rendered artifacts only; no R, tests, renders or microdata.

At the next session:
1. Read `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff and notes §16.
2. Verify remote HEAD; if it differs, inspect intervening commits before proceeding.
3. Verify local status before pulling or editing locally.
4. Resume only the single synthesis action in §3.
5. At close, append durable findings to `docs/report-review-notes.md` and update this handoff. Do not create a parallel continuity document.
