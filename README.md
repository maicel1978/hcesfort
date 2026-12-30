# hcesfort <img src="man/figures/logo.png" align="right" height="139" />

<!-- badges: start -->
[![R-CMD-check](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**[Read this document in Spanish](README-ES.md)**

R package to estimate apparent micronutrient intake and to model food
fortification scenarios from Household Consumption and Expenditure Surveys
(HCES).

**Status: experimental, before its first release.** The chain from the
standard tables to design-based estimates works and is tested; the
interfaces may still change, and the method has not yet been reviewed by
outside experts. The plan is in [`docs/roadmap.md`](docs/roadmap.md) and
the design in [`docs/specification.md`](docs/specification.md).

## Who it is for, and where it fits in the analysis

**Analysts** use the package to find out, before any estimate, whether a household survey can support a fortification analysis, and what is missing. The data readiness report lists the tables and variables present, the share of acquired food that can be converted to grams and linked to a composition table, and a queue of the foods to resolve first. Most of the work sits in two steps that remain the analyst's own: piece weights for foods sold by the piece or the bunch, and the match between survey food codes and composition tables. The package makes those gaps visible and records every choice; it does not supply the weights or the matches.

**Decision-makers** use the results report to see where apparent inadequacy is concentrated, which fortification scenario would reduce it most, and with what uncertainty. The figures are screening results on apparent intake, not prevalences in persons (see below).

The order is the one of an analysis: first the readiness diagnosis (`readiness` vignette), then the estimates, scenarios and results report (`results` vignette).

## The chain

From three standard tables (households, members, food acquisitions) and the
tables the analyst supplies (unit factors, food composition, fortification
scenarios), on the synthetic `hces_example`:

```r
library(hcesfort)
ex <- hces_example
nutrients <- nutrient_registry(ex$nutrients)
baseline <- unfortified_baseline(ex$composition, ex$enrichment, nutrients)
grams <- convert_units(ex$acquisitions, ex$unit_factors, priority = "food")
content <- link_composition(grams, ex$crosswalk, baseline)
afe <- adult_equivalents(ex$members,
  reference_kcal = reference_energy("female", 25, 55, pal = 1.76),
  weight_kg = c(female = 55, male = 65), pal = 1.76,
  infant_food_share = 1, pregnancy_kcal = 0, lactation_kcal = 0)
intake <- apparent_intake(content, afe, ex$households)
use <- vehicle_coverage(grams, ex$vehicles, afe, ex$households,
                        fortifiable = "use")
scenarios <- apply_scenario(intake, use, ex$scenarios,
                            compliance_model = "average_content")
folate <- ref_requirements[ref_requirements$nutrient == "folate", ]
risk <- inadequacy(scenarios, folate, min_coverage = 0.8,
                   min_records_used = 0.8)
design <- as_hces_design(ex$households, lonely_psu = "adjust")
estimate_households(design, risk, "p_inadequate",
                    ci_method = "korn_graubard")
audit_log(risk)  # every exclusion, flag and assumption of the chain
```

The vignette `getting-started` runs the chain step by step, with the
probability approach for iron and the upper levels. Two companion
vignettes build on it: `readiness` diagnoses whether a survey can
support the analysis before anything is estimated, and `results` turns
estimates and scenarios into the results report. `use_report_template()`
writes both reports from the analyst's own tables.

## The apparent intake equation

For household $h$ and nutrient $n$, summed over the records $r$ of the household that are included and linked to the composition table:

$$\text{apparent intake}_{h,n} = \frac{\sum_{r \in h} \dfrac{g_r \cdot c_{r,n}}{100}}{\text{AFE}_h}$$

- $g_r$: edible grams of the record per day;
- $c_{r,n}$: content of the nutrient per 100 g of edible portion, from the composition table (unfortified baseline);
- $\text{AFE}_h$: adult female equivalents of the household.

This is the form used in apparent-intake studies: see FAO, *Computing food consumption statistics*, and Tang et al. (2021), *Annals of the New York Academy of Sciences*.

The inadequacy of each household is a value between 0 and 1 from that intake: for folate, 1 when it is below the EAR; for iron, the probability of inadequacy. The share of households below the requirement is the survey-weighted mean of those values, with its interval. A scenario adds the nutrients of the fortified vehicles to the numerator, and the difference against the baseline is estimated under the same design. This is apparent intake: what the household acquired, not what each person usually eats (see below).

## A decision-facing example

The question a decision-maker asks is how many households would fall below the folate requirement under each fortification scenario, and how sure we are of that number. The chain above gives it as a table; here it is as a figure:

```r
library(ggplot2)
est <- estimate_households(design, risk, "p_inadequate",
                           ci_method = "korn_graubard")
ggplot(est, aes(scenario, estimate, ymin = ci_low, ymax = ci_high)) +
  geom_pointrange() +
  coord_flip() +
  scale_y_continuous(labels = function(x) paste0(round(100 * x), "%")) +
  labs(x = NULL, y = "Households below the folate requirement (95% CI)")
```

The figure is a simplified version of the findings figure of the results report: the share of households below the requirement under the baseline and under each scenario, with its 95% interval. Compare the scenarios on the same data. The level is a screening figure on apparent intake, not a prevalence in persons.

## What the figures are and are not

The EAR cut-point and the probability approach for iron are defined on the
*usual* intake of persons (IOM 2000b, *Dietary Reference Intakes:
Applications in Dietary Assessment*, pp. 73, 81 and 99; IOM 2001, Table I-7,
p. 703). An HCES records what a household acquired over a period, not what
each person usually eats. `hcesfort` applies the methods to that apparent
intake, per adult female equivalent, with no adjustment:

- the figures describe **households, not persons**: food is assumed to be
  shared in proportion to energy requirements;
- purchase frequency and stocks add variance that usual intake does not
  have, so the share below a requirement moves towards 50% and the share
  above an upper level goes up;
- the upper levels are those of adults; children, the most exposed to
  excess from fortified staples, are not assessed;
- under the average-content compliance model the share above an upper level
  is understated; the same levels at compliance 1 give its upper bound.

The results are screening figures to compare scenarios on the same data,
not prevalences of inadequacy. Each of these limits is written in the audit
log of the result.

## Design principles

- **Survey-agnostic.** A new survey needs an adapter that produces the
  standard tables; the core does not change.
- **No data inside.** Microdata, food composition tables and national
  standards stay with their owners. The package ships only small reference
  tables with their source, each replaceable by argument, and a synthetic
  example.
- **It connects, it does not replace.** Tidy tibbles in and out, variance
  estimation through `survey` and `srvyr`, results ready for `ggplot2`.

## Installation

There is no released version yet. Until version 0.1.0, install the development branch from GitHub:

```r
# install.packages("pak")
pak::pak("maicel1978/hcesfort@desarrollo-v0.1")
```

## Origin of the method

The method comes from an analysis of the ENGIH 2018 survey of the Dominican
Republic (<https://github.com/maicel1978/analisis_ENGIH2018>).
[`docs/analysis-map.md`](docs/analysis-map.md) maps that analysis to this
package and lists the errors that are corrected rather than ported.

## Key references

- Institute of Medicine. 2000b. *Dietary Reference Intakes: Applications in
  Dietary Assessment.* Washington, DC: The National Academies Press.
  doi:10.17226/9956.
- Institute of Medicine. 2001. *Dietary Reference Intakes for Vitamin A,
  Vitamin K, Arsenic, Boron, Chromium, Copper, Iodine, Iron, Manganese,
  Molybdenum, Nickel, Silicon, Vanadium, and Zinc.* Washington, DC: The
  National Academies Press. doi:10.17226/10026.
- Tang et al. 2021. *Modeling food fortification contributions to micronutrient
  requirements in Malawi using Household Consumption and Expenditure Surveys.*
  Annals of the New York Academy of Sciences 1508: 105–122. doi:10.1111/nyas.14697.
- FAO. *Computing food consumption statistics.*
  <https://www.fao.org/measuring-hunger/food-consumption/computing-food-consumption-statistics/en>.

The full list of sources is in the package help (for example,
`inadequacy()`) and in [`data-raw/SOURCES.md`](data-raw/SOURCES.md).

## Use of AI tools

Developed with the help of AI tools under the author's supervision;
methodological decisions and validation are the author's.

## Code of conduct

Please note that the hcesfort project is released with a
[Contributor Code of Conduct](CODE_OF_CONDUCT.md). By contributing to this
project, you agree to abide by its terms.
