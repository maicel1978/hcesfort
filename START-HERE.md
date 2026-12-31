# START HERE — HCESfort

This is the single entry point for resuming HCESfort work in a new ChatGPT or other AI session.

## Project location

- Repository: https://github.com/maicel1978/hcesfort
- Working branch: the active branch recorded in `docs/handoff.md` §0; do not assume `desarrollo-v0.1`.
- Do not work directly on `main`.
- Operational roadmap: `ROADMAP.md`
- AI/human collaboration contract: `AGENTS.md`
- Decision record: `DECISIONS.md`
- Current session handoff: `docs/handoff.md` §0

## Required reading order

Read these files from the active branch, in this order:

1. `docs/specification.md` — technical specification and scope.
2. `AGENTS.md` — mandatory collaboration, evidence, safety and validation rules.
3. `ROADMAP.md` — current scope, milestone status and the one active task.
4. `DECISIONS.md` — approved decisions and unresolved interpretations.
5. `docs/handoff.md` — latest state and exact next action.
6. `docs/recovery-map.md` — historical repository and planning map.
7. `docs/task-template.md` — optional record for a task with a real choice.

`DECISIONS.md` is also the canonical register of approved durable design principles. Identify the principles relevant to the active task; they are governing criteria, not proof that the implementation already complies.

Then inspect only the files needed to perform the first active task in the roadmap. Do not restart completed work without a specific reason: §0 of `docs/handoff.md` records the current state and next action. If a technical specification, approved decision or roadmap conflicts, stop and ask the maintainer; a handoff does not override them.

## Ready-to-use continuation prompt

Copy and paste this instruction into a new conversation. It is in Spanish because the
maintainer uses it. It carries no state on purpose: the state is in §0 of
`docs/handoff.md`, so the prompt does not go out of date.

> Eres el agente de relevo de HCESfort (`maicel1978/hcesfort`). Lee la rama activa indicada en `docs/handoff.md` §0; no asumas `desarrollo-v0.1` ni uses `main` como rama de trabajo.
>
> Lee en este orden: `docs/specification.md`, `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md` y §0 de `docs/handoff.md`. Si dos documentos se contradicen, detente y aclara con el mantenedor; §0 indica el estado actual, pero no reemplaza la especificación ni las decisiones.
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
- work only on the active branch recorded in `docs/handoff.md` §0;
- do not push, merge or commit to `main`;
- do not perform force pushes, history rewrites or destructive operations;
- `revision-v0.1` is only a release candidate when explicitly created and approved; do not create it automatically;
- the maintainer remains responsible for approving integration and release.

## Continuity protocol across conversations

The project has one continuous workstream; conversations are temporary workspaces. Repository documents, not chat history, carry durable state.

### At session start

1. Read `docs/specification.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md` and `docs/handoff.md` §0.
2. Verify the remote branch and HEAD, and identify one active task and one designated writer.
3. State in plain Spanish what will and will not change.

### During work

- Default to read-only inspection.
- Before editing, show the exact text and diff and obtain the maintainer's approval.
- Keep one active task and one designated writer; other agents may review read-only but must not edit the same files concurrently.
- Distinguish confirmed facts, documented-but-unverified claims, pending checks and matters that cannot be determined.

### Checkpoint at every agent, model or session transition

- Update `docs/handoff.md` §0 with the verified state, evidence, unresolved questions and one next action.
- Update `ROADMAP.md` only when status or priority changes.
- Record durable approved decisions in `DECISIONS.md`; record findings in the relevant evidence document.
- Never create a parallel handoff or leave an approved decision only in chat.

### Session closure

State what was inspected or changed, the evidence, unresolved questions and the exact next action.
