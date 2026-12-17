# Test evidence map

**Inspected branch:** `desarrollo-v0.1`  
**Source commit:** `4dc9a4565e822348ee778e11fc61259b7fcdaec4`  
**Purpose:** classify what the current test suite is designed to establish. This is a source inspection, not a test execution report.

## 1. Scope and interpretation

The map is based on the tracked test tree and inspection of representative test sources, helpers, fixtures, reference scripts and report tests at the source commit above.

Evidence categories are not interchangeable:

- **Structure and contracts:** schemas, columns, types, keys, classes, registry membership and output shape.
- **Hand-calculated numerical checks:** expected values independently worked out for small fixtures or published worked examples.
- **Independent implementation comparisons:** comparison with a separate implementation such as functions from the `survey` package.
- **Invariants and metamorphic checks:** properties expected to remain true under row reordering, scaling, boundary changes or equivalent inputs.
- **Error and audit behaviour:** classed conditions, rejected inputs, audit counts, provenance and state preservation.
- **Report behaviour:** generated Markdown, tables, figures, exhibit text, snapshots and (conditionally) rendered HTML.
- **Reference-data integrity:** checksums, schema and internal consistency of transcribed reference tables, plus selected external anchors.

A test can support more than one category. The classification below describes the evidence visible in the test source; it does not claim that the test passed in the current environment.

## 2. Inventory at the inspected commit

The recursive repository tree contains:

- **57** files matching `tests/testthat/test-*.R`;
- **11** test helpers;
- **6** fixture assets under `tests/testthat/fixtures/`;
- **3** snapshot files under `tests/testthat/_snaps/`.

The inventory is structural evidence from Git. It is not a count of executed assertions or passing tests.

## 3. Evidence map by functional area

| Functional area | Principal test files | Main evidence provided |
|---|---|---|
| Schemas, input contracts and validation | `test-hces-schema.R`, `test-schema-engine.R`, `test-validate-standard.R`, `test-validate-user.R`, `test-validate-survey.R`, `test-validate-nutrient-tables.R`, `test-validate-food-groups.R`, `test-nutrients.R`, `test-value-bounds.R`, `test-errors.R`, `test-labels.R` | Required columns, types, keys, allowed values, bounds, cross-table references, table classes, label/decision schemas and classed errors. Includes row/column-order checks and several hand-counted audit results. Mainly structural, contract, error and selected invariant evidence. |
| Table carrier, keys and audit trail | `test-hces-tbl.R`, `test-carrier-key.R`, `test-audit.R`, `test-audit-carrier.R`, `test-audit-summary.R`, `test-feedback-log.R` | Preservation or loss of carrier metadata across table operations, key integrity, audit append/merge/deduplication, audit summaries, external changes and feedback-log contracts. Structural, invariant and error/audit evidence. |
| Unit conversion, linkage and food-data quality | `test-convert-units.R`, `test-check-crosswalk.R`, `test-linkage-ladder.R`, `test-unmatched-foods.R`, `test-missing-values.R`, `test-fill-composition.R`, `test-link-composition.R`, `test-flag-outliers.R`, `test-food-group-intake.R` | Hand-calculated conversions and nutrient amounts; linkage coverage and unmatched records; weighted record/gram shares; missing-value accounting; fill rules; outlier fences; group totals; row-order and scaling invariants. Includes join and argument-error cases. |
| Member-to-household requirements and apparent intake | `test-adult-equivalents.R`, `test-afe-infants.R`, `test-afe-pregnancy.R`, `test-apparent-intake.R` | Hand calculations for adult-female equivalents, infant and pregnancy/lactation energy adjustments, household aggregation, apparent intake, record-use and coverage statuses. Tests age boundaries, scaling, row-order invariance and explicit missing-data behaviour. |
| Unfortified baseline, vehicles and scenarios | `test-unfortified-baseline.R`, `test-vehicle-coverage.R`, `test-apply-scenario.R`, `test-scenario-states.R` | Hand calculations for baseline subtraction/replacement, vehicle quantities, fortifiable amounts and scenario additions; compliance models; state probabilities; audit requirements; monotonicity, bounds and row-order invariants. |
| Nutritional risk screening | `test-inadequacy.R`, `test-above-ul.R`, `test-risk-states.R` | Cut-point and probability calculations, upper-level comparisons for added/total intake, boundary behaviour, coverage gates, risk-state calculations, monotonicity and selected comparisons with `survey::svymean()`. These establish tested software behaviour under stated inputs, not validity of all scientific assumptions. |
| Complex-survey estimation and presentation | `test-estimate.R`, `test-estimate-intervals.R`, `test-estimate-unlinked.R`, `test-korn-graubard.R`, `test-food-group-shares.R`, `test-flag-presentation.R` | Design construction, means/medians/proportions, domain handling, paired differences, ratios, standard errors, degrees of freedom, interval edge cases, effective sample size and presentation flags. Includes manual calculations and comparisons with `survey::svymean()`, `svyciprop()`, `svyratio()`, `svyquantile()` and `svycontrast()`. |
| Readiness assessment and reports | `test-readiness.R`, `test-report-exhibits.R`, `test-report-readiness.R`, `test-report-registry.R`, `test-report-results.R`, `test-report-snapshots.R`, `test-report-template.R` | Readiness inventory/check/verdict rules; exhibit registries, table/figure construction, labels, narrative, disabled sections, bilingual content, template copying and snapshot comparisons. Most tests exercise the knitting/exhibit layer; Quarto HTML rendering is a separate conditional test described below. |
| Reference tables and external anchors | `test-reference-data.R`, `test-reference-helpers.R`, `test-anchors.R` | Reference-table checksums and consistency with shipped data, source/location metadata, selected hand calculations and named external anchors (FAO, IOM, NCHS, WHO). These tests check coded/transcribed values and selected relationships; they do not automatically reopen or re-evaluate source publications. |
| Synthetic examples, end-to-end regression and repository guardrails | `test-example-data.R`, `test-fixture-data.R`, `test-golden-example.R`, `test-size-limits.R` | Synthetic survey characteristics and planted defects; fixture contracts; a complete analytical chain compared with independent golden values; source-size/line-count limits. The size-limit tests are repository guardrails, not evidence of statistical correctness. |

## 4. Stronger numerical evidence and what it covers

### 4.1 Independent golden calculation for the full chain

`data-raw/golden_example.R` states that its expected values are computed without HCESfort functions, using base R and `survey`, from explicitly documented rules. `tests/testthat/test-golden-example.R` runs the package chain and compares named outputs with three CSV fixtures at tolerance `1e-8`:

- `golden-example.csv`: shipped `hces_example`;
- `golden-fixture.csv`: the 40-household fixture;
- `golden-optional.csv`: the fixture with optional columns and a single-PSU stratum.

The compared outputs include AFE totals, estimated-household counts, record-use share, nutrient intake means, vehicle/fortifiable quantities, scenario additions, selected UL counts, inadequacy prevalence and intervals, paired scenario differences, and food-group shares.

This is a meaningful regression anchor because the independent script does not call the package functions for the chain being checked. It is not an independent validation of every possible input or every methodological choice: the script uses the same shipped reference tables and documented analysis assumptions. The script and tests were inspected, not executed in this review.

### 4.2 Independent estimator comparisons and hand calculations

The estimation tests compare selected results with separate `survey` functions, including means, medians, proportions, ratios, contrasts and interval calculations. Other tests work out expected values by hand for small fixtures or reproduce named published examples. These provide stronger numerical evidence than class/shape checks alone, but only for the cases and parameters actually covered.

### 4.3 Invariants and metamorphic checks

Across conversion, baseline, linkage, AFE, intake, scenario, risk and estimation tests, the suite checks properties such as:

- row-order independence;
- expected scaling when quantities or weights are multiplied;
- totals decomposing into baseline plus additions;
- bounds and monotonicity;
- unchanged results under equivalent inputs;
- consistency of aggregated amounts across analysis stages.

These checks help detect internal inconsistencies. An invariant does not by itself prove that the underlying model is scientifically appropriate.

## 5. Reference-data provenance tests

`test-reference-data.R` checks that source CSV files match the MD5 registry, that shipped objects match the verified rows used by the package, and that rows carry source/location information. It also checks selected structural and numerical relationships in nutrient requirements, iron percentiles, energy tables, conversions, WHO flour levels and NCHS presentation thresholds.

The first checks require `data-raw/` and are skipped when that source directory is unavailable (for example, in an installed-package test context). `data-raw/SOURCES.md` documents the publications and page/table locations used to transcribe values. The automated tests verify the repository's files and selected values; they do not fetch the publications or independently confirm every transcription on each run.

## 6. Report-test boundary: knitting is not the same as Quarto rendering

The report tests provide several distinct layers:

1. `test-report-registry.R` statically checks the correspondence between report exhibit registries, builder functions, report calls and appendix tables.
2. `test-report-readiness.R` and `test-report-results.R` use `knit_report()` from `helper-report.R`. That helper invokes `knitr::knit()` on the Quarto source and inspects generated Markdown, tables and figures. It exercises report content and exhibit logic, but it is not the complete Quarto-to-HTML rendering path.
3. `test-report-snapshots.R` snapshots plain-text exhibit output for the two reports in English and Spanish. Its snapshots are of exhibit text, not HTML appearance or layout.
4. `test-report-template.R` contains a separate `quarto render` test for both reports and languages. It is skipped on CRAN and when Quarto or required optional packages are unavailable. Therefore, the existence of this test does not prove that the current CI or local environment executed it.

The helper `skip_if_no_knit()` also skips report-knitting tests on CRAN and when required optional packages are missing. Actual rendering on the agreed real-data workflow remains a separate project acceptance task.

## 7. Limits and items not established by this map

- No test command was run for this map. It classifies source-level test intent and assertions only.
- The historical result of 3,826 passed tests, with no failures, warnings or skips, is recorded in `ROADMAP.md` as maintainer-provided output. It was not independently reproduced or tied here to the inspected HEAD.
- Synthetic fixtures and the golden chain do not establish performance or correctness for every real household survey, adapter, country, domain or data-quality pattern.
- Agreement with another software function is useful cross-checking, but the compared functions can share assumptions or be applied to the same imperfect design inputs.
- Reference-file integrity is not the same as independent source-document verification.
- Passing software tests does not establish scientific validity, suitability of all nutritional assumptions, or external scientific acceptance.
- A test's presence is not evidence that it passed in the current environment.

## 8. Overall assessment

The suite has broad and layered source-level coverage: contracts and errors, audit integrity, hand-calculated examples, invariants, independent estimator comparisons, external anchors, end-to-end golden regression and report-content tests. The strongest numerical evidence is concentrated in selected fixtures and workflows rather than exhaustive coverage of all possible inputs.

This map establishes what the tests are designed to check and where their limits lie. It does not certify the current test status, the complete report-rendering workflow, or scientific validity. Those questions remain for the later verification and report milestones.
