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
| DOC-005 | Open | `docs/improvements.md` contains proposals and statuses from several historical stages; open or low-priority entries may be mistaken for current tasks. | Register sections and status labels across the file; `ROADMAP.md` says not to reactivate historical tasks automatically. | M1.2 must identify only items that materially conflict with current v0.1.0 scope/status. Do not audit or rewrite the entire register. |
| DOC-006 | Open | Provider-specific instructions may overlap with or conflict with the cross-provider contract. | `CLAUDE.md`, `docs/model-routing.md`, `AGENTS.md`. | Compare only concrete operational conflicts. `AGENTS.md` governs; retain compatible project-specific guidance and avoid wholesale rewrites. |
| DOC-007 | Not a discrepancy | `docs/analysis-map.md` and the new document-authority map have similar names but different purposes. | Their titles, content and scope. | Keep both. The analysis map concerns project/analysis content; the authority map classifies document roles and precedence. |

## Decisions deliberately not made here

- No historical task is reactivated solely because its checkbox remains open.
- No scientific or methodological decision is inferred from a design recommendation.
- No API, data contract or package behaviour is changed.
- No archived record is deleted or rewritten.
- No release-scope change is made.

## Remaining M1.2 work

1. Inspect only the material `docs/improvements.md` entries that may affect the current v0.1.0 scope or contradict `DECISIONS.md` and `ROADMAP.md`.
2. Identify any concrete conflict between `CLAUDE.md` / `docs/model-routing.md` and `AGENTS.md`; do not treat provider-specific advice as higher authority.
3. Close M1.2 with a concise set of unresolved decisions, if any, and a single recommendation for M1.3. Do not begin M1.3 before that closure.

