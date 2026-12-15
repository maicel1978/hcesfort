# hcesfort <img src="man/figures/hcesfort-logo.svg" align="right" height="96" alt="hcesfort: household surveys, nutrition and fortification" />

[Español](README.es.md)

<!-- badges: start -->
[![R-CMD-check](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**Estimate apparent household micronutrient availability and explore food
fortification scenarios from Household Consumption and Expenditure Surveys
(HCES).** `hcesfort` provides a survey-agnostic R workflow: survey adapters
supply standard tables, while the core converts quantities, links food
composition, calculates apparent intake per adult female equivalent, models
scenarios, and estimates summaries using the complex survey design.

> **Interpretation matters.** HCES records household acquisitions over a
> reference period, not usual individual consumption. Results are
> model-based household screening indicators for comparing scenarios on the
> same data. They are **not prevalence estimates of individual inadequacy,
> clinical diagnoses, causal effects, or proof that a fortification program
> is safe**. See the results and conventions vignettes before interpreting results.

**Status:** experimental; pre-release. Interfaces and methods may change.
The workflow has tests and a synthetic example, but the package has not
received an independent external review. Do not use the example data as
empirical evidence.

## Questions the workflow helps investigate

`hcesfort` is intended for nutrition and survey-analysis teams adapting an
HCES. It provides a reusable analysis workflow; it does not replace the
survey's data-processing system, a food-composition authority, or scientific
review of the methods. The report templates are organised around these
questions:

1. **Are the required survey and food tables present, and where are records
   lost before composition is linked?** The schema and readiness tools list
   missing inputs, unmatched foods, unit-conversion gaps, composition values
   missing by nutrient, and coverage by records/grams (and expenditure when
   supplied). Passing a configured threshold is a diagnostic result, not
   proof that missingness is harmless or that the data are scientifically
   adequate.
2. **Which fortification vehicles do households acquire, and in what
   quantity?** `vehicle_coverage()` summarises recorded acquisition and can
   distinguish a potentially fortifiable form when the adapter supplies the
   required information. Acquisition is not confirmed consumption or
   exposure to fortified product.
3. **How does apparent household availability compare with a nutrient
   reference under stated assumptions?** `inadequacy()` applies an EAR
   cut-point or a probability method where supplied and appropriate. The
   output is based on household acquisitions allocated by adult female
   equivalents; it is not a prevalence of individual usual-intake
   inadequacy.
4. **How do hypothetical fortification scenarios change that indicator, and
   what do the modeled upper-level comparisons show?** `apply_scenario()`,
   `inadequacy()` and `above_ul()` compare explicit scenarios on the same
   survey data. Differences are conditional simulations, not causal effects
   or proof of safety; form, compliance, missing exposure and age-specific
   limits matter.
5. **Which food groups contribute to apparent nutrient availability in the
   unfortified baseline?** `food_group_shares()` estimates shares of mean
   intake from the analyst's classification; it does not describe the
   fortification contribution or individual diets.

The workflow validates tables against documented schemas, preserves an audit
trail and uses survey-design estimators for sampling uncertainty. That
uncertainty does not automatically include measurement, linkage, composition
or model uncertainty.

The core does not ship survey microdata, national food-composition tables,
food crosswalks or national fortification standards. Those remain under the
control of the data owner and analyst. Small reference tables and the
invented example are documented in `data-raw/SOURCES.md`.

## Quick start

The bundled `hces_example` is synthetic. This example runs the main chain on
it; choices such as the reference person, PAL, coverage thresholds and iron
bioavailability are illustrative and must be justified for a real study.

```r
library(hcesfort)
ex <- hces_example

# Unit conversion, nutrient registry and unfortified food composition.
nutrients <- nutrient_registry(ex$nutrients)
grams <- convert_units(ex$acquisitions, ex$unit_factors,
                       priority = "food")
baseline <- unfortified_baseline(ex$composition, ex$enrichment, nutrients)
content <- link_composition(grams, ex$crosswalk, baseline)

# Illustrative adult-female reference and adult female equivalents.
# These choices are not universal defaults or nutrition advice.
afe <- adult_equivalents(
  ex$members,
  reference_kcal = reference_energy("female", 25, 55, pal = 1.76),
  weight_kg = c(female = 55, male = 65), pal = 1.76,
  infant_food_share = 1, pregnancy_kcal = 0, lactation_kcal = 0
)
intake <- apparent_intake(content, afe, ex$households)

# Vehicle use and one or more scenarios supplied in the example tables.
use <- vehicle_coverage(grams, ex$vehicles, afe, ex$households,
                        fortifiable = "use")
scenario_intake <- apply_scenario(
  intake, use, ex$scenarios, compliance_model = "average_content"
)

# EAR/probability method and design-based summaries.
iron <- ref_iron_requirements[
  ref_iron_requirements$group == "females_menstruating_adult", ]
risk <- inadequacy(
  scenario_intake, ref_requirements,
  distribution = list(iron = iron),
  bioavailability = list(iron = 0.10),
  min_coverage = 0.8, min_records_used = 0.8
)
design <- as_hces_design(ex$households, lonely_psu = "adjust")
folate <- risk[risk$nutrient == "folate", ]
estimates <- estimate_households(
  design, folate, "p_inadequate", by = "expenditure_group",
  ci_method = "korn_graubard"
)
estimates[c("scenario", "expenditure_group", "estimate", "ci_low",
             "ci_high", "n")]

audit_summary(risk)  # exclusions, flags and assumptions in the chain
```

The displayed proportions refer to households and apparent availability
under the specified allocation and requirement assumptions. They are not
estimates of the proportion of people with inadequate usual intake.

## Installation

The package is experimental and is not described here as a CRAN release.
Install the development version with `pak`:

```r
install.packages("pak")
pak::pak("maicel1978/hcesfort")
```

## Learn the workflow and report conventions

The package provides three paired English/Spanish vignettes. Open them from
R with `vignette()` after installing the package:

```r
vignette("readiness-en", package = "hcesfort")
vignette("readiness-es", package = "hcesfort")
vignette("results-en", package = "hcesfort")
vignette("results-es", package = "hcesfort")
vignette("conventions-en", package = "hcesfort")
vignette("conventions-es", package = "hcesfort")
```

- **Readiness:** input contracts, the adapter boundary, diagnostics and the
  technical readiness report.
- **Results:** the analysis chain, exhibits, uncertainty and interpretation of
  the results report.
- **Concepts and conventions:** units, terms, scenario assumptions,
  uncertainty, report labels and source discipline.

The six vignettes follow the two report templates while keeping their code
examples tied to the synthetic package data. They do not provide a universal
adapter for transforming every survey's original files.

The function reference is available with `help(package = "hcesfort")` or,
for a particular contract, `?hces_schema`. Read the source references and
verification status in `data-raw/SOURCES.md` before reusing reference values.

## Country reports

`use_report_template()` copies English or Spanish Quarto templates into a
new analysis folder. The templates are a starting point, not automatic
scientific approval: the analyst supplies the data reader, labels, decisions,
thresholds, reference tables and methodological justifications. Rendering
requires Quarto and the suggested R packages documented by
`?use_report_template`.

```r
report_dir <- tempfile("hcesfort-report-")
use_report_template(report_dir, lang = "en")
list.files(report_dir)
```

Edit `_inputs.R` and the analyst-facing labels/decisions in that directory,
then render `readiness.qmd` before `results.qmd` with Quarto. Keep private
microdata outside the package and follow the survey's disclosure rules.

## Important limits

- **Acquisitions are not consumption.** Stocks, autoconsumption, food away
  from home, gifts, waste, cooking/retention and purchase frequency may
  affect apparent availability.
- **Household allocation is assumed.** AFE is an energy-based allocation,
  not observed intrahousehold distribution; it does not establish individual
  intake.
- **Usual intake is not estimated.** EAR and UL methods are generally
  defined for usual individual intake. Applying them to HCES acquisitions
  without usual-intake adjustment gives screening comparisons, not
  individual prevalence.
- **Reference groups matter.** Shipped requirements/ULs cover specified
  nutrient forms and life stages. Adult ULs do not assess children's
  exposure; validate age/sex applicability for the study population.
- **Missing links can bias results.** A high share of linked grams does not
  ensure that foods important to a particular nutrient are represented.
  Inspect `linkage_ladder()`, `missing_values()`, `unmatched_foods()` and
  the audit log.
- **Scenarios are conditional simulations.** Fortifiable quantities,
  compliance, composition, levels and exposure outside the survey are
  assumptions, not observed program effects or proof of safety.

## Project and citation

The package grew from an analysis of the Dominican Republic's ENGIH 2018;
see [`docs/analysis-map.md`](docs/analysis-map.md) for the method map and
corrections. The package is developed with AI tools under author
supervision; methodological decisions and validation remain the authors'
responsibility.

Please report reproducible bugs and feature requests in
[GitHub Issues](https://github.com/maicel1978/hcesfort/issues). See
[`CONTRIBUTING.md`](CONTRIBUTING.md) and [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md)
for contribution guidelines and community standards.

Cite the software with `citation("hcesfort")`. License: MIT; the full text
is in [`LICENSE.md`](LICENSE.md).
