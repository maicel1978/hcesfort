# Recovery map — how the project got here, and what is superseded

Read this when you resume the project after an interruption, or when two
documents seem to disagree. It does not replace `ROADMAP.md` (what is next)
or §0 of `docs/handoff.md` (what is true now): it explains how the pieces
fit together, which documents are out of date, and where the project stands
against the plan the previous adviser left on 2026-11-21.

It was written on 2026-12-21 by the reviewer of `inst/report/` after a
session in which four repositories and two planning schemes were found to be
in use at the same time. Nothing here is a new decision: it is a map of what
already exists.

## 1. The four repositories

| Repository | Role | Visibility | State on 2026-12-21 |
|---|---|---|---|
| `maicel1978/hcesfort` | the package | public | **live**. Branch `desarrollo-v0.1`; governance `START-HERE.md` → `AGENTS.md` → `ROADMAP.md` → `DECISIONS.md` → `docs/handoff.md` |
| `maicel1978/hcesfort-project` | coordination: plan, state, log | public | **superseded**, frozen on 2026-12-03; its notice points here |
| `maicel1978/hcesfort.engih2018` | adapter and ENGIH 2018 acceptance; reads the microdata through `ENGIH2018_DATA` | private | the only place where the reports run on real data; not executed in CI when the variable is absent |
| `maicel1978/analisis_ENGIH2018` | the original analysis | public | historical comparator. The raw survey files are excluded by name in its `.gitignore`; only aggregated control figures and public reference tables are published |

`hcesfort` is the source of truth for the package. `hcesfort-project` was the
source of truth until 2026-12-03: its `ESTADO_HCESFORT.md` describes a state
three weeks older than `docs/handoff.md`, and its `INICIO_NUEVA_SESION.md`
gives a different reading order. Both files now open with a notice that
sends the reader to `START-HERE.md`.

## 2. Two planning schemes, one project

| `hcesfort-project` (F) | `hcesfort` (M) | State |
|---|---|---|
| F0 — reconstruction and freeze of the state | M0 and M1 | done |
| F1 — close the ENGIH reproduction · F2 — independent scientific validation | **M2 — verify the scientific and computational core** | **paused by D-012 on 2026-12-16** |
| F3 — package quality and documentation | M3 (reports) and M4 (user-facing package) | M3 active, M4 pending |
| F4 — specialised review | M5 and the external review | pending |
| F5 — corrections and release | M5 — release-candidate gate | pending |

The two schemes agree; they use different names. The change of scheme on
2026-12-16 cancelled nothing.

## 3. The defect that kept the microdata render from happening

The microdata render — the two reports produced from the ENGIH 2018 data and
compared with the previous run — is the **first step of M2**.

From 2026-12-16 it is recorded instead as the last acceptance criterion of
M3.5, which belongs to a *paused* milestone. Read that way, it looks like
extra work on top of the report review rather than the next task of the
plan, and it was postponed through several sessions while editorial changes
were completed.

**Before starting any new editorial change, move it:** it is M2's first
deliverable, not M3.5's remaining gate.

## 4. What the 2026-11-21 handoff left, item by item

The last message of the previous adviser listed what remained after the
package had been validated and the original analysis corrected. Eight items,
crossed one by one against the live branch:

| Left on 2026-11-21 | Where it lives now | State |
|---|---|---|
| Core done; A1–A4 done | `R/`, untouched since (`git diff d6d319fe..HEAD -- R/` is empty) | confirmed by 1,021 report tests and 3,898 in the full suite, green on 2026-12-21 |
| Report rendered; the maintainer's reading pending | M3.5 and the ten visual checks of `docs/verification-branch.md` §8 | closed on 2026-12-21 |
| **The maintainer's manual check of households 1, 13 and 40** | `docs/handoff.md` §2, item 6: "remains pending and is not replaced by this report-review work" | **pending — the only defence that does not depend on an AI** |
| A script that renders in one step | `use_report_template()` plus `quarto_render()` | exists and is used by the procedure of `docs/verification-branch.md` §§16–20 |
| **The errata table, original against corrected** | `hcesfort-project/docs/SPEC-12C15-TABLA-ERRATAS.md` | **specification only; not implemented** |
| The English version | `inst/report/en/` | exists |
| **The map of the package, in Spanish** | — | **never done** |
| A log and a roadmap for the next adviser | `claude/bitacora-asesor.md` | **lost** — the file exists in no branch of any of the four repositories |

Five of the eight are done, two are pending, one is lost. The project did not
restart: it lost its map.

## 5. The continuation instruction that no longer works

The adviser's last message asked to paste:

> Eres el asesor de hcesfort (relevo del 21-11). Lee `claude/bitacora-asesor.md`
> y continúa desde «Siguiente».

That file was never pushed to any branch. Pasting that instruction sends a
new session looking for a document that does not exist, and then to a state
of 2026-11-21. The month that followed was reconstructed from the rendered
reports, which is why the work appeared to start from zero each time.

Use §7 instead.

## 6. Five stages from here

> **Superseded on 2026-12-23.** The order of work is the guide at the top of
> `ROADMAP.md` (`DECISIONS.md` D-018). These stages are kept as history.

Each stage closes with evidence, not with an opinion. Stages 3 to 5 cannot
start before stage 2, because everything after would rest on numbers that
have not been verified.

| Stage | What | Closes when |
|---|---|---|
| **E1 — Documentary coherence** (hours, free) | one entry point; `hcesfort-project` marked superseded; the map of the package; one ledger of statuses; this document | a new session, or the maintainer a month from now, finds the active task in five minutes |
| **E2 — Close the reports** (days) | CI green on `desarrollo-v0.1`; the microdata render; the verdict table on real data; and the render moved to M2 as its first task | the six counts, the verdict table and a clean render log |
| **E3 — M2: validation** (the maintainer's time with the data) | reproduce ENGIH 2018 stage by stage, and the manual check of households 1, 13 and 40 | the maintainer's figures and the package's agree, and the check is signed by the maintainer |
| **E4 — Presentable** (M4) | the errata table, the vignette, `@references`, a published reference site | an external expert can audit a method without the maintainer |
| **E5 — Hostile review and release** (M5) | external review; `R CMD check` 0/0/0 on the three systems; branch protection | findings closed and `main` protected |

## 7. The continuation instruction that works

Paste this in any session, with any model, today or in a year:

> Read `START-HERE.md` of `maicel1978/hcesfort`, branch `desarrollo-v0.1`,
> and follow the order it gives. Then §0 of `docs/handoff.md`, which
> supersedes everything older. Do not reopen work that §0 lists as closed.
> If a document and §0 disagree, §0 wins.

## 8. Rules that survive a change of model

1. **One door.** `START-HERE.md` of `hcesfort`, branch `desarrollo-v0.1`. Any
   other instruction file is superseded and says so.
2. **§0 of the handoff wins.** It is the hundred-line summary of what is
   true, and it states its own precedence over older sections.
3. **One fact, one home.** A finding or a decision is recorded once, with its
   status and its evidence; the other documents point at it instead of
   copying it. Five parallel registers are how a project acquires two
   versions of the same fact.
4. **No commit changes the state without touching §0.**
5. **Evidence or silence.** Every claim that a check passed carries a value
   and a place. "It works" is not evidence.

## 9. What this map does not claim

- It does not assert scientific validity of the package. That rests on the
  microdata render (E2) and on the maintainer's manual check (E3), and on
  nothing else.
- The coverage figure quoted elsewhere (99.36 %) is the last reported value,
  not a value produced by this session: no R was run to write this document.
- It does not assert that the private adapter is healthy. Its contents were
  not read; only its role and its visibility are known, from
  `hcesfort-project/ESTADO_HCESFORT.md`.
- It does not decide anything. It records what exists, what is superseded and
  what is next.
