# Test coverage

How to read a `covr::report()`, how to turn it into work on the package, and
what the report of 2026-12-21 said. The tests that close its 28 missed lines
are in `tests/testthat/test-coverage-gaps.R`.

## What covr measures

`covr::package_coverage()` installs the package, runs the tests under a
counter set on every top-level expression of `R/`, and counts how many times
each line ran. A line is **relevant** when it can run (a comment, a blank
line, a bare `}` and a roxygen block are not), **covered** when it ran at
least once, and **missed** when the tests never reached it.

Three consequences:

1. Coverage counts *lines*, not conditions. `if (a && b)` with `b` never
   `TRUE` is 100% covered; the case `b` is a branch the report does not see.
2. One hit is enough. A line covered once has the same weight as a line
   covered four thousand times, and nothing says the result was asserted.
3. A line covered only by a test that later fails is not covered: the count
   is taken from the tests that run.

So the number answers only one question: *which code has never been run by
the test suite?* It says nothing about whether the code is right.

## How to run it

```r
# Everything; `type = "tests"` runs tests/testthat, not the examples.
cov <- covr::package_coverage(type = "tests")
covr::percent_coverage(cov)      # the one number, 99.36 in this report
covr::report(cov)                # the HTML report, opened in the browser
browseURL(covr::report(cov, file = "coverage.html"))  # without opening it
```

The report is one self-contained folder (`coverage.html` plus `lib/`). It is
a working file: do not commit it (add `coverage.html` and `lib/` to
`.gitignore` if they appear in the tree; the package keeps generated files
out of the repository).

Useful views of the same object:

```r
# Only the missed lines, one row per line, ready to filter.
missed <- covr::zero_coverage(cov)
as.data.frame(missed)[, c("filename", "first_line", "last_line")]

# Coverage of one file, or of one function.
covr::file_coverage("R/risk-checks.R",
                    "tests/testthat/test-coverage-gaps.R")
covr::function_coverage("grams_used_share", cov)

# Conditions, not lines (covr >= 3.6.0): the branches of every `if`.
covr::branch_coverage(cov)
```

`covr::report()` in the console opens the same HTML; while the report is
open, R is blocked on it. `covr::percent_coverage()` is the number to watch
by hand; CI runs it on every pull request.

## How to read the report

* **Files tab** — one row per file of `R/`: `Lines` in the file, `Relevant`
  (executable), `Covered`, `Missed`, `Hits/line` (how many times an average
  executable line ran; a low value points at code the tests touch once) and
  `Coverage`. Sort by `Missed` to see where the work is.
* **Source tab** — the file with every line coloured: green ran (the number
  of hits is in the left column), red was never reached, grey cannot run.
  The red lines *are* the to-do list: they are the paths the package takes
  only when something unusual happens, which is exactly what a survey
  analyst meets in the field.
* **Totals** — 9585 lines, 4364 relevant, 4336 covered, 28 missed, 99.36%.

## The report of 2026-12-21

66 of the 79 files were already at 100%. The 28 missed lines were 13 files:

| File | Lines | The line | Where it is tested now |
| --- | --- | --- | --- |
| `R/report-template.R` | 72–75 | the copy of the template failed | `use_report_template()` with a file where the folder should be |
| `R/readiness-domains.R` | 93–96 | `households` not given | the check called without it |
| `R/scenario-log.R` | 89–95 | same households, one without use estimated | intake and use built by hand |
| `R/scenario-log.R` | 161 | outlier decision missing from one table | a table without the attribute |
| `R/risk-checks.R` | 18, 25 | `min_coverage`/`min_records_used` not given | the two checks called without it |
| `R/risk-checks.R` | 70 | the log has no `all` row of grams | a log without it |
| `R/risk-checks.R` | 146 | `requirements` is not a data frame | `inadequacy()` with a number |
| `R/validate-survey.R` | 87 | more than five orphan ids | seven orphan members |
| `R/afe-energy.R` | 16 | the energy table has no `year` rows | adults only, monthly table |
| `R/inadequacy-log.R` | 92 | the log has no `period_days` row | an intake assembled by hand |
| `R/design.R` | 127 | another error of `survey` | an error that is not about a PSU |
| `R/estimate-unlinked-helpers.R` | 75 | a side of the contrast is empty | the whole design, and none of it |
| `R/estimate-difference.R` | 74 | a group with no reference group | a nutrient assessed under one scenario |
| `R/intake-log.R` | 124 | no used record with `period_days` | the row builder alone |
| `R/estimate.R` | 221 | no standard error for the design effect | the helper with `se = NA` |

All 28 are guards: code that runs when an input is wrong or a table is
unusual. Sixteen are reached through the exported function, because the
mistake is one a user can make; the rest are reached in the helper, because
the exported function cannot produce the condition (its own check runs
first) but the guard is still the place where the rule is written down.

**Not verified yet.** The session that added these tests had no R: re-run
`covr::package_coverage()` before trusting the new number, and fix the test
that fails. See `docs/handoff.md`.

## From a report to work on the package

1. **Sort by `Missed`, open the red lines, and ask what has to be true for
   each to run.** An error branch means an input the package refuses, and
   that input is a real survey: a table with two households in one PSU, an
   acquisitions table whose ids are text, a requirements table without
   `cutpoint_valid`.
2. **Write the test that reproduces the user's mistake, not the line.** Call
   the exported function with the bad table and assert the class, the fields
   (`err$table`, `err$n`, `err$columns`) and the part of the message that
   tells the user what to do. A test of the helper alone keeps the line
   green and does not prove the function refuses anything.
3. **Work out the expected value by hand in the test**, as the other tests
   do. A test that recomputes the result with the same code it tests covers
   the line and proves nothing.
4. **If the line cannot be reached, decide what it is for.** Three honest
   endings: delete it (the condition cannot happen and the branch is dead);
   move the guard to where it can be reached (the caller checks first, so
   the caller is the place); or keep it and mark it, see below.
5. **Re-run `covr::package_coverage()` and `devtools::test()`** and read the
   difference. A new red line means a test that stopped running early.

## Lines that may stay uncovered

A defensive line that no test can reach without faking an object the package
never builds is not a bug, but it has to be declared:

```r
# nocov start
if (impossible) {
  abort_hcesfort(...)
}
# nocov end
```

The comment must say why, next to the block. `# nocov` hides the line from
the report; it does not hide it from the reader, so use it for conditions
that cannot happen, never for code that is hard to test. In this package
none of the 28 lines needed it: each one is a rule a user can break.

## What the number hides

* **Skipped tests.** Tests with `skip_if_not_installed("tinytable")` or
  `skip_if(Sys.which("quarto") == "")` do not count in a session without
  those tools: the code of `inst/report/` is covered only where Quarto is
  installed (CI installs it on one runner).
* **Assertions.** A test that calls a function and asserts nothing covers
  every line it runs.
* **The other branch.** Use `covr::branch_coverage()` for the conditions of
  every `if`; a line can be green while the case that matters never ran.
* **Message quality.** Nothing checks that an error says how to fix the
  problem: that is a test of the message (`expect_match(conditionMessage(err),
  ...)`), and the tests above add it where the branch is new.

## Coverage in CI

`.github/workflows/test-coverage.yaml` runs `covr::package_coverage()` on
every pull request and stops below 90%. Once the tests of this session are
verified, raise the threshold to 95%: at 99.36% a drop of a few points means
a new file arrived without tests.
