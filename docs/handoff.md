# Current handoff — M3.2 functional availability and denominator trace

- **Updated:** 2026-12-18
- **Repository:** `maicel1978/hcesfort`
- **Working branch:** `desarrollo-v0.1`
- **Remote HEAD at this handoff:** `ed161f653bb90812b9e1453d42e152297bce2190`
- **Canonical detailed review record:** [`docs/report-review-notes.md`](report-review-notes.md), especially §§9–13.
- **Operational roadmap:** `ROADMAP.md`; M3.2 is the only ACTIVE task. M2.2 remains PAUSED under D-012.
- **Local synchronization:** not checked. Before local work, inspect `git status --short --branch`; pull with `git pull --ff-only origin desarrollo-v0.1` only if the working tree is clean. Do not overwrite local changes.

## 1. Active task and exact point reached

**M3.2 — Data lineage and functional availability — ACTIVE.**

M3.0 and M3.1 are complete. Do not repeat their broad deliberation or structural HTML/source inventory. The first lineage trace is in notes §11; denominator and availability findings are in §12; missing design/domain findings are in §13.

The current question is how the existing implementation handles variable availability, distinguishing generic core contracts from ENGIH adapter requirements and identifying the consequences for national and domain estimates. This is reconstruction, not redesign.

## 2. Findings already established — do not repeat

1. Denominators vary by result: R1 coverage, R1 quantity, risk, paired scenario differences and R4.1 use different analytical populations/definitions. See notes §12.1.
2. Estimators retain some missing/effective denominator information that is not automatically passed to report tables. See §12.2.
3. Retained records, households with estimated intake and nutrient-specific coverage are distinct availability levels. See §12.3.
4. A missing domain column can disable a disaggregation without necessarily disabling national results. Partial missingness and derived-domain flags have distinct behavior. See §12.4.
5. Readiness inventory is not full contract validation: an essential column can appear present with partial NA and then fail validation. See §12.5.
6. Core design variables `weight`, `stratum` and `psu` are required and do not accept NA. See §13.1–13.2.
7. Domain variables have use-dependent behavior: NA can form a `by` cell, whereas NA in a logical domain flag is outside the domain. See §13.3.
8. The ENGIH adapter requires several design/domain columns at import, beyond the generic core's design-column requirements. See §13.4.
9. No numerical defect, material bias or scientific inadequacy has been established. These are static code findings, not runtime verification.

## 3. Single next action

Complete the static adapter trace from `build_households()` through conversions, checks and entry to core validation for:

- `FACTOR_EXPANSION` → `weight`;
- `ESTRATO` → `stratum`;
- `UPM` → `psu`;
- `GRUPO_REGION` → `region`;
- `QUINTIL` → `quintile`;
- `DES_ESTRATO` → `stratum_label` and derived `area`.

Record only the exact NA/coercion/count/validation behavior and its consequence. Then close the comparison with a concise field → rule → consequence → evidence table. Do not repeat the core contract already documented in notes §13.1–13.3.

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
1. Read `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff and notes §13.
2. Verify remote HEAD; if it differs, inspect intervening commits before proceeding.
3. Verify local status before pulling or editing locally.
4. Resume only the single next action in §3.
5. At close, append durable findings to `docs/report-review-notes.md` and update this handoff. Do not create a parallel continuity document.
