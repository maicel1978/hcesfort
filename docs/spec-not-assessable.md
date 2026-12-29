# Not assessable: the specification of the two states the reports lack

Written 2026-12-21. **Nothing here is implemented.** The three findings it
covers were reverted from the branch on the maintainer's instruction: the
correct answer is a vocabulary and an invariant, not the two patches that
were tried first. Line references are to the base commit `d6d319fe`.

## 1. Why a patch is not the answer

Nutrition separates three questions, and a report that answers two of them
must say so:

| Question | What it needs | If it cannot be answered |
|---|---|---|
| How much is consumed? | a food consumption survey | no data at all |
| How much is needed? | an EAR and its distribution | **no requirement**: the nutrient has only an AI (calcium, vitamin K, potassium, fibre, choline, water) |
| Is the intake inadequate? | both, and usual (not apparent) intake | **not assessable** |

Without an EAR the probability approach and the cut-point method are not
defined, so inadequacy is not zero and not missing: it is *not estimable*.
`NA` is a marker of the software, not a statement about a population. Silent
omission is the opposite error: it hides a decision inside an absence.

The same holds for a contrast with a side that has no households: the
difference is not defined. There, the order of severity is:

1. **"no difference"** — the worst: a null result nobody measured, with the
   appearance of a finding.
2. **stopping the render** — does not lie, but treats an ordinary survey
   condition as a bug.
3. **a dash with its reason** — correct.

## 2. The four rules

1. A missing value is never printed as `NA`.
2. Every missing value carries a **reason from a closed list**.
3. **Completeness**: the nutrients the reader sees, assessed plus not
   assessable, are exactly the nutrients of the analysis. The same for the
   domains of a contrast. Anything else stops the render naming the item.
4. **An error is not a result.** A broken contract (a section the verdict
   does not know, an exhibit missing from `exhibits.csv`) stops the render.
   A data condition (no requirement, one empty side) is printed and the
   report continues.

## 3. The vocabulary to add

Two reasons in the `presentation_reason` block of both `terms.csv`, after
line 132, in the order of the existing ones:

```
presentation_reason,,no_requirement,no reference requirement: an adequate intake only
presentation_reason,,one_side_empty,no household on one side of the comparison
```

```csv
presentation_reason,,no_requirement,sin requerimiento de referencia: solo ingesta adecuada
presentation_reason,,one_side_empty,ningún hogar en un lado de la comparación
```

and the sentence that names them, in the `note` block next to `empty`
(lines 207–211):

```
note,,not_assessable,— Not assessable: no reference requirement for this nutrient.
```

```csv
note,,not_assessable,— No evaluable: sin requerimiento de referencia para este nutriente.
```

The reason says *why*, the note says *what the reader should understand*.
Both are needed: the reason is machinery, the note is prose.

## 4. RV1 — a nutrient of the analysis without a requirement

**Where.** `_results.R::method_note()` (base line 152). Today:

```r
m <- unique(risk[c("nutrient", "method", "bioavailability")])
m <- m[match(choices$nutrients, m$nutrient), ]
```

`match()` gives `NA` for a nutrient with no row, so the note names it with
an empty method.

**What to print.** The note keeps *only* the assessed nutrients (the patch
that was reverted did this part correctly), and a new sentence lists the
others:

> Method: Iron: probability approach, iron bioavailability 10%; Zinc: …
> Not assessable: Vitamin E, no reference requirement for this nutrient.

**How to know it is complete.** The union of both lists is
`choices$nutrients`. A test asserts exactly that, with a fixture that
removes one nutrient from `requirements`, so no nutrient can disappear
silently in a future edit.

**Why the reverted patch was not enough.** It removed the `NA` — true — and
with it every trace of the nutrient. Better than `NA`, still an omission.

## 5. RV2 — a contrast with an empty side

**Where.** `_readiness.R::show_unlinked_domains()` (base line 198):

```r
if (any(unlinked_by[[d]]$differs == term("TRUE", "flag"))) {
```

`differs` is `NA` when one side of the contrast has no households, `any()`
returns `NA`, and `if (NA)` stops the render.

**What not to do.** `any(d$differs %in% "TRUE")` converts the `NA` to
`FALSE` and reports "no domain differs" — the false equivalence of §1. That
patch was written, tested and **reverted** for this reason.

**What to print.** Three states, not two:

- `TRUE` → the exhibit of the domain, as today;
- `FALSE` on every row → the domain goes to the "same" sentence, as today;
- `NA` on any row → the domain goes to a third list, with the reason
  `one_side_empty`, and the sentence names it. No exhibit and no "same".

The helper that returns the three states belongs next to
`exact_sentence()` in `_tables.R`, and the test is a fixture of three
domains, one per state.

## 6. RV17 — the bioavailability phrase (one line, kept)

`_results.R::method_note()` passes a vector to `fill()`:

```r
fill(term("bioavailability", "note"), nutrient = lower_first(name))
```

`fill()` is `gsub()`, which takes **one** replacement, so every row of the
note keeps the first nutrient: iron reads "vitamin A bioavailability 10%".
The fix in the branch replaces it with one substitution per nutrient
(`vapply`); it is the only template change kept, because it corrects a
sentence that is false and has no alternative outside R. It also removes the
"replacement has length > 1" warning, which the knit suppresses but a direct
call does not.

## 7. Status

| Finding | Where | State |
|---|---|---|
| RV1 | `_results.R`, `method_note()` | **fixed** 2026-12-23, note `not_assessable` |
| RV2 | `_tables.R`, `contrast_state()` | **fixed** 2026-12-23, three states |
| RV17 | `_results.R:160` | **fixed** (`vapply`) |
| RV4 | `_scenarios.R` | **fixed** (a missing `compliance` is 100 %) |

The tests are in `test-report-exhibits.R` (one builder at a time) and in
`test-report-readiness.R` and `test-report-results.R` (the whole report).

Two corrections to what this document said. The reverted patch of RV2 had in
fact stayed in the code, as `any_differs()` with `%in%`: the report did not
stop, it printed "no value differs". And a contrast can be missing in one row
only; a domain with a difference in another row keeps its exhibit, with a
note that explains the dash.
