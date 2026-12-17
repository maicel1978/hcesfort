# Discrepancy register — HCESfort documentation

**Started:** 2026-12-16  
**Branch:** `desarrollo-v0.1`  
**Roadmap task:** M1.2  
**Purpose:** record material conflicts, stale labels and ambiguous status across project records. This is a controlled reconciliation log, not a new task backlog.

## Status vocabulary

- **Confirmed:** the discrepancy is demonstrated by current repository documents or implementation evidence.
- **Resolved:** the conflicting records have been reconciled with an explicit, evidence-backed correction.
- **Open:** requires further comparison or a maintainer decision.
- **Not a discrepancy:** superficially different records have distinct purposes or a governing hierarchy already resolves the difference.

## Findings

| ID | Status | Issue | Evidence | Treatment |
|---|---|---|---|---|
| DOC-001 | Resolved | The approval header of the 12e.5 design said “waiting for approval” after the maintainer had approved its nine decisions. | `docs/design-12e5.md` section 7; `docs/improvements.md`, “Decisions (2026-11-15, design of 12e.5)”; `docs/roadmap.md`, task 12e.5. | Header corrected to approved. Preserve the nuance that R3-D1 and R3-D4 amend earlier R2 answers. No technical content changed. |
| DOC-002 | Resolved | The ENGIH adapter design header said “waiting for approval” after all eight decisions had been answered. | `docs/design-adapter-engih.md` section 9; `docs/improvements.md`, “Decisions (2026-11-16, design of the ENGIH adapter)”; `docs/roadmap.md`, A0. | Header corrected to approved. Explicitly retain that A-D2 differs from the recommendation; it is a decided alternative, not an unanswered item. No technical content changed. |
| DOC-003 | Not a discrepancy | `docs/roadmap.md` contains historical task checkboxes while `ROADMAP.md` governs current work. | `AGENTS.md` source-of-truth hierarchy; `ROADMAP.md` update rules; both roadmap files. | Authority hierarchy is explicit. Do not migrate the historical queue wholesale. Check only items materially relevant to v0.1.0. |
| DOC-004 | Not a discrepancy | `docs/specification.md` is labelled v0.2 draft, while the current release target is v0.1.0. | Specification title and its “Pending decisions” section; `ROADMAP.md` release objective. | Its draft status is explicit, not contradictory. It is not the definitive v0.1 contract. Reconcile individual material contracts against code and `DECISIONS.md` in later tasks. |
| DOC-005 | Not a discrepancy (bounded risk) | `docs/improvements.md` contains proposals and statuses from several historical stages. | The file is explicitly a historical proposal/decision register; `ROADMAP.md` says not to reactivate historical tasks automatically; `DECISIONS.md` is the approved-decision record. | Do not treat its open/low labels as an active queue. Consult only specific IDs when the current task or handoff requires them. No bulk reconciliation is justified. |
| DOC-006 | Resolved | `CLAUDE.md` directed agents to use the first open item in historical `docs/roadmap.md`; model-routing guidance could be read as a mandatory model gate. | `CLAUDE.md` read-before-work section; `docs/model-routing.md` session-start and switch rules; `AGENTS.md` and `ROADMAP.md` authority rules. | Updated `CLAUDE.md` to point to the operational documents and identify `docs/roadmap.md` as historical. Added an authority note to `docs/model-routing.md`; no project-specific quality rules or historical content were removed. |
| DOC-007 | Not a discrepancy | `docs/analysis-map.md` and the new document-authority map have similar names but different purposes. | Their titles, content and scope. | Keep both. The analysis map concerns project/analysis content; the authority map classifies document roles and precedence. |

| DOC-008 | Not a discrepancy / remains explicitly unresolved | ENGIH 2018 quintile semantics are not settled by the operational records. | `DECISIONS.md` D-007 explicitly says not to relabel the upstream variable and records the exact ENGIH label/definition as unresolved pending source evidence. | Preserve the unresolved status. This is not a documentation contradiction; it is a source-semantics issue. Do not expand HCESfort core scope to resolve upstream data construction without evidence. |

## Decisions deliberately not made here

- No historical task is reactivated solely because its checkbox remains open.
- No scientific or methodological decision is inferred from a design recommendation.
- No API, data contract or package behaviour is changed.
- No archived record is deleted or rewritten.
- No release-scope change is made.

## M1.2 conclusion

The material authority conflicts found in this bounded review have been resolved or explicitly classified. No confirmed duplicate requirement between the operational documents was found. Historical design and review records remain preserved; technical overlap with implementation belongs to M1.3–M1.5, not this document-status task.

The principal unresolved interpretation carried forward is D-007 (ENGIH 2018 quintile semantics). It is explicitly recorded in `DECISIONS.md` and is not a reason to expand the HCESfort core or relabel the upstream variable.

**M1.2 is complete.** Next: M1.3 — build a technical architecture map from public API through internal modules, data contracts, audit log and package dependencies. Do not begin M1.4 or M1.5 in parallel.

