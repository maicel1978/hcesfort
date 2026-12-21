# The guards that the coverage report of 2026-12-21 left uncovered (covr
# 4.1.0: 28 lines in 13 files, 99.36% of 4364 relevant lines; see
# docs/coverage.md). Every test reaches one guard with the smallest input
# that triggers it: a table built by hand with the columns the guard reads,
# or the helper called without the argument its caller always passes. The
# comment of each test names the file and the mistake the guard catches,
# because that mistake is what the test has to reproduce.

test_that("min_coverage and min_records_used have no default", {
  # risk-checks.R: the public functions pass the argument even when the user
  # gave none, so the guard is tested where it reads it.
  err <- expect_error(check_min_coverage(), class = "hcesfort_error_argument")
  expect_identical(err$arg, "min_coverage")
  err <- expect_error(check_min_records_used(),
                      class = "hcesfort_error_argument")
  expect_identical(err$arg, "min_records_used")
})

test_that("readiness_checks() without households is an argument error", {
  # readiness-domains.R: readiness_checks() always passes the table.
  err <- expect_error(check_domains_arg(NULL),
                      class = "hcesfort_error_argument")
  expect_identical(err$arg, "households")
})

test_that("an intake whose log has no period reports it as not recorded", {
  # inadequacy-log.R: the log of apparent_intake() always has the row, so
  # only a table assembled outside the package lacks it.
  intake <- new_hces_tbl(
    data.frame(household_id = 1:2), "hces_intake",
    audit = audit_row("apparent_intake", "nutrient_content", "input", "all",
                      2L, 2L),
    key = "household_id"
  )
  row <- usual_intake_row("inadequacy", intake)
  expect_identical(row$detail,
                   "period_days of the records used: not recorded")
})

test_that("a log without the grams row has no share of grams used", {
  # risk-checks.R: grams_used_share() reads the `all` row of
  # apparent_intake(); without it the share is missing, not zero.
  x <- new_hces_tbl(
    data.frame(household_id = 1), "hces_intake",
    audit = audit_row("apparent_intake", "excluded", "excluded", "no_qty",
                      1L),
    key = "household_id"
  )
  expect_true(is.na(grams_used_share(x)))
})

test_that("requirements that are not a table reach their schema error", {
  # risk-checks.R: check_cutpoint_columns() lets a non-table through and
  # check_requirements() says what is wrong with it.
  expect_error(inadequacy(as_run(), 1, min_coverage = 0,
                          min_records_used = 0),
               class = "hcesfort_error_schema")
})

test_that("another error of survey keeps its own message", {
  # design.R: only the error about a single PSU becomes a classed error;
  # anything else is re-raised as it came.
  err <- expect_error(with_lonely_psu(es_design(), stop("boom")))
  expect_identical(conditionMessage(err), "boom")
})

test_that("a contrast with an empty side has no estimate", {
  # estimate-unlinked-helpers.R: a cell that is the whole design, or none of
  # it, has no other households to compare with.
  h <- list(num = c(1, 0, 1, 0, 1, 1, 0, 1), den = rep(1, 8))
  expect_true(all(is.na(unlinked_contrast(es_design(), h, rep(TRUE, 8),
                                          0.95))))
  expect_true(all(is.na(unlinked_contrast(es_design(), h, rep(FALSE, 8),
                                          0.95))))
})

test_that("the effective sample size is missing without a standard error", {
  # estimate.R: the design effect is s^2 / se^2, so it needs the error.
  d <- stats::update(es_design(), .y = c(1, 0, 1, 0, 1, 0, 1, 1))
  expect_true(is.na(effective_n(d, NA_real_, 8)))
})

test_that("a difference without a reference group is missing", {
  # estimate-difference.R: a group of a scenario that the reference scenario
  # does not have cannot be paired, and its difference is missing, not an
  # error. Here `folate` is assessed under `fort` only.
  x <- new_hces_tbl(
    data.frame(
      scenario = rep(c("base", "fort", "fort"), each = 8),
      household_id = rep(1:8, 3),
      nutrient = rep(c("iron", "iron", "folate"), each = 8),
      p = rep(c(1, 0, 1, 0, 0, 1, 0, 1), 3)
    ),
    "hces_inadequacy", key = c("scenario", "household_id", "nutrient")
  )
  out <- estimate_difference(es_design(), x, "p", reference = "base")
  expect_identical(nrow(out), 2L)
  expect_identical(out$scenario, rep("fort", 2))
  expect_identical(out$nutrient, c("iron", "folate"))
  expect_true(is.na(out$estimate[out$nutrient == "folate"]))
  expect_true(is.finite(out$estimate[out$nutrient == "iron"]))
})

test_that("the period of the records used needs a used record with days", {
  # intake-log.R: without the column, or without a used record that has it,
  # there is no period to report and no row.
  x <- data.frame(household_id = 1:2, period_days = c(1, 1))
  expect_null(period_row("apparent_intake", x, c(FALSE, FALSE)))
  expect_null(period_row("apparent_intake", x[1], c(TRUE, TRUE)))
})

test_that("a household estimated in intake without use is a join error", {
  # scenario-log.R: the households are the same, but one of them has no use
  # estimated, which is what happens when `use` comes from filtered grams.
  # `afe` is in both tables because check_scenario_basis() reads it before
  # the branch under test: a table without the column warns and still
  # passes, which is a fixture that lies about the real tables.
  x <- new_hces_tbl(
    data.frame(household_id = 1:2, intake_status = "estimated", afe = 1),
    "hces_intake", key = "household_id"
  )
  use <- new_hces_tbl(
    data.frame(household_id = 1:2, level = "vehicle", vehicle = "flour",
               use_status = c("estimated", "no_food_records"), afe = 1),
    "hces_vehicle_use", key = c("household_id", "level", "vehicle")
  )
  s <- data.frame(scenario = "s1", vehicle = "flour")
  err <- expect_error(check_scenario_use(x, use, s),
                      class = "hcesfort_error_join")
  expect_identical(err$n, 1L)
  expect_match(conditionMessage(err), "without use estimated")
})

test_that("an outlier decision that was not recorded says so", {
  # scenario-log.R: a table copied without its attribute is compared as
  # "not recorded" instead of being left out of the comparison.
  x <- new_hces_tbl(data.frame(household_id = 1, afe = 1), "hces_intake",
                    key = "household_id")
  use <- new_hces_tbl(data.frame(household_id = 1, afe = 1),
                      "hces_vehicle_use", key = "household_id")
  attr(use, "outlier_decision") <- "none"
  err <- expect_error(check_scenario_basis(x, use, NULL),
                      class = "hcesfort_error_join")
  expect_match(conditionMessage(err), "not recorded", fixed = TRUE)
})

test_that("more than five orphan ids are counted, not listed", {
  # validate-survey.R: the message names five ids and says how many more.
  m <- data.frame(
    household_id = c(9L, 9L, 10L, 11L, 12L, 13L, 14L), member_id = 1:7,
    age_years = 30, sex = "female"
  )
  err <- expect_error(
    validate_survey(fixture_households(), m, fixture_acquisitions()),
    class = "hcesfort_error_join"
  )
  expect_identical(err$n, 7L)
  expect_match(conditionMessage(err), "...", fixed = TRUE)
})

test_that("a template that cannot be copied is an argument error", {
  # report-template.R: the folder cannot be created because a file is in its
  # place, so nothing is copied and the error names the argument.
  file <- withr::local_tempfile()
  writeLines("x", file)
  err <- expect_error(
    suppressWarnings(use_report_template(file.path(file, "template"))),
    class = "hcesfort_error_argument"
  )
  expect_identical(err$arg, "path")
})

test_that("without yearly rows every member from one year is an adult", {
  # afe-energy.R: with no `year` rows of the energy table there is no
  # tabulated child interval, and the BMR equation covers every member of
  # one year or more.
  afe <- adult_equivalents(
    afe_members()[1:2, ], reference_kcal = 2000,
    weight_kg = c(female = 50, male = 70), pal = 2,
    energy = afe_energy()[afe_energy()$age_unit == "month", ],
    bmr = afe_bmr(), infant_food_share = 1, pregnancy_kcal = 0,
    lactation_kcal = 0
  )
  # Woman of 30 years: (10 x 50 + 500) x 2 = 2000 kcal; man of 40 years:
  # (10 x 70 + 500) x 2 = 2400; the household 4400 kcal, AFE 2.2.
  expect_equal(afe$energy_kcal_d, 4400)
  expect_equal(afe$afe, 2.2)
})
