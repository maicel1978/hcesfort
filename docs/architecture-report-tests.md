# The report test layer: what it is, what it costs, what to change

Written 2026-12-21, after a session in which the report tests failed three
times, none of the failures about what the report says. It is the global view
that the local fixes were missing; it proposes work, and changes nothing.

## 1. Three layers, measured

| Layer | Size | How it is tested |
|---|---|---|
| `R/` — contracts, estimators, the package | 79 files, 9,988 lines, 51 `export()` | 58 test files, ~3,800 expectations, no network and no knit |
| `inst/report/` — the analyst-editable template | 11 scripts, ~2,600 lines, plus 2 `.qmd`, 2 `terms.csv`, 2 `labels.csv`, `exhibits.csv` | only through a knit: 59 `test_that()` blocks across 5 files |
| `tests/testthat/` — the harness | `knit_report()` in `helper-report.R` | — |

The first layer is the package. The second is **not** package code: it is a
template that the analyst copies into a folder and edits, and the package
ships it. The third is what this note is about.

## 2. The brittle boundary

`knit_report()` returns the knitted Markdown of a report as **one string**,
plus the exhibit registry (`tables`, `figures`), the folder and the knit
environment. The string is what knitr writes, which is:

- prose from the `.qmd` and from `terms.csv`;
- tables as **raw HTML blocks of `tinytable`**, whose portability
  (`theme_html(portable = TRUE)`) is an inline `<script>` of JavaScript and
  its CSS, wrapped in a ```{=html}``` fence by `emit_table()` (the K15 fix);
- figures as a line of HTML (`<img>`, since this branch) or as a Markdown
  image (before it);
- HTML comments of guidance for the analyst.

Every test that greps that string is measuring, in part, the output of a
third-party renderer. When the renderer changes, or when the session state
makes it emit its script once instead of ten times, the test fails for a
reason that has nothing to do with the report.

## 3. The measurements that support the diagnosis

| Symptom | Number |
|---|---|
| References to the knitted string (`$md`, `strip_comments`, `title_lines`) in the report tests | **59** |
| References to structured objects (`$tables`, `$figures`, `$env`, `$dir`) | 146 |
| Places that implement the same "what is inside a fenced block" mask | **7** (`helper-report.R` twice, `test-report-registry.R`, `test-report-results.R`, `test-report-template.R` twice, plus `strip_comments()`) |
| Time to knit the results report once (both languages, as the suite does) | **514 s** |
| Knits per full suite (readiness ×2, results ×2, plus the template render test) | 5 |

Seven copies of the same knowledge is the definition of a missing helper, and
514 seconds is why iteration costs a turn per finding.

## 4. What it cost in one session

| Failure | Cause | Whose defect |
|---|---|---|
| A new test expected `"Coverage: "`; the label is `"Coverage of the vehicles"` | written from memory, never run | mine (RV18) |
| K2 failed on `tinytable_watch_rules()`, `querySelector(…)`, `rgb()` | the test read the renderer's script as prose | the test (RV19) |
| K2 failed again on `sum(…) %% 2` vs `0L` | `%%` returns a double | mine, one character |

None of the three was about a number, a sentence or a table of the report.
Two of the three were about the boundary described in §2.

## 5. The template already knew

`emit_table()` carries this comment:

```r
# HTML of tinytable, with its inline script, in a raw HTML block; print()
# does not, and Pandoc then reads the script as Markdown (code spans, K15).
```

So the template has already fought this battle once and solved it for the
renderer (`Pandoc`), not for the tests. That is the same asymmetry seen from
the other side: the string is not a stable interface, and both the template
and the tests keep discovering it separately.

## 6. Proposal, by risk

### Level 0 — done

The type of the zero (`c22fc83`). Nothing else.

### Level 1 — one helper, no new expectations (low risk, one commit)

Add to `helper-report.R`:

```r
# The Markdown a reader sees: without the guidance comments and without the
# fenced blocks, which are the raw HTML of tinytable (K15), not prose.
prose <- function(md) { … }
# The lines of the Markdown and the mask of the fenced blocks, computed once.
md_body <- function(md) { … }
```

and replace the 7 copies. No expectation changes, so a failure after this
change means the helper is wrong, not the report. Buys: one place to fix when
a renderer changes, and ~40 lines less duplication.

### Level 2 — assert on objects, not on text (medium risk, needs a decision)

Move to `$tables`, `$figures`, `$env$built` the checks that today grep the
string and are really about content: the tables a report prints, their notes,
the titles, the appendix. Keep in the string only the three checks that are
about layout: the figure is an element with its title as `alt` (A1), the
reader sees no code (K2), the appendix prints under the id.

Buys: most report tests stop depending on `knitr` and `tinytable` output.
Note the asymmetry that decides each case: a check about *what the exhibit
says* belongs to the object; a check about *how it is rendered* belongs to
the string.

### Level 3 — unit tests for the template (one stage, not one session)

The 11 scripts are tested only as a side effect of a knit. A
`test-template-units.R` that sources them into an environment and tests the
pure functions (`format_n()`, `pct()`, `collapse()`, `lower_first()`,
`axis_numbers()`, `exhibit_note()`, `html_attribute()`, `fill()`) would be
fast, would run on every change, and would have caught RV17 without a knit.

**First instance:** `template_function()` in `test-report-exhibits.R` pulls
one definition out of a script that cannot be sourced alone and evaluates it
against the fixtures of `exhibit_env()`. It tests `method_note()` in
milliseconds, and it is how RV17 is pinned.

Cost: the scripts are written to be sourced together and share state
(`verdict`, `choices`, `tables`), so this needs a fixture that defines that
state — which is what `exhibit_env()` in `test-report-exhibits.R` already
does, for one file. Extending it is the work.

**Level 2, worked example:** `docs/k2-another-optic.md` takes the test that
failed three times in one day and splits it into a vocabulary lint, a
structure check and a page gate.

## 7. What is not known

- Why K2 passed on the base commit with the same template, the same
  `tinytable` and the same helper. Recorded as unknown (RV19), not explained.
- Whether the other string-based tests are equally exposed. The cheap
  experiment is to upgrade `tinytable` in a copy and run the suite once: any
  test that fails then is one of the 59 of §3 and belongs to Level 2.
- Whether an analyst editing `inst/report/` can break the tests that ship
  with the package. Today the answer is probably yes, because the tests knit
  the shipped template on `hces_example`; an analyst's own tables never reach
  them.
