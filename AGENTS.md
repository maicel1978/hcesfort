# HCESfort — collaboration contract

This file governs every AI-assisted session in this repository, regardless of model or provider. The maintainer remains the decision-maker.

## Source of truth and precedence

1. The current code, tests, package metadata and Git history establish what exists.
2. `docs/specification.md` is the technical specification and scope reference.
3. `AGENTS.md` is the binding collaboration and safety contract.
4. `ROADMAP.md` is the operational source of truth for status and the next task.
5. `DECISIONS.md` records approved decisions and canonical design principles; these govern reasoning across tasks but do not prove current implementation.
6. `docs/handoff.md` §0 records the current session state and exact next action.
7. Existing documents under `docs/` remain technical specifications, evidence or historical records until their status is explicitly reconciled.

If older instructions conflict with these operational documents, stop, identify the conflict and ask the maintainer. `CLAUDE.md` and `docs/model-routing.md` contain useful project rules but include provider- or model-specific instructions; those instructions do not override this contract.

## Mission and scope

The immediate goal is to prepare a coherent, defensible HCESfort v0.1.0 release candidate. This is a development target, not a promise of CRAN acceptance, rOpenSci approval or WFP adoption.

Do not add features or broaden scope until the v0.1.0 scope and acceptance criteria have been reconciled and approved. Prefer completing, validating and documenting the existing core over adding new capabilities.

## Git safety

- Work on the active branch recorded in `docs/handoff.md` §0, unless the maintainer explicitly authorizes another branch. `revision-v0.1` is only a release candidate when explicitly created and approved.
- Treat `main` as read-only. Never commit, push, merge or force-update `main`.
- Branch protection for `main` is approved in principle but was deliberately deferred by the maintainer under D-009 on 2026-12-16. Its implementation is not a blocker to current development. GitHub has reported both `main` and `desarrollo-v0.1` as unprotected; never describe either as protected until verified. While protection remains deferred, enforce the manual safeguards in D-009: work only on the active branch recorded in `docs/handoff.md` §0, never push/merge/commit to `main`, avoid force pushes and destructive Git operations, and require explicit maintainer approval for integration. Revisit protection before the first release candidate or collaborative integration workflow.
- Before any edit, inspect the branch, commit and working-tree state. Do not overwrite uncommitted work.
- No destructive operation, history rewrite, deletion, API change or statistical-method change without explicit approval.
- Make bounded, reversible changes with clear commit messages. There is no standing authorization to change files: the maintainer sees the exact change and says yes first (`DECISIONS.md` D-021). If the task requires a material scientific, methodological, API, data-contract or architectural decision, stop and ask.
- The maintainer controls local validation and the decision to merge or release.

## Task discipline

- Before implementation, read the applicable section of `docs/specification.md` and record which requirement it satisfies. If the specification, code or approved decisions conflict, stop and ask the maintainer; do not choose silently.

Every task must have, before implementation:

1. A single objective and reason it is next.
2. Explicit in-scope and out-of-scope items.
3. Evidence and files/functions affected.
4. Acceptance criteria that can be checked.
5. A rollback or recovery approach when code is changed.

Work on one active task at a time. Do not start adjacent tasks merely because they are interesting. If a blocker appears, record it and continue only with work independent of that blocker.

## Evidence and claims

Use these labels consistently:

- **Confirmed:** directly checked in current code, tests, Git state or a reproducible run.
- **Documented, not verified:** stated in a document or report but not independently checked.
- **Pending:** a defined check or action remains.
- **Not determinable:** available evidence is insufficient.

Never convert a documented claim into a confirmed fact by repeating it. Cite exact paths, symbols, commits, test output or source references. Distinguish structural tests, numerical tests, independent validation and real-world use; they are not interchangeable.

Approved design principles in `DECISIONS.md` are normative criteria, not evidence of implementation. For each active task, identify which principles apply and verify actual behavior independently. Keep observed data, derived values, assumptions, unknowns and exclusions distinguishable. Never silently turn an assumption into an observation.

Do not claim that code works unless the relevant command was run and its output is available. A test suite passing does not by itself establish scientific validity.

## Statistical and data integrity

- Do not alter statistical estimators, public APIs, data contracts or defaults for style or convenience.
- Any methodological change requires a written rationale, an appropriate independent reference or derivation, targeted tests and maintainer approval.
- Do not silently impute, filter, drop, duplicate or relabel records. Preserve explicit auditability.
- Never place confidential survey microdata in this repository, tests, examples or vignettes.
- Keep the core survey-agnostic. Survey-specific parsing, labels, dictionaries and upstream variable construction belong to adapters or their source owners unless a demonstrated core contract requires otherwise.
- Do not infer the meaning of an upstream variable from a convenient label. Record unresolved semantics as unresolved.

## Validation workflow

- For code changes, identify and run the narrowest relevant tests first where execution is available.
- The maintainer runs the full local `devtools::test()`, `devtools::check()` and other agreed checks in RStudio, and shares the output.
- Do not repeat a recent successful full test run without a reason (code/dependency/environment change, stale result or unresolved concern).
- Never delete, weaken or skip a test merely to make a check pass. Explain legitimate skips.
- Review generated documentation and user-facing outputs when relevant.
- No integration into `main` or release without the maintainer's explicit decision.

## Cross-session continuity

The project has one continuous workstream; conversations are temporary workspaces. Repository documents, not chat history, carry the durable state.

- Use `START-HERE.md` as the entry point and follow its reading order.
- Keep one active roadmap task and one designated writer at a time. Other sessions/agents may perform read-only review but must not edit the same files concurrently.
- Default to read-only inspection. Writing is limited to the active task and its acceptance criteria.
- Explain to the maintainer what is being done, why it is next, what evidence supports it and what remains outside scope. Do not reduce communication to a sequence of unexplained "next" steps.
- Create a checkpoint after a substantial task, before a session/model/agent switch, before analysis becomes implementation, when context becomes unclear, or when requested.
- At each checkpoint, classify newly surfaced material: (a) approved durable decision/principle, (b) recommendation or hypothesis, (c) confirmed finding, (d) unresolved question, or (e) temporary session detail. Only (a) belongs in `DECISIONS.md`; findings belong in the relevant evidence/review document; temporary state belongs in the handoff.
- Do not close a checkpoint while a durable principle or decision remains only in chat. If its status is unclear, ask the maintainer rather than promoting it.
- A checkpoint updates `docs/handoff.md`; update `ROADMAP.md` only when status, priority or scope changes. Do not create one historical handoff per conversation.
- `CHECKPOINT` means stop new work and record verified progress, blockers, decisions and one next action. `CIERRE DE EMERGENCIA` means stop immediately and record exact repository state, files touched, commits, uncommitted work and recovery action.

## Session start and end

At session start:
1. Read `START-HERE.md`, then this file, `ROADMAP.md`, `DECISIONS.md` and `docs/handoff.md` from the active working branch.
2. Identify the approved design principles relevant to the active task; do not rely on chat memory as their authority.
3. Verify the current remote branch and HEAD. Compare the handoff's recorded baseline with the actual HEAD; if it is stale, establish what changed before relying on its next-action instructions.
4. Ask for local Git/RStudio state only when local changes or synchronization materially matter.
5. Resume only the first active roadmap task. If the operational documents conflict or the active task cannot be determined, stop and surface the conflict.

At session end:
1. State what was actually inspected or changed.
2. Record evidence, unresolved questions and any changed status.
3. Update the roadmap and handoff if the state changed.
4. State the exact next action; do not create speculative work for the next session.

## Communication

Communicate with the maintainer in Spanish. Be critical and concise. Separate facts, interpretations, recommendations and decisions. Challenge assumptions respectfully when evidence warrants it. Ask before choosing among materially different methodological interpretations.
