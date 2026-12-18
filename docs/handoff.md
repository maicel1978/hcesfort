# Current handoff — M3.2 functional availability and denominator trace

- **Updated:** 2026-12-18
- **Repository:** `maicel1978/hcesfort`
- **Working branch:** `desarrollo-v0.1`
- **Remote HEAD at this handoff:** `2e2e56d55784e65a6a5ac8a9982cc755ee600797`
- **Canonical detailed review record:** [`docs/report-review-notes.md`](report-review-notes.md), especially §§9–12.
- **Operational roadmap:** `ROADMAP.md`; M3.2 is the only ACTIVE task. M2.2 remains PAUSED under D-012.
- **Local synchronization:** not checked. Before local work, inspect `git status --short --branch`; pull with `git pull --ff-only origin desarrollo-v0.1` only if the working tree is clean. Do not overwrite local changes.

## 1. Active task and exact point reached

**M3.2 — Data lineage and functional availability — ACTIVE.**

M3.0 and M3.1 are complete. Do not repeat their broad deliberation or structural HTML/source inventory. The first lineage trace is in §11 of `docs/report-review-notes.md`; the denominator and availability findings are in §12.

The current question is not whether to redesign the core. It is to establish exactly how the existing system handles variable availability and what the current reports communicate, distinguishing generic core contracts from ENGIH adapter requirements.

## 2. Findings already established — do not repeat

1. **Denominators vary by result.** R1 coverage uses known acquisition states; R1 quantity uses estimable quantities among acquirers; risk estimates use available household/nutrient values; scenario differences use paired household values; R4.1 is a ratio of weighted totals. See notes §12.1.
2. **Denominator metadata is partly hidden from report tables.** Estimators retain `n_missing` and/or `n_effective`, but `display()` does not automatically pass these to tables. See §12.2.
3. **Three distinct availability levels must not be conflated:** retained records, households with an estimable intake, and nutrient-specific values/coverage. See §12.3.
4. **Domain availability is separate from national availability.** A missing domain column can disable a disaggregation without necessarily disabling national results. Partial missingness and derived-domain flags have distinct behavior. See §12.4.
5. **Readiness inventory is not full contract validation.** An essential column may be present but partially missing, pass the inventory presence check, and then fail stricter validation. See §12.5.
6. **No numerical defect or material bias has been established.** The above are static code findings and traceability questions, not a scientific validation or an approved change.

## 3. Single next action

Inspect the treatment of missing values in **survey-design variables and domain variables**, separating:

- (a) the generic core contract and validation;
- (b) stricter ENGIH adapter import requirements;
- (c) actual effects on national and domain estimates and report availability.

Trace exact functions and source paths. Classify each conclusion as **Confirmed**, **Documented but not verified**, **Pending**, or **Not determinable**. Avoid re-reading unrelated code.

## 4. Boundaries

- Read-only inspection only.
- Do not modify core or adapter code, methods, API, contracts, templates, source data or report outputs.
- Do not execute R, tests, scripts or renders.
- Do not access, request or transfer household-level ENGIH microdata.
- Do not design new functions/mechanisms or convert findings into development tasks.
- Do not modify `main`; work only on `desarrollo-v0.1`.
- Do not claim a behavior was runtime-tested when it was only inferred from static source inspection.

## 5. Context that remains open but must not displace the next action

- The ENGIH adapter does not provide `food_module_response` to the core household table. This does not establish whether the questionnaire contains a response indicator or why a household has no food records.
- Original-analysis denominators differ by analytical block; prior scripts were inspected, but the original denominator definitions and their comparability with current outputs are not fully reconciled.
- Energy exclusions and readiness domain-cell checks occur at different points in the flow; reader-facing explanation remains to be assessed.
- These questions remain within M3.2 but do not replace the single next action in §3.

## 6. Session and local safety

The last remote verification found branch `desarrollo-v0.1` at the HEAD above. The local working tree and local branch synchronization have not been verified. No R code, tests, renders or microdata were used in the documentation checkpoint that produced this handoff.

At the next session:
1. Read `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff and notes §12.
2. Verify remote HEAD; if it differs, inspect intervening commits before proceeding.
3. Verify local status before pulling or editing locally.
4. Resume only the single next action in §3.
5. At close, append durable findings to `docs/report-review-notes.md` and update this handoff; do not create a parallel continuity document.
