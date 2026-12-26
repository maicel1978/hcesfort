# Document-authority map — HCESfort

**Created:** 2026-12-16  
**Repository:** `maicel1978/hcesfort`  
**Branch:** `desarrollo-v0.1`  
**Purpose:** identify which records govern current work, which describe technical intent, which preserve historical evidence, and which must not be mistaken for current instructions.

This is a classification document, not a blanket approval of old designs and not a rewrite of the source documents. Where status or authority is ambiguous, the ambiguity is preserved for M1.2.

## 1. Authority hierarchy

| Level | Source | Authority and use |
|---|---|---|
| 1 | Current package code, tests, metadata and Git history | Establish what is actually implemented and what has been executed. A document cannot override implementation evidence. |
| 2 | `AGENTS.md` | Binding cross-provider collaboration, safety, scope, evidence and validation contract. |
| 3 | `ROADMAP.md` | Operational scope, milestone status and the single active task. |
| 4 | `DECISIONS.md` | Maintainer-approved decisions and constraints. An unresolved item remains unresolved even if a design recommends an option. |
| 5 | `docs/handoff.md` | Current continuity state, verified evidence, blockers and exact next action. |
| 6 | Current technical specifications and design records | Explain intended contracts and rationale; authority depends on explicit approval and consistency with code and decisions. |
| 7 | Reviews, improvement registers and historical roadmaps | Preserve findings, proposals, responses and past work. Not operational task queues unless explicitly reactivated in `ROADMAP.md`. |
| 8 | Provider/model-specific instructions | Useful workflow advice only; subordinate to the levels above. |

## 2. Operational documents

| Document | Classification | Current use |
|---|---|---|
| `START-HERE.md` | Entry point | Required reading order, continuation prompt, branch limits and session continuity. |
| `AGENTS.md` | Binding collaboration contract | Governs every AI-assisted session, regardless of provider. |
| `ROADMAP.md` | Living operational roadmap | Sole authority for active milestone/task and v0.1.0 scope. |
| `DECISIONS.md` | Decision log | Records approved decisions and explicit unresolved boundaries; not a task list. |
| `docs/handoff.md` | Live handoff | Latest verified state and one next action. It is replaceable current state, not an accumulating diary. |

## 3. Technical and design records

| Document or group | Classification | Caution / treatment |
|---|---|---|
| `docs/specification.md` | Technical specification draft, labelled v0.2 | Explicitly a draft. Reconcile against current code and approved decisions before treating any item as a definitive v0.1 contract. |
| `docs/design-12e5.md` | Design record for task 12e.5 | Header still says “waiting for approval”; `docs/improvements.md` records approval of nine decisions on 2026-11-15 and the historical roadmap marks implementation complete. M1.2 must reconcile whether the approval applies to the complete design and whether the header is stale. |
| `docs/design-adapter-engih.md` | ENGIH adapter design record | Header still says “waiting for approval”; `docs/improvements.md` records eight decisions on 2026-11-16 and the historical roadmap records implementation work. M1.2 must reconcile exact approval scope; do not infer blanket approval from implementation history. |
| `docs/design-reports-v2.md`, `docs/design-reports-v3.md` | Report design history | Compare against current report implementation, tests and later decisions. Do not treat every historical design detail as a current requirement. |
| `docs/report-requirements-v1.md`, `docs/report-requirements-v2.md` | Versioned report requirements | Historical requirements for successive report iterations. Determine which remain represented in current templates/tests before reactivation. |
| `docs/design-report-template.md`, `docs/design-task*.md`, `docs/design-food-group-shares.md` | Topic/task design records | Technical rationale and decisions for their respective work. Current applicability must be established against code and `DECISIONS.md`. |
| `docs/adapter-design-brief.md` | Adapter design brief | Input to the ENGIH adapter design, not an independent operational contract. |
| `docs/analysis-map.md` | Existing analysis/project map | Distinct from this authority map. Preserve and consult it for its own purpose; do not create a competing analysis map. |
| `README.md`, `DESCRIPTION`, `NEWS.md` | User-facing package documentation and metadata | Describe package purpose, version and changes. They do not govern collaboration or task priority; reconcile against actual public API and release scope later. |

## 4. Reviews, proposal registers and historical records

| Document or group | Classification | Caution / treatment |
|---|---|---|
| `docs/improvements.md` | Historical proposal and decision register | Large, heterogeneous record of proposals, maintainer responses and implementation status. Use targeted IDs and sections; do not treat every open/low item as current work. |
| `docs/review-*.md`, `docs/design-review-v0.1.md` | Review evidence | Preserve reviewer findings and responses. A finding is not automatically a defect in current code; verify its status and current relevance. |
| `docs/erratum-engih2018.md` | Historical/source-correction record | Do not assume it is approved for publication or that upstream corrections were submitted. |
| `docs/roadmap.md` | Historical roadmap | Preserve as project history. It is not the operational roadmap; use `ROADMAP.md` for current status and priorities. |
| `docs/archive/*` | Archived handoffs and records | Historical context only. Never use an archived handoff as the current state when `docs/handoff.md` exists. |
| `docs/feedback/*` | External/reviewer feedback records | Evidence to consider when relevant; not direct authorization to change scope. |

## 5. Provider- and model-specific instructions

| Document | Classification | Governing rule |
|---|---|---|
| `CLAUDE.md` | Claude-specific workflow instructions | Retain useful project-specific quality rules, but `AGENTS.md` takes precedence. Resolve any material conflict rather than silently following the provider-specific file. |
| `docs/model-routing.md` | Historical model-selection and handoff guidance | Advisory only. Model availability and product names change; it cannot override the active roadmap, this contract or maintainer decisions. |

## 6. Implementation and verification evidence

- The package source under `R/`, exported help and `NAMESPACE` establish the current implementation and public surface.
- `tests/testthat/`, fixtures, snapshots and test helpers establish what automated checks exercise. A passing test is evidence of the tested property, not by itself independent scientific validation.
- `DESCRIPTION`, `renv.lock` (if present), CI workflows and GitHub Actions runs establish declared dependencies and recorded automation state; inspect the relevant commit/run before claiming current CI status.
- Report entry points, builders, Quarto templates under `inst/report/` and report tests together establish the implemented report pipeline. Design documents alone do not prove a report currently renders.
- Survey-specific parsing, labels, dictionaries and upstream variable construction belong to adapters/source owners unless a demonstrated core contract requires otherwise (D-006 and D-007).

## 7. Known authority conflicts to resolve in M1.2

1. **Design approval headers vs decision register:** `docs/design-12e5.md` and `docs/design-adapter-engih.md` retain “waiting for approval” headers despite later approval records in `docs/improvements.md` and implementation entries in the historical roadmap. Reconcile the exact approval scope and whether headers are stale; do not edit the source designs until the evidence is clear.
2. **Historical vs operational roadmap:** `docs/roadmap.md` contains many historical checkboxes and future-version items. Only `ROADMAP.md` determines current task status. Identify any material conflict, but do not import the old queue wholesale.
3. **Draft specification vs implementation:** `docs/specification.md` is labelled v0.2 draft. Compare material v0.1 contracts with code, tests and approved decisions before relying on it.
4. **Provider instructions vs cross-provider contract:** `CLAUDE.md` and `docs/model-routing.md` contain provider/model assumptions. Keep only compatible guidance; `AGENTS.md` governs.
5. **Proposal register status heterogeneity:** `docs/improvements.md` mixes accepted, resolved, done, low-priority, pending and historical items. Reconcile only material items tied to the v0.1.0 scope; do not turn every open proposal into a task.

## 8. Scope boundary

This map classifies documents; it does not:
- approve an unapproved design or methodological choice;
- establish that all historical tasks were completed correctly;
- validate numerical results, scientific assumptions, real-data reports or external acceptance;
- authorize package-code changes during M1;
- delete, archive or rewrite historical records.

**Next:** M1.2 — create a concise discrepancy register from the five conflicts above, with source evidence, impact on v0.1.0, and a proposed treatment for maintainer review.
