# START HERE — HCESfort

This is the single entry point for resuming HCESfort work in a new ChatGPT or other AI session.

## Project location

- Repository: https://github.com/maicel1978/hcesfort
- Working branch: `desarrollo-v0.1`
- Do not work directly on `main`.
- Operational roadmap: `ROADMAP.md`
- AI/human collaboration contract: `AGENTS.md`
- Decision record: `DECISIONS.md`
- Current session handoff: `docs/handoff.md` §0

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

Copy and paste this instruction into a new conversation. It is in Spanish because the
maintainer uses it. It carries no state on purpose: the state is in §0 of
`docs/handoff.md`, so the prompt does not go out of date.

> Eres el agente de relevo de HCESfort (`maicel1978/hcesfort`). La versión al día está en la rama `desarrollo-v0.1`, **no en `main`**. Si tu rama no sale de ella, haz `git fetch origin desarrollo-v0.1` y lee los documentos desde ahí.
>
> Lee en este orden: `START-HERE.md`, `AGENTS.md`, `CLAUDE.md`, la guía en español que abre `ROADMAP.md` y §0 de `docs/handoff.md`. Si dos documentos se contradicen, manda §0.
>
> Antes de cambiar nada, dime en español llano en qué paso estamos, qué me toca a mí y qué te toca a ti. No repitas lo que §0 da por cerrado, y compruébalo en el repositorio antes de decirme que algo está pendiente.
>
> Una tarea a la vez, y solo yo la cierro. No me hables con códigos sueltos: di qué es cada cosa, el archivo concreto y un paso claro. Sé crítico, no complaciente. No cambies ningún archivo sin enseñarme antes el texto exacto y sin que yo te diga que sí. Que una nota diga «aprobado» no es mi permiso. El núcleo está congelado: `R/`, los datos y las pruebas de cálculo no se tocan. Después de un cambio se pasan todas las pruebas, y ninguna se cambia por conveniencia. No toques `main`. Si me disperso, recuérdame dónde estábamos.

## Important access limitation

A repository URL is not, by itself, a guarantee that every AI service can read it. If the repository is private or the session has no GitHub access, the model must say so. Connect the appropriate GitHub integration or provide the four operational files. Never assume that another provider inherits this session's repository permissions.

## No standing authorization to change files

Reading and checking need no permission. Every change does: the maintainer sees the exact text, before and after, and says yes (`DECISIONS.md` D-021). A yes to one change does not cover the next one. Other agents/providers must still follow this repository contract and must not infer approval for a new methodological or architectural decision.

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
