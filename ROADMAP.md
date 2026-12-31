# HCESfort — operating roadmap

## Current state and next task (2026-12-30)

- **Active task:** maintainer review of the aligned documentation; documentation only.
- **First version:** not published. `revision-v0.1` is a future release candidate, not an existing branch.
- **ENGIH adapter and manual household checks:** not first-version blockers (D-026).
- **Function-by-function review:** after the first version.
- **Site:** build from the release commit in a clean environment; deployment requires approval (D-027).
- **Next agent:** read `START-HERE.md`, `docs/specification.md`, this roadmap, `DECISIONS.md` and `docs/handoff.md` §0; verify branch/HEAD and one active writer.

---

## Historical operational notes

The sections below are historical. They do not define the current task queue unless explicitly reactivated by the maintainer.


## Guía en español — la parte que lees tú

**Lee solo esta sección.** Lo que viene después, en inglés, es el detalle técnico
para los agentes.

### Estás aquí: paso 3, contarlo

**Lo siguiente:** el paso 3, contarlo: el README en español y en inglés, las dos guías,
el sitio web y el logo. Tus hogares 1, 13 y 40 se calculan a mano en el paso 4, como
puerta antes de publicar.

El paso 1 está cerrado. Así quedó:

| Parte del paso 1 | Estado |
|---|---|
| a. Comparar los números con los de noviembre | **Hecho** el 23 de diciembre: 0 distintos |
| b. Decidir cada texto y cada arreglo, uno a uno | **Hecho** el 24 de diciembre: 46 vistos; 3 se quedaron fuera (8, 29 y 36) |
| c. Mejorar los datos de ejemplo: hogares que no compran ningún vehículo | **Hecho** el 24 de diciembre, con los números antes y después (`DECISIONS.md` D-022) |
| d. Pasar las pruebas del paquete | **Hecho** en Windows y en tres versiones de Linux; Mac queda para el paso 4 |
| e. Copiar, instalar, generar los informes y leerlos con calma | **Hecho** el 24 de diciembre |
| f. Tu «ok, terminamos» | **Hecho** el 24 de diciembre: «implementa tu sugerencia, y cierra la tarea, si aparece algo luego lo tomamos» |

| Paso | Qué hacemos | Termina cuando | Estado |
|---|---|---|---|
| **1. Plantillas** | Los textos nuevos, uno a uno, y los dos fallos | Dices que los dos informes se quedan como están | **Cerrado** el 24 de diciembre |
| **2. Un hogar, de principio a fin** | Cada cálculo a mano: primero el hogar 416 del ejemplo (2a, hecho el 26 de diciembre: tus números coinciden con el paquete) y después tus hogares 1, 13 y 40 (2b, en el paso 4) | 2a coincide, y la puerta 2b en el paso 4 | **2a hecho; 2b al paso 4** |
| **3. Contarlo** | README en español y en inglés que enseñe y venda lo que hay, dos guías (una por informe), sitio web, logo e iconos | Una persona que no lo conoce entiende qué hace y cómo empezar | **Aquí** |
| **4. Probarlo a fondo y publicar la 0.1.0** | Intentar romperlo, límites escritos, instalación desde cero, `main` al día. Sale marcada como experimental | Decides publicarla | Después |

Después de la 0.1.0: personas de fuera, correo para CRAN, rOpenSci, CRAN y artículo.
Hasta la 0.1.0 no se escriben más documentos sobre cómo trabajar.

### Qué ha cambiado en los informes

**En `readiness.html`, los datos:**

| Nº | Dónde | Qué verás |
|---|---|---|
| 1 | Escalera de vinculación | Una nota que dice sobre qué total se calcula «Registros (%)» y sobre cuál «Gramos (%)» |
| 2 | Regla de parada | Si el mínimo es 0 %, una nota que dice que eso no evalúa la calidad |
| 3 | Difiere del resto | Una nota que dice que el Sí o No se decide antes de redondear |
| 4 | Ingesta aparente de energía | Una nota que separa el porcentaje ponderado del número de hogares, que no lo es |
| 5 | La misma nota | Una frase normal en vez de `energy_action` |
| 6 | La misma nota | Que el rango de energía es una elección de esta aplicación |
| 7 | Tabla de decisiones | El título «Decisiones, supuestos y fuentes pendientes de esta aplicación», con una nota |
| 8 | Cola de trabajo | «Identificador de composición» |

**En `results.html`, los resultados:**

| Nº | Dónde | Qué verás |
|---|---|---|
| 9 | Primera mención, en los dos informes | «equivalente de mujer adulta (EMA)» |
| 10 | Hogares que no adquieren ningún vehículo | Si todos los límites son del 10 % o menos, un eje que empieza en 0 y termina en el más alto, y una nota que lo dice |
| 11 | Norma de presentación utilizada | La columna «Valor» y la unidad de cada criterio |
| 12 | Nivel máximo tolerable (UL) | «Por encima del UL con cumplimiento del 100% (%)» |
| 13 | Desviaciones S1 y S3 | Un texto que separa lo que dice la norma de lo que hace el paquete |
| 14 | Quintil | **Todavía no lo verás:** ese nombre se cambia en el otro repositorio, `hcesfort.engih2018` |

**Desde el 24 de diciembre, en los dos informes:** títulos nuevos con «(HCES)» y un
subtítulo, y encabezados que dicen qué hay en cada sección. «Hogares que no adquieren
ningún vehículo» tiene su propio encabezado. En el ejemplo, esa figura ya no sale casi
vacía. El título de la sección 8 vuelve a ser «Decisiones tomadas con los datos».

**Tres retoques al cerrar, en `results.html`:** los números de la figura del nivel
máximo ya no salen cortados; el escenario de partida se llama «Sin fortificación» en
todas partes; y la sección 1 dice que cuenta también los hogares sin equivalente de
mujer adulta, por eso su total es mayor que el de las demás secciones.

Los dos fallos: el informe decía «ningún valor difiere» cuando no había datos para
comparar, y escribía «NA: NA» en un nutriente sin requerimiento. En tu informe no
aparecía ninguno de los dos.

### Reglas

1. **Una tarea a la vez.** Antes de empezar: qué es, por qué se hace, qué te toca a
   ti y cuándo termina.
2. **Solo tú la cierras:** «ok, terminamos, pasamos a la siguiente».
3. **Un error se arregla. Una idea nueva se anota** para la versión siguiente.
4. **Si no puedes explicarlo, no entra.**
5. **Cambiar un cálculo exige** una fuente, una prueba y comparar los números antes
   y después.
   **Una prueba no se cambia para que un cambio pase:** si falla y no lo esperábamos,
   el cambio está mal. **Nada se cambia sin tu «sí»** (`DECISIONS.md` D-021).
6. **Al hablar contigo no se usan códigos sueltos:** se dice qué es la cosa.
7. **Puedes preguntar cualquier cosa.** Se responde y se vuelve al punto donde
   estábamos. Si te dispersas, el agente te lo recuerda.
8. **La referencia para hacer el paquete es** [*R Packages*](https://r-pkgs.org/).

### Qué significan los códigos

| Si ves… | Es… | En esta guía |
|---|---|---|
| M0, M1 | Preparar el repositorio y entender lo que había | Hecho |
| M2 | Comprobar los cálculos | Paso 2; lo que falte, en el paso 4 |
| M3 | Revisar los dos informes. M3.5 son tus decisiones y los cambios | Paso 1 |
| M4 | Documentación | Paso 3 |
| M5 | Control final antes de publicar | Paso 4 |
| T1 a T14 | Filas de la hoja de revisión del 21 de diciembre: cambios de un agente que tú apruebas o rechazas | Ninguna pendiente frena el paso 1 |
| T11 | Una nota sobre dos fallos de los informes, ya arreglados. Falta decidir si la nota se borra | No frena nada |
| D-001, D-002… | Decisiones tuyas ya aprobadas, en `DECISIONS.md` | Consulta |
| P1, P2… | Propuestas de mejora, en `docs/improvements.md` | Consulta |
| RV1, RV2… | Fallos encontrados al revisar el código de los informes | Paso 1 |
| E1, E2… | Errores del análisis original que el paquete no repite. En otros documentos, E1 a E5 son etapas de un plan antiguo | Consulta |

### Qué le falta para ser un buen paquete (medido el 2026-12-23)

| Cualidad | Hoy | Se cierra en |
|---|---|---|
| Ejemplos en la ayuda | 49 de 51 funciones; faltan `audit_log()` y `restore_audit()` | Paso 3 |
| Bibliografía en la ayuda | **Hecho y aprobado por ti el 22 de diciembre:** las 6 funciones que usan tablas publicadas y las 8 tablas de referencia. No se repite. Dos páginas más citan un artículo dentro del texto, sin lista al final | Detalle para el paso 3 |
| README en español y guías de uso | Una guía, en inglés; hay borradores del 15 de diciembre | Paso 3 |
| Pruebas automáticas | 3,904 superadas, 0 fallos (tu máquina, 21 de diciembre), y las nuevas de los dos fallos | Se mantiene siempre |
| Funciona en Windows, Linux y Mac | Los tres en verde el 22 de diciembre; en el último cambio, solo de textos y una prueba, Mac no llegó a ejecutarse | Paso 4 |
| Cálculos comprobados por otro camino | Hay un recálculo sin el paquete (`data-raw/golden_example.R`) que coincide, pero lo escribió la misma IA y no cubre medianas ni resultados por grupo. Falta lo que no depende de ella: tus hogares 1, 13 y 40, y comparar con otros | Pasos 2 y 4 |
| Correo de contacto | Dirección de GitHub que no recibe correo; CRAN exige una que funcione | Después de la 0.1.0 |
| Sitio web, logo e iconos | No hay sitio; hay un borrador de logo | Paso 3 |
| Versión publicada | No hay | Paso 4 |
| Rama principal `main` | Atrasada desde noviembre y sin proteger | Paso 4 |
| Uso de IA declarado | Dos líneas en el README, que dan por hecha tu validación | Paso 3 |

### Propuestas del revisor

Dijiste que son importantes (23 de diciembre). Cada una se decide al llegar a su paso.

1. **Usar el código público del equipo MIMI**, con funciones de ingesta aparente e
   inadecuación de hierro, como comparación independiente
   (`wfp-MIMI/MIMI-R-functions`). Solo comparar resultados: su licencia, GPL-3, no
   permite copiarlo aquí sin cambiar la nuestra.
2. **Que una persona de nutrición o de encuestas**, que no seas tú ni una IA, lo
   pruebe después de publicar la 0.1.0.
3. **Preguntar a rOpenSci si el paquete les encaja** después de la 0.1.0, antes de
   preparar el envío.
4. **Llevar la cuenta de lo que decides y compruebas tú.** rOpenSci y la revista JOSS
   piden declarar el uso de IA y que el autor haya revisado el resultado.

---

## Technical roadmap

The order of work is the Spanish guide above (`DECISIONS.md` D-020). The milestones
below keep the technical detail, not the order. When they disagree, the guide wins.
Update the guide in the same commit as any change of step.

**Operational status:** bootstrap version, established 2026-12-16.  
**Repository:** `maicel1978/hcesfort`  
**Working branch:** `desarrollo-v0.1`  
**Reference commit at bootstrap:** `f36543a43b9509ec9ff13a7a546c4a865883832a`  
**Release branch:** `main` is currently unprotected. The maintainer has explicitly deferred branch protection; extra manual safeguards apply. See D-009.

This is the operational source of truth for what happens next. Update it whenever evidence changes task status, priority or scope. Do not mark a task complete because an older document says it was done.

## Release objective

Prepare a coherent, reproducible and scientifically defensible **HCESfort v0.1.0 release candidate**. The release candidate must have a stable core/API, defensible calculations, meaningful tests, usable documentation, and working report templates in Spanish and English, demonstrated on the example data (`DECISIONS.md` D-019). External acceptance by CRAN, rOpenSci or WFP is not implied.

## Status vocabulary

- `DONE`: acceptance criteria met with current evidence.
- `ACTIVE`: the single task currently being worked on.
- `PAUSED`: deliberately suspended by the maintainer while another approved task takes precedence; not completed, cancelled or removed from scope.
- `PENDING`: not started or not yet evidenced.
- `BLOCKED`: cannot proceed until a named dependency or maintainer decision is resolved.
- `DEFERRED`: deliberately outside the v0.1.0 release scope.

Only one task may be `ACTIVE` at a time. Each task must have a defined deliverable and acceptance criteria.

## Current verified baseline

| Item | Current state | Evidence / qualification |
|---|---|---|
| Working branch | `desarrollo-v0.1` exists on GitHub | Branch lookup, 2026-12-16 |
| Working-branch bootstrap HEAD | `f36543a` | Historical starting point for the documentation bootstrap; not the current HEAD |
| Working-branch HEAD at previous local verification before M1.4 | `1de8119ff6cdbeb338d1bd50601958ab211b0c51` | Historical local verification; superseded by the M1.6 start synchronization below |
| Remote working-branch HEAD at start of M1.4 checkpoint | `4dc9a4565e822348ee778e11fc61259b7fcdaec4` | Historical reference point; retained for provenance |
| Remote working-branch HEAD at M1.6 start | `f3d16dbd2204e4aa7f2e4ece7196773981ba67cd` | Confirmed by GitHub branch metadata and matching maintainer local synchronization before M1.6 documentation commits |
| `main` HEAD | `d6d319fedd15fe9ba117b22145e322cd3a25f0cc` | GitHub branch lookup at M1.6; unchanged and still unprotected |
| Branch protection | **Not configured** on either branch | GitHub branch metadata reports `protected: false`; repository rulesets query returned none |
| Last reported local test run | 3,898 passed; 0 failed; 0 warnings; 0 skipped (full suite, 564.1 s, 2026-12-21); 1,021 of them in the report contexts | Maintainer-provided RStudio output; not rerun by this session |
| Local working tree at M1.6 start | Clean and aligned at `f3d16dbd2204e4aa7f2e4ece7196773981ba67cd` | Maintainer's terminal output shows fast-forward from `15d742f` and status `## desarrollo-v0.1...origin/desarrollo-v0.1`; subsequent M1.6 commits have not yet been pulled locally |
| Package version | `0.0.0.9000` | Current `DESCRIPTION`; not yet a release |
| External scientific validation | Not established by the above test count | Requires a separate validation plan |

The latest local test output is valuable evidence of software-test status, not proof of scientific validity or report quality.

## Milestones

### M0 — Safe repository and session controls

**Status: DONE WITH ACCEPTED LIMITATION — branch protection deferred by maintainer.**

- [x] M0.1 Confirm `desarrollo-v0.1` exists and identify its HEAD.
- [x] M0.2 Confirm the working branch differs from `main) only by the maintainer's ignore-rules commit at the bootstrap point.
- [~] M0.3 Branch protection for `main` deferred by maintainer on 2026-12-16. Until enabled, work only on `desarrollo-v0.1`; never push or merge to `main`; require explicit maintainer approval for integration.
- [x] M0.4 Maintainer verified local branch, upstream tracking, matching local/remote HEAD and clean working tree on 2026-12-16 (`git fetch origin`, `git rev-parse HEAD`, `git rev-parse origin/desarrollo-v0.1`, `git status --short --branch`, `git pull --ff-only origin desarrollo-v0.1` → `Already up to date`).
- [x] M0.5 Establish this cross-provider collaboration contract, living roadmap, decision log and current handoff.

**Exit criteria:** session instructions and manual branch safeguards are established. Branch protection remains a recommended future hardening action, not a blocker to M1.

### M1 — Reconstruct the actual project before changing it

**Status: DONE — v0.1.0 scope approved by maintainer on 2026-12-16.**

No package-code changes were made during this milestone.

- [x] M1.1 Build a document-authority map: active operational documents, technical specifications, approved design records, historical reviews, handoffs and provider-specific instructions. Deliverable: [`docs/document-authority-map.md`](docs/document-authority-map.md), created 2026-12-16. It classifies authority and flags contradictions without rewriting historical records.
- [x] M1.2 Identify contradictions, stale task statuses, duplicate requirements and unresolved decisions. Deliverable: `docs/discrepancy-register.md`. Resolved stale approval headers and obsolete provider instructions; classified historical roadmap/specification/proposal-register distinctions; preserved D-007 as an explicit unresolved source-semantics issue. No confirmed duplicate requirement among operational documents. Preserve originals; do not delete or rewrite in bulk.
- [x] M1.3 Build a technical architecture map from public API through internal modules, data contracts, audit log and package dependencies. Deliverable: [`docs/technical-architecture-map.md`](docs/technical-architecture-map.md), created on `desarrollo-v0.1` after source inspection at `1de8119`. Structural map only; it does not validate numerical or scientific correctness.
- [x] M1.4 Build a test-evidence map. Deliverable: [`docs/test-evidence-map.md`](docs/test-evidence-map.md), based on source inspection at commit `4dc9a45`. It classifies 57 test files by functional area and evidence type, including manual/golden values, independent `survey` comparisons, invariants, errors, reference data and report tests. No test suite was run; no code or test files were changed.
- [x] M1.5 Trace both report pipelines end to end. Deliverable: [`docs/report-pipeline-map.md`](docs/report-pipeline-map.md), based on source inspection at `15d742f`. It traces the template-copy entry point, shared input/preparation chain, separate readiness/results paths, exhibit registry, presentation layer and corresponding tests. It records the distinction between study-specific copied templates and package-wide sources, and the unverified boundary with the maintainer's additional vignette materials. No report, vignette, test or package code was changed.
- [x] M1.6 Produce a short discrepancy register linking every material claim to current evidence. Deliverable: [`docs/material-evidence-register.md`](docs/material-evidence-register.md), completed from source/test comparison at `f3d16db`. No code, tests, report templates or vignettes changed; no test suite was run.
- [x] M1.7 Propose the exact v0.1.0 scope and acceptance criteria. Deliverable: [`docs/release-scope-proposal-v0.1.0.md`](docs/release-scope-proposal-v0.1.0.md), approved by the maintainer on 2026-12-16. Decisions are recorded in `DECISIONS.md` D-010/D-011. The neutral ENGIH quintile display label is approved for the adapter; implementation remains a separate task.

**Exit criteria:** a compact, evidence-backed baseline and an approved definition of v0.1.0. No unresolved contradiction is silently treated as settled.

### M2 — Verify the scientific and computational core

**Status: PAUSED — temporarily reprioritised by the maintainer on 2026-12-16 while the report-review track is active. M2 remains in the v0.1.0 plan and is not cancelled.**

- [x] M2.1 Prioritise calculations by scientific consequence and dependency order. Deliverable: [`docs/core-verification-priorities.md`](docs/core-verification-priorities.md). Establishes the risk/dependency order, existing evidence and directed gaps; no code or tests changed.
- [ ] M2.2 Verify data contracts, keys, joins, units, missingness and audit-log behaviour. **PAUSED — resumes in step 3 of the guide (D-018), after the documentation.** Begin with cross-table validation and carrier/key integrity.
- [ ] M2.3 Verify adult-equivalent calculations and apparent-intake transformations.
- [ ] M2.4 Verify baseline composition, fortification vehicles, scenarios and compliance models.
- [ ] M2.5 Verify inadequacy and upper-level screening calculations, including stated limitations.
- [ ] M2.6 Verify complex-survey estimators, domain handling, intervals and presentation flags.
- [ ] M2.7 Check independent numerical anchors and invariants; distinguish independent references from tests derived from the implementation.
- [ ] M2.8 Resolve only defects that block the agreed v0.1.0 scope; defer enhancements.

**Exit criteria:** each in-scope core component has an evidence record, an acceptable result or a bounded defect list with an approved resolution.

### M3 — Review and consolidate the Quarto reports

**Status: ACTIVE — M3.3 and M3.4 are complete with bounded scope; M3.5 is the single active task. M3.4's safe-copy prerequisite is satisfied; implementation still requires item-specific maintainer authorization. See D-012 and [`docs/report-review-charter.md`](docs/report-review-charter.md).**

- [x] **M3.0 — Deliberation and review plan. DONE (2026-12-18).** The maintainer's observations were grouped into a prioritised question set in `docs/report-review-notes.md` §8: (1) trace original survey sheets into standard tables and composition/reference tables; (2) distinguish indispensable inputs from domain-only variables and partial result availability; (3) distinguish direct core use, adapters and report templates; (4) explain composition and parameter-table preparation. No design or implementation decision was made.
- [x] **M3.1 — Source and file map. DONE (2026-12-18).** Map the report sources and the ENGIH adapter inputs: Quarto documents, shared helpers, adapter R sources, original-sheet specifications, frozen parameter tables, data-raw generators, report inputs/labels/decisions, assets and generated outputs. Do not inspect or transfer microdata; do not alter files. Structural inventory recorded in `docs/report-review-notes.md` §§9–10.
- [x] **M3.2 — Data lineage and functional availability. DONE (2026-12-18; bounded limitation).** The lineage, availability behavior and denominator matrix are recorded in [`docs/report-review-notes.md`](docs/report-review-notes.md), §§11–17. The original analysis code fills absent household–vehicle combinations with zero; in the current core, households with no retained food records have unknown acquisition status, while a missing specific vehicle among households with other retained food records is `FALSE`. The questionnaire-level eligibility/response rule for R1 remains **Not determinable** from available evidence. This closure does not validate the original denominator or establish a defect.
- [x] **M3.3 — Critical review of rendered reports. DONE WITH BOUNDED LIMITATIONS (2026-12-19).** The agreed review scope is complete: Spanish ENGIH readiness/results reports and English synthetic-example readiness/results reports received the documented structural/editorial review; English readiness D6/D9 visual inspection is recorded in `docs/report-review-notes.md` §61 and English results visual inspection in §60. No same-analysis English ENGIH rendering exists; D-014's same-analysis bilingual rendering check remains a publication-stage gate. M3.3-19 (R3.2 folate CI) remains a bounded pending item, reconsiderable only if an already-existing safe aggregate output becomes available. Closure is not report acceptance, numerical reproduction or external scientific validation. The maintainer approved closure and transfer of editorial deliberations to M3.5 on 2026-12-19.
- [x] **M3.4 — Safe local-editing workflow. DONE (2026-12-19; bounded practical prerequisite).** Completed on an external practice copy: source/configuration/generated-output distinctions, QMD-to-R component relationships, one-line comment-only edit, diff inspection, restoration, and `diff -qr` verification. No tracked files, active templates, reports, calculations, methods, API, contracts, adapters or microdata were changed or used. No further generic editing exercises are required. Evidence: `docs/handoff.md` §45.
- [ ] **M3.5 — Editorial decisions and controlled changes. ACTIVE (2026-12-20).** Continue the item-by-item review recorded in `docs/report-review-notes.md` §§29–31 and 58–75. D1/D3 is implemented and verified in a same-configuration synthetic EN/ES render (§74). D2's bilingual AFE optional-input note is implemented in both readiness QMD sources after D2; its render and visual-verification gate remains pending (§75). M3.4's safe-copy prerequisite is complete. Further changes remain item-specific and require maintainer approval before implementation. Do not rerender merely to duplicate the reported real-data run. **2026-12-21:** the two-report consistency is closed (commits `57924d9` and `6483579`): the four QMD templates open with a visible paragraph naming the other report, four of the five verdict labels of `terms.csv` are now literally the headings of `results.qmd`, the snapshot of the verdict is accepted, and the report suite is green at 1,021 tests (full suite 3,898). The remaining gate of this task is the microdata render, whose acceptance criteria are in `docs/handoff.md` §0.
- [ ] M3.6 Consolidate conventions, report-maintenance instructions and the boundary between reports, core vignettes, adapter documentation and the separate ENGIH errata deliverable.

**Exit criteria:** the maintainer understands how both reports are assembled and can safely make or supervise local edits; substantive and presentation decisions are recorded; any accepted changes are verified; the maintainer explicitly decides whether to retain the reports as they are or adopt revisions. No report is considered accepted merely because it renders.

### M4 — Complete the user-facing package

**Status: PENDING.**

- [ ] M4.1 Reconcile README and examples with the actual public API.
- [ ] M4.2 Decide the minimum vignette set required for v0.1.0; do not automatically implement every historical vignette request.
- [ ] M4.3 Ensure a new user can install the package, understand the input contracts and run the synthetic example.
- [ ] M4.4 Document limitations, assumptions, external data responsibilities and adapter boundaries.
- [ ] M4.5 Review dependency declarations, package metadata, licensing and reproducibility.

**Exit criteria:** a competent R user outside the development process can understand the package's purpose, limits and basic workflow.

### M5 — Release-candidate gate

**Status: PENDING.**

- [ ] M5.1 Freeze the v0.1.0 scope and change list.
- [ ] M5.2 Run full tests, package checks, lint and CI on the release candidate.
- [ ] M5.3 Run independent numerical checks selected in M2.
- [ ] M5.4 Review installation and use in a clean environment.
- [ ] M5.5 Review documentation, examples, reports, NEWS and metadata as one product.
- [ ] M5.6 Record the maintainer's explicit release/no-release decision.

**Exit criteria:** a release candidate that meets the agreed gates. CRAN submission, rOpenSci review and WFP adoption remain separate later processes.

## Deferred unless scope is explicitly changed

- New features not required to complete or validate the agreed v0.1.0 core.
- Peru adapter and other country adapters.
- Interactive reporting and mapping features.
- Pkgdown, `codemeta.json` and v1.0 presentation work unless a release requirement proves otherwise.
- Broad refactoring or stylistic rewrites without a demonstrated defect.

## Current task queue

**Only active task:** M3.5 — editorial decisions and controlled changes. M3.3 was closed on 2026-12-19 with bounded limitations; M3.4 was completed on 2026-12-19 as a safe-copy editing prerequisite (§45 of `docs/handoff.md`). M3.6 remains pending. M2.2 remains paused under D-012 and resumes in step 3 of the guide (D-018).

M3.0 and M3.1 were completed on 2026-12-18. M3.2 is now **DONE with a bounded limitation**: the original script's zero-fill behavior and the current core's unknown/no-record behavior are documented in `docs/report-review-notes.md` §17; questionnaire-level eligibility/response semantics for R1 remain **Not determinable**. No code, method, adapter, template, data or report output was changed. Do not reopen this denominator reconciliation without new documentary evidence.

M3.3 is closed with bounded limitations as recorded in `docs/report-review-notes.md` §§58–61. Do not reopen completed reviews or compare numerical outputs between Spanish ENGIH reports and English synthetic examples. D-014's same-analysis bilingual rendering check remains a publication-stage gate. M3.4 is complete as recorded in `docs/handoff.md` §45; do not repeat generic editing exercises. M3.5 continues from the reconciled decision matrix in `docs/report-review-notes.md` §72. The D1/D3 explanation of “supported”/“enabled” and small domains is accepted, implemented and verified in the bilingual readiness sources and terms resources; the same-configuration synthetic EN/ES render and the maintainer's visual review are recorded in `docs/report-review-notes.md` §74 and `docs/handoff.md` §51. Do not repeat D1/D3 deliberation. D2's bilingual optional-input note is now implemented after D2 in both readiness QMD sources; its same-configuration synthetic EN/ES render and visual review remain the immediate verification gate, as recorded in `docs/report-review-notes.md` §75. After that gate, continue with the unresolved D9/D10 editorial item; do not begin it before D2 verification. M3.3-19 remains conditional on an already-existing safe aggregate output; do not run the pipeline or request microdata.

M2.2 remains **PAUSED**, not cancelled. Since D-018 (2026-12-23) it resumes in step 3 of the guide, after the documentation. Then resume using `docs/core-verification-priorities.md`, `docs/technical-architecture-map.md` and `docs/test-evidence-map.md`. The first technical question remains whether the contracts required by `validate_survey()` are covered by the real report/shared chain, including orphan household references and key integrity; this is an open question, not a confirmed defect.

The maintainer's manual checks of ENGIH households 1, 13 and 40 remain pending and separate from M2.2.

## Update rules for this roadmap

- Update status only when evidence changes.
- Record the date, evidence and reason for each material status change.
- Keep historical detail in the relevant design/review documents; keep this roadmap focused on present and next work.
- If priorities change, explain why and identify what was displaced.
- Never add a task merely because an old document contains an uncompleted checkbox.
- At session end, the handoff must name the single next action.
