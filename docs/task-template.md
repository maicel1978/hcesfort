# Working record of one task

One task, one page, written **before** the work and closed by it. The purpose is
that a question is answered with its alternatives in view, not by the first
plausible move — and that whoever lands next sees why, not only what.

## When to write one

Write it when the task has a real choice in it: two or more serious alternatives,
or one alternative whose mistake is expensive and hard to reverse. Do **not**
write one for mechanical work — a missing example, a typo, a test that asserts
what the documentation already states. A record for a task with no choice is more
prose, and the project already has more prose than it can read.

## The nine fields

1. **Task.** One sentence: what this record is for.
2. **Why now.** The milestone and the item it serves (`ROADMAP.md`, §0 of the
   handoff, or a number in `docs/improvements.md`).
3. **What exists today.** The evidence, with the file and the command that shows
   it. No recollection, no "it is known that". If a number appears here, the
   command that prints it appears with it.
4. **Options.** At least two, each with what it costs, what it risks, what it
   gives. An option that nobody would defend is written and rejected, not
   omitted: the record exists to show the road not taken.
5. **Recommendation.** One option, and the reason the others lost.
6. **Decision.** The maintainer's words and the date. Empty until he decides, and
   never filled in by the assistant.
7. **Acceptance criteria.** How we know it worked, mechanically where possible:
   a command, a count, a page that renders.
8. **How we will know it went wrong.** The test that falsifies it. If nothing can
   falsify the change, the change is not worth making.
9. **What closes this record.** Either it folds into `DECISIONS.md` (a durable
   decision), or into a map or a register, or it is deleted. A record that stays
   open is a second roadmap, and two roadmaps is how this project lost a month.

## Rules

- **The record comes before the change**, and the change cites the record.
- **It never repeats a fact that has a home.** It points, with the pattern of
  `docs/map-index.md` §8: names, identifiers, counts and paths are safe, and a
  conclusion is a pointer, not a paraphrase.
- **A durable decision moves out.** If the answer will still govern in a year, it
  belongs in `DECISIONS.md` with its own ID; the record then only points at it.
- **Closing is part of the task.** Fold and delete the file in the same commit
  that declares the task done, or the file becomes another fragment to index.

## Where the records that already exist fit

The repository has been using this shape without naming it:
`docs/design-12e5.md`, `docs/design-adapter-engih.md`,
`docs/design-report-template.md`, `docs/design-reports-v2.md` and `-v3.md`,
`docs/design-food-group-shares.md`, `docs/design-task*.md`. This file names the
shape so that the next one looks like them instead of inventing a seventh
variant.
