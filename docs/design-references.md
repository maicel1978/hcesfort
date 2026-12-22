# Working record — the bibliography, reviewed by hand

Shape: `docs/task-template.md`. **Work sheet.** Closes when the thirteen
entries are verified or removed; then folded into `docs/map-index.md` §2 gap 1.

## 1. Task

Maintainer reviews by hand the thirteen entries added by commit `789ddb2` to six help pages.

## 2. Why now

Item (e) of `docs/handoff.md` §0: four functions name IOM/FAO/NCHS with page numbers, unlinked to sources (`map-index` §2 gap 1).

## 3. What exists today

Six pages, 13 entries, 8 documents (= every document in `data-raw/SOURCES.md`): `adult_equivalents` 1, `reference_energy` 1, `inadequacy` 5, `above_ul` 4, `flag_presentation` 1, `who2009_levels` 1. Count: the T5 loop in the review sheet Appendix A — expected `1 1 5 4 1 1`.

## 4. Options

**A linguistic only** — typography; catches no untruth. Not enough.
**B document-level** — open each of 8 docs once: exists, right edition, named table/section exists. One session. **Minimum acceptable.**
**C claim-level** — six page claims (IOM 2000b pp. 73, 81, 99; IOM 2001 App. I-3 p. 699, I-4 p. 700, Table I-7 p. 703): open the page, check it says what the prose claims. **Do for these six.**
**D later** — ships unverified; a real citation supporting nothing looks like authority. Reject.

## 5. Recommendation

**B all eight + C six claims + A throughout.** One session closes the largest gap.

## 6. Decision

*Empty. Maintainer's words and date only.*

## 7. Where to edit — and the trap

Edit **roxygen blocks in `R/*.R`** only; `man/*.Rd` is generated — hand edits are lost and fake consistency. Loop: edit block → `devtools::document()` → `git status --short man/` (only edited pages changed) → read `?page` → commit `R/` + `man/` together.

| Page | Source | Entries |
|---|---|---|
| adult_equivalents | R/afe.R | 1 |
| reference_energy | R/reference-helpers.R | 1 |
| inadequacy | R/inadequacy.R | 5 |
| above_ul | R/above-ul.R | 4 |
| flag_presentation | R/flag-presentation.R | 1 |
| who2009_levels | R/reference-helpers.R | 1 |

## 8. Checklist — by document (detail in `data-raw/SOURCES.md`)

Open each document; confirm the named place exists; for IOM 2000b/2001 also confirm the six claims (§4 C).

| Document | Serves |
|---|---|
| FAO/WHO/UNU 2004 | adult_equivalents, reference_energy |
| IOM 1998 · IOM 2000 · IOM 2011 | inadequacy, above_ul |
| IOM 2000b | inadequacy (claims C) |
| IOM 2001 | inadequacy, above_ul (claims C) |
| NCHS 2017 | flag_presentation |
| WHO 2009 | who2009_levels |

## 9. When an entry fails

1. Page wrong, claim right → fix page in roxygen.
2. Page does not support claim → fix prose or delete claim. **Never keep a citation as decoration.**
3. Source unavailable/unread → remove entry; mark `pending` in `SOURCES.md` (as zinc, retinyl palmitate already are).

## 10. Acceptance criteria

- Each entry verified (place seen) or removed (reason here); `document()` leaves `man/` unchanged; six pages read clean in terminal; no orphan page numbers in prose.

## 11. How we will know it went wrong

Change one page number on purpose, regenerate, confirm `?page` moves; else the R/→man chain is broken. Restore via git checkout.

## 12. What closes this record

Entries verified/removed; fold one line into `map-index` §2 gap 1; delete this file.
