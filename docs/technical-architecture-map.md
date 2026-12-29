# HCESfort — technical architecture map

**Branch inspected:** `desarrollo-v0.1`  
**Source revision:** `1de8119ff6cdbeb338d1bd50601958ab211b0c51`  
**Scope:** M1.3 — architecture reconstructed from package source, `DESCRIPTION`, `NAMESPACE` and the maintainer-provided `R/` inventory. This is a structural map, not a scientific validation.

## 1. Architectural shape

HCESfort is a composable R package, not a single end-to-end runner. Its public functions expose discrete preparation, calculation, risk and estimation stages. The caller or a survey-specific adapter prepares the input tables and invokes the stages in a compatible order.

The package core is survey-agnostic: it accepts tables that satisfy package data contracts. Survey-specific parsing, source dictionaries, variable construction and upstream decisions remain with the adapter/source owner unless a demonstrated core contract requires otherwise (D-006).

## 2. Public API by responsibility

The exported API in `NAMESPACE` groups into these functional areas:

- **Contracts and validation:** `hces_schema()`, `validate_survey()`, `validate_households()`, `validate_members()`, `validate_acquisitions()`, and validators for unit factors, crosswalks, composition, enrichment, food groups, scenarios, vehicles and related inputs.
- **Nutrient and reference setup:** `nutrient_registry()`, `reference_energy()`, `who2009_levels()`, `label_codes()`, `read_labels()`, `read_decisions()`.
- **Food-data preparation:** `convert_units()`, `check_crosswalk()`, `linkage_ladder()`, `unmatched_foods()`, `link_composition()`, `fill_composition()`, `convert_units()`, `adult_equivalents()`, `flag_outliers()` and related food-group/quality functions.
- **Baseline and fortification:** `unfortified_baseline()`, `vehicle_coverage()`, `apply_scenario()`, and vehicle-use functions.
- **Nutritional risk:** `inadequacy()` and `above_ul()`.
- **Complex-survey estimation:** `as_hces_design()`, `estimate_households()`, `estimate_difference()`, `estimate_unlinked()` and related estimation functions.
- **Audit and recovery:** `audit_log()`, `audit_summary()`, `audit_record()`, `restore_audit()`.
- **Readiness/report support:** readiness checks, inventory and verdict functions, plus `use_report_template()`.

This grouping describes public responsibilities; it does not assert that every analysis must call every exported function.

## 3. Input contracts and validation

The schema engine is implemented in `R/schema-engine.R`. A schema records the table name, key and per-column metadata: type, required status, missing-value allowance, bounds/vocabulary and description. `hces_schema()` exposes these contracts.

- `R/schema-standard.R` defines the core survey tables: households, members and acquisitions.
- `R/schema-user.R` defines user-supplied tables such as unit factors, crosswalk, composition, enrichment, vehicles, food groups and scenarios.
- `R/schema-reference.R` defines reference-table contracts used by adult-equivalent calculations.
- `R/validate-standard.R` and `R/validate-user.R` apply schema and table-specific checks.
- `R/validate-survey.R` validates households, members and acquisitions together and checks household references across tables.

The common schema checks cover data-frame shape, required columns, column types, key completeness/uniqueness and value constraints. Cross-table validators add referential checks and domain-specific rules. Validation starts or continues audit history rather than returning only a bare checked data frame.

## 4. Table carrier and audit architecture

`R/hces-tbl.R` defines the internal `hces_tbl` carrier. A returned table is a tibble subclass with a domain class (for example `hces_grams`, `hces_nutrient_content` or `hces_intake`) and attributes holding:

- the audit log;
- the row-key columns and row count used to detect key loss or row multiplication;
- the nutrient registry where applicable.

Functions that consume a prior HCESfort result use `require_hces()` and related checks to verify the expected class, audit presence and key integrity. `restore_audit()` is an explicit recovery mechanism when an intervening operation has stripped the carrier metadata, subject to key checks.

`R/audit.R` creates, appends and combines chronological audit rows. `R/audit-summary.R` provides user-facing summaries and allows adapters/users to record upstream operations. Audit rows distinguish inputs, exclusions, flags, fills, notes and external changes. The audit is propagated and merged across branches so shared upstream steps are not blindly duplicated.

## 5. Main analytical data flow

The package exposes composable stages. A typical workflow reconstructed from the function contracts is:

1. **Validate survey inputs:** `validate_survey()` checks households, members and acquisitions and their household references.
2. **Prepare reference and food inputs:** define the nutrient registry; validate unit factors, crosswalk, composition, enrichment, vehicles and scenario tables as needed.
3. **Construct the unfortified composition baseline:** `unfortified_baseline()` adjusts the composition table using the declared enrichment rules. This occurs before linking acquisition records; it is not a post-intake adjustment.
4. **Prepare acquisition quantities:** `convert_units()` converts records to grams and grams/day while retaining records that could not be converted with explicit statuses and audit counts. Outlier and plausibility flags are separate optional stages.
5. **Link nutrient composition:** `link_composition()` joins records to validated crosswalk/composition rows and calculates nutrient content while preserving unmatched or incomplete records and their statuses.
6. **Calculate adult female equivalents:** `adult_equivalents()` derives household AFE from members and reference energy/BMR tables.
7. **Calculate apparent intake:** `apparent_intake()` combines nutrient-content records, AFE and the household frame to produce one household row, with coverage and record-use measures.
8. **Model fortification:** `vehicle_coverage()` and vehicle-use functions prepare fortifiable vehicle quantities; `apply_scenario()` adds scenario-specific nutrients to baseline intake. It checks that the intake audit contains the `unfortified_baseline` step.
9. **Assess nutritional risk:** `inadequacy()` and `above_ul()` derive household-level risk quantities from intake/scenario results and reference requirements.
10. **Estimate population quantities:** `as_hces_design()` builds a complex survey design from household weights, strata and PSUs; estimation functions compute proportions, means, medians and differences on the full design, using domains rather than discarding non-domain households from the design.

Steps 4 and 6 are distinct preparation branches that converge at `apparent_intake()`. The caller controls the workflow and supplies any required source-specific preparation.

## 6. Complex-survey layer

`R/design.R` constructs an `srvyr` survey design from the validated household table and stores the selected lonely-PSU policy. `R/estimate.R`, `R/estimate-domain.R`, `R/estimate-difference.R`, `R/estimate-ratio.R`, `R/estimate-unlinked.R` and `R/estimate-korn-graubard.R` implement estimation and interval/domain helpers.

Declared direct dependencies include both `survey` and `srvyr`. The documented design principle is to retain the full sample design and define subsets as domains; the package temporarily applies its stored lonely-PSU policy during its own estimation functions.

## 7. Dependency boundary

From `DESCRIPTION`:

- **Imports:** `cli`, `dplyr`, `rlang`, `srvyr`, `stats`, `survey`, `utils`; R >= 4.1.0.
- **Suggests:** `ggplot2`, `knitr`, `rmarkdown`, `testthat` (>= 3.0.0), `tinytable`, `withr`.

The source inspected confirms visible use of `dplyr` for table operations, `rlang`/ `cli` for conditions and messages, and `survey`/`srvyr` for complex-survey design and estimates. This map does not audit whether every dependency is minimal or whether all optional report paths work.

## 8. Error model

`R/errors.R` centralises classed conditions. The documented error families are argument, schema, key, value, units, join, audit and coverage errors. They share class `hcesfort_error` and carry structured fields so callers can catch a general package error or a specific failure type.

## 9. Boundaries and items not established by M1.3

- This map establishes structural responsibilities and data flow from source contracts; it does not establish numerical correctness, scientific validity or adequacy of test coverage.
- It does not trace the report pipelines or rendered outputs; those belong to M1.5/M3.
- It does not assess individual test groups; that belongs to M1.4.
- It does not resolve upstream survey-variable semantics, including D-007.
- No R code, public API, data contract or statistical method was changed for this task.

## Source files inspected

`DESCRIPTION`, `NAMESPACE`, and the relevant source modules including `schema-engine.R`, `schema-standard.R`, `schema-user.R`, `schema-reference.R`, `validate-standard.R`, `validate-user.R`, `validate-survey.R`, `hces-tbl.R`, `audit.R`, `audit-summary.R`, `units.R`, `composition.R`, `afe.R`, `baseline.R`, `intake.R`, `vehicle-use.R`, `scenario.R`, `scenario-states.R`, `inadequacy.R`, `above-ul.R`, `design.R`, `estimate.R` and associated estimation helpers.
