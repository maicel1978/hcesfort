# Current handoff

- **Updated:** 2026-12-16
- **Repository:** `maicel1978/hcesfort`
- **Working branch:** `desarrollo-v0.1`
- **Maintainer's local synchronization:** the maintainer supplied clean output aligned with `origin/desarrollo-v0.1` at `6859a4d8e3c24ef57ede25050244ffa8c50433c9` before the current documentation updates. The remote has since advanced; check status and pull fast-forward before local work.
- **Scope approval:** maintainer explicitly approved the v0.1.0 proposal on 2026-12-16.
- **Decision commits:** D-010/D-011 appended to `DECISIONS.md` in commit `895cfe126c763649f83a9ce727671fe0be729665`.
- **Approved proposal update:** `docs/release-scope-proposal-v0.1.0.md` updated in `bdc282a9886cf31f108e045c712864b2c1c8a47f`.
- **Decision log:** D-010/D-011 recorded in `895cfe126c763649f83a9ce727671fe0be729665`.
- **Approved proposal:** `docs/release-scope-proposal-v0.1.0.md` updated in `bdc282a9886cf31f108e045c712864b2c1c8a47f`.
- **M2.1 deliverable:** `docs/core-verification-priorities.md` created in `81b02d184281e13439db2e91802b4da36beeca7f`.
- **Latest roadmap update:** M2.1 closed and M2.2 activated in `a866d17e07616c9ac9fabb7acadc4b6a9007fd0a`.
- **Release branch:** `main` remains read-only at `d6d319fedd15fe9ba117b22145e322cd3a25f0cc`. Branch protection remains deferred under D-009.

## Current objective and approved boundary

Prepare a coherent HCESfort v0.1.0 release candidate for the **generic, survey-agnostic `hcesfort` core**. The ENGIH 2018 adapter remains a separate companion package and integration demonstration. The scope and gates are approved in `docs/release-scope-proposal-v0.1.0.md`; durable decisions are in `DECISIONS.md`, D-010 and D-011.

No feature expansion. No changes to scientific methods, public API or data contracts without separate evidence and maintainer approval. Do not equate reproducibility against the original analysis with external scientific validation.

## Decisions approved by the maintainer on 2026-12-16

- **D-010:** approve the v0.1.0 boundary. Core package and ENGIH adapter remain separate; preserve A1–A4 historical evidence for unchanged calculation code; retain local human checks of households 1, 13 and 40; treat the ENGIH errata 12c.15 as a separate deliverable; classify additional vignette materials before inclusion.
- **D-011:** use the neutral ENGIH display label «Quintil suministrado por la encuesta» / “Survey-provided quintile” until direct documentation establishes the meaning of the source field. Do not recalculate or relabel the data column. Adapter label implementation is a separate bounded task.

## Historical acceptance evidence and interpretation

The 2026-11-21 adapter handoff is archived at `docs/archive/handoff-2026-11-21.md`. It records:
- A1–A3 stage and control comparisons.
- A4 last documented run: 53/53 tests passed on 2026-11-21, adapter commit `10f77c2`, aggregated outputs stored in `acceptance-results/step2/` through `c8fcd78`.
- The adapter main commit later reached `ff797b0`; subsequent changes added report preparation/resources and recorded outputs without changing calculation modules/A4 tests.
- The core branch after `main` at `d6d319f` contains documentation changes, not calculation changes.

Retain A1–A4 as historical acceptance evidence for the unchanged calculation path. Re-run affected acceptance layers only if calculation code, reference data, dependencies or contracts change. The manual checks of households 1, 13 and 40 remain pending human acceptance evidence; they must not be inferred completed from A4.

A1–A3 reproduce the former implementation and A4 checks correction directions. They do **not** independently validate the scientific method. The approved adapter design states that no suitable external HCES end-to-end anchor with public data, food matches and results was identified.

## Current state of the ENGIH reports

The maintainer now confirms that the current readiness and results reports were rendered using Dominican ENGIH 2018 data in the local folder `C:\trabajo\informe-engih2018`. The user describes the render as successful but imperfect. This changes the earlier status: a real-data rendering has reportedly been performed; it is no longer accurate to describe the first real-data render itself as entirely pending.

Still pending:
- inspect the existing HTML artifacts;
- assess numerical consistency, terminology, caveats, table/figure layout and interpretability;
- verify source/configuration/commit provenance from report metadata and the user's available local evidence;
- determine whether any corrections require a new render.

Do **not** rerender solely to duplicate the reported run. First inspect the current HTML. Rerender only after a source correction, a demonstrated reproducibility gap or a missing language/report artifact. The maintainer has been asked to upload the two HTML files; no microdata or row-level data are needed for the initial report review.

## Other ENGIH deliverables and constraints

- **Errata 12c.15:** specified in the coordination repository, not yet produced according to the last historical state. It remains separate from the generic core v0.1.0 package; publication requires row-level traceability and disclosure review of small cells.
- **Quintile semantics:** the BCRD publication describes the published quintiles as current income per capita, but direct linkage to the microdata field `quintil` remains unproven. D-011 governs the display label, not the variable's underlying semantics.
- **Vignettes:** the core tree currently tracks `vignettes/getting-started.Rmd`. The other materials reported by the maintainer (two report-related and one methodological/conversions) have not yet been inspected. They will be classified in M4.2, not automatically added to core.
- **Adapter limitations retained in its approved design:** E4, E9, E19, E20, E23 and E25; E8 remains a sensitivity pending the standard text. Document limitations; do not silently broaden v0.1 scope.

## Work completed

- M0: repository and continuity controls established.
- M1.1–M1.6: authority, discrepancy, architecture, test, report-pipeline and material-evidence maps completed.
- M1.7: v0.1.0 scope proposal approved and recorded (D-010/D-011).
- M2.1: DONE — risk/dependency prioritisation recorded in `docs/core-verification-priorities.md`.
- M2.2: **ACTIVE** — verify contracts, keys, joins, units, missingness and audit-log behaviour, starting with cross-table validation and carrier/key integrity.
- M2.3–M5: pending.

## Exact next action

Resume **M2.2 only**. First inspect the full cross-table contract implemented by `validate_survey()` and compare it with the path actually invoked by the report/shared chain, including household-reference integrity and `hces_tbl` key preservation. Then map required checks against existing targeted tests. Execute only the narrow tests needed to resolve a specific evidence gap; do not make code changes until a defect is demonstrated and a bounded acceptance criterion is defined.

The current readiness/results HTML have been rendered with real ENGIH data according to the maintainer and are awaiting upload. They may be reviewed read-only when supplied; this is separate from M2.2 and does not authorize report-template or adapter changes.

## Standing safety and authorization

- Work only on `desarrollo-v0.1`; keep `main` read-only.
- No merges, force pushes, history rewrites or destructive cleanup.
- Keep ENGIH microdata and household-level information in the maintainer's authorized local environment. Public repositories may contain only reviewed, non-identifying aggregates.
- The maintainer controls local validation, integration and release.
