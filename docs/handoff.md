# Current handoff — M3.2 denominator reconciliation

- **Updated:** 2026-12-18
- **Repository:** maicel1978/hcesfort
- **Working branch:** desarrollo-v0.1
- **Verified remote HEAD before this checkpoint:** ff22ac4938add97a1eeef1769a67f817667146c1; comparison with the live branch returned identical (0 ahead / 0 behind).
- **Canonical detailed review record:** docs/report-review-notes.md, especially §§11–17.
- **Operational roadmap:** ROADMAP.md; M3.2 remains the only ACTIVE task. M2.2 remains PAUSED under D-012.
- **Local synchronization:** not checked. Before local work, inspect git status --short --branch; pull with git pull --ff-only origin desarrollo-v0.1 only if the working tree is clean. Do not overwrite local changes.

## 1. Active task and exact point reached

**M3.2 — Data lineage and functional availability — ACTIVE.**

M3.0 and M3.1 are complete. M3.2's source lineage, availability behavior, missing-domain treatment and rendered denominator evidence are recorded in notes §§11–16. The compact denominator matrix is now recorded in §17.

The matrix distinguishes:
- R1 coverage/quantity: known acquisition states; R1.4 shows 7,996.
- R0/R2 risk: estimated intake and nutrient-specific availability; D3 reports 8,778 estimated, 790 energy exclusions, leaving 7,988; R2.2 shows 7,988.
- R3 scenario differences: paired household values; R3.4 shows 7,988.
- R4 food-group shares: ratio of weighted totals, not a mean of household proportions; no comparable rendered household total was established in the evidence reviewed.

The eight-household difference between R1.4 and R2.2/R3.4 is compatible with the eight D3 households whose records were all lost, because vehicle coverage can retain acquisition information without nutrient-composition linkage. This is convergent evidence, not household-level identification and not a demonstrated defect.

## 2. Findings already established — do not repeat

1. Denominators vary by result, nutrient, domain and scenario; there is no single survey-wide denominator for all result blocks. See notes §§12 and 17.
2. The core retains some n_missing and n_effective information that is not automatically passed to report tables. See §§12.2 and 15.
3. Retained records, households with estimated intake and nutrient-specific coverage are distinct availability levels. See §§11–12.
4. Missing design variables, missing domain columns, partial missingness and logical domain flags have different behavior. See §§13–14.
5. R1.4 shows 7,996, while R2.2/R3.4 show 7,988. The eight-household difference is compatible with D3's eight all_records_lost households but is not linked at household level. See §§16–17.
6. No numerical defect, material bias or scientific inadequacy has been established.
7. No code, method, API, contract, template, data or report output was changed in this checkpoint.

## 3. Single next action

Search only the documentation and original-analysis scripts already available for explicit evidence of the **eligible population and food-module response/participation rule used for R1 vehicle coverage**. Do not reopen broad source or code inspection. The adapter does not supply food_module_response to the core, and households without retained acquisitions cannot be classified from the current flow alone as module nonresponse, no acquisition, or records removed by filters.

If existing documentation does not resolve the rule without household microdata, classify it as **Not determinable**, state the limitation, and propose closing M3.2 with that bounded limitation. Do not request or transfer microdata.

## 4. Boundaries

- Read-only documentary check only.
- Do not modify core or adapter code, methods, API, contracts, templates, source data or report outputs.
- Do not execute R, tests, scripts or renders.
- Do not access, request or transfer household-level ENGIH microdata.
- Do not design new functions/mechanisms or convert findings into development tasks.
- Do not modify main; work only on desarrollo-v0.1.
- Do not claim runtime verification for behavior established only by static inspection.

## 5. Session and local safety

The live remote branch was compared with baseline ff22ac4938add97a1eeef1769a67f817667146c1 and reported identical. The local working tree and local branch synchronization have not been verified. This checkpoint used repository documentation and previously inspected rendered artifacts only; no R, tests, scripts, renders or microdata.

At the next session:
1. Read START-HERE.md, AGENTS.md, ROADMAP.md, DECISIONS.md, this handoff and notes §17.
2. Verify remote HEAD; if it differs, inspect intervening commits before proceeding.
3. Verify local status before pulling or editing locally.
4. Resume only the documentary check in §3.
5. At close, update the notes and handoff if evidence changes. Do not create a parallel continuity document.
