# HCESfort — decision and design-principles log

This is the canonical repository record for approved decisions **and durable design principles** that govern scope, architecture, interpretation and collaboration. It is not a transcript or a proposal register. Record only principles/decisions that must remain valid across tasks and sessions, with status, rationale, evidence and limits.

## How to interpret entries

- **Approved decision:** a choice made by the maintainer that governs future work.
- **Approved design principle:** a durable criterion that guides implementation and interpretation, but does not assert that the current code already complies.
- **Unresolved:** a question or semantic interpretation deliberately left open; it must not be silently treated as settled.

An approved principle is not proof of implementation. Verify current code, tests and outputs separately. Recommendations and hypotheses do not become approved entries without maintainer agreement.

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

## D-012 — Temporarily prioritise the Quarto report review before M2.2

- **Date:** 2026-12-16
- **Decision:** at the maintainer's direction, pause M2.2 and open a dedicated, deliberate review-and-consolidation stage for the existing readiness and results Quarto reports before resuming the core-verification sequence.
- **Status:** approved by maintainer on 2026-12-16.
- **Reason:** the reports are potential foundations for HCESfort's user documentation and vignettes. Their analytical structure, terminology, conventions, methodological explanations, presentation and maintainability require substantive debate; this is not a quick visual check or a task to perform lightly.
- **Scope:** first collect the maintainer's pre-existing observations, doubts, conventions and suggestions; then reconstruct the source/file structure and report pipelines; review current rendered artifacts; teach safe local editing on copies; record decisions and accepted changes. Claude may be used as a discussion/contrast partner through material the maintainer supplies, while the maintainer retains final authority.
- **Initial sequencing at approval (2026-12-16):** M3.0 was the first active task; M2.2 was paused, not cancelled, and remained the next core task after the report-review stage. Subsequent task-status changes are recorded in `ROADMAP.md`; this decision establishes the report-first ordering, not a permanent M3.0 status.
- **Constraints:** do not modify package code, scientific methods, public APIs, data contracts or live report templates as part of the initial deliberation. Do not rerender merely to duplicate the reported ENGIH real-data rendering. Do not request or transfer household-level ENGIH microdata. Work with copies for any editing exercise and obtain task-specific approval before changes to project sources.
- **Evidence:** maintainer instruction in the 2026-12-16 continuity session; updated roadmap and `docs/report-review-charter.md`.


## D-013 — Variable availability and progressive analytical scope

- **Date:** 2026-12-18
- **Type:** approved design principle.
- **Decision/principle:** HCESfort must be understood and evaluated against surveys with variable information availability. The absence of a variable or domain must not automatically prevent analyses that remain valid with the available essential inputs. Analytical scope should degrade progressively: missing information may disable only the calculations or disaggregations that depend on it, while preserving national or other independent results when their requirements are met.
- **Required distinctions:**
  1. **Essential inputs:** required for a particular calculation or result.
  2. **Domain/disaggregation variables:** enable regional, rural/urban, quintile or other subgroup analyses; their absence should not by itself invalidate a national result.
  3. **Complementary inputs:** enrich interpretation or enable additional outputs without being prerequisites for unrelated results.
  4. **Availability states:** distinguish a missing column, a present column with all values missing, and a present column with partial missingness. Do not treat these states as equivalent.
  5. **Effective populations and denominators:** make clear which records/households contribute to each estimate, how missing values affect the denominator, and what coverage limitations follow.
- **Integrity constraint:** preserve the distinction between observed data, derived classifications, assumptions and unknown values. Do not silently impute, recode, filter or exclude records. Any assumption introduced by the user, adapter or analysis must be explicit, traceable and open to independent review.
- **Recovery and bias:** seek the greatest defensible recovery of usable records/households without introducing selection bias. Where recovery is partial, quantify what is included and excluded and assess whether the retained subset differs in ways that may affect results. Do not equate a larger recovered sample with unbiased recovery.
- **Status and evidence boundary:** approved by the maintainer in the continuity discussion on 2026-12-18. This is a governing design principle, **not a finding that every current core function, adapter or report already implements it**. M3.2 must establish actual behavior from code and evidence. Do not change core functions or methods merely to force conformance during the current reconstruction.
- **Scope constraint:** first identify what the existing implementation already supports and what the current workflow exposes. Do not design or implement new mechanisms until the current behavior and any genuine gap are understood and separately approved.


## D-014 — Bilingual parity of report architecture and content

- **Date:** 2026-12-19
- **Type:** approved design principle.
- **Decision/principle:** the English and Spanish report versions must provide equivalent structure and capabilities for publication: matching sections, tables, figures and report components; equivalent coverage and coherent mapping of language resources; and semantically equivalent methodological explanations, caveats and decision disclosures. When the same analysis is rendered in both languages, both reports must represent the same data, configuration and results. Natural, idiomatic wording is required; literal word-for-word translation is not.
- **Evidence:** maintainer instruction in the 2026-12-19 HCESfort continuity discussion, recorded in `docs/report-review-notes.md` §31.
- **Boundary:** the existing English synthetic-example reports are not English renderings of ENGIH 2018 and cannot establish numerical equivalence with the Spanish ENGIH reports. A same-analysis bilingual rendering check remains a publication-stage verification item. This principle does not authorize unreviewed changes to templates, methods, APIs, contracts or adapters.
- **Status:** approved by maintainer.

## D-015 — The section labels of the verdict are the headings of the results report

- **Date:** 2026-12-21
- **Type:** approved design principle.
- **Decision/principle:** each label of the `section` family of `inst/report/en/terms.csv` and `inst/report/es/terms.csv` is literally a heading — section or subsection — that `inst/report/<lang>/results.qmd` gives to that section. (Subsection level added 2026-12-21 for `quantity`, below.) The verdict table of the readiness report is headed "Section of the results report": its rows name what the reader will find in the other report, so a row that is not a heading there points at nothing. Renaming a section therefore takes both edits in the same commit — the row of `terms.csv` and the heading of `results.qmd` — and, because the reader sees it, an accepted snapshot.
- **Evidence:** `R/readiness-map.R` (`readiness_sections()`, the five keys and the order of the table); the `section` rows of both `terms.csv` (lines 88–92); the headings of `results.qmd`; commit `57924d9`, which aligned `risk` ("Risk of inadequate apparent intake" to "Inadequate apparent intake"), leaving four of the five rows equal to their heading.
- **Named, not hidden — resolved 2026-12-21:** `quantity` ("Quantity among acquirers" / "Cantidad entre quienes adquieren") is a section of the verdict whose only exhibit, R1.3 (median quantity among acquirers), sits under Coverage. On 2026-12-21 the maintainer decided (review sheet §9, option B refined) to title it as a **subsection inside Coverage** in both languages, keeping its label verbatim — no renumbering, no snapshot change — and to keep the guard test's exception list empty by reading subsection headings too. Removing `quantity` from the verdict was considered and **deferred until after v0.1.0**: the maintainer judges that eliminating it mid-way risks breaking the package for a coherence gain that does not justify it now, and any scientific restructuring of the results report (including how its many tables and appendices are ordered) is a separate, later decision. Until then the verdict announces five sections and the results report titles four sections plus this subsection.
- **Also applied the same day, as an editorial convention rather than a separate decision:** the four templates open with a visible paragraph naming the other report and what it answers (commit `57924d9`). Before, that dependency was written only in an HTML comment that never reached the reader.
- **Boundary:** this principle governs labels and headings. It does not authorize reordering the sections of either report, renumbering the exhibit identifiers, or changing their content; those require their own decision.
- **Status:** approved by the maintainer on 2026-12-22 ("Quiero que las secciones se llamen siempre igual en los dos informes"; T10, review sheet §11). Proposed by the assistant on 2026-12-21; `quantity` resolved the same day as above (subsection heading, review sheet §9). In the same answer the maintainer asked whether the five names are the most precise ones and announced a glossary: the glossary is P255 in `docs/improvements.md`.
- **Names changed under this principle, 2026-12-22:** the maintainer liked the names proposed and authorised them if safe ("si es facil es mejor asi que sea ese nombre en espaol e inles"). `coverage`: "Coverage of the fortification vehicles" / "Cobertura de los vehículos de fortificación". `quantity`: "Quantity of the vehicle among the households that acquire it" / "Cantidad del vehículo en los hogares que lo adquieren" (this replaces the label kept verbatim on 2026-12-21, above). `food_groups`: "Contribution of each food group to apparent intake" / "Aporte de cada grupo de alimentos a la ingesta aparente". `risk` and `scenarios` keep theirs. Text only: no key, number, exhibit, title of a table or figure, or order changes; it is a bounded exception to the template freeze of `docs/handoff.md` §0.

## D-016 — The report template is one route to a report, not the only one

- **Date:** 2026-12-21
- **Type:** approved scope principle.
- **Decision/principle:** `use_report_template()` copies a working example, not a
  requirement. A user may build a report of their own from the outputs of the
  package, and the package must not assume that the template is the route.
  Everything a report needs should therefore be reachable through the API, as
  data: the five section keys in their canonical order, whether each is enabled
  and why (`readiness_verdict()`), the exhibit registry and the vocabulary labels
  of a language.
- **What already holds:** `R/readiness-verdict.R` builds from
  `readiness_sections()`, so the keys, their order, `enabled`, `reason` and
  `detail` are exported. A user who writes their own document can drive the
  decision of what to show without copying anything.
- **Named, not hidden:** the exhibit registry and the labels are reachable only
  as files inside a copied template. `inst/report/_exhibits.R` line 18 reads
  `exhibits.csv` with a relative path, so it works only in a copy, and no
  exported accessor exists for `exhibits.csv` or for
  `inst/report/<lang>/terms.csv`. The gap is real and it is recorded, not
  patched: a user assembling their own report has to rebuild by hand the map
  from section key to exhibit.
- **Consequence for the tests:** the coherence test between the shipped
  `terms.csv` and the shipped `results.qmd` (`tests/testthat/test-report-headings.R`)
  is a regression test of the shipped example. It states its scope in its own
  header and does not bind a user's own document.
- **Boundary:** this principle records a direction and names a gap. It does not
  authorise a second template, a report engine, a new export or a change of the
  public API before M4, and it changes no behaviour today.
- **Status:** approved by the maintainer on 2026-12-22 ("sí"; T10, review sheet
  §11). Proposed by the assistant on 2026-12-21, in the maintainer's words
  of that date ("el paquete se puede usar no solo a partir de las plantillas
  copiadas; eso se usa pero no es la única vía"). The gap named above stays
  open: approving the principle does not schedule the accessors.

## D-017 — Risk-tiered review gates replace universal blocking

- **Date:** 2026-12-21
- **Type:** working-method principle.
- **Decision/principle:** review gates are tiered by risk. **Tier A** — blocking dossier, maintainer verdict before the next section opens — for decisions that change numbers, methods or API, reader-facing template defaults, or irreversibly freeze scope. **Tier B** — batched approval — for tests, vocabulary and documentation whose claim is asserted by a named test and a green suite. **Tier C** — mechanical — closes on green CI plus the shown diff, with the maintainer's merge as the approval. Until a task is classified it is treated as Tier A. Evidence replaces prose: required CI checks are the evidence, and the review sheet is frozen as a historical log once its register clears.
- **Tracking mechanism (requested by the maintainer, 2026-12-21):** `docs/review-2026-12-21.md` carries a **Tracking:** line under every section heading — state, tier, last update, next step — updated in the same turn the state changes, and every working-session reply names the section being discussed, so both parties always know what is on the table.
- **Evidence:** `docs/review-2026-12-21.md` §6.1 (critique of the flow) and §7 (classification of T3–T14, plain-words summary, inputs only the maintainer can supply); `ROADMAP.md` milestones M0–M5 as the standard skeleton this feeds.
- **Boundary:** this decision approves the classification and this record only. It does not approve any Tier A answer (the `quantity` decision, the truth of the reference entries, the verdicts on D-015/D-016, keeping or deleting `docs/spec-not-assessable.md`), changes no code, number or report text, and publishes nothing. The template and code stay frozen until the microdata comparison in `docs/handoff.md` §0 exists.
- **Status:** adopted by the maintainer on 2026-12-21 ("lo haremos así"; batch approval after the plain-words summary in the review sheet §7). The classification of T3–T14 is approved in the same batch; the individual task verdicts remain pending per tier.

## D-018 — One sequence of five steps, and only the maintainer closes a step

- **Date:** 2026-12-23
- **Type:** working-method decision; changes the order of the milestones.
- **Decision/principle:** the work follows five steps: (1) finish the two reports; (2) document the package, which is also how the maintainer comes to understand it; (3) try to break it, including a check of the calculations that does not use the package; (4) close the first version and build the website; (5) rOpenSci, then CRAN, then the paper. The guide at the top of `ROADMAP.md` is the single statement of this order.
- **Rules:** one task at a time; a task ends only when the maintainer says so; a defect is fixed and a new idea is recorded for the next version; when talking to him, things are named by what they are, not by their code.
- **What changes:** M4 (documentation) now comes before M2 (verification of the calculations), and the website moves from v1.0 to step 4. This replaces the return to M2.2 set by D-012, the order of `docs/recovery-map.md` §6 and that of `docs/roadmap.md`.
- **Known risk and its mitigation:** documenting before verifying may explain a wrong calculation. Each calculation explained in step 2 therefore carries a small example that can be checked by hand.
- **Boundary:** approves an order and rules of work. It changes no code, number, method or report text. The reviewer's proposals in the guide are not approved by this entry.
- **Status:** approved by the maintainer on 2026-12-23 ("si, ese flujo me sirve"). The order was superseded the same day by D-020; the rules stay.

## D-019 — Version 0.1.0 does not need ENGIH reports in any language

- **Date:** 2026-12-23
- **Type:** scope decision.
- **Decision/principle:** the package ships report templates in Spanish and in English, checked on its example data. Reports of ENGIH 2018, in either language, are not a condition for publishing `hcesfort` 0.1.0.
- **What changes:** the check of the same ENGIH analysis in both languages, which D-014 left for the publication stage, no longer applies to 0.1.0. The equivalence of the two templates required by D-014 stays. This completes D-010, which already kept the ENGIH adapter separate.
- **What does not change:** the ENGIH reports he is reading remain his way of reviewing the templates, and the manual checks of households 1, 13 and 40 required by D-010 remain pending.
- **Status:** decided by the maintainer on 2026-12-23 ("para el paquete no hace falta tener informes de ENGIH en español o inglés"; spelling corrected).

## D-020 — Four steps to version 0.1.0, with the website and the identity inside it

- **Date:** 2026-12-23
- **Type:** working-method and scope decision; supersedes the order of D-018.
- **Decision/principle:** (1) templates, in one go: the wording recorded in `docs/report-review-notes.md` on 2026-12-19 and the two defects of `docs/spec-not-assessable.md` (RV1, RV2) are applied together and he reads the result once; (2) one household from start to finish, every calculation by hand, first in the example and then in his households 1, 13 and 40; (3) tell it: README in Spanish and in English, two guides, website, logo and icons; (4) test hard and publish 0.1.0 as experimental, with its limits written and `main` up to date.
- **What changes:** the calculations are verified while they are explained, before the README is written. The website, the logo and the icons are part of 0.1.0. Outside testers, the CRAN email, rOpenSci, CRAN and the paper come after it.
- **What does not change:** the rules of D-018: one task at a time, only he closes a step, a test is never edited to let a change pass. Step 2 is never skipped.
- **Boundary:** authorises the changes of step 1. It approves no change of a calculation and publishes nothing.
- **Correction (2026-12-23):** this entry said that the wording was approved. An agent had written that; the notes quote the maintainer accepting the idea of some texts, never their final wording. Each text counts as approved only after he has read it and said yes.
- **Status:** approved by the maintainer on 2026-12-23 ("lo apruebo, pero con toda la pacotilla, sitio web, iconos, todo lo que [lleva] un paquete de altura, de calidad").

## D-021 — The core is frozen, and nothing changes without his explicit yes

- **Date:** 2026-12-24
- **Type:** working-method decision; replaces the standing authorization of `START-HERE.md` and `AGENTS.md`.
- **Rules:**
  1. **Core frozen.** `R/`, `data/`, `data-raw/` and the calculation tests are not touched without an error shown with numbers and his yes to that change.
  2. **Permission first.** In every other file he sees the exact text, before and after, and says yes. A note that says "approved" is not permission: his own words are quoted, with the date.
  3. **Tests always.** After any change of code, templates, data or tests, the full suite and the GitHub checks run. The change is not finished until their result has been seen. What was not run is said.
  4. **No test is changed for convenience.** If a test fails, stop and show him. If an accepted text forces a change in a test that compares that text, he sees those lines too and says yes. A test that compares numbers is not adjusted to a change.
  5. **What only "could happen" is written down, not fixed.**
- **Status:** approved by the maintainer on 2026-12-24, answering the numbered list of changes: "permiso para todos, hazlo". The list was numbers 1 to 46, with 30 reworded and without 8, 29 and 36.

## D-022 — The example gains households that no vehicle reaches

- **Date:** 2026-12-24
- **Type:** exception to rule 1 of D-021, for `hces_example` only.
- **Error shown:** the exhibit "Households that acquire no vehicle" read 0% in every group but one or two. The 26 households with a short food list (V-D20) hold so little energy that the plausible range leaves 24 of them out of the results.
- **Decision:** 33 more households live on plantain, cassava and beans and buy no vehicle. They are likelier in rural areas, in the south and at low wealth. The 26 stay, and no record of any other household changes.
- **Boundary:** no function, no contract and no other data table changes. The stored results of the example are computed again by the independent script `data-raw/golden_example.R`; those of the 40-household fixture do not move.
- **Found by the tests:** with three times as much beans, one household of plausible energy passed the iron upper level. The example was corrected (two and a half times), not the test.
- **Tests changed, seen by him first:** the bound on households without vehicle in `test-example-data.R` goes from 2% to 4% of the sample; the test of the presentation standard in `test-report-results.R` prepares its own group at exactly 0%, which the old example gave by chance. What each test requires is the same otherwise.
- **Status:** approved by the maintainer on 2026-12-24 ("permiso para todos, hazlo"), with the numbers before and after in front of him; the two test lines, on the same day, by his answers "Sí, cambia esa línea" and "Sí, añade ese caso a la prueba".

## D-023 — Step 2 is split: the example household now, ENGIH households 1, 13 and 40 in step 4

- **Date:** 2026-12-25, closed 2026-12-26.
- **Type:** scope decision; refines D-020 step 2 without removing it.
- **Decision/principle:** (a) one household of `hces_example` (household 416) calculated by hand by the maintainer first; (b) his ENGIH households 1, 13 and 40 are calculated by hand in step 4, as a gate before publishing 0.1.0.
- **What changes:** the order inside step 2. The manual check is not dropped: part (a) is done and part (b) blocks publication.
- **Result of (a):** household 416 (15 records) recalculated by the maintainer in his own workbook matches the package: household energy 3390.3197 kcal/day and iron 16.581479 mg/day; per adult female equivalent 1814.250392 kcal and 8.873191 mg, with AFE 1.86871651.
- **What does not change:** the manual household checks of D-010 and D-019 (part b); the core freeze (D-021).
- **Status:** option (a) chosen by the maintainer on 2026-12-25 ("hago tu sugerencia, que es a"); part (a) closed on 2026-12-26 ("ok, terminamos, seguimos").

## D-024 — Before publishing 0.1.0, three checks must pass

- **Date:** 2026-12-26.
- **Type:** scope decision; publication gate for step 4 (D-020).
- **Decision/principle:** the 0.1.0 release is not published until three checks pass: (1) the worked example of the step-3 guides is household 416 of `hces_example`, recalculated by hand by the maintainer in his own workbook and matching the package (D-023, part a); (2) his ENGIH households 1, 13 and 40 calculated by hand by him (D-023, part b); (3) the population estimates on the example checked against `survey` and published tables in step 4, not by hand in a spreadsheet.
- **What changes:** step 4 gains an explicit pre-publication gate. The "experimental" label of 0.1.0 does not waive these checks.
- **What does not change:** the core freeze (D-021); D-023; and the step-4 duty to write the package limits before publishing (D-020).
- **Status:** proposed by the agent and accepted in principle by the maintainer on 2026-12-26 ("si"); this entry is written only after he approves this exact text.

## D-025 — Correction to D-023: household 416 iron is baseline, not raw composition

- **Date:** 2026-12-26.
- **Type:** correction; D-023 is not rewritten.
- **Finding:** the step-2 workbook and sealed envelope used the raw composition values (pasta C04, enriched: iron 3.3 mg/100g). The package chain links to the unfortified baseline (pasta iron 1.2 mg/100g), so household 416 on the baseline is 15.741480 mg/day of iron (8.423685 mg per AFE), not 16.581479 (8.873191) as recorded in D-023. Energy is unchanged (371 kcal/100g in both), so 3390.3197 kcal/day and 1814.250392 kcal per AFE stand.
- **What changes:** D-023's iron figures are raw-composition sums; the README household-416 claim is qualified to energy. The guides cite only household 416 energy and are unaffected. No package code changes: baseline linking is by design, and scenarios add enrichment back.
- **Status:** proposed after the step-3 critical review; written only after the maintainer approves this exact text.

## D-026 — ENGIH adapter and manual checks are not first-version gates

- **Date:** 2026-12-30.
- **Decision:** the ENGIH 2018 adapter has served as an integration demonstration and is separate from the generic `hcesfort` package. It is not required for, and does not block, the first version. The maintainer's manual checks of ENGIH households 1, 13 and 40 remain later review work and do not block the first version.
- **What changes:** conflicting pre-publication gate language in D-023/D-024 and the scope proposal is superseded for the first version. This does not mark those checks complete, authorize adapter or core changes, or delete historical evidence.
- **Status:** maintainer instruction on 2026-12-30; documentation only.

## D-027 — Branch, release and site policy

- **Date:** 2026-12-30.
- **Decision:** use one active development branch. `revision-v0.1` will be the release candidate immediately before `main`, created from the reviewed commit with all files required to install and test the package. `main` remains the last published version until checks pass and the maintainer approves integration; the `v0.1.0` tag identifies the published commit. Later work uses a new development branch.
- **Site:** build the pkgdown site from the release commit in a clean environment and deploy only with maintainer approval. GitHub Pages is the existing option; Netlify is an alternative. Do not build over the local `site/` directory. Review the current automatic deployment workflow before use.
- **Status:** maintainer-approved policy on 2026-12-30; no branch creation, merge, deployment or release was performed by this entry.

## D-028 — Specification-driven development and agent handoff

- **Date:** 2026-12-30.
- **Decision:** work is guided by `docs/specification.md` as the technical reference, `AGENTS.md` for collaboration and safety, `ROADMAP.md` for the active task, `DECISIONS.md` for approved decisions, and `docs/handoff.md` §0 for the current state. Use one active task and one designated writer; show exact text and diff and obtain maintainer approval before edits; default to read-only inspection; create a checkpoint at every agent, model or session transition; never create parallel handoffs.
- **Supersedes:** conflicting branch instructions in `START-HERE.md`, `AGENTS.md` and `ROADMAP.md`, and any specification language that makes the ENGIH adapter/manual checks or automatic site deployment a first-version gate.
- **Status:** maintainer-approved policy on 2026-12-30; documentation only.
