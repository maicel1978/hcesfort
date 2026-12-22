# Index of the maps and registers

**One question, one document.** This project has ten records that answer
questions about itself. This file says which one to open for which question, and
adds the two lookups that none of them renders: the 51 exports and the 27
exhibits, each on one row.

Written 2026-12-21. It is an **index**: it adds no status, no finding and no
evidence of its own. When it disagrees with the document it points at, the
document is right.

**Why it exists.** On 2026-12-16 the project built one map per question: M1.2
discrepancies, M1.3 architecture, M1.4 tests, M1.5 report pipeline, M1.6 material
claims. `docs/document-authority-map.md` classifies documents by authority but
predates most of them and does not list them. Nothing says "these are the maps,
and this is the question each one answers", so a session that lands blind reads
one of them, or none, and concludes that no map exists.

---

## 1. The eleven records

| The question | Open | Task | Date | What state it is in |
|---|---|---|---|---|
| Which document governs, and which ones must not be read as instructions? | `docs/document-authority-map.md` | M1.x | 2026-12-16 | Authority hierarchy, 8 levels; five conflicts to reconcile |
| Which records contradict each other? | `docs/discrepancy-register.md` | M1.2 | 2026-12-16 | DOC-001 … DOC-008, eight entries |
| What is actually implemented, and how does the data flow? | `docs/technical-architecture-map.md` | M1.3 | source revision `1de8119` | Public API by responsibility, schema engine, audit carrier, ten-step flow |
| What do the tests establish? | `docs/test-evidence-map.md` | M1.4 | 2026-12-16 | Evidence by functional area; what a passing test does and does not prove |
| How is a report built? | `docs/report-pipeline-map.md` | M1.5 | 2026-12-16 | Both pipelines, `exhibits.csv`, exhibit mechanism, test correspondence |
| Which claims are established and which are not? | `docs/material-evidence-register.md` | M1.6 | 2026-12-16 | MR-01 … MR-10 with confirmed / pending / documented-not-verified |
| Where did each step of the original ENGIH analysis go? | `docs/analysis-map.md` | roadmap 0 | 2026-11, 495 lines | 35 script steps → package function; methodological decisions; open points |
| What is the state of the project and the next action? | `docs/handoff.md` **§0** | checkpoint | 2026-12-21 | The authoritative checkpoint; supersedes every older section |
| What is the plan, and what has been decided? | `ROADMAP.md` + `DECISIONS.md` | — | rolling | M0–M5 with a status vocabulary; D-001 … D-015 |
| How do the four repositories fit, and which of them is dead? | `docs/recovery-map.md` | E1 | 2026-12-21 | F0–F5 ↔ M0–M5, the eight handoff items, the broken continuation prompt |
| How should one task be worked, and why was this option chosen? | `docs/task-template.md` | — | 2026-12-21 | The nine fields of a working record, and when not to write one |

Two reading conventions that follow from the above, and that a new session gets
wrong by default:

- **§0 of the handoff wins.** Not the authority map, not the roadmap narrative,
  not a review. If two documents disagree, §0 decides and the other is stale.
- **The two reports are complementary, not chained.** `readiness.qmd` does not
  produce an input for `results.qmd`: both load `_inputs.R` and run `_chain.R`
  and each recomputes the chain from the same tables (MR-02). Any diagram that
  draws an arrow from one report into the other is false. They must be rendered
  from the same working copy, with the same inputs, or their numbers will not
  agree.

---

## 2. What none of the ten covers

The maps are not the gap. These four are, and none of them is a missing document:

1. **References present, truth verified [closed 2026-12-22].** Six of 58 pages carry a
   `\references` section (13 entries citing 8 documents, every document of
   `data-raw/SOURCES.md`); 6 `@references` blocks live in `R/`. **Folded from
   review sheet §10 the day it closed:** the agent opened all eight documents,
   the maintainer approved all 34 checked rows and nine fix points, the fixes
   were applied and the help regenerated (`65558d8`), and his A3 evidence plus
   the deliberate-change test passed — each entry now agrees with its source.
   Count them with §7 below.
2. **Three vignette materials were announced and one is tracked.** MR-07 records
   it: the maintainer referred to two materials related to the reports and one
   methodological, and only `vignettes/getting-started.Rmd` is in the tree.
   Designing a vignette structure before locating the other two would repeat the
   mistake of inventing a taxonomy the maintainer already has in his head.
3. **No navigable API.** There is no `_pkgdown.yml`, although `.Rbuildignore`
   already anticipates it. Fifty-eight pages are a list, not a structure.
4. **No render from real data since the template changed.** This is the one that
   matters and the one no document can supply: it is evidence, and it needs the
   maintainer's machine (`docs/handoff.md` §0, single next action).

---

## 3. Annex A — the 51 exports

The only place where all 51 are enumerated. Grouped by the order in which the
work happens, not by file. Every export has an `.Rd` page; 49 of 51 run an
example (`audit_log()` and `restore_audit()` do not).

### Declare the inputs (5)

| Export | File | What it answers |
|---|---|---|
| `hces_schema()` | `schema-standard.R` | Which columns must `households`, `members` and `acquisitions` have, and of which type? |
| `nutrient_registry()` | `nutrients.R` | Which nutrients does this analysis use, in which units? |
| `as_hces_design()` | `design.R` | Which survey design do these households imply? |
| `read_labels()` | `labels.R` | How are the survey's codes turned into words? |
| `label_codes()` | `labels.R` | Apply that label table to a table. |

### Validate the inputs (13)

| Export | File | What it answers |
|---|---|---|
| `validate_households()` | `validate-standard.R` | Is the household table usable? |
| `validate_members()` | `validate-standard.R` | Is the member table usable? |
| `validate_acquisitions()` | `validate-standard.R` | Is the acquisition table usable? |
| `validate_survey()` | `validate-survey.R` | Do the three tables agree with each other? |
| `validate_composition()` | `validate-nutrient-tables.R` | Is the food composition table usable? |
| `validate_enrichment()` | `validate-nutrient-tables.R` | Are the enrichment rules usable? |
| `validate_scenarios()` | `validate-nutrient-tables.R` | Are the scenarios usable? |
| `validate_crosswalk()` | `validate-user.R` | Is the food crosswalk usable? |
| `validate_unit_factors()` | `validate-user.R` | Are the unit conversions usable? |
| `validate_vehicles()` | `validate-user.R` | Is the vehicle table usable? |
| `validate_food_groups()` | `validate-food-groups.R` | Is the grouping of survey foods usable? |
| `check_crosswalk()` | `check-crosswalk.R` | How good is the crosswalk, quality by quality? |
| `audit_record()` | `audit-summary.R` | Record a step performed outside the package (adapter hook). |

### Link the acquisitions to composition (5)

| Export | File | What it answers |
|---|---|---|
| `link_composition()` | `composition.R` | How many records reach a nutrient, and through which route? |
| `linkage_ladder()` | `linkage-ladder.R` | How far down the ladder do the included records get? |
| `fill_composition()` | `composition-fill.R` | Which gaps may be filled, with which rule, and how many were? |
| `unfortified_baseline()` | `baseline.R` | What does the composition table give before fortification? |
| `convert_units()` | `units.R` | How are acquired quantities turned into grams? |

### Consumption and coverage (8)

| Export | File | What it answers |
|---|---|---|
| `adult_equivalents()` | `afe.R` | What is one household, in adult female equivalents? |
| `apparent_intake()` | `intake.R` | How much of each nutrient does one adult female equivalent get? |
| `nutrient_density()` | `intake-derived.R` | How much nutrient per 1,000 kcal? |
| `food_group_intake()` | `food-group-intake.R` | The same intake, split by food group. |
| `food_group_shares()` | `food-group-shares.R` | What share of the intake does each food group carry? |
| `vehicle_coverage()` | `vehicle-use.R` | Who acquires a fortification vehicle, and how much? |
| `estimate_households()` | `estimate.R` | Proportions, means and medians with their design. |
| `estimate_unlinked()` | `estimate-unlinked.R` | What share of records is not linked, on the design? |

### Inadequacy (3)

| Export | File | What it answers |
|---|---|---|
| `inadequacy()` | `inadequacy.R` | How many households fall below the requirement? |
| `above_ul()` | `above-ul.R` | How many exceed the tolerable upper level? |
| `reference_energy()` | `reference-helpers.R` | What energy does the reference person need? |

### Scenarios (3)

| Export | File | What it answers |
|---|---|---|
| `apply_scenario()` | `scenario.R` | What happens to the intake under one fortification scenario? |
| `estimate_difference()` | `estimate-difference.R` | Is the change between two scenarios distinguishable from zero? |
| `flag_precision()` | `estimate-difference.R` | Is the estimate precise enough to be reported? |

### Diagnostics: work queues and the verdict (13)

| Export | File | What it answers |
|---|---|---|
| `readiness_inventory()` | `readiness-inventory.R` | Which variables and tables does this survey supply? |
| `readiness_checks()` | `readiness-checks.R` | Are the minimum quantity and quality met, against which thresholds? |
| `readiness_verdict()` | `readiness-verdict.R` | Which sections can this data support? |
| `missing_values()` | `missing-values.R` | Which foods lack a composition value, nutrient by nutrient? |
| `unmatched_foods()` | `unmatched.R` | Which foods have no crosswalk row? |
| `flag_outliers()` | `outliers.R` | Which acquired quantities are outlying? |
| `flag_energy_plausibility()` | `intake-derived.R` | Which households report an implausible energy intake? |
| `flag_presentation()` | `flag-presentation.R` | Does an estimate meet the NCHS presentation standards? |
| `read_decisions()` | `labels-checks.R` | Which decisions were taken with the data, in what order? |
| `audit_log()` | `audit.R` | What did each step receive, exclude, flag or fill? |
| `audit_summary()` | `audit-summary.R` | The same log, summarised for reading. |
| `restore_audit()` | `hces-tbl.R` | Put the log back on a table that lost it. |
| `who2009_levels()` | `reference-helpers.R` | Which WHO 2009 wheat flour levels apply to an availability? |

### The report itself (1)

| Export | File | What it answers |
|---|---|---|
| `use_report_template()` | `report-template.R` | Copy the country report template to a directory. |
**Totals: 5 + 13 + 5 + 8 + 3 + 3 + 13 + 1 = 51.**

`technical-architecture-map.md` § 2 groups the same API in prose by
responsibility, and it is a good grouping; it is not an enumeration, and it lists
`convert_units()` twice. This annex is the enumeration; neither replaces the other.

---

## 4. Annex B — the 27 exhibits, and the code that draws each one

`exhibits.csv` holds the registry; `inst/report/_exhibits.R` resolves a builder by
name; `report-pipeline-map.md` § 7 explains the mechanism. What none of the three
renders is this table, which is what an auditor asks for: *which function produced
the number I am reading?*

| Exhibit | Report | Section | Builder | Functions behind it |
|---|---|---|---|---|
| D1 | readiness | 1 Verdict | `verdict_matrix` | `readiness_verdict()` |
| D2 | readiness | 2 Variables | `variables_table` | `readiness_inventory()` |
| D3 | readiness | 3 Minimum quantity and quality | `checks_table` | `readiness_checks()` |
| D3.1 | readiness | 3 | `missing_table` | `missing_values()` |
| D4 | readiness | 4 Linkage ladder | `ladder_table` | `linkage_ladder()`, `link_composition()` |
| D5 | readiness | 5 Work queue | `queue_table` | `unmatched_foods()`, `missing_values()` |
| D6 | readiness | 6 Stopping rule and its cost | `queue_curve` | `estimate_unlinked()` |
| D7 | readiness | 6 | `stopping_table` | `estimate_unlinked()` |
| D8 | readiness | 6 | `unlinked_by_domain` | `estimate_unlinked()` |
| D9 | readiness | 7 Energy plausibility | `energy_histogram` | `flag_energy_plausibility()` |
| D10 | readiness | 8 Decisions taken with the data | `decisions_table` | `read_decisions()` |
| DA1 | readiness | Appendix | `inventory_table` | `readiness_inventory()` |
| R0 | results | Main findings | `findings_figure` | the four sections below |
| R1.1 | results | 1 Coverage of the fortification vehicles | `coverage_vehicle` | `vehicle_coverage()`, `estimate_households()` |
| R1.2 | results | 1 | `coverage_group` | `vehicle_coverage()`, `estimate_households()` |
| R1.3 | results | 1 | `quantity_vehicle` | `estimate_households()` |
| R1.4 | results | 1 | `no_vehicle_by_domain` | `vehicle_coverage()` |
| R2.1 | results | 2 Inadequate apparent intake | `risk_national` | `inadequacy()`, `apparent_intake()` |
| R2.2 | results | 2 | `risk_by_domain` | `inadequacy()`, `estimate_households()` |
| R3.1 | results | 3 Fortification scenarios | `scenario_table` | `apply_scenario()`, `unfortified_baseline()` |
| R3.2 | results | 3 | `effect_figure` | `estimate_difference()` |
| R3.3 | results | 3 | `above_ul_figure` | `above_ul()` |
| R3.4 | results | 3 | `effect_by_domain` | `estimate_difference()`, `estimate_households()` |
| R4.1 | results | 4 Contribution of each food group to apparent intake | `food_group_figure` | `food_group_shares()`, `food_group_intake()` |
| RT1 | results | Technical note | `requirements_table` | `ref_requirements` (printed as data) |
| RT2 | results | Technical note | `standard_table` | `ref_presentation_standard` |
| RT3 | results | Technical note | `iron_sensitivity` | `inadequacy(method = "iron_probability")` |

**Twenty of the 51 exports are not called by name in `inst/report/*.R`** — the
command in §7 prints them. Twelve are the validation layer that a user or an
adapter invokes (`validate_households()`, `validate_members()`,
`validate_acquisitions()`, `validate_survey()`, `validate_composition()`,
`validate_enrichment()`, `validate_scenarios()`, `validate_crosswalk()`,
`validate_unit_factors()`, `validate_vehicles()`, `validate_food_groups()`,
`check_crosswalk()`); `hces_schema()`, `audit_summary()` and
`use_report_template()` are called by the template's own path or by hand, not by
the report body; `inadequacy()` is called through `do.call()` and therefore does
not match a literal grep. The remaining four — `fill_composition()`,
`flag_precision()`, `nutrient_density()`, `who2009_levels()` — are API surface
that nothing in either report exercises, and the only place to see what they
return is the example on their page.

That count was wrong in the first draft of this file (it said four, from a partial
grep). The command of §7 produced twenty; the sentence was corrected before the
commit, which is the only reason to trust any number here.

---

## 5. Annex C — identifiers, and the one that collides

| Prefix | Belongs to | Home |
|---|---|---|
| `D-001 … D-015` | Durable decisions | `DECISIONS.md` |
| `D1 … D10`, `DA1` | Readiness exhibits | `inst/report/exhibits.csv` |
| `R0 … R4.1`, `RT1 … RT3` | Results exhibits | `inst/report/exhibits.csv` |
| `D1 … D7` | Design decisions of the report template | `docs/design-report-template.md` § 8 |
| `RV1 … RV16` | Findings of the report review | `docs/review-report-v3.md` § 3, § 5 |
| `DOC-001 … DOC-008` | Documentation discrepancies | `docs/discrepancy-register.md` |
| `MR-01 … MR-10` | Material claims and their evidence | `docs/material-evidence-register.md` |
| `A1 … A10` | Adapter design steps | `docs/adapter-design-brief.md` |
| `M0 … M5` | Milestones | `ROADMAP.md` |
| `E1 … E5` | Stages of the recovery | `docs/recovery-map.md` |

**The collision:** `D1…D7` are seven exhibits of the readiness report *and* seven
design decisions of the report template. `docs/design-reports-v3.md` line 156
already writes "D7, D8" meaning exhibits. A bare `D7` is therefore unreadable
without knowing which document wrote the sentence.

**Proposed, not applied:** cite the design decisions as `DT1…DT7` and leave the
exhibits alone, because the exhibits are printed in the report and a reader can
see them. It is a mechanical edit of one document, it changes no code, and the
home of the change is a new entry in `docs/discrepancy-register.md`, not this
file.

---

## 6. Two corrections found while writing this index

1. `docs/technical-architecture-map.md` § 2 lists `convert_units()` twice, once
   under food-data preparation and once at the end of the same bullet. Cosmetic,
   but it is the kind of thing that makes an auditor distrust a list.
2. The two reports are **not** a sequence (MR-02). If any diagram, vignette or
   handoff shows readiness feeding results, it is wrong and should be corrected
   where it stands.

---

## 7. How to verify every claim in this file

Nothing here is testimony if a command regenerates it. This block runs in Git
Bash from the repository root and prints the number each claim rests on; if a
number differs from what the tables above say, the tables are stale and this file
is wrong.

```bash
cd /d/repos/hcesfort
chk() { printf '%-34s %s\n' "$1" "$2"; }

chk "exports (Annex A)"          "$(grep -c '^export(' NAMESPACE)"                     # 51
chk "Rd pages"                   "$(ls man/*.Rd | wc -l)"                              # 58
chk "Rd without \value"          "$(grep -L '\\value' man/*.Rd | wc -l)"              # 12
chk "Rd without \examples"       "$(grep -L '\\examples' man/*.Rd | wc -l)"           # 5
chk "@references in R/"          "$(grep -h '@references' R/*.R | wc -l)"              # 6
chk "Rd pages with references"   "$(grep -l '\\references' man/*.Rd | wc -l)"         # 6
chk "exhibits"                   "$(( $(wc -l < inst/report/exhibits.csv) - 1 ))"      # 27
chk "vignettes"                  "$(ls vignettes/*.Rmd | wc -l)"                       # 1
chk "pkgdown site"               "$(ls _pkgdown.yml 2>/dev/null || echo absent)"       # absent
chk "D7 as design decision"      "$(grep -c '^[1-7]\. \*\*D7\.' docs/design-report-template.md)"  # 1
chk "D7 as exhibit"              "$(grep -c '^D7,' inst/report/exhibits.csv)"          # 1
chk "qmd that source _chain.R"   "$(grep -l 'source("_chain.R"' inst/report/en/*.qmd | wc -l)"  # 2
chk "maps and registers"         "$(ls docs/*map*.md docs/*register*.md 2>/dev/null | wc -l)"  # 9
```

The trailing comments are the expected value. If one differs, the table that
depends on it is stale and this file is wrong — which is the whole point of
writing them down.

`maps and registers` counts nine on this branch: `analysis-map`,
`document-authority-map`, `report-pipeline-map`, `technical-architecture-map`,
`test-evidence-map`, `recovery-map`, this index, `discrepancy-register` and
`material-evidence-register`. A lower number means a partial checkout, not a
missing document: the sandbox used to write this file was eleven files behind in
`docs/`, which is how the maps were missed the first time.

Four claims need their own command because they are lists, not counts:

```bash
# The two exports with no example (Annex A); the other three are not functions.
grep -L '\\examples' man/*.Rd

# The twenty exports no report script calls by name (Annex B). Note that
# `inadequacy()` appears here but is called through `do.call()`.
for f in $(grep '^export(' NAMESPACE | sed 's/export(\(.*\))/\1/'); do
  grep -q "\b$f(" inst/report/*.R || echo "$f"
done

# The collision of Annex C: D1..D7 as exhibits and as design decisions.
cut -d, -f1 inst/report/exhibits.csv | grep '^D[1-7]$' | tr '\n' ' '; echo
grep -n '^[1-7]\. \*\*D[1-7]\.' docs/design-report-template.md

# The two reports are not chained (MR-02): both load the chain, neither reads
# the other's output.
grep -n '_inputs\\.R\|_chain\\.R' inst/report/en/*.qmd
```

**What no command here establishes.** That the estimators are correct, that the
numbers in a rendered report are right, that the tests pass today, or that the
review findings were resolved. Those need R, a render, and CI — which is exactly
why §2 lists them as the real gaps and why the microdata render is the next
action.

---

## 8. Testimony, evidence, and what may be duplicated

The question that produced this file, in the maintainer's words: how do we know
that what a model wrote is true, and not inferred from the many documents produced
since? The answer is a classification, and it is worth writing down because every
session re-derives it badly.

| Kind | What it is | Examples here | Can it be wrong? |
|---|---|---|---|
| **Evidence** | What the code, the tests, the CI runs and the git history do | `R/`, `tests/`, `inst/report/`, the workflows, the commits | Only if it was never run, or run on another tree |
| **Document of record** | What a human decided and signed | `DECISIONS.md`, `ROADMAP.md` statuses, an approval in `docs/improvements.md` | Yes, about the world; no, about the decision |
| **Derived claim** | A number a command regenerates from the two above | the counts of §7, the tables of Annexes A and B | Yes, as soon as the tree moves |
| **Testimony** | What a model concluded from reading, without a command | every "the reports are complementary", every "this is the largest gap", most of `docs/` | Yes, and silently |

Everything under `docs/` is testimony or a derived claim: the M1.2–M1.6 maps were
written by an assistant from the tree at a stated revision, and so were the
recovery map and this index. That does not make them useless — a map written from
the source is far better than no map — but it means **a derived claim is only true
while its command still prints the same number**, and a testimony is only as good
as the reader's willingness to check it.

The rule that follows: **a document may paraphrase only what it cannot count.**
Names, identifiers, counts and file paths are safe. Conclusions must be pointing
to their home.

### What may be duplicated, and what may not

| Kind of duplication | Verdict | Why |
|---|---|---|
| **Replicated evidence** — the same number computed twice, by different means | **Keep it** | This is not redundancy, it is replication. Two independent counts that agree are the only defence against a model's arithmetic. The render protocol already works this way: the maintainer counts, the session counts, and a disagreement is the finding |
| **Duplicated state** — the same status stored in two places | **Remove it** | When one copy moves and the other does not, the stale one wins by being read. Today "M3.5 is active" lives in `ROADMAP.md`, `docs/handoff.md`, `docs/recovery-map.md` and the index; the defence is that §0 wins and the others point at it, not that they agree |
| **Duplicated narrative** — a document summarising another document's conclusions | **Do not write it** | It drifts, and it borrows authority it has not earned. This is what 1.1 MB of `docs/` mostly is, and it is why more prose made the project less transparent, not more |

**On pruning.** The old branches and `main` are the archive: nothing deleted from
`desarrollo-v0.1` is lost, and `git log` keeps every word. That makes pruning
safe in principle — but pruning is not the bottleneck and it is not free of risk,
so the order is: index first (done), then the doctrine above, then prune only what
contradicts §0, one file per commit, and never in the same commit as a change of
content.

---

## 9. What this index does not claim

- It does not say the code is correct, or that the estimators are the right ones
  for nutrition. Correctness is `tests/` and `docs/review-report-v3.md`; the
  estimators are M2, paused by D-012.
- It does not validate any number in either report. No render from real data has
  been compared with the previous one since the template changed.
- The grouping of Annex A is the analytical flow, not a package taxonomy. The
  files in `R/` are organised by kind of operation, and a regrouping would be a
  documentation change with no effect on behaviour.
- It does not replace § 0 of the handoff, the roadmap or the decisions. It is the
  index of them.
