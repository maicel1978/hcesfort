# M3 — Notas consolidadas de revisión de los informes

**Última actualización:** 2026-12-18  
**Repositorio:** `maicel1978/hcesfort`  
**Rama:** `desarrollo-v0.1`  
**Estado:** documento de trabajo acumulativo; no constituye aprobación de cambios.

## Propósito y límites

Conservar la evidencia reunida al revisar los HTML existentes de `readiness` y `results`, las observaciones del mantenedor y las cuestiones que deben debatirse. Evitar repetir inspecciones costosas y separar errores computacionales de configuración, presentación, interpretación y decisiones metodológicas.

Los HTML fueron inspeccionados estructuralmente. No se modificaron las fuentes del proyecto, no se ejecutaron pruebas, no se re-renderizaron los informes y no se analizaron microdatos ni archivos individuales de hogares. Esta revisión no es una validación científica independiente.

## 1. Flujo reconstruido

`archivos de encuesta → adaptador ENGIH → entradas/tablas estándar → core hcesfort → readiness y results`

- El adaptador prepara una encuesta concreta para las entradas del core; HCESfort no es un importador automático de microdatos nacionales.
- `use_report_template(path, lang)` copia plantillas y recursos; no ejecuta Quarto.
- `readiness.qmd` y `results.qmd` ejecutan sus entradas y la cadena `_chain.R` separadamente. No se debe asumir que results reutiliza objetos calculados por readiness ni que lee su HTML.
- Cuando existen las entradas esenciales, la cadena puede construir diseño, AFE, gramos, baseline, linkage, ingesta aparente, ladder, controles de readiness y plausibilidad energética.
- `readiness_verdict()` produce disponibilidad/razones por sección y dominio; no un veredicto global PROCEED/CAUTION/NO PROCEED. La descripción contraria del borrador antiguo del glosario no corresponde al código actual.

## 2. Readiness

Estructura observada: Veredicto, Variables, Cantidad y calidad mínimas, Escalera, Cola, Regla de parada, Plausibilidad energética, Decisiones y Apéndice. El HTML contiene 11 tablas y 2 imágenes.

Secciones/objetos identificados:

- D1: disponibilidad por sección/dominio.
- D2: inventario del subconjunto.
- D3: comprobaciones.
- D3.1: cola de valores de nutrientes faltantes.
- D4: escalera de linkage.
- D5: cola de alimentos no enlazados.
- D6: curva acumulada de cobertura.
- D7: cobertura nacional/regla de parada.
- D8: cobertura por región/quintil.
- D9: plausibilidad energética.
- D10: decisiones y supuestos.
- DA1: inventario completo.

### D3.1 y D5 son colas distintas

- D3.1 se construye con `missing_values(content, households, choices$nutrients)`: alimentos que ya tienen enlace de composición, pero presentan valores ausentes de uno o más nutrientes.
- D5 se construye con `unmatched_foods(content, households)`: registros/alimentos que no se han podido enlazar o resolver. Entre las razones observadas figuran problemas de cantidad, unidad, factores, densidad, peso por pieza, participación del hogar, ausencia en crosswalk, falta de validación o porción comestible ausente.
- No deben fusionarse: una cola trata problemas de enlace/resolución; la otra, datos nutricionales ausentes después del enlace.

### D5: cola y experiencia de trabajo del mantenedor

- La tabla mostraba 731 alimentos; el informe indica que representan aproximadamente el 1,4 % de los gramos incluidos que permanecen sin enlace.
- `unmatched_foods()` admite orden por `grams` (predeterminado), `records` o `expenditure`. Devuelve medidas como número de registros, número sin enlace, número sin gramos, hogares, gramos, gasto y proporciones acumuladas.
- El informe llama a `unmatched_foods(content, households)` sin especificar el orden: la vista actual usa gramos.
- Los registros sin gramos no contribuyen a una curva de gramos, aunque pueden seguir siendo relevantes en la tabla.
- El informe ENGIH no presenta gasto en la curva actual.

**Observación del mantenedor (2026-12-18):** no recuerda un único criterio de priorización en Excel; miraba varias columnas. La repetición/frecuencia de un alimento era una señal importante: si el caldo de pollo aparecía muchas veces, convenía resolverlo. También pesó varios plátanos para estimar el peso medio de una unidad, motivado por la recurrencia de ese alimento. No recuerda un orden exacto ni todo el sistema.

**Implicación de diseño, aún no aprobada:** mantener visibles varias métricas y permitir ordenar/filtrar por ellas. La frecuencia de registros parece una vista especialmente útil para reflejar la práctica recordada; no debe imponerse como criterio exclusivo. Cuando estén disponibles, conservar número de registros, hogares, gramos, gasto, casos sin resolver y razón del problema. Mantener también la vista por gramos. No inventar una puntuación compuesta ni asumir priorización por importancia nutricional.

### D6: curva visualmente plana

- La curva representa gramos ponderados acumulados, no cantidad de registros ni hogares.
- Comienza cerca de 99 % y llega a 100 %; el 1,4 % aproximado de gramos sin enlace explica que la mejora se vea pequeña en un eje 0–100 %. Esto no demuestra un error.
- La métrica actual no refleja por completo el trabajo del analista, que también priorizaba por recurrencia.
- Antes de rediseñarla, definir qué significa progreso operativo. Podrían compararse vistas de gramos, registros u hogares, solo si las métricas disponibles permiten interpretarlas correctamente.

### D7 y D1: configuración intencional

En la configuración del adaptador ENGIH se observaron:

```r
min_coverage = 0
min_records_used = 0
min_linked_share = 0
max_small_cells = 1
```

El registro de decisiones ENGIH indica que no se fijaron umbrales mínimos de cobertura, registros usados o gramos enlazados y que no se deshabilitaron dominios por celdas pequeñas.

- D7 con 0 % y D1 con secciones/dominios habilitados son consistentes con esa configuración; no se ha demostrado un bug aritmético.
- La comunicación sí puede inducir a confusión: “habilitado” significa calculable con las opciones dadas, no calidad ni validez científica asegurada.
- La presentación debería aclarar que no se estableció un umbral mínimo de vinculación/cobertura. No inventar umbrales; requieren fundamento y decisión del analista.

### D9, D10 y apéndice

- D9 es la figura de plausibilidad energética ponderada por AFE, con límites de plausibilidad; no se identificó un error confirmado.
- D10 contiene 14 decisiones/supuestos de la aplicación ENGIH. Su función es trazabilidad. No eliminarlo por parecer ruido; evaluar un título más claro, por ejemplo “Decisiones y supuestos de esta aplicación”, un resumen en el cuerpo y detalle en anexo/metadata.
- DA1 (inventario completo) y D2 (subconjunto) no son duplicados exactos; se necesita explicar mejor su diferencia.
- Que D3/D4/D6/D10 resulten difíciles de entender es una observación de comunicación pendiente, no evidencia automática de fallo de cálculo.

## 3. Results

Estructura observada: Hallazgos principales, cobertura de vehículos, ingesta aparente inadecuada, escenarios, aporte por grupos, nota técnica, sensibilidad de vitamina A en azúcar y apéndice de tablas. El HTML contiene 23 imágenes y 27 tablas.

- La ingesta aparente se calcula a nivel de hogar/AFE; no es ingesta usual individual.
- Los resultados sirven para comparación/screening entre escenarios aplicados a los mismos datos; no deben presentarse como prevalencia de inadecuación individual.
- “Hallazgos principales” incluye una figura R0 y una cautela, pero no ofrece una síntesis interpretativa sustancial. Se puede mejorar la explicación sin fabricar conclusiones ni sobrecargar.
- Las tablas de escenarios son largas. La interactividad futura solo se justifica si facilita comparaciones sin ocultar unidades, supuestos ni diferencias.
- RT2 corresponde a una referencia generalizable de estándar de presentación (Parker et al., NCHS); no eliminarla solo porque aparezca en el caso dominicano.

### Nota de sensibilidad de vitamina A

La nota sobre vitamina A en azúcar fue añadida por `hcesfort.engih2018::engih2018_report()`. El comentario HTML indica que presenta cifras fijas de la corrida `e8_palmitate` (21-11-2026; adaptador `10f77c2`) y no recalcula la sensibilidad al renderizar. Compara la interpretación de NORDOM 602 como retinol frente a retinyl palmitate. Es contenido específico del adaptador/caso ENGIH, no una regla general de la plantilla core.

## 4. Glosario antiguo: no usar todavía como autoridad

El borrador `glossary.md` contiene problemas que requieren conciliación con el código y documentación vigentes:

- atribuye a `readiness_verdict()` tres estados globales que la función actual no devuelve;
- define “prevalencia de inadecuación” a partir de apparent intake del hogar por debajo del EAR, contradiciendo las advertencias del README y `R/inadequacy.R`;
- afirma que AFE “elimina sesgo”, formulación excesiva;
- incluye otras afirmaciones sobre flujo, plantillas y autoridad que deben contrastarse.

No armonizar aún. Contrastar primero términos como consumo/ingesta aparente, hogar, EMA/AFE, EAR, UL, cobertura, alimento fortificable y fortificado con código, README/manual, vignettes, informes y material del adaptador.

## 5. Clasificación para evitar falsos positivos

Usar estas categorías en la continuación:

1. **Error computacional confirmado:** discrepancia reproducible frente a especificación/valor esperado.
2. **Configuración deliberada:** comportamiento producido por opciones explícitas; puede requerir explicación, pero no es automáticamente bug.
3. **Problema de presentación/interpretación:** el título, etiqueta, figura o explicación no comunica bien su significado.
4. **Decisión metodológica pendiente:** falta fuente, criterio o autorización.
5. **No determinable:** evidencia insuficiente.

Por ahora, D7/D1 se clasifican como configuración deliberada con una posible deficiencia de comunicación, no como error computacional. D6 parece una limitación de la métrica/visualización respecto al flujo de trabajo, no un error demostrado.

## 6. Pendientes de revisión

- Continuar la revisión detallada de `results` por secciones/tablas, sin volver a comenzar por la extracción completa del HTML.
- Profundizar en `_results.R`, funciones, tablas y figuras cuando una observación requiera rastrear su origen.
- Contrastar cantidades seleccionadas con referencias/controles independientes solo cuando exista una razón concreta.
- Revisar terminología en código, README/manual, vignettes e informes antes de editar el glosario.
- Elaborar una especificación conceptual breve para D3.1 y D5: propósito, columnas, ordenaciones, filtros, significado del progreso y límites. La frecuencia de registros debe figurar como vista potencialmente prioritaria, no como regla ya aprobada.
- Mantener como posibilidad futura una herramienta interactiva/editable/guardable; primero validar flujo y métricas, después juzgar el valor de la interactividad.
- M2.2 sigue PAUSADA por D-012. Al retomarla, comenzar por contratos de hogares/miembros/adquisiciones, referencias, claves, joins, orden y multiplicación; después conversiones, unidades, crosswalk, missingness, cobertura y auditoría.

## 7. Continuidad y salvaguardas

- Repositorio: `https://github.com/maicel1978/hcesfort`; rama de trabajo: `desarrollo-v0.1`.
- Leer `START-HERE.md`, `AGENTS.md`, `ROADMAP.md`, `DECISIONS.md` y `docs/handoff.md` al iniciar una nueva sección; comprobar rama, HEAD y estado local.
- No tocar `main`; no ampliar alcance ni modificar código/métodos/APIs/contratos sin aprobación pertinente.
- No solicitar ni transferir microdatos ENGIH ni datos individuales de hogares.
- Mantener separadas observaciones, hechos confirmados, recomendaciones, decisiones y pendientes.

**Punto seguro:** hay una primera revisión estructural de ambos HTML y una clasificación inicial de las dudas. No se ha demostrado un nuevo error computacional a partir de los problemas de presentación discutidos. La cola necesita ser evaluada según el flujo real del analista, con frecuencia de registros y otras métricas visibles. La siguiente sección debe acordar una lista priorizada de preguntas de revisión y continuar desde estas notas, sin repetir inspecciones ya realizadas.


## 7. Trazabilidad técnica de las colas D5 y D3.1 (2026-12-18)

Esta ampliación responde a la autorización del mantenedor de continuar por la cola de trabajo, empezando por reconstruir D5 y D3.1. Se inspeccionaron las funciones del core y los tests correspondientes en la rama `desarrollo-v0.1`. No se ejecutaron tests ni se modificó código.

### D5 — qué significa realmente cada recuento

Fuentes: `R/unmatched.R`, `R/unmatched-helpers.R`, `R/record-measures.R`, `inst/report/_readiness.R`; tests: `tests/testthat/test-unmatched-foods.R` y `tests/testthat/test-report-readiness.R`.

- La función recibe los registros incluidos (`include = TRUE`) y devuelve una fila por alimento que tiene al menos un registro no validado/enlazado.
- `n_records` cuenta **todos los registros incluidos de ese alimento**, también los que sí están validados.
- `n_not_linked` cuenta solo los registros incluidos que siguen sin validar/enlazar. Es el recuento usado por `order = "records"`.
- `n_households` cuenta hogares con al menos un registro no enlazado de ese alimento; no es el total de hogares donde aparece el alimento.
- `n_no_grams` cuenta los registros incluidos del alimento sin gramos; `qty_g_d_not_linked` y el gasto corresponden a los registros no enlazados.
- `order = "records"` ordena por `n_not_linked` descendente y, en empate, por gramos no enlazados; **no** ordena por `n_records` (todas las apariciones incluidas).
- El informe llama `unmatched_foods(content, households)` sin `order`, por lo que utiliza `grams`.
- `format_queue()` en `inst/report/_readiness.R` no muestra `n_records`, `n_households`, `n_no_grams` ni la cantidad ponderada en gramos como columna explícita; sí muestra `n_not_linked`, razones, unidades sin gramos y participaciones/cobertura acumulada. La información calculada por el core no está plenamente expuesta en la tabla D5.

**Consecuencia para el recuerdo del mantenedor:** su criterio práctico de recurrencia podría corresponder a `n_records`, pero el orden por registros que existe hoy corresponde a `n_not_linked`. No son equivalentes. El ejemplo del caldo de pollo no permite decidir todavía cuál de esos dos recuentos guiaba la priorización en Excel. Conviene mostrar ambos y no cambiar el significado de la ordenación existente sin una decisión explícita.

### D3.1 — qué cuenta y cómo prioriza

Fuentes: `R/missing-values.R`, `inst/report/_readiness.R`; tests: `tests/testthat/test-missing-values.R` y `tests/testthat/test-report-readiness.R`.

- Se calcula por nutriente y alimento, usando solo registros incluidos y validados/enlazados cuya columna de ese nutriente está ausente.
- `n_records` y `n_households` se refieren a los registros/hogares con ese valor nutricional faltante, no a todas las apariciones del alimento.
- `qty_edible_g_d` son gramos comestibles por día ponderados por el peso del hogar. `share_grams` usa como denominador los gramos comestibles de todos los registros incluidos y enlazados.
- La ordenación es por gramos comestibles ponderados descendentes, luego número de registros y código del alimento. No hay parámetro de ordenación alternativo.
- La documentación de la función advierte expresamente que los gramos no miden la importancia nutricional del faltante: un alimento de poco peso, pero concentrado en un nutriente (por ejemplo, hígado y vitamina A), puede ser decisivo. La cola hace visible el problema para que lo evalúe una persona con conocimiento del alimento.
- La tabla del informe ya expone nutriente, alimento, registros, hogares, participación de gramos sin valor y cobertura acumulada tras completar alimentos.

### Cobertura de los tests

- `test-unmatched-foods.R` comprueba el orden alternativo por registros y gasto, recuentos, participaciones y acumulados. En ese test, “por registros” significa `n_not_linked`, conforme a la implementación.
- `test-missing-values.R` comprueba recuentos y orden por gramos, además de la lógica por nutriente; no hay una opción alternativa de orden.
- `test-report-readiness.R` comprueba que D5 y D3.1 se generen y que los acumulados sean coherentes, pero no exige que D5 muestre `n_records` ni `n_households`.

### Clasificación y límites

- **Confirmado:** hay diferencia semántica entre `n_records` y `n_not_linked`; la vista D5 usa gramos por defecto y omite medidas que el core calcula.
- **Confirmado:** D3.1 ya presenta registros y hogares afectados, pero su prioridad principal es gramos y se separa por nutriente.
- **No es un error computacional demostrado:** los cálculos y las ordenaciones corresponden a sus contratos documentados y están cubiertos por tests existentes.
- **Pregunta de diseño pendiente:** si el flujo operativo debe destacar frecuencia total del alimento (`n_records`), cantidad de registros no resueltos (`n_not_linked`), hogares afectados, gramos, o permitir alternar estas vistas. No hay evidencia suficiente para introducir una puntuación compuesta ni un orden por importancia nutricional automática.
- **Límite importante:** las medidas actuales respetan `include = TRUE`; no se debe asumir que equivalen a todas las menciones del alimento en los archivos originales de encuesta.

### Siguiente trabajo acordado

Preparar una especificación conceptual breve para las dos colas, distinguiendo claramente los denominadores y el significado de cada recuento. Para D5, evaluar mostrar `n_records` junto a `n_not_linked` y `n_households`, manteniendo visible la vista por gramos y sin cambiar por ahora la semántica de `order = "records"`. Para D3.1, preservar la lectura por nutriente y no tratar gramos como sustituto de importancia nutricional. La propuesta se presenta al mantenedor antes de cualquier cambio de código o plantilla.


## 8. Preguntas priorizadas: recorrido de datos, disponibilidad parcial y formas de uso (2026-12-18)

Esta sección incorpora las observaciones del mantenedor sobre la variabilidad de las encuestas y la dificultad de reconocer de dónde salen las tablas normalizadas que utiliza el núcleo. No propone cambios de código ni convierte las hipótesis en requisitos nuevos.

### Prioridad 1 — Reconstruir el recorrido desde los archivos originales hasta las tablas del núcleo

**Pregunta:** ¿cómo se transforma cada hoja/sección de la encuesta, cómo se vinculan sus registros y qué decisiones cambian la población o los valores que llegan al núcleo?

Evidencia inicial inspeccionada en `hcesfort.engih2018` (`main`, `ff797b0`):

- `R/read.R` declara tres entradas: `persons` (hoja `Base` del archivo sociodemográfico), `sec2` y `sec3a` (dos hojas de `Registros_Cuestionario_B.xlsx`). Las columnas se leen como texto, se normalizan sus nombres y se comprueban columnas requeridas y dimensiones registradas.
- `R/survey.R::engih2018_survey()` verifica los archivos por MD5, lee esas tres hojas y llama a `survey_from_sheets()`.
- `survey_from_sheets()` construye hogares, miembros y adquisiciones; aplica exclusiones de no alimentos/agua; deriva `outlier_group`; valida las tres tablas con `hcesfort::validate_survey()` y añade el registro de auditoría.
- `R/households.R::build_households()` obtiene una fila por hogar a partir de la hoja de personas. Comprueba que las variables de hogar sean constantes entre sus miembros; ante discrepancias detiene el proceso en lugar de tomar silenciosamente el primer valor. También deriva `area` a partir de `DES_ESTRATO` y registra esa regla.
- `R/members.R::build_members()` construye una fila por miembro a partir de `MIEMBRO`, `A403` (edad) y `A402` (sexo).
- `R/acquisitions.R` construye registros de adquisiciones de las secciones 2 y 3A, crea identificadores de hogar y de registro, normaliza códigos de alimento/unidades y aplica reglas de período, procedencia y participación del hogar. `R/sections.R` trata la superposición de secciones mediante la regla de agotamiento de existencias.
- `R/tables.R::engih_tables()` reúne tablas de parámetros separadas de las tablas de encuesta.
- `R/report.R::engih2018_report()` copia la plantilla del core y sustituye `_inputs.R`, etiquetas y decisiones por las del adaptador. `inst/report/_inputs.R` conecta ambas vías y define opciones y pasos de preparación compartidos por los informes.

**Composición de alimentos:** no se incorpora como si fuera otra sección de hogares/personas. En ENGIH, `data-raw/composition.R` consolida INCAP y FNDDS en una tabla normalizada `composition.csv`, conservando el origen en `composition_table`; `data-raw/crosswalk.R` construye la correspondencia de códigos de alimentos de las secciones 2/3A con identificadores de composición y porción comestible. `R/tables-composition.R` carga composición y rellenos; `R/tables-crosswalk.R` aplica y registra dos reparaciones del crosswalk. La plantilla aplica `fill_composition()` antes de construir el baseline.

**Límite:** esta es una primera reconstrucción estática de funciones y archivos. Todavía no se ha verificado cada clave, join, conversión, exclusión ni la correspondencia completa con los scripts originales y sus resultados. No se ejecutaron scripts ni se leyeron microdatos.

### Prioridad 2 — Determinar qué variables son críticas y qué análisis puede sobrevivir a su ausencia

La variabilidad entre encuestas puede producir algo más que un fallo total: un análisis puede ser ejecutable a escala nacional y no permitir determinados dominios, o permitir algunos resultados y no otros.

Preguntas que deben resolverse con el contrato y las funciones reales:

1. ¿Qué variables son indispensables para validar la encuesta y estimar con el diseño muestral?
2. ¿Qué variables solo habilitan dominios (por ejemplo, región/zona o quintil)?
3. ¿Cómo se comporta cada resultado cuando falta una variable de dominio, tiene valores ausentes o presenta categorías no utilizables?
4. ¿Qué resultados se deshabilitan, cuáles siguen disponibles y cómo se explica la limitación al usuario?
5. ¿La interfaz distingue ausencia de variable, ausencia de valores, dominio insuficiente y falta de precisión?

**Distinción ya visible en el contrato del core:** `R/schema-standard.R` exige `weight`, `stratum` y `psu` en `households`; permite representar diseños sin estratos con una constante y sin conglomerados usando `household_id`. En cambio, `region`, `area` y `quintile` no forman parte de las columnas requeridas del esquema estándar de hogares. Esto sugiere que no deben tratarse como requisitos universales del contrato básico; su papel como dominios y el efecto de su ausencia deben verificarse en la cadena de readiness y estimación antes de concluir qué resultados permanecen disponibles.

No confundir la falta de una variable de dominio con la falta de variables del diseño muestral. Tampoco asumir que una variable presente está completa o es semánticamente correcta.

### Prioridad 3 — Distinguir núcleo, adaptador y plantillas como tres niveles de uso

**Confirmado en documentación y código consultados:**

- El README del core presenta una cadena de funciones públicas que parte de las tablas estándar y de las tablas de referencia suministradas por el analista. No exige copiar las plantillas.
- `use_report_template()` copia archivos Quarto a una carpeta; su documentación indica que no ejecuta el render.
- El README de `hcesfort.engih2018` y `R/report.R::engih2018_report()` describen una vía conveniente para preparar los informes ENGIH con las entradas y etiquetas del adaptador; Quarto los renderiza después.
- Por tanto, las plantillas son una vía de informe preconstruida, no el único modo de llamar al núcleo. Es técnicamente posible componer las funciones exportadas desde un script propio o un documento R Markdown/Quarto.

**Documentado solo parcialmente:** el paquete muestra y documenta el uso directo de la cadena de funciones, pero no se ha identificado todavía una guía completa que presente un informe personalizado como flujo alternativo de extremo a extremo, con sus requisitos, dependencias y límites. No describirlo como una interfaz de informes formalmente soportada hasta revisar la documentación y los ejemplos completos.

### Prioridad 4 — Explicar las tablas de composición y demás parámetros

Determinar cómo el usuario prepara o selecciona:
- una o varias fuentes de composición y su armonización en la tabla que recibe el core;
- el crosswalk entre códigos de encuesta y composición;
- porción comestible, factores de unidades, densidades y rellenos;
- enriquecimiento, vehículos, grupos de alimentos, escenarios y requerimientos;
- procedencia, fuente, versión y decisiones de cada tabla.

La experiencia ENGIH demuestra que pueden existir varias fuentes de composición consolidadas antes de entrar al core. No demuestra todavía que el core acepte varias tablas de composición independientes en una misma llamada: la interfaz observada recibe una tabla de composición normalizada y un crosswalk.

### Orden de trabajo acordado para continuar M3

1. Completar el mapa de archivos y fuentes del adaptador, separando microdatos, tablas de referencia, scripts que generan tablas congeladas, entradas de informe y artefactos de salida.
2. Trazar las claves y transformaciones desde cada hoja original hasta `households`, `members` y `acquisitions`; después, la relación con composición y parámetros.
3. Contrastar los requisitos de entrada del core con la disponibilidad por resultado y dominio, incluyendo ausencia de variables y datos parciales.
4. Documentar el uso directo de funciones frente al flujo adaptador + plantillas y distinguir posibilidad técnica de flujo recomendado/documentado.
5. Volver a las secciones concretas de readiness/results solo cuando estas preguntas permitan explicar una tabla, figura o limitación.

**Fuera de alcance:** no cambiar el núcleo, métodos, API, contratos, adaptador, plantillas ni datos; no ejecutar R, tests, renders ni microdatos en esta fase; no diseñar funciones nuevas ni decidir todavía qué variables deberían convertirse en opcionales.
