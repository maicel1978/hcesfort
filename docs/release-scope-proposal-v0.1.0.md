# Propuesta de alcance y aceptación — HCESfort v0.1.0

**Estado:** ALCANCE APROBADO por el mantenedor el 2026-12-16. Las tareas de verificación y aceptación siguen pendientes.  
**Fecha:** 2026-12-16  
**Rama de referencia:** `desarrollo-v0.1`  
**HEAD de referencia:** `89267864000d51c99dff3f32cf2814f7a25d7eca` (baseline de la propuesta; la aprobación y actualización documental posterior quedan registradas en `DECISIONS.md` D-010/D-011).  
**Propósito:** fijar un objetivo de versión inicial defendible y evitar que el cierre del paquete se convierta en una auditoría o expansión indefinida.

## 1. Decisión propuesta

Definir v0.1.0 como la **primera versión estable del núcleo genérico de HCESfort**, acompañada por una demostración de integración con el adaptador ENGIH 2018. La versión no debe presentarse como una validación científica universal del método ni como una certificación de la encuesta ENGIH.

El objetivo inmediato es preparar un **release candidate v0.1.0**, no publicar todavía en CRAN ni declarar el proyecto científicamente validado en sentido amplio.

## 2. Qué forma parte de v0.1.0

### 2.1 Núcleo `hcesfort`

Incluir y estabilizar el producto que ya existe, sin ampliar funcionalidades:

- contratos, esquemas y validación de tablas estándar y de referencia;
- portador de datos, claves, trazabilidad y audit log;
- conversión de unidades, enlace con composición y tratamiento explícito de faltantes/no enlazados;
- equivalentes de adulto y cálculo de ingesta aparente;
- línea base sin fortificación, cobertura de vehículos y escenarios;
- estimación de riesgo nutricional como evaluación de *screening* basada en ingesta aparente;
- diseño y estimación con encuestas complejas;
- plantillas genéricas de informes de preparación (*readiness*) y resultados, en español e inglés;
- API pública, README, ejemplos y documentación mínima coherentes con el comportamiento real.

Se conserva la arquitectura survey-agnostic: el núcleo consume tablas y variables ya preparadas según sus contratos. No calcula ni certifica automáticamente variables upstream propias de cada encuesta.

### 2.2 Adaptador ENGIH 2018

Mantener `hcesfort.engih2018` como paquete compañero, en su propio repositorio y con su propio ciclo de versión. No incorporar su lectura de microdatos, diccionarios, parámetros ni decisiones específicas al núcleo genérico.

El adaptador se usa como **caso de integración real** para comprobar que el núcleo puede trabajar con una encuesta concreta. Su aceptación no convierte los datos o decisiones de ENGIH en defaults de HCESfort.

La integración ENGIH forma parte de la evidencia necesaria para aceptar el flujo de informes de esta versión, pero no se exige que el adaptador comparta el número de versión del núcleo ni que se publique al mismo tiempo.

### 2.3 Informes

Los dos informes genéricos siguen formando parte del producto:

- **Readiness:** disponibilidad, calidad, enlace y aptitud de los datos para sostener el análisis.
- **Results:** cobertura de vehículos, resultados de ingesta aparente, escenarios y contribuciones.

No son dos etapas de un pipeline que se pasen un HTML o un objeto intermedio: cada informe carga la misma configuración y vuelve a ejecutar la cadena compartida. Deben renderizarse desde la misma copia de trabajo y con entradas/decisiones idénticas.

El HTML generado es un artefacto de salida; las modificaciones reproducibles se hacen en las fuentes Quarto/R, no editando únicamente el HTML.

## 3. Qué queda fuera de v0.1.0

- Nuevas funciones, estimadores, modelos de fortificación o capacidades interactivas.
- Adaptadores para Perú u otros países.
- Rehacer el análisis original fuera de los defectos ya incluidos en la especificación A4.
- Refactorizaciones generales o cambios de API sin un defecto que los justifique.
- Reabrir decisiones metodológicas ya aprobadas solo para uniformar estilo.
- Una validación científica externa universal del método, que requiere datos, referencias y revisión especializada adicionales.
- Envío a CRAN, revisión formal rOpenSci/JOSS o adopción por WFP; son procesos posteriores y separados.

Los siguientes asuntos quedan como limitaciones explícitas de la aplicación ENGIH en v0.1, según el diseño aprobado del adaptador: E4 (regla de días con registro mantenida como default, con sensibilidad de siete días), E9 (regla de atípicos mantenida), E19 (contenido declarado en el empaque), E20 (filas del crosswalk que requieren revisión), E23 (harina de maíz sin escenario) y E25 (alimentos consumidos fuera del hogar no observados). E8 permanece como sensibilidad documentada mientras no se verifique el texto normativo. No se deben presentar estos puntos como corregidos.

## 4. Evidencia ENGIH que se conserva y cómo interpretarla

La documentación del adaptador define cuatro capas:

- **A1:** cifras de control y tablas agregadas por etapas del análisis original. Las tablas de etapas se conservan como referencia versionada; no contienen microdatos.
- **A2:** comprobaciones de lectura y construcción de las tablas estándar del adaptador frente a los controles de A1.
- **A3:** comparación de etapas de la cadena y de las cifras finales contra el análisis original, con tolerancias especificadas.
- **A4:** corrección progresiva de decisiones/errores, una por una, registrando cifras antes/después y comprobando direcciones esperadas.

**Evidencia histórica disponible:** el README de aceptación del adaptador registra A4 con 53/53 pruebas superadas el 2026-11-21, en el commit `10f77c2`; los resultados agregados se conservaron en `acceptance-results/step2/` mediante `c8fcd78`. El adaptador actual llegó después a `ff797b0`. La comparación entre ambos commits muestra la incorporación de la capa de informes, recursos bilingües, metadatos y archivos de resultados, pero no cambios posteriores en los módulos de cálculo del adaptador ni en los tests de aceptación A4. En el núcleo, la rama de desarrollo posterior a `main` contiene cambios documentales, no cambios de cálculo.

Por ello, la propuesta es **conservar A1–A4 como evidencia histórica válida para la cadena de cálculo que no cambió**, sin repetir toda la aceptación solo por haber cambiado de sesión o de asesor. Se reejecutará la parte afectada si cambia código de cálculo, datos de referencia, dependencias o contratos. La nueva capa de informes requiere su propia verificación: el handoff archivado del 2026-11-21 registra render Quarto en una encuesta sintética, no demuestra un render final con microdatos ENGIH reales.

**Límite científico esencial:** A1–A3 demuestran reproducción de una implementación previa; A4 comprueba cambios según las direcciones esperadas de la especificación. El diseño del adaptador advierte expresamente que esto valida la aritmética frente a otra implementación del mismo método, no el método científico en sí. No se afirmará que HCESfort tiene validación científica externa completa.

## 5. Criterios de aceptación para el release candidate

### G1 — Núcleo de software

- La versión y el API incluidos en v0.1.0 están definidos y documentados.
- Los contratos, clases, claves, audit log y flujos principales tienen evidencia en pruebas.
- La suite completa, `R CMD check`/ `devtools::check()`, lint y CI se ejecutan en el commit candidato y sus resultados quedan registrados con entorno/plataforma.
- No hay fallos sin resolver. Los skips están explicados y no se usan para ocultar fallos.
- No se repite una ejecución completa antes de este gate sin un cambio de código, dependencia, entorno o una duda concreta que lo justifique.

### G2 — Evidencia numérica y de aceptación

- Se preservan las referencias golden del núcleo, los cálculos manuales disponibles, las comparaciones seleccionadas con `survey` y los invariantes documentados.
- Se conserva la trazabilidad de A1–A4 a sus commits, tablas agregadas, hashes y entorno.
- Se comprueba que la cadena de cálculo no cambió después de la corrida histórica A4; si aparece un cambio material, se repite solo la aceptación afectada.
- **Comprobación humana pendiente:** el mantenedor realiza localmente la revisión manual independiente de los hogares 1, 13 y 40 mencionada en el handoff de Claude. Debe contrastar los pasos y resultados con la cadena del paquete, registrar qué se calculó y el criterio de concordancia, y dejar constancia de aceptación o discrepancia. Esta comprobación no se sustituye por pruebas escritas por el mismo implementador/IA.
- No se suben microdatos, identificadores ni resultados a nivel de hogar al repositorio público o a servicios externos.

### G3 — Informes con ENGIH real

- **Estado actualizado por el mantenedor el 2026-12-16:** los dos informes actuales (readiness y results) ya fueron renderizados con datos de ENGIH 2018 en su entorno local. Los archivos existen en la carpeta local del mantenedor; su contenido todavía no se ha inspeccionado en esta revisión. Este hecho es una declaración del mantenedor, no una verificación independiente del origen/configuración de los archivos.
- Revisar primero esos HTML existentes. No repetir el render solo para duplicar una ejecución ya realizada. Renderizar de nuevo únicamente si una corrección de fuente, un problema de reproducibilidad o la falta de una versión lingüística requerida lo hace necesario. La ruta inglesa debe verificarse sin asumir que ya se renderizó con datos reales.
- Ambos informes salen de la misma copia de trabajo y usan la misma configuración, tablas y decisiones.
- Las cantidades mostradas se trazan hasta los objetos/cálculos del adaptador y del núcleo; se revisan tablas, figuras, notas, intervalos, dominios, anexos, etiquetas y limitaciones.
- Registrar commits de núcleo/adaptador, versión de R/Quarto/dependencias, hashes de las entradas y `sessionInfo()` local. No publicar los microdatos ni archivos locales sensibles.
- Los tests de `knitr::knit()` y el render sintético se consideran evidencia complementaria, no sustitutos del render con ENGIH real.

### G4 — Etiquetas y decisiones ENGIH

- Resolver antes de aceptar/publicar los informes ENGIH la etiqueta de `QUINTIL`. En el adaptador actual, `labels.csv` usa «Quintil de gasto» / “Expenditure quintile”; la decisión vigente D-007 prohíbe atribuir esa semántica sin evidencia directa. La publicación del BCRD describe quintiles de ingreso corriente mensual per cápita, pero el vínculo exacto con el campo de microdatos `quintil` sigue sin demostrarse.
- Hasta disponer de diccionario o evidencia directa, no afirmar que el campo es de gasto ni que es de ingreso per cápita. La opción conservadora propuesta es una etiqueta neutral: «Quintil suministrado por la encuesta» / “Survey-provided quintile”, acompañada de una nota de que HCESfort no valida su construcción upstream. Requiere aprobación del mantenedor antes de cambiar el adaptador.
- Mantener explícitas las otras decisiones y límites de la encuesta; no inferir nuevas definiciones para `GRUPO_REGION` ni otras variables fuente sin trazabilidad.

### G5 — Documentación y experiencia básica

- README, ejemplos y documentación reflejan la API real y distinguen ingesta aparente de ingesta usual.
- La viñeta genérica versionada `vignettes/getting-started.Rmd` constituye el mínimo inicial propuesto para el núcleo.
- Los materiales adicionales referidos por el mantenedor (dos relacionados con los informes y uno de metodología/conversiones) se revisan en M4.2 antes de decidir si son viñetas del núcleo, documentación del adaptador o material separado. No se asume que los tres deban entrar en el núcleo.
- Un usuario de R fuera del equipo puede instalar el paquete, entender los contratos y ejecutar el ejemplo sintético sin necesitar microdatos ENGIH.

## 6. Entregables ENGIH separados del núcleo

### Tabla de erratas 12c.15

La especificación `hcesfort-project/docs/SPEC-12C15-TABLA-ERRATAS.md` define una comparación trazable entre cifras del informe original y del análisis corregido usando agregados privados de `acceptance-results/step2/`, con revisión de divulgación.

Propuesta de alcance:
- no es un componente del paquete `hcesfort` v0.1.0;
- sigue siendo un entregable separado del caso ENGIH y no se considera terminada;
- su publicación o envío queda condicionado a la lectura de los informes, trazabilidad de cada fila y revisión de celdas pequeñas/divulgación;
- puede diferirse respecto al release candidate del núcleo, pero no debe presentarse como un entregable ENGIH cerrado mientras siga pendiente.

### Mapa del paquete en español y materiales de comunicación

No son criterios de aceptación del núcleo salvo que el mantenedor los incorpore expresamente al conjunto documental v0.1.0. Se conservan como posibles entregables de usuario/comunicación posteriores a la estabilización.

## 7. Bloqueos actuales y asuntos que no bloquean por sí mismos

**Bloquean la aceptación del caso ENGIH/informes como demostración de v0.1:**
1. La comprobación manual local de hogares 1, 13 y 40, mientras siga pendiente.
2. La revisión de los dos informes existentes y la verificación de su procedencia/configuración; un nuevo render no es obligatorio si los artefactos actuales satisfacen la revisión.
3. La etiqueta de `QUINTIL`: ya se aprobó la etiqueta neutral «Quintil suministrado por la encuesta» / “Survey-provided quintile” mientras no exista documentación directa. Falta implementarla en el adaptador y revisar la nota explicativa.
4. Cualquier discrepancia numérica/interpretativa material que aparezca al revisar los informes.

**No bloquean por sí solos el núcleo genérico v0.1.0, si se declaran claramente:**
- la correspondencia semántica upstream de `QUINTIL`, siempre que el núcleo no la interprete y el informe ENGIH use una etiqueta neutral;
- la ausencia de una validación científica externa completa;
- la tabla de erratas 12c.15, que es un producto documental separado;
- la decisión final sobre materiales adicionales de viñetas, si la viñeta mínima y el resto de la documentación permiten el uso básico acordado.

Ninguno de estos puntos autoriza a presentar como terminado el informe ENGIH corregido ni a publicar una tabla de erratas sin revisión.

## 8. Secuencia propuesta después de aprobar el alcance

1. **M2 — núcleo:** ejecutar verificación dirigida por riesgo de contratos, conversiones, composición, AFE, ingesta aparente, baseline/escenarios, riesgo y estimadores; incluir la comprobación manual 1/13/40 en el caso ENGIH. No repetir pruebas exitosas sin razón.
2. **M3 — informes:** revisar los HTML existentes, resolver la etiqueta/dimensiones y reproducir los informes con ENGIH real en el entorno del mantenedor.
3. **M4 — documentación:** revisar README, viñetas adicionales y límites de uso; mantener separado el material genérico del específico ENGIH.
4. **M5 — gate:** congelar el candidato, ejecutar checks completos sobre el commit final, revisar trazabilidad y que el mantenedor decida explícitamente release/no-release.

## 9. Decisiones que se solicitan al mantenedor

1. Aprobar que v0.1.0 sea el **núcleo genérico HCESfort**, con el adaptador ENGIH como demostración separada de integración, no como parte del núcleo.
2. Aprobar que A1–A4 históricos se conserven sin repetición automática, sujetos a la comprobación de que el código de cálculo no cambió; verificar por separado el render real de informes y la prueba manual.
3. Confirmar que la tabla 12c.15 queda fuera del paquete núcleo y continúa como entregable separado del caso ENGIH.
4. Aprobar que los materiales adicionales de viñetas se clasifiquen después de inspeccionarlos, sin asumir que todos entran en el núcleo.
5. El mantenedor aprobó la etiqueta neutral para el campo ENGIH `quintil`; esta decisión queda registrada en `DECISIONS.md`, D-011. La implementación se realizará como tarea separada y acotada en el adaptador, no en el núcleo.

**Resultado:** las decisiones de alcance de esta propuesta fueron aprobadas por el mantenedor el 2026-12-16. La aprobación no significa que se hayan cumplido los criterios G1–G5 ni que el release candidate esté aceptado. M2–M5 y la revisión de informes siguen pendientes.

## 10. Revisión viva del paquete

Este documento registrará el estado actual del paquete, las preguntas y los pendientes. Las decisiones ya aprobadas se conservarán en `DECISIONS.md`.

### Revisión función por función

Para cada función se anotará qué hace, qué pruebas la cubren, qué comparaciones se hicieron con el análisis, qué límites quedan y qué cambio está propuesto.

Las pruebas se repetirán cuando cambie el código, los datos de referencia o las dependencias. No se darán por completadas sin evidencia.

### Preguntas y respuestas

- **¿Qué está verificado?** Se registrará con evidencia; todavía hay comprobaciones pendientes.
- **¿Qué falta por comprobar?** La revisión de funciones, las pruebas completas y las comparaciones pendientes.
- **¿Qué puede pasar a versiones futuras?** Se decidirá contigo; no se incorporará automáticamente.
- **¿Cómo se preparará rOpenSci?** Como paso separado, después de revisar el candidato; no se presenta como aprobación ya obtenida.

### Sitio y publicación

- El sitio todavía no está publicado; la dirección pkgdown consultada devuelve 404.
- No se borrará ni se reconstruirá sobre la carpeta `site/` existente.
- Antes de presentar o publicar el paquete se revisarán la documentación, los ejemplos, las pruebas y sus límites para que sean claros y sigan buenas prácticas.
- La publicación requiere una decisión expresa del mantenedor; preparar el sitio no equivale a publicarlo.
- Esta revisión documental no modifica el núcleo `R/`, `data/`, `data-raw/` ni las pruebas de cálculo.

### Reglas de edición

- Mostrar el texto exacto y la diferencia antes de cada cambio.
- El mantenedor aprobará cada cambio antes de aplicarlo.
- No se borrarán decisiones históricas ni archivos locales.
- El documento se actualizará cuando cambie el estado real, no solo cuando cambie una conversación.

### Límites

No puedo confirmar qué tenía en mente Claude al diseñarlo sin el texto de referencia. Esta sección sigue las indicaciones del mantenedor: revisión clara, preguntas y respuestas, versiones futuras, rOpenSci y facilidad de actualización.
