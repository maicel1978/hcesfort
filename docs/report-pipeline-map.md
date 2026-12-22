# Report pipeline map

**Inspected branch:** `desarrollo-v0.1`  
**Source commit:** `15d742fd8bac6ee5866218ae2116a6df0abb4554`  
**Scope:** the two Quarto report templates currently shipped under `inst/report/`. This is a source-level reconstruction, not a rendered-report acceptance review.

## 1. Design purpose and separation

The package contains two complementary reports with different questions:

- **Readiness report (`readiness.qmd`):** can the survey data support the intended analysis, what is currently measurable, and what remains unresolved in the data preparation/linkage process?
- **Results report (`results.qmd`):** what do the household acquisition data show about vehicle coverage, apparent-intake risk, fortification scenarios and food-group contributions, within the sections enabled by the readiness verdict?

This matches the maintainer's recollection of the design agreement with Claude: the first report addresses data preparation/readiness; the second addresses the substantive analysis. The distinction is also consistent with the purpose stated in `R/report-template.R` and the two Quarto templates.

**Important nuance:** readiness is not merely a raw-data cleaning report. When essential inputs are present, its shared chain calculates AFE, converts acquisitions, constructs the unfortified composition baseline, links nutrient composition, derives apparent intake and evaluates linkage/quality. It is therefore a data-readiness and analytical-support assessment built on several core computations. The results report then uses those prepared objects to produce the substantive result exhibits.

The reports are complementary but do not pass an HTML file or a serialized intermediate result from one to the other. Each report independently sources the same `_inputs.R` and reruns the shared `_chain.R`. Rendering them in the same working folder with unchanged inputs and choices is therefore important for consistency.

## 2. Distribution and entry point

### Package source and analyst working copy

The report source files are shipped in `inst/report/`. The public function `use_report_template(path, lang)` in `R/report-template.R`:

1. validates the requested folder and language (`en` or `es`);
2. locates the installed package's `report/` resources using `system.file()`;
3. copies the shared top-level `.R`, `.csv` and `.css` files, plus the selected language folder's files;
4. refuses to overwrite any files already present in the destination.

The function copies a template; it does not render a report. Rendering is performed separately with Quarto (for example, `quarto render readiness.qmd` and `quarto render results.qmd`) from the analyst's working directory. The Quarto files specify HTML output, table of contents, embedded resources and `report.css`; the setup chunks save `sessionInfo()` alongside the output.

This creates two distinct change surfaces:

- **Study-specific customization:** edit the copied working folder. The edits affect that study's reports, not the package's installed template.
- **Package-template change:** edit tracked sources under `inst/report/`. This changes what future users receive from `use_report_template()` and is a package change requiring its own review and tests.

The generated `.html` is an output artifact. Editing only the HTML does not update the source template and the changes are not reliably reproducible on the next render.

## 3. Inputs and configuration

`_inputs.R` is the single survey-entry file shared by both reports. It loads:

- standard survey tables: households, members and acquisitions;
- analysis support tables: unit factors, crosswalk, composition, nutrients, enrichment, vehicles, scenarios and food groups;
- reference data: nutrient requirements, iron requirement distribution, presentation standard and reference energy;
- analyst-defined functions for AFE and unit conversion;
- shared choices and thresholds, including nutrients, domains, equity domains, coverage/record/linkage gates, iron bioavailability, energy plausibility bounds, energy action, scenario compliance model, maximum scenario-state limit and lonely-PSU treatment.

The shipped `_inputs.R` uses `hces_example`, which is synthetic. Its choices are examples, not package defaults or recommendations. The source comments state that the analyst must specify the choices.

The language-specific files provide three distinct kinds of text/configuration:

- `labels.csv`: labels for survey-specific codes and values;
- `decisions.csv`: decisions made with the data and their supporting evidence;
- `terms.csv`: labels for the package's report vocabulary, sentences, headings, notes and formatting terms.

The English and Spanish templates use the same R chunk code; the text and language resources differ.

## 4. Shared preparation and readiness chain

Both Quarto templates source `_inputs.R` followed by `_chain.R`. The latter:

1. checks that all required choices are present and coherent;
2. derives presentation thresholds from the supplied standard;
3. applies the optional vehicle selection and checks that scenarios do not depend on omitted vehicles;
4. builds the variable inventory with `readiness_inventory()`, identifies absent essential inputs and available domains;
5. decides whether the essential inputs are present;
6. if ready, constructs the survey design, computes AFE, converts quantities to grams/day, constructs the unfortified composition baseline, links composition, calculates apparent intake and the linkage ladder;
7. runs `readiness_checks()`, evaluates optional energy plausibility and records the households selected for exclusion from results when `energy_action = "exclude"`;
8. constructs the shared section/domain verdict with `readiness_verdict()`.

If essential inputs are absent, inventory and verdict information can still be produced, but the main analytical chain is not run. Both reports use the same verdict to determine which sections are available nationally and by domain.

**Validation boundary to verify later:** `_chain.R` does not explicitly call `validate_survey()`. The functions called downstream have their own input checks and validators. This source-level observation is not classified as a defect; whether all required survey contracts are adequately covered in this report path belongs in the later core/contract verification (especially M2.2).

## 5. Readiness report pipeline

Files sourced by `inst/report/{en,es}/readiness.qmd`, in order:

1. `_inputs.R`
2. `_chain.R`
3. `_tables.R`
4. `_figures.R`
5. `_exhibits.R`
6. `_readiness.R`
7. `_verdict.R`

The report then calls the exhibit mechanism in this order:

| Report content | Exhibit IDs / logic | Main source |
|---|---|---|
| Verdict matrix and summary | D1 | `_verdict.R` |
| Essential/optional variables | D2 | `_readiness.R` |
| Minimum quantity and quality checks | D3, D3.1 | `_readiness.R` |
| Linkage ladder | D4 | `_readiness.R` |
| Work queue and coverage curve | D5, conditional D6 | `_readiness.R` |
| National stopping rule and unlinked shares by domain | D7, conditional D8 | `_readiness.R` |
| Energy plausibility | D9, or a no-energy sentence | `_readiness.R` and `_chain.R` |
| Decisions made with the data | D10 | `_readiness.R` |
| Inventory appendix | DA1 | `_readiness.R` |

If essential inputs are absent, the template prints the verdict and variable inventory, states which inputs are absent, and exits before later sections. The energy exhibit is national-only in the current template.

## 6. Results report pipeline

Files sourced by `inst/report/{en,es}/results.qmd`, in order:

1. `_inputs.R`
2. `_chain.R`
3. `_tables.R`
4. `_figures.R`
5. `_exhibits.R`
6. `_results.R`
7. `_coverage.R`
8. `_scenarios.R`
9. `_upper.R`

If the shared verdict says the essential inputs are not ready, the report prints the blocking inputs and exits. Otherwise:

| Report content | Exhibit IDs / logic | Main source |
|---|---|---|
| Main findings | R0 | `_results.R` |
| Vehicle coverage, groups and acquired quantity | R1.1–R1.3 | `_coverage.R` |
| No-vehicle share by domain | R1.4, when coverage is enabled | `_coverage.R` |
| Apparent-intake inadequacy nationally and by domain | R2.1–R2.2 | `_results.R` |
| Scenario definitions | R3.1 | `_scenarios.R` |
| Scenario effects against comparators, nationally and by equity domain | R3.2 and R3.4 | `_scenarios.R` |
| Upper-level assessment | R3.3 | `_upper.R` |
| Food-group contribution | R4.1 | `_scenarios.R` |
| Technical note: requirements, presentation standard and iron sensitivity | RT1–RT3 | `_scenarios.R` |

Risk/scenario/coverage/food-group sections are presented only when enabled by the shared verdict. The `energy_action` choice is applied to the analysis objects and described in the report; the code records excluded households in the audit trail while the design is built from the full household frame. The report states method and apparent-intake limitations; interpretation of results remains the analyst's responsibility.

Figures in the results report have corresponding appendix tables by the registry rule. The readiness report does not mark its exhibits for appendix output.

## 7. Shared display and exhibit mechanism

The shared presentation layer is split into:

- `_tables.R`: labels and terms, percent/point scaling, display suppression/marks, interval formatting and HTML table construction with `tinytable`;
- `_figures.R`: shared `ggplot2` figure builders (interval plots, scenario effects, histograms and linkage coverage curves);
- `_exhibits.R`: reads `exhibits.csv`, checks each exhibit, finds its builder, consults the verdict, stores the resulting table/figure, prints title/lead/notes/after-text and writes figure PNG files;
- `exhibits.csv`: maps ID to report, section, body type, builder function, enabling verdict section, repetition pattern and appendix inclusion.

The exhibit mechanism makes the registry a central integration point. A builder must exist in the relevant report script; the ID must have language resources; and a figure/table must be registered and called consistently. The appendix is generated from the exhibits actually shown and marked for appendix inclusion.

## 8. Test correspondence

| Test file | Pipeline stage evidenced |
|---|---|
| `test-report-template.R` | Template copy, refusal to overwrite, valid arguments, public API calls, identical R chunk code across languages and conditional Quarto HTML rendering. |
| `test-report-registry.R` | Exhibit IDs, translated titles, builder existence, calls by the correct report, and results figures having appendix tables. |
| `test-report-readiness.R` | Readiness Markdown, tables, figures, verdicts, threshold logic, missing/optional inputs, energy and bilingual labels. |
| `test-report-results.R` | Results Markdown, exhibits, intervals, labels, domains, presentation flags, scenarios, energy action and UL display. |
| `test-report-snapshots.R` | Snapshot of plain-text exhibit content for each report and language, not of rendered HTML appearance. |

Most report-content tests use `knit_report()` from `helper-report.R`, which copies the template to a temporary directory and runs `knitr::knit()` to inspect Markdown, tables and figures. It does not execute the complete Quarto HTML path. A separate test runs `quarto render` for both reports in English and Spanish, but is skipped on CRAN and when Quarto or optional dependencies are unavailable. Presence of that test is not evidence that a specific CI or local run executed it.

## 9. Boundary with package vignettes and later materials

At the inspected commit, Git tracks one vignette: `vignettes/getting-started.Rmd`. It walks through the package chain from acquisitions to apparent intake, fortification scenarios, inadequacy and estimation; it also explains that these are apparent-intake screening results, not prevalence estimates based on usual intake. It points to `use_report_template()` for generating the readiness/results-shaped reports.

The maintainer reports holding three vignette documents/materials: two follow the readiness/results separation, while a third addresses methodology and conversions. That three-part set has not been inspected or verified in this source review; it is not present as three separate tracked vignette files at this commit. Do not infer their current contents or treat the third vignette's boundary as settled. Compare those materials with the tracked vignette, report templates and actual public functions in a later, bounded review.

The maintainer also holds rendered report outputs and intends to review them closely. The source map does not substitute for that review and does not establish that the current templates have been accepted visually, numerically or scientifically on the real-data workflow.

## 10. Change-safety implications

For study-specific changes, the safer starting point is a copy created by `use_report_template()`:

- edit the copied `_inputs.R`, labels and decisions for the study;
- edit free text/title portions of the copied `.qmd` as intended by the template comments;
- do not edit only the generated HTML when a reproducible source change is required;
- keep the original copy before making broader changes and compare source diffs after each edit;
- render readiness and results from the same folder and inputs.

For package-wide template improvements, change the relevant tracked source under `inst/report/` only after identifying the owning layer and its tests. The code identifies `_tables.R`, `_figures.R` and `_exhibits.R` as intended customization points; other scripts such as `_chain.R` and report-specific builders document stronger do-not-edit boundaries. Changes to `exhibits.csv`, builders, labels or Quarto chunk order can break the registry/report contract even when the R code still parses.

No report source, vignette, rendered output or test was modified during this mapping task.

## 11. Overall assessment

The architecture separates report data/configuration, shared preparation, report-specific calculations, presentation and language resources. The readiness/results distinction is real in the current code, but both reports independently recompute the shared chain. Study-specific customization is separated from package-wide template changes by the copy mechanism, although customization of builders/registry is materially more fragile than editing input choices, labels or explanatory text.

This document records the current source path and its known boundaries. It does not validate the rendered reports, the scientific appropriateness of every analysis choice, real-data reproducibility or the completeness of the maintainer's additional vignette materials.
