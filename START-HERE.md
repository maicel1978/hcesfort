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

Then inspect only the files needed to perform the first active task in the roadmap. Do not restart completed work without a specific reason.

## Ready-to-use continuation prompt

Copy and paste this instruction into a new conversation:

> Continue the HCESfort project from its current state. Repository: https://github.com/maicel1978/hcesfort. Work only on branch `desarrollo-v0.1`.
>
> First read, in this order, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md` and `docs/handoff.md` from that branch. Treat them as the operational instructions and current handoff. Then verify the branch and latest commit before doing any work.
>
> Follow `AGENTS.md` strictly. The roadmap is the living source of truth: resume only its first active task, preserve completed work, and update the roadmap and handoff when evidence changes. Do not add features or change package code unless the current task and maintainer approval explicitly authorize it. Do not work on or push to `main`. Branch protection is currently deferred; therefore use extra care and never claim that `main` is protected.
>
> Act as a critical, scope-controlling technical adviser. Distinguish confirmed facts, documented-but-unverified claims, pending work and matters that cannot be determined. Cite concrete paths, symbols, commits and test evidence. Do not repeat successful checks without a reason. Communicate in Spanish. Before making changes, state the task, scope, evidence and acceptance criteria. At the end, report what was actually done, what remains unresolved, and the single next action.
>
> If you cannot access the repository or branch, say so explicitly and ask me to provide the relevant files; do not guess or pretend to have read them.

## Important access limitation

A repository URL is not, by itself, a guarantee that every AI service can read it. If the repository is private or the session has no GitHub access, the model must say so. Connect the appropriate GitHub integration or provide the four operational files. Never assume that another provider inherits this session's repository permissions.

## Branch safety note

Branch protection for `main` was deliberately deferred by the maintainer on 2026-12-16. Until enabled and verified:
- work only on `desarrollo-v0.1`;
- do not push, merge or commit to `main`;
- do not perform force pushes, history rewrites or destructive operations;
- the maintainer remains responsible for approving integration and release.

## Session closure

At the end of each substantial session, update `docs/handoff.md` with the verified current state, evidence, blockers and one next action. Update `ROADMAP.md` only when task status or priority genuinely changes. Add a `DECISIONS.md` entry only for a decision that will govern future work.
