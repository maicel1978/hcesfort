# Specification v0.2 (technical draft)

> **Authority note (2026-12-30):** this is the technical specification. Later maintainer decisions in `DECISIONS.md`, especially D-026–D-028, govern conflicts. This document does not authorize code changes or first-version gates by itself.

Revised after roadmap task 0. The decisions behind each change are recorded in
`docs/improvements.md` (section "Decisions").

## Purpose
Estimate apparent micronutrient intake and model food fortification scenarios
from any Household Consumption and Expenditure Survey. Replicating the
ENGIH 2018 analysis in another country should mean writing a survey adapter
and supplying that country's tables, not redoing the analysis.

## Principles
- **Survey-agnostic core.** The core knows no survey, no country, no food
  list and no fixed set of nutrients. Everything it needs arrives as a table
  that satisfies a documented contract.
- **What is external stays external.** The package ships no microdata, no food
  composition tables, no crosswalks, no unit catalogues and no national
  standards. They belong to the user or to a companion repository. The package
  ships only small, generic reference tables (see layer 3), each with its
  source, and every function that uses one accepts a replacement as an
  argument.
- **It plugs into the existing ecosystem instead of replacing it.** Inputs and
  outputs are tibbles in tidy form. Variance estimation is delegated to
  `survey`/`srvyr`, and the survey design object is available to the user for
  any further estimate. Results are ready for `ggplot2`; the package exports
  no plotting or mapping functions.
- **Defensive programming** as set out in `CLAUDE.md`: data contracts, classed
  errors, checked joins, an audit log of every exclusion.
- **Every function returns its result together with its audit log**, and the
  log accumulates along a pipeline. The carrier is a tibble subclass with an
  accessor, chosen in task 2 by a test (`docs/design-task2.md`): the package
  re-attaches the log explicitly, a lost log raises a classed error, and a
  table changed between two package functions is recorded in the log.
- **Detect and decide are separate.** A function flags (outliers, implausible
  energy, stored purchases); another argument or function decides what to do
  with the flag. No threshold is a hidden default: defaults are documented
  with their source, or marked as having none.

## Architecture: three layers

### 1. Survey adapter (one per survey, outside the core)
An adapter reads the survey's own files and returns the standard tables. It is
ordinary user code or a companion package; the core provides the constructors
and validators it must pass, a synthetic example, and a vignette on writing
one. The ENGIH 2018 adapter lives in a companion repository together with its
parameter files and the acceptance test.

Standard tables (columns marked * are optional):

- `households`: household id, sampling weight, stratum, primary sampling unit,
  domains (region, area, income quintile, …), food-module response flag*.
- `members`: household id, age, sex, pregnant*, lactating*, share of meals
  taken at home*.
- `acquisitions`: household id, food code, quantity, unit, section or source,
  `period_days` (the number of days the recorded quantity is divided by; the
  adapter sets it and documents its rule: the design length of the window, or
  the days with a record where the survey supports that reading), `include`
  flag set by the adapter's section-combination rule,
  origin* (purchase, own production, gift), household share*,
  `fortifiable`* (`FALSE` for a vehicle record that could not have been
  fortified: own production, home or small-scale processing; set by the
  adapter with its rule documented; not read for foods outside `vehicles`).

Tables the user supplies alongside (not survey data, still external):

- `unit_factors`: unit, food*, factor, factor type (`mass_g`, `volume_ml`,
  `count`), density*, source.
- `crosswalk`: food code → composition id, equivalence type, validated flag,
  edible portion (keyed by food code).
- `composition`: composition id, nutrient columns with the unit in the name,
  plus metadata: basis, edition, state of the food, source. Optional columns
  for the forms an upper level applies to (`retinol_ug`, `folic_acid_ug`).
- `enrichment`: composition id + nutrient → what enrichment added, by a
  reference pair (enriched and unenriched rows, ingredient fraction) or by
  an amount `added`, source.
- `vehicles`: food code → vehicle, vehicle group*, vehicle fraction (of the
  food as purchased), source.
- `food_groups`: food code → food group, source (one group per food;
  `unclassified` is reserved). No classification is shipped.
- `scenarios`: scenario, vehicle, nutrient, `level_mg_kg`, level basis
  (`nutrient` or `compound`), compound*, form* (required when the unit of
  the nutrient is an equivalent), nutrient fraction* (only with basis
  `compound`), compliance (default 1, noted in the log), source.

Nutrients are handled through a registry (name, unit, column), so the core is
not tied to the nutrients of the first case.

### 2. Generic core (knows no survey)

| Step | Function (working name) | Input → output |
|---|---|---|
| Contracts | `validate_*()` and constructors | any standard table → validated table or classed error |
| Units | `convert_units()` | acquisitions + unit factors → grams |
| Outliers | `flag_outliers()` | grams → flag; scale, grouping and thresholds are arguments |
| Adult equivalents | `adult_equivalents()`, `reference_energy()` | members + energy requirements + reference person → equivalents per household; the reference person's requirement from the BMR equations. Infants: `infant_food_share` (share eaten from the household's food, required when there is an infant) and `milk_energy_cost` (required when that share is below 1). Pregnancy and lactation: `pregnancy_kcal` and `lactation_kcal`, added to the members flagged, required when a member carries the flag (values to choose from in `ref_energy_additions`); milk charged both to the mother and through the infant is an error |
| Composition | `link_composition()`, `fill_composition()` | grams + crosswalk + composition → nutrients per record, with coverage over all records |
| Apparent intake | `apparent_intake()` | nutrients + equivalents → intake per equivalent per day, one row per household of `households`, with a status |
| Plausibility | `flag_energy_plausibility()` | intake + energy column + `lower`, `upper` → flag |
| Baseline | `unfortified_baseline()` | composition + enrichment → baseline composition (removes enrichment only) |
| Vehicles | `vehicle_coverage()` | grams + vehicles + equivalents → vehicle use per household (acquired, grams per AFE and per member), by vehicle, group and combination; always also the fortifiable vehicle (`acquired_fortifiable`, `qty_fortifiable_g_d`, `qty_fortifiable_g_d_pc`), read from `fortifiable` when the argument `fortifiable = "use"` (required when the column is present) |
| Flour levels | `who2009_levels()` | per capita flour availability (ratio of weighted totals of grams and members) + extraction → rows of the WHO 2009 table |
| Scenarios | `apply_scenario()` | baseline intake + vehicle use + scenarios → total and added intake per household and scenario, baseline included; the fortificant goes to the fortifiable grams only. A compliance below 1 needs `compliance_model`: `"average_content"` (every gram carries compliance times the level; `hces_scenario_intake`) or `"all_or_nothing"` (a share of each vehicle carries the full level, independent vehicles: the table of states `hces_scenario_states`, key scenario + state + household, with `state_probability`; `2^k` states for `k` vehicles of partial compliance, limited by the optional `max_states`) |
| Risk | `inadequacy()` | intake + requirements (+ requirement distributions) → probability below the requirement per household, scenario and nutrient: EAR cut-point, or the probability approach for the nutrients given a distribution (bioavailability as a required argument); minimum coverage required. On the table of states, the expectation over the states |
| Upper level | `above_ul()` | intake + UL, its unit and the form it applies to → above the UL per household, scenario and nutrient: total intake, or the form (added part, diet part where the composition has it). `above_ul_added` and `above_ul_total` are numbers in [0, 1] for every input: 0 or 1 for one intake, the expectation over the states under all or nothing. The two compliance models give the same mean and are not ordered in the shares; the same levels at compliance 1 bound both |
| Food groups | `food_group_intake()` | baseline nutrients + food groups + equivalents → amount per equivalent per day by household and group (foods without a group in `unclassified`) |
| Density | `nutrient_density()` | intake + energy → per 1,000 kcal |
| Design | `as_hces_design()` | households + choice for single-PSU strata → `srvyr` design on the full sample |
| Estimation | `estimate_households()`, `estimate_difference()`, `flag_precision()` | design + result table → proportions, means and medians with intervals by group and domain; paired differences between scenarios; precision flag with limits given by the caller |
| Group shares | `food_group_shares()` | design + intake by group → share of each group in the mean intake per equivalent, by nutrient and domain (ratio of weighted totals, logit interval) |
| Report | `use_report_template()` | path + language → Quarto template of the country report, by decision questions (English, Spanish), run on `hces_example` as shipped |

Subsets are always estimated as domains of the full design. The
estimators refuse the table of states: it is passed to `inadequacy()` or
`above_ul()` first.

Audit log, across the core: every table carries its log; the logs of
several inputs are merged without repeating a shared branch.
`audit_log()` returns it, `audit_summary()` summarises what each step
excluded, flagged or filled with the share of its input, `audit_record()`
lets an adapter record its own steps, and `restore_audit()` re-attaches the
log after a verb that drops it.

Data readiness and reports (task 12c, design `docs/design-reports-v2.md`):

| Step | Function | Input → output |
|---|---|---|
| Linkage | `linkage_ladder()` | composition link + households → records, grams and expenditure (`expenditure_lcu`, optional in `acquisitions`) kept at each step from the record to the validated composition link |
| Work queue | `unmatched_foods()` | composition link + households → foods pending, weighted, with the reasons and the coverage reached as foods are resolved |
| Missing values | `missing_values()` | composition link + households → per nutrient, the foods with a linked record without a value, by weighted edible grams, with the share of grams that would carry a value once each is filled (the coverage gate counts grams and cannot see a nutrient concentrated in few foods) |
| Unlinked share | `estimate_unlinked()` | design + composition link → share of grams and expenditure not linked, nationally and by domain, with the difference between each domain and the rest of the population |
| Readiness | `readiness_inventory()`, `readiness_checks()`, `readiness_verdict()` | standard tables, baseline intake, linkage ladder + thresholds → variables present, thresholds met, and the sections of the results report enabled, nationally and by domain |
| Labels | `read_labels()`, `label_codes()`, `read_decisions()` | analyst's CSV files → label table (no code is printed in a report) and decisions table |
| Precision | `flag_precision()` | estimates + `min_n`, `max_half_width` → `precision_status` (small cell, exact, wide interval, ok) |

`use_report_template()` copies two Quarto reports, in English or Spanish,
that share their inputs (`_inputs.R`): a data readiness report
(`readiness.qmd`) and a results report (`results.qmd`) whose sections are
rendered only where the readiness verdict enables them.

The choices of `_inputs.R` that bear on the population are `energy_action`
(`"keep"` or `"exclude"`: households with implausible energy are left out
of every result of the results report, stay in the design outside every
domain, and are counted in the audit log; the readiness report keeps all
households and states how many are excluded) and `vehicles` (which vehicles
enter the report), `fortifiable_choice` (`"use"` or `"ignore"`, read
when the acquisitions have `fortifiable`), `compliance_model` and
`max_states`. The coverage exhibit shows the coverage of the vehicle in
any form and of the fortifiable vehicle; the upper-level exhibit names the
compliance model and carries the column at compliance 1, the upper bound
of the share above the upper level under either model (no report leaves
the project without it). Every exhibit has an ID in the registry
(`exhibits.csv`); comments of experts cite these IDs and are kept in
`docs/feedback/`. The vignette `getting-started` runs the chain on
`hces_example` and draws one `ggplot2` figure by domain.

### 3. Reference data shipped with the package, each with its source
Small, generic, replaceable by argument:
- EAR and UL (IOM), with the form the UL applies to.
- Energy requirements by age and sex and the reference adult
  (FAO/WHO/UNU 2004).
- WHO (2009) flour fortification levels by flour availability category and
  compound.
- Distribution of iron requirements for the probability approach.
- Conversion factors (folic acid → DFE, retinol forms → RAE).
- A synthetic example dataset in the standard schema, documented as invented.

A value whose source cannot be opened and checked is not shipped: it stays in
`data-raw/` marked `# SOURCE PENDING`.

## Validation

The generic core is tested on hand-built fixtures and on the synthetic dataset. Survey-specific adapter acceptance, including ENGIH 2018, is separate integration evidence and is not a first-version gate (D-026).

### Optional adapter validation

When an adapter is used for integration, its companion repository may run these checks with the original survey data:

1. **Faithful port.** With the original choices exposed as explicit options, reproduce the control figures of the original analysis. Tolerance: 1e-6 absolute on percentages, means and medians.
2. **Corrections.** Switch each erroneous option to the corrected default one at a time and record old and new figures in `NEWS.md`.

Record R/package versions, inputs, tolerances and results locally. These checks are optional integration evidence, not first-version gates. No microdata may be added to this repository.

## Out of scope for v0.1 (in the roadmap)
- Retention factors (losses from washing and cooking).
- Harmonised average requirements (H-AR; Allen et al., 2020) as an alternative
  reference table.
- Prevalence weighted by persons, in addition to households.
- Food-group shares under a fortification scenario (P95); the shares on
  the unfortified baseline are in v0.1.
- Maps and plotting helpers (the user's `ggplot2`/`sf` code; shown in a
  vignette at most).
- Peru adapter: the survey is not confirmed; the contracts assume no
  questionnaire design.
- Food-matching support module (proposal P42 of `docs/improvements.md`).

## Pending decisions

- **External review:** rOpenSci may be prepared as a separate later process after release-candidate checks; it is not approval already obtained.
- **Metadata and badges:** `codemeta.json` and badges are later metadata work, not first-version blockers.
- **pkgdown site:** build from the release commit in a clean environment and deploy only with explicit maintainer approval (D-027). Review the current automatic deployment workflow before use.
- **WFP sponsorship:** if accepted, WFP appears in `DESCRIPTION` as funder (role `fnd` in `Authors@R`) and in the README. No WFP logo or branding without written authorisation.

Decided: the companion repository of the ENGIH 2018 adapter is `hcesfort.engih2018`.
