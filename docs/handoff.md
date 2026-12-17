# Current handoff

- **Updated:** 2026-12-16
- **Repository:** `maicel1978/hcesfort`
- **Working branch:** `desarrollo-v0.1`
- **Local synchronization at start of this continuation:** maintainer supplied clean output aligned with `origin/desarrollo-v0.1` at `89267864000d51c99dff3f32cf2814f7a25d7eca`.
- **M1.7 proposal commit:** `64daa1d907ea4b6ac4f443f9e8751d33fcdb770c`.
- **M1.7 roadmap update:** `e0314cafb4816d36f4579f48d082b0215da414ec`.
- **Local recovery:** remote has advanced after the maintainer's last pull. Before local work, run `git status --short --branch`; if clean, run `git pull --ff-only origin desarrollo-v0.1`; check status again. If local changes appear, stop and inspect before pulling.
- **Release branch:** `main` remains read-only at `d6d319fedd15fe9ba117b22145e322cd3a25f0cc`. GitHub reports both branches unprotected; branch protection remains deferred under D-009.

## Current objective

Prepare a coherent, reproducible and scientifically defensible HCESfort v0.1.0 release candidate. The active task M1.7 has produced a proposal but awaits the maintainer's decision. **Do not begin M2 verification or implementation until the maintainer accepts or amends the proposed scope and gates.**

## Work completed

- M0: repository and continuity controls established; branch protection for `main` deliberately deferred by the maintainer.
- M1.1: `docs/document-authority-map.md` — authority and precedence of project records.
- M1.2: `docs/discrepancy-register.md` — documentation conflicts and historical-status distinctions reconciled; D-007 preserved as unresolved.
- M1.3: `docs/technical-architecture-map.md` — public API, contracts, carrier/audit model and composable data flow.
- M1.4: `docs/test-evidence-map.md` — test groups and evidence types, including report-test limits.
- M1.5: `docs/report-pipeline-map.md` — template-copy entry point, shared preparation chain, report-specific paths and customization boundaries.
- M1.6: `docs/material-evidence-register.md` — material claims contrasted with current source/test evidence.
- M1.7: `docs/release-scope-proposal-v0.1.0.md` — proposed package boundary, acceptance gates, known limitations and five decisions for maintainer approval. Proposal is not an approved scope.

## Historical Claude handoff and companion-repository evidence

Read-only review of `maicel1978/hcesfort-project`, branch `maicel1978-patch-1`, found `BITACORA_HCESFORT.md`, `ESTADO_HCESFORT.md`, `INICIO_NUEVA_SESION.md`, `PLAN_HCESFORT.md`, and the 12c.15 specification. These are historical coordination records (latest consolidated status dated 2026-12-03); the current `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md` and this handoff remain operational for the core repository.

The exact 2026-11-21 package handoff is archived in `docs/archive/handoff-2026-11-21.md`. It records:
- A4 was closed; adapter labels and report preparation (12c.14a/b) were incorporated.
- A1–A3 were organized as stage/control comparisons. The adapter stores the 21 A1 stage tables and the six end-of-chain control files; A2 and A3 require local ENGIH microdata for their acceptance tests.
- A4's last documented run on 2026-11-21 passed **53/53** tests at adapter commit `10f77c2`; aggregate results were stored under `acceptance-results/step2/` at `c8fcd78`.
- The archive says both reports were rendered with Quarto on an **invented/synthetic survey** in a container, using a scratch copy of `_inputs.R`. It explicitly leaves rendering and review with real ENGIH microdata to the maintainer. Therefore, a copied message saying the reports were "rendered" must not be interpreted as proof of real-data rendering.
- It recommends that the maintainer review the reports locally and later prepare the 12c.15 errata comparison.

Comparison of adapter commit `10f77c2` to its later `main` commit `ff797b0` shows later additions to report preparation, bilingual resources, metadata and stored acceptance results, but no later changes to the adapter's calculation modules or A4 test source. Comparison of core `main` at `d6d319f` to `desarrollo-v0.1` at the start of M1.7 showed only documentation changes. Thus the A4 historical result may be retained for the unchanged calculation path; do not repeat it solely because a session changed. The new report layer still requires its own real-data render and review.

Important limitation from `docs/design-adapter-engih.md`: A1–A3 reproduce the original analysis at stages; A4 tests correction effects against predeclared expected directions. This supports reproducibility and arithmetic agreement with the previous implementation, **not independent scientific validation of the method**. The design explicitly says no suitable external HCES end-to-end anchor with data, matches and results was found; that broader external validation is deferred.

The maintainer's newly supplied Claude handoff also names manual checks of households **1, 13 and 40** as mandatory independent human verification. This exact check is not yet recorded in the coordination status files; treat it as pending local acceptance evidence, not as completed. Do not request or upload microdata, identifiers or household-level outputs.

## Additional material scope findings

- **Quintile-label conflict:** adapter `main` at `ff797b0` still uses `Quintil de gasto` / `Expenditure quintile` in `inst/report/{es,en}/labels.csv`, and its decisions text repeats that label. Current core D-007 says not to relabel an upstream quintile as expenditure without evidence. The BCRD publication defines published quintiles as current income per capita, but the exact mapping from that published definition to the microdata field `quintil` remains unproven. The release proposal therefore recommends a neutral label ("Quintil suministrado por la encuesta" / "Survey-provided quintile") until direct source evidence exists. This requires maintainer approval before changing the adapter.
- **Errata 12c.15:** `hcesfort-project/docs/SPEC-12C15-TABLA-ERRATAS.md` is a real specification, but the historical status says it is not yet built. It compares original vs corrected aggregates from the private adapter and requires a disclosure review. The proposal keeps it separate from the generic core package and not a core v0.1.0 release gate.
- **Vignettes:** the current core tree tracks `vignettes/getting-started.Rmd`. The two report-related materials and the methodology/conversions material reported by the maintainer have not yet been located/reviewed as source files. M4.2 will classify them after the scope is approved.
- **Known adapter limits:** the approved adapter design leaves E4, E9, E19, E20, E23 and E25 uncorrected in v0.1 and keeps E8 as a sensitivity. These need transparent documentation, not opportunistic scope expansion.

## M1.7 proposal — essential content

The proposal recommends:
1. v0.1.0 is the **generic `hcesfort` core**; `hcesfort.engih2018` remains a separate companion package and real-data integration case.
2. Preserve historical A1–A4 evidence where calculation code is unchanged; do not repeat accepted tests without a trigger.
3. Require the maintainer's local hand-check of households 1, 13 and 40 and real-data rendering/review of both ENGIH reports for acceptance of the ENGIH demonstration.
4. Keep 12c.15 as a separate ENGIH errata deliverable, not part of the core package.
5. Resolve the unsupported expenditure-quintile label with direct evidence or a neutral label, pending maintainer approval.
6. Keep the minimum generic vignette as `getting-started.Rmd`; decide the status of additional materials after inspection.
7. Do not claim external scientific validation or prevalence of inadequacy from apparent-intake screening.

The full proposal lists detailed gates G1–G5, known release blockers and five decisions requested from the maintainer.

## Current roadmap state

- M1.1 — DONE
- M1.2 — DONE
- M1.3 — DONE
- M1.4 — DONE
- M1.5 — DONE
- M1.6 — DONE
- **M1.7 — ACTIVE; proposal submitted, maintainer decision pending**
- M2–M5 — PENDING

No package code, public API, data contract, statistical method, test, report template, vignette or rendered report was modified in this continuation. No tests or Quarto renders were executed.

## Exact next action

**Maintainer decision on `docs/release-scope-proposal-v0.1.0.md`.** Approve, amend or reject the five decisions in section 9 of that proposal. Until then, do not start M2, modify the adapter's quintile labels, build the errata table, edit report templates or reconcile additional vignettes.

## Standing safety and authorization

- Work only on `desarrollo-v0.1`; keep `main` read-only.
- No merges, force pushes, history rewrites or destructive cleanup.
- Keep ENGIH microdata and household-level information in the maintainer's authorized local environment. Public repositories may contain only reviewed, non-identifying aggregates.
- M1.7 is a proposal, not approval of any methodological or public-facing change. The maintainer controls local validation, integration and release.
