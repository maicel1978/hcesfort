# Quality review of the reports (2026-12-21)

- **Scope.** Everything a user of `use_report_template()` runs: the eleven
  scripts of `inst/report/` (`_inputs.R`, `_chain.R`, `_tables.R`,
  `_figures.R`, `_exhibits.R`, `_readiness.R`, `_verdict.R`, `_results.R`,
  `_coverage.R`, `_scenarios.R`, `_upper.R`), the two reports in both
  languages (`en/`, `es/`: `readiness.qmd`, `results.qmd`), the four tables
  they read (`exhibits.csv`, `terms.csv`, `labels.csv`, `decisions.csv`),
  `report.css`, and the package functions they call.
- **Method.** Every file read in full. Each exhibit traced from its row of
  `exhibits.csv` to its builder, its verdict gate and the note it prints.
  Every word printed checked against `terms.csv` and `labels.csv`. The
  package rules of `CLAUDE.md` checked against the template: classed
  errors, nothing silent, no hidden default, one place per rule, a test for
  every claim.
- **Not done.** No R in this container and no network to install it: every
  finding below comes from reading the code and its tests, and none of the
  fixes was executed. The commands of the last section are the first thing
  to run. The statistical method was not re-reviewed (it is tested against
  `survey` elsewhere); the adapter repository was out of scope.

## 1. Verdict

The template is in good shape: one registry, one printer, one verdict, every
word in a CSV, and a test suite that checks the reports as a reviewer
reads them rather than as a developer writes them. The review found **four
defects that a valid input can reach** (RV1 to RV4), two consistency
problems (RV5, RV6) and ten smaller observations (RV7 to RV16). RV3 to RV6
are fixed here, each with the test that guards it. **RV1 and RV2 were fixed
and then reverted**: what both need is a state the reports do not have, not
a patch, and it is specified in `docs/spec-not-assessable.md` (see RV20).
The ten others are recorded with the reason for leaving them.

Nothing found changes a number: the defects are about what the report
*prints* or *stops on*, not about what it computes.

## 2. What holds, and the evidence

| Property | Evidence |
| --- | --- |
| One place per rule | `exhibits.csv` is the registry; a builder does the table and the figure; `show_exhibit()` is the only printer; the verdict decides. `test-report-registry.R` fails if an exhibit has no title, no builder, no call, or no appendix table. |
| Every printed word comes from a CSV | `term()` and `lab()` are the only sources; a code without a label stops the render with the missing codes listed. `test-report-readiness.R` ("terms.csv labels the whole vocabulary") and the es/en parity test of both tables. |
| The analyst's file is separate | `_inputs.R` is the only file a survey enters, and every choice in it has no default (K12 test). `_chain.R`, `_tables.R` and the builders are evaluated, not edited. |
| Nothing silent | An absent essential input disables every section with a sentence; an absent optional one leaves one sentence; a suppressed estimate keeps its row with "—"; an implausible household leaves the estimates and enters the log. |
| Errors are the package's | `template_abort()` raises `hcesfort_error_argument`, so a report failure is caught like any other package error; and the template calls only exported functions (`test-report-template.R`). |
| The languages cannot drift | One code base for both, checked by comparing the chunk tokens of `en/` and `es/`; the same report on the same data. |
| The reports are tested as reports | They knit, print no code, give every figure a title, an axis title and a table, one meaning per mark, one sentence per zero event. Twelve tests of `test-report-readiness.R` and `test-report-results.R` map to the requirements R15–R24. |

## 3. Findings

Severity: **high** = a valid input stops the render or prints a wrong
figure; **medium** = a valid input prints "NA", nothing, or the wrong type;
**low** = robustness, naming or documentation; **note** = observation.

| Id | Sev. | Where | Finding | Action |
| --- | --- | --- | --- | --- |
| RV1 | medium | `_results.R` `method_note()` | A nutrient of `choices$nutrients` without a row in `requirements` was named as `NA` in the method note ("NA: NA"). | Reverted, then fixed on 2026-12-23 (`docs/spec-not-assessable.md` §7) |
| RV2 | high | `_readiness.R` `show_unlinked_domains()` | `any(x == "Yes")` over a `differs` column that can be missing: `if (NA)` stops the render. Reachable whenever one side of the contrast has a zero weighted total (`unlinked_contrast()` returns `NA`): a value with no grams, or `measure = "expenditure"` with no expenditure in that value. | Reverted, then fixed on 2026-12-23 (`docs/spec-not-assessable.md` §7) |
| RV3 | medium | `_exhibits.R` `disabled_sentence()` | A section or domain without a row in the verdict prints `character(0)`: the exhibit disappears with no sentence and no error. | Fixed |
| RV4 | high | `_scenarios.R` `scenario_table()` | `compliance` is optional in the schema of `scenarios` ("added as 1 when absent"); absent, the column was `numeric(0)` and `data.frame()` stops the results render. | Fixed |
| RV5 | medium | `_figures.R` `axis_numbers()` | `scales::label_number()`: `scales` is not in the DESCRIPTION, only inside ggplot2. Works by accident; breaks where ggplot2 is absent and check cannot see it. | Fixed |
| RV6 | low | `_coverage.R` `group_note()` | A local variable named `any` shadows the base function inside the function. | Fixed |
| RV7 | low | `_chain.R` `energy_range` | The audit detail is built with the English word "to" outside `terms.csv` ("500 to 6000 kcal"). It goes to the log, not to the report. | Recorded |
| RV8 | low | `_results.R` `scenario_comparators()` | `out[[seen[1]]]` indexes by position when the scenario column is numeric, so the comparator map is built from the wrong cells. The validation of `apply_scenario()` rejects a non-text code later, so the numbers are not wrong, the error is. | Recorded |
| RV9 | low | `_results.R`, `_scenarios.R`, `_upper.R` | `risk_args` and `s` are created inside `if (enabled("risk"))` in `_results.R`, while `iron_sensitivity()` and `above_ul_estimates(x = s)` read them from the environment. It holds because `scenarios` needs `risk`, but a new exhibit outside that chain would fail at knit time. | Recorded |
| RV10 | low | `_exhibits.R` `save_figure()` | `figure/` is never cleaned: the PNG of an exhibit removed from the registry stays in the folder. | Recorded |
| RV11 | low | `_chain.R` vs `R/readiness-verdict.R` | The list of absent inputs is rendered as `households$region` by the template and as `region` by the verdict detail: two texts for the same fact in one report. | Recorded |
| RV12 | low | `_tables.R` `display()`, `shown_value()`, `effect_display()` | `ifelse(hide, NA, value)` returns a logical column when every row is hidden, so the type of a column depends on the data. Harmless today (NA prints as "—"). | Recorded |
| RV13 | low | `_tables.R` `lower_first()` | Lower-casing the first letter mangles acronyms and proper nouns ("UL" → "uL", "ENGIH" → "eNGIH"). | Recorded |
| RV14 | low | `_chain.R` `check_choices()` | `place` and `survey` are not checked (a missing `place` gives a title ending in "NA") and `energy_lower < energy_upper` is not checked; the enumerated choices are. | Recorded |
| RV15 | note | `_coverage.R` `no_vehicle_by_domain()` | A household with no food records has `acquired` missing and leaves the denominator of "acquires no vehicle", as in R1.1. The rule is not stated in the note of the section. | Recorded |
| RV16 | note | `_tables.R` `print_table()`, `_exhibits.R` `exhibit_note()` | A constant `n` is dropped from the table and printed in the note only when `na.omit(n)` has one value: a table whose `n` is missing everywhere loses the column silently. | Recorded |

## 4. Fixed here

Each fix is the smallest change that removes the defect; each has a test.
RV1 and RV2 are not in this table: their fixes were reverted, see RV20.

| Id | Change | Test |
| --- | --- | --- |
| RV3 | `disabled_sentence()` aborts with the file to fix when the verdict has no single row for the section (and domain). | `test-report-exhibits.R`: an unknown section and an unknown domain raise `hcesfort_error_argument`; the row the fixture has still prints its sentence. |
| RV4 | `compliance` is `rep(1, nrow(sc))` when the column is absent, as the schema says. | `test-report-exhibits.R`: the table of a scenario without `compliance` says 100%, and 50% when it is 0.5. |
| RV5 | `axis_numbers()` returns a base `format()` with the thousands mark of `terms.csv`. | `test-report-exhibits.R` (V-D25) checks the labels of the axis; `test-report-template.R` (new) checks that no file of `inst/report/` calls a package the DESCRIPTION does not declare. |
| RV6 | The local variable is `every`. | No new test: the note already has one ("the members of each vehicle group"). |

The new test of RV5 is the one that will keep catching this class of
defect: `R CMD check` does not look inside `inst/`, so a package reached
with `pkg::` from the template is invisible to it. `template_packages()`
reads the scripts and the R chunks of the `.qmd` files, and the test
compares them with `Imports`, `Suggests`, `Depends`, `LinkingTo` and the
packages shipped with R.

## 5. Recorded, not fixed

| Id | Why it is left |
| --- | --- |
| RV7 | The log is data, not text of the report, and the bilingual vocabulary of `terms.csv` is for what a reader sees. The fix is a new `format` term (`"{lower} to {upper} kcal"` / `"{lower} a {upper} kcal"`), which adds a row that no report prints: do it only if the log will be shown. |
| RV8 | The visible output is not affected (the schema of `scenarios` requires text, and `apply_scenario()` aborts first with a classed error); the fix is one `as.character(codes)` and the test needs a knit of the whole results report. A candidate for the task that next touches `scenario_comparators()`. |
| RV9 | A refactor of the chain: move `risk_args` next to `intake` in `_chain.R` and give `above_ul_estimates(x)` no default. It cannot be verified without R, and the current order holds by construction; it belongs to the task that adds an exhibit to section 3. |
| RV10 | Emptying a folder at knit time is a behaviour change to verify in a render (a user may keep other files in `figure/`). One line, once verified: `unlink("figure", recursive = TRUE)` next to the registry. |
| RV11 | Both texts are defensible: the verdict names the variable, the sentence names the table and the variable. Decide one, then align `_chain.R` or the `detail` of `readiness_verdict()`, and say which in the design note. |
| RV12 | No visible effect today. The fix is `out[[value]] <- scale(e$estimate); out[[value]][hide] <- NA`, in three places; do it with the next change of `display()`. |
| RV13 | The rule is deliberate (P145) and the labels are short; a guard (`if (toupper(x) == x) return(x)`) would need a test with an acronym label. |
| RV14 | The downstream functions reject a bad value with a classed error; the template only adds a nicer message earlier. Add both checks to `check_choices()` with the style of the others. |
| RV15 | The rule is right (a household without records is not a non-consumer); what is missing is the sentence. Candidate for `_coverage.R` with a `note` term in both languages. |
| RV16 | Only reachable with a table whose `n` is missing everywhere, which no builder produces. |

## 6. Package-wide spot checks

The template is the part reviewed; these are the package-wide rules it
relies on, measured on this commit.

| Rule (`CLAUDE.md`) | Measurement | Result |
| --- | --- | --- |
| Functions of at most 40 lines of body | 79 files of `R/`, 9988 lines | None over 40 |
| Files of at most 300 lines | Largest: `estimate.R` 285, `data-reference.R` 268 | None over 300 |
| Classed errors | 153 calls of `abort_hcesfort()`, one bare `stop()` (`design.R:127`, a re-raise) | Holds |
| No line over 80 columns | `R/`, `inst/report/`, `tests/` | Holds |
| Tests | 58 files, 611 `test_that()` blocks, 51 exported functions | Every export has tests |
| Coverage | 99.36% before this session; the 28 missed lines are the guards closed by `test-coverage-gaps.R` | See `docs/coverage.md` |
| No marker left in the tree | No `TODO`, `FIXME`, `XXX` | Holds; `SOURCE PENDING` appears only as an accepted value of `source` |

What the package does **not** verify today, and this review did not either:
the declared-package rule of `inst/` (now a test, RV5), the language of the
audit log (RV7), and the two renderings of an absent input (RV11).

## 7. How to verify this review

```r
# The whole suite, including the three new tests of the exhibits and the
# new guard test of the declared packages.
devtools::test()

# The two reports, on the shipped example, in both languages.
for (lang in c("en", "es")) {
  dir <- tempfile()
  hcesfort::use_report_template(dir, lang)
  withr::with_dir(dir, {
    quarto::quarto_render("readiness.qmd")
    quarto::quarto_render("results.qmd")
  })
}
```

To see RV4 fail before the fix and pass after it, in a copy of the
template: add `scenarios$compliance <- NULL` after `_inputs.R` and render
`results.qmd`; R3.1 is the table of the scenarios. To see RV2, pass a
domain with one value whose households have no expenditure and
`measure = "expenditure"`: the methods of `estimate_unlinked()` return a
missing `differs` for that cell and the render stops. That is the behaviour
the branch leaves in place until the specification is implemented.

The three things worth deciding as maintainer:

1. Whether RV7 (the audit log in English) is a defect or a decision.
2. Whether the list of absent inputs is said once, in the words of the
   verdict (RV11).
3. Whether `figure/` is emptied at knit time (RV10), which changes a
   folder the analyst owns.

## 8. Found by running, not by reading (2026-12-21)

The first execution of this work, on the maintainer's machine and on a merge
of `desarrollo-v0.1` with these commits, produced two failures that the review
of the sources had not seen.

### RV17. The bioavailability note names the first nutrient for every row

**Reverted for a debate and fixed after it** (RV21, `docs/debate-rv17.md`):
two commits, the call site and a guard in `fill()`, each with its test. The
text below is the finding.

`_results.R::method_note()` built the per-nutrient text with

```r
b <- ifelse(is.na(m$bioavailability), "", paste0(
  ", ", fill(term("bioavailability", "note"), nutrient = lower_first(name)),
  " ", pct(m$bioavailability, 0), "%"
))
```

`fill()` is `gsub()` with one substitution string, so a vector of names keeps
`name[[1]]` in every element and `gsub()` warns *argument 'replacement' has
length > 1 and only the first element will be used*. With vitamin A (no
bioavailability) and iron (10%) the note of iron reads "vitamin A
bioavailability 10%": a wrong label in a report sentence, plus a warning on
every render.

Fixed: one substitution per nutrient with `vapply()`. Same output when there
is one nutrient; correct labels and no warning when there are more.

**The same trap is still open in `fill()`**: it silently truncates any
replacement of length > 1. The other nineteen call sites of `inst/report/`
pass a scalar (checked by reading them: the only ones that could pass a vector
are `_scenarios.R:105` with `cmp` and `_readiness.R:188` with `level`, and
both are scalars there), so a guard was **not** added: it would change a
shared helper on the strength of a reading, not a run. Candidate follow-up:
make `fill()` stop when a value has length > 1.

### RV18. A test of this branch asserted the wrong label

`test-report-exhibits.R` expected `disabled_sentence("coverage")` to start
with "Coverage: "; the label of that section in `en/terms.csv` is "Coverage
of the vehicles". The test was written from memory of the report, never run.
Fixed in the same commit: a test that asserts a label must take it from
`terms.csv`, or it tests the memory of its author.

### RV19. K2 measured the script of `tinytable`, not the report

`test-report-results.R` asserts that no code reaches the results report: no
`name()`, no backtick, no internal code of `labels.csv`/`terms.csv`. It ran
the check on the whole Markdown, and the Markdown contains the tables, and
the tables are `tinytable::tt()` objects written by `emit_table()` as a
`{=html}` block whose portability (`theme_html(portable = TRUE)`) is an
inline `<script>` of JavaScript. The text of that script is

```
tinytable_watch_rules()  table.querySelector(`[data-row="…"]`)  rgb()  …
```

so both assertions failed in both languages, on text no reader can see.

The honest part: **why the same assertions passed on the base commit is not
established.** The same template, the same `tinytable` in the same library
and the same knit helper were used, and the base produced no failure. The
difference was not found; the plausible candidates are an order-dependent
state of `tinytable` in the session, or a version of the package in the
library that day. It is recorded here as unknown rather than explained away.

The fix follows the evidence and the lowest-risk rule: **the test, not the
template.** The two prose checks now run on the lines outside fenced blocks,
and the column-code check keeps running on the whole text, tables included,
because that is where a code would leak as a header. A guard was added so
the change cannot go vacuous: an odd number of fences fails the test instead
of flipping the mask and leaving it nothing to check.

Nothing in the report changes: the tables are still raw HTML with their
script, which Pandoc keeps out of the reader's view.

### RV20. RV1 and RV2 did not need a patch: they needed a third state

The maintainer asked the question the patches had skipped — what does this
mean *in nutrition and in statistics* — and the answer sent both back.

`NA` is not a finding. A nutrient without an EAR (calcium, vitamin K,
potassium, fibre, choline, water have only an adequate intake) cannot be
assessed by the probability approach: the honest output is "not assessable"
with the reason, not `NA` and not silence. RV1's patch removed the `NA` and
with it the nutrient, which is the same defect with better manners.

RV2's patch was worse than the crash. `any(d$differs %in% "TRUE")` turns
`NA` into `FALSE`, so a domain with a side that has no households is
reported as "no domain differs" — a null result nobody measured, which is
the one output a reviewer must never accept. Stopping the render is
inelegant, but it does not lie.

Both are therefore reverted, and `docs/spec-not-assessable.md` writes what
they need: two reasons from a closed list (`no_requirement`,
`one_side_empty`), two sentences, the completeness invariant (assessed plus
not assessable equals the nutrients of the analysis, and anything else stops
the render naming the item) and the four rules. The rule to remember is the
fourth: an error stops the render, a data condition is printed.

RV17 stays fixed. It is the one of the three that corrects a sentence that
is false — every row of the note borrowing the first nutrient's
bioavailability — and it has no alternative outside R.

### RV21. RV17 came out, was debated, and came back as a class

RV17 was the last patch standing, on the argument that it corrects a false
sentence. The maintainer asked for the opposite of a patch: the incidence on
the whole system measured first, several points of view, and the solution of
least risk. So it came out of the branch and `docs/debate-rv17.md` was
written instead: the 29 call sites of `fill()` classified by the mechanism
that keeps each argument scalar (28 by construction, 1 wrong), four
candidates with their radius, and five consequences a reader of the diff
would not see — the template is copied and never overwritten, so a fix
reaches new projects only; the knit hides the warning, so `WARN 0` does not
prove the sentence; the defect speaks two languages with different words.

The debate closed the same day, with the five readings recorded in §7 of
that document: the site is fixed (it is a sentence a reader meets in the
first exhibit of the results report), and so is the class, because `fill()`
invited the error and the knit hid the warning. Two commits, two tests.

The lesson worth keeping is the one about the tests: the published example
**cannot** show this defect — its nutrients start with iron, the only one
with a bioavailability factor — so a test that knits the shipped report would
have passed before and after. The fixture has to be built to fail, and
`template_function()` now makes that cheap: it pulls one function out of a
script that cannot be sourced alone and tests it in milliseconds.

### RV22. K2 was asking the right question in the wrong place

Three repairs of K2 in one day — RV18, RV19 and the type of the fence guard —
none of them about the report. `docs/k2-another-optic.md` is the
reformulation the maintainer asked for: K2 asks a question about the page and
measures the Markdown, which is a program with text in it. A backtick on the
page has three owners (the vocabulary of the CSVs, a printer, the renderer)
and a boolean cannot say which, so the test is replaced in the plan by three
levels in three places: the vocabulary, checked on the CSVs in milliseconds;
the structure of the raw HTML blocks, checked on the Markdown where the knit
is already paid for; and the page, checked in the render gate where Quarto
exists. Nothing is changed here: it is the section where the problem gets
posed better, and the cheapest experiment is the level-1 lint.

### RV23. Five strings of the published CSVs carry the vocabulary of the code

Found by the level-1 lint of `docs/k2-another-optic.md` §8, which was run
before it became a test, and found **in milliseconds** — no knit, no render,
and no chance for the published example to hide it, because the example
never reaches the branches those strings belong to.

Four codes, the same rows in both languages: `no_energy` (a backtick and
`choices$energy`, printed by **both** reports), `missing_values`,
`energy_exclude` and `energy_keep`. Only the first reaches a reader, and it
is fixed in the two `terms.csv`: "Energy is not assessed: the survey has no
energy intake." The other three stay, and the reasoning is the scope of the
lint rather than a matter of taste: the readiness report speaks to the
analyst, and there `fill_composition()` in monospace is the instruction to
run, not a leak.

The test that keeps it: `test-report-vocabulary.R`, four rules over the two
CSVs of each language, the vocabulary of the four scripts that `results.qmd`
sources and the readiness report does not, and the parity between the two
languages.
