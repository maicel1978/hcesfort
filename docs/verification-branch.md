# Verification and acceptance runbook: branch `arena/48ef626e-hcesfort`

Written 2026-12-21 by the session that made the changes.

**Nothing in this document has been executed by its author.** The session had
no R, no Pandoc and no Quarto: every expected number below is a prediction
taken from the base state, and every prediction comes with the action to take
when it does not hold. A prediction that is wrong is a defect of this
document, not proof that the package is broken.

Code under test: `2897cbb`. The commit that adds this file touches no code.

---

## 0. What is under test

| | |
|---|---|
| Base | `d6d319fe` (`main`, "Handoff: labels done, Quarto render checked on the invented survey") |
| Head | `2897cbb` + one docs-only commit with this file |
| Commits | 4 (see §1) |
| Files | 21: 7 in `inst/report/`, 6 in `tests/`, 8 in `docs/` and dotfiles (this runbook included) |
| Lines | code and tests +373 / -12; seven scripts +55 / -9; six test files +318 / -3; the rest is documentation |

**What is not touched:** `R/`, `man/`, `NAMESPACE`, `DESCRIPTION`, `data/`,
`vignettes/`, and every `.qmd`, `.csv` and `.css` of `inst/report/`.

Consequence, and the reason a failure is cheap to triage: no exported
function, no computation and no contract changed. A failure can only come
from (a) the seven template scripts, (b) the six test files, or (c) the
expectations written in `docs/`. The numbers a report prints cannot move
except through the six defects listed in §1 — and those six are all in code
paths that the analyses of the base commit did not exercise, except RV5 and
RV6, which do change drawn output (see §9, risks R3 and R4).

---

## 1. Inventory of the four commits

| Commit | Subject | Files | Revert is |
|---|---|---|---|
| `3d25d42` | Test the 28 guards the coverage report left uncovered | `tests/testthat/test-coverage-gaps.R` (new), `docs/coverage.md` (new), `.gitignore`, `CLAUDE.md`, `docs/handoff.md` | clean: tests and docs only |
| `8a7cab2` | Fix six defects of the report template and guard its dependencies | 7 scripts of `inst/report/`, `tests/testthat/helper-report.R`, 4 test files, `docs/review-report-v3.md` (new), `docs/improvements.md`, `docs/handoff.md`, `CLAUDE.md` | clean, **but it carries the four remaining fixes together** (§11.2) |
| `7995c81` | Specify four changes to the report artefacts and apply none | `docs/proposal-report-artifacts.md` (new), `docs/handoff.md` | clean: docs only |
| `2897cbb` | Print each figure once, with its title as alternative text | `inst/report/_exhibits.R`, `tests/testthat/test-report-exhibits.R`, `tests/testthat/test-report-readiness.R`, `docs/proposal-report-artifacts.md`, `docs/handoff.md` | clean, and it is the one that changes what a reader sees |

### 1.1 The seven scripts of the template

| File | Change | Findings |
|---|---|---|
| `_exhibits.R` | `disabled_sentence()` aborts when the verdict has no row for the section; `save_figure()` writes `<img src alt style>` instead of a Markdown image; new `html_attribute()` | RV3, A1, A2 |
| `_tables.R` | untouched | — |
| `_readiness.R` | untouched | — |
| `_results.R` | `method_note()` substitutes the bioavailability phrase once per nutrient | RV17 |
| `_scenarios.R` | `compliance` is 1 when the column is absent (it is optional in the schema) | RV4 |
| `_figures.R` | `axis_numbers()` uses base `format()`, not `scales::label_number()` | RV5 |
| `_coverage.R` | local `any` renamed to `every` in `group_note()` | RV6 |

### 1.2 The six test files

| File | Change |
|---|---|
| `helper-report.R` | `knit_report()` (knits one report in a temp dir and returns its Markdown, the exhibit registry, the folder and the knit environment), `strip_comments()`, `template_calls()`, `template_packages()`, `declared_packages()`, `base_packages`, `skip_if_no_knit()` |
| `test-coverage-gaps.R` (new) | 15 `test_that()` blocks covering the 28 branches the coverage report left uncovered |
| `test-report-exhibits.R` | +3 blocks: missing comparison, unknown verdict section, figure as element |
| `test-report-results.R` | +1 block: the method note names only the nutrients assessed |
| `test-report-template.R` | +1 block: the template calls only declared packages |
| `test-report-readiness.R` | 1 assertion follows the `<img>` |

Total: 21 new test blocks; the suite goes from 590 to 611.

### 1.3 What was deliberately **not** touched

- The `.qmd` files: any wording there is the maintainer's to settle.
- `exhibits.csv`, `terms.csv`, `labels.csv`, `decisions.csv`, `report.css`.
- The five approved editorial texts (§10, decision D1): applying them is a separate,
  reversible commit, and three of the five need a decision first.
- `docs/roadmap.md`: the task 12c.14c stays open; closing it is the
  maintainer's act after §12.
- `NEWS.md` and `DESCRIPTION`: no version bump and no release note in this
  branch. The visible change of `2897cbb` may deserve one line; that is
  decision D7 of §10.

---

## 2. Gates, in order

Stop at the first failure: a later gate cannot be read if an earlier one is
red.

| Gate | What | Time | Passing means |
|---|---|---|---|
| G0 | Environment and installed copy | 3 min | the render will use this branch's code |
| G1 | `devtools::test()` | 2-6 min | the 611 blocks pass, none skipped for a missing package |
| G2 | The 15 guards, read as tests | 1 min | the guards fail when the guard is removed (spot check) |
| G3 | One install, four renders | 10 min | both languages of both reports render |
| G4 | The six counts of §7 | 3 min | `2897cbb` did what it says |
| G5 | The eye, 10 checks | 10 min | nothing looks worse than the base render |
| G6 | `check()` and lint | 5-10 min | 0 errors, 0 warnings, 0 notes |
| G7 | CI on a pull request | automatic | 5 runners green, Quarto included |

---

## 3. G0, environment

In RStudio, in the project of the repository, console:

```r
system("git branch --show-current")  # expected: arena/48ef626e-hcesfort
system("git switch arena/48ef626e-hcesfort")
system("git status -sb")       # expected: "## arena/48ef626e-hcesfort", no files
system("git log --oneline -5") # expected head: 2897cbb, then 7995c81, 8a7cab2, 3d25d42
```

Then:

```r
R.version.string
pkgs <- c("devtools", "testthat", "withr", "knitr", "rmarkdown",
          "ggplot2", "tinytable", "lintr")
vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)
quarto::quarto_version()       # or, in the Terminal: quarto --version
```

Expected: eight `TRUE` and a Quarto version of 1.4 or later.

`tinytable` is the one to look at twice: the report tests call
`skip_if_no_knit()`, which skips **silently** when a package is missing. A
run with `tinytable` absent would print `FAIL 0` and prove nothing. Gates G1
and G2 therefore require `SKIP 0` in the three `test-report-*` files, not
just `FAIL 0`.

---

## 4. G1, the suite

```r
devtools::test()
```

Expected last line: `[ FAIL 0 | WARN 0 | SKIP 0 | PASS nnnn ]`, with `SKIP 0`
(or a skip count explained in the output; the only legitimate reasons are a
missing `tinytable`/`ggplot2` and `skip_on_cran()`).

Then the four files that matter, one at a time, so that a failure is
attributable:

```r
devtools::test(filter = "report-exhibits")
devtools::test(filter = "report-readiness")
devtools::test(filter = "report-results")
devtools::test(filter = "report-template")
devtools::test(filter = "coverage-gaps")
```

Expected: `FAIL 0` each, and for the first four `SKIP 0` **on a machine with
Quarto installed** (they knit with `knitr::knit()`, which needs no Quarto;
only one test of `test-report-template.R` needs it).

If a **knit** test fails, the message names the R chunk and the line; that is
the only place where the template's logic is exercised end to end in R alone.

---

## 5. G2, read the new tests rather than trust them

The 15 blocks of `test-coverage-gaps.R` are cheap to audit because each one
asserts an error class or a missing value. Read the file once (185 lines) and
check these three shapes:

1. Every error branch asserts its class, not only its message:
   `expect_error(..., class = "hcesfort_error_argument")`. A test that only
   matches a message would pass on the wrong error.
2. Every expected value is hand-computed from a fixture of a few rows
   (`fixture_*()`), not read back from the package.
3. No test re-implements the function it tests.

Spot check that a guard is a guard: delete one condition in `R/` (for
instance the `nrow(v) != 1` of `disabled_sentence()`), run the file, and see
it fail; restore with `git checkout -- inst/report/_exhibits.R`.

---

## 6. G3, the install and the four renders

The template calls `library(hcesfort)` in `_inputs.R`, so the render uses the
**installed** package. Install from the branch, then prove it:

```r
devtools::install()   # or devtools::install(upgrade = "never")
```

Proof that the installed copy is this branch and not the base commit
(`n_hits()` is defined in §7):

```r
f <- system.file("report", "_exhibits.R", package = "hcesfort")
n_hits(f, '<img src="')          # 1 after 2897cbb, 0 at the base commit
n_hits(f, "html_attribute")      # 2: the definition and its call
```

Then the four renders, each in its own folder (the function refuses a folder
that already holds template files):

```r
devtools::load_all()               # so that use_report_template() is the branch's
use_report_template("verify/es-results", "es")
use_report_template("verify/en-results", "en")
use_report_template("verify/es-readiness", "es")
use_report_template("verify/en-readiness", "en")
```

and four `quarto_render()`, or the Render button of RStudio on each `.qmd`:

```r
for (d in c("verify/es-results", "verify/en-results")) {
  quarto::quarto_render(file.path(d, "results.qmd"))
}
for (d in c("verify/es-readiness", "verify/en-readiness")) {
  quarto::quarto_render(file.path(d, "readiness.qmd"))
}
```

Expected: four `.html` files, no error, no warning about a missing figure.

`quarto` is not a declared dependency: it is the analyst's tool, not the
package's. `install.packages("quarto")` is fine here; do not add it to
`DESCRIPTION`.

### 6.1 The controlled comparison, if your render uses the microdata

The counts of §7 are those of the invented survey (`hces_example`), which is
what `_inputs.R` ships. With the ENGIH tables the counts differ, and the
honest test is then an A/B with **one variable**:

1. Before rendering: `dir.create` the report folder and render it (state after
   `2897cbb`). Copy `results.html` to `results-after.html`.
2. Swap only the figure writer, keeping everything else identical:
   `git show d6d319fe:inst/report/_exhibits.R > verify/es-results/_exhibits.R`
   (the `.qmd` sources the **local** copies of `_*.R`, not the installed ones,
   so this replaces `save_figure()` and nothing else).
3. Render again and copy to `results-before.html`. (`git checkout` does not
   restore it: the copy lives in the report folder, not in `inst/report/`.
   To go back, copy `inst/report/_exhibits.R` over it, or start a fresh
   folder with `use_report_template()`.)
4. Compare the counts of the two files: only two may move (`<figcaption`
   down to 0, `alt=` up to the number of figures); the rest must be
   identical.

This is the strongest check in the runbook, because it removes every other
difference between the two renders.

---

## 7. G4, the six counts

Paste this in the console; it counts occurrences, not lines (the HTML is
minified, so `grep -c` would undercount):

```r
n_hits <- function(file, pattern) {
  html <- paste(readLines(file, warn = FALSE), collapse = "\n")
  m <- gregexpr(pattern, html, fixed = TRUE)[[1]]
  if (m[1] == -1L) 0L else length(m)
}

counts <- function(file, title = "<strong>Figure") {
  # Spanish headings say "Figura": call with title = "<strong>Figura"
  c(figcaption = n_hits(file, "<figcaption"),
    figure     = n_hits(file, "<figure"),
    alt        = n_hits(file, 'alt="'),
    title      = n_hits(file, title),
    table      = n_hits(file, "<table"),
    inlined    = n_hits(file, 'src="data:image/png'),
    markdown   = n_hits(file, "!["))
}
```

Expected, on the invented survey, in both languages:

| Count | `results.html` after | `readiness.html` after | Before (results / readiness) |
|---|---|---|---|
| `<figcaption` | **0** | **0** | 21 / 2 |
| `<figure` | **0** | **0** | 21 / 2 |
| `alt="` | **21** | **2** | 0 / 0 |
| `<strong>Figure` (`Figura` in Spanish) | 21 | 2 | 21 / 2 |
| `<table` | **25** | **11** | 25 / 11 |
| `src="data:image/png` | **21** | **2** | 21 / 2 |
| `![` | 0 | 0 | 0 |

What each count catches:

| Count | A regression it catches |
|---|---|
| `<figcaption` | Pandoc started making a figure again: the title is printed twice |
| `<figure` | same, independently of the caption |
| `alt="` | the alternative text is missing, or `save_figure()` was reverted |
| `<strong>Figure`, `<strong>Figura` | the title disappeared from the report, or prints twice |
| `<table` | something unrelated broke the tables (must not move) |
| `src="data:image/png` | **Quarto stopped inlining a raw `<img>`**: the images are external files and the report is no longer portable |
| `![` | a Markdown image survived somewhere |

Read the counts of the Spanish and the English render against each other:
they must agree on every column except the title, which uses the local word
(`Figure` / `Figura`). A difference anywhere else is a wording or a heading
leaking into a builder, not a translation matter.

The literal string `Figure R1.1.` appears **twice** per figure on purpose:
once visible in the title, once invisible in the `alt` attribute. Do not
count that string; count `<strong>Figure` or `<strong>Figura`.

---

## 8. G5, the eye (ten checks)

Against the base render of the same inputs, side by side:

1. Every figure appears **once**, centred, at its width.
2. No figure has a visible caption under it.
3. The sentence that introduces each figure is still immediately above it.
4. No `![](...)` and no literal `<img` anywhere in the text.
5. The figures in the appendix (`show_appendix()`) still list under their IDs.
6. A figure and its title do not split across pages (print preview or PDF).
7. The numbers of the axes keep the thousands mark of the text
   (`1,000` in English, `1.000` in Spanish): this is RV5.
8. Vehicle group notes still read "…; any vehicle: …" (`_coverage.R`, RV6).
9. Accented titles (`Figura R3.4. …`) show correctly in the Spanish render,
   both visible and as `alt`.
10. The report has no visual break at the point where the figure is: the
    `<img>` inherits the width and centring of the old `<figure>`
    (`max-width: 100%; height: auto`, `display: block`, auto margins).

If 10 fails, the fallback is one line, and it keeps the portability of the
Markdown image:

```r
# inst/report/_exhibits.R, in save_figure(): the figure without caption
cat("![](", file, ")\n\n", sep = "")
```

An empty alternative text makes Pandoc print the image with no caption at
all; the title stays printed once by `show_exhibit()`. What is lost is the
`alt` (A2); what is gained is that Quarto certainly inlines the image.

---

## 9. Risks, in the order I would look at them

| # | Risk | Where it would show | Action |
|---|---|---|---|
| R1 | Quarto does not inline a raw `<img>` with `embed-resources` | G4 `src="data:image/png` at 0 (or a report whose images move with the folder) | the fallback of §8; A1 becomes A1-without-alt |
| R2 | `disabled_sentence()` aborts where a report used to print a sentence | G1 `test-report-readiness`, or a render that stops with `hcesfort_error_argument` | the abort is correct if the `exhibits.csv` row names a section the verdict does not have; fix the CSV, not the code. If a legitimate section is missing from `readiness_verdict()`, that is a real defect: revert `8a7cab2` |
| R3 | `axis_numbers()` renders decimals differently from `scales::label_number()` | G5 check 7, on an axis with values below 1 | base `format()` with `trim = TRUE` keeps `0.5`; if a label appears as `0.500000`, fix the call, do not revert |
| R4 | `method_note()` drops a nutrient that should be named | results report, note under the risk table | `intersect()` keeps only nutrients with a requirement row, which is the population of the note; if a nutrient with a method disappears from the note, look at its `method` column |
| R5 | `compliance` missing is not the same as 100% for an analyst | scenarios table of the results report | the schema of `R/schema-user.R` says absent means every gram carries the level; if that reading is wrong, the fix belongs in `R/`, not in the template |
| R6 | a test passes for the wrong reason (skip) | G1 `SKIP` not 0 | install `tinytable`, rerun |
| R7 | the cosmetic alignment of the continuation line in `group_note()` (`_coverage.R`) is inconsistent with its siblings | reading the file | no behaviour; left untouched on purpose (a lint-clean, purely cosmetic edit would add a commit to a reviewed branch) |

---

## 10. Sign-off sheet

Tick what you verified; write the counts you saw in the empty column.

| # | Item | Expected | Observed | OK |
|---|---|---|---|---|
| G0.1 | branch and head | `arena/48ef626e-hcesfort`, `2897cbb` | | |
| G0.2 | eight packages, Quarto ≥ 1.4 | `TRUE` × 8, a version | | |
| G1.1 | `devtools::test()` | `FAIL 0`, `SKIP 0` | | |
| G1.2 | five filtered runs | `FAIL 0` each | | |
| G2.1 | error branches assert a class | every `expect_error` has `class =` | | |
| G2.2 | a deleted guard fails its test | one failure, then restored | | |
| G3.1 | installed copy is the branch | `n_hits(…'<img src="')` = 1 | | |
| G3.2 | four renders | four `.html`, no error | | |
| G4.1 | `results.html` (es, en) | 0 / 0 / 21 / 21 / 25 / 21 / 0 | | |
| G4.2 | `readiness.html` (es, en) | 0 / 0 / 2 / 2 / 11 / 2 / 0 | | |
| G4.3 | es against en | identical columns | | |
| G5.1–10 | the ten visual checks | as listed | | |
| G6.1 | `devtools::document()` | `NAMESPACE` unchanged | | |
| G6.2 | `devtools::check()` | 0 errors, 0 warnings, 0 notes | | |
| G6.3 | `lintr::lint_package()` | no lints | | |
| G7.1 | CI on a pull request | 5 runners green | | |
| D1 | the five editorial texts: applied or listed as pending | one of the two, in writing | | |
| D2 | the ledger of `docs/review-report-v3.md` frozen | a CSV with four states | | |
| D3 | the 12c.14c render with the microdata | done, or explicitly postponed | | |

Decisions this branch leaves to the maintainer:

- **D1** the five approved editorial texts (`Value`, `Above UL at 100%
  compliance`, `Application decisions…`, the `energy_action` sentence,
  `Quintil suministrado por la encuesta`): apply, or record as pending.
- **D2** the ledger: freeze it, or leave it as prose.
- **D3** 12c.14c: does the stage close without the microdata render?
- **D4** A3 (number localisation in table cells) and A4 (provenance footer):
  deferred to a later stage, or decided now.
- **D5** the five medium findings A5–A7 and the folate row of R3.2.
- **D6** whether `12c` closes with these findings recorded.
- **D7** a `NEWS.md` line for the visible change of `2897cbb`.

---

## 11. If something fails

### 11.1 Decision tree

1. **Does the failure name a file of `inst/report/`?** Then it is a change of
   this branch with a possible cause in one of the seven scripts (§1.1).
   Reproduce it as a test failure first; a render that fails without a test
   failing means the test coverage has a hole, and that is the finding.
2. **Does it name a test of this branch?** Suspect the test before the code
   only if the code is a one-liner you can read (§1.1 is short by design).
   The six fixes are all in the paths that had no test; the new tests are
   hand-computed, so a wrong expectation is visible by reading it.
3. **Does it name a file this branch does not touch?** Then the base commit
   fails too: check `git stash`/`git switch --detach d6d319fe`, run the same
   command, and the finding is older than this branch.

### 11.2 Single-item rollback

| What fails | Command | Cost |
|---|---|---|
| A1/A2 (figures) | `git revert 2897cbb` | one file, one test file pair; the report goes back to the duplicated caption |
| one of the six fixes | **do not revert `8a7cab2`**: it carries all six. Fix forward with one commit, or `git revert -n 8a7cab2` and re-apply the other five by hand | the six travel together; this is the known granularity limit of the branch |
| the 28 guards | `git revert 3d25d42` | the coverage claim goes back to 99.36% with 28 branches untested |
| a document | `git revert 7995c81` | none |
| the whole branch | `git switch main && git reset --hard d6d319fe` (before the merge), or `git revert 2897cbb 7995c81 8a7cab2 3d25d42` (newest first, after it) | back to the base state, no history rewrite |

---

## 12. Policy to accept this branch in `main`

> **Superseded on 2026-12-21, after this section was written: see §14.** The
> destination of this work is not `main`: `desarrollo-v0.1` is 250 commits
> ahead of the base of this branch, and `ROADMAP.md` of that branch sends
> the release through M3.5, M4 and M5. This section still describes how to
> move these commits forward without losing them, which §14 reuses.

`main` is at `d6d319fe`; the branch is 4 commits ahead and 0 behind, so a
fast-forward merge preserves the four reverts and cannot conflict.

### 12.1 Preconditions (all of them, in this order)

1. G1 green with `SKIP 0`.
2. G4 green on the four reports, in both languages.
3. G5 green: no visual regression against the base render.
4. G6 green: `check()` 0/0/0, `lintr` clean.
5. G7 green: the five CI runners, the Ubuntu-release one with Quarto.
6. §10 ticked and D1 answered in writing (apply or postpone the five texts).

### 12.2 The merge

```bash
git fetch origin
git switch main
git pull --ff-only
git merge --ff-only arena/48ef626e-hcesfort
git log --oneline -5          # the four commits, no merge bubble
git push origin main
```

A fast-forward is preferred to a merge commit because it keeps each of the
four commits revertable by its own hash. Squashing is rejected: it would
collapse the six fixes and the figure change into one commit, and §11.2
depends on separating them.

### 12.3 Right after the merge

1. `gh run list --limit 3` (or the Actions page): CI on `main` green.
2. `docs/roadmap.md`: 12c.14c and 12c.15 stay open; nothing else changes in
   this merge.
3. A tag **only** if 12c.14c is closed: `git tag v0.1.0` is premature while
   the microdata render is missing.
4. If D7 is yes, one line in `NEWS.md` in its own commit, so that it can be
   reverted without touching code.

### 12.4 What must not travel with this branch

- No change of `R/`, `DESCRIPTION`, `NAMESPACE`, `data/`, `vignettes/`.
- No `.qmd` wording, no CSV of labels or terms, no `report.css`.
- No version bump and no tag.
- The five editorial texts only with D1 resolved.

---

## 13. What a reviewer of this branch should read, in this order

1. `docs/review-report-v3.md` — the sixteen findings, the six fixed with the
   test that pins each one, the package-wide checks.
2. `docs/proposal-report-artifacts.md` — A1 to A10, what is applied and what
   is only specified, with the counts of §7 as the acceptance criterion.
3. `docs/coverage.md` — how to read the 28 guards, and what a missed line
   means in this package.
4. `docs/handoff.md`, last three sections — the state left to the maintainer.
5. The diff of the seven scripts (§1.1): 64 lines changed in total (55
   added, 9 removed), all of them readable in one sitting.

---

## 14. Addendum, 2026-12-21 (after §12): the base of this branch is 250
commits behind the live working branch

Read this before acting on §12.

### 14.1 What was measured

| Ref on `origin` | Commit | Relation to the base of this branch |
|---|---|---|
| `main` | `d6d319f` | identical to the base |
| `reproducibilidad-local` | `d6d319f` | identical to the base |
| `desarrollo-v0.1` | `c57853d` | **250 commits ahead, 0 behind** |

The base of this branch is therefore the tip of `main`, not the state of the
project. The live working branch is `desarrollo-v0.1`, and it has moved on:
its `AGENTS.md`, `START-HERE.md` and `ROADMAP.md` (M0 to M5, M3.5 active)
govern the work, and they demote `docs/roadmap.md`, `docs/improvements.md`
and this branch's doc set to history. `START-HERE.md` also says, in the
maintainer's own words: work only on `desarrollo-v0.1`; do not commit to,
merge into or push to `main`.

### 14.2 What those 250 commits change, measured

`git diff --stat d6d319fe origin/desarrollo-v0.1` lists 28 files:

- **Nothing in `R/`.** No exported function, no computation, no contract.
- **Nothing in the seven scripts of `inst/report/` that this branch edits.**
  The template files that changed there are only `es/readiness.qmd` and
  `en/readiness.qmd` (+11 lines of prose each, and the `if (!ready)` block
  moved to its own chunk) and `es/terms.csv`, `en/terms.csv` (4 wording
  lines: "Not supported" becomes "Not enabled").
- `tests/`: one assertion in `test-report-readiness.R` follows that wording,
  and two lines of `_snaps/report-snapshots.md`.
- The rest is governance and review documentation: `AGENTS.md`,
  `START-HERE.md`, `ROADMAP.md`, `DECISIONS.md`, `docs/report-review-notes.md`
  (2925 lines), `docs/report-review-charter.md`, `docs/report-pipeline-map.md`,
  `docs/release-scope-proposal-v0.1.0.md`, the registers, and a rewritten
  `docs/handoff.md` (+1243 lines).

Consequences for this branch:

1. The seven code changes are **compatible**: they touch lines that those 250
   commits do not touch.
2. The readiness counts of §7 stay at 2 figures and 11 tables: what changed
   there is prose, not exhibits.
3. `_snaps/report-snapshots.md` records `exhibit_text()` and contains **no**
   `![` and no image line, so `2897cbb` does not invalidate it; and
   `hces_example$scenarios` carries a `compliance` column, so RV4 is inert on
   the example and does not move the snapshot either.
4. The **documentation** of this branch is where the conflict lives:
   `CLAUDE.md` (both edited the read-before list), `docs/handoff.md` (that
   branch rewrote it; this one appended five sections) and `.gitignore` (both
   appended at the tail).

### 14.3 What this changes about the plan of §12

- `main` is not the destination. Per `ROADMAP.md` of `desarrollo-v0.1`, the
  work lands on `desarrollo-v0.1`, and the package reaches `main` only at
  M5, the release-candidate gate. §12 is kept for its mechanics, not as the
  policy.
- M3.5 says: "Further changes remain item-specific and require maintainer
  approval before implementation." The six fixes of `8a7cab2` and the figure
  change of `2897cbb` were implemented in one session, on a stale base,
  without that approval. They are therefore **proposals for M3.5**, to be
  reviewed one item at a time, not a change to merge as a block.
- The review of this branch and the review recorded in
  `docs/report-review-notes.md` are not the same review and do not overlap in
  their findings: the notes review the **content and wording of the rendered
  ENGIH reports** (D5, D6, RT2, R3.2, R4.1, section by section) and state
  that no source file was opened; this branch reviews the **template code and
  the structure of the HTML** (the duplicated figure title, the missing
  `alt`, six defects that stop a render). Neither supersedes the other.

### 14.4 How to port it, without losing either side

The recommended route is a **disposable worktree**: a second folder on a new
local branch, so that `desarrollo-v0.1` is not touched at all until the tests
pass, and the working copy of `desarrollo-v0.1` (with whatever is open in
RStudio) is never switched, stashed or disturbed.

```bash
git fetch origin
git log --oneline -1 desarrollo-v0.1 origin/desarrollo-v0.1   # expect c57853d
git worktree add ../hcesfort-prueba -b prueba-m3 desarrollo-v0.1
cd ../hcesfort-prueba

# One commit at a time, uncommitted, so that a conflict is attributable and
# the sequence can stop wherever the maintainer wants.
git cherry-pick -n 3d25d42 && git add -A          # tests + docs/coverage.md
git cherry-pick -n 8a7cab2 && git add -A          # the six fixes + their tests
git cherry-pick -n 7995c81 && git add -A          # docs only
git cherry-pick -n 2897cbb && git add -A          # A1 + A2
git status                                        # at most three conflicts
```

The two documentation commits of this branch (`f57e835`, `59a2a8d`) are left
out on purpose: this runbook describes a session, not the project, and the
contract of `desarrollo-v0.1` has its own place for the state of the work.

If a worktree is not wanted, the same sequence works in the main checkout
after `git switch -c m3-port-informes`, at the cost of switching the branch
under the analyst's feet.

A conflict stops the line (`&&` does not run): resolve it with the table
below, `git add -A`, and go on with the next line. `-n` leaves everything
uncommitted, which is what M3.5 asks for: the changes
sit in the working tree until the maintainer approves them item by item. To
start over before the first commit, `git reset --hard` and repeat; nothing is
lost from this branch, which keeps its own hashes.

The conflicts to expect, at most three:

| File | Resolution |
|---|---|
| `.gitignore` | keep both blocks: the four lines of this branch and the five of that one |
| `CLAUDE.md` | keep the version of `desarrollo-v0.1` (the new read-before list) and add the two index lines of `3d25d42` and `8a7cab2` under it |
| `docs/handoff.md` | `git checkout --ours docs/handoff.md`: keep the handoff of `desarrollo-v0.1`; move the five session sections of this branch to a new file, `docs/handoff-report-audit-2026-12-21.md`, and cite it from the handoff in one line |

**Do not port file by file with `git checkout <branch> -- <path>`.** It looks
cheaper and it silently reverts a change: `tests/testthat/test-report-readiness.R`
on `desarrollo-v0.1` expects "Not enabled" (line 293) while the copy of this
branch still says "Not supported"; copying the whole file would bring back the
old wording and the test would fail against that branch's `terms.csv`.
`cherry-pick` merges hunk by hunk and keeps both.

After resolving, and before any commit:

```r
devtools::test()                     # on the ported tree, not on this one
```

and then the renders of §6 on the ported tree. Only after that, commit in
items the maintainer names, with a message that cites the finding (RV1, A1…).

### 14.5 The two side effects, and how to undo each one

| Side effect | When | Undo |
|---|---|---|
| `devtools::install()` replaces the installed `hcesfort` for every project | the renders of §6 need it (`_inputs.R` calls `library(hcesfort)`) | reinstall from the real checkout: `cd <real checkout> && devtools::install()` |
| A new folder, a new local branch and its index | `git worktree add` | `git worktree remove --force ../hcesfort-prueba && git branch -D prueba-m3` |

`devtools::test()` has no side effect: it loads the tree in memory and writes
nothing outside the worktree.

To land the approved items once the tests are green, from the main checkout:

```bash
git switch desarrollo-v0.1
git merge --ff-only prueba-m3        # the sandbox is a descendant: fast-forward
```

If `--ff-only` refuses, `desarrollo-v0.1` moved while the sandbox existed.
Then either rebase the sandbox on it inside the worktree
(`git rebase desarrollo-v0.1`), or accept a merge commit; do not force
anything.

### 14.6 One nit in that branch, for the record

`.Rbuildignore` of `desarrollo-v0.1` appends `^.*\.Rproj$` and
`^\.Rproj\.user$`, which the same file already lists at the top. Harmless,
duplicated, and not worth a commit on its own.

---

## 15. What the first real run found (2026-12-21, maintainer's machine)

The branch was ported to `desarrollo-v0.1` in a disposable worktree (§14.4):
the merge conflicted in exactly the three predicted files, was resolved in
favour of that branch, and became commit `58337c2` in a sandbox branch.

`devtools::test(filter = "coverage-gaps")` on the merged tree:
`FAIL 0 | WARN 2 | SKIP 0 | PASS 33` — the 33 expectations of the new file,
all passing, and **two warnings**:

```
Warning (test-coverage-gaps.R:125:3): a household estimated in intake
without use is a join error
Unknown or uninitialised column: `afe`.
→ hcesfort:::check_scenario_basis() → x$afe / use$afe at R/scenario-log.R:147
```

The warning is a defect of the **fixture**, not of the package. The test
builds `intake` and `vehicle_use` without the `afe` column, and
`check_scenario_use()` calls `check_scenario_basis()` before the branch under
test; `x$afe` on a tibble without that column warns and returns `NULL`, the
comparison then finds no difference, and the intended `hcesfort_error_join`
is raised afterwards. The test passed for the right reason and complained on
the way.

Real intake and use tables always carry `afe` — `R/scenario-log.R` reads it
to compare the two bases — so the fixture was lying about its own tables.
The fix adds `afe = 1` to both data frames in
`tests/testthat/test-coverage-gaps.R` (commit `36bbfb2`), which also
matches the neighbouring test of the same file, which already had it.

Two lessons for the runbook:

1. `WARN 0` in the summary of §4 is part of the gate, not decoration: a
   warning that comes from a fixture is a fixture that does not look like the
   tables the package documents.
2. A test that exercises a branch must build the tables that branch will
   actually receive, not the smallest table that reaches it.

The full suite on the merged tree then found two more defects, both in this
branch and neither visible by reading:

| Where | What | Fixed in |
|---|---|---|
| `test-report-exhibits.R` | expected "Coverage: " where `en/terms.csv` says "Coverage of the vehicles" (RV18) | the same commit |
| `_results.R::method_note()` | `fill()` with a vector of names kept the first name in every row and warned (RV17) | `cddc0a3` and `72c2c37`, after the debate of §1.5 |

RV17 is a defect of the report, not of the test: the note of iron could read
"vitamin A bioavailability 10%". It is recorded in
`docs/review-report-v3.md` §8 with the nineteen other call sites of `fill()`.

Still open after this run: the four renders and the counts of §7, `check()`
and lint (§6), and the ten visual checks of §8.

### 1.5 Two of the six fixes were reverted

`git revert` is not needed: the branch no longer contains them. RV1
(`method_note()` and the nutrient without a requirement) and RV2 (the
`any()` over a missing `differs`) were written, tested, and then reverted on
the maintainer's question about what they mean in nutrition and in
statistics. What both need is a third state, not a patch; it is specified in
`docs/spec-not-assessable.md` and recorded as RV20 in
`docs/review-report-v3.md`.

RV17 came out for a debate and came back after it (RV21): the site plus a
guard in `fill()` that aborts when a placeholder is given more than one
value. `docs/debate-rv17.md` is the record, with the 29 call sites measured.

Consequence for the port: `inst/report/` changes **five scripts** —
`_exhibits.R` (A1, A2, RV3, the guard), `_scenarios.R` (RV4), `_figures.R`
(RV5), `_coverage.R` (RV6) and `_results.R` (RV17) — **and the two
`terms.csv`**, one string each (RV23: `no_energy` no longer prints
`choices$energy` to a reader). `_readiness.R` and `_tables.R` are not part of
the change, and the two tests that pinned RV1 and RV2 are gone. New test
file: `tests/testthat/test-report-vocabulary.R`, the level-1 lint of
`docs/k2-another-optic.md`.

## 16. The four renders, 2026-12-21 (second run, on the maintainer's machine)

Run from RStudio in `D:/repos/hcesfort` — the real checkout — with every path
absolute, so that nothing was written into `desarrollo-v0.1`:
`devtools::install("D:/repos/hcesfort-prueba")` first, then
`use_report_template()` into `D:/repos/hcesfort-prueba/verify/` and four
`quarto::quarto_render()`. The installed copy was proved to be the branch by
reading `_exhibits.R` and `_results.R` from `.libPaths()[1]` (the guard: 1 hit,
the `vapply`: 1 hit), not through `system.file()`, which a live `load_all()`
can shim to another tree.

| Count | Expected | en results | es results | en readiness | es readiness |
|---|---|---|---|---|---|
| `<figcaption` | 0 | **0** | **0** | **0** | **0** |
| `alt="` | = figures | **21** | **21** | **2** | **2** |
| `<strong>Figure` + `<strong>Figura` | = figures | **21** | **21** | **2** | **2** |
| `<table` | must not move | **25** | **25** | **11** | **11** |
| `src="data:image/png` | = figures | **21** | **21** | **2** | **2** |

Four `.html`, no error, and **the guard of `fill()` did not fire in any
render**: the 28 call sites that the static reading of
`docs/debate-rv17.md` §2 classified as scalar are scalar in practice, which
is the half of that argument the source could not settle.

The note of RV17, read from `en_results`:

```
Method: Iron: probability approach, iron bioavailability 10%; Zinc: EAR
cut-point; Folate: EAR cut-point; ...
```

Iron carries its own name, and no occurrence of "vitamin A bioavailability"
remains. The phrase repeats once per exhibit that carries the note (R0,
R2.1, R2.2 and its by-domain instances) and once inside the guidance comment
`<!-- NA insertion in last line -->`, which the reader does not see.

Gates of this run: **render and counts, closed**. Still open: the full suite
(`devtools::test("D:/repos/hcesfort-prueba")`), `check()` and lint, the ten
visual checks of §8, and the `12c.14c` render with the microdata.

## 17. Keep the verification folder out of the branch

The renders of §16 live in `verify/`, inside the checkout, and `verify/` is
**not** in `.gitignore`. A `git add -A` therefore stages 134 files and
65,329 lines of HTML, PNG and session information, and the next `merge
--ff-only` carries them into `desarrollo-v0.1`. It happened once, on
2026-12-21.

The folder is an artefact of the verification, not of the package, so the
rule is local and never committed — the shared `.gitignore` belongs to the
governance of `desarrollo-v0.1` and must not change for this:

```bash
cd /d/repos/hcesfort-prueba
git rm -r --cached verify
printf 'verify/\nverify-old/\n' >> .git/info/exclude
git commit -m "Keep the verification folder out of the branch"
```

`git rm -r --cached` untracks and leaves the files on disk, so the rendered
HTML can still be opened; `.git/info/exclude` is local to the repository and
is not part of any commit. Check with `git status`: it must say nothing
about `verify/`.

## 18. The CSVs of this branch follow `desarrollo-v0.1`, one line apart

Found the hard way on 2026-12-21: copying `inst/report/en/terms.csv` and
`es/terms.csv` from this branch into a sandbox built on `desarrollo-v0.1`
**reverted four wording lines** that the live branch had changed, and three
tests failed for a reason that had nothing to do with the fix:

| Row | `d6d319fe` (this branch's base) | `desarrollo-v0.1` |
|---|---|---|
| `unsupported` | "Not supported: {items}." / "No se permite: {items}." | "Not enabled: {items}." / "No habilitadas: {items}." |
| `unsupported_none` | "Every section is supported nationally and by every domain." | "Every section is enabled nationally and in every domain." |

The rule, and it generalises to every file this branch shares with the live
one: **carry the current file and apply your line**, never replace the file
with the version of the base. The two files now hold the version of
`desarrollo-v0.1` plus the single line of RV23 (`no_energy`), which is why
the merge is clean: both sides change the same two lines to the same text,
and only `no_energy` differs.

`tests/testthat/_snaps/report-snapshots.md` needs no change: the snapshot of
`desarrollo-v0.1` is already the one this branch carries, and it failed only
because the rendered sentence followed the reverted CSV.

## 19. The report suite is green, 2026-12-21

Every context of the report tests, on the sandbox `prueba-m3` (the live
branch plus this one), after the two syncs of §18:

| Context | Result |
|---|---|
| `report-results` | **655** pass, 0 fail (467 s) |
| `report-readiness` | **142** pass, 0 fail |
| `report-snapshots` | **80** pass, 0 fail |
| `report-exhibits` | **77** pass, 0 fail |
| `report-template` | **33** pass, 0 fail |
| `report-registry` | **21** pass, 0 fail |
| `report-vocabulary` | **13** pass, 0 fail (1.8 s) |
| **Total** | **1021**, `FAIL 0 | WARN 0 | SKIP 0` |

Two errors of this session, both mine and both about paths, are worth
keeping:

- `>> .git/info/exclude` fails inside a linked worktree, because there
  `.git` is a **file**, not a directory. The path is
  `git rev-parse --git-path info/exclude`, and in a worktree it resolves to
  the **common** git directory, so the rule is local to the repository but
  shared by its worktrees — not by the commits.
- `git rm -r --cached verify` says *pathspec did not match any files* when
  the folder is already untracked. The question to ask is
  `git ls-tree -r HEAD --name-only -- verify | wc -l`: 0 means the tip of
  the branch carries no artefact.

Then the whole suite, `devtools::test("D:/repos/hcesfort-prueba")` with no
filter, which is the only thing that runs the 58 test files of `R/`:

```
[ FAIL 0 | WARN 0 | SKIP 0 | PASS 3898 ]    564.1 s
```

3,898 is 2,877 of the package, the 1,021 of the reports, and the snapshot
and state files of the template. **No gate is open.** `git ls-tree -r HEAD
--name-only -- verify | wc -l` returns 0 and `git status --short` is empty:
the tip of `prueba-m3` carries no artefact of the verification.

Two things to know about the merge itself:

- it is a fast-forward, because `prueba-m3` was born from `desarrollo-v0.1`
  and this branch entered through the merge commit `58337c2`. No conflict,
  no resolution, nothing to re-decide.
- the 134 files of `verify/` that a `git add -A` committed by mistake stay
  in **one commit of the history**, not in the tree. It costs about a
  megabyte of packed objects and nothing else; a release can squash it at
  M5 if the maintainer wants the history clean.

## 20. Landed, 2026-12-21

The merge into the live branch, executed from `D:/repos/hcesfort`:

```
Updating c57853d..7e58f14
Fast-forward
 24 files changed, 2506 insertions(+), 21 deletions(-)
```

No conflict, no resolution. Then `devtools::install("D:/repos/hcesfort")`
against the merged tree, and three checks on the installed copy, all 1: the
guard of `fill()`, the new `no_energy` of RV23, and the `"Not enabled:
{items}."` of the live branch, untouched.

What landed, in one line per kind: five template scripts and two CSVs (six
findings plus one string, 39 lines of code and the guard), nine documents
(three of them the sections that pose the open problems), and two test files
of the branch (`test-coverage-gaps.R`) and one new (`test-report-vocabulary.R`).

The only thing that failed was the cosmetic step: `git worktree remove
--force ../hcesfort-prueba` cannot delete the folder on Windows while the R
session holds it — `devtools::install()` from that path left the handle.
The recipe, in order: restart the R session, answer `n` to the prompt, then
`cd /d/repos && rm -rf hcesfort-prueba`, `git worktree prune`, and
`git branch -d prueba-m3`. None of it touches the merged branch.
