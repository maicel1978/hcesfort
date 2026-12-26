# Current handoff

## 0. State on 2026-12-25 — read this first

This section wins over every other document. Everything below it is history.

**Where the work is.** Step 1 of the guide at the top of `ROADMAP.md` is **closed** by
the maintainer on 2026-12-24, after reading both reports: «implementa tu sugerencia, y
cierra la tarea, si aparece algo luego lo tomamos». Step 2 is split, by his choice on
2026-12-25 («hago tu sugerencia, que es a»): **2a**, one household of `hces_example`
calculated by hand now, in batches; **2b**, his ENGIH households 1, 13 and 40 move to
step 4, before publishing 0.1.0. The exact `ROADMAP.md`/`DECISIONS.md` lines for the
split are not yet rewritten: show them to him before editing (D-021).

**What step 1 changed.** On 2026-12-24
the maintainer answered the numbered list of changes: 1 to 46, with 30 reworded and
without 8, 29 and 36. They are applied, in Spanish and in English. He also approved 33
new households in `hces_example` (D-022) and, line by line, the two tests this forced.
No code of `R/` changed; `hces_example` and its stored results did. On closing, three
suggestions he accepted: labels at the edge of a figure are printed whole, the baseline
scenario has one name, and section 1 says how many households without adult female
equivalent it counts (1,931 = 1,895 + 36 in the example). The last one added one line
per language to `_snaps/report-snapshots.md`; he saw both lines and said yes.

**Step 2a in progress (household 416, `hces_example`).** A worksheet was prepared
for household 416 (2 members: woman 49, girl 10; 15 records), first batch of 6 records.
He calculated Part A (adult equivalents) by hand and the first grams columns. Review
found his method sound and three localised slips: an addition error in the reference
BMR (his 1303.59 for 1301.59, which propagated to the reference and the AFE), the rice
per-day cell dividing by 78 instead of 7, and the oil grams multiplied by 10 (density
0.92 read as 9.2); plantain and egg edible-per-day values were correct but placed in
the purchased-per-day column. Correcting A1 only was agreed for Part A; the sealed
expected values stay in `prueba_informe/paso2/sobre-sellado-416-tanda1.md` (local,
ignored) and are compared only after he sends his totals.

**Excel, not the R script.** A base-R script (data only, no package functions) was
prepared, tested and shown, but he rejected it as too close to circular validation.
The current route is an Excel/LibreOffice workbook he fills himself: data in yellow,
blank blue formula cells, all 15 records in one matrix on sheet `Calculo_Hogar416`,
plus `AFE`, `Factores` and `Notas_Dudas` sheets. Local copies (untracked, not package
files): `tarea-paso2-hogar416.xlsx`, `tarea-paso2-hogar416.pdf`, `ficha-paso2-tanda1.md`,
`paso2-hogar416.R` in the workspace root, with copies under `prueba_informe/paso2/`.
Formulae he must write (no argument commas, so Calc locale does not matter): AFE sheet
from its column D; matrix per record `=D*F`, `=M/G`, `=N*H`, `=O*I/100`, `=O*J/100`
(adjust row numbers to the sheet), totals with SUMA/SUM, then `=P18/AFE!C18` and
`=Q18/AFE!C18` if totals sit on row 18. If the workbook does not open for him, rebuild
it from `prueba_informe/paso2/ficha-hogar-416-tanda1.md` and these formulae.

**Parked debate (his request, end of step 2 / step 3 or a second version).**
Conversion factors are a bottleneck: a universal package must not leave a user in a
new country (his example: Peru) with no reference for piece weights. Dominican
field-weighed plantain weights (fruit vs cooking plantain types) belong in an adapter
or project table with a declared source, not in the universal core; what the core can
give is the reusable table mechanism, guidance and templates, and possibly updatable
per-context reference values. Nothing is implemented; the core stays frozen.

**Pending his decision.** The agent proposed skipping today's repetitive energy/iron
columns and keeping a three-block gate before publishing: (1) one clean spreadsheet
with household 416 complete (15 records) before the step-3 guides close their example;
(2) ENGIH households 1, 13, 40 in step 4; (3) population estimates checked against
`survey` and published tables in step 4, not by hand in a spreadsheet. He has not yet
confirmed this gate; do not record it as agreed.

**Checked.** Full suite 3,960 passed, 0 failed, on the closing change too. CI at `8701106`:
lint, coverage, Windows and three Linux jobs passed; see pull request 2 for the last one. The percentages of households without vehicle by
region, area and quintile were computed again without the package: the ten agree. Pull
request 2 exists only to run the checks: do not merge it, and do not close it while the
branch is in use.

**Whose turn it is.** His: bring the step-1 closing change to his laptop **by path,
never by merge** (still pending), and for step 2a open the Excel workbook, write the
AFE and matrix formulae himself, and send the totals (home energy/iron and per AFE)
plus any doubt line. Then compare against the sealed values and decide together
whether batch 2 (the remaining 9 records) follows to complete household 416.

**Noted, not touched.** In the example, zinc inadequacy goes from about 90% in the lowest
quintile to 0% in the highest, which is steeper than a real survey. For step 3: the note «Ingesta aparente, no ingesta
habitual…» is printed 13 times in the results report; it could be full the first time and
short afterwards, at the risk that a figure copied alone loses its warning.

**Rules.** `DECISIONS.md` D-021: core frozen, nothing without his yes, every test after
a change, no test changed for convenience. Before changing a stored text of a test, show
him the lines before and after.

**Not in the core.** The wording "Survey-provided quintile" (D-011) and what the
texts say about ENGIH figures belong in the `labels.csv` and `decisions.csv`
of the adapter, `hcesfort.engih2018`, which this session could not read (404).

### Closed: do not repeat or list as pending

| Item | Evidence |
|---|---|
| Function references | Approved by him on 2026-12-22 (review sheet §10, `65558d8`). Six functions with `@references`, thirteen entries; the eight `ref_*` tables carry their source. On 2026-12-23 no remote branch had more, and he confirmed that the help shows them after installing |
| `quantity`, D-015, D-016, the Spanish review sheet | Review sheet §§9 and 11, `f7b6987`, `cf81725`, `0aff47d` |
| Render from microdata | Both Spanish reports, without errors, core at `cf81725`, adapter at `ff797b0`, both data files `verified` by md5 |
| Comparison with the report of 2026-11-21 | 0 numbers differ: readiness 1,019 rows, results 535 rows; tables 11 and 27; 2 and 23 figures identical by md5; no visible `NA`; no warnings. `<figcaption>` to 0 is the intended change of `2897cbb`. The text differences (21 and 34 lines) were counted, not read |
| Glossary | Dropped by him on 2026-12-22 |

### For steps 2 and 3, not before

- He wants a README in Spanish and in English and two guides (vignettes or articles),
  one per report; each calculation with a small example that he can check by hand.
  Documenting and understanding are the same step for him.
- He asked whether that example could be the one of the README. Recommendation, to be
  decided in step 2: yes, the same `hces_example`, following one household through the
  chain. Today the README shows the code and no intermediate number. The README stays
  short and the steps go in the guides. The weighted percentage needs several
  households, and its interval is checked in step 4, not by hand.
- The limits are already written in English, in the README ("What the figures are and
  are not") and in section 5 of `vignettes/getting-started.Rmd`. Pending: his reading
  and the Spanish version. Do not list them as missing.
- Help, minor: `audit_log()` and `restore_audit()` have no example;
  `estimate_households()` (Parker et al. 2017) and `vehicle_coverage()` (Aaron et al.
  2017, WHO 2009) cite in the text and have no reference section.
- Drafts to use as input: the Spanish README, paired vignettes and logo on
  `arena/f9ed814f-hcesfort`; three beginner guides on `arena/b94782c0-hcesfort`. Rescue
  single files. **Never merge those branches:** the first one also changes the report
  templates and deletes `vignettes/getting-started.Rmd`.
- Recommendation he has not answered: publish 0.1.0 first and leave 1.0.0 for later.

### Critical review of the flow, 2026-12-23

Facts behind the four steps of `DECISIONS.md` D-020:

- From `main` (2026-11-21) to `b7f0b85` no line of code changed in `R/`, only comments;
  `docs/` grew by about 9,300 lines.
- `main` is an ancestor of `desarrollo-v0.1`, 289 commits behind, and the README installs
  from `main`. It still has the wrong nutrient in the bioavailability note (RV17).

Facts checked in the code:

- **An independent recalculation exists.** `data-raw/golden_example.R` uses base R and
  `survey` only and is compared at 1e-8. It covers national means, folate and iron
  inadequacy with interval, one difference and two food-group shares, under average
  content. It does not cover medians, domains or all or nothing. It was written by the
  same kind of agent as the package.
- **Iron against MIMI** (`wfp-MIMI/MIMI-R-functions`, `iron_inad_prev.R`, read only).
  Their bands for 5, 10 and 15% against the formula of `p_inadequate_probability()`
  rewritten in Python with our percentiles: at the middle of each band ours is 0.004 to
  0.055 higher; on invented lognormal intakes the prevalence is 0.6 to 2.5 points higher.
  Their cut-offs are 4 to 6% lower than IOM Table I-4 rescaled; the source of their
  cut-offs is unknown. Ours agrees with IOM Table I-7 within 0.01
  (`test-anchors.R`). R was not run.
- They apply it to intake per AFE, so there is a public precedent for what
  `docs/review-v0.2.md` finding 19 calls the package's own extension. Its proposed
  sentence was not found in `?inadequacy`, the README or the vignette.

### His machine and practical notes

- Laptop: package in `/c/trabajo/repos/hcesfor`, adapter in
  `/c/trabajo/repos/hcesfort.engih2018`. Older documents name `/d/repos/hcesfort`, the
  other computer.
- Reports: `/c/trabajo/informe-engih2018` (November, the reference) and
  `/c/trabajo/informe-engih2018-nuevo` (the one he reviews). Keep both, never overwrite
  them. The comparator is `/c/trabajo/compara.sh`, only on the laptop; it accepts the old
  and the new folder as arguments.
- Install: the Install button of RStudio, or
  `install.packages("C:/trabajo/repos/hcesfor", repos = NULL, type = "source")`.
  `devtools::install(..., upgrade = "never")` fails there. Install before rendering:
  Quarto uses the installed package, not the checkout.
- An agent's branch may share no history with `desarrollo-v0.1`; `git merge` then fails.
  Give him files by path (`git checkout origin/<branch> -- <files>`), never a merge.
- The last sessions had no R or Quarto: CI is the check, and it runs only on a push to
  `desarrollo-v0.1` or `main`, or on a pull request. Do not declare green what was not
  seen.
- Talk to him in plain Spanish, name things by what they are and not by their code, one
  task at a time, and check the repository before calling anything pending.

## 0a. Checkpoint 2026-12-21 (history)

Kept as evidence of what was closed on that date. §0 wins over it. Its "single next
action", the microdata render, is done.

- **Remote HEAD:** `6483579` ("Accept the label of the risk section"),
  pushed to `desarrollo-v0.1`. The maintainer's local tree is clean and
  aligned with it.
- **Scope of the 2026-12-21 work:** documentary and editorial only. No
  file of `R/`, no method, no API, no data contract and no number changed.

### Evidence of what is closed

| Item | Value | Where it was produced |
|---|---|---|
| Report tests (`filter = "report"`) | `PASS 1021`, 486.2 s | Maintainer's machine, 2026-12-21 |
| Vocabulary and snapshot contexts | `PASS 93`, after accepting 4 snapshot lines | Maintainer's machine, 2026-12-21 |
| Full suite (`devtools::test()`) | `PASS 3898`, 564.1 s, 0 failed, 0 warned, 0 skipped | Maintainer's machine, 2026-12-21, before the guard test of D-015 |
| Full suite (`devtools::test()`), with the guard test and the accepted snapshot | `PASS 3904`, 553.1 s, 0 failed, 0 warned, 0 skipped | Maintainer's machine, 2026-12-21 |
| Four rendered HTML (readiness and results, EN and ES) | `<figcaption>` 0; `alt` 21 / 2; `<table>` 25 / 11 | Same template, invented survey |
| Commits | `57924d9` (both reports name each other; `risk` label aligned), `6483579` (snapshot accepted) | `desarrollo-v0.1` |

The procedure that produced these values, with the commands and the
expected numbers, is `docs/verification-branch.md` §§16–20. The two suite rows
differ by six, and six is what the guard test of D-015 adds: an earlier run of
the same tree read `PASS 3900` with four failures in that test, and 3900 + 4 =
3904. The number moved because a test was added, not because the package
changed.

### What the two commits of 2026-12-21 changed

1. The four QMD templates now open with a visible paragraph saying what the
   report answers and naming the other report. Before, that dependency was
   written only in an HTML comment that never reached the reader.
2. The `risk` label of `terms.csv` is now `Inadequate apparent intake` /
   `Ingesta aparente inadecuada`, which is the heading of section 2 of
   `results.qmd` and the column header of the exhibit tables. Four of the
   five labels of the verdict table are now literally the headings of the
   results report.

### Do not repeat

- The section-by-section review of the rendered reports (M3.3) is closed
  with bounded scope (2026-12-19).
- The visual gate of §8 of `docs/verification-branch.md` (ten checks on the
  four renders) is closed: the values in the table above are its result.
- The level-1 vocabulary lint exists (`tests/testthat/test-report-vocabulary.R`,
  13 tests, 1.8 s) and runs with the report contexts. Five hits were found
  and one reached a reader; only that one was rewritten.
- The snapshot of the readiness verdict is accepted; do not re-accept it
  without a reason.

### Classification of what is open

**Confirmed, with evidence.** The report suite is green (1,021); the full
suite is green (3,904); the four renders exist and were reviewed; each
figure is printed once, with the title as `alt` and no visible caption;
each table is emitted as a single HTML table; `terms.csv` and
`results.qmd` agree on four of five section labels.

**Documented but not verified in this checkpoint.** The microdata render
(`12c.14c`). The reports have not been produced from the maintainer's
survey data since the template changes of 2026-12-21, so no number has
been re-checked against a microdata run.

**Pending.** (a) The microdata render and its visual gate. (b)
`devtools::check()` through CI, plus `lintr` on the touched files: Rtools
4.4 cannot build for R 4.6 on the maintainer's machine, so this runs in
CI. (c) The decision on `quantity`: it is a section of the verdict and a
subsection of `results.qmd`, and until it is decided the verdict table
announces one section more than the results report has headings. (d) The
order of the vignette and its opening map. (e) `@references` on the four
functions that apply an external method: they cite IOM, FAO and NCHS with
page numbers and nothing links the citation to the source. (f) Logo,
pkgdown site and report icon, deferred by the maintainer to release
preparation.

**Not determinable.** Whether the original analysis and the current core
treat absent household–vehicle records equivalently (M3.2, §1 below). It
still requires documentary evidence and must not be reopened without it.

### Single next action (done 2026-12-23)

Render the readiness and results reports from the maintainer's survey data
with the current template, and compare against the previous microdata run.
Acceptance criteria: the six counts (`<figcaption>`, `alt`, `<table>`) per
report and language; the sections the verdict enables on real data; no
`NA`, warning or dropped section in the render log; and any number that
moves, identified by table. Record the outcome here. Until that comparison
exists, do not change the template or the code.

*Addendum 2026-12-21 (session): the review adopted risk-tiered gates
(`DECISIONS.md` D-017; review sheet §§6.1–7). The render above remains the
single evidence bottleneck and the template/code freeze stands; in parallel,
Tier B/C review rows are batched without changing template or code (review
sheet §7). Tier A sections — `quantity`, reference truth, verdicts on
D-015/D-016, spec keep/delete — open one at a time. Each review-sheet section
carries a live Tracking line, updated in the turn its state changes.*

*Addendum 2026-12-22 (session handoff). Closed since this checkpoint, do not
reopen: pending item (c), `quantity`, is a subsection of Coverage (`f7b6987`,
review sheet §9), so all five labels of the verdict are headings; pending item
(e), the references, are present and checked against their sources (`0947aa8`,
`65558d8`, review sheet §10); of item (b), R-CMD-check (macOS included), lint and
coverage are green on `65558d8`, `f71271c` and `8be668a`. The review sheet
`docs/review-2026-12-21.md` is in Spanish since `0aff47d`. The next
conversational task is T10, the maintainer's yes or no on D-015 and D-016: start a
session from `desarrollo-v0.1` and read review sheet §§8 and 11; the prompt is
in §8. The microdata render above is still the single evidence bottleneck, and
the freeze stands.*

*Addendum 2026-12-22 (T10 closed). The maintainer approved D-015 and D-016 (review
sheet §11) and authorised one exception to the template freeze: three section names
changed in both languages, text only (`DECISIONS.md` D-015). When the microdata
render is compared with the previous run, those three names are expected to differ,
in the headings of the results report and in the verdict and inventory tables of the
readiness report; no number and none of the six counts may move because of them.
Next conversational task: T11, keep or delete `docs/spec-not-assessable.md`.*

### Boundaries, unchanged

- `desarrollo-v0.1` only; `main` stays read-only and unprotected.
- No microdata in the repository, in the conversation or in a document.
- No method, API, contract or default change without express authorization.
- An editorial change and a change of content do not travel in the same
  commit.

## 1. M3.2 completed — findings and boundary *(2026-12-20 checkpoint, kept as history)*

M3.2 is **DONE with a bounded documentary limitation**. The denominator matrix and the directed comparison are recorded in `docs/report-review-notes.md` §17.

- **Original analysis** (`maicel1978/analisis_ENGIH2018@7caab91`): `scripts/01_import.R` reads the sociodemographic `Base` sheet; `scripts/04_equivalente_adulto.R` builds the household frame `data_ema_hogar.csv`; `scripts/06_escenarios_fortificacion.R` completes missing household–vehicle-group combinations with `g = 0` before estimating coverage using `g > 0`.
- **Current core:** `R/vehicle-use.R` does not set `food_module_nonresponse` when `food_module_response` is absent. Households with no retained rows in grams receive `no_food_records` and `acquired = NA`; for a household with other retained food rows, the absence of a specific vehicle record is `acquired = FALSE`.
- **Consequence:** the original and current computational treatments of absent household–vehicle records are not equivalent.
- **Not determinable:** the questionnaire-level eligibility and response rule for R1, including whether the `data_ema_hogar.csv` frame matches the eligible/respondent population. Do not infer this from the eight-household difference between R1.4 and R2.2/R3.4.
- **Not established:** a defect, bias, scientific invalidity or correct replacement denominator.

No code, methods, adapter, data, report template or rendered output was changed. No R code, tests or Quarto render was run; no household-level microdata was accessed or transferred.

## 2. Findings already established — do not repeat

1. Denominators vary by result, nutrient, domain and scenario; there is no single survey-wide denominator for every result block.
2. R1.4 shows 7,996; R2.2/R3.4 show 7,988. The eight-household difference is compatible with D3's eight `all_records_lost` households but is not linked at household level.
3. The original zero-fill operation is documented in `scripts/06_escenarios_fortificacion.R` at commit `7caab91`; the current core's unknown/no-record behavior is in `R/vehicle-use.R`.
4. The exact questionnaire-level eligibility/response semantics are not determinable from the available evidence. Do not reopen this question without new documentary evidence.
5. The first structural review of the existing readiness/results HTML was completed. Detailed section-by-section critical review remains pending.
6. The maintainer's manual checks of households 1, 13 and 40 remain pending and are not replaced by this report-review work.

## 3. Single next action — M3.3

Continue the **critical review of the existing rendered reports**, section by section, in the order presented by each report:

- Review readiness and results separately, then compare concepts/terms shared between them.
- Use the existing Spanish and English artifacts already supplied and structurally inspected; do not request the same files again or re-render merely to duplicate the prior run.
- For each concrete observation, record the report, section/table/figure, what is visible, the applicable source or rule, and its classification: Confirmed, Documented but not verified, Pending, or Not determinable.
- Prioritize consistency of terminology, denominators, population descriptions, interpretation, notes/limitations and the relationship between readiness and results. Distinguish numerical/methodological issues from editorial or visual preferences.
- Open source code or a specific table/figure only when needed to answer a defined observation. Do not expand into general re-inspection.

## 4. Boundaries

- Work only on `desarrollo-v0.1`; `main` remains read-only and unprotected.
- No code, methods, API, data contracts, adapter, templates, report outputs or data changes as part of the initial M3.3 reading.
- No R execution, tests or render unless a later, specific reproducibility or accepted-edit task requires it.
- Do not request, access or transfer household-level ENGIH microdata.
- Do not treat the original zero-fill behavior as approval to reproduce it in HCESfort; semantic equivalence requires questionnaire/source evidence and an explicit maintainer decision.
- Do not turn report observations into implementation tasks until evidence, consequences and alternatives are recorded.

## 5. Session and local safety

The remote branch was verified at task start as `82c4cdba305908571716c7697dd8e4f68932388b`. This checkpoint writes only documentary updates on `desarrollo-v0.1`. The local working tree and local synchronization have not been verified.

At the next session:
1. Read `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff, the M3 charter and notes §17.
2. Verify remote HEAD; if it differs from the handoff's task-start baseline, inspect intervening commits before proceeding.
3. Verify local status before pulling or editing locally.
4. Resume only M3.3 using the already existing rendered artifacts and the prioritized questions in notes §8.
5. At close, update the review notes and handoff; update the roadmap only if task status or priority changes. Do not create a parallel continuity document.


## 6. M3.3 progress — readiness D1–D3 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §18.
- **Confirmed reader-facing issue:** D2 shows `food_module_response` absent; D3 shows zero households in «No respuesta al módulo de alimentos». In `R/vehicle-use.R`, an absent response column makes `food_module_nonresponse` false for every household. The displayed zero is therefore a default-derived status count, not evidence that the questionnaire had no nonrespondents.
- **Classification:** presentation/interpretation ambiguity; no computational defect established. The real questionnaire eligibility/response rule remains **Not determinable** as closed in M3.2 §17.3.
- **Boundaries respected:** no code, method, adapter, template, report, data or contract changed; no R/tests/Quarto run; no microdata accessed.
- **Artifact availability:** Spanish `readiness.html` and `results.html` were recovered from the accessible Library. A separate English rendered HTML was not located in the current Library search; bilingual real-data review remains pending.
- **Single next action:** review readiness section 4 (D4, linkage ladder), then record only new concrete observations. Do not repeat D1–D3 or reopen M3.2.

The working-tree/local synchronization remains unverified; check local Git status before pulling.


## 7. Continuity protocol review and current remote checkpoint (2026-12-19)

**Remote state verified:** the current desarrollo-v0.1 HEAD before this handoff update was dd49c4a29a7bca7c7713fad92d2b9200e0648d52 (docs: align branch protection contract with D-009). The immediately preceding report-review checkpoint is 6f9d2a081fe4a589997e280642e2e41a6fab590f (docs: checkpoint readiness D1-D3 report review). The current remote HEAD was resolved by fetching the branch ref directly; do not confuse the repository-wide commit-search result or main HEAD with the working-branch tip.

### Protocol review outcome

- **Confirmed:** START-HERE.md is the entry point and already describes the reading order, access limitations, standing authorization boundaries, cross-session continuity, checkpoint rules and closure requirements.
- **Confirmed:** AGENTS.md already contains the cross-provider collaboration contract: one active task, one writing owner, read-only independent review, evidence classifications, bounded scope, maintainer validation and checkpoint requirements.
- **Confirmed:** ROADMAP.md remains the operational source for task status and next action; DECISIONS.md is the canonical record of durable approved decisions/principles; docs/handoff.md is the live state transfer. No additional parallel protocol document is needed.
- **Corrected:** AGENTS.md previously said the maintainer must enable and verify protection for main, which conflicted with the explicit deferral in D-009 and with START-HERE.md/ROADMAP.md. Commit dd49c4a now states that branch protection is deferred, is not a current blocker, and that D-009's manual safeguards apply until it is revisited.
- **No further protocol gap requiring a repository edit was identified.** Existing rules for separate review and writing ownership already address controlled multi-model collaboration. Avoid adding another overlapping checklist or handoff file.

### Current status and boundaries

- M3.2 remains DONE with the documentary limitation in docs/report-review-notes.md §17.3.
- M3.3 remains the only ACTIVE roadmap task. D1–D3 are recorded in docs/report-review-notes.md §18.
- **Single next action:** continue M3.3 by critically reviewing readiness section 4 (D4, linkage ladder), recording only new, concrete observations. Do not repeat D1–D3 or reopen M3.2.
- M2.2 remains PAUSED under D-012.
- The review of the continuity documents did not modify code, tests, methods, APIs, data contracts, adapters, report templates, rendered reports or microdata. No R command, test suite or Quarto render was run.
- The separate English rendered HTML was not found in the accessible Library during the previous review; bilingual real-data report review therefore remains incomplete. Do not claim otherwise.
- Local working-tree status and local synchronization remain unverified. Before local work, inspect git status --short --branch; only pull with git pull --ff-only origin desarrollo-v0.1 if the tree is clean.

### Continuation instructions prepared outside the repository

A concise instruction block for the private ChatGPT Project is prepared in the session response. It should be pasted into the Project's instruction settings by the maintainer; no ChatGPT Project settings were changed from this repository session.

## 8. M3.3 progress — readiness D4 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §19.
- **Confirmed reader-facing ambiguities:** the bases of «Registros (%)» and «Gramos (%)» are not explicitly defined; the last two stages show identical counts without explaining the distinction; the note reports 2,271 exclusions by the adapter inclusion rule without naming the rule or stating the pre-exclusion total.
- **Limited arithmetic check:** 350,898/378,197 rounds to 92.8%, and 325,953/378,197 rounds to 86.2%. This supports the apparent denominator for the records column only; it does not validate source counts or gram-weight calculations.
- **Not established:** computational error, bias, inappropriate household loss, or a need to change code/adapter/methods. The meaning of the final two stages and the weighted-gram denominator remain unverified.
- **Boundaries respected:** no code, method, adapter, template, report, data or contract changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** continue M3.3 with readiness section 5 (D5, work queue), without repeating D4 or D1–D3.

The remote working branch was at `f6777b95c1698ad3b6765f93ce2d85daab514a7c` immediately before this handoff update. Local working-tree status and synchronization remain unverified.

## 9. M3.3 progress — readiness D5/D6 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §20.
- **Confirmed:** D5 is a 731-row operational queue. Some rows have no measurable gram share (`—`) but remain in the queue because they have units without grams or unmatched records. D6 is titled as the proportion linked as foods in the queue are resolved.
- **Reader-facing ambiguities:** the last D5 column appears cumulative but does not say so or define its denominator; «unidades sin gramos» is undefined; the report does not state the ordering/prioritisation criterion or distinguish clearly between items with and without measurable gram contribution.
- **Not established:** an incorrect calculation, a wrong queue order, or that all 731 items contribute positive grams. The 1.4% aggregate reported in D1 was not recalculated.
- **Boundaries respected:** no code, method, adapter, template, report, data or contract changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** continue M3.3 with readiness section 6 (stop rule and its cost; D7/D8), without repeating D5/D6 or D1–D4.

The remote working branch was at `3299047697e9384e65d3c4c3710ba292f27876a0` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 10. M3.3 progress — readiness D7/D8 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §21.
- **Confirmed:** D7 shows 1.4% unlinked grams (95% CI 1.3–1.5) and states that a 0% linkage threshold is met. The zero-threshold issue was already identified in earlier review; D7 confirms its continued display and is not a new calculation audit.
- **Confirmed:** D8 region and quintile sample counts each sum to 8,892 households. The tables compare each domain with the rest of households; the report discloses that no multiple-comparison adjustment is applied.
- **Reader-facing issues:** the meaning of «cost» is not explained; the 0% threshold yields a non-informative pass statement; rounded confidence limits of 0.0 for quintiles 2 and 5 appear inconsistent with «yes» flags, although unrounded intervals may exclude zero; the complement comparison could be explained more explicitly.
- **Not established:** wrong estimator, incorrect significance flag, bias, or an error in the configured threshold. Unrounded intervals and the source of the threshold remain unavailable.
- **Boundaries respected:** no code, method, adapter, template, report, data or contract changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** continue M3.3 with readiness section 7 (D9, energy plausibility), without repeating D7/D8 or D1–D6.

The remote working branch was at `fe84941ee8192281fc4f5c17f968a72060392ca9` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 11. M3.3 progress — readiness D9/D10 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §22.
- **Confirmed:** D9 reports median apparent energy 2,249 kcal/day per adult-female equivalent (95% CI 2,205–2,304), 98.2% of the 2,291-kcal reference; 524 households above 6,000 kcal are not plotted; 790 households outside 500–6,000 kcal are excluded from results (`energy_action = "exclude"`). D10 states the range is an original-analysis choice without a published source.
- **Reader-facing ambiguities:** whether n=8,778 includes the 524 households not plotted; whether 8.7% and its CI are weighted while 790 is an unweighted count (790/8,778 ≈ 9.0%); how exclusion affects results denominators; and which D10 items are decisions versus pending assumptions.
- **Confirmed terminology conflict:** D10 and D8 use «quintil de gasto» although D-011 requires the neutral «Quintil suministrado por la encuesta» until direct documentation supports the expenditure interpretation.
- **Not established:** error in D9's histogram/estimates, the energy threshold's scientific validity, or a computational defect in `energy_action`.
- **Boundaries respected:** no code, method, adapter, template, report, data or contract changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** finish the readiness appendix/inventory review, then start the results report section by section. Do not repeat D1–D10.

The remote working branch was at `025c3ac4e610ff879dab25bd371ae5236fe6642d` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 12. M3.3 progress — readiness appendix and transition to results (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §23.
- **Confirmed:** DA1 is a 36-row full inventory; D2 is a narrower selection and the report explicitly says optional present/complete variables appear only in DA1. They are not exact duplicates.
- **Confirmed recurring terminology issue:** DA1 repeats «quintil de gasto» for `households$quintile`, conflicting with D-011's neutral label. This is the same finding as §22, not a separate defect.
- **Readiness review status:** sections 1–8 and appendix DA1 of the available Spanish `readiness.html` have now been reviewed and recorded in §§18–23. This is not report acceptance, calculation validation, or bilingual completion; the rendered English HTML is still unavailable in the accessible Library.
- **Single next action:** start M3.3 review of the Spanish `results.html` from its first section. Assess its own content independently; do not automatically transfer readiness findings.

The remote working branch was at `a09f923d39c219a3842608a01ff2cbfa696f37c7` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 13. M3.3 progress — results R0/R1 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §24.
- **Confirmed strengths:** R0 clearly distinguishes apparent intake from usual intake and explicitly says the figures are for comparing scenarios, not estimating prevalence of inadequacy. R1.1's two series are identical for all nine vehicles, explaining why the points overlap.
- **Reader-facing issues:** R0's vitamin D value label is crowded near the panel boundary; R1.3 shows medians of 0 g for sweet biscuits and pastry without explaining rounding/interpretation, and uses EMA on the axis without expansion; R1.4 uses a 0–100% axis for values only 0.3–2.1%, obscuring detail.
- **Known item not reopened:** n=7,996 in R1 versus n=7,988 in R0 is the already documented eight-household difference from M3.2. The «quintil de gasto» label repeats the D-011 terminology conflict.
- **Not established:** calculation/denominator error, missing R1.1 series, or incorrect medians. No code, methods, adapter, template, report or data changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** continue M3.3 with results section 2 (R2, apparent inadequate intake), without repeating R0/R1.

The remote working branch was at `a4f1c5312bf2171783260ebc4c9a496921b5cfe3` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 14. M3.3 progress — results R2 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §25.
- **Confirmed:** R2.1 values agree with R0 and the R2.1 table. R2.2 figures agree with the table values reviewed; region, zone and quintile counts each sum to 7,988 households.
- **Reader-facing issues:** vitamin D labels near 100% are crowded at the right edge in R2.2; the descriptive role of the national reference line versus inferential comparisons between domains could be made explicit.
- **Known item not reopened:** «quintil de gasto» repeats the D-011 terminology conflict.
- **Not established:** error in estimates, confidence intervals or denominators. No code, methods, adapter, template, report or data changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** continue M3.3 with results section 3 (R3, fortification scenarios), without repeating R0–R2.

The remote working branch was at `fea4d70d1e1aa9319d2028d552268fec0cb68184` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 15. M3.3 progress — results R3 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §26.
- **Confirmed:** R3.1 documents six scenarios in 105 rows; R3.2 gives paired differences and tabulated 95% CIs; R3.3 displays maximum-level exceedance with visible intervals; R3.4 compares scenarios by quintile.
- **Confirmed presentation discrepancy:** the R3.2 folate figure does not visibly show the difference CIs that are present in its table; other nutrient figures show them. The cause is not known. Iron intervals may be too narrow to distinguish at the displayed scale.
- **Known item not reopened:** R3.4 repeats the D-011 quintile-label conflict.
- **Not established:** error in estimates, paired differences, intervals, compliance or scenario inputs. No code, methods, adapter, template, report or data changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** continue M3.3 with results section 4 (R4, contribution by food group), without repeating R3.

The remote working branch was at `290841f49c93b0fe3e4e047b0a0ade0f6f0ed90e` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 16. M3.3 progress — results R4 and technical note (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §27.
- **Confirmed:** R4.1 proportions sum to 99.8–100.1% by nutrient, consistent with rounding; the technical note states that 790 implausible-energy households remain in the sample design but are excluded from all estimates; RT1–RT3 document requirements, presentation standards and iron sensitivity.
- **Confirmed presentation issue:** RT2 labels its value column «Valor (%)» despite mixing confidence level, household counts, effective sample size, proportions, ratios and degrees of freedom. The header is misleading.
- **Other presentation issues:** R4.1 labels near zero are clipped at panel edges and its 95% CIs are not visually legible although tabulated.
- **Documented pending interpretation:** the vitamin A sugar level remains read as retinol pending consultation of NORDOM 602; the report shows a substantial alternative sensitivity if read as retinyl palmitate.
- **Not established:** error in R4.1 contributions, intervals, nutrient requirements or sensitivity calculations. No code, methods, adapter, template, report or data changed; no R/tests/Quarto run; no microdata accessed.
- **Single next action:** complete the results appendix table review for structure, labels and consistency with the main exhibits; do not repeat numeric checks already recorded.

The remote working branch was at `0cbf229ab761116aaf5cf27a0186b32573c2b007` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 17. M3.3 progress — Spanish results appendix and report review closure (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §28.
- **Confirmed:** the results appendix contains 23 tables corresponding structurally to R0–R4 and RT1–RT3. Table row counts and headings were inventoried; selected arithmetic checks are recorded in §§24–28.
- **No general table/figure mismatch established.** The R3.2/R3.4 paired differences can differ by 0.1 from subtraction of displayed marginal percentages rounded to one decimal; no discrepancy above 0.1 was found in the check. This is not treated as an error.
- **Spanish report review status:** the main sections, technical note and table appendix of both `readiness.html` and `results.html` have been reviewed and recorded in `docs/report-review-notes.md` §§18–28. This is not a full statistical validation, report acceptance or bilingual completion; the rendered English HTML is still unavailable in the accessible Library.
- **Single next action:** consolidate readiness/results findings into an M3.3 closure matrix, separating editorial corrections, items requiring adapter/core evidence, and matters requiring maintainer methodological decisions. Do not edit reports yet.

The remote working branch was at `cf27ac93a7dde4724e1674c1c1072c03ce1ebae0` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 18. M3.3 consolidation matrix and current continuation point (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §29 consolidates the findings from readiness/results without creating a parallel document.
- **Matrix outcome:** 12 grouped findings: D4 denominator/stage semantics; D5 queue semantics; D7 zero threshold; D8 rounded CIs; D9 energy denominator/weighting and range; D-011 quintile label; R1.3 zero medians/EMA; R1.4 scale; R3.2 folate CI display; R4.1 clipping/CI visibility; RT2 mixed-unit header; D10 decision-status clarity.
- **Keep:** apparent-intake caveat; exclusion note; cumulative scenario explanation; multiple-comparison caveat; the already reconciled eight-household difference; ENGIH errata 12c.15 as a separate deliverable.
- **Review boundary:** Spanish readiness/results HTMLs reviewed; English rendered HTML not located in accessible Library. Selected numerical checks only, not full statistical validation. No report, template, code, method, API, contract or data changed.
- **M3.3 status:** remains ACTIVE. Spanish review is documented but not a complete bilingual review or report acceptance.
- **Single next action:** ask the maintainer to decide whether the English rendered HTML can be supplied/located or whether M3.3 acceptance should be explicitly limited to Spanish; then resolve the grouped findings in the matrix in the order evidence/decisions require.

The remote working branch was at `2fee41737942153d373f3a97d2bb434c09bcc12b` immediately before this handoff update. Local working-tree status and local synchronization remain unverified.

## 19. M3.3 progress — English synthetic reports reviewed (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §30.
- **Remote branch baseline before this handoff update:** `026f8597a9e24d66c28e5d182213b985f330f613` (`docs: record English synthetic report review`).
- **Artifact distinction:** the supplied `readiness(1).html` and `results(1).html` are English reports built around `hces_example` and explicitly invented example inputs. They are not English renderings of the Spanish ENGIH reports. Do not compare their values or table counts as bilingual versions of one analysis.
- **Confirmed structural parity:** English and Spanish readiness/results Quarto sources have matching section/exhibit sequences. The language dictionaries have 259 matching term codes and 58 matching label entries. Both supplied English HTMLs declare `lang="en"`.
- **New editorial findings:** `Composition rows` labels a `composition_id` column containing identifiers; `At compliance 1 (%)` does not communicate 100% compliance clearly; the `choice energy_action` phrase is awkward in both languages. See M3.3-13–15 in notes §30.3. The apparent-intake/not-usual-intake caveat is present in English and should be preserved.
- **Important qualification:** the synthetic example's `Expenditure quintile` label is not treated as a new D-011 violation. D-011 governs the unresolved ENGIH field; do not generalize it to a distinct synthetic variable without evidence.
- **Classification:** English template structure and dictionary coverage **Confirmed**; the supplied English HTMLs are synthetic examples **Confirmed**; availability of an English ENGIH rendered pair **Pending**; bilingual numerical/methodological equivalence for ENGIH **Not determinable**.
- **Boundaries respected:** no template, language resource, report, code, method, API, contract or data changed. No R/tests/Quarto render ran and no microdata was accessed. Local working-tree status remains unverified.
- **M3.3 status:** remains ACTIVE. M2.2 remains PAUSED under D-012.
- **Single next action:** obtain the maintainer's decision on whether English ENGIH HTMLs can be located/supplied or whether M3.3 acceptance should be explicitly limited to the completed Spanish ENGIH review plus the English synthetic-template review. Then resolve the §29 matrix and §30 editorial findings in priority order, without editing templates until specific changes are approved.

The remote working branch was verified at `026f8597a9e24d66c28e5d182213b985f330f613` immediately before this handoff update. The local working tree and local synchronization remain unverified.



## 20. M3.3 — decisión sobre alcance bilingüe y simetría (2026-12-19)

- **Decisión del mantenedor:** no existen informes ingleses correspondientes al análisis ENGIH 2018 disponible; el análisis dominicano se realizó únicamente en español.
- **Consecuencia para M3.3:** la revisión histórica se limita a los informes ENGIH españoles y a la revisión estructural/editorial de los ejemplos sintéticos ingleses. No se bloquea el cierre por ausencia de una renderización ENGIH inglesa.
- **Requisito de publicación:** se mantiene la simetría entre plantillas es y en: mismas secciones, exhibiciones y capacidades; cobertura coherente de recursos de idioma; equivalencia de conceptos, cautelas y decisiones; y correspondencia de resultados cuando ambos informes se generen con los mismos datos y configuración.
- **Límite de evidencia:** los ejemplos sintéticos ingleses no prueban equivalencia numérica o metodológica con ENGIH. La renderización comparada de un mismo análisis en ambos idiomas queda pendiente para la fase de publicación, cuando exista esa ejecución.
- **Review record:** docs/report-review-notes.md §31.
- **M3.3:** continúa ACTIVE; la ausencia de HTML ENGIH ingleses deja de ser un bloqueo. La matriz de §29 y los hallazgos editoriales de §30.3 siguen pendientes de resolución/priorización.
- **Boundaries:** no se modificaron plantillas, recursos, informes, código, métodos, API, contratos ni datos; no se ejecutaron R/tests/Quarto ni se accedió a microdatos.
- **Branch:** desarrollo-v0.1; baseline remoto verificado antes de esta actualización: b452bc6768dda94852270e029fb047a636e6e6c1. Estado local no verificado.

**Siguiente acción única:** continuar la resolución priorizada de la matriz de hallazgos M3.3 (§29), distinguiendo cuestiones documentales/editoriales de las que requieren evidencia del core/adaptador o decisión metodológica del mantenedor.


## 21. M3.3 — alcance bilingüe alineado y trazabilidad RT2 (2026-12-19)

- **Remote baseline at session start:** `3c096b82359bbd9c18762012b83463554f2ab792` on `desarrollo-v0.1`.
- **Operational documents aligned:** `DECISIONS.md` D-014 records bilingual parity as an approved principle; `ROADMAP.md` M3.3 and `docs/report-review-charter.md` now distinguish Spanish ENGIH reports from English synthetic examples. The absence of an English ENGIH rendering is no longer a blocker. No roadmap status changed: M3.3 remains ACTIVE and M2.2 PAUSED.
- **Source trace:** `docs/report-review-notes.md` §32 traces RT2 through `inst/report/exhibits.csv`, `inst/report/_scenarios.R::standard_table()`, `inst/report/_inputs.R`, `data-raw/presentation_standard.csv` and `man/ref_presentation_standard.Rd`. It confirms that heterogeneous threshold values are passed into a four-column table without a unit field, explaining the misleading `Valor (%)` heading. A possible display correction is documented as a recommendation only; no code/resource/template was changed.
- **Adapter boundary:** `docs/design-adapter-engih.md` locates executable adapter implementation in companion repository `hcesfort.engih2018`. Its sources are absent from the inspected `hcesfort` tree. D4/D5/D6 constructor and denominator semantics cannot be verified from the core repository or HTML alone; keep M3.3-01/-02 pending until authorized source access. No microdata requested or accessed.
- **Files changed:** `DECISIONS.md`, `docs/report-review-charter.md`, `ROADMAP.md`, `docs/report-review-notes.md` and this handoff only. No R/tests/Quarto run; no package code, reports, templates, adapters, methods, APIs, contracts or data changed.
- **Local state:** not verified.

**Single next action:** continue M3.3 by examining the next finding that can be resolved from the available core/report sources, while preserving M3.3-01/-02 as adapter-source-dependent and carrying RT2's proposed presentation correction to the later maintainer decision stage.


### Continuation addendum — R1.4 source trace (2026-12-19)

- `docs/report-review-notes.md` §32.3 now records that `inst/report/_coverage.R::no_vehicle_by_domain()` requests a percentage figure and `inst/report/_figures.R::fig_interval()` explicitly fixes its axis to 0–100 when `percent=TRUE`.
- This confirms the source of the scale, not that the scale is optimal. A narrower axis could exaggerate small differences and changing the shared helper could affect other figures. Keep the issue as a presentation decision; no code or template changed.


## 22. M3.3 — D8 interval rounding traced to source (2026-12-19)

- **Remote branch HEAD verified:** `242c82429a60b4c44c9d414aeebcdbb2deaed2fb` on `desarrollo-v0.1` before this documentation update.
- **Review record:** `docs/report-review-notes.md` §33.
- **Confirmed source path:** `inst/report/_readiness.R::unlinked_table()` applies `pct()` to D8 estimates and interval limits but carries the `differs` flag separately. `inst/report/_tables.R::pct()` is `round(100 * x, 1)`. In `R/estimate-unlinked-helpers.R::unlinked_cell()`, `differs` is derived from the numerical interval limits before report formatting.
- **Interpretation:** one-decimal display rounding can make a small nonzero interval endpoint appear as 0.0 while the unrounded interval excludes zero. This is a confirmed mechanism consistent with the reviewed HTML, not proof of the exact unrounded values for quintiles 2 and 5; those values are unavailable in the HTML.
- **Classification:** display rounding and pre-formatting flag derivation **Confirmed**; exact unrounded endpoints **Not determinable** from the available HTML; statistical error **Not demonstrated**. Keep M3.3-04 as a presentation ambiguity, not a demonstrated inferential contradiction.
- **Boundaries:** no report was re-rendered; no R/tests were run; no code, report, template, method, API, contract, adapter or data changed; no microdata was accessed.
- **M3.3:** remains ACTIVE; M2.2 remains PAUSED under D-012. Local working-tree status and synchronization remain unverified.

**Single next action:** continue M3.3 with the next finding resolvable from available sources; carry any D8 display refinement to the M3.5 editorial decision stage and do not change the estimator or decision rule.


## 23. M3.3 — D9: distinguir porcentaje ponderado y recuento (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §34.
- **Confirmed source path:** `inst/report/_readiness.R::energy_table()` obtains the reported proportion and interval from `estimate_households(..., statistic = "proportion")`; the survey design uses household weights (`R/design.R::as_hces_design()`). The displayed `n` comes from the median estimate. `energy_action_note()` reports 790 as a raw count of flagged households.
- **Interpretation:** 8.7% is a survey-weighted estimate; 790 is an unweighted count. Thus 790/8,778 ≈ 9.0% is not expected to equal 8.7%. This explains the apparent discrepancy at the level of estimator construction; it does not independently reproduce the weighted estimate or validate its interval. The exact equality of the populations behind the median and proportion is not asserted.
- **Editorial recommendation, not decision:** state explicitly which quantities are weighted estimates and which are raw counts, and clarify what `n` refers to. Carry this to M3.5; no report/template/code change now.
- **Boundaries:** no R/tests/Quarto run; no re-estimation or rerender; no code, report, template, method, API, contract, adapter or data changed; no microdata accessed.
- **M3.3:** remains ACTIVE; M2.2 remains PAUSED under D-012. Local working-tree status remains unverified.

**Single next action:** continue M3.3 with the next finding resolvable from available sources; keep the D9 wording recommendation for M3.5.


## 24. M3.3 — R1.3 quantity and AFE trace (2026-12-19)

- **Remote branch HEAD at start of this checkpoint:** 3994a86bb27928686027a22166c0f70ba787310e on desarrollo-v0.1. This is a branch HEAD, not a file/blob SHA.
- **Review record:** docs/report-review-notes.md §35.
- **Confirmed construction:** convert_units() derives grams/day from converted acquired quantities, household share and recall period; vehicle_coverage() allocates the purchased-basis grams to each vehicle using vehicle_fraction, sums by household and vehicle, and divides by household AFE. No edible-portion or yield adjustment is applied to this vehicle quantity.
- **Confirmed estimand:** R1.3 estimates the survey-design median of qty_vehicle_g_d among rows with acquired == TRUE, using survey::svyquantile() and a Woodruff interval.
- **Important qualification:** acquired is based on included record presence (n_records > 0), not on successful gram conversion. Missing gram records contribute zero in the quantity sum. A household can therefore be classified as acquiring a vehicle while its computed quantity is zero or understated. This is a possible exact-zero mechanism distinct from display rounding.
- **Confirmed presentation path:** precision() calls flag_presentation(); this classifies presentation status and does not round the median. Separately, quantity_vehicle() passes scale = round through shown_pair() to display(), which rounds the estimate and both interval limits to whole grams.
- **Not determinable:** the exact source of the ENGIH 0 g medians (exact calculated zero, zero caused by missing gram conversions, or positive values rounded to zero), and the frequency of missing-gram records. No microdata were requested or accessed.
- **Bilingual terminology:** Spanish median_g uses EMA and English uses AFE; R1.3 titles spell out «equivalente de mujer adulta» / «adult female equivalent», while the short table/figure labels use the acronyms without an explicit parenthetical expansion identified in the inspected term resources. Explicit first-use expansion is a recommendation only.
- **Boundaries:** no R/tests/Quarto run; no report rerender; no code, report, template, method, API, contract, adapter or data changed. M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. Roadmap status and decisions did not change.
- **Local state:** not verified in this session; no claim of local synchronization or clean working tree.

**Single next action:** continue M3.3 by tracing M3.3-09 (R3.2: visibility of the folate confidence intervals in the figure) through the figure builder and its data, without rerendering; carry R1.3 wording/display recommendations to the later decision stage.


## 25. M3.3 progress — R3.2 folate figure source trace (2026-12-19)

- **Remote branch HEAD before this handoff update:** `65fa192fb3cc323f7ee5a0140000aa2a745463c1` on `desarrollo-v0.1`; the current handoff update creates the next branch commit. The SHA is a branch commit, not a file/blob SHA. Local status and synchronization remain unverified.
- **Review record:** `docs/report-review-notes.md` §36.
- **Confirmed source path:** `_scenarios.R::compute_effects()` calls `estimate_difference()`; `effect_exhibit()` derives table and figure presentations from the same estimates; `effect_display()` preserves `ci_low`/`ci_high` for the figure and renames them only for the table; `fig_effect()` uses those columns in its interval layer. R3.2 is registered to `effect_figure` in `exhibits.csv`.
- **Confirmed limitation:** no folate-specific branch was found in the inspected builder. Static source inspection does not identify why the folate intervals are not visible. The table's displayed limits alone do not prove what values reached the plotted layer.
- **Not determinable:** whether the cause is data, filtering, aesthetic/geom mapping, scale or rendering. No estimation defect has been demonstrated.
- **Boundaries:** no R/tests/Quarto run, no rerender, no microdata access or transfer, and no code, report, template, method, API, contract, adapter or data changes.
- **Superseded next action:** the proposed RStudio diagnostic is not appropriate for these report folders and is withdrawn. The safe boundary and current status are recorded in §26 below and in `docs/report-review-notes.md` §37.


## 26. M3.3 checkpoint — R3.2 folate investigation safely bounded (2026-12-19)

- **Remote branch:** `desarrollo-v0.1`.
- **Verified remote HEAD before this checkpoint:** `1899bf956187f7a48323f6298aa6314781ba62cb`, confirmed by `git ls-remote origin refs/heads/desarrollo-v0.1` supplied by the maintainer and by fetching the operational documents at that exact commit.
- **Comparison:** this HEAD is 64 commits ahead of the previous task-start baseline `82c4cdba305908571716c7697dd8e4f68932388b`, with no commits behind. The intervening changes touch six documentation files; the current roadmap and decision register were recovered from the verified HEAD.
- **Review record:** `docs/report-review-notes.md` §37. The obsolete RStudio diagnostic instruction in §36.1 has been replaced with the safe execution boundary.
- **R3.2 finding:** static inspection confirms that the intended figure path retains `ci_low`/`ci_high` and that the interval geometry supports horizontal ranges. It does not identify why folate intervals are absent visually. The report's `_inputs.R` calls `engih2018_survey(engih2018_data_dir(), options)`; `_chain.R` performs top-level processing. Do not source these files or render `results.qmd` for this investigation.
- **Classification:** source path and geom compatibility **Confirmed**; visual observation in the supplied HTML **Documented, not independently reverified in this checkpoint**; exact plotted values and cause **Not determinable**; estimation/CI defect **Not demonstrated**.
- **Boundaries:** no R, tests, Quarto render or `source()`; no microdata accessed or transferred; no package code, report, template, adapter, method, API, contract or data changed. Only the two canonical documentation files were updated.
- **Roadmap/decisions:** no status or priority changed; M3.3 remains the only ACTIVE task and M2.2 remains PAUSED under D-012. No new durable methodological/design decision was made.
- **Local state:** the maintainer's prompt shows the current directory on branch `desarrollo-v0.1`, but local working-tree cleanliness and synchronization were not checked. Do not claim the local tree is clean or synchronized.

**Single next action:** resume M3.3 with the next finding in the existing review matrix that can be resolved from documents or core sources without running the ENGIH data pipeline; keep M3.3-09 pending/not determinable unless already-available aggregated layer data emerge.


## 27. M3.3 progress — bilingual composition header M3.3-13 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §38; supplemental finding first recorded in §30.3.
- **Confirmed:** the current Spanish and English `terms.csv` resources still label `composition_id` as «Filas de composición» / “Composition rows”, while the column contains composition identifiers such as `C08`. This is a confirmed semantic/editorial label mismatch, not evidence of a data or calculation defect.
- **Pending:** choose a more accurate bilingual label. No replacement was selected or applied.
- **Boundaries:** only the two language-resource files were read. No resource, code, report, template, method, API, contract, adapter or data was changed. No R, Quarto or tests; no microdata access.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. No status, priority or durable design decision changed; ROADMAP.md and DECISIONS.md were not changed.
- **Remote state:** the working branch was verified at `8118a7b75e10f8af6f5f55b91553c2c219abcc37` before this documentary update. The notes update was committed on `desarrollo-v0.1`; local working-tree status and synchronization remain unverified.

**Single next action:** continue M3.3 with the next supplemental bilingual-report finding resolvable from current core resources or documentation, without repeating completed inspections or entering the ENGIH data pipeline.


## 28. M3.3 checkpoint — M3.3-14 «At compliance 1 (%)» delimitado (2026-12-19)

- **Rama:** `desarrollo-v0.1`.
- **HEAD remoto al iniciar la revisión:** `1a7a20ed0bad37eff6afe1a546d606a6e4cc1b3d`; coincidía exactamente con el checkpoint indicado por el mantenedor (cero commits ahead/behind).
- **Registro de evidencia:** `docs/report-review-notes.md` §39, añadido en el commit `25e624ba48dd00ac80c6b37b898eced1305426dc`.
- **Hallazgo:** los encabezados vigentes son «At compliance 1 (%)» / «Con cumplimiento 1 (%)». `compliance = 1` significa que el 100 % del vehículo fortificable está fortificado; no significa 1 % ni cumplimiento observado por los hogares.
- **Ruta confirmada:** `inst/report/_upper.R::with_ul_bound()` copia los escenarios, fija todos los valores de `compliance` en 1, vuelve a aplicar los escenarios y calcula la proporción estimada por encima del UL, emparejada por nutriente y escenario. La columna `above_ul_full` se presenta como porcentaje y como punto hueco en la figura. `_upper.R::above_ul_estimates()` selecciona la comparación total cuando está disponible y, en su defecto, la parte añadida. La estimación usa el diseño de encuesta y el método de intervalo Korn–Graubard mediante `_results.R::est()`.
- **Clasificación:** significado y ruta de construcción **Confirmados**; encabezado poco claro **Confirmado como problema editorial**; defecto de cálculo **No demostrado**; reproducción numérica de ENGIH **No realizada/no determinable en este alcance**; formulación sustituta **Pendiente de decisión del mantenedor**.
- **Recomendación no aprobada:** «At 100% compliance (%)» / «Con cumplimiento del 100 % (%)» por concisión, o «At full fortification compliance (%)» / «Con cumplimiento completo de la fortificación (%)» si se prioriza mayor explicitud. La nota actual que explica la cota superior debe conservarse.
- **Límites:** solo lectura estática de recursos y fuentes. No se ejecutó R, Quarto, tests ni pipeline ENGIH; no se accedió a microdatos; no se modificaron código, recursos lingüísticos, informes, plantillas, adaptadores, métodos, API, contratos ni datos. Solo se actualizaron este registro de evidencia y el handoff.
- **Roadmap/decisiones:** M3.3 continúa como única tarea ACTIVE; M2.2 continúa PAUSED por D-012. No cambia estado, prioridad ni decisión aprobada; no se modificaron `ROADMAP.md` ni `DECISIONS.md`.
- **Estado local:** no se verificaron sincronización ni limpieza del árbol local. No afirmar que está limpio o sincronizado.

**Single next action:** reanudar M3.3 con M3.3-15, ya registrado en `docs/report-review-notes.md` §30.3. No se inició esa tarea en este checkpoint.


## 29. M3.3 checkpoint — maintainer checklist consolidated (2026-12-19)

The maintainer approved the proposed documentation update after the checklist-to-canonical-record comparison. The detailed response matrix and editorial principles are recorded in `docs/report-review-notes.md` §40. This checkpoint updates continuity only; it does not authorize code, method, calculation, API, contract, adapter, template, language-resource or rendered-report changes.

### Consolidated status

- **Accepted in principle:** M3.3-01, 02, 03, 06, 10, 11, 12, 13, 14, 15, 16 and 17. M3.3-16 remains accepted in principle; only its description mismatch remains to be reconciled. M3.3-15 is accepted in principle; only its bilingual editorial wording remains to be specified. Do not reopen its pertinence.
- **Comment requiring precision/editorial resolution:** M3.3-04, 05 and 08. Preserve the existing evidence limits; in particular, do not treat the maintainer's D9/D10/`energy_action` clarification as resolving the separate weighted-estimate versus raw-count discrepancy in §29.
- **No response:** M3.3-07 remains open.
- **Description mismatches requiring reconciliation:** M3.3-09 and M3.3-16. For M3.3-09, keep the checklist's repeated-identifier/readability concern separate from the canonical folate confidence-interval finding investigated in §37. For M3.3-16, do not merge the checklist's statement about interval presentation/suppression with the distinct description in §30.3 concerning non-proportion results, household counts and degrees of freedom.

### Evidence and scope boundaries

Previously supported evidence in §§32–39 remains valid and is not to be repeated without new evidence. M3.3-13 and M3.3-14 remain delimited as documented; M3.3-17's apparent-intake caution remains in force. No claim of external scientific validation is made. No code, methods, calculations, APIs, contracts, adapters, templates, language resources or reports were changed; no R, Quarto, tests or pipelines were run; no ENGIH microdata were accessed or transferred.

### Single next action

Reconcile the exact checklist/report passages underlying M3.3-09 and M3.3-16 using already available artifacts, without reopening the bounded technical investigation in §37 or closing unanswered M3.3-07; then specify the bilingual editorial wording for already accepted M3.3-15.


## 15. M3.3-16 — aprobación editorial S1/S3 y checkpoint documental (2026-12-19)

- **Decisión del mantenedor:** acepta las formulaciones bilingües afinadas de S1 y S3 como descripciones generales de las reglas de presentación de las plantillas HCESfort.
- **Registro canónico:** `docs/report-review-notes.md` §41 contiene los textos aprobados, fundamento, clasificación de evidencia y límites. La fila M3.3-16 de §40.1 y su estado en §40.3 se reconciliaron con esta decisión.
- **Cambio realizado:** actualización documental de `docs/report-review-notes.md` en `desarrollo-v0.1`; commit `ece4b02c299f43c8911700cc4d3f23700c2d586d`.
- **No realizado:** no se modificaron `inst/report/*/terms.csv`, plantillas, código, cálculos, métodos, API, contratos, adaptadores ni informes renderizados. No se ejecutó R, Quarto ni tests; no se accedió a microdatos.
- **Validación:** se comprobó la existencia de la rama remota `desarrollo-v0.1` y se leyó el contenido de los documentos desde esa referencia. La búsqueda de commits no permitió identificar de forma fiable el HEAD actual de la rama; por tanto, no se declara un SHA de HEAD verificado. Estado local y sincronización local no comprobados.
- **Alcance de aceptación:** S1/S3 quedan resueltos editorialmente. La incorporación de las formulaciones a los recursos lingüísticos y la verificación posterior de las salidas son una tarea de implementación separada y requieren autorización específica.
- **Estado global:** M3.3 continúa ACTIVE; no se modifica ROADMAP porque no cambia la prioridad ni el estado global de la tarea.

### 15.1 Siguiente acción única

Continuar la revisión crítica de M3.3 desde la siguiente observación pendiente según `docs/report-review-notes.md` y la secuencia vigente, sin reabrir S1/S3 ni empezar su implementación de recursos lingüísticos en esta fase.

## 16. M3.3 checkpoint — M3.3-15 approved editorial wording and continuity handoff (2026-12-19)

- **Repository:** `maicel1978/hcesfort`.
- **Working branch:** `desarrollo-v0.1`.
- **Verified remote HEAD before this checkpoint update:** `5207eb37a71a350fa07d99ee938a600363c6b8ed`, created by the update to `docs/report-review-notes.md` in this session.
- **Review record:** `docs/report-review-notes.md` §42 contains the maintainer-approved bilingual wording for M3.3-15, its two configuration variants (`keep` / `exclude`), evidence and scope limits. §40.3 and §40.4 were reconciled so earlier instructions are not mistaken for current work.
- **Editorial decision:** M3.3-15 is closed editorially. The wording removes the internal `energy_action` identifier, describes whether out-of-range households were excluded or retained in the results report, and points to the decision in Table D10.
- **Not authorized/performed:** no changes to `inst/report/es/terms.csv`, `inst/report/en/terms.csv`, templates, code, calculations, methods, API, contracts, adapters or rendered reports. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed or transferred. Implementation and report verification require a separate, explicit authorization.
- **Other M3.3 findings:** S1/S3 are editorially resolved in §41; R3.2 identifier repetition is retained and no longer needs renumbering. The folate visual cause remains not determinable and must not be reopened without new safe aggregated evidence. M3.3-13 label choice and M3.3-14 bilingual header choice remain pending maintainer decision; M3.3-07 remains unanswered. Preserve their existing evidence and do not repeat source inspections.
- **Roadmap:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. `ROADMAP.md` and `DECISIONS.md` were not changed because no task priority/status or durable methodological decision changed.
- **Local state:** the user's local working-tree cleanliness and synchronization were not checked. Do not claim the local repository is synchronized or clean.
- **Branch safety:** no changes were made to `main`; no merge or publication was performed.

### Single next action

Continue M3.3 with a maintainer-facing editorial decision on M3.3-13 (the bilingual label for `composition_id`), using the already documented evidence in `docs/report-review-notes.md` §§30.3 and 38. Present a concise, justified bilingual label recommendation and ask for the decision; do not edit language resources before explicit implementation authorization. After M3.3-13, address the already documented M3.3-14 header choice without repeating its source trace.

### Handoff protocol for the next conversation

The next conversation must first recover `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff, `docs/report-review-charter.md` and `docs/report-review-notes.md`; verify the current remote HEAD and inspect intervening commits if it differs from this checkpoint. Verify local Git status before any local update. Treat this §16 as the latest continuity checkpoint and supersede older “single next action” entries above. Continue only the one action stated above. Do not assume this handoff grants implementation authority.


## 17. M3.3 checkpoint — M3.3-04 editorial resolution (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Verified remote HEAD before this documentation update:** `ab1aaf4d6626f61a213c015d7656b0cb89409969`. A branch-to-itself comparison resolved the branch ref to this exact SHA; comparison from checkpoint `5207eb37a71a350fa07d99ee938a600363c6b8ed` showed one intervening commit, which updated this handoff only.
- **Current documentation commit:** `320d0cb538ab29918c1c23650b4fff291f1b94e4`, updating `docs/report-review-notes.md` with §43. The handoff update was made as a separate sequential documentation commit. The subsequent M3.3-13/14 reconciliation is recorded in §44 of the review notes. The review-note status matrix was subsequently reconciled in commit `3e0dd693c9a8f0b0d56569327950500911113911`; this handoff is being updated sequentially.
- **M3.3-04 decision:** the maintainer accepted a bilingual explanatory note for D8. Keep the displayed confidence-interval limits at one decimal and explain that the Yes/No indicator is computed from unrounded 95% CI limits. Exact internal ENGIH limits remain not determinable from the HTML; no statistical error is demonstrated. Exact wording and evidence are in `docs/report-review-notes.md` §43.
- **Other editorial approvals:** M3.3-13 and M3.3-14 are now reconciled in `docs/report-review-notes.md` §44. M3.3-15 and M3.3-16 remain as recorded in §§41–42. All these decisions are editorial only and do not authorize editing package resources.
- **Scope:** only canonical documentation was updated. No package files were edited: no code, `terms.csv`, templates, adapters, calculations, methods, APIs, contracts or rendered reports. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed or transferred.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. No status, priority or durable methodological/design principle changed; `ROADMAP.md` and `DECISIONS.md` were not changed.
- **Local state:** local working-tree status and synchronization remain unverified. No claim of local cleanliness or synchronization is made.
- **Branch safety:** no change to `main`; no merge or publication.

### 17.1 Single next action

Continue M3.3 by reconciling the already documented D9 weighted-estimate/count distinction for M3.3-05 (§34) into a concise bilingual editorial proposal. Do not repeat the source trace or conflate the 8.7% weighted estimate with the unweighted count of 790 households. Do not edit package files.

## 18. M3.3 checkpoint — M3.3-05 D9 weighted estimate/count distinction (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Verified remote HEAD at session recovery:** `535b8b5ba77766191a3826dc25e83a54f07d175d`. The branch currently points to this commit before the documentation updates in this checkpoint.
- **Evidence reused:** `docs/report-review-notes.md` §34. No source trace was repeated.
- **Finding:** the 8.7% and its confidence interval are survey-design-weighted estimates; 790 is an unweighted household count; the displayed `n` comes from the median estimate and is not established as the direct denominator of the weighted proportion. The exact equality of valid populations for the median and proportion estimates is not asserted.
- **Documentation change:** added §45 to `docs/report-review-notes.md` with a concise bilingual editorial proposal that distinguishes these quantities and avoids claiming an unverified denominator relationship. The proposal is pending maintainer approval; M3.3-05 remains open.
- **Not performed:** no code, language resources, templates, adapters, calculations, methods, API, contracts, data or rendered reports were changed. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed or transferred.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. No task status or priority changed and no durable methodological decision was made; `ROADMAP.md` and `DECISIONS.md` were not changed.
- **Local state:** local working-tree status and synchronization remain unverified.
- **Branch safety:** `main` was not modified; no merge or publication was performed.

### 18.1 Single next action

Obtain the maintainer's editorial decision on the bilingual M3.3-05 proposal in `docs/report-review-notes.md` §45. Do not implement it in package resources or rerender reports without separate explicit implementation authorization.

## 19. M3.3 checkpoint — M3.3-05 editorial approval (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Verified remote HEAD before this checkpoint update:** `538fde3e6f2e66097040f0fe19a100277e3827c4`, containing the M3.3-05 approval in `docs/report-review-notes.md`.
- **Maintainer decision:** the bilingual note in §45 is approved. M3.3-05 is editorially resolved; the status matrix (§40.1/§40.3) and decision record (§46) were reconciled.
- **Meaning preserved:** 8.7% and its 95% CI are survey-design-weighted estimates; 790 is an unweighted count; the displayed `n` comes from the median estimate and is not asserted to be the direct denominator of the weighted proportion. Equality of valid populations is not asserted.
- **Implementation boundary:** approval is editorial only. Adding the wording to language resources/templates or rendered reports and verifying outputs requires separate explicit implementation authorization.
- **Not performed:** no package code, resources, templates, adapters, calculations, methods, API, contracts, data or rendered reports were changed. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed or transferred.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. No priority or global task status changed; `ROADMAP.md` and `DECISIONS.md` were not changed.
- **Local state:** local working-tree status and synchronization remain unverified.
- **Branch safety:** `main` was not modified; no merge or publication was performed.

### 19.1 Single next action

Continue M3.3 with the already documented M3.3-08 presentation issue in R1.4: prepare a bounded editorial recommendation for making estimates of 0.3–2.1% legible on the 0–100% axis, without changing estimates or confidence intervals. Reuse existing evidence; do not repeat source tracing or implement any graph/template change without separate authorization.


## 20. M3.3 checkpoint — R1.4 expanded percentage scale approved editorially (2026-12-19)

- **Repository/branch:** maicel1978/hcesfort, desarrollo-v0.1.
- **Verified remote HEAD before this handoff update:** 7c85b531eccb597c22943e895159eb7dd22a1b4b, containing the R1.4 editorial approval in docs/report-review-notes.md §47.
- **Maintainer decision:** approve a figure-specific expanded percentage scale when a fixed 0–100% axis compresses small estimates and makes them difficult to read. For R1.4, retain a linear axis starting at 0%; set the upper limit from the largest upper 95% CI endpoint plus a reasonable visual margin; preserve estimates and CIs unchanged; identify the expanded scale clearly. The bilingual explanatory note is conditional on actually implementing the scale.
- **Scope of “all of this type”:** the criterion may be reused for other figures only when the same compression pattern is demonstrated. The current review confirms R1.4 as the only exact match. R4.1 has clipped labels and illegible CIs but represents food-group contributions summing to approximately 100%; R2.2 has labels crowded near the upper boundary; D6 is a cumulative curve near 99–100%. These are different presentation problems and are not automatically assigned the R1.4 solution.
- **Identifier collision found:** §29 labels R1.4 as M3.3-08, while §40.1 uses M3.3-08 for a different maintainer comment about communicating small results/data limitations. The decision is therefore recorded against the exhibit name R1.4 without silently reusing or reallocating the ID. Reconcile the matrix identifiers before further status updates.
- **Not performed:** no graph/helper, template, language resource, rendered report, code, calculation, method, API, contract, adapter or data was changed. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed or transferred.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. No roadmap priority or durable methodological decision changed; ROADMAP.md and DECISIONS.md were not changed.
- **Local state:** local working-tree status and synchronization remain unverified.
- **Branch safety:** main was not modified; no merge or publication was performed.

### 20.1 Single next action

Reconcile the duplicate M3.3-08 identifier in docs/report-review-notes.md §§29 and 40.1, preserving the distinct R1.4 scale decision and the separate maintainer comment. Do not implement the graph change or proceed with other matrix status changes until the identifier collision is resolved.



## 21. M3.3 checkpoint — reconciliation of M3.3-08 / M3.3-18 (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Verified remote HEAD before this handoff update:** `e13bdcde72ad40e7cb53c303205e380cf4a05a96` (`docs: reconcile M3.3 review identifiers`). A branch-to-itself comparison confirmed this exact branch HEAD.
- **Authority recovered:** `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff, `docs/report-review-charter.md` and `docs/report-review-notes.md` were read from `desarrollo-v0.1`. M3.3 remains the only ACTIVE roadmap task; M2.2 remains PAUSED under D-012. No roadmap status or approved durable principle changed.
- **Identifier reconciliation:** retain **M3.3-08** for the R1.4 graphical presentation issue in §29. Assign **M3.3-18** to the distinct general maintainer comment on communicating small results and data-availability limitations, previously duplicated as M3.3-08 in §40.1. Add M3.3-18 as a separate row in the §29 matrix, update §40.1 and §40.3, and clarify §47.3. The two matters are not merged: R1.4's approved expanded scale does not establish that its small estimates were caused by data scarcity or poor data quality.
- **Documentation commit:** `e13bdcde72ad40e7cb53c303205e380cf4a05a96` — `docs: reconcile M3.3 review identifiers`; only `docs/report-review-notes.md` was changed in this commit.
- **Verification:** the updated review-notes file was fetched from the branch; §29 contains separate rows M3.3-08 and M3.3-18; §40.1 uses M3.3-18 for the general comment; §40.3 classifies M3.3-18 as requiring editorial precision; §47.3 records the reconciliation. No remaining duplicate identifier assignment was found in these sections.
- **Not performed:** no code, calculations, methods, API, contracts, adapters, templates, language resources, data or rendered reports were changed. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed or transferred.
- **Roadmap/decisions:** `ROADMAP.md` and `DECISIONS.md` were not changed because task status, priority and durable methodological principles did not change.
- **Local state:** the maintainer's local branch, working-tree changes and synchronization remain **not verified**. Do not assume the local clone is clean or synchronized.
- **Branch safety:** `main` was not modified; no merge, force push or publication was performed.

### 21.1 Single next action

Before continuing in a new conversation, synchronize the maintainer's local clone safely with `origin/desarrollo-v0.1` at the latest checkpoint. First inspect `git status --short --branch`; fetch the remote; if the working tree is clean and the local branch is `desarrollo-v0.1`, update only by fast-forward (`git pull --ff-only origin desarrollo-v0.1`). If there are local modifications, commits ahead of origin, or a different branch, stop and inspect rather than overwrite or reset. Confirm local HEAD equals `origin/desarrollo-v0.1`. After synchronization, resume M3.3 with the next unresolved review item, starting from M3.3-07 (R1.3), reusing the existing evidence and not repeating completed source tracing.

### 21.2 Continuation update — M3.3-07 editorial resolution (2026-12-19)

This addendum supersedes the M3.3-07 next-action reference in §21.1.

- **Verified local state before documentation updates:** the maintainer confirmed a clean local working tree on `desarrollo-v0.1`, with local HEAD and `origin/desarrollo-v0.1` both at `05d94c3cbbdf3ca4e260c9a9aff98b05abaf450c`; `git pull --ff-only` reported `Already up to date`.
- **Evidence reused:** `docs/report-review-notes.md` §35 (R1.3 construction, estimand, acquired-without-grams mechanism, rounding, and bilingual EMA/AFE terminology), §40.1/§40.3 (maintainer response matrix), and the consolidated findings in §29. No source inspection was repeated and no ENGIH data pipeline was run.
- **Maintainer decision:** M3.3-07 is approved editorially. Expand the first visible use in each report as «equivalente de mujer adulta (EMA)» / “adult female equivalent (AFE)”. Preserve all estimates, confidence intervals, counts and estimation methods. Do not attribute a cause to the 0 g medians for sweet biscuits and pastries.
- **Evidence classification:** the survey-design median among households classified as acquirers, the rounding to whole grams, and the documented possibility that acquired households contribute zero when grams are not convertible are Confirmed as features of the traced route. The cause of the specific 0 g medians, and the relative contribution of rounding versus calculated zeros, remain **Not determinable**. The editorial expansion is approved; its implementation remains unauthorized.
- **Documentation commit:** `6319c4fcc312afb12e338042bc62b23587f7e956` — `docs: resolve M3.3-07 editorial review`; updated `docs/report-review-notes.md` only. The update reconciles the §29 matrix, §35.4–§35.6, §40.1/§40.3 and adds the decision record in §48. It also corrects the erroneous §35.6 reference to §36.1, which belongs to R3.2 rather than R1.3.
- **Matrix reconciliation:** the previous checkpoint stated that M3.3-18 had been added to §29, but the branch version recovered at this checkpoint did not contain that row. §29 now includes M3.3-18 separately from M3.3-08 (R1.4); the two findings remain distinct.
- **Not performed:** no package code, calculations, methods, API, contracts, adapters, language resources, templates, data or rendered reports were changed. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed, requested or transferred. No external scientific validation is claimed.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. `ROADMAP.md` and `DECISIONS.md` were not changed because no task priority/status or durable methodological principle changed.
- **Local state after documentation commits:** the local clone is now behind the remote documentation commits and must be fast-forwarded by the maintainer before further local work. Do not assume it is currently synchronized.
- **Branch safety:** only `desarrollo-v0.1` was updated; `main` was not modified. No merge or publication occurred.

### 21.3 Single next action

After safely synchronizing the local clone, continue M3.3 with a bounded editorial proposal for M3.3-18 (communicating small results and data-availability limitations), reusing the existing evidence in §§29 and 40.1. Keep it separate from R1.4's figure-specific scale decision and from R1.3's unresolved cause of the 0 g medians. Do not edit package resources or reports without separate explicit authorization.

### 21.4 Local synchronization required

After the remote documentation update, inspect and fast-forward the local clone safely:

```bash
git status --short --branch
git fetch origin
git rev-parse HEAD
git rev-parse origin/desarrollo-v0.1
```

If the working tree is clean and the branch is `desarrollo-v0.1`, run `git pull --ff-only origin desarrollo-v0.1`, then confirm `git status --short --branch` and that both commit IDs match. If there are local changes, commits ahead of origin, or another branch is checked out, stop and inspect rather than reset or overwrite.


## 21.5 Continuation update — M3.3-18 editorial resolution (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Verified remote HEAD before this handoff update:** `cb4cd9ead828fa017935a5be42aecc6a2e39b3c4`, containing the M3.3-18 editorial approval in `docs/report-review-notes.md` §49.
- **Evidence reused:** the M3.3-18 entries in §§29, 30.3 and 40.1. No new source tracing or result-specific diagnosis was performed.
- **Maintainer decision:** M3.3-18 is approved editorially. The bilingual wording in §49.1 distinguishes a small estimate from poor data quality or limited data availability. It states conditionally that limited information for a particular result or a reduced effective analytical population may affect precision or stability, and requires result-specific evidence, relevant counts and confidence intervals. It prohibits assigning a specific cause without supporting evidence.
- **Interpretive boundary:** estimate magnitude, effective analytical population, variable availability, precision and data quality are distinct concepts. The wording must not be applied indiscriminately to all small estimates or treated as evidence that a specific reviewed result was affected.
- **Documentation commit:** `cb4cd9ead828fa017935a5be42aecc6a2e39b3c4` — `docs: approve M3.3-18 editorial wording`; updated `docs/report-review-notes.md` only. The §29 matrix, bilingual observation row in §30.3, maintainer response in §40.1, status in §40.3 and decision record in §49 were reconciled.
- **Not authorized/performed:** no package code, calculations, methods, API, contracts, adapters, language resources, templates, data or rendered reports were changed. No R, Quarto, tests or ENGIH pipeline were run; no microdata were accessed, requested or transferred. Implementation and output verification require separate explicit authorization.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. `ROADMAP.md` and `DECISIONS.md` were not changed because no priority, task status or durable methodological principle changed.
- **Local state:** the local clone's working-tree status and synchronization after this remote documentation commit remain unverified. Do not assume it is clean or synchronized.
- **Branch safety:** only `desarrollo-v0.1` was updated; `main` was not modified. No merge or publication was performed.

### 21.6 Single next action

Recover the current M3.3 matrix and handoff after safely synchronizing the local clone. Then select the next unresolved M3.3 finding strictly from the current matrix, reusing existing evidence and avoiding repeated inspections. Do not start implementation of any approved editorial wording in package resources, templates or rendered reports without separate explicit authorization.

### 21.7 Local synchronization required

First inspect and fetch:

```bash
git status --short --branch
git fetch origin
git rev-parse HEAD
git rev-parse origin/desarrollo-v0.1
```

If the working tree is clean and the checked-out branch is `desarrollo-v0.1`, update only by fast-forward:

```bash
git pull --ff-only origin desarrollo-v0.1
git status --short --branch
git rev-parse HEAD
git rev-parse origin/desarrollo-v0.1
```

Expected remote HEAD: `cb4cd9ead828fa017935a5be42aecc6a2e39b3c4`. If local changes, commits ahead of origin or a different branch are present, stop and inspect; do not reset or overwrite.


## 21.8 M3.3 checkpoint — D4 source tracing completed; editorial wording pending (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Local state at session start:** the maintainer supplied `git status --short --branch`, `git rev-parse HEAD` and `git rev-parse origin/desarrollo-v0.1`. The working tree was clean on `desarrollo-v0.1`; local HEAD and `origin/desarrollo-v0.1` both equalled `815655a2e8fe5c1e8615a24a72354546c3c6d3e2`.
- **Remote verification:** a comparison of that SHA with `desarrollo-v0.1` returned `identical` before this work. The report-review evidence update was committed as `8e84a7c3c9241824992fe7d1e8a1ea1c3ad943cf` (`docs: trace M3.3-01 readiness linkage ladder`); it changed `docs/report-review-notes.md` only.
- **Authority recovered:** `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff, `docs/report-review-charter.md` and `docs/report-review-notes.md` were read from `desarrollo-v0.1`. M3.3 remains the only ACTIVE roadmap task; M2.2 remains PAUSED under D-012.
- **Adapter access:** the private companion repository `maicel1978/hcesfort.engih2018` was available through the authorized GitHub connection. Its `main` branch was inspected read-only at `ff797b01ea3b91345afee4d718c45b67001ee4a8`. No adapter file was changed. The earlier access limitation in `docs/report-review-notes.md` §32.2 was true at its original checkpoint and is superseded for this session by the source inspection recorded in §50.
- **M3.3-01 / D4:** source tracing of the core constructor and adapter inclusion rules is complete; see `docs/report-review-notes.md` §50. Confirmed:
  - `Records (%)` is an unweighted share over the included records at the first ladder step.
  - `Grams (%)` is a household-weighted share of acquired grams per day over included records with convertible grams; its denominator differs from the record denominator.
  - `Matched` and `Linked/validated` are different nested conditions. The former allows non-validated matches or missing edible portions; the latter requires a validated match and available edible portion. Equal counts in the reviewed HTML do not make the conditions equivalent.
  - The note's `2,271` is generated from `sum(!acquisitions$include)` before `make_grams()` applies outlier exclusions to a separate `grams` object. Under ENGIH `corrected` (`sections = "both_exhaustion"`), it counts Section 3A stored purchases excluded by the exhaustion rule. It is not the total of all exclusions that affect the ladder.
- **Evidence qualification:** the code paths and definitions are **Confirmed** by static inspection. The HTML counts, including 2,271, are **Documented, not verified**; no R/Quarto/pipeline execution was performed. The outlier-exclusion count for this rendered run is **Not determinable** from the inspected sources alone. No calculation error or need for a method/core/adapter change was established.
- **Editorial state:** a bilingual clarification is proposed in §50.5. It is **not yet finally approved** by the maintainer. M3.3-01 is complete for source tracing, while its editorial clarification remains pending. No implementation is authorized.
- **Not performed:** no microdata, household-level files or audit outputs containing individual data were accessed, requested or transferred. No R, tests, Quarto or ENGIH pipeline were run. No code, methods, calculations, APIs, contracts, adapter files, templates, language resources or rendered reports were changed.
- **Files changed in the core repository:** `docs/report-review-notes.md` (the M3.3-01 matrix and maintainer-response entries, plus §50). `ROADMAP.md` and `DECISIONS.md` were not changed because the active task and durable principles did not change.
- **Branch safety:** only `desarrollo-v0.1` of the core repository was updated. The core `main` branch was not modified; the private adapter repository was read only. No merge or publication occurred.
- **Local state after remote documentation updates:** the local clone is now behind the remote documentation commit(s). Before further local work, inspect `git status --short --branch`; if clean on `desarrollo-v0.1`, fetch and fast-forward only with `git pull --ff-only origin desarrollo-v0.1`, then confirm local HEAD equals `origin/desarrollo-v0.1`.

### 21.8.1 Single next action

The maintainer reviews and approves or revises the bilingual editorial proposal in `docs/report-review-notes.md` §50.5. Until that decision, do not implement the wording. Once D4's editorial wording is resolved, continue M3.3 with the next unresolved matrix item, M3.3-02 (D5/D6), reusing the newly available read-only adapter source access and without requesting or accessing microdata.


## 22. M3.3 checkpoint — D4 editorial approval and D5/D6 source trace (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Remote baseline at this continuation:** the maintainer local clone was confirmed clean and synchronized at `815655a2e8fe5c1e8615a24a72354546c3c6d3e2`. The remote branch had two intervening documentation commits (`8e84a7c3c9241824992fe7d1e8a1ea1c3ad943cf` and `9f8013ac594d43239cf717da7f03537e2bc146ed`); comparison from the local SHA showed two commits ahead, zero behind, and changes limited to `docs/report-review-notes.md` and `docs/handoff.md`. The current branch was subsequently advanced by the review-notes commit recorded below.
- **Maintainer decision:** the bilingual proposal in `docs/report-review-notes.md` §50.5 is **approved editorially**. This approves the wording only; it does not authorize changes to language resources, templates, rendered reports or code.
- **M3.3-01 / D4:** source trace remains as recorded in §50. The editorial approval is now recorded in §50.5 and the §29 matrix. D4 is closed for source tracing and editorial decision; implementation and output verification remain separately unauthorized.
- **M3.3-02 / D5-D6:** static source tracing is recorded in `docs/report-review-notes.md` §51. Confirmed in core: the queue contains foods with at least one included, non-validated record; `units_no_grams` is the sorted list of distinct unit codes from records without convertible grams; `share_grams` is the household-weighted daily grams of non-linked records with grams divided by all included convertible grams; default ranking is descending unlinked grams, then non-linked record count, then food code; the final column is cumulative, starting from already linked grams. D6 plots that cumulative share against foods resolved and shows the configured stopping threshold. The ENGIH adapter excludes outlier-flagged records from this queue by setting `include = FALSE` before the core constructs `content`.
- **Evidence qualification:** code semantics and formulas are **Confirmed** by static inspection of core `R/unmatched.R`, `R/unmatched-helpers.R`, `R/record-measures.R`, `inst/report/_readiness.R`, `inst/report/_figures.R`, and adapter `inst/report/_inputs.R` / `R/report.R` at `ff797b01ea3b91345afee4d718c45b67001ee4a8`. The 731 rows and displayed percentages remain **Documented, not verified by reproduction**; no R, Quarto or pipeline run was performed. No calculation error was demonstrated.
- **Remaining editorial work:** the D5/D6 recommendation in §51.4 is not yet approved. Carry it to M3.5 for item-by-item decision; do not change table labels, resources, templates or reports now.
- **Files changed:** `docs/report-review-notes.md` only in commit `6cd6b2bfb019187a83cc6f4f37c67f6fe75dc736` (`docs: approve D4 wording and trace D5 D6 queue`). This handoff update is a separate documentation-only commit. No code, calculations, methods, APIs, contracts, adapter files, resources, templates, reports or data were changed. No R/tests/Quarto run; no microdata accessed or transferred.
- **Roadmap/decisions:** M3.3 remains the only ACTIVE task; M2.2 remains PAUSED under D-012. `ROADMAP.md` and `DECISIONS.md` were not changed because task priority/status and durable methodological principles did not change. The scoped editorial approval belongs in the review record, not as a new general design decision.
- **Access clarification:** the source-access limitation in §21.8.1 is historical. Read-only access to the private ENGIH adapter was available in this continuation and was used for bounded D4/D5-D6 source tracing. No adapter changes were made.
- **Local state:** after the new remote documentation commits, the local clone is behind `origin/desarrollo-v0.1`. Fast-forward it only after confirming the working tree remains clean; do not reset or overwrite local changes.
- **Branch safety:** only `desarrollo-v0.1` of `hcesfort` was updated; `main` was not modified. The companion adapter `main` branch was read only. No merge or publication occurred.

### 22.1 Single next action

Synchronize the local clone safely with the current remote `desarrollo-v0.1` checkpoint, then continue M3.3 with M3.3-03 (D7/D10): trace the zero linkage threshold and the status/decision disclosures in D10, without repeating the D7/D8 or D9 arithmetic/source checks already recorded.

## 23. M3.3 checkpoint — D7 threshold and D10 decision disclosures traced (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Verified local state before documentation updates:** the maintainer supplied Git output showing a clean working tree on `desarrollo-v0.1`; local HEAD and `origin/desarrollo-v0.1` both equalled `dc0abec2402ca6fd5c590d957396c7b807eec0c5`. Two successive fast-forward pulls brought the clone from `815655a` through `9f8013a` to `dc0abec`; the final fetch showed no commits pending. No local-only changes were reported.
- **Authority recovered:** `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, this handoff, `docs/report-review-charter.md` and `docs/report-review-notes.md` were read from `desarrollo-v0.1`. M3.3 remains the only ACTIVE roadmap task; M2.2 remains PAUSED under D-012. No roadmap status or durable decision changed.
- **Evidence reused/inspected:** D7/D10 review is recorded in `docs/report-review-notes.md` §52. For D7, the core rule in `R/readiness-checks.R` compares the observed linked share with the configured minimum; the ENGIH adapter sets `min_linked_share = 0`. The reviewed HTML documents approximately 1.4% of included grams as unlinked, but this was not reproduced. For D10, the inspected adapter resources contain 14 rows and three columns (`decision`, `choice`, `evidence`), with no explicit status field; the evidence column contains heterogeneous forms of traceability.
- **M3.3-03 / D7:** configuration and rule semantics are **Confirmed** by static inspection. The HTML percentage is **Documented, not verified by reproduction**. “Rule met” means only that the observed value satisfies the configured zero minimum; it is not a quality threshold, a completeness guarantee or external validation. No evidence supports inventing a positive threshold.
- **M3.3-12 / D10:** table structure and the mixture of applied choices, provisional assumptions and pending sources are **Confirmed** by static inspection. The issue is one of presentation/traceability, not a demonstrated computational defect.
- **Editorial proposals pending maintainer decision:** §52.2 proposes a bilingual note explaining the zero threshold and the observed unlinked share. §52.3 proposes a more accurate D10 title and introductory note clarifying that applied choices are not thereby externally validated and that “Evidence” is not a uniform validation scale. These proposals do not add a status column or alter table contents. They are not approved and are not authorized for implementation.
- **Matrix reconciliation:** §29 now separates M3.3-03 (D7 threshold semantics) from M3.3-12 (D10 decision-status disclosure), avoiding duplicate treatment of D10 under the D7 item.
- **Documentation commits:** `24a1aba41400a736d2cca8915fd9a1ba502b0976` — `docs: trace D7 threshold and D10 decision disclosures` — updated `docs/report-review-notes.md`; this handoff update is committed separately. Only these two canonical documentation files are in scope.
- **Not performed:** no R, tests, Quarto render or ENGIH pipeline; no microdata or household-level data access; no code, calculations, methods, API, contracts, adapter, language resources, templates or rendered reports changed. No external scientific validation or numerical reproduction is claimed.
- **Roadmap/decisions:** `ROADMAP.md` and `DECISIONS.md` were not changed. M3.3 remains ACTIVE; M2.2 remains PAUSED under D-012.
- **Local state after documentation commits:** the local clone was verified synchronized at `dc0abec` before the remote documentation commits and is now behind those new commits. The maintainer must fast-forward it safely before local work; do not reset or overwrite.
- **Branch safety:** only `desarrollo-v0.1` was updated; `main` was not modified. No merge or publication occurred.

### 23.1 Single next action

The maintainer has approved the bilingual editorial proposals in `docs/report-review-notes.md` §52.2 (D7) and §52.3 (D10), as recorded in §53. This is approval of wording only; do not implement changes in adapter CSVs, language resources, templates or rendered reports until implementation is separately authorized. The next active review item is M3.3-04 / D8: inspect unrounded confidence-interval limits behind “yes” marks whose displayed endpoint rounds to 0.0, and assess whether the ambiguity is presentation-only. Do not modify estimators, methods, calculations, resources or figures.


## 24. Editorial approval recorded — D7/D10 (2026-12-19)

- The maintainer explicitly approved the bilingual editorial wording in `docs/report-review-notes.md` §52.2 (D7) and §52.3 (D10), without requested revisions.
- The approval is limited to the wording. It does **not** authorize implementation in adapter CSVs, language resources, Quarto templates or rendered reports. A separate implementation authorization is required.
- `docs/report-review-notes.md` §53 records the approval and the next review item.
- **Next single task:** M3.3-04 / D8 — trace the unrounded confidence-interval limits for “yes” marks whose displayed endpoint is 0.0; determine whether the issue is due to presentation rounding. Keep the review read-only and do not alter estimators, methods, calculations, resources or figures.
- No code, adapter, report, template or resource was changed by recording this approval. `ROADMAP.md` and `DECISIONS.md` remain unchanged; M3.3 remains ACTIVE and M2.2 remains PAUSED under D-012.

## 25. Checkpoint de relevo — reconciliación de M3.3 y selección de siguiente tarea (2026-12-19)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`. No se modificó `main`.
- **Sincronización local comunicada por el mantenedor:** working tree limpio en `desarrollo-v0.1`; después de dos fast-forward pulls, `HEAD` local y `origin/desarrollo-v0.1` coincidían en `74c7b70634a02696c93186cc96b044e4da6c60c4`. Esta verificación corresponde al inicio de esta continuación, antes de los commits documentales descritos aquí.
- **Autoridad recuperada:** `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, este handoff, `docs/report-review-charter.md` y `docs/report-review-notes.md`. M3.3 sigue como única tarea ACTIVE; M2.2 sigue PAUSED bajo D-012.
- **Discrepancia crítica detectada:** los handoffs §§23–24 y §53.1 de las notas aún proponían D8 como siguiente tarea, aunque §43 ya documentaba su resolución editorial aprobada. No se debe repetir D8.
- **Reconciliación realizada:** `docs/report-review-notes.md` §54 actualiza el estado operativo de la matriz §29, conserva los registros históricos y separa dos asuntos antes mezclados bajo M3.3-09: (a) identificador R3.2 común para instancias por nutriente, y (b) IC 95 % de folato no visibles en la figura. El segundo recibe el identificador M3.3-19 y mantiene los límites de seguridad de §§36–37.
- **Decisiones ya aprobadas que no deben volver a deliberarse:** D7 y D10 (§53); D8 (§43); R1.3 (§48); escala específica de R1.4 (§47); etiqueta neutral del quintil según D-011; además de las decisiones bilingües recogidas en §§41–49. Las aprobaciones editoriales no autorizan implementación en recursos, plantillas, adaptador o informes.
- **M3.3-19 / folato:** la causa visual sigue No determinable. No ejecutar `results.qmd`, `_inputs.R` ni `_chain.R`, no re-renderizar ni reprocesar la encuesta y no solicitar microdatos. Solo reconsiderar si existe una salida agregada ya disponible, segura y suficiente con las filas de folato y metadatos de la capa.
- **Única próxima tarea:** M3.3-09 — revisar la claridad de las instancias R3.2 por nutriente en los artefactos ya existentes (títulos, notas y referencias), conservando el identificador común y sin reabrir el hallazgo M3.3-19. Si los artefactos necesarios no están accesibles, pedir únicamente el fragmento pertinente; no inferir ni volver a renderizar.
- **Alcance de esta sesión:** solo se reconciliaron documentos canónicos. No se ejecutaron R, Quarto, tests ni pipeline; no se accedió a microdatos; no se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos, plantillas ni informes renderizados.
- **Commits documentales:** `b52fcb529819e2e5d93372bb7790c7f26bd04c00` y `6aea1a7d850a875819507061b1ce0a54fe6b52a4` actualizaron únicamente `docs/report-review-notes.md`; el commit de este handoff se registra tras su creación.
- **Estado local tras los commits remotos:** el clon local queda detrás de `origin/desarrollo-v0.1`; antes de cualquier trabajo local, confirmar rama y working tree limpio, y avanzar solo mediante `git pull --ff-only origin desarrollo-v0.1`. No usar reset ni sobrescribir cambios.

### 25.1 Única acción de continuidad

Sincronizar el clon local con el HEAD remoto que se informe tras este checkpoint y abrir una nueva sección para M3.3-09, con la revisión limitada a la claridad de las instancias R3.2 en artefactos existentes. No comenzar implementación ni reabrir D8, D7 o D10.


## 26. Checkpoint de relevo — cierre analítico de M3.3-09 (2026-12-19)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto verificado al iniciar esta continuación:** `437bc1530c85895dc449318edd1e0a04bc332405` (`docs: checkpoint M3.3 review reconciliation`). El handoff anterior tenía una referencia histórica obsoleta; se comparó el baseline `82c4cdb` con el HEAD actual y se inspeccionaron los cambios documentales intermedios (109 commits, seis archivos documentales afectados). La rama está 109 commits por delante de ese baseline y no está detrás.
- **Estado local:** no verificado en esta sesión. Antes de trabajo local, ejecutar `git status --short --branch`; solo si el árbol está limpio, sincronizar con `git pull --ff-only origin desarrollo-v0.1`. No usar reset ni sobrescribir cambios locales.
- **Autoridad recuperada:** `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, este handoff, `docs/report-review-charter.md` y `docs/report-review-notes.md`. M3.3 sigue siendo la única tarea ACTIVE; M2.2 sigue PAUSED bajo D-012. No se requiere cambio de estado en ROADMAP ni nueva decisión general en DECISIONS.
- **M3.3-09 — R3.2:** revisión analítica completada y registrada en `docs/report-review-notes.md` §55. La matriz §29 y la reconciliación §54 se actualizaron para retirar M3.3-09 de pendientes.
- **Hallazgo confirmado:** R3.2 se genera por instancia de nutriente con identificador común. Las figuras identifican el nutriente en sus títulos/leyendas y las tablas del apéndice en la columna «Nutriente» / “Nutrient”. No se identificó ambigüedad adicional en notas o referencias.
- **Decisión editorial del mantenedor:** para el título genérico de las tablas del apéndice, usar «Efecto de cada escenario en la ingesta aparente inadecuada de los nutrientes seleccionados, % y puntos porcentuales (IC 95 %)» / “Effect of each scenario on inadequate apparent intake of selected nutrients, % and percentage points (95% CI)”. «Micronutrientes» sería demasiado restrictivo para el contrato genérico; «vehículos» describe el medio de intervención, no el resultado de R3.2. Las figuras conservan títulos específicos por nutriente.
- **Pendiente de M3.5:** si se implementan cambios editoriales, separar el título específico de figura del título genérico de tabla de apéndice en la lógica compartida, de forma bilingüe y compatible con adaptadores. No hay autorización de implementación en esta etapa.
- **Separación obligatoria:** M3.3-19 (IC 95 % de folato no visibles en figura R3.2) es un hallazgo independiente. Su causa sigue No determinable; no ejecutar `results.qmd`, `_inputs.R` ni `_chain.R`, no re-renderizar/reprocesar y no solicitar microdatos.
- **Registro documental:** commit `35d796f48c2d512e8eeb636cbddace772c67993d` actualizó únicamente `docs/report-review-notes.md` con §55 y la reconciliación de la matriz. Este handoff se actualiza en un commit documental separado. No se modificaron `ROADMAP.md` ni `DECISIONS.md`, porque M3.3 continúa ACTIVE y no surgió una decisión de diseño general.
- **No realizado:** no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; no se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos lingüísticos, plantillas ni informes renderizados. No se afirma aceptación de informes ni validación científica externa.
- **Límites de M3.3 que siguen abiertos:** revisión de R4.1 (M3.3-10), RT2 (M3.3-11), revisión restante de resultados, y revisión estructural/editorial de los ejemplos sintéticos ingleses conforme a D-014. La revisión de resultados en español no debe confundirse con paridad numérica entre conjuntos de datos distintos.
- **Rama de seguridad:** solo se actualizó `desarrollo-v0.1`; `main` no se modificó. No hubo merge ni publicación.

### 26.1 Única próxima acción

Continuar M3.3 con **M3.3-10 — R4.1**, revisando el problema ya señalado de etiquetas cercanas a 0 % recortadas y de intervalos de confianza poco legibles frente a la tabla. Reutilizar el hallazgo de la matriz §29; abrir únicamente el fragmento o constructor específico que haga falta para determinar la causa y la posible aclaración/alternativa editorial. No repetir R3.2, no reabrir M3.3-19 y no implementar cambios sin pasar por M3.5 y autorización específica.


## 27. M3.3 progress — R4.1 (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §56; the M3.3-10 row in the §29 matrix and its continuity checklist were reconciled.
- **Confirmed in source:** `food_group_figure()` uses the shared `fig_interval(..., percent = TRUE)`; `fig_interval()` centers labels on their points, applies no horizontal label offset and fixes the percent axis at 0–100 %. It draws confidence intervals with `geom_linerange()`. The table retains the interval values.
- **Mechanistic explanation:** a label attached to a point near zero can extend beyond the left panel boundary. The source structure supports this explanation, but the visual issue was not reproduced with a new render.
- **Maintainer's editorial decision:** retain the 0–100 % scale; do not modify the shared `fig_interval()` helper now; use the table as the complete reference for confidence intervals and make that relationship explicit. Any future label adjustment must be specific and selective for R4.1.
- **Not established:** an error in contributions, sums or confidence intervals. The review does not validate the numerical results independently.
- **Boundaries respected:** no code, calculations, methods, API, contracts, adapter, resources, templates or rendered reports changed. No R, tests or Quarto render was run; no microdata was accessed or transferred.
- **Branch:** the task-start baseline was `cbb9719232646aae9e3493c8defe30fdb50a5125`; the notes update was committed on `desarrollo-v0.1` and verified before this handoff update. `main` was not modified.
- **M3.3-10 status:** analytically resolved for the structural cause and editorial constraints; implementation, if any, remains for M3.5 and is not authorized now.
- **Single next action:** continue M3.3 with **M3.3-11 — RT2**, reviewing the heterogeneous units represented under the current «Valor (%)» heading. Reuse the evidence in §27 and the §29 matrix; preserve all values and references, and do not edit resources or templates during the review.

No change to `ROADMAP.md` or `DECISIONS.md` is required: M3.3 remains the single ACTIVE task, M2.2 remains PAUSED under D-012, and no general design principle was introduced.


## 28. M3.3 progress — RT2 editorial decision (2026-12-19)

- **Review record:** `docs/report-review-notes.md` §57; the M3.3-11 row in the §29 matrix was updated to reflect the approved editorial resolution.
- **Confirmed:** RT2 currently uses «Valor (%)» / “Value (%)” for seven heterogeneous values: 0.95 (confidence level), 30 and 30 (sample-size counts), 0.05 and 0.30 (absolute widths on the proportion scale), 1.30 (relative-width ratio), and 8 (degrees of freedom). The source resource, manual and standard-table constructor support this classification.
- **Maintainer's approved editorial decision:** use «Valor» / “Value”; clarify the nature/unit in each criterion description; add a concise bilingual explanatory note. Preserve all seven values, criteria, sources and references. Do not add a column or change the presentation contract.
- **Implementation boundary:** this is approval of the editorial solution, not authorization to edit the bilingual terms resources, templates, constructor or rendered reports. Such implementation and its verification require separate authorization. The NCHS reference remains.
- **Changes in this checkpoint:** documentation only — `docs/report-review-notes.md` updated first, then this handoff. No code, data, methods, API, contracts, adapter, resources, templates or reports were changed. No R, tests or Quarto render was run; no microdata was accessed or transferred.
- **Branch:** `desarrollo-v0.1`; `main` remains untouched.
- **M3.3-11 status:** editorially resolved; implementation pending separate authorization.
- **Readiness review completed:** `docs/report-review-notes.md` §58 records the structural/editorial review of the existing English synthetic-example `readiness` HTML and structural comparison with the Spanish readiness HTML. The eight numbered sections, appendix and D1–D10 exhibit sequence are parallel. Findings/pendings: clarify optional AFE variables in D2; trace and explain the 500–6,000 kcal range and `energy_action = exclude`; make synthetic-example provenance prominent; confirm “Area”/«Zona» terminology; visual review of D6/D9 remains pending. No numerical comparison with ENGIH, no calculation validation and no re-render were performed.
- **Single next action:** begin the structural/editorial review of the existing English synthetic-example `results` HTML, following the charter. Review terminology, methodological interpretation, caveats, tables, figures, usability and bilingual parity; do not compare its numerical outputs with ENGIH. Do not reopen RT2 or implement readiness findings without separate decisions/authorization.

No change to `ROADMAP.md` or `DECISIONS.md` is required: M3.3 remains the single ACTIVE task, M2.2 remains PAUSED under D-012, and this is an exhibit-specific editorial decision rather than a new general design principle.


## 29. M3.3 checkpoint — revisión textual del informe inglés de resultados y relevo de sección (2026-12-19)

- **Repositorio/rama:** maicel1978/hcesfort, desarrollo-v0.1.
- **HEAD remoto antes de este handoff:** bda559354681380453f43655cec320e214edeca1, commit “docs: review English synthetic results report”. La rama estaba en el commit previo 91b8a2520aab613bb0a87a9e7c5372ed793cb7eb al iniciar esta continuación; la comparación desde 82c4cdba305908571716c7697dd8e4f68932388b mostró 118 commits ahead, 0 behind, limitados a seis documentos operativos/de revisión. El último commit anterior al trabajo de hoy había actualizado únicamente este handoff.
- **Autoridad recuperada:** START-HERE.md, AGENTS.md, ROADMAP.md, DECISIONS.md, este handoff, docs/report-review-charter.md y docs/report-review-notes.md. M3.3 sigue como única tarea ACTIVE; M2.2 permanece PAUSED bajo D-012. D-014 gobierna la paridad estructural, de recursos y semántica; no exige comparar cifras entre ENGIH y el ejemplo sintético.
- **Readiness inglés:** revisión textual/estructural registrada en docs/report-review-notes.md §58. No repetirla. Quedan sus pendientes: claridad de variables opcionales AFE en D2; trazabilidad/explicación del rango energético y exclusión en D9/D10; identificación prominente del carácter sintético; equivalencia terminológica Area/«Zona»; revisión visual D6/D9.
- **Results inglés:** artefacto existente results(3).html, Library file ID file_000000001a0481fd89288a64c3e06737, lang=en, título “Fortification of staple foods: results”. La revisión textual/estructural está registrada en docs/report-review-notes.md §59. Se identificaron cuatro secciones principales, nota técnica y apéndice; 21 leyendas de figuras y 25 de tablas. Se confirmó la cautela de ingesta aparente/no usual, la explicación de la exclusión energética (33 de 1.928; total mostrado 1.895), las descripciones de R3.2/R3.3/R3.4 y las notas S1–S4.
- **Hallazgo transversal de procedencia:** el HTML results incluye marcas “Invented for the example” en tablas auxiliares, pero no identifica de forma prominente el carácter sintético en el título/encabezado inicial. Complementa el hallazgo de readiness §58; no implica que la procedencia esté ausente en todos los materiales.
- **No reabrir:** “Value (%)” en RT2 corresponde al hallazgo §57 ya aprobado editorialmente y pendiente de implementación autorizada; “At compliance 1 (%)” corresponde a M3.3-14. No repetir sus trazas ni tratar su persistencia en el HTML como hallazgos nuevos. “Expenditure quintile” del ejemplo sintético no es una infracción de D-011.
- **Límites de evidencia:** los textos, leyendas y estructura de tablas fueron inspeccionados; las imágenes incrustadas no fueron evaluadas visualmente. Los valores, estimaciones, IC, denominadores y comportamiento numérico del ejemplo son Documentados, no verificados. No se compararon cifras con ENGIH ni entre readiness y results; no se ejecutaron R, tests, Quarto ni el pipeline ENGIH; no se accedió ni transfirió microdatos.
- **Cambios de este checkpoint:** únicamente docs/report-review-notes.md §59 y este handoff. No se modificaron ROADMAP.md ni DECISIONS.md porque M3.3 sigue ACTIVE y no surgió una nueva decisión de diseño general. No se modificaron código, datos, métodos, API, contratos, adaptador, recursos, plantillas ni informes renderizados. main no se modificó; no hubo merge ni publicación.
- **Estado local:** no verificado en esta sesión. No afirmar que el clon local esté limpio o sincronizado. Antes de cualquier trabajo local, inspeccionar git status --short --branch y avanzar solo mediante fast-forward si corresponde.

### 29.1 Única próxima acción

En la siguiente sección, completar la revisión M3.3 del HTML inglés results(3).html mediante inspección visual de las figuras incrustadas y revisión dirigida de las tablas que presenten dudas concretas; reutilizar §59 y los hallazgos previos, no repetir lo ya revisado, no comparar cifras con ENGIH y no implementar cambios. Después de cerrar esa revisión, consolidar los pendientes bilingües de readiness/results para decidir si M3.3 puede cerrarse o qué cuestiones deben pasar a M3.5.

## 30. M3.3 checkpoint — revisión visual de results inglés y consolidación de pendientes (2026-12-19)

- **Rama y baseline verificado:** `desarrollo-v0.1`. Al iniciar la sección, el HEAD remoto coincidía exactamente con el checkpoint declarado: `95d9ad3f092b99579d1945077cdc41e070fcf52e`; no había commits posteriores. La recuperación documental siguió el orden solicitado. Tras registrar los hallazgos, el commit de notas es `f66a754c5b8a040d0e0935d412fb2c24006bb067` (`docs: record visual review of English results report`). Este handoff se actualiza a continuación. `main` no se modificó.
- **Tarea activa:** M3.3 continúa como única tarea ACTIVE. M2.2 permanece PAUSED por D-012. D-014 sigue siendo el criterio de paridad estructural, de recursos y semántica. No se modificaron ROADMAP.md ni DECISIONS.md porque no cambió el estado del roadmap ni surgió una decisión general nueva.
- **Results inglés:** revisión visual completada sobre las 21 imágenes PNG incrustadas en el HTML existente `results(3).html`; no se re-renderizó. Se inspeccionaron de forma dirigida las tablas R0, R1.2, R2.1 y R3.3. Registro detallado y consolidación: `docs/report-review-notes.md` §60.
- **Hallazgos nuevos confirmados de presentación:** (1) R0, R1.2 y R2.1 anuncian IC 95 %, pero no se distinguen barras de intervalo en las figuras, aunque las tablas conservan IC no degenerados; (2) en R3.3 algunas etiquetas `0.0†` quedan parcialmente recortadas en el borde de los paneles, mientras la tabla conserva valores e IC. No se demostró error de estimación ni de cálculo. La deliberación y cualquier cambio se trasladan a M3.5; no hay autorización de implementación.
- **No reabrir:** M3.3-10/R4.1, M3.3-14/R3.4, RT2 ni M3.3-19/R3.2 folato conservan sus estados previos. No se repitió su análisis ni se cambió ninguna decisión editorial aprobada.
- **Consolidación de pendientes:** la revisión textual/estructural de readiness inglés (§58) y results inglés (§59), así como la revisión visual de results (§60), están documentadas. Permanecen en M3.3 la inspección visual de readiness D6/D9 y la decisión de cierre del mantenedor. Los asuntos de interpretación/rotulación y las soluciones editoriales ya aprobadas (AFE D2; rango/filtro D9/D10; explicación D1/D3; Area/«Zona»; advertencia sintética; hallazgos visuales nuevos; implementaciones de la matriz §29) pasan a deliberación/implementación controlada en M3.5, sin autorización implícita. M3.3-19 sigue condicionado a la eventual disponibilidad de una salida agregada segura ya existente. La verificación de un mismo análisis renderizado en ambos idiomas permanece como comprobación de publicación bajo D-014; no se exige un informe ENGIH inglés inexistente.
- **Límites respetados:** no se compararon cifras con ENGIH ni con readiness; no se validaron numéricamente los resultados sintéticos; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos. No se modificaron HTML, código, datos, métodos, API, contratos, adaptador, recursos, plantillas ni informes renderizados. Solo se actualizó documentación.
- **Estado local:** no verificado en esta sesión. No afirmar que el clon local esté limpio o sincronizado. Antes de cualquier operación local, inspeccionar `git status --short --branch` y sincronizar mediante fast-forward si corresponde.

### 30.1 Única próxima acción

Completar la inspección visual de las figuras D6 y D9 en el HTML inglés de readiness ya existente, sin re-renderizar; después, con esa evidencia, solicitar al mantenedor la decisión explícita sobre el cierre de M3.3 y el traspaso de los pendientes editoriales a M3.5.



## 31. M3.3 checkpoint — inspección visual de readiness inglés y decisión de cierre pendiente (2026-12-19)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto al recuperar la sección:** `3fe56ceba44e46ebdaabd50815bc06bc142402cb`; coincidía con el checkpoint previo. La actualización de evidencia se registró en `docs/report-review-notes.md` §61, mediante el commit documental inmediatamente anterior a este handoff.
- **Autoridad recuperada:** se leyeron `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, este handoff, `docs/report-review-charter.md` y `docs/report-review-notes.md` desde `desarrollo-v0.1`. M3.3 continúa como única tarea ACTIVE; M2.2 permanece PAUSED bajo D-012. D-014 sigue rigiendo la paridad estructural, de recursos y semántica.
- **Readiness inglés:** inspección visual completada sobre D6 y D9 del HTML existente `readiness(3).html` (Library file ID `file_000000000d3881fdba6d4d0c080ee22d`). D6 presenta series, marcadores, leyenda y referencia del 90 % legibles; D9 presenta histograma, límites 500–6.000 kcal y línea de referencia distinguibles. No se detectó un defecto visual nuevo. Detalle y límites en `docs/report-review-notes.md` §61.
- **Estado de revisión visual inglesa:** results inglés (21 imágenes y tablas dirigidas) completado en §60; readiness inglés D6/D9 completado en §61. No se re-renderizó ninguno de los informes.
- **Recomendación al mantenedor:** la revisión de M3.3 puede considerarse completa en el alcance acordado (informes ENGIH españoles y ejemplos sintéticos ingleses), con las limitaciones expresas en §§31, 58–61. Se recomienda decidir explícitamente si se cierra M3.3 con M3.3-19 como pendiente acotado/condicionado a salida agregada segura, y se transfieren a M3.5 las decisiones e implementaciones editoriales enumeradas en §60.4. Esta recomendación no cambia el estado de ROADMAP por sí sola.
- **No confundir cierre de revisión con aceptación o validación:** las figuras legibles no verifican cifras, estimadores, intervalos, diseño muestral ni justificación del rango energético. D-014 mantiene como comprobación de publicación futura el renderizado bilingüe de una misma ejecución; no se exige una versión ENGIH inglesa inexistente para cerrar esta revisión histórica.
- **No realizado:** no se compararon cifras con ENGIH ni entre readiness/results; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; no se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos, plantillas o informes renderizados. Solo se actualizaron los dos documentos canónicos de evidencia/continuidad.
- **ROADMAP/DECISIONS:** no se modificaron; la decisión de cerrar M3.3 corresponde al mantenedor. `main` no se modificó; no hubo merge ni publicación.
- **Estado local:** no verificado en esta sesión. No afirmar que el clon local esté limpio o sincronizado. Antes de cualquier operación local, inspeccionar `git status --short --branch` y avanzar solo mediante fast-forward si corresponde.

### 31.1 Única próxima acción

Solicitar al mantenedor su decisión explícita sobre el cierre de M3.3 con las limitaciones registradas y el traslado de los pendientes editoriales a M3.5. No iniciar M3.5 ni modificar `ROADMAP.md` hasta recibir esa decisión.



## 32. M3.3 closure approved; M3.5 activated (2026-12-19)

- **Maintainer approval:** the maintainer explicitly approved closing M3.3 with the limitations recorded in §31 and transferring the editorial pending items to M3.5. This is a roadmap/status decision, not a new scientific or methodological principle; therefore it is recorded here and in `ROADMAP.md`, not promoted to `DECISIONS.md`.
- **M3.3 status:** DONE WITH BOUNDED LIMITATIONS. The agreed review scope is complete: Spanish ENGIH readiness/results and English synthetic-example readiness/results have been reviewed within the evidence available. English readiness D6/D9 visual inspection is recorded in `docs/report-review-notes.md` §61; English results visual inspection is in §60. M3.3-19 (R3.2 folate CI) remains a bounded pending item, reconsiderable only if an already-existing safe aggregate output becomes available. D-014's same-analysis bilingual rendering check remains a publication-stage gate. Closure does not imply report acceptance, numerical reproduction or external scientific validation.
- **M3.5 status:** ACTIVE as the single active task. Its first deliverable is an item-by-item editorial decision matrix for the proposals/findings consolidated in `docs/report-review-notes.md` §§29–31 and 58–61. No source, template, resource or report change is authorized by this activation.
- **Sequencing safeguard:** M3.4 remains PENDING and must be completed before implementing any changes accepted during M3.5. M3.5 may begin with deliberation and decision recording, but implementation must wait until the safe-copy editing workflow in M3.4 has been taught/tested and the maintainer has explicitly approved each change. M3.6 remains PENDING. M2.2 remains PAUSED under D-012 until the report-review stage is complete; do not resume it now while M3.5/M3.4/M3.6 remain.
- **Roadmap update:** `ROADMAP.md` was updated to close M3.3 with bounded limitations, activate M3.5, retain M3.4 as an implementation prerequisite, and clarify the current task queue. Commit: `74f99db582ff04dd0de1906ddbb727853d29bc26`.
- **No other scope change:** `DECISIONS.md` was not changed. No code, data, methods, API, contracts, adapter, resources, templates or rendered reports were modified. No R, tests, Quarto or ENGIH pipeline was run; no microdata were accessed or transferred. `main` was not modified; no merge or publication occurred.
- **Final verified remote state:** branch `desarrollo-v0.1`, HEAD `f782006db4132dc912de9a3b8511d407a46b4c9e`. Compared with the prior checkpoint `606f07015ffe54a9582cbcd8d7593afe69ae9be2`, exactly two commits were added: the ROADMAP status transition (`74f99db`) and this handoff update; `behind_by=0`. The only changed files in that comparison were `ROADMAP.md` and `docs/handoff.md`. Local clone status remains unverified; before local work, inspect `git status --short --branch` and use fast-forward only if needed.

### 32.1 Única próxima acción

Iniciar M3.5 en modo deliberación: construir la matriz de decisión editorial, con cada ítem clasificado como conservar, revisar o diferir, su evidencia, impacto, dependencias y autorización requerida. No implementar cambios; M3.4 debe preceder a cualquier implementación.

## 33. M3.5 — primera matriz editorial consolidada (2026-12-19)

- **Rama:** desarrollo-v0.1; punto de partida remoto verificado: HEAD 55591d9549c3bf6ae2fb71bbe325e7fbc228e667. La comparación con el checkpoint devolvió identical; no había commits posteriores al recuperar la sesión.
- **Documentación recuperada:** START-HERE.md, AGENTS.md, ROADMAP.md, DECISIONS.md, este handoff, docs/report-review-charter.md y docs/report-review-notes.md. ROADMAP confirma M3.5 como única tarea activa; M3.4 sigue siendo prerrequisito de implementación; M2.2 sigue pausada bajo D-012.
- **Trabajo realizado:** se añadió docs/report-review-notes.md §62, matriz preliminar que clasifica los hallazgos de §§29–31 y 58–61 como Conservar, Revisar o Diferir, con evidencia, impacto, dependencias y autorización requerida.
- **Distinción crítica:** las aprobaciones editoriales anteriores respaldan orientaciones de texto/presentación, pero no equivalen a autorización para editar recursos, plantillas o informes. M3.4 debe completarse antes de implementar cualquier cambio aceptado; cada cambio necesita autorización específica.
- **Limitaciones:** no se verificaron nuevamente cifras ni cálculos. La causa de IC no visibles en R0/R1.2/R2.1 sigue no determinable; “Area”/«Zona» requiere evidencia semántica; la trazabilidad del rango energético no debe completarse con una fuente supuesta. D-007/D-011, D-010, D-013 y D-014 siguen vigentes.
- **Deuda documental:** el encabezado de docs/report-review-charter.md todavía declara M3.3 ACTIVE, aunque ROADMAP y este handoff sitúan M3.5 como ACTIVE y M3.3 cerrada con limitaciones. No se corrigió en esta entrega para mantener el cambio acotado a la matriz.
- **No realizado:** no se modificaron código, métodos, cálculos, API, contratos, adaptador, recursos, plantillas ni informes; no se ejecutaron R, tests, Quarto o pipeline ENGIH; no se accedió ni transfirió microdatos; main no se modificó. Estado local no verificado.

### 33.1 Única próxima acción

Presentar la matriz §62 al mantenedor para deliberación y registrar sus decisiones explícitas; no implementar cambios ni iniciar M3.4 en paralelo. Completar M3.4 antes de implementar cualquier cambio aceptado.

## 34. M3.5 — deliberación de la matriz iniciada (2026-12-19)

- El mantenedor aceptó iniciar la deliberación de la matriz §62 y pidió que el avance quede documentado para poder recuperar la sección si se interrumpe.
- La matriz §62 permanece **preliminar**. La aceptación de deliberar no equivale a aprobar sus recomendaciones ni autoriza cambios de archivos.
- No se ha tomado todavía ninguna decisión nueva sobre los ítems de §62. No se modificó ROADMAP ni DECISIONS: la tarea activa sigue siendo M3.5 y no hay una decisión duradera nueva aprobada.
- Se mantiene la separación entre orientación editorial previa, decisión actual del mantenedor y autorización específica de implementación. M3.4 sigue siendo prerrequisito de cualquier implementación.
- El punto de partida remoto de esta deliberación es el checkpoint de §33; el HEAD y la diferencia remota deben volver a verificarse antes de la siguiente escritura documental. El estado local no está verificado.

### 34.1 Punto de reanudación y única próxima acción

Reanudar en docs/report-review-notes.md §62.2, revisando con el mantenedor los ítems en orden. Comenzar por M3.3-01 a M3.3-05 (readiness D4–D9): confirmar o modificar la recomendación provisional de cada uno, sin asumir que la aprobación editorial histórica autoriza su implementación. Registrar únicamente las decisiones explícitas del mantenedor en una subsección de deliberación; mantener como pendientes los ítems aún no discutidos.

## 35. M3.5 — aceptación de orientaciones editoriales D4–D9 (2026-12-19)

- El mantenedor aceptó explícitamente como orientación editorial las cinco recomendaciones de §62.2 para M3.3-01 a M3.3-05: readiness D4, D5/D6, D7, D8 y D9.
- El registro detallado y los límites de cada aceptación están en docs/report-review-notes.md §63.
- **No es autorización de implementación:** no se aprobó texto final, ubicación exacta, edición de fuentes/recursos/plantillas/informes ni re-renderizado. M3.4 sigue siendo prerrequisito y cada cambio requerirá autorización específica.
- No se modificaron ROADMAP ni DECISIONS: M3.5 sigue activa y no se creó una decisión metodológica o de arquitectura nueva.
- Los demás ítems de §62 permanecen sin deliberar. No se cambiaron sus recomendaciones provisionales.
- No se modificó código, método, cálculo, API, contrato, adaptador, plantilla, recurso ni informe. No se ejecutaron R, tests, Quarto o pipeline ENGIH; no se accedió ni transfirió microdatos; main no se modificó.

### 35.1 Única próxima acción

Continuar la deliberación en §62.2 con los siguientes ítems en orden: M3.3-06 a M3.3-10 (quintil ENGIH, EMA/AFE, escala R1.4, identificador R3.2 y presentación R4.1). Registrar solo las decisiones explícitas y mantener separada la autorización de implementación.

## 36. M3.5 — aceptación de orientaciones editoriales de quintil y results (2026-12-19)

- El mantenedor aceptó las cinco propuestas M3.3-06 a M3.3-10 como orientación editorial. El registro detallado y sus límites están en docs/report-review-notes.md §64.
- Decisiones: denominación neutral del quintil suministrado por la encuesta; expansión inicial de EMA/AFE; posible ajuste local de R1.4 con eje desde cero; conservar identificador R3.2; conservar escala 0–100 % y constructor compartido de R4.1.
- **No es autorización de implementación:** no se aprobó texto final ni se autorizó editar adaptador, fuentes, recursos, plantillas o informes, ni re-renderizar. M3.4 sigue siendo prerrequisito y cada cambio requerirá autorización específica.
- No se modifican ROADMAP ni DECISIONS: M3.5 continúa activa y no se ha aprobado una decisión metodológica, de API o de arquitectura.
- No se modificó código, método, cálculo, API, contrato, adaptador, plantilla, recurso ni informe. No se ejecutaron R, tests, Quarto o pipeline ENGIH; no se accedió ni transfirió microdatos; main no se modificó.

### 36.1 Única próxima acción

Continuar la deliberación de M3.5 con el siguiente grupo aún no discutido de §62.2: M3.3-11 a M3.3-15 (RT2, D10, “Composition rows”, “At compliance 1” y frase energy_action). Explicar problema, alternativas y recomendación antes de solicitar decisiones. Mantener la autorización de implementación separada.


## 37. M3.5 — reconciliación de decisiones RT2/D10/Composition/UL/energy_action (2026-12-19)

- **Rama:** `desarrollo-v0.1`.
- **HEAD remoto verificado al inicio:** `5f45e1654fd255007507be406285ac147149c39c`; la comparación de la rama consigo misma desde ese baseline devolvió `identical` (0 ahead, 0 behind). La comparación se hizo contra el checkpoint remoto anterior, no contra el clon local.
- **Autoridad recuperada:** se leyeron `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, este handoff, `docs/report-review-charter.md` y `docs/report-review-notes.md`. ROADMAP confirma M3.5 como única tarea ACTIVE; M3.4 sigue PENDING y es prerrequisito de implementación; M3.6 PENDING; M2.2 PAUSED bajo D-012.
- **Reconciliación:** M3.3-11 a M3.3-15 ya tenían decisiones editoriales explícitas en §§57, 53, 44 y 42 de `docs/report-review-notes.md`. Se corrigieron las filas obsoletas de §62.2 para que no presenten M3.3-13 a M3.3-15 como pendientes de aprobación. El registro consolidado está en §65.
- **Decisiones vigentes:** RT2 usa «Valor»/“Value”, descripciones específicas y nota de unidades; D10 conserva el título y la nota aprobados; `composition_id` usa «Identificador de composición»/“Composition identifier”; `above_ul_full` usa la etiqueta aprobada que explicita el 100 % y el resultado por encima del UL; la nota energética describe la acción efectiva `exclude`/`keep` y remite a D10.
- **No es autorización de implementación:** no se modificaron recursos, plantillas, código, adaptador ni informes; no se re-renderizó. M3.4 sigue siendo prerrequisito y cada cambio requiere autorización específica.
- **No realizado:** no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; no se modificó `main`.
- **Estado local:** no verificado. No afirmar que el clon local esté limpio o sincronizado.

### 37.1 Única próxima acción

Continuar M3.5 con el siguiente asunto no deliberado de la matriz §62.2: M3.3-16, sobre cómo explicar los resultados que no son proporciones y el criterio de número de hogares/grados de libertad. Antes de proponer una reformulación, revisar la decisión y el texto ya aprobado en §41 y delimitar qué parte sigue realmente pendiente. No reabrir los cinco ítems reconciliados ni autorizar implementación por inferencia.


## 38. M3.5 — reconciliación de M3.3-16 (2026-12-19)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`. El baseline remoto comunicado al iniciar fue `c79b7dd8f57d1e0313e4c2b6166f0ef516ac856b`; la comparación inicial confirmó que la rama coincidía exactamente con ese commit.
- **Autoridad recuperada:** se leyeron `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, este handoff, `docs/report-review-charter.md` y `docs/report-review-notes.md`. M3.5 continúa como única tarea ACTIVE; M3.4 sigue PENDING y es prerrequisito de implementación.
- **Reconciliación M3.3-16:** §41 de `docs/report-review-notes.md` ya contenía las formulaciones bilingües aprobadas S1 (estimaciones no proporcionales) y S3 (estimaciones señaladas para revisión), su fundamento y sus límites. La clasificación preliminar «Diferir» de §62.2 estaba obsoleta. Tras la aceptación del mantenedor, §62.2 se actualizó a «Conservar — orientación editorial aprobada» y se añadió §66 para registrar la reconciliación.
- **Criterio editorial preservado:** S1 y S3 permanecen separadas porque explican asuntos distintos. No se añaden umbrales ni garantías no demostradas y no se atribuye a NCHS un alcance más amplio que el de proporciones.
- **Autorización:** se confirma la orientación editorial ya aprobada; no se autoriza implementación en recursos, plantillas, código, adaptador o informes, ni re-renderizado. M3.4 y autorización específica siguen siendo requisitos. No se reabren métodos, cálculos, API o contratos.
- **Evidencia:** la existencia y aprobación editorial de S1/S3 están **Confirmadas documentalmente** en §41. Esta sesión no volvió a inspeccionar ni ejecutar el código; las afirmaciones técnicas subyacentes conservan la clasificación y los límites de §41.3. La implementación permanece **Pendiente**; la incidencia concreta en cada informe y la revisión humana individual siguen **No determinables**.
- **Commit documental:** `6976a5f55ab8bb1488cccb2299de796eacbe2c6a` — `docs: reconcile M3.3-16 editorial approval` — actualizó únicamente `docs/report-review-notes.md` (fila de §62.2 y nuevo §66). Este handoff se registra en un commit separado.
- **No realizado:** no se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos, plantillas ni informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; `main` no se modificó.
- **Estado local:** no verificado. Antes de cualquier trabajo local, inspeccionar `git status --short --branch` y sincronizar solo mediante fast-forward si corresponde.

### 38.1 Única próxima acción

Continuar M3.5 con **M3.3-17 — cautela sobre ingesta aparente**: recuperar el texto y la evidencia ya documentados, evaluar si la advertencia actual comunica correctamente que los resultados representan ingesta aparente y no ingesta habitual ni prevalencia de inadecuación usual, y determinar si hay alguna decisión editorial nueva. No reabrir M3.3-16 ni implementar cambios; M3.4 sigue siendo prerrequisito.


## 39. Checkpoint — M3.3-17, cautela sobre ingesta aparente (2026-12-19)

- **Rama/HEAD de partida:** `desarrollo-v0.1`, `1e3da1fb55e54f70ca41cb3ec68d0e2f46110ca4`.
- **Tarea:** M3.5, revisión editorial M3.3-17.
- **Resultado:** se verificaron las fuentes actuales en inglés y español. Ambas expresan que se trata de ingesta aparente, no habitual; explican que los métodos de punto de corte/enfoque probabilístico se definen sobre ingesta habitual; y niegan que la cifra represente prevalencia de inadecuación. `method_note()` conecta la nota con los resultados de riesgo. Se recomienda conservar el texto vigente; no se identificó una corrección editorial necesaria.
- **Evidencia registrada:** `docs/report-review-notes.md` §67; fuentes `inst/report/en/terms.csv:228`, `inst/report/es/terms.csv:228` e `inst/report/_results.R:153–164`. Los HTML inspeccionados anteriormente ya registraban presencia de la advertencia en §30.3; no se re-renderizaron.
- **Commit:** `d3546815399cb62f0bf9ab326927e98b21b65c06` — `docs: verify apparent-intake caveat` — actualizó únicamente `docs/report-review-notes.md`.
- **No realizado:** no se modificaron fuentes de informes, recursos, plantillas, código, cálculos, métodos, API, contratos, adaptador ni informes renderizados; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; `main` no se modificó.
- **Estado local:** no verificado.

### 39.1 Única próxima acción

Continuar M3.5 con el siguiente ítem de §62.2 que aún requiera deliberación, sin reabrir M3.3-17. Mantener M3.4 como prerrequisito de cualquier implementación y conservar la separación entre aprobación editorial y autorización específica de cambios.


## 40. Checkpoint — M3.5, disclosure de datos sintéticos en informes de demostración (2026-12-19)

- **Rama/HEAD de partida:** desarrollo-v0.1; HEAD remoto verificado al recuperar la tarea: 12bb6e4c6895fc597408d9fcd69bc6ab5f0594f1.
- **Tarea:** M3.5, deliberación editorial del ítem “Disclosure de ejemplo sintético” de §62.2.
- **Decisión del mantenedor:** acepta la alternativa C. El aviso será específico de informes de demostración con datos sintéticos; no se añadirá de forma fija a las plantillas genéricas ni se aplicará automáticamente a informes de encuestas reales.
- **Registro:** docs/report-review-notes.md §68 documenta el texto inglés y español propuesto, la ubicación propuesta debajo del título, el fundamento, los límites y la clasificación de evidencia.
- **Texto acordado como propuesta editorial:** “Synthetic demonstration data. This report is an illustrative example based on synthetic data. It does not describe an actual survey or population.” / “Datos sintéticos de demostración. Este informe es un ejemplo ilustrativo basado en datos sintéticos. No describe una encuesta ni una población reales.”
- **Límite de autorización:** se acepta la orientación editorial, no la implementación. M3.4 sigue siendo prerrequisito; cualquier modificación de fuentes, recursos, plantillas o informes y cualquier re-renderizado requieren autorización específica. No se ha diseñado un mecanismo automático de detección de procedencia.
- **Commit:** bcba402db024937d07933c37fb46c57d810c37ff — docs: approve synthetic demo disclosure guidance — actualizó únicamente docs/report-review-notes.md.
- **No realizado:** no se modificaron .qmd, recursos, plantillas, código, cálculos, métodos, API, contratos, adaptador ni informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; main no se modificó.
- **Estado local:** no verificado. No afirmar que el clon local esté limpio o sincronizado.

### 40.1 Única próxima acción

Continuar M3.5 con el siguiente ítem aún pendiente de deliberación en la matriz §62.2: **D2 — variables opcionales y AFE**. Antes de proponer cambios, recuperar §§58.2 y la evidencia de fuentes ya inspeccionada para determinar si la ambigüedad de “Needed by” afecta la comprensión del usuario, sin alterar requisitos, cálculos ni comportamiento. Mantener M3.4 como prerrequisito de implementación.


## 41. Checkpoint — M3.5, D2 variables opcionales y AFE (2026-12-19)

- **Rama/HEAD de partida:** `desarrollo-v0.1`; HEAD remoto verificado antes de la actualización documental: `e1a8afb049c5ae7162f285d6702d3471a9808ac2`. Estado local no verificado.
- **Tarea:** M3.5, deliberación editorial de D2 — variables opcionales y AFE.
- **Decisión del mantenedor:** acepta revisar D2 mediante una nota explicativa bilingüe, manteniendo la estructura y los cálculos actuales. La aceptación no autoriza implementación.
- **Evidencia contrastada:** `R/readiness-map.R` agrupa las tres variables bajo `adult_equivalents`; `R/afe.R` y `R/afe-energy.R` documentan el uso condicional de edad mensual y peso individual; `inst/report/_inputs.R` muestra los pesos de referencia suministrados por el helper (55 kg mujeres, 65 kg hombres) y que `make_afe()` no pasa `meal_share`; los recursos de términos bilingües solo expresan la categoría general. Detalle y propuesta editorial en `docs/report-review-notes.md` §69.
- **Conclusión:** la etiqueta “Needed by” no comunica las condiciones particulares de uso, pero la inspección del flujo no demuestra contradicción de cálculo. Se propone explicar la media de requerimientos del primer año cuando falta edad mensual, el peso de referencia por sexo cuando falta peso individual y que la proporción de comidas en el hogar solo se aplica si se activa explícitamente; el helper actual no la activa.
- **Matriz:** fila D2 de §62.2 reconciliada a «Revisar — orientación editorial aprobada».
- **Autorización:** no se modifican `make_afe()`, `adult_equivalents()`, requisitos, comportamiento, contratos ni informes. M3.4 sigue siendo prerrequisito y cualquier implementación requerirá autorización específica.
- **Commit:** `80980fa8a71605939126fcaeee92dacd74d6ab32` — `docs: approve D2 optional AFE inputs guidance` — actualizó únicamente `docs/report-review-notes.md` (§62.2 y §69).
- **No realizado:** no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; `main` no se modificó.

### 41.1 Única próxima acción

Continuar M3.5 con **D9/D10 — rango y exclusión energética** de §62.2. Recuperar primero la evidencia ya documentada en §§58.2 y 61.3 y las fuentes existentes que sustentan el rango 500–6.000 kcal por AFE/día y la exclusión. Determinar qué explicación editorial está respaldada y qué queda sin trazabilidad; no cambiar límites, filtros, población, denominadores ni cálculos, y no inventar una fuente. Mantener M3.4 como prerrequisito de implementación.



## 42. Checkpoint — M3.5, análisis documental D9/D10 (2026-12-19)

- **Rama/HEAD de partida:** `desarrollo-v0.1`, HEAD remoto verificado antes de este checkpoint: `b856142dee7b8b629886c4e130d1bf0a5553b9fe`. El estado local no está verificado.
- **Tarea única:** M3.5, D9/D10 — rango y exclusión energética.
- **Documentos operativos recuperados:** `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md`, `docs/handoff.md`, `docs/report-review-charter.md` y `docs/report-review-notes.md`.
- **Verificación remota:** la comparación de `b856142` con `desarrollo-v0.1` devolvió estado idéntico, cero commits por delante/detrás y ningún archivo cambiado desde el checkpoint indicado.
- **Evidencia contrastada:** §§58.2 y 61.3; `inst/report/_inputs.R:107–116`; `inst/report/_chain.R` (validación de opciones, clasificación de energía y exclusión); `inst/report/_results.R` (aplicación de `drop_excluded()` a los recorridos de resultados); recursos bilingües de términos. El detalle y la clasificación se registran en `docs/report-review-notes.md` §70.
- **Hallazgo central:** el comentario de configuración dice que el análisis original ENGIH 2018 utilizó 500 y 6.000 kcal por AFE/día sin fuente publicada identificada. El rango es configurable y no constituye un umbral universal recomendado por HCESfort. La configuración de ejemplo usa `energy_action = "exclude"`; los hogares fuera del rango se excluyen de las estimaciones correspondientes y quedan en el diseño muestral, con registro de auditoría.
- **Límite científico:** no se identificó derivación independiente ni validación externa. No se afirma que no exista literatura pertinente fuera de los materiales inspeccionados. La validez externa y la adecuación para otras encuestas son no determinables.
- **Recomendación sometida a deliberación:** alternativa A — explicar la procedencia ENGIH 2018, la falta de fuente publicada/validación identificada, el carácter de elección específica de la aplicación y el efecto de `exclude` sobre las estimaciones, sin cambiar el filtro. Las alternativas B (presentarla como validada) y C (describir solo la operación sin procedencia) se consideran menos defendibles. Propuesta bilingüe en §70.5.
- **Estado de decisión:** pendiente de respuesta del mantenedor. No se ha aprobado el texto ni su ubicación. Aprobación editorial y autorización de implementación siguen separadas.
- **M3.4:** continúa siendo prerrequisito de implementación; cualquier edición posterior requiere autorización específica.
- **No realizado:** no se cambiaron límites, filtros, población, denominadores, cálculos, código, métodos, API, contratos, adaptador, recursos, plantillas o informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.
- **Commits documentales:** `3f850f5d5b6d8dfc42eba672a6b7b188aa2e6457` — `docs: trace D9 D10 energy range and exclusion` (añadió §70 a `docs/report-review-notes.md`); `64ef5e1dded3182743f7ad2708b3958368bcfc82` — `docs: checkpoint D9 D10 energy review` (añadió este checkpoint a `docs/handoff.md`). **HEAD remoto final verificado:** `64ef5e1dded3182743f7ad2708b3958368bcfc82`; la comparación con `desarrollo-v0.1` devuelve estado idéntico.

### 42.1 Única próxima acción

Obtener la decisión editorial del mantenedor sobre la alternativa A y la propuesta bilingüe de §70.5. No iniciar implementación ni modificar ROADMAP mientras esa decisión no cambie el estado de M3.5.


## 43. Checkpoint — aceptación editorial D9/D10 y transferencia a M3.4 (2026-12-19)

- **Rama/HEAD de partida:** `desarrollo-v0.1`; HEAD remoto verificado antes de este registro: `3b33b8b92befe6d704557914554db5af9b4dd77d`. El estado local continúa sin verificar.
- **Tarea:** M3.5, D9/D10 — rango y exclusión energética.
- **Decisión del mantenedor:** acepta la alternativa A y la formulación bilingüe de §70.5 de `docs/report-review-notes.md` como base editorial. La aceptación se registra en §§70.5, 70.7 y 70.8.
- **Alcance exacto:** transparencia sobre la procedencia heredada del rango 500–6.000 kcal por AFE/día, ausencia de fuente publicada/validación independiente identificada en los materiales inspeccionados, carácter específico de la aplicación y explicación condicional de la exclusión. La opción `exclude` solo se describirá cuando corresponda a la configuración efectiva.
- **Pendiente:** ubicación y división final del texto entre D9/D10. La aprobación editorial no autoriza cambios en código, fuentes, recursos, plantillas, informes ni re-renderizado.
- **Prerrequisito:** M3.4 sigue pendiente y debe completarse antes de implementar cualquier cambio aceptado. La próxima tarea única es M3.4, el flujo seguro de edición local sobre copias.
- **No realizado:** no se cambiaron límites, filtros, población, denominadores, cálculos, código, métodos, API, contratos, adaptador, recursos, plantillas o informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.
- **Commit de decisión:** `3b33b8b92befe6d704557914554db5af9b4dd77d` — `docs: approve D9 D10 energy editorial guidance` — actualizó únicamente `docs/report-review-notes.md`.
- **Estado local:** no verificado. Antes de cualquier trabajo local, inspeccionar `git status --short --branch` y sincronizar solo mediante fast-forward si corresponde.

### 43.1 Única próxima acción

Iniciar M3.4 sobre copias controladas: identificar fuentes, helpers, recursos y salidas generadas; practicar la edición segura sin tocar plantillas activas y documentar cuándo es necesario re-renderizar. No implementar D9/D10 todavía.


## 44. Checkpoint — revisión crítica independiente de M3 (2026-12-19)

- **Rama/HEAD de partida:** `desarrollo-v0.1`; HEAD remoto verificado antes de este checkpoint: `18712a1c7c55f51c3d1deca5dd0982d6facd678c`. Estado local no verificado.
- **Revisión:** se realizó una segunda lectura crítica documental de `ROADMAP.md`, `DECISIONS.md`, charter, notas M3, mapa del pipeline, `DESCRIPTION` y `R/report-template.R`. El resultado está en `docs/report-review-notes.md` §71.
- **Conclusión independiente:** la dirección de diseño de M3 es coherente; no hay evidencia suficiente para refactorizar la arquitectura ni cambiar métodos/API. La revisión de informes no equivale a validación numérica integral, reproducción ENGIH ni validación científica externa.
- **Fortalezas:** separación core/adaptador, disponibilidad progresiva (D-013), paridad semántica bilingüe (D-014), cautela sobre semántica del quintil e ingesta aparente, separación entre aprobación editorial y autorización de implementación.
- **Riesgos que permanecen:** denominador/semántica R1 no determinados; cifras históricas no reproducidas; dos informes ejecutan por separado la cadena compartida y requieren inputs/choices coherentes; tests de knit no equivalen a render Quarto; la paridad de una misma ejecución bilingüe sigue siendo gate de publicación.
- **Reconciliación:** se actualizó la cabecera de `docs/report-review-charter.md` para reflejar M3.0–M3.3 completadas con límites, M3.5 activa y M3.4 pendiente como prerrequisito de implementación. La matriz de §62.2 aún debe reconciliar las orientaciones aceptadas posteriormente para D2/D9/D10 al completar la deliberación M3.5.
- **Decisiones:** no se añadieron decisiones nuevas a `DECISIONS.md`; §71 contiene recomendaciones, no decisiones metodológicas/arquitectónicas aprobadas.
- **No realizado:** no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; no se modificaron código, métodos, API, contratos, adaptadores, recursos, plantillas o informes; `main` no se modificó.
- **Commits documentales:** `e73636f153873380990dfc229a87362769b35a62` — revisión crítica §71; `18712a1c7c55f51c3d1deca5dd0982d6facd678c` — reconciliación de cabecera del charter.

### 44.1 Única próxima acción

Completar M3.4 sobre una copia local controlada, después de verificar rama y estado local. Mantener M3.5 abierta; no implementar cambios editoriales hasta completar M3.4 y obtener autorización específica.


## 45. Checkpoint — M3.4 completed; return to M3.5 (2026-12-19)

- **Repository/branch:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **Remote HEAD before this checkpoint:** `83f2f08c6741c134d7d9f370c03e61bddb1ffb08`.
- **Local verification:** the maintainer ran `git status --short --branch`; output was `## desarrollo-v0.1...origin/desarrollo-v0.1`, confirming a clean working tree and no reported ahead/behind commits.
- **M3.4 outcome:** completed as a bounded practical prerequisite. The maintainer located report components and distinguished source/configuration/generated output; identified the QMD-to-R component relationships; prepared an external safe copy; made a one-line comment-only edit in the copy; inspected the unified diff; restored the original file from the source copy; and verified `diff -qr` returned no differences.
- **Learning boundary:** no further generic editing exercises are required. M3.4 was intended to establish safe supervision of changes, not to teach R or Markdown. The practical objectives are met.
- **Scope and safety:** only the external practice copy at `/c/trabajo/practica-hcesfort-m34` was modified and restored. No tracked repository files, active templates, calculations, methods, API, contracts, adapters, real reports, or microdata were changed or used. No R tests, Quarto render, or ENGIH pipeline were run.
- **Roadmap status:** M3.5 remains the single ACTIVE task. M3.4 is complete as its prerequisite; no ROADMAP status change is needed. M2.2 remains PAUSED under D-012.
- **M3.5 continuation:** reconcile §62.2 of `docs/report-review-notes.md` against the subsequent decision records (§§63–70), preserving distinctions between accepted editorial orientation, final wording/location, implementation authorization, and verification. Then deliberate only unresolved items; do not repeat accepted decisions or begin implementation without item-specific authorization.
- **Known unresolved editorial topics:** synthetic-data disclosure and its placement; visibility/legend consistency for 95% confidence intervals in R0/R1.2/R2.1; local label clipping in R3.3; explanation of D1/D3 “supported” and small domains; and “Area”/«Zona» semantic equivalence (defer absent evidence). R1 eligibility/response remains not determinable; do not reopen without new evidence.
- **Next single action:** produce a reconciled M3.5 decision matrix from existing records, starting with items whose later sections already establish a decision, without modifying reports, resources, templates, code, calculations, adapters, or methods.
- **Evidence classification:** M3.4 practical completion — **Confirmed** by the maintainer’s command outputs in this conversation. The historical report figures and numerical results remain **Documented, not verified** where previously classified; R1 eligibility/response remains **Not determinable**.


## 46. Checkpoint — reconciled M3.5 decision matrix (2026-12-19)

- **Branch:** `desarrollo-v0.1`.
- **HEAD before this checkpoint:** `6222c174f9a32cf3f0e42ee510ce330a98535486`.
- **M3.4:** completed and recorded in §45. The maintainer's last local status check was clean and synchronized at HEAD `83f2f08c6741c134d7d9f370c03e61bddb1ffb08`; subsequent documentation commits were made on the remote branch, so the local checkout must be fast-forwarded before further local work.
- **M3.5 documentation:** §62.2 of `docs/report-review-notes.md` was reconciled with §§68–70. The synthetic-data disclosure, D2 optional AFE inputs, and D9/D10 energy-range guidance now show their accepted editorial orientations and remaining limits. New reconciliation record: §72.
- **Commit:** `6222c174f9a32cf3f0e42ee510ce330a98535486` — `docs: reconcile M3.5 editorial decision matrix`.
- **No implementation:** no source files, resources, templates, reports, code, methods, calculations, API, contracts, adapters, or data were changed. No R, tests, Quarto render, or ENGIH pipeline was run; no microdata was accessed or transferred; `main` was not modified.
- **Decision-state discipline:** accepted editorial orientations are not implementation authorization. D2 Spanish wording/location and D9/D10 final placement remain pending. Synthetic disclosure applies only to identified synthetic demonstration reports; no automatic provenance-detection mechanism was introduced.
- **Next single action:** continue M3.5 by reviewing the still-undeliberated D1/D3 “supported” and small-domain explanations against the existing evidence in the review notes; propose only wording supported by evidence, and ask for a maintainer decision before any implementation.



## 47. Checkpoint — reconciliación de estados M3.4/M3.5 (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto de partida:** `5e8705f93876f1e146dc294999a532eda5293154`, verificado mediante metadatos de la rama. El estado local del mantenedor no está verificado.
- **Problema documental:** `ROADMAP.md` y la sección 6/7 de `docs/report-review-charter.md` mantenían M3.4 como pendiente y M3.3 como activa, mientras que `docs/handoff.md` §45 documentaba M3.4 completada y §46 identificaba M3.5 como activa. La cabecera del charter ya reflejaba parcialmente el estado más reciente, pero su cuerpo no.
- **Reconciliación realizada:** M3.4 queda DONE como prerrequisito práctico satisfecho; M3.5 permanece como única tarea ACTIVE; M3.6 continúa PENDING; M2.2 permanece PAUSED bajo D-012. Se actualizaron el estado, la descripción de M3.4 y las instrucciones de continuidad en `ROADMAP.md` y `docs/report-review-charter.md`.
- **Única próxima acción:** continuar M3.5 con D1/D3 — explicación de “supported” y pequeños dominios — usando evidencia existente en `docs/report-review-notes.md` §§58–72. No implementar ni modificar informes, recursos, plantillas o código sin autorización específica.
- **No realizado:** no se modificaron código, métodos, cálculos, API, contratos, adaptadores, recursos, plantillas ni informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.
- **Clasificación:** contradicción de estados documentales — **Confirmada**; finalización práctica de M3.4 — **Confirmada** por §45 y la verificación del mantenedor allí registrada; estado local actual — **No verificado**.


## 48. Checkpoint — implementación editorial D1/D3 (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto de partida:** `ebb895a447881fe18a1c59e7895b4f5e16e15acf`, verificado mediante metadatos de la rama. El estado local del mantenedor no está verificado.
- **Tarea:** M3.5, D1/D3 — explicación de «supported» y dominios pequeños.
- **Decisión del mantenedor:** acepta la explicación bilingüe propuesta y la sustitución de «No se permite» por «No habilitadas» en español. Para mantener la equivalencia semántica, el inglés cambia de “Not supported” a “Not enabled”.
- **Evidencia contrastada:** `R/readiness-verdict.R`, `R/readiness-checks.R`, `R/readiness-domains.R` e `inst/report/_verdict.R`. El significado operativo y los límites se registran en `docs/report-review-notes.md` §73.
- **Cambios:** notas bilingües bajo D1 y D3 en `inst/report/{en,es}/readiness.qmd`; frases de estado actualizadas en `inst/report/{en,es}/terms.csv`, incluidos los mensajes de secciones no habilitadas y todas habilitadas; §73 añadido a las notas de revisión; estado M3.5 y próxima acción reconciliados en `ROADMAP.md`.
- **Límites:** no se cambió código del core, método, cálculo, API, contrato, adaptador, configuración, denominador ni filtro. No se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.
- **Verificación pendiente:** renderizar y revisar ambas versiones con los mismos datos sintéticos y configuración. No re-renderizar ENGIH únicamente para duplicar la ejecución histórica. El estado local sigue sin verificar.
- **Commits de implementación y ajuste terminológico:** `9d981dda3b2f7dbd6664d100f2f2f3e78116b0bb`, `2c4c88eacdf8cf0f369a7fee0e82da17fb32d859` y `07eed6c39794df6cc31f1e09cb6f3145b7845df6`. El HEAD remoto se verificó tras estos cambios; se volverá a consultar al retomar el trabajo.

### 48.1 Única próxima acción

El mantenedor debe sincronizar su copia local solo mediante fast-forward si está limpia y detrás; después, renderizar los informes de preparación en inglés y español con el mismo ejemplo sintético/configuración y revisar D1, D3 y las frases de estado. No iniciar otro ítem editorial hasta cerrar esta verificación.



## 49. Checkpoint — suite completa y diagnóstico inicial de entorno (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto verificado:** `fc8cfb7caea524b35a2c6710e34261c09b001719` — `test: align readiness expectations with report terminology`; padre `ca2945bd8714b32943d1f87c8338d99476d467bf`. La rama sigue sin protección; aplicar D-009.
- **Sincronización local:** el mantenedor confirmó `git pull --ff-only origin desarrollo-v0.1` y HEAD local `fc8cfb7caea524b35a2c6710e34261c09b001719`. En esa comprobación, `git status` mostró `?? prueba_mano/` y `?? tests/testthat/_snaps/report-snapshots.new.md`; posteriormente `file.exists("tests/testthat/_snaps/report-snapshots.new.md")` devolvió `FALSE`. No se ha repetido `git status` después de esa última comprobación. No borrar `prueba_mano/` ni asumir que el árbol está limpio.
- **Cambio del commit:** solo se actualizaron expectativas obsoletas de terminología en `tests/testthat/test-report-readiness.R` y `tests/testthat/_snaps/report-snapshots.md`, alineándolas con los recursos vigentes. No se modificaron código de producción, cálculos, métodos, API, contratos, adaptadores ni informes.
- **Pruebas específicas:** `devtools::test(filter = "report-(readiness|snapshots)")` — 218 PASS, 0 FAIL, 0 WARN, 0 SKIP.
- **Suite completa:** el mantenedor ejecutó `devtools::test()` en R 4.6.0 (2026-04-24 ucrt): 3.826 PASS, 0 FAIL, 0 WARN, 0 SKIP; duración 545,4 s. Incluye report-readiness (138), report-snapshots (80), report-template (30) y report-results (653). Los mensajes `Quitting from ... [setup]` aparecieron durante pruebas de escenarios de error y no se contabilizaron como fallos/advertencias. Esta evidencia confirma la suite automatizada en esa máquina y ejecución; no demuestra validez científica externa ni equivale a `R CMD check`.
- **Snapshot temporal:** la comprobación posterior a los tests indicó que `report-snapshots.new.md` ya no existe. No requiere limpieza. El directorio no versionado `prueba_mano/` queda fuera de esta tarea y sin cambios.
- **Diagnóstico Rtools — una máquina todavía sin identificar:** R 4.6.0; `C:/rtools45` no existe; no se encuentran `make`, `gcc` ni `g++`; `RTOOLS45_HOME` está vacío; el `PATH` conserva dos entradas que apuntan a `c:\\rtools45`. Esto confirma que la instalación no está presente en esa ubicación y que hay referencias residuales en PATH; no determina si existe otra instalación en otra ruta. No se instaló ni modificó nada.
- **Segunda máquina:** pendiente de ejecutar el mismo diagnóstico. El usuario indicó que trabaja en dos máquinas; no generalizar el resultado de una a la otra.
- **R CMD check:** no se ha completado ni aportado su resultado. El problema de toolchain se mantiene separado de la suite de tests, que sí pasó.
- **Estado M3.5:** continúa como única tarea ACTIVE. La verificación de render bilingüe de readiness con el mismo ejemplo sintético/configuración, especialmente D1, D3 y terminología, sigue pendiente según ROADMAP y §73 de `docs/report-review-notes.md`. El éxito de `devtools::test()` no sustituye ese render ni cierra M3.5.
- **No realizado:** no se ejecutó `devtools::check()` completo; no se instaló Rtools; no se alteró PATH; no se re-renderizaron informes; no se modificaron métodos, cálculos, API, contratos o adaptadores; no se solicitaron ni transfirieron microdatos; `main` no se modificó.

### 49.1 Única próxima acción

Retomar la tarea activa M3.5: sincronizar localmente el nuevo checkpoint mediante fast-forward solo si el árbol está limpio (primero inspeccionar `git status --short --branch`), y después renderizar readiness en inglés y español con el mismo ejemplo sintético/configuración para verificar D1, D3 y la terminología actualizada. No repetir la suite completa, que ya pasó en esta máquina, salvo que cambie código/dependencias/entorno o aparezca una razón concreta. El diagnóstico Rtools de la segunda máquina queda como asunto de entorno pendiente y no debe desplazar la tarea activa sin decisión del mantenedor.


## 50. Checkpoint — M3.5, preparación de render bilingüe y desvío de instalación (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto verificado:** `ec9bec45ba2eb20b85c1a70949ce5bec841a9cbd`. La comparación de ese SHA con `desarrollo-v0.1` devolvió `identical`, cero commits por delante/detrás y ningún archivo cambiado. La rama existe; no se modificó `main`.
- **Tarea activa:** M3.5. La verificación local del render de readiness en inglés y español, con el mismo ejemplo sintético/configuración, sigue pendiente. No avanzar a otro ítem editorial hasta cerrar esta verificación.

### 50.1 Preparación local confirmada por el mantenedor

En RStudio, desde `D:/repos/hcesfort`:

- `getwd()` devolvió `D:/repos/hcesfort`.
- `devtools::load_all(".", quiet = TRUE)` terminó sin error.
- `system.file("report", package = "hcesfort")` devolvió `D:/repos/hcesfort/inst/report`.
- Quarto está disponible en `C:\\Program Files\\Quarto\\bin\\quarto.exe`, versión `1.7.32`.
- Las dos plantillas temporales, creadas fuera del repositorio mediante `use_report_template()`, contienen los mismos 18 archivos, incluidos `readiness.qmd`, auxiliares R, CSV y CSS.
- Los hashes de los archivos comunes coinciden entre idiomas: `_inputs.R` MD5 `19588f9d54e3debdeebc8010196c0d62`; `_chain.R` MD5 `0bf43c787eccd333fd3c26853d634d89`.

### 50.2 Hallazgo sobre el proceso R independiente

Antes de la instalación accidental, un proceso `Rscript.exe` independiente resolvía `hcesfort` desde `C:/Users/maicel/AppData/Local/R/win-library/4.6/hcesfort`, versión `0.0.0.9000`, mientras que la sesión interactiva con `devtools::load_all()` resolvía el checkout `D:/repos/hcesfort`. Por tanto, no era seguro asumir que Quarto cargaría el checkout.

Se intentó `devtools::install(".", lib = tmp_lib, ...)`, pero la versión instalada de devtools rechazó `lib` como argumento no utilizado. Después se ejecutó `R CMD INSTALL` pasando `"--library"` y la ruta como argumentos separados. **Ese comando estaba mal formado**: R informó `unknown option '--library'` e `invalid package` para la ruta temporal. Aunque el código de salida fue 0, la salida muestra explícitamente que el paquete se instaló en la biblioteca habitual `C:/Users/maicel/AppData/Local/R/win-library/4.6`, no en `tmp_lib`.

La comprobación posterior mostró que `tmp_lib` está vacío y que `find.package("hcesfort")` en la sesión interactiva sigue devolviendo `D:/repos/hcesfort` (por el contexto de `load_all()`). **No se ha vuelto a comprobar el proceso R independiente después de esa instalación**. La instalación habitual pudo haber sido reemplazada por el paquete del checkout, pero la identidad efectiva no se ha verificado. No borrar, reparar ni reinstalar nada sin comprobar primero el estado.

### 50.3 Estado de ejecución y límites

- **Confirmado:** las plantillas temporales EN/ES tienen el mismo inventario y los mismos hashes para `_inputs.R` y `_chain.R`; RStudio carga el checkout; Quarto 1.7.32 está disponible.
- **Confirmado:** el intento de instalación temporal no alcanzó `tmp_lib`; la biblioteca temporal quedó vacía.
- **Documentado por la salida, pendiente de verificación independiente:** `R CMD INSTALL` instaló `hcesfort 0.0.0.9000` en la biblioteca habitual. No se comparó el contenido instalado con el checkout.
- **Pendiente:** verificar el proceso R independiente después de la instalación; establecer un mecanismo realmente aislado para que Quarto use el checkout; renderizar readiness EN/ES con los mismos inputs/configuración; revisar D1, D3, terminología, ubicación, legibilidad y equivalencia semántica.
- **No realizado:** no se ejecutó `quarto render`; no se modificaron archivos versionados durante esta preparación; no se ejecutaron tests nuevos ni se repitió la suite completa; no se accedió ni transfirió microdatos; no se re-renderizaron informes ENGIH.
- **Riesgo acotado:** la biblioteca habitual del usuario fue modificada por la instalación no aislada. No se conoce todavía si el contenido resultante difiere de lo que ya había instalado; no hacer limpieza ni rollback automático.

### 50.4 Única próxima acción

En una nueva sesión, recuperar de nuevo los documentos operativos y verificar el estado local con `git status --short --branch`, `git rev-parse HEAD` y `git rev-parse origin/desarrollo-v0.1`. No repetir instalaciones a ciegas. Primero ejecutar un `Rscript.exe` independiente para comprobar la ruta y versión resueltas después de la instalación accidental. Luego decidir si basta una comprobación de identidad del paquete instalado o si se requiere instalar desde el checkout en una biblioteca temporal usando la sintaxis correcta de un único argumento `--library=<ruta>`. Solo cuando Quarto use de forma demostrable el código del checkout, renderizar las dos copias temporales existentes o recrearlas si la sesión temporal terminó. Mantener el render fuera del repositorio y no tocar plantillas activas.



## 51. Checkpoint — cierre de verificación bilingüe D1/D3 y continuidad M3.5 (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto antes de este checkpoint:** `8e45f104a50eaca5fcccb177d2789d5ecef8e845`; rama confirmada por metadatos de GitHub. Este checkpoint documental se añade después de registrar la evidencia temática en `docs/report-review-notes.md` §74. El estado local del mantenedor no se ha vuelto a verificar.
- **Tarea activa:** M3.5. D1/D3 — explicación de «habilitadas»/“enabled” y control de dominios pequeños — queda verificado y cerrado como ítem de implementación editorial.
- **Ejecución aportada por el mantenedor:** instalación aislada de HCESfort `0.0.0.9000`; Quarto `1.7.32`; hashes EN/ES coincidentes para `_inputs.R` y `_chain.R`; ambos renders de readiness terminaron con código 0 y el proceso R global también terminó con código 0.
- **Revisión del contenido:** los HTML inglés y español aportados presentan estructura y valores coincidentes en D1/D3/D3.1; las explicaciones conservan el mismo alcance semántico y las advertencias correspondientes. Evidencia detallada en `docs/report-review-notes.md` §74.
- **Inspección visual:** el mantenedor revisó ambas versiones y comunicó «todo luce bien». La ubicación y legibilidad quedan confirmadas por esa inspección del mantenedor; no se afirma una inspección independiente del navegador por esta sesión.
- **Clasificación:** render EN/ES — **Confirmado**; paridad estructural/numérica y equivalencia semántica D1/D3/D3.1 — **Confirmado en los HTML inspeccionados**; presentación visual — **Confirmada por el mantenedor**; equivalencia numérica con informes ENGIH — **No aplicable/no demostrada por el ejemplo sintético**; validación científica externa — **No establecida**.
- **Límites:** no se modificaron código del core, métodos, cálculos, API, contratos, adaptadores, configuración o datos; no se re-renderizaron informes ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.
- **Estado de M3.5:** sigue siendo la única tarea ACTIVE. M3.6 permanece PENDING y M2.2 PAUSED bajo D-012. El cierre de D1/D3 no completa M3.5 ni autoriza cambios adicionales.
- **Única próxima acción:** continuar con D2, preparar la formulación española equivalente a la orientación inglesa aceptada en `docs/report-review-notes.md` §69 y proponer su ubicación en readiness. No cambiar funciones AFE, cálculos, contratos, recursos ni plantillas; presentar primero la propuesta al mantenedor.

## 52. Checkpoint — cierre visual D1/D3 y traspaso a D2 (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto de partida:** `eaf85ca6be3f6ab37a879fe38077f75e17e05a5c`, verificado mediante metadatos de la rama. El commit actualiza la prioridad de M3.5 tras cerrar D1/D3. La rama aparece sin protección; se mantienen las salvaguardas manuales de D-009. El estado local del mantenedor no se ha verificado en este checkpoint.
- **Tarea activa:** M3.5. El ítem D1/D3 queda cerrado; M3.5 continúa ACTIVE y M3.6 sigue PENDING. M2.2 permanece PAUSED bajo D-012.
- **Evidencia temática:** `docs/report-review-notes.md` §74 registra la ejecución de los renders sintéticos EN/ES con el mismo ejemplo/configuración, códigos de salida 0, coincidencia de hashes de `_inputs.R` y `_chain.R`, revisión estructural/semántica de D1/D3/D3.1 y límites de la comprobación. El mantenedor confirmó visualmente: «todo luce bien». Esta última evidencia se atribuye al mantenedor; no se afirma inspección directa del navegador por esta sesión.
- **Resultado:** gate D1/D3 cerrado. No se reabre su deliberación ni se repite el render para duplicar la ejecución. El cierre no equivale a aceptación global de los informes, reproducción de cifras ENGIH ni validación científica externa.
- **Siguiente ítem según ROADMAP:** D2. Preparar la formulación española equivalente a la orientación inglesa ya aceptada en `docs/report-review-notes.md` §69 y proponer una ubicación concreta en readiness. Presentar la propuesta al mantenedor antes de editar. No cambiar `make_afe()`, `adult_equivalents()`, cálculos, contratos, código, fuentes Quarto o recursos lingüísticos sin autorización específica.
- **Alcance excluido:** no reabrir D1/D3; no avanzar a M3.6 ni reanudar M2.2; no modificar métodos, cálculos, API, contratos, adaptadores, informes o datos; no solicitar ni transferir microdatos; no modificar `main`.
- **Clasificación:** renders EN/ES y paridad revisada D1/D3/D3.1 — **Confirmado** según salida y HTML aportados; legibilidad/ubicación visual — **Confirmado por inspección del mantenedor**; equivalencia numérica con informes ENGIH reales y validez científica externa — **No determinable**; siguiente propuesta D2 — **Pendiente**.
- **Sincronización local:** no verificada en este checkpoint. Antes de trabajo local, inspeccionar `git status --short --branch` y HEAD; no sobrescribir archivos locales ni sincronizar si el árbol no está limpio.

### 52.1 Única próxima acción

En la siguiente sesión, recuperar los documentos operativos desde `desarrollo-v0.1`, verificar HEAD y continuar M3.5 con una propuesta bilingüe para D2: redactar la versión española equivalente a la nota inglesa aceptada en §69 y recomendar su ubicación en readiness, sin editar todavía ningún archivo.


## 53. Checkpoint — implementación editorial D2 y traspaso a verificación (2026-12-20)

- **Repositorio/rama:** `maicel1978/hcesfort`, `desarrollo-v0.1`.
- **HEAD remoto de partida:** `e194532d3eb857c10426ec9b0c37bd18f7f6fdac`; la comparación inicial confirmó que la rama estaba idéntica a ese checkpoint (0 commits por delante y 0 por detrás). Los cambios de este checkpoint se realizaron secuencialmente en la rama de trabajo. El estado local del mantenedor sigue sin verificarse.
- **Autorización:** el mantenedor aceptó la nota bilingüe propuesta para D2 y autorizó continuar hasta completar el trabajo correspondiente y documentarlo.
- **Archivos modificados:** `inst/report/en/readiness.qmd` y `inst/report/es/readiness.qmd`. Se añadió la nota AFE inmediatamente después de D2. Se separó el bloque de impresión D2 del bloque de `ready`/`knit_exit()` para que la nota se muestre antes de la salida temprana, incluso cuando el informe no está listo. El control de salida temprana conserva su condición y mensaje.
- **Commits de archivos:** inglés `99168e64019ff033370a0cb910d6528cbd91cbce`; español `372f23f7fa9b56ca4b922c6a715f6e03901a68e6`. La secuencia de escritura fue serial; no hubo ediciones concurrentes.
- **Evidencia temática:** `docs/report-review-notes.md` §75 registra el texto implementado, su alcance, exclusiones y clasificación.
- **Documentación operativa:** `ROADMAP.md` mantiene M3.5 como única tarea ACTIVE y actualiza D2 a implementado con verificación pendiente; D9/D10 queda como siguiente asunto solo después del gate D2. Este handoff registra el checkpoint actual.
- **Clasificación:** presencia y ubicación del texto en las dos fuentes, y separación del bloque de salida temprana — **Confirmado por inspección del contenido remoto**; fundamento de las alternativas AFE — **Documentado, no verificado en ejecución en esta sesión**, según §69; render bilingüe, visibilidad en escenario no-ready y revisión visual — **Pendiente**; efecto numérico de activar `meal_share` — **No determinable**.
- **No realizado:** no se modificaron funciones AFE, código del core, cálculos, métodos, API, contratos, adaptadores, recursos lingüísticos, inventario D2, plantillas compartidas, datos o informes ENGIH; no se ejecutaron R, tests ni Quarto; no se solicitaron ni transfirieron microdatos; `main` no se modificó.

### 53.1 Única próxima acción

Verificar las dos fuentes readiness QMD tras sincronizar el checkout local y ejecutar, bajo control del mantenedor, el render sintético EN/ES con la misma configuración para comprobar la nota en los escenarios ready y not-ready; revisar equivalencia semántica y legibilidad, y que D3 siga apareciendo solo cuando corresponda. No reabrir D1/D3, no re-renderizar informes ENGIH y no comenzar D9/D10 hasta cerrar este gate.
