# RV17 for debate: one sentence, four candidates, and the radius of each

Written 2026-12-21, **decided the same day**: see §7. The five points of view
of the debate, the measurement of the radius and the two commits it
produced.

## 1. The sentence

`method_note()` builds the note of three exhibits — `R0` (findings),
`R2.1` (risk, national), `R2.2` (risk by domain) — from one row per nutrient:

```r
b <- ifelse(is.na(m$bioavailability), "", paste0(
  ", ", fill(term("bioavailability", "note"), nutrient = lower_first(name)),
  " ", pct(m$bioavailability, 0), "%"
))
```

`fill()` is `gsub()`, and `gsub()` takes one replacement. `name` is a
vector, so `values[["nutrient"]]` is a vector and `gsub()` uses its **first
element**, with a warning. The result, with iron and zinc both carrying a
bioavailability factor:

> Method: Iron: probability approach, **vitamin A bioavailability 10%**;
> Zinc: probability approach, **vitamin A bioavailability 25%**.

```csv
note,,bioavailability,{nutrient} bioavailability
note,,bioavailability,biodisponibilidad del {nutrient}
```

The percentage of each row is right; the nutrient the clause names is the
first one of the vector. The first nutrient of the example data is vitamin A,
which has no bioavailability factor at all — so the note attributes a
bioavailability figure to a nutrient that does not take one, and hides the
one that matters for iron and zinc, the two nutrients of the example whose
requirement is bioavailability-dependent.

Nothing catches it: the knit collects the warning and does not print it, and
no test of the suite asserts the text of the note.

## 2. Radius, measured

`fill()` is defined in `_exhibits.R:110` and called **29 times** in the
template. Each call site, by the mechanism that keeps its argument scalar:

| Mechanism | Sites | Example |
|---|---|---|
| `collapse()` returns one string | 12 | `_verdict.R:36` `sections = collapse(...)` |
| `format_n()`, `pct()`, `term()` of a scalar | 9 | `_readiness.R:252` `median = format_n(e$median)` |
| a scalar of `choices` or a global | 5 | `_readiness.R:188` `level = 100 * level` |
| `vapply()` per element, one call per row | 2 | `_scenarios.R:166` `no_content_note()` |
| **a vector passed as it is** | **1** | `_results.R:158` `nutrient = lower_first(name)` |

`no_content_note()` is worth reading twice: 140 lines away, in the same
template, the same sentence pattern is filled one element at a time, with
`vapply`. The correct idiom already exists in the house; `method_note()` was
the one place that did not use it.

## 3. Four candidates

| | Change | Lines | Radius at render | What it does not fix |
|---|---|---|---|---|
| **S1** | Fix the call site: one substitution per nutrient (`vapply`, as `no_content_note()` does) | ~10 | 1 function, 3 exhibits | The next vector passed to `fill()` fails silently, in the same way |
| **S2** | Guard `fill()`: abort when a replacement has more than one element | ~4 | all 29 sites, at render time | Nothing: it converts a silent defect into a class of error that cannot survive |
| **S1+S2** | Both | ~14 | 1 site + the class | — |
| **S3** | Change the terms of `bioavailability` to drop the `{nutrient}` placeholder (`bioavailability 10%`, `biodisponibilidad 10%`) | 2 (CSV) | the sentence, in both languages | The wrong-nutrient class: `fill()` still takes a vector, still warns, and the next pattern with a placeholder brings the defect back |
| **S4** | Rename: `fill_scalar()` and `fill_each()` | ~40 | all 29 sites | — (and it is a bigger, API-visible change of a file the analyst edits) |

The measurement of §2 is what makes S2 cheap rather than risky: 28 of the 29
sites pass a scalar **by construction**, so a guard can only fire on the one
that is wrong today. What S2 cannot know is the analyst's own copy of the
template, which may call `fill()` with anything.

## 4. The incidence the maintainer asked about

Five consequences that are not visible from the call site:

1. **The template is copied, never imported.** `use_report_template()` never
   overwrites a file: it aborts if the folder already holds the template.
   So a fix here reaches new projects only. An analyst who copied the
   template yesterday keeps the defect, and nothing in the package tells them
   their copy is older than the package. Any decision about RV17 is also a
   decision about how a template reaches an existing project.
2. **The defect is in both languages**, with different words: "vitamin A
   bioavailability 10%" and "biodisponibilidad del vitamina A 10 %" — the
   second one also shows the gender problem of `lower_first()` (RV13).
3. **The knit hides the warning.** `warning = FALSE` in the chunk options, so
   `WARN 0` in the suite does not mean the sentence is right. Only a test
   that reads the note can say that.
4. **The note is the only prose in three exhibits** — `R0`, `R2.1`, `R2.2` —
   so the sentence a reader meets first in the results report is this one.
5. **A bioavailability factor can be absent per nutrient** (the `NA` branch),
   and the note then omits the clause for that nutrient. Three states, again:
   factor known, factor absent, nutrient without requirement (RV1, in
   `docs/spec-not-assessable.md`).

## 5. What must be verified after whichever candidate

- the four renders (2 templates × 2 languages), and the note of `R0`, `R2.1`
  and `R2.2` read line by line: each nutrient with its own percentage;
- the zinc row (25 %) and the iron row (10 %) in the English report, and the
  same two in Spanish;
- a nutrient without a bioavailability factor: no dangling comma, no "NA";
- `devtools::test()` with `WARN 0` and a **new test** that asserts the note
  of a diet with two bioavailability factors — the test that would have
  caught this. It is worth having whichever candidate is chosen, and it is
  the cheapest of the five changes;
- with S2, the 29 sites reviewed by running the renders: any site that aborts
  is a site whose argument was not scalar, and that is the information the
  static reading of §2 cannot give.

## 6. The question

Local and safe (S1), class-level (S2), both, or prose (S3)? The recommendation
of this document is **S1 + S2 + the test of §5**, in this order and in three
separate commits, so that each can be reverted alone — and with the copy
question of §4.1 left explicitly out of scope, because it is a different
problem (how a template is updated) that a fix must not pretend to solve.

## 7. The decision

Five readings of §1–§5, and what each would decide:

| Point of view | Reading | Verdict |
|---|---|---|
| Nutrition | The percentage is right and the nutrient is wrong: the sentence attributes a bioavailability factor to vitamin A, which has none, and hides the one iron and zinc depend on. | Fix it; a note is part of the result |
| Statistics | Nothing here is an estimate, so no threshold or interval is involved: the defect is in the prose that explains the estimates. | Fix it, and do not touch the numbers |
| Software architecture | One site is wrong, and the function it calls invites the error: `fill()` silently accepts a vector and the knit hides the warning. Fixing the site alone leaves the invitation. | Fix the site **and** the class |
| The analyst who edits the template | `_results.R` is a file they may have edited. A change there does not reach an existing copy (§4.1), and a guard that aborts the render stops *their* report. | Say it in the news, keep the message explicit |
| The reviewer | A test that pins the sentence is worth more than either fix: without it `WARN 0` proves nothing. | Test first |

Decided: **S1 + S2 + the two tests**, in two commits, and S3 rejected
because dropping the placeholder fixes one sentence while leaving the
mechanism that produced it.

1. `cddc0a3` — `method_note()` substitutes the bioavailability phrase once
   per nutrient, and a test reads the note in a fixture where the published
   example cannot hide the defect (its nutrients start with iron, the only
   one with a factor). The test pulls `method_note()` out of `_results.R`
   with `template_function()`, because that script runs the chain at load
   time: a unit test in milliseconds instead of a nine-minute knit.
2. `72c2c37` — `fill()` aborts when a placeholder is given more than one
   value, naming the placeholder. The 28 other call sites were read one by
   one before this commit, and each passes one value by construction.

S4 (renaming `fill` and `fill_each`) is left for the stage that touches the
template's API, with the copy question of §4.1.
