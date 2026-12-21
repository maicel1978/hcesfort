# Proposal: the artefacts of a rendered report (2026-12-21)

**Status: not implemented.** Nothing in `inst/report/` was touched for this
document. It records what was measured on the four rendered HTML files a
maintainer supplied (`readiness.html` and `readiness-2.html`, `results.html`
and `results-2.html`; English and Spanish of the same synthetic run), the
defects that survive a critical reading of that evidence, and the exact
change proposed for each — with the reason it was not applied.

The rule applied here: a change to the template is applied only if its
effect can be **verified without a render**, or if a wrong version of it
fails loudly. A change whose only check is "look at the page" is written
here as a proposal and left for the maintainer to authorise and knit.

## 1. What is measured, and how

- The four files, reduced to their HTML without the embedded images:
  `readiness` 15,499 characters, `readiness-2` 16,744, `results` 67,941,
  `results-2` 71,942.
- Structure: 12 headings in each readiness, 10 in each results; 11 tables
  in each readiness, 25 in each results; 2 figures and 21 figures.
- Numbers: every numeric token of every table cell, in document order —
  **473 in readiness and 1,419 in results, identical between English and
  Spanish**. The two languages are the same run, not two runs that agree by
  luck.
- Accessibility and markup: count of `<img>` with `alt`, of `<caption>`, of
  `<figcaption>`, of `<th scope>`.
- Text: every caption, note and sentence read; the two languages compared
  sentence by sentence.

**Retracted observation.** The wording `(choice energy_action , Table D10)`
looked like a spacing bug; it is not. `inst/report/en/terms.csv:220` reads
`(choice \`energy_action\`, Table D10)` — no space. The space came from the
tool that extracted the text, which replaced every tag with a space
(`<code>energy_action</code>,` became `energy_action ,`). The observation
about the internal name in prose stands and is already M3.3-15 of the
maintainer's own review; the typography claim is withdrawn.

## 2. Findings that survive

| Id | Severity | Finding | Evidence |
| --- | --- | --- | --- |
| A1 | medium | **Every figure prints its title twice**: once as the paragraph the exhibit machinery prints, once as the `<figcaption>` that Quarto builds from the image. 23 of 23 figures. | `<p><strong>Figure D6. …</strong></p>` immediately followed by `<figure><figcaption>Figure D6. …</figcaption>` |
| A2 | medium | **No figure has alternative text** (0 of 23) and **no table has a `<caption>`** (0 of 36). A table's name is a loose paragraph above it. | `<img role="img" src=…>` with no `alt=`; `<caption` count 0; `<th scope=` present (70 and 138), so headers are otherwise well formed |
| A3 | medium | **The Spanish report is not localised in its numbers**, and is not consistent with itself: `3.4%`, `2,329 kcal` and `1,928 hogares` in one document; table cells without a thousands mark (`44708`, `1928`, `1130`) while notes have one (`n = 2,000 hogares`). A Spanish reader can read `2,329` as two point three two nine. | `readiness-2` lines 178, 220, 223 |
| A4 | medium | **No provenance in the artefact**: no package version, Quarto version, run date or data checksum anywhere in 84,000 characters. The render writes `results-sessionInfo.txt`; the report does not link it. | search of the four files |
| A5 | low | S4 of the technical note says a zero-event proportion is reported "in a sentence … not as a row of a table or a point of a figure"; the appendix shows `0.0† [0.00, 0.19]` rows and the body prints the sentence. Both representations exist. | `results`, table R3.3 |
| A6 | low | `— No data: no household with an estimate.` is printed before the notes of four figures; read on its own it suggests the whole figure is empty. It refers to the `no_data` value of the domain. | `results-2` lines 47, 71, 198, 205 |
| A7 | low | Unit **codes** appear untranslated inside Spanish prose: `falta la unidad piece`, `lb; sack`. | `readiness-2`, table D5 |
| A8 | low | RT2 prints counts with two decimals under a percentage heading: `30.00`, `8.00`, next to proportions as `0.95`. Adds a detail to M3.3-11: the seven values pass through one format. | `results`, table RT2 |
| A9 | note | RT1 mixes precisions: `8.1 mg`, `500.0 µg RAE` (`signif(x, 3)` keeps the trailing `.0`). | `results`, table RT1 |
| A10 | note | `<!-- hack to avoid NA insertion in last line -->` reaches the published HTML. It is the same function as `print_table()` dropping a constant `n` (RV16 of `docs/review-report-v3.md`). | `readiness.html` |

What must be preserved, because it is better than most published reports:
the departures S1–S4 from the NCHS standard with page numbers, the
statement of the energy range as an application-specific choice without a
published source, and the *apparent, not usual* intake caution repeated
wherever a risk figure appears.

## 3. A1 and A2 — the same change, and why it is not applied

`inst/report/_exhibits.R:143-150` writes the figure as a Markdown image:

```r
save_figure <- function(g, key, title, rows) {
  ...
  cat("![", title, "](", file, ")\n\n", sep = "")
}
```

Pandoc's *implicit figures* turn a paragraph holding one image into a
`<figure>`: the alt text becomes the `<figcaption>`, and in the output seen
here the `alt` attribute is gone. `show_exhibit()` has already printed the
title as a paragraph, hence the duplicate.

Three candidates, none applied:

1. **Empty alt** — `cat("![]( ", file, ")\n\n")`. Relies on Pandoc not
   building a figure for an empty alt, which I cannot test: there is no
   `pandoc` and no `quarto` in this container, and the behaviour is exactly
   the one under question.
2. **Raw HTML** — `cat("<img src=\"", file, "\" alt=\"", title,
   "\">\n\n")`. The report declares a single `format: html`
   (`inst/report/en/results.qmd:3`), so this is format-safe; but it removes
   the `<figure>` wrapper that carries `class="img-fluid figure-img"` and
   the CSS relies on, and I cannot see the result.
3. **Quarto's `fig-alt`** — a chunk option, while `show_exhibit()` is called
   many times inside one chunk. It cannot carry a per-exhibit alt.

Two facts make this a small but not trivial change:

- `tests/testthat/test-report-exhibits.R:140-141` asserts the order
  `![Figure R1.1.` … `n = 1,962 households` … `![Figure R1.1.`;
  `tests/testthat/test-report-readiness.R:146` asserts `](figure/<id>.png)`.
  Both would have to change with the output shape.
- A wrong version is silent: no error, just an image without a caption or
  without a figure. There is no test that can tell.

**Verdict:** propose candidate 2, authorise it as one experiment, knit one
report and count: `<figcaption>` must go from 21 to 0 in `results.html`,
`alt=` from 0 to 21, and the images must keep their width. If any of the
three fails, `git revert` the single commit and nothing else has moved.

If it is authorised, the change is one function and three assertions:

```r
# inst/report/_exhibits.R
  cat("<img src=\"", file, "\" alt=\"", title,
      "\" style=\"max-width: 100%\">\n\n", sep = "")
```

```r
# tests/testthat/test-report-exhibits.R:140-141
# `key` is the id with the instance (`_exhibits.R:176`) and the file is the
# key with anything else replaced by "_" (`_exhibits.R:145`): R1.1 -> R1_1.
  expect_gt(at("<img src=\"figure/R1_1"), at("sugar = 0%"))
  expect_gt(at("n = 1,962 households"), at("<img src=\"figure/R1_1"))

# tests/testthat/test-report-readiness.R:146 — the image carries its text,
# not a caption built from it.
      expect_match(r$md, "<img src=\"figure/", fixed = TRUE)
      expect_match(r$md, " alt=\"", fixed = TRUE)
```

If the file name of a figure with an instance is not the one written above,
read the knitted `md` once and correct the test to it, not the other way
round.

The same argument applies to `<caption>` for tables: `print_table()` already
has a `caption` argument (`_tables.R:83`) that nothing passes; forwarding the
exhibit title would give 36 tables an accessible name — and would print the
title twice again unless the caption is styled hidden. Not applied for the
same reason.

## 4. A3 — number localisation is a decision, not a patch

`inst/report/en/terms.csv:257` and `inst/report/es/terms.csv:257` both
define `format,big_mark` as `,`. The thousands mark is applied in exactly
three places (`_exhibits.R:104`, `_figures.R:12`, `_tables.R:173`) and
nowhere in table cells, which reach `tinytable::tt()` as numbers and are
formatted by it.

Localising means: (a) deciding the convention — Spanish decimal comma with
a space or a point as thousands mark, per the RAE — and (b) turning the
numeric columns into text before they reach `tinytable`, because `tt()`
formats numbers itself. That touches every cell of every table, changes the
snapshot tests, and can only be checked by reading a render. The safe part
alone — adding the thousands mark to cells so that `44708` becomes `44,708`
— is already a change to every cell.

**Verdict:** a decision for the maintainer, and then one commit that adds a
single formatter used by cells, notes and axes, with the separator taken
from `terms.csv` per language (which needs a `decimal_mark` row in both).
Do not convert numbers to text inside the builders: `display()` sorts and
`ci_text()` pads numbers.

## 5. A4 — provenance

Minimal footer, additive and independent of everything above:

```
hcesfort 0.0.0.9000 · Quarto 1.7.32 · rendered 2026-12-21 ·
data: <directory> (<md5>)
```

It needs a decision on three things: whether the data directory may be
named (it is not microdata, but it identifies the run), whether the MD5 is
computed at render time or read from the adapter's checksum table, and
whether the footer goes before the appendix or at the end of each report.
The `_chain.R` already validates choices, so a missing value can abort with
a classed error instead of printing `NA`.

**Verdict:** propose; not applied because the three decisions are the
maintainer's and the footer cannot be seen without a render.

## 6. A5 to A7 — for the next change to each resource

- **A5** needs a decision, not a patch: either S4 says "in the appendix
  every estimate keeps its row" (one sentence in the note, two languages),
  or the appendix drops zero-event rows (changes the tables). The first is
  cheap and honest.
- **A6** is one word: the sentence should name the instance it refers to,
  e.g. `No data (Area): no household with an estimate.` Its source is the
  zero-event sentence of `_exhibits.R`, which receives the exhibit and not
  the row — so the fix is a term with `{instance}` filled, not a change of
  logic.
- **A7** is the same shape: the column shows unit codes. Either the header
  says so (`Units without grams (code)`) or a label table for units is
  added; the second is a new resource and a new test.

## 7. Verification protocol for any of these

```r
# 1. Nothing else has moved.
git status --short          # only the files of the change
devtools::test()            # the full suite

# 2. One report, both languages, synthetic example only.
for (lang in c("en", "es")) {
  dir <- tempfile(); hcesfort::use_report_template(dir, lang)
  withr::with_dir(dir, quarto::quarto_render("results.qmd"))
}

# 3. The three numbers that must move (and only those).
#    <figcaption>  21 -> 0     alt=  0 -> 21     <table> 25 -> 25
```

If a figure loses its width or its caption entirely, the change is wrong
and is reverted; the render, not the diff, decides.

## 8. What must not be done

- Do not change `fig_interval()` or `print_table()` for one exhibit: the
  maintainer's own decisions (M3.3-08, M3.3-10) already say so.
- Do not trust a text extraction to judge typography: it fabricates spaces,
  as A1's retracted sibling shows.
- Do not convert numbers to strings inside a builder.
- Do not fix accessibility by hiding a caption with CSS before it has been
  seen in a render.
