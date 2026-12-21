# Handoff

- **Date:** 2026-11-21
- **Model:** Opus 5.5 (A4 closed; 12c.14a and 12c.14b done).
- **Branches:** `claude/awesome-fermi-oxv0vv` in `hcesfort` (docs only)
  and in `hcesfort.engih2018`, both pushed, both from `main`.
- **Environment:** `R CMD INSTALL .` of `hcesfort` first, then of the
  adapter, before its tests and lint.
- **Earlier handoffs:** `git show 363ec93:docs/handoff.md` (the eight
  questions and the findings on the template), `git show
  3be3299:docs/handoff.md`.

## Coverage session (2026-12-21)

The maintainer brought a `covr::report()` of the package: 99.36% (4336 of
4364 relevant lines), 28 lines missed in 13 files, 66 of the 79 files at
100%.

- `docs/coverage.md` (new): what covr measures, how to run it, how to read
  the report, the table of the 28 lines, the workflow from a red line to a
  test, when `# nocov` is honest, and what the number hides.
- `tests/testthat/test-coverage-gaps.R` (new): 15 tests for those 28 lines.
  Sixteen lines are reached through the exported function with the input a
  user can produce; the rest in the helper, where the rule is written,
  because the exported function checks first and never reaches the guard.
- `CLAUDE.md`: `docs/coverage.md` added to "Read before working".
  `.gitignore`: the report folder (`coverage.html`, `lib/`).

**Not verified: the container had no R and no network to install it.**
Every test was written by reading the guard and its fixtures, not by
running it. First step, before anything else:

```r
devtools::test()                                  # FAIL 0 expected
covr::percent_coverage(covr::package_coverage())  # 100 expected
```

If a test fails, the guess that is wrong is the one written in it, not the
package: fix the test to match the code, and say which line moved.

### Maintainer review points

1. The new tests, one file: `testthat::test_file("tests/testthat/test-coverage-gaps.R")`.
2. The report again, to confirm the 28 lines:

   ```r
   cov <- covr::package_coverage(type = "tests")
   covr::percent_coverage(cov)
   as.data.frame(covr::zero_coverage(cov))[, c("filename", "first_line")]
   ```

3. Whether the 90% threshold of `.github/workflows/test-coverage.yaml`
   should go to 95% once the number is verified (`docs/coverage.md`, last
   section).

## Quality review of the reports (2026-12-21)

The maintainer asked for a general quality review of the package, weighted
toward `inst/report/`, the part being edited.

- `docs/review-report-v3.md` (new): scope, method, what holds and the
  evidence, sixteen findings with severity, the six fixed with their test,
  the ten recorded, and the package-wide spot checks (limits, classed
  errors, counts).
- Six defects fixed, each with a test: the method note that named an
  unassessed nutrient as "NA" (RV1); `any(x == "Yes")` over a column that
  can be missing, which stopped the render of D8 (RV2); a section without
  a verdict row that printed nothing (RV3); a `scenarios` table without
  `compliance`, which is optional in the schema, which stopped R3.1
  (RV4); `scales::label_number()` in the axes, a package the DESCRIPTION
  does not declare (RV5); a local `any` shadowing the base function
  (RV6).
- New test: `template_packages()` in `helper-report.R` and the test of
  `test-report-template.R` that every package called from `inst/report/`
  is declared. `R CMD check` cannot see inside `inst/`: `scales` had
  reached the template that way.
- `docs/improvements.md`: the ten open findings (RV7 to RV16) with their
  priority and the task each waits for.

**Not verified: the container had no R.** Every fix was written by reading
the code and its tests; none was executed. First step:

```r
devtools::test()
```

Then the two reports, in both languages, on `hces_example`: RV1 and RV4
are inside a build of the results report, RV2 inside one of the readiness
report.

## Artefacts of a rendered report (2026-12-21)

The maintainer supplied four rendered HTML files (readiness and results, in
English and Spanish, one synthetic run) and asked what else could be
improved, with the rule that only changes known to be safe are applied.

- `docs/proposal-report-artifacts.md` (new): what was measured (473 and
  1419 numeric tokens per pair, identical between languages; 0 of 23 images
  with `alt`; 0 of 36 tables with `<caption>`; 23 of 23 figures printing
  their title twice), the ten findings that survive, and four proposals with
  the exact diff and the verification protocol.
- **A1 and A2 applied** (one commit, revert-ready): `save_figure()` emits
  `<img src=… alt=… style=…>` instead of a Markdown image, so the figure
  title is printed once and the image carries its alternative text;
  `html_attribute()` escapes the title. Three assertions of
  `test-report-exhibits.R` and `test-report-readiness.R` follow the new
  shape. **Not executed** (no R, Quarto or Pandoc here): the four counts of
  the verification protocol decide it — see the document, section 7.
- A3 (number localisation) and A4 (provenance footer) remain proposals:
  the first is a decision on the decimal convention, the second needs three
  decisions of the maintainer.
- One observation of the previous review is retracted: the space before the
  comma in `(choice \`energy_action\` , Table D10)` was an artefact of the
  text extraction, not of `terms.csv`.

**Next step, for the maintainer:** knit one results report in one
language and run the four counts (`<figcaption>` 21 → 0, `alt=` 0 → 21,
`<table>` 25 → 25, `src="data:image/png` 21 → 21). If any of them does not
move as written, `git revert` the commit.

## Maintainer's answers of 2026-11-21 (on the eight questions)

1. No hybrid "original" report: only the corrected one is rendered. The
   comparison with the delivered report comes later as an errata table
   from `acceptance-results/step2/` (roadmap 12c.15).
2. Corrected = the state after the last step of step 2; the E8
   sensitivity as a note in the report, no second render.
3. `min_coverage`, `min_records_used`, `min_linked_share` = 0 (0.9 has
   no source); the coverage shown explicitly (1.91% of the grams without
   a link, without water), said in `decisions.csv`.
4. 500 to 6000 kcal, the original's choice without a published source,
   recorded as such.
5. Region, area and quintile; no province. **The quintile is of
   "______" (income / expenditure) per capita: the blank was not
   filled.**
6. Yes (seven nutrients; iron bioavailability 0.10, sensitivity 0.18).
7. **`GRUPO_REGION` comes as "______": the blank was not filled.**
8. Yes (`engih2018_report()` prepares the folder; Quarto renders).

## What was done (adapter)

1. `64d6491`: label tables `inst/report/{es,en}/labels.csv`.
2. `2ff2591`: `engih2018_report(path, lang)`: the hcesfort template
   with the adapter's `_inputs.R`, `labels.csv`, `decisions.csv` (14
   decisions, both languages) and a note on the E8 sensitivity inserted
   before the appendix of `results.qmd` (fixed figures of
   `step2_e8_palmitate.csv`: 35.6% [34.1, 37.2] to 49.1% [47.5, 50.7]).
   `engih2018_exclude_outliers()`: the template acts on an outlier rule
   through `include`; this sets it for the flagged records, drops
   `outlier` and counts them in the audit log.
   - Choice I made, to confirm: `max_small_cells = 1` (no domain is
     disabled for small cells), by the same rule as answer 3 (the
     template's 0.5 has no source); the presentation standard still
     marks each small cell.
   - Tests: folder, note anchor, outlier exclusion by hand, the intake of
     the report equal to `run_chain()` on the last state of step 2 on the
     invented survey (1e-12), and both reports knit in both languages.
   - Suggests: ggplot2, knitr, rmarkdown, tinytable (only that knit
     test). `check()` 0/0/0; `test()` FAIL 0, PASS 816, SKIP 43; lint
     clean.

## After the answers on 5, 7 and max_small_cells (2026-11-21)

Adapter `ff797b0`: region values as their text (Este, Gran Santo
Domingo, Norte o Cibao, Sur), labels equal to it; "Quintil de gasto" /
"Expenditure quintile", per capita pending the documentation of the ONE
(`decisions.csv`, `data-raw/SOURCES.md`); `max_small_cells = 1`
confirmed. `check()` 0/0/0; `test()` FAIL 0, PASS 822, SKIP 43; lint
clean. Both reports rendered with Quarto (installed in the container)
on the invented survey, with `_inputs.R` patched in a scratch copy only:
`readiness.html` and `results.html` created, the E8 note and the
expenditure quintile in them.

## Exact next step

1. Maintainer: render both reports with the microdata (review point 1),
   and send what fails or reads wrong.
2. Next session (Opus): fix what the render shows; tick 12c.14c and
   12c.14; then 12c.15 (errata table from `acceptance-results/step2/`).

## Recommended model for the next session

**Opus.**

## Maintainer review points

1. **Render both reports with the microdata** (Spanish first):

   ```r
   Sys.setenv(ENGIH2018_DATA = "<folder of the microdata>")
   hcesfort.engih2018::engih2018_report("informe-engih2018", "es")
   # then, in a shell, from informe-engih2018/:
   #   quarto render readiness.qmd
   #   quarto render results.qmd
   ```

2. **The decisions table as the report prints it:**

   ```r
   hcesfort::read_decisions(system.file("report", "es", "decisions.csv",
                                        package = "hcesfort.engih2018"))
   ```

3. **The note of E8 against its source file:**

   ```r
   # in hcesfort.engih2018
   d <- read.csv("acceptance-results/step2/step2_e8_palmitate.csv")
   d[grepl("Energia plausible \\| vitamina_a", d$etapa) &
       d$medida == "pct_inadecuado", ]   # 35.62 -> 49.12
   ```
