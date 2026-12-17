# HCESfort — decision log

This log records decisions that govern scope, architecture and collaboration. It is not a transcript. Add an entry only when a decision affects future work; include its status and evidence.

## D-001 — Working branch

- **Date:** 2026-12-16
- **Decision:** use `desarrollo-v0.1` as the active development branch; keep `main` as the release/reference branch.
- **Status:** approved.
- **Evidence:** branch `desarrollo-v0.1` exists remotely at bootstrap commit `f36543a`; `main` is at `d6d319f`.
- **Constraint:** no direct work on or integration into `main` without an explicit maintainer decision.

## D-002 — Protect the release branch

- **Date:** 2026-12-16
- **Decision:** `main` must be protected against direct pushes and destructive updates; changes should arrive through reviewed pull requests and agreed checks.
- **Status:** approved in principle; **implementation pending**.
- **Evidence:** GitHub currently reports `main` and `desarrollo-v0.1` as unprotected and no repository rulesets were returned.
- **Next action:** maintainer enables protection in GitHub and verifies the resulting settings. Do not describe the branch as protected before that verification.

## D-003 — First release target

- **Date:** 2026-12-16
- **Decision:** organise current work around a coherent HCESfort v0.1.0 release candidate before pursuing broader enhancements.
- **Status:** approved.
- **Constraint:** this is a project target, not a claim that the package is already ready for release or guaranteed to pass CRAN/rOpenSci review.

## D-004 — Freeze feature expansion during reconstruction

- **Date:** 2026-12-16
- **Decision:** do not add features while reconstructing the actual state, reconciling documentation and defining v0.1.0 acceptance criteria.
- **Status:** approved.
- **Reason:** prevent scope drift and avoid expanding an implementation whose current contracts and report flow have not yet been fully reconstructed.

## D-005 — Evidence categories

- **Date:** 2026-12-16
- **Decision:** classify material findings as **Confirmed**, **Documented, not verified**, **Pending** or **Not determinable**.
- **Status:** approved.
- **Reason:** prevent claims in old handoffs, reports or AI-generated reviews from being mistaken for independently verified facts.

## D-006 — Core and survey-adapter boundary

- **Date:** 2026-12-16 (reaffirmed from prior project decisions)
- **Decision:** keep the package core survey-agnostic. Survey-specific data preparation, mappings, dictionaries and country-specific choices belong to adapters or source owners unless a demonstrated core contract requires otherwise.
- **Status:** approved.
- **Reason:** HCESfort is a fortification-analysis package that should integrate with upstream survey work rather than duplicate or assume responsibility for it.

## D-007 — Upstream quintile semantics

- **Date:** 2026-12-16 (reaffirmed from prior project discussion)
- **Decision:** HCESfort must not silently relabel an upstream quintile as an expenditure quintile or certify how the source calculated it. Use the source dictionary and adapter evidence; document that the package consumes the supplied variable and does not validate its upstream construction.
- **Status:** principle approved; the exact ENGIH 2018 label/definition remains unresolved pending source evidence.
- **Reason:** the BCRD publication and the adapter's historical label have not been reconciled sufficiently to justify an unsupported semantic claim.

## D-008 — Documentation authority

- **Date:** 2026-12-16
- **Decision:** `AGENTS.md`, `ROADMAP.md` and `DECISIONS.md` are the cross-provider operational documents; `docs/handoff.md` is the live session handoff. Existing technical and historical documents remain preserved until reconciled.
- **Status:** approved.
- **Constraint:** these documents do not override current code or test evidence; contradictions must be surfaced rather than silently resolved.


## D-009 — Defer branch protection temporarily

- **Date:** 2026-12-16
- **Decision:** defer GitHub branch-protection configuration for `main`; do not block project progress on this administrative task.
- **Status:** approved by maintainer.
- **Risk control while deferred:** all AI and human development work remains on `desarrollo-v0.1`; no direct pushes, merges or commits to `main`; no force pushes or destructive Git operations; integration requires explicit maintainer approval.
- **Revisit:** when convenient, preferably before the first release candidate or any collaborative integration workflow.


## D-010 — Approved scope and acceptance boundary for v0.1.0

- **Date:** 2026-12-16
- **Decision:** HCESfort v0.1.0 targets the generic, survey-agnostic `hcesfort` core. The ENGIH 2018 adapter remains a separate companion package and integration demonstration; its survey-specific parsing, labels, parameters and decisions do not become core defaults.
- **Status:** approved by maintainer on 2026-12-16.
- **Evidence:** maintainer approval of `docs/release-scope-proposal-v0.1.0.md`.
- **Acceptance boundary:**
  - Preserve the historical A1–A4 acceptance evidence for the unchanged calculation path; do not repeat it solely because a session or adviser changed. Re-run affected acceptance layers when calculation code, reference data, dependencies or contracts change.
  - Retain the maintainer's manual checks of households 1, 13 and 40 as pending human acceptance evidence; they cannot be replaced by tests authored by the same implementer/AI.
  - The maintainer reports that the current readiness and results reports were rendered using ENGIH 2018 data. Their visual, numerical, terminological and interpretive review remains pending. Inspect the existing HTML first; do not rerender merely to duplicate an existing run. Rerender only if a source correction or reproducibility check requires it.
  - The ENGIH errata table 12c.15 remains a separate ENGIH deliverable, not part of the generic core package release scope.
  - The currently tracked `vignettes/getting-started.Rmd` is the minimum generic vignette proposed for the core. Additional maintainer materials will be classified before inclusion; they are not automatically package requirements.
  - Do not claim external scientific validation of the method or interpret apparent-intake screening estimates as usual-intake inadequacy prevalences.
- **Constraint:** no feature expansion; no changes to scientific methods, API or data contracts without separate evidence and maintainer approval.

## D-011 — Neutral display label for the unresolved ENGIH quintile

- **Date:** 2026-12-16
- **Decision:** until direct source documentation links the ENGIH microdata field `quintil` to a defined statistical construction, the ENGIH reports must not label it as an expenditure quintile or assert that it is the published per-capita income quintile. Use the neutral display label **«Quintil suministrado por la encuesta» / “Survey-provided quintile”**, with a note that HCESfort consumes the supplied variable and does not validate its upstream construction.
- **Status:** approved by maintainer on 2026-12-16; adapter implementation remains a separate bounded task.
- **Evidence:** maintainer approval of the v0.1.0 scope proposal; core D-007; adapter `inst/report/{es,en}/labels.csv` at `ff797b0`; `docs/F1-DOC-1-QUINTIL-ENGIH2018.md` in the coordination repository.
- **Constraint:** this presentation decision does not resolve the underlying variable's semantics. Do not recompute or relabel the data column itself. Any change is limited to labels and explanatory text in the ENGIH adapter/report resources.
