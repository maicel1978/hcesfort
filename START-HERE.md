# START HERE — HCESfort

This is the single entry point for resuming HCESfort work in a new ChatGPT or other AI session.

## Project location

- Repository: https://github.com/maicel1978/hcesfort
- Working branch: `desarrollo-v0.1`
- Do not work directly on `main`.
- Operational roadmap: `ROADMAP.md`
- AI/human collaboration contract: `AGENTS.md`
- Decision record: `DECISIONS.md`
- Current session handoff: `docs/handoff.md`

## Required reading order

Read these files from the repository's `desarrollo-v0.1` branch, in this order:

1. `AGENTS.md` — mandatory collaboration, evidence, safety and validation rules.
2. `ROADMAP.md` — current scope, milestone status and the one active task.
3. `DECISIONS.md` — approved decisions and unresolved interpretations.
4. `docs/handoff.md` — latest state and exact next action.

`DECISIONS.md` is also the canonical register of approved durable design principles. Identify the principles relevant to the active task; they are governing criteria, not proof that the implementation already complies.

Then inspect only the files needed to perform the first active task in the roadmap. Do not restart completed work without a specific reason. If M3.0 (Quarto report review) is active, read `docs/report-review-charter.md` and begin by hearing the maintainer's existing observations; do not request or inspect report files before that discussion.

## Ready-to-use continuation prompt

Copy and paste this instruction into a new conversation:

> Continue the HCESfort project from its current state. Repository: https://github.com/maicel1978/hcesfort. Work only on branch `desarrollo-v0.1`.
>
> First read, in this order, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md` and `docs/handoff.md` from that branch. Treat them as the operational instructions and current handoff. Then verify the branch and latest commit before doing any work.
>
> Follow `AGENTS.md` strictly. The roadmap is the living source of truth: resume only its first active task, preserve completed work, and update the roadmap and handoff when evidence changes. Do not add features or change package code unless the current task and maintainer approval explicitly authorize it. Do not work on or push to `main`. Branch protection is currently deferred; therefore use extra care and never claim that `main` is protected. If M3.0 is active, read `docs/report-review-charter.md` and start by listening to the maintainer's observations, conventions, doubts and suggestions; do not begin with file inspection or an upload request.
>
> Act as a critical, scope-controlling technical adviser. Distinguish confirmed facts, documented-but-unverified claims, pending work and matters that cannot be determined. Cite concrete paths, symbols, commits and test evidence. Do not repeat successful checks without a reason. Communicate in Spanish. Before making changes, state the task, scope, evidence and acceptance criteria. At the end, report what was actually done, what remains unresolved, and the single next action.
>
> If you cannot access the repository or branch, say so explicitly and ask me to provide the relevant files; do not guess or pretend to have read them.

## Important access limitation

A repository URL is not, by itself, a guarantee that every AI service can read it. If the repository is private or the session has no GitHub access, the model must say so. Connect the appropriate GitHub integration or provide the four operational files. Never assume that another provider inherits this session's repository permissions.

## Standing authorization on the working branch

The maintainer has granted standing operational authorization for bounded work on `desarrollo-v0.1`: inspect, edit, test, commit and push changes that belong to the currently active and approved roadmap task. This authorization does not extend to `main`, merges, force pushes, history rewrites, destructive cleanup, or unapproved changes to scientific methods, public APIs, data contracts or project scope. Other agents/providers must still follow this repository contract and must not infer approval for a new methodological or architectural decision.

## Branch safety note

Branch protection for `main` was deliberately deferred by the maintainer on 2026-12-16. Until enabled and verified:
- work only on `desarrollo-v0.1`;
- do not push, merge or commit to `main`;
- do not perform force pushes, history rewrites or destructive operations;
- the maintainer remains responsible for approving integration and release.

## Continuity protocol across conversations

The project has one continuous workstream; conversations are temporary workspaces. Do not rely on chat history as the sole record of project state.

At the start of a session:
- Recover the operational documents and the first active roadmap task.
- Identify applicable approved design principles in `DECISIONS.md`.
- Verify the remote branch and HEAD. Compare the handoff baseline with the live branch; if it is stale, inspect the intervening changes before following its instructions. Ask for local Git status only when local changes or synchronization matter.
- State in plain Spanish what the task is, why it is next, what will change and what will not change.
- Work in bounded steps and explain material findings before moving to the next stage.

During work:
- Keep one active task and one designated writing/implementation owner at a time.
- Default to read-only inspection. Switch to writing only for the active task and within its stated scope.
- A second section or agent may review independently, but must not edit the same files or duplicate work.
- Distinguish confirmed facts, documented-but-unverified claims, pending checks and matters that cannot be determined.
- Do not turn a recommendation, a historical checkbox or an AI-generated proposal into an approved decision.

Checkpoints:
- Create a checkpoint after a substantial task or milestone, before changing conversation/model/agent, before moving from analysis to implementation, when context becomes unclear, or when the maintainer asks.
- Before closing, classify new material as approved durable principle/decision, recommendation/hypothesis, confirmed finding, unresolved question or temporary session detail.
- Record approved durable principles/decisions in `DECISIONS.md`; record findings in the relevant evidence/review document; keep only current state and the exact next action in the live handoff. Do not leave an agreed principle solely in chat.
- A checkpoint updates the live handoff and, only when status or priority changes, the roadmap.
- Avoid creating a separate handoff file for every conversation. Preserve durable findings in the relevant project document.

Useful maintainer commands:
- `CHECKPOINT`: stop new work, summarize verified progress, blockers, decisions and the single next action, then update the handoff.
- `CIERRE DE EMERGENCIA`: stop immediately, do not start further tasks, and record the exact state, files touched, commits, uncommitted work and recovery action.

## Session closure

At the end of each substantial session, update `docs/handoff.md` with the verified current state, evidence, blockers and one next action. Update `ROADMAP.md` only when task status or priority genuinely changes. Add a `DECISIONS.md` entry only for a decision that will govern future work.
