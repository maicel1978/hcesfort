# M2.1 — Prioridades para verificar el núcleo HCESfort

**Estado:** plan de verificación aprobado por alcance D-010; M2.1 deliverable.  
**Fecha:** 2026-12-16  
**Rama:** `desarrollo-v0.1`  
**Propósito:** ordenar las comprobaciones del núcleo v0.1.0 por consecuencia científica/técnica y dependencia del flujo. Este documento prioriza; no declara verificadas las funciones ni ejecuta pruebas.

## 1. Regla de priorización

Seguir el orden de dependencia de la cadena real, no el orden alfabético de funciones o el número de tests. Una falla temprana en llaves, unidades o pérdida de registros puede contaminar todos los resultados posteriores. Las pruebas existentes se reutilizan; cada comprobación nueva debe resolver una incertidumbre concreta.

Categorías de evidencia que deben mantenerse separadas:
- **Contrato/estructura:** columnas, tipos, claves, cardinalidad, clases y condiciones de entrada/salida.
- **Numérica local:** cálculos manuales en fixtures pequeños y valores esperados calculados independientemente.
- **Comparación externa de implementación:** por ejemplo, estimadores contrastados con `survey`.
- **Invariantes:** conservación, monotonía, escalado, independencia del orden de filas.
- **Aceptación ENGIH:** A1–A4 históricos para la integración específica; no equivalen a validación científica externa.
- **Comprobación humana:** cálculo manual local con los hogares 1, 13 y 40; pendiente, sin transferir microdatos.

## 2. Orden de trabajo

| Prioridad / tarea | Componente y dependencia | Riesgo si falla | Evidencia ya identificada | Trabajo dirigido que falta |
|---|---|---|---|---|
| **P0 — M2.2a** | Contratos de hogares, miembros y adquisiciones; `validate_survey()`; claves, referencias cruzadas y `hces_tbl`/audit carrier. | Alto: hogares huérfanos, duplicaciones, pérdida de filas o pérdida de auditoría se propagan a denominadores, AFE e ingesta. | `test-validate-survey.R`, `test-schema-engine.R`, `test-carrier-key.R`, `test-audit-carrier.R`, `test-audit-summary.R`. | Trazar una matriz breve de validaciones exigidas por el contrato frente a validaciones que realmente se invocan en el recorrido público/informes. Resolver la observación: `inst/report/_chain.R` no llama expresamente a `validate_survey()`; probar específicamente las comprobaciones cruzadas de ID y hogares huérfanos. No asumir defecto antes de comparar. |
| **P0 — M2.2b** | Conversión de cantidades y días, jerarquía de factores/unidades, linkage/crosswalk, porción comestible, faltantes y cobertura; `convert_units()`, `link_composition()`, `linkage_ladder()`. | Alto: errores de gramos/día, unidad o correspondencia alteran ingesta, cobertura, vehículos y escenarios; pérdidas silenciosas invalidan denominadores. | `test-convert-units.R`, `test-link-composition.R`, `test-check-crosswalk.R`, `test-missing-values.R`, `test-linkage-ladder.R`; cálculos manuales e invariantes descritos en el mapa de pruebas. | Verificar casos límite relevantes: factor genérico vs específico, conteo vs masa/volumen, factor ausente, cantidad/día ausente, joins de cardinalidad y conservación de registros no enlazados. Comprobar que logs y estados cuantifican lo que se retiene/excluye. |
| **P1 — M2.3** | AFE y convergencia hacia ingesta aparente; `adult_equivalents()`, `apparent_intake()`. | Alto: errores por edad/sexo, referencias energéticas, embarazo/lactancia, hogares sin miembros o sin adquisiciones alteran el denominador de todos los nutrientes. | `test-adult-equivalents.R`, `test-afe-infants.R`, `test-afe-pregnancy.R`, `test-apparent-intake.R`; fixtures y comprobaciones de escalado/orden. | Recalcular a mano casos pequeños de fronteras y faltantes; comprobar la agregación por hogar, el tratamiento de miembros sin requerimiento y los hogares sin ingesta estimable. Mantener la limitación: ingesta aparente no es ingesta usual. La prueba manual ENGIH de hogares 1, 13 y 40 sigue pendiente del mantenedor y es evidencia separada. |
| **P1 — M2.4** | Baseline sin fortificar, vehículos, cantidades fortificables, escenarios y modelos de cumplimiento; `unfortified_baseline()`, `vehicle_coverage()`, `apply_scenario()`. | Alto: errores cambian cuánto nutriente se atribuye al fondo dietario o a fortificación y, por tanto, efectos de escenarios. | `test-unfortified-baseline.R`, `test-vehicle-coverage.R`, `test-apply-scenario.R`, `test-scenario-states.R`; golden example y descomposición baseline + addition. | Comprobar reglas de sustracción/reemplazo con cálculos independientes; separar adquirido, enlazado y fortificable; probar los límites de `average_content` y `all_or_nothing`; confirmar monotonicidad y que cada escenario usa el mismo baseline declarado. |
| **P1 — M2.5** | Riesgo de inadecuación y niveles superiores; `inadequacy()`, `above_ul()`. | Alto: puede cambiar la interpretación pública de riesgo, exceso y efectos de fortificación. | `test-inadequacy.R`, `test-above-ul.R`, `test-risk-states.R`; comparaciones seleccionadas con `survey`, puntos de corte y comprobaciones de límites. | Verificar por nutriente el método que corresponde (cut-point/probabilidad), requisitos, biodisponibilidad, forma química y diferencia entre nutriente añadido y total. Comprobar gates/estados de cobertura. Reafirmar en salidas y auditoría que las estimaciones basadas en adquisición aparente son *screening*, no prevalencias sobre ingesta usual. |
| **P1 — M2.6** | Diseño complejo, dominios, PSU solitaria, grados de libertad, intervalos y presentación; `as_hces_design()` y estimadores. | Alto: errores de diseño/varianza pueden hacer inválidos intervalos, comparaciones y supresión de resultados. | `test-estimate.R`, `test-estimate-intervals.R`, `test-estimate-unlinked.R`, `test-korn-graubard.R`, `test-flag-presentation.R`; comparaciones con funciones de `survey`. | Revisar que el diseño completo se conserva y los subgrupos son dominios; comprobar política explícita para PSU solitaria; verificar límites de IC, df por diseño/dominio y reglas de supresión/precisión. Distinguir resultados de funciones del paquete de los que se obtienen directamente con `survey`. |
| **P2 — M2.7** | Anclas numéricas independientes e invariantes transversales. | Alto como riesgo residual: una suite internamente consistente puede compartir el mismo supuesto erróneo. | Golden example independiente de funciones HCESfort para la cadena definida; cálculos manuales; comparaciones `survey`; fuentes de referencia con checksums y citas de tabla/página. | Seleccionar pocas anclas de alto impacto, rastrear su independencia real y volver a calcularlas de forma independiente. No convertir igualdad con el análisis original en validación científica. Documentar huecos donde no existe una referencia externa apropiada. |
| **P2 — M2.8** | Triage y resolución de defectos que bloqueen el alcance aprobado. | Riesgo de scope drift si se corrigen asuntos que no impiden v0.1.0. | D-010, D-011; decisiones metodológicas vigentes e issues de los mapas. | Solo elevar defectos confirmados con impacto, evidencia reproducible, prueba dirigida y solución aprobada. Diferir mejoras y no reinterpretar los asuntos upstream del adaptador como problemas del núcleo. |

## 3. Qué no se repetirá sin causa

- No ejecutar otra vez la suite completa solo porque cambió la sesión o el asesor. La última cifra completa comunicada por el mantenedor y la evidencia histórica A1–A4 se conservan con sus límites; el gate final G1 sí requerirá una corrida completa sobre el commit candidato.
- No repetir A1–A4 en el adaptador si los módulos de cálculo, datos de referencia, contratos y dependencias que sostienen esos resultados no cambiaron. Si uno cambia, repetir solo las etapas afectadas y rastrear hasta las cifras finales.
- No rerenderizar los informes ahora solo para duplicar el render real ya informado por el mantenedor. Inspeccionar primero los HTML actuales en M3; renderizar de nuevo solo si una corrección o comprobación de reproducibilidad lo requiere.
- No inspeccionar, transferir ni almacenar microdatos ENGIH en este repositorio o en servicios externos.

## 4. Entregables y criterio de salida de M2.1

M2.1 queda satisfecho cuando:
1. las verificaciones están ordenadas por dependencia y riesgo, como en la tabla anterior;
2. cada bloque posterior tiene identificadas sus pruebas existentes y su incertidumbre dirigida;
3. se distinguen cálculos independientes, comparaciones de implementación e invariantes;
4. quedan separados los controles que solo puede ejecutar el mantenedor en su entorno autorizado;
5. no se han cambiado código, métodos, API, contratos ni tests durante la priorización.

**Siguiente tarea dentro de M2 (actualmente en pausa):** M2.2 — verificar contratos, llaves, joins, unidades, faltantes y audit log empezando por P0a/P0b. Esta etapa de priorización no declara esos componentes ya verificados. Por decisión D-012, M2.2 no es la tarea activa inmediata: primero se desarrolla M3.0 y la revisión/consolidación de los informes Quarto. Al cerrar esa etapa, M2.2 se reanuda salvo nueva decisión del mantenedor.
