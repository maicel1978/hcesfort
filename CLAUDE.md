# CLAUDE.md

> **Authority note (2026-12-30):** `AGENTS.md` governs collaboration and safety; `ROADMAP.md` governs current status; `DECISIONS.md` records approved decisions; `docs/handoff.md` §0 records current state. This file contains provider-specific and historical guidance; if it conflicts with those documents, stop and ask the maintainer.

`hcesfort` is an R package to estimate apparent micronutrient intake and model food fortification scenarios from Household Consumption and Expenditure Surveys (HCES). First case: ENGIH 2018 (Dominican Republic). The generic core is survey-agnostic; survey-specific adapters are separate (D-006, D-010 and D-026).

## Read before working
- `docs/specification.md`: purpose, architecture, principles.
- `docs/analysis-map.md`: mapping from the ENGIH 2018 analysis to the package, with the errors found (E1–E26).
- `ROADMAP.md`: the guide at its top gives the order of work and the current step (`DECISIONS.md` D-018). `docs/roadmap.md` is the older task list, kept as history.
- `docs/improvements.md`: proposals, their status and the decisions taken. It is long: do not read it whole. Read the items and sections that `docs/handoff.md` names (`grep -n` for their ids), and search it before adding an id so that none is repeated.
- `docs/model-routing.md`: which model does which work and when to stop and hand off; `docs/handoff.md` (if present): state left by the previous session, continue from it.
- `docs/coverage.md`: how to run and read a `covr::report()`, and what its missed lines mean; read it before adding tests to raise coverage.
- `docs/review-report-v3.md`: the quality review of `inst/report/` (2026-12-21), with the sixteen findings RV1–RV16, the six fixed and their tests, and the package-wide checks; read it before editing a script of the template, and check `docs/improvements.md` for the open ones.

## Scope of the package
- The core is survey-agnostic: no survey, country, food list or fixed set of nutrients in `R/`. It must adapt to any HCES through tables that satisfy the contracts.
- What is external stays external: no microdata, composition tables, crosswalks, unit catalogues or national standards in this repository. Survey adapters and their data live in companion repositories. The package ships only small generic reference tables with their source, each replaceable by argument, and a synthetic example dataset.
- The package plugs into the ecosystem: tidy tibbles in and out, variance through `survey`/`srvyr`, results ready for `ggplot2`. No plotting or mapping functions are exported.

## Language
Code, identifiers, roxygen documentation, tests, commit messages and docs/ in English. A Spanish version of the main vignette is added in task 12. Talk to the maintainer in Spanish.

Exception (maintainer-approved 2026-12-22): `docs/review-2026-12-21.md` alone is written in Spanish from its translation commit on — the last English version stays in Git history and is not maintained. No other file under `docs/` may be Spanish. The guide at the top of `ROADMAP.md` is also in Spanish, for the maintainer (2026-12-23): keep it short, in plain words, and do not translate it.

## Source of the method
The repository `maicel1978/analisis_ENGIH2018` (branch `main`) is the origin of the method and the validation reference. Its code may be reused. When porting a function: generalise it (no ENGIH variable names or codes in the core), add tests, and state the source script and function in the commit message (`Ported from scripts/05_ingesta_micronutrientes.R::estimar()`).

Known errors of the original analysis are not ported: they are fixed and recorded in `NEWS.md`. Example: the food-group shares were computed with the composition of enriched foods (US-style enriched rice and pasta), not with the unfortified baseline.

## Defensive programming (mandatory)
- **Data contracts.** The standard tables (`households`, `members`, `acquisitions`, composition, scenarios) have a documented schema. Every core function validates its input first: columns, types, units, unique keys, plausible ranges.
- **Classed errors.** `rlang::abort()` (or `cli::cli_abort()`) with a package class (`hcesfort_error_schema`, `hcesfort_error_join`, `hcesfort_error_units`, …) and a message stating what failed, where, and how to fix it.
- **Checked joins.** Every join declares its expected cardinality and fails otherwise (`dplyr::join_by()` with `relationship =` and `unmatched =`, or an explicit check). Records are never dropped or duplicated silently.
- **Nothing silent.** No implicit `na.rm = TRUE`, no unreported filters. Every exclusion (records without composition, outliers, households without intake) is counted in an audit log returned with the result.
- **Explicit units.** Column names carry the unit (`iron_mg`, `folate_ug_dfe`, `qty_g`). No implicit conversions.
- **Reproducibility.** Files registered by the package or by an adapter (microdata, reference tables in `data-raw/`) are verified by md5; the check is available, and optional, for the user's own files. Reference values carry their source.
- **Detect, then decide.** Flags (outliers, implausible energy, stored purchases) are computed by one step and acted on by another, explicit one. No threshold is a hidden default.

## Size and verification (against hallucination)
- Functions of at most 40 lines of body (roxygen and blank lines not counted); files in `R/` of at most 300. Split anything larger. The limits are enforced by a linter or a test, not by eye.
- A commit changes at most 300 lines of code (tests, docs, generated files and reference tables entered in `data-raw/` excluded). Large tasks are split into several commits.
- Never claim something works without running it: every claim is backed by a test or by the output of `devtools::test()` / `devtools::check()`.
- Never call a function from another package without checking that it exists and how it is called (`?pkg::fun`, or by running it).
- Every reference value or citation has a verifiable source. If it cannot be verified, write `# SOURCE PENDING` and say so. Never invent it.

## Verification against independent references
- Every estimator is tested against a direct computation with the reference implementation (`survey::svymean`, `survey::svyciprop`, `survey::svyquantile`) on a small hand-built design; results must agree to 1e-8.
- Every core function has at least one invariant test, for example: scaling all quantities by k scales intake by k; adding a fortificant never lowers intake; the reference woman has exactly 1 AFE; the proportion below the requirement never increases when the requirement decreases; results do not depend on row order.
- Reference values (task 4) are taken only from the parameter files in analisis_ENGIH2018/data/raw/ or from a document opened in the session. `data-raw/SOURCES.md` lists each value with document, table or page, and status (`verified` or `pending`). The maintainer checks the pending ones.

## Maintainer review points
At the end of each task, `docs/handoff.md` lists up to three things the maintainer should check by hand, each with the R code to do it.

## Chat economy
Keep chat replies short: what was done, what comes next, questions. Details go in files and commit messages.

## Questions
On any doubt about method, data or scope: stop and ask. Ask all questions at once, numbered, each with the recommended option and why. Never choose an interpretation silently. While waiting, continue with work that does not depend on the answer.

## Self-review at the end of each task
Before the last commit of a task, review the work as an rOpenSci reviewer would: correctness, edge cases, error messages, naming, duplication, dependencies, performance. Fix what is in scope. Record the rest in `docs/improvements.md` with a priority (high, medium, low) and the roadmap task where it would fit.

## Quality
- Standard package layout: `R/`, `tests/testthat/` (edition 3), roxygen2 with markdown, `data-raw/`, `vignettes/`.
- Minimal dependencies. Imports: dplyr, tidyr, rlang, cli, survey, srvyr (plus base `stats`, `tools`, `utils`). Suggests: testthat, knitr, rmarkdown, withr, ggplot2 (vignettes only). Justify any other in the commit message.
- Tests: each function with normal, edge and error cases (assert the error class). Coverage ≥ 90%.
- While working: `devtools::test(filter = "<file>")` for the files touched. Before each commit: `devtools::document()`, the full `devtools::test()` and lint of the changed files. At the end of each task (once): `devtools::check()` with 0 errors, 0 warnings, 0 notes, and `lintr::lint_package()` clean. Commits that change only `docs/` need no test run. CI enforces the same and decides.
- Long documents (`docs/review-*.md`, `docs/design-*.md`, `docs/improvements.md`): read only the sections the handoff names.
- Style: tidyverse style guide; `snake_case`; exported functions prefixed only when needed to avoid clashes.

## Non-negotiable rules
- No microdata in the repository: not in tests, examples or vignettes. `data-raw/private/` is in `.gitignore`.
- Tests use minimal hand-built households, documented as test fixtures, with the expected result computed by hand inside the test.
- The acceptance test lives in the companion repository of the ENGIH 2018 adapter and runs only locally, with the microdata. Step 1 reproduces `data/auditoria/cifras_control/` of `analisis_ENGIH2018` with the original choices as explicit options (tolerance 1e-6); step 2 corrects each erroneous default and records old and new figures in `NEWS.md`.
- No figure, regulatory level or requirement from memory.
- No personal names in code or documentation, except the authors in `DESCRIPTION`.
