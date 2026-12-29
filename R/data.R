#' Synthetic example survey
#'
#' An invented household survey of realistic size, with every table
#' hcesfort takes as input, for examples, the report templates and
#' vignettes. **All values are invented**: nothing comes from a real
#' survey, food composition table or fortification standard, and the
#' numbers must not be used for analysis. The tables are plain data frames
#' in the standard schemas ([hces_schema()]); they pass the validators of
#' the package.
#'
#' The sample has 3 regions by urban and rural area (6 strata) and 200
#' primary sampling units of 10 households, so 194 design degrees of
#' freedom. Weights are unequal (a base weight of the stratum times a
#' factor of the unit), and households of one unit are alike in wealth and
#' in what they acquire, so design effects are above 1, as in a real
#' survey. Household size falls with wealth.
#'
#' The data contain, at rates of a real survey, the cases the package has
#' to handle and count: households that did not answer the food module and
#' households without acquisitions; about 1% of households with a short
#' food list that holds no fortification vehicle, most of them below any
#' plausible energy, and nearly 2% that eat enough and acquire none, more
#' often rural, southern and of low wealth; members without age or
#' sex (their households have no adult female equivalents); acquisitions
#' without quantity or unit, left out by the section rule, with a quantity
#' ten times too large, or in a unit without factor (`"sack"`); milk in
#' cups, a
#' volume unit without a density for milk; two recall periods (7 and 30
#' days); an unmatched food, an unvalidated match and a food without edible
#' portion; a missing nutrient value; two enriched foods with the rules
#' that remove what enrichment added (by reference foods and by the amount
#' added); a food with two vehicles; a scenario level given for a
#' compound; a food without group.
#'
#' Quantities were calibrated so that results read like a survey: the
#' median apparent energy intake is near the requirement of the reference
#' woman of the examples; the share below the requirement of iron, zinc,
#' folate and vitamin A without fortification lies between 20% and 80%
#' and falls from the lowest to the highest expenditure quintile; among
#' households with plausible energy, only folic acid passes its upper
#' level, and only in the scenarios that fortify rice.
#'
#' Until 2026-11-14 `hces_example` was a dataset of 40 households; it is
#' kept as a fixture of the test suite.
#'
#' @format A list of eleven elements:
#' \describe{
#'   \item{households}{2,000 households with three domains: `region`
#'     (`"north"`, `"central"`, `"south"`), `area` (`"urban"`, `"rural"`)
#'     and `expenditure_group`, weighted quintiles of food expenditure per
#'     member (`"Q1"`, the lowest, to `"Q5"`; missing for households that
#'     did not answer the food module).}
#'   \item{members}{Members of the households, with age, sex and pregnancy
#'     and lactation flags.}
#'   \item{acquisitions}{Food acquisitions in survey units, with the
#'     origin, an expenditure (`expenditure_lcu`, the value imputed to
#'     own production and gifts) for every record, also those without
#'     quantity or unit factor, and `fortifiable` (`FALSE` for own
#'     production, the rule of the invented adapter).}
#'   \item{unit_factors}{Factors from survey units to grams, millilitres
#'     or pieces.}
#'   \item{crosswalk}{The 46 survey foods matched to the composition
#'     table.}
#'   \item{nutrients}{Named character vector of units for
#'     [nutrient_registry()]: energy, iron, zinc, folate and vitamin A.}
#'   \item{composition}{An invented composition table, per 100 g edible
#'     portion, with an enriched wheat flour used as a reference.}
#'   \item{enrichment}{What enrichment added to the enriched pasta and
#'     breakfast cereal, for [unfortified_baseline()].}
#'   \item{vehicles}{Fraction of each food that is a fortification
#'     vehicle (rice; wheat flour, bread and pasta, in the group
#'     `"wheat_flour"`; maize flour; sugar; vegetable oil; a biscuit that
#'     carries flour and sugar).}
#'   \item{scenarios}{Five invented scenarios, each adding to the one
#'     before: wheat flour with iron, zinc and folic acid (`"wheat_flour"`);
#'     the same plus maize flour (`"plus_maize"`); plus rice with iron and
#'     folic acid (`"plus_rice"`); plus vitamin A in sugar (`"plus_sugar"`);
#'     plus vitamin A in oil (`"plus_oil"`). Levels and compliance are
#'     invented; iron rows name a compound.}
#'   \item{food_groups}{An invented grouping of the survey foods, for
#'     [food_group_intake()]; salt has no group.}
#' }
#' @source Invented by the package authors; built by
#'   `data-raw/hces_example.R` from `data-raw/example_foods.csv` in the
#'   source repository.
#' @examples
#' survey <- validate_survey(
#'   hces_example$households, hces_example$members,
#'   hces_example$acquisitions
#' )
#' audit_log(survey$acquisitions)
#' nutrients <- nutrient_registry(hces_example$nutrients)
#' validate_composition(hces_example$composition, nutrients)
"hces_example"
