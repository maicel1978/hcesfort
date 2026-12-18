# M3 — Revisión y consolidación de los informes Quarto

**Estado:** M3.0 DONE; M3.1 DONE; M3.2 ACTIVE.  
**Fecha de apertura:** 2026-12-16.  
**Repositorio:** `maicel1978/hcesfort`.  
**Rama:** `desarrollo-v0.1`.  
**Decisión de secuenciación:** D-012 en `DECISIONS.md`.

## 1. Propósito

Comprender, debatir, evaluar y, solo cuando esté justificado y aprobado, mejorar los dos informes Quarto de HCESfort: **readiness** (preparación y diagnóstico de datos) y **results** (resultados e interpretación).

El mantenedor informó que ambos informes actuales fueron renderizados con datos de ENGIH 2018 de República Dominicana y describió el resultado como funcional, pero imperfecto. En la apertura de esta etapa, los HTML aún no habían sido inspeccionados. Una primera revisión estructural de ambos artefactos se completó el 2026-12-18; sus hallazgos, límites y pendientes están en [`docs/report-review-notes.md`](report-review-notes.md). Esa revisión no constituye una auditoría numérica completa ni validación científica independiente.

Los informes pueden ser la base de las viñetas y de la documentación de uso. Las decisiones tomadas aquí pueden propagarse al resto del proyecto. No se debe cerrar esta etapa por conseguir dos HTML visualmente agradables: deben ser correctos, inteligibles, mantenibles y coherentes con el alcance científico del paquete.

## 2. Principio rector

**Primero debatir; después inspeccionar; luego decidir; finalmente, si procede, editar.**

El mantenedor ya tiene convenciones, preguntas, preocupaciones y sugerencias que desea exponer. La siguiente sección debe comenzar escuchándolas. No debe pedir los archivos, imponer una lista de revisión ni proponer un rediseño antes de conocer esas observaciones.

Claude puede participar como interlocutor de contraste mediante las observaciones o respuestas que el mantenedor aporte. Las decisiones históricas de Claude son evidencia sobre cómo se construyeron los informes, no autoridad automática sobre cómo deben quedar. El asesor debe ofrecer juicio independiente, señalar desacuerdos y justificar alternativas.

## 3. Fases y secuencia

### M3.0 — Deliberación y plan de revisión (DONE)

1. Escuchar las observaciones, dudas, convenciones e ideas que el mantenedor ya tiene.
2. Permitir que exponga el contexto y sus argumentos sin convertir cada comentario inmediatamente en una tarea.
3. Distinguir hechos observados, preferencias, hipótesis, problemas confirmados y preguntas abiertas.
4. Agrupar temas: contenido/metodología, terminología, organización, diseño, reproducibilidad, arquitectura de archivos y mantenimiento local.
5. Contrastar las propuestas con el propósito de HCESfort, el flujo real del paquete y las limitaciones ya documentadas.
6. Acordar qué conviene inspeccionar y en qué orden.

**Criterio de salida:** existe una lista breve y priorizada de preguntas de revisión aceptada por el mantenedor. Cumplido el 2026-12-18 con las prioridades registradas en la sección 8 de `docs/report-review-notes.md`.

### M3.1 — Reconstrucción de fuentes y archivos (DONE)

Identificar la estructura real de los informes y del adaptador que los alimenta: archivos `.qmd`, includes, `_inputs.R`, `_chain.R`, helpers, registros de exhibits, CSS/SCSS, recursos, archivos de microdatos esperados, tablas de referencia, scripts que generan tablas congeladas, archivos de etiquetas/decisiones y configuración Quarto.

Distinguir fuentes mantenibles, recursos auxiliares, tablas generadas/congeladas, archivos de entrada externos, copias de plantillas instaladas en el proyecto local y artefactos de salida. No asumir que todos los archivos del directorio de renderizado son necesarios. No simplificar ni mover carpetas hasta conocer las dependencias. No acceder ni transferir microdatos.

**Criterio de salida:** inventario estructural de entradas externas, código del adaptador, generadores y tablas congeladas, fuentes/procedencia, controles de aceptación y archivos de informes. Cumplido el 2026-12-18; ver secciones 9 y 10 de `docs/report-review-notes.md`.

### M3.2 — Comprensión funcional y trazabilidad (ACTIVE)

Reconstruir el recorrido desde cada hoja/sección original hasta las tablas estándar `households`, `members` y `acquisitions`; las claves y relaciones entre ellas; las exclusiones, recodificaciones y supuestos; y la incorporación del crosswalk, composición y demás tablas de parámetros. Después, determinar qué variables son indispensables para el contrato, cuáles habilitan dominios y qué resultados sobreviven cuando faltan variables o datos.

Distinguir el uso directo de las funciones del core, el adaptador de encuesta y las plantillas de informe. Separar posibilidad técnica, flujo recomendado y flujo documentado. Revisar la coherencia entre entradas compartidas, readiness/results, funciones, tablas, indicadores y figuras.

### M3.3 — Revisión crítica de los resultados renderizados

Revisar los HTML existentes cuando el mantenedor los proporcione, sin solicitar microdatos ni archivos individuales de hogares.

Evaluar por separado:
- corrección y coherencia de cantidades;
- terminología y definiciones;
- interpretación metodológica;
- notas, caveats y limitaciones;
- orden, claridad y redundancia;
- tablas, figuras, indicadores y legibilidad;
- consistencia entre readiness y results;
- idioma y coherencia de versiones;
- divulgación y riesgo asociado a celdas pequeñas.

Clasificar cada hallazgo como **Confirmado**, **Documentado, no verificado**, **Pendiente** o **No determinable**. Separar defectos metodológicos, numéricos, de configuración, editoriales y meramente estéticos.

### M3.4 — Aprendizaje de edición y mantenimiento local

El objetivo explícito es que el mantenedor pueda manejar los archivos en su PC y realizar ajustes razonados sin depender de una IA para cada cambio.

Trabajar primero con copias locales. Enseñar cómo localizar la fuente de una sección, reconocer dependencias, distinguir HTML generado de `.qmd`/helpers, modificar CSS/recursos, hacer cambios pequeños, revisar el diff, renderizar solo el informe afectado y volver a una copia conocida como buena.

Una edición manual del HTML generado normalmente no será persistente: los cambios destinados a mantenerse deben hacerse en las fuentes y luego renderizarse.

### M3.5 — Decisiones e implementación controlada

Cada cambio potencial se debate y registra antes de modificar fuentes: problema, evidencia, alternativa de no cambiar, archivos afectados, impacto sobre ambos informes/adaptador/viñetas, verificación y autorización requerida.

El mantenedor decide si conserva los informes como están, adopta cambios o los difiere. Implementar únicamente cambios aceptados. No ampliar el trabajo a métodos estadísticos, API, contratos o código del núcleo sin un proceso de aprobación separado.

### M3.6 — Consolidación y relación con la documentación

Documentar convenciones aprobadas y una guía de mantenimiento. Clasificar materiales como viñetas genéricas del núcleo, documentación específica del adaptador ENGIH, documentación de informes o productos separados como la tabla de erratas 12c.15. No trasladar automáticamente secciones a viñetas sin determinar audiencia, propósito y generalidad.

## 4. Límites y salvaguardas

- Trabajar únicamente en `desarrollo-v0.1`; `main` permanece de solo lectura.
- No modificar código del núcleo, métodos estadísticos, API ni contratos durante la deliberación.
- No alterar plantillas vivas ni recursos del adaptador sin autorización específica.
- No volver a renderizar para duplicar una ejecución que el mantenedor ya informa realizada.
- Renderizar de nuevo solo si una corrección aceptada, una laguna de reproducibilidad o una versión necesaria lo justifica.
- No solicitar ni transferir microdatos ENGIH ni archivos a nivel de hogar.
- No publicar agregados sin revisar riesgo de divulgación y celdas pequeñas.
- Mantener los informes actuales y sus fuentes como referencia hasta aceptar los cambios.
- No asumir que una mejora visual equivale a una mejora metodológica.
- No convertir preferencias estéticas en requisitos del paquete sin justificación.
- No abrir tareas paralelas que interfieran con la única línea activa.

## 5. Contexto técnico conocido

- HCESfort es un paquete R componible y survey-agnostic; la integración específica de ENGIH pertenece al adaptador.
- `use_report_template(path, lang)` copia plantillas al proyecto local; no ejecuta el render.
- Quarto realiza el render separadamente.
- Readiness y results ejecutan `_inputs.R` y vuelven a ejecutar `_chain.R` por separado.
- No existe traspaso de HTML ni de objetos serializados entre ambos.
- Readiness no es únicamente limpieza: con entradas esenciales puede calcular AFE, conversión, baseline, linkage, ingesta aparente, ladder y comprobaciones de preparación.
- Los tests basados en `knitr::knit()` no demuestran por sí solos un render completo con Quarto.
- La revisión de los informes no equivale a validación científica externa ni convierte ingesta aparente en ingesta usual.
- D-011 ya aprobó la etiqueta neutral ENGIH `quintil`: «Quintil suministrado por la encuesta» / “Survey-provided quintile”. Implementarla en el adaptador sigue siendo tarea separada y no autoriza a reinterpretar el dato fuente.

## 6. Relación con el roadmap

M3.2 es la única tarea activa mientras se desarrolla esta etapa. M2.2 — contratos, llaves, joins, unidades, faltantes y audit log — queda **PAUSADA**, no cancelada. Se reanuda cuando el mantenedor cierre la revisión de informes o decida expresamente otra secuencia.

M3 no amplía por sí mismo el alcance aprobado de v0.1.0 en D-010. La tabla de erratas 12c.15 sigue siendo un entregable ENGIH separado del núcleo.

## 7. Primera instrucción para la próxima sección

Recuperar primero los documentos operativos del repositorio y verificar rama/HEAD. Leer también [`docs/report-review-notes.md`](report-review-notes.md). M3.0 sigue activa hasta que el mantenedor acepte una lista breve y priorizada de preguntas de revisión. La siguiente sección debe consolidar y acordar esa lista a partir de las observaciones ya recibidas y de los hallazgos guardados.

No volver a solicitar los HTML ni repetir la inspección estructural general. Revisar fuentes, tablas o figuras concretas solo cuando una pregunta acordada lo requiera.
