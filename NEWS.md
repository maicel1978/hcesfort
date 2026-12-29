# hcesfort 0.0.0.9000

* Package skeleton: licence, tests (testthat 3), roxygen2 with markdown,
  continuous integration on Linux, macOS and Windows, lint, and a test that
  enforces the size limits of `CLAUDE.md` (functions of at most 40 lines of
  body, files in `R/` of at most 300 lines).
* Classed errors: every error of the package has the class
  `hcesfort_error` and one specific class (`?hcesfort_errors`).
* Audit log: tables returned by the package carry a log of what each step
  received, excluded, flagged or filled (`audit_log()`). A change in the
  number of rows made outside the package is recorded at the next step;
  `restore_audit()` re-attaches the log after a verb that drops it.
* Data contracts of the standard tables `households`, `members` and
  `acquisitions` (`hces_schema()`), checked by `validate_households()`,
  `validate_members()`, `validate_acquisitions()` and, across the three
  tables, `validate_survey()`. Missing measurements are counted in the audit
  log; impossible values are classed errors.
* Nutrient registry (`nutrient_registry()`): the user declares the nutrients
  and their units; column names carry the unit (`iron_mg`).
* Data contracts of the user-supplied tables, checked by
  `validate_unit_factors()`, `validate_crosswalk()`, `validate_vehicles()`,
  `validate_composition()` and `validate_scenarios()`. Missing nutrient
  values are counted per nutrient, never read as zero; a scenario without
  `compliance` gets 1 and the assumption is written in the audit log.
* `hces_example`: a synthetic survey with every input table, invented
  values only, built by `data-raw/hces_example.R`.
* Reference tables with their source, each row read in the document and
  located by table and page (`?reference_tables`): EAR and UL with the
  intake the UL applies to (`ref_requirements`), percentiles of iron
  requirements (`ref_iron_requirements`), energy requirements
  (`ref_energy_requirements`) and BMR equations (`ref_bmr_equations`),
  conversion factors to DFE and RAE (`ref_conversions`), and the WHO 2009
  wheat flour levels (`ref_who2009_flour`). Values that could not be
  checked are not shipped. Compared with the parameter files of the
  original ENGIH 2018 analysis, every value agrees with its document; the
  WHO 2009 vitamin B12 and vitamin A rows, marked unconfirmed there, are
  now verified (Table 1), and the vitamin E UL (1,000 mg, supplementary
  alpha-tocopherol only), left blank there, is entered. The page of every
  IOM citation was re-read on the scanned page; many were one page too
  high and are corrected (`data-raw/SOURCES.md`). No value changed.
* `ref_presentation_standard`: the thresholds of the NCHS data
  presentation standards for proportions (Parker et al. 2017, Table, p. 2),
  with their source, replaceable by the user's own copy.
* `estimate_households(ci_method = "korn_graubard")`: the Korn-Graubard
  interval the NCHS standards judge, on the estimate and variance of
  `survey`, with the degrees-of-freedom adjustment and the effective sample
  size capped at the households of the domain; a proportion of 0 or 1 gets
  the Clopper-Pearson interval on that number. It reproduces the published
  limits of Tables I and II of the report within 0.1 percentage point. The
  default method does not change. Every estimate table gains the column
  `ci_method` (`"t"` for means and differences, `"woodruff"` for medians,
  `"logit_delta"` for food-group and unlinked shares).
* `flag_presentation()`: each estimate judged by the NCHS data
  presentation standards for proportions with the thresholds of
  `ref_presentation_standard` (present, review or suppress, with the
  reason and whether the complement is unreliable). Proportions follow the
  flow chart of the standards and must carry the Korn-Graubard interval;
  means, medians, differences and shares are judged on sample size and
  degrees of freedom only, as the standards give no thresholds for them.
  It reproduces the published decisions of Tables I and II of the report.
  `flag_precision()` stays for callers with their own limits.
* Label tables accept the optional column `short_label`, what a figure
  prints where the label is too long; `label_codes(short = TRUE)` uses it
  and falls back to the label per code. Short labels are unique within
  `type` and `parent`, the fallback included. The type `compound` labels
  the fortificant compounds of the scenarios.
* `readiness_checks()` gains the arguments `households`, `domains`,
  `min_n` and `max_small_cells` (no defaults) and one row `domain_cells`
  per domain: the share of the values of the domain with fewer than
  `min_n` households with an estimated intake. `readiness_verdict()`
  disables a domain whose share passes `max_small_cells`, and only that
  domain. **Breaking:** calls without the new arguments fail.
* `readiness_inventory()`: `needed_by` says what each optional input is
  needed for (`household_status`, `adult_equivalents`, `quantities`,
  `linkage_expenditure`, `baseline`, `domain`, or the sections), from one
  dependency map; a domain column is `"domain"`, not `"all"`.
* `adult_equivalents()`: adult female equivalents per household from the
  energy requirement of each member (FAO/WHO/UNU 2004 tables for infants
  and children; BMR times PAL for adults, with weights and PAL given by the
  caller) and the requirement of a reference person. Members without age or
  sex leave the household without AFE and are flagged, instead of counting
  zero as in the original analysis (E10; the original rule is
  `missing_members = "zero"`). Infants get the requirement of their month of age
  when it is known (the original used the mean of the first year for all,
  `infants = "annual_mean"`).
* `convert_units()`: acquired quantities to grams and grams per day with a
  typed table of unit factors (`mass_g`, `volume_ml` times a density,
  `count` times a piece weight). A unit counted in pieces is never read as
  grams (E2: the original converted a dozen as 12 g), and a volume without
  density is not converted unless the caller gives a density (E18: the
  original used the density of water for every liquid). The choice between
  a food-specific and a generic factor is a required argument (the original
  used the generic first, `priority = "generic"`). Records without grams are
  kept, with the reason, and counted in the audit log before anything is
  dropped (E3).
* `flag_outliers()`: flags records far from their group (above a multiple
  of an upper quantile, or above zero and below a lower quantile divided by
  it) without removing them. Grouping, quantiles, multiplier, minimum group
  size, scale (household, per capita, per AFE) and level (record, or the
  household's total in the group) are arguments without default. The
  original flagged on household grams per day by food with quantiles 0.5%
  and 99.5%, multiplier 5 and 20 records (E9); that rule is one call, not
  a default. Groups too small, records without grams and households without
  AFE are not assessed and are counted in the audit log.
* `link_composition()`: nutrients per record through the validated rows of
  the crosswalk, with the edible portion (keyed by survey food) and an
  optional yield factor. Every record is kept with its status; coverage is
  counted over all records, by records and by grams, before anything is
  dropped, and causes are not hierarchical (E3). A missing composition
  value leaves the nutrient missing, never zero (E21). A validated match to
  a composition id absent from the table is an error, not a silent loss.
  A missing yield factor counts as 1, and the linked records concerned are
  counted in the audit log (`yield_factor_assumed_one`).
* `fill_composition()`: fills missing composition values from a table of
  values with their source (`hces_schema("composition_fills")`); existing
  values are never overwritten and every filled cell is counted. The
  original's two rules (borrowed values; zero B12 and vitamin D in
  unprocessed plant foods) become rows of that table.
* `unmatched_foods()`: the foods with records not linked to the
  composition, what blocks them, and their weight in records and in grams
  (the original's list was empty by construction, E3).
* `check_crosswalk()`: quality controls of the crosswalk as flag columns,
  nothing changed: missing or conflicting edible portions, composition foods
  shared by several foods, cooked or as-consumed rows without a yield
  factor, missing nutrients, enriched rows, match types marked for review
  and nutrients outside ranges given by the user (E20, E21, E1). With the
  grams table, each food's records and grams rank the review.
* `apparent_intake()`: nutrients per adult female equivalent per day, one
  row per household of `households` with a status (`estimated`,
  `food_module_nonresponse`, `no_food_records`, `all_records_lost`,
  `no_afe`), so no household leaves the frame unseen (E5). Records not
  included, not linked or, when asked, flagged as outliers are left out and
  counted with their grams; the decision on outliers is a required
  argument when the flag exists. Missing composition values add nothing and
  each nutrient has a coverage column, the share of edible grams with a
  value (E21; the original summed them as zero without saying so).
* `flag_energy_plausibility()`: flags households outside an energy range
  given by the user (the original's 500 and 6,000 kcal are one call, not a
  default). `nutrient_density()`: nutrients per 1,000 kcal (or another
  amount).
* `unfortified_baseline()`: removes what enrichment added to a composition
  table, cell by cell, from a table of rules with their source
  (`hces_schema("enrichment")`, `validate_enrichment()`), so intake can be
  computed without the fortification a scenario adds. The original
  replaced the iron and folate of every derived product by those of its
  flour, deleting the nutrients of the other ingredients (E6); the default
  now subtracts the difference between the enriched and the unenriched
  ingredient times its fraction, never below what the unenriched
  ingredient brings. The original rule is `method =
  "replace_by_ingredient"`.
* `vehicle_coverage()`: vehicle use per household, vehicle, vehicle group
  and combination of vehicles, on the purchased basis, from one vehicles
  table (the original defined the vehicles twice by regular expressions,
  E12). Households without food records keep a missing `acquired` and stay
  in the frame, with the same denominator as risk (E5; the original counted
  them as non-consumers).
* `apply_scenario()`: total and added intake per household under each
  scenario, the baseline included. It refuses an intake not built on an
  unfortified baseline: the original's prevalence script used the enriched
  composition (E1). The level basis is stated in each scenario row: compound
  to form (`nutrient_fraction`), the form (`form`) and its equivalent factor
  read from the conversions table, instead of the constants 1.7 and "read as
  retinol" in the code (E8, P52). Compliance enters under a named model
  (`compliance_model = "average_content"`), required when a compliance is
  below 1 (the original assumed full compliance without saying so, P32).
  The amount of the form is kept apart (`folic_acid_ug_added`) for the
  upper level.
* `vehicles` gains the optional column `vehicle_group`; `scenarios` the
  optional column `form`, and `nutrient_fraction` must be missing when the
  basis is `nutrient`. `nutrient_density()` and `flag_energy_plausibility()`
  accept the scenario table.
* `inadequacy()`: per household, scenario and nutrient, the probability of
  an intake below the requirement: the EAR cut-point, or the probability
  approach for a nutrient whose requirement distribution the caller gives
  (iron), with the bioavailability as a required argument (the original's
  10% has no source). A nutrient whose share of grams with a composition
  value is below `min_coverage` is an error (`hcesfort_error_coverage`):
  the original reported a share below the EAR for vitamin D with much of
  the grams missing, summed as zero (E21).
* `above_ul()`: per household, scenario and nutrient, whether the intake the
  UL applies to is above it: the total intake for iron and zinc; for folic
  acid and preformed vitamin A the form only, added by the scenarios and,
  when the composition has it, already in the diet (E7). The original
  compared the added amount only and called it an upper bound; it is a
  lower bound, now named so (`ul_scope = "form_added_only"`). One row per
  nutrient and one table of ULs remove E13 and E14.
* Reference tables: `ref_requirements$ul_unit` states the unit of each UL
  (the folate UL is in µg of folic acid, not DFE; the vitamin A UL in µg of
  preformed vitamin A); `ref_conversions$ul_form` links a form to the upper
  level it counts towards. New error class `hcesfort_error_coverage`.
* `as_hces_design()`: the survey design of the households (primary
  sampling units nested in strata, weights) as a `srvyr` design. The choice
  for strata with a single PSU is a required argument and is applied per
  call, never left in the global options (E24).
* `estimate_households()`: proportions, means and medians of a result
  table with standard errors and intervals, by group and domain, always as
  domains of the full design (the original took subsets before declaring
  the design, E5). Proportions use the logit interval of
  `survey::svyciprop()` by default, which stays between 0 and 1 (the
  original's symmetric interval is `ci_method = "mean"`); medians have an
  interval (E24). Degrees of freedom are those of the domain by default.
* `estimate_difference()`: paired differences between scenarios, the mean
  of the within-household difference, with its interval; no
  `significant` column (E24). `flag_precision()`: flags estimates on few
  households or with wide intervals, both limits required (the original's
  50 households and 10 points have no source).
* Record loss (review of v0.1, H1): `apparent_intake()` returns
  `n_records_included`, `share_records_used` and `share_grams_used` per
  household; `inadequacy()` and `above_ul()` return `share_records_used`
  and take a required `min_records_used`, an overall gate on the share of
  included records used (`hcesfort_error_coverage` with
  `measure = "records_used"`). The composition gate (`min_coverage`) only
  sees the records used: in `hces_example` every `_coverage` was 1 while a
  third of the included records never reached the intake.
* Validity of the cut-point (review of v0.1, H2, L9): `requirements`
  needs the column `cutpoint_valid`; `inadequacy()` refuses the EAR
  cut-point for a nutrient whose requirement is skewed (`FALSE`) unless
  its distribution is given. `ref_requirements` gains `cutpoint_valid`
  (`FALSE` for iron: IOM 2000, *Applications in Dietary Assessment*,
  pp. 81 and 91) and `ear_bioavailability` (0.18 for iron), written in the
  log, rescaling nothing. Before, iron passed in `requirements` without a
  distribution was assessed by the cut-point without a word.
* Household flags as domains (review of v0.1, H3): `estimate_households()`
  and `estimate_difference()` take `domain_from`, a household table of the
  package holding the logical column named by `domain` (one row per
  household of the design, checked). The energy-plausibility sensitivity
  analysis of the original can now be run on the risk tables; the log of
  the estimate records the domain, its origin, the households with a
  missing flag and the log of the flag.
* Intake and vehicle use on the same footing (review of v0.1, H4, P76):
  `vehicle_coverage()` returns `afe` and `n_members`; `apparent_intake()`
  and `vehicle_coverage()` keep their outlier decision (attribute
  `outlier_decision`); `apply_scenario()` refuses a pair built with a
  different AFE or outlier decision (`hcesfort_error_join`). Before, a
  scenario could add fortificant from records the baseline had excluded.
* `hces_example` recalibrated (review of v0.1, H6): quantities scale with
  household size, the planted defects stay in a few records (milk has a
  density; one milk record in cups has not), a fourteenth food (pumpkin)
  carries vitamin A, and the folic acid level of `flour_and_sugar` is
  4.5 mg/kg. Median energy is now about 2,200 kcal per AFE per day
  (518 before), 90% of the included records reach the intake (68%
  before), and two households pass the folic acid UL. A golden test runs
  the whole chain and compares 17 figures with values computed without
  the package (`data-raw/golden_example.R`), at 1e-8.
* Estimation (review of v0.1, M5, M6, P84): a proportion whose values are
  all 0 or all 1 in the domain is returned exactly, with `se = 0`, no
  interval and a log row `degenerate_proportion` (before: `7.65e-12` with
  a logit interval, or `NaN` limits); a stratum with one PSU under
  `lonely_psu = "fail"` is an `hcesfort_error_value`; `?as_hces_design`
  shows how to apply the lonely-PSU choice to a direct `survey` call.
  Tests: degrees of freedom of domain and design told apart, SE of means
  and medians against `survey`, `flag_precision()` at its limits.
* Errors (review of v0.1, M9, L3): every exported function reports all
  its missing required arguments at once as an `hcesfort_error_argument`
  (field `args`), never base R's unclassed error; `apply_scenario()` says
  how many households are only in `intake` or only in `use` and that a
  filter between the calls is the usual cause; an unusable requirement
  distribution names the rules it breaks (field `failed`);
  `flag_energy_plausibility()` and `flag_precision()` name the argument
  that failed.
* Audit log (review of v0.1, M7, P50): when a function takes several
  tables that share a branch (the validated acquisitions reach
  `apply_scenario()` through both `intake` and `use`), the rows of that
  branch appear once in the merged log (before: once per branch; 21
  repeated rows in the log of `apply_scenario()` on `hces_example`).
  New `audit_summary()`: what each step excluded, flagged or filled, with
  the share of the records it received. New `audit_record()`: an adapter
  or a user states in the log what it did to a table between two
  functions of the package.
* Renames before the first release (review of v0.1, L1, L2), without a
  deprecation layer: `estimate_prevalence()` is `estimate_households()`
  (it estimates means and medians too, and every figure is per
  household); `flag_energy_plausibility(intake, column, min, max)` is
  `flag_energy_plausibility(intake, energy, lower, upper)`, and its log
  causes are `energy_below_lower` and `energy_above_upper`;
  `adult_equivalents(missing = )` is `missing_members = `. The new names
  no longer shadow `base::min()`, `base::max()` or `base::missing()`.
* Small additions (review of v0.1, M10, M8, P71): `reference_energy()`
  computes the energy requirement of the reference person from the BMR
  equations (the examples and the "reference woman is 1 AFE" test use
  it); `vehicle_coverage()` returns `qty_vehicle_g_d_pc`, grams of vehicle
  per member per day, the per capita basis of the WHO 2009 bands;
  `who2009_levels()` returns the rows of `ref_who2009_flour` for an
  availability and an extraction rate, with a stated rule for the
  boundary values (75 and 149.5 in `75-149`, 300 in `150-300`). The
  availability per person is the ratio of the weighted totals of grams
  and members (`survey::svyratio()`), not the mean of the households'
  grams per member; the help shows how to compute it.
* Food-group shares on the unfortified baseline (E1 corrected). New user
  table `food_groups` (`validate_food_groups()`), `food_group_intake()`
  (amount per AFE and day by household and food group, the foods without
  a group in `unclassified`) and `food_group_shares()` (share of each
  group in the mean apparent intake per AFE, a ratio of weighted totals
  by `survey::svyratio()` with a logit interval). The original
  (`scripts/08_grupos_alimentos.R`) computed the shares on the
  composition with enriched rice, pasta and bread, read a missing
  nutrient value as zero, dropped the groups under 1% and gave no
  standard error. `food_group_intake()` refuses a composition that has
  not passed through `unfortified_baseline()`; there is no legacy option,
  and `grupos_micronutrientes.csv` is not reproduced by the acceptance
  test. On `hces_example` the share of cereals, the group of the enriched
  pasta, falls from 37.2% to 27.3% (95% CI 20.9–34.8%) for folate and
  from 50.0% to 47.7% (39.8–55.8%) for iron when the baseline replaces the
  composition as linked.
* `estimate_households()` failed on a table keyed by household only, such
  as the result of `apparent_intake()` (`unique()` of a tibble without
  columns); it now estimates one group. Found while writing the report
  template.
* `use_report_template(path, lang)` copies a Quarto template of the
  country results report, in English or Spanish, laid out by the
  questions a decision-maker asks (risk by nutrient and by group, food
  sources, reach of each vehicle, who is left out, what each scenario
  would change, what the figures cannot answer), with the method in
  annexes mapped to STROBE-nut. Every number comes from the package;
  headlines choose the wording the intervals support and stop the render
  when an assumption fails. It renders as shipped on `hces_example`,
  which gains an invented socioeconomic domain, `expenditure_group`.
  `ggplot2`, `knitr` and `rmarkdown` join Suggests (used by the template
  and its tests only).
* `acquisitions` gains the optional column `expenditure_lcu`: the amount
  paid for the record, or its imputed value, in local currency units for
  the period of `period_days`. It is the only measure known for records
  without grams, and feeds the expenditure shares of the data readiness
  report. `hces_example` gains an invented one.
* `linkage_ladder(x, households)` follows the included records through
  the steps towards a nutrient value (with quantity, with grams, matched,
  validated) and gives the share kept at each step by records, weighted
  grams and weighted expenditure (data readiness report, DR3).
* `unmatched_foods()` becomes the work queue of the data readiness report
  (DR4), and its interface changes: it takes `households` (second
  argument) and counts only included records; grams are weighted by the
  household weight, so `qty_g_d_not_linked` and `share_grams` are now
  population figures over the included records (they were unweighted,
  over every record). New columns: `reasons`, `units_no_grams`,
  `expenditure_lcu_d_not_linked`, `share_expenditure`, `rank` and the
  coverage curve `cum_share_records`, `cum_share_grams`,
  `cum_share_expenditure`. `order` gains `"expenditure"`.
* `estimate_unlinked(design, x, by, measure)` estimates the share of the
  included records not linked to the composition table, by grams, records
  or expenditure, as a ratio of weighted totals with a logit interval;
  by domain it adds the difference from the rest of the population with a
  delta-method interval and the flag `differs` (DR5).
* `flag_precision()` adds the column `precision_status`: the first rule
  that applies of `small_cell` (`n < min_n`), `exact` (`se == 0`),
  `wide_interval` and `ok` (R7). `low_precision` keeps its meaning.
* Label table (`hces_schema("labels")`): `read_labels(file, needed)`
  reads and checks the labels of every code a report prints, listing every
  missing code in one error with the lines to add; `label_codes()` turns
  codes into a factor of labels in table order, with no fallback to the
  code (R2). `read_decisions(file)` reads the decisions taken with the data
  (`hces_schema("decisions")`, DR7).
* `readiness_inventory(tables, domains)` lists the variables and tables a
  survey supplies, essential or optional, with their missing share and
  the results sections that depend on them; it runs on tables that fail
  their contract (DR1). `readiness_checks()` gives the household statuses,
  the records lost before grams and each threshold (`min_records_used`,
  `min_coverage`, `min_linked_share`) with its value and whether it is
  met, computed as `inadequacy()` computes them (DR2).
* `readiness_verdict(inventory, checks, domains)` says, for each section
  of the results report and each domain, whether the data support it and,
  if not, why (`missing_input` or `threshold_not_met`) (DR8). Both reports
  compute it from the same inputs.
* `estimate_households(statistic = "median")`: where the interval of the
  median is undefined (`survey` returns `NaN` in a small domain), `se`,
  `ci_low` and `ci_high` are `NA` and the cell is counted in the audit log
  (`undefined_quantile_interval`) (P116).
* `use_report_template()` copies two reports that share their inputs
  (`_inputs.R`, one list `choices`), the labels of the analyst's codes
  (`labels.csv`), the package vocabulary (`terms.csv`) and the decisions
  taken with the data (`decisions.csv`), in English or Spanish: a data
  readiness report (`readiness.qmd`) and a results report (`results.qmd`)
  whose sections are rendered only where the
  readiness verdict enables them. No headline is generated; cells with
  fewer households than `choices$min_n` print a dash; an estimate with no
  variation in the sample leaves its table for one sentence; a scenario may be
  compared with another scenario (`choices$comparator`). The previous
  `report.qmd`, `_headlines.R` and `actions.csv` are removed.
* **Breaking:** `hces_example` is replaced by a realistic synthetic survey
  of 2,000 households (6 strata, 200 primary sampling units, unequal
  weights, design effects above 1), 46 foods, five nutrients (zinc added)
  and five cumulative scenarios, with the planted defects at survey-like
  rates and results calibrated to read like a survey. Values are still all
  invented; table, column, food and scenario codes change. The domains are
  `region`, `area` and `expenditure_group`. The former 40 households are
  kept as a test fixture. The report templates use the new codes and
  labels.
* Report templates: estimates are judged by `presentation_standard`
  (`ref_presentation_standard` in `_inputs.R`, replaceable) through
  `flag_presentation()`, with Korn-Graubard intervals for proportions; a
  suppressed estimate prints a dash, one flagged for review "†" (or is
  hidden with `choices$review = "suppress"`), one with an unreliable
  complement "‡"; zero-event estimates leave the tables for one sentence
  with `n` and the interval limit. `choices` gains `place`, `survey`,
  `vehicles` and `review` and loses `min_n`, `max_half_width` and `level`
  (now from the standard). **Breaking** for `_inputs.R` files written
  before.
* Report templates: `choices$energy_action` (`"keep"` or `"exclude"`) decides
  whether households with implausible energy enter the results; the shipped
  template excludes them and records the reason in `decisions.csv`, and the
  results report states its population at the start of the technical note.
  Tests: a registry test (titles, builders, appendix tables), one snapshot
  per exhibit, report and language, and a check of the feedback log
  (`docs/feedback/`).
* Vignette `getting-started`: the whole chain on `hces_example`, with one
  `ggplot2` figure by expenditure group. `knitr` is the vignette builder.
* Every function that takes a table returned by hcesfort refuses one whose
  key is missing or repeated (`hcesfort_error_key`), as a `bind_rows()` or a
  `left_join()` that fans out between two calls would leave it. Before, a
  repeated household was kept or dropped silently by the matching step and
  could change an estimate without notice. `estimate_households()` and
  `estimate_difference()` now record a change in the number of rows made
  outside the package, as the other steps do.
* `estimate_households()` with `statistic = "proportion"` (the default)
  refuses values outside [0, 1] (`hcesfort_error_value`). Before, an intake
  column gave an unclassed error of `survey`, or an estimate above 1
  labelled a proportion.
* Tests against sources outside the package (`test-anchors.R`): the three
  worked examples under Table 5.1 of FAO/WHO/UNU 2004 for
  `reference_energy()`, Table I-7 of IOM 2001 (p. 703) for the iron
  probability, the conservation of nutrients in `apparent_intake()`, and
  `survey::svycontrast()`, `survey::svyratio()` on the full design and
  `survey::svyciprop(method = "logit")` for the estimators. Five tests for
  mutations that survived the review v0.2 (a second key in
  `estimate_difference()`, `n_missing` by cell, a member exactly at an age
  boundary, two forms of one upper level, `NA` against `NaN` in a
  coverage). The golden chain now runs also on the test fixture with the
  optional columns (`household_share`, `yield_factor`, `age_months`,
  `meals_home_share`, member `weight_kg`) and a single-PSU stratum. No
  result of the package changed.
* The limits of the method are written where a user reads them: a section
  "What the figures are and are not" in `?inadequacy` and `?above_ul`, the
  README and the vignette. The EAR cut-point and the iron probability
  approach are defined on usual intake (IOM 2000b, pp. 73, 81 and 99; IOM
  2001, Table I-7, p. 703); the package applies them to apparent intake over
  `period_days`, so the results are shares of households to compare
  scenarios, not prevalences of inadequacy. `inadequacy()` and `above_ul()`
  write the note `apparent_intake_not_usual_intake` in the log, with the
  range of `period_days` of the records used (new note `period_days` of
  `apparent_intake()`).
* Under the average-content compliance model with a compliance below 1, no
  household receives the full level and the share above an upper level can
  be far below its upper bound. `above_ul()` flags each such scenario
  (`average_content_understates_ul`); the same levels at compliance 1 give
  the upper bound (on `hces_example`, folic acid: 0.59%
  as shipped, 19.7% at compliance 1). The note `compliance_below_one` of
  `apply_scenario()` now has one row per scenario, named in `detail`. The
  results report adds the note under the upper-level exhibit.
* `?flag_presentation` and departure S2 of the results report no longer
  call the standard conservative for a mean of probabilities: the width
  criteria are, the effective-sample-size criterion is in effect not
  applied. The tails of the iron probability cite their source (IOM 2001,
  Table I-7, p. 703, footnote d) instead of calling the rule a convention.
* The README describes the package as it is, with the chain on
  `hces_example`; README and `CONTRIBUTING.md` state the use of AI tools.
* An estimate whose households all have the same value (a mean, a median,
  a difference between identical scenarios, a constant probability) is
  returned with `se = 0` and no interval, and counted in the log
  (`no_variation`), as a proportion of 0 or 1 already was. A cell with no
  degrees of freedom (a domain inside one PSU) keeps its estimate and
  standard error, has no interval and no base warning, and is counted
  (`no_degrees_of_freedom`). New columns of the estimates: `interval_note`
  (why an interval is missing) and `n_effective`. `flag_precision()`
  calls a cell `exact` only when its values do not vary, not whenever
  `se == 0` (a standard error of 0 under `lonely_psu = "certainty"` with
  values that vary is not exact). In the results report, the zinc cells of
  zero prevalence lose their interval of width zero.
* The effective sample size of the NCHS standards is `n` divided by the
  design effect. `estimate_households()` now computes it from the variance
  of the values themselves (`n_effective`), which for a 0/1 outcome is the
  former `p(1 - p) / se^2`; for a mean of probabilities (iron) the
  former formula overstated it. `flag_presentation()` uses it. On
  `hces_example`, iron at 10% bioavailability, baseline: 1,242.6 instead of
  1,928 (the number of households, the cap); on the test fixture the
  national iron estimate moves from review to suppress (15.0 instead of
  36). Departure S2 of the report says so.
* The estimators fix the option `survey.adjust.domain.lonely` of `survey`
  at `FALSE` during the estimate and write it in the log
  (`adjust_domain_lonely`); a global `TRUE` changed the standard errors.
  PSU codes found in more than one stratum are counted in the log
  (`psu_in_several_strata`).
* Impossible values are refused: `level_mg_kg` above 1e6 mg per kg; a
  nutrient mass above 100 g per 100 g (columns in g, mg or ug; energy and
  equivalents have no upper bound); an `age_months` whose whole years
  differ from `age_years` (`hcesfort_error_value`; it was dropped
  silently).
* `apparent_intake()` counts the estimated households with zero edible
  grams (`zero_intake`); they keep an intake of zero.
* The results report states under the risk exhibits (R0, section 2 and the
  effect of each scenario) that the shares are of apparent, not usual,
  intake, in English and Spanish.
* Estimates of several variables or statistics can be stacked with
  `dplyr::bind_rows()` and passed to `flag_presentation()` or
  `flag_precision()` again: the key of the tables of
  `estimate_households()` and `estimate_difference()` now holds
  `statistic` and `variable` (since the key check of 12e.1 they were
  refused as repeated keys).
* A cell whose domain has no degrees of freedom (inside one primary
  sampling unit) has no interval whatever `df` says; with `df = "design"`
  or a number it had an interval of width zero and no note. Its `df` is
  that of the domain (0) and its `n_effective` is missing: its standard
  error cannot be estimated. `flag_precision()` gives such a cell, and a
  median whose interval is undefined, the status `no_interval` and
  `low_precision = TRUE` (it said `ok`); `flag_presentation()` sends it to
  review for its degrees of freedom. On `hces_example` and the test
  fixture no figure changes.
* `adult_equivalents()` takes `infant_food_share` and `milk_energy_cost`
  (P158): an infant's requirement `E` is charged as
  `E (s + (1 - s) c)`, with `s` the share eaten from the household's food
  (one number or a table by month) and `c` the dietary energy charged per
  unit of breast-milk energy (1 at par; 1.25 the full cost of FAO/WHO/UNU
  2004, section 7.2). `infant_food_share` is required when the members
  include an infant, and `milk_energy_cost` when a share is below 1; with
  `infant_food_share = 1` the result is that of the previous version and
  of the original analysis, exactly. **Breaking:** a call without
  `infant_food_share` on members with infants is now an error; add
  `infant_food_share = 1` to keep the previous result. The log notes the
  energy charged (`infant_energy`) and flags milk not charged
  (`breast_milk_energy_not_counted`). Every example, the vignette, the
  README and the report template pass `infant_food_share = 1`.
* `adult_equivalents()` takes `pregnancy_kcal` and `lactation_kcal` (P57):
  energy added to the requirement of each member flagged `pregnant` or
  `lactating`, required when a member carries the flag (0 keeps the
  previous result and the original analysis). Breast milk charged both to
  the mother (`lactation_kcal`) and through the infant (`milk_energy_cost`
  with a share below 1) is an error. **Breaking:** a call on members with
  these flags now needs both arguments; `hces_example` flags 77 pregnant
  and 64 lactating women, and every call on it passes
  `pregnancy_kcal = 0, lactation_kcal = 0`. New reference table
  `ref_energy_additions`: the seven values of FAO/WHO/UNU 2004, sections
  6.3 and 7.2, to choose from.
* The acquisitions contract gains an optional flag `fortifiable` (P159):
  `FALSE` for a vehicle food that could not have been fortified (own
  production, home processing), set by the adapter. `vehicle_coverage()`
  takes `fortifiable` (`"use"` or `"ignore"`, required when the column is
  present, refused otherwise) and always returns three new columns,
  `acquired_fortifiable`, `qty_fortifiable_g_d` and
  `qty_fortifiable_g_d_pc`: the coverage of the fortifiable vehicle of
  Aaron et al. (2017) next to the coverage of the vehicle in any form. A
  missing value counts as fortifiable and is flagged
  (`fortifiable_unknown`); the log counts the records not fortifiable and
  the households that acquired a vehicle only in a form that is not. On
  tables without the column the new columns equal the old ones.
* `apply_scenario()` adds the fortificant only to the fortifiable grams
  (`qty_fortifiable_g_d` of `vehicle_coverage()`): a vehicle of own
  production or home processing gets nothing (P159, R3-D5). `compliance`
  is now the share of the fortifiable vehicle that is fortified. The log
  notes, per vehicle, the fortifiable share of the grams of the estimated
  households (`fortifiable_share`). A `use` table built before this
  version is an `hcesfort_error_schema`. `who2009_levels()` uses the
  fortifiable flour (`qty_fortifiable_g_d_pc`), as WHO (2009) sets its
  levels on fortifiable flour.
* `hces_example$acquisitions` gains `fortifiable` (`FALSE` for own
  production, 2,544 of 44,942 records); the optional test fixture gains it
  for the wheat flour of every third household. Every call of
  `vehicle_coverage()` on them passes `fortifiable = "use"`; the report
  template has the choice `fortifiable_choice`. The baseline does not
  move; the scenarios do. Golden values of `hces_example`, before and
  after: folate added by `plus_oil`, mean 729.85 to 690.14 ug DFE per AFE;
  vitamin A under `plus_oil` 867.79 to 841.47 ug RAE; the difference in
  the share below the folate EAR under `wheat_flour` -0.2247 (SE 0.0094)
  to -0.2101 (SE 0.0095); households above the folic acid UL unchanged.
  New golden value: mean fortifiable wheat flour 21.17 g per AFE per day.
  In the results report on `hces_example`, the share below the
  requirement under the wheat flour scenario becomes 67.2% (was 66.3%)
  for iron, 25.5% (24.1%) for zinc and 13.1% (11.6%) for folate; with
  every vehicle, folate 1.8% (0.4%) and vitamin A 15.9% (11.7%). The
  shares without fortification do not change.
* The contract of `age_months` says what the validator checks since 12e.4:
  the total months since birth (P206).
* `missing_values()`: the work queue of missing composition values (P162,
  finding 8 of the review v0.2). Per nutrient, the foods with a linked
  record without a value, ranked by their weighted edible grams, with the
  share of grams that would carry a value once each is filled. The
  coverage gate of `inadequacy()` and `above_ul()` counts grams and cannot
  see a nutrient concentrated in few foods (10 g of liver without vitamin A
  among 400 g of rice passes a gate of 0.95); the list makes the foods
  visible. No threshold is added. `apparent_intake()` logs, per nutrient,
  the used records without a value and the number of their foods
  (`foods_without_value`); the `coverage` note of `inadequacy()` and
  `above_ul()` points to `missing_values()` for a nutrient below 1, and so
  does the error of the gate. The readiness report gains Table D3.1, the
  queue for the nutrients assessed. No figure changes.
* `apply_scenario(compliance_model = "all_or_nothing")` (P69, P163): a
  share `compliance` of each vehicle carries the full level and the rest
  none, a household has one or the other for the whole period, and the
  vehicles are independent. It returns a table of states
  (`hces_scenario_states`, key `scenario` + `state` + `household_id`, with
  `state` and `state_probability`): `2^k` states for a scenario with `k`
  vehicles of partial compliance. Every vehicle of a scenario must have one
  compliance. The log notes the states of each scenario, with their rows
  and approximate size in MB, and `vehicles_assumed_independent`. The new
  optional argument `max_states` (`NULL`, no limit, by default) stops a
  call before the rows are built when a scenario has more states (P213,
  P219); the report template sets it in `_inputs.R`.
* `inadequacy()` and `above_ul()` accept the table of states and return
  the expectation over the states (`p_inadequate`, `above_ul_added`,
  `above_ul_total`) and the expected amounts, equal to those of average
  content; log note `states_collapsed`. `estimate_households()` and
  `estimate_difference()` refuse the table of states.
  **Breaking (type):** `above_ul_added` and `above_ul_total` are numbers
  in [0, 1] for every input (they were logical; 0 or 1 under average
  content). No figure moves; code that tests them with `isTRUE()` or as
  logical must compare with 1.
* The two compliance models give the same mean intake and **are not
  ordered** in the share above an upper level or below a requirement: on
  `hces_example`, vitamin A above the UL under `plus_sugar` is 0.047% under
  average content and 0.033% under all or nothing (P218). `?above_ul`,
  `?apply_scenario`, the vignette and the report note no longer call the
  average-content figure understated without saying against what: the same
  levels at compliance 1 bound both.
* Results report: the choice `compliance_model` takes both models and the
  upper-level exhibit (R3.3) names it. The exhibit gains the column at
  compliance 1 (hollow point in the figure), the upper bound of the share
  above the upper level, whenever a compliance is below 1 (V3.1); a cell
  of zero households above stays in the table with its bound, and a
  nutrient leaves the exhibit for the sentence of zeros only when it is
  zero at compliance 1 too. On `hces_example`, folate above the folic acid
  UL with rice in the scenario: 0.4% as shipped, 17.63% at compliance 1;
  iron and vitamin A, 0 as shipped, now stay in the exhibit. The coverage
  exhibit (R1.1) shows, beside the households acquiring each vehicle, those
  acquiring it in a fortifiable form (hollow point), and R1.1 and the
  scenarios table (R3.1) note the fortifiable share of the grams of each
  vehicle, weighted (P210). The exhibits of R3.3 and of section 1 moved to
  the new template files `_upper.R` and `_coverage.R`.
* `ref_requirements` gains vitamin D (IOM 2011): EAR 10 µg and UL 100 µg
  for women 19–30 years, the UL on total intake (Summary Tables, p. 1112:
  unless otherwise specified, the UL represents total intake from food,
  water and supplements; vitamin D carries no footnote). The row was
  pending until the intake its UL applies to was read in the report.
* Report templates: wording revised. New notes say what the percentages of
  the linkage ladder are relative to, that the "yes/no" of a contrast is decided before rounding,
  which figures of the energy section are weighted, that the plausible
  energy range is a choice of the application, what the decisions table does
  and does not claim, and the unit of each criterion of the presentation
  standard. The axis of R1.4 starts at 0 and ends at the largest interval
  limit where every limit is 10% or less. No estimate changed.
* Report templates: new titles and section headings, the same in both
  languages. The exhibit of the households that acquire no vehicle has a
  heading of its own.
* `hces_example` gains 33 households that eat enough and buy no vehicle, more
  often in rural areas, in the south and at low expenditure (acquisitions:
  44,942 to 44,770). Before, that exhibit read 0% in nearly every group. The
  records of every other household are the same, but the results of the
  example change.
* Report templates: the value of a point at the edge of a panel is printed
  whole; the scenario without fortification has one name in tables and
  figures; the coverage section says how many households without adult female
  equivalents it counts, which the intake sections leave out. No estimate
  changed.
* Report templates, two corrections. A contrast that cannot be estimated,
  because one side has no grams or expenditure, was counted among those that
  do not differ; it is now reported as not compared. A nutrient of
  `choices$nutrients` without a row in `requirements` was printed as
  `"NA: NA"` in the method note; it is now named as not assessable.
* Corrections to the original ENGIH 2018 analysis will be recorded in this
  file, with the figures before and after, as each function is written.
  Errors of the original analysis are not ported; the list of those found is
  in `docs/analysis-map.md` (E1 to E26).
