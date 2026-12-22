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
5. `docs/recovery-map.md` — how the four repositories and the two planning schemes fit together, and which documents are superseded.
6. `docs/task-template.md` — the shape of a working record; use it before any task that has a real choice in it, and close it when the task ends.

`DECISIONS.md` is also the canonical register of approved durable design principles. Identify the principles relevant to the active task; they are governing criteria, not proof that the implementation already complies.

Then inspect only the files needed to perform the first active task in the roadmap. Do not restart completed work without a specific reason: §0 of `docs/handoff.md` lists what is closed and must not be repeated, and it supersedes any older section of any document. When a document and §0 disagree, §0 wins and the other document is out of date.

## Ready-to-use continuation prompt

Copy and paste this instruction into a new conversation:

> Read `START-HERE.md` of `maicel1978/hcesfort`, branch `desarrollo-v0.1`, and follow the order it gives. Then §0 of `docs/handoff.md`, which supersedes everything older. Do not reopen work that §0 lists as closed.
>
> `AGENTS.md` governs how you work; `ROADMAP.md` says what is next; `DECISIONS.md` holds the durable decisions; `docs/recovery-map.md` explains how the four repositories and the two planning schemes fit together, and which documents are superseded.
>
> Act as a critical, scope-controlling technical adviser. Distinguish confirmed facts, documented-but-unverified claims, pending work and matters that cannot be determined. Cite concrete paths, symbols, commits and test evidence. Do not repeat a successful check without a reason. Communicate in Spanish. Before changing anything, state the task, the scope, the evidence and the acceptance criteria; at the end, report what was actually done, what remains unresolved and the single next action.
>
> Do not work on or push to `main`. Branch protection is deferred: never claim that `main` is protected. If you cannot read the repository, say so and ask for the files; never guess or pretend to have read them.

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
