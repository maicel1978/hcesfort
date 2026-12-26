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


## 9. M3.1 — Inventario inicial de fuentes y archivos del adaptador (2026-12-18)

**Estado:** mapa parcial basado en árbol del repositorio y lectura estática de fuentes. No es todavía una trazabilidad completa de cada transformación.

### 9.1 Entradas externas

El README y `R/read.R` del adaptador identifican dos archivos de microdatos:

- `Registros_Cuestionario_B.xlsx`: hojas `Cuest. B Sec 2` y `Cuest. B Sec 3A`.
- `Sociodemograficas_e_ingresos.xlsx`: hoja `Base`.

El adaptador declara columnas requeridas y dimensiones de referencia en `engih_sheets`; lee las columnas como texto, normaliza los nombres y comprueba columnas y dimensiones. `engih2018_survey()` verifica además MD5 antes de leer. Los microdatos no están en el repositorio y no fueron descargados ni inspeccionados en esta revisión.

### 9.2 Construcción de tablas estándar

| Tabla estándar | Fuente | Constructor / evidencia |
|---|---|---|
| `households` | Hoja sociodemográfica `Base` | `build_households()`: una fila por hogar; peso, estrato, UPM, región, quintil, provincia; deriva `area` desde `DES_ESTRATO`. |
| `members` | La misma hoja `Base` | `build_members()`: una fila por miembro, con edad y sexo. |
| `acquisitions` | Secciones 2 y 3A del Cuestionario B | `build_acquisitions()`: une los registros de ambas secciones en la estructura estándar; crea claves, códigos, unidad, cantidad, período, procedencia y participación del hogar. |

La clave de hogar se forma con vivienda + hogar (`household_key()`), porque el número de hogar se repite entre viviendas. Los identificadores de registro se generan con prefijos `S2-` y `S3A-`; los códigos de alimento se prefijan con `S2:` y `S3A:`. El adaptador comprueba claves completas/no duplicadas en tablas de parámetros y miembros. El core vuelve a validar las tablas y comprueba que cada miembro/adquisición refiera a un hogar existente.

La regla de secciones merece explicación explícita: el adaptador crea filas de ambas secciones, pero con la opción habitual `both_exhaustion` deja fuera los registros de Sec. 2 del cálculo principal y excluye de Sec. 3A las compras de alimentos almacenables que aún aparecen en existencias finales de Sec. 2. Es una regla de análisis, no una unión accidental de filas. Las opciones `sections` y `stock_missing` pueden cambiar su aplicación.

### 9.3 Tablas de referencia y composición

- Los archivos fuente de parámetros se registran en `inst/extdata/sources.csv`; `R/sources.R` expone el registro y la ubicación de microdatos.
- Los scripts de `data-raw/` convierten fuentes de la investigación original en CSV congelados bajo `inst/extdata/`. `data-raw/SOURCES.md` relaciona cada tabla, script, archivo fuente, número de filas y estado de verificación/procedencia.
- Entre las tablas congeladas están alimentos, unidades/factores, crosswalk, composición, rellenos, densidades, enriquecimiento, vehículos, grupos, escenarios, requerimientos y alimentos almacenables.
- `engih_tables()` y `engih2018_tables()` cargan y reúnen las tablas que después se entregan a las funciones correspondientes del core.
- `data-raw/composition.R` consolida las fuentes INCAP y FNDDS en una tabla `composition.csv` con 8.549 filas y conserva `composition_table` como procedencia. No son dos objetos de composición independientes en la llamada que hace el informe.
- `data-raw/crosswalk.R` genera la correspondencia desde los códigos de alimento de Sec. 2/3A hacia `composition_id`, tipo/validación de correspondencia y porción comestible.
- `fill_composition()` aplica por separado los rellenos explícitos antes de construir el baseline.

**Límite importante:** la interfaz observada del core recibe una tabla de composición normalizada y un crosswalk. El caso ENGIH muestra cómo consolidar varias fuentes antes de entregarlas; no demuestra que una misma llamada acepte varias tablas independientes sin armonización previa.

### 9.4 Capa de informes

- `hcesfort::use_report_template()` copia los archivos del informe base.
- `hcesfort.engih2018::engih2018_report()` usa esa función y reemplaza `_inputs.R`, `labels.csv` y `decisions.csv` por las versiones del adaptador; añade una nota técnica específica de ENGIH.
- `inst/report/_inputs.R` carga las tablas del adaptador, define `make_afe()`, `make_grams()`, las opciones de cumplimiento y los dominios compartidos por readiness/results.
- Los dos informes ejecutan después la cadena del core de forma independiente, según el mapa previo de pipelines.

### 9.5 Qué revela ya sobre variabilidad y uso directo

1. **Adaptador específico:** ENGIH requiere una estructura concreta de hojas, columnas y dimensiones. No es un importador genérico para cualquier Excel de encuesta.
2. **Core genérico:** el core trabaja con tablas estándar y contratos propios. Otro estudio puede construir esas tablas de otra manera, siempre que respete los contratos.
3. **Diferencia entre presencia de columna y disponibilidad de dominio:** en `R/schema-standard.R`, región/zona/quintil no son columnas obligatorias del contrato estándar de hogares. Sin embargo, en el adaptador ENGIH actual, `R/read.R` incluye `GRUPO_REGION`, `QUINTIL` y `DES_ESTRATO` entre las columnas requeridas de la hoja de personas. Si una de esas columnas falta por completo, el lector del adaptador falla antes de llegar a la generación de informes. Esto no prueba qué ocurriría si la columna existe pero tiene valores ausentes; queda para M3.2.
4. **Diseño muestral:** el contrato del core sí requiere `weight`, `stratum` y `psu`; permite representar una encuesta sin estratos con una constante y sin conglomerados usando el identificador de hogar. No debe confundirse con los dominios analíticos.
5. **Uso directo:** el README del core muestra el encadenamiento de funciones públicas sin usar plantillas. El informe preconstruido es una comodidad de presentación. Un script o R Markdown/Quarto propio puede llamar las funciones; la documentación de un flujo completo personalizado aún debe evaluarse.

### 9.6 Pendientes antes de cerrar M3.1

- Completar el mapa de todos los generadores `data-raw/` y su relación con `inst/extdata/`, sin asumir que el nombre del archivo basta para conocer la procedencia.
- Distinguir las tablas congeladas del adaptador de los ficheros del proyecto de análisis original y de los productos de aceptación agregados.
- Identificar qué partes del informe se copian del core, cuáles se reemplazan y cuáles se insertan específicamente por el adaptador.
- No inferir a partir de los requisitos de nombres de columnas el tratamiento de valores ausentes o dominios no disponibles; eso corresponde a M3.2.


## 10. Cierre del mapa estructural M3.1 y primeros hallazgos de disponibilidad parcial (2026-12-18)

**Estado:** M3.1 completada en su alcance de inventario estructural. M3.2 debe verificar las transformaciones y los efectos funcionales con mayor detalle. No se ejecutó código ni se accedió a microdatos.

### 10.1 Capas de archivos del adaptador ENGIH

El árbol completo de hcesfort.engih2018@ff797b0 permite separar:

| Capa | Ubicación | Función |
|---|---|---|
| Código de importación y transformación | R/read.R, survey.R, households.R, members.R, acquisitions.R, sections.R, period.R, origin.R, storable.R, vehicles.R | Leer las tres hojas, formar tablas estándar, construir claves, normalizar registros y aplicar reglas específicas de ENGIH. |
| Código de parámetros | R/tables*.R, R/options.R, R/checksums.R, R/verify.R, R/sources.R | Leer tablas congeladas, aplicar opciones, verificar fuentes/checksums y exponer el registro de procedencia. |
| Generadores de tablas | data-raw/*.R y data-raw/SOURCES.md | Reconstruir CSV distribuidos en inst/extdata/ a partir de fuentes documentadas. |
| Tablas congeladas | inst/extdata/*.csv | Insumos de referencia versionados del adaptador; no son microdatos ni se regeneran al renderizar. |
| Configuración de informes | inst/report/_inputs.R, inst/report/{es,en}/labels.csv, decisions.csv, note.md | Conectar datos/parametrización ENGIH con las plantillas del core y aportar etiquetas, decisiones y nota específica. |
| Controles de aceptación | tests/testthat/, inst/acceptance/, acceptance-results/ | Tests, fixtures sintéticos y resultados agregados de aceptación por etapas. No son entradas ordinarias del análisis de usuario. |

Los archivos originales de microdatos no están incluidos en el repositorio. El README y R/read.R identifican dos libros y tres hojas. inst/checksums.csv y R/checksums.R forman parte de la verificación de archivos; engih2018_verify() permite comprobar el directorio de datos. La lectura real se hace al llamar engih2018_survey()/renderizar, no al preparar la carpeta del informe.

### 10.2 Procedencia de tablas congeladas: límites que el propio adaptador declara

data-raw/SOURCES.md es el registro de procedencia de inst/extdata/. Señala que los scripts comprueban MD5 de las fuentes originales y que el estado verified significa que se leyó el valor de la fuente y el script lo reproduce; **no significa que la fuente o la interpretación sea científicamente correcta**. pending identifica bases, unidades u orígenes aún no comprobados.

Ejemplos explícitos de incertidumbre que deben permanecer visibles:

- Composición INCAP/FNDDS: valores reproducidos, pero base por 100 g comestibles y algunas unidades INCAP pendientes de confirmación documental.
- Cinco fracciones de vehículos de trigo: provisionales y sin documento fuente.
- Quintil: etiqueta de quintil de gasto; si es per cápita sigue pendiente de documentación de la ONE.
- Niveles de escenarios: valores reproducidos desde archivos del análisis original, pero la interpretación normativa de varios niveles sigue pendiente de contrastar con las normas correspondientes.
- Requerimientos: valores reproducidos, pero las referencias IOM citadas en el archivo fuente no fueron abiertas durante la sesión de elaboración de ese registro.
- Asignación de grupos de alimentos: 75 filas revisadas; 724 sin revisión registrada.

Una tabla puede estar congelada y reproducir fielmente la fuente del análisis anterior sin que todas sus asunciones estén validadas. No tratar verified como sinónimo de validación científica.

### 10.3 Controles de aceptación no son datos de entrada

- inst/acceptance/ contiene resultados agregados de aceptación por etapas, controles y anexos.
- acceptance-results/step2/ contiene exportaciones agregadas de resultados de aceptación (cobertura, escenarios, faltantes, alimentos no enlazados y otros controles).
- tests/testthat/ contiene tests, helpers y fixtures; test-no-microdata.R forma parte de las salvaguardas.
- Estos artefactos permiten comparar o verificar etapas de desarrollo. No sustituyen los microdatos ni las tablas de referencia de la ejecución normal.

### 10.4 Qué copia el adaptador y qué cambia en el informe

Confirmado por R/report.R::engih2018_report():

1. Llama a hcesfort::use_report_template(path, lang), que copia la plantilla del core.
2. Reemplaza _inputs.R, {lang}/labels.csv y {lang}/decisions.csv por las versiones del adaptador.
3. Inserta la nota técnica de ENGIH en results.qmd antes del apéndice.
4. No lee microdatos al preparar la carpeta. Estos se leen cuando Quarto renderiza los informes, a través de engih2018_data_dir().
5. Los informes ES/EN comparten helpers del core; los documentos .qmd contienen la estructura editorial y llaman los helpers.

Por tanto, el adaptador no es solo un lector: también prepara la configuración específica que conecta una encuesta con una plantilla genérica. La plantilla tampoco es el adaptador: es la capa de presentación y orquestación del informe.

### 10.5 Primer hallazgo funcional: el núcleo sí distingue requisitos globales, opcionales y dominios

Fuentes: R/readiness-inventory.R, R/readiness-verdict.R, R/readiness-domains.R, R/schema-standard.R, inst/report/_chain.R.

**Contrato básico de las tablas estándar:**

- households: household_id, weight, stratum, psu son requeridos; food_module_response es opcional.
- members: household_id, member_id, age_years, sex son requeridos; edad en meses, embarazo, lactancia, proporción de comidas en casa y peso corporal son opcionales.
- acquisitions: identificador de registro, hogar, alimento, cantidad, unidad, sección, período y regla de inclusión forman el contrato requerido; procedencia y participación del hogar son opcionales.
- Tablas de usuario: unit_factors, crosswalk y composition son esenciales. enrichment, vehicles, scenarios y food_groups son opcionales para el inventario de readiness, aunque su ausencia limita las secciones que dependen de ellas.

**Presencia y valores ausentes no son lo mismo:** readiness_inventory() considera presente una columna si existe y tiene menos del 100% de valores ausentes. Una columna con algunos NA permanece presente; una columna completamente NA se marca no presente. El inventario informa share_missing, pero no convierte automáticamente cualquier NA parcial en ausencia total.

**Efecto sobre los resultados:**

- Si falta un insumo esencial del inventario, el veredicto deshabilita todas las secciones; el informe de resultados termina sin ejecutar la cadena analítica.
- coverage y quantity necesitan la tabla vehicles.
- scenarios necesita vehicles y scenarios.
- food_groups necesita food_groups.
- risk no requiere esas tablas opcionales, pero está sujeto a los controles de preparación.
- Los controles que no se cumplen pueden deshabilitar secciones sujetas a ellos; si un nutriente no alcanza la cobertura pero otros sí, se deja fuera ese nutriente sin necesariamente deshabilitar toda la sección.
- Una columna de dominio ausente deshabilita ese dominio, no necesariamente el resultado nacional. Un dominio con demasiadas celdas pequeñas también puede quedar deshabilitado por separado.

**Matiz importante sobre dominios incompletos:** domain_cell_checks() convierte los valores de la variable a texto y cuenta NA como un valor más, igual que las celdas de estimate_households(). No elimina silenciosamente hogares con dominio desconocido. Sin embargo, esto no significa que el informe explique suficientemente el significado de esa categoría ni que todos los estimadores tengan el mismo denominador efectivo; hay que seguir cada cálculo.

### 10.6 Diferencia de capas: requisito del adaptador ENGIH frente al contrato del core

El esquema estándar del core no exige region, area ni quintile; son columnas opcionales que pueden solicitarse como dominios. En cambio, el lector ENGIH exige en la hoja Base las columnas originales GRUPO_REGION, QUINTIL y DES_ESTRATO, además de otras columnas de diseño/identificación.

Consecuencia: si falta por completo una de esas columnas en el Excel ENGIH, el adaptador puede detenerse durante la lectura aunque el core genérico no necesite esa variable para un cálculo nacional. Esta rigidez pertenece al adaptador ENGIH observado; no prueba que el paquete core imponga esa exigencia a otras encuestas.

Todavía no se ha comprobado el tratamiento de valores ausentes dentro de esas columnas ni si el lector podría operar con una columna opcional ausente mediante una configuración alternativa. No se debe asumir que puede hacerlo.

### 10.7 Límites de la evidencia y entrada a M3.2

El mapa de fuentes y archivos está completo a nivel estructural, pero no se ha trazado cada join, clave, filtro y conversión. M3.2 debe concentrarse en:

1. reconstruir exactamente las claves de hogar, miembro, registro y alimento, y sus relaciones;
2. seguir la regla de secciones 2/3A y el agotamiento de existencias hasta include;
3. seguir cantidades/unidades y procedencia hasta gramos, fortifiable y cobertura;
4. seguir crosswalk, composición, porción comestible y rellenos hasta ingesta;
5. verificar con las funciones del core cómo se reflejan NA parciales, dominios y denominadores;
6. distinguir qué requisitos provienen del contrato genérico y cuáles de la implementación ENGIH.

No se ejecutaron R, tests, renders ni scripts de data-raw/; no se descargaron ni inspeccionaron microdatos. Las afirmaciones de esta sección son inspección estática del código y documentación en los commits indicados.

## 11. M3.2 — Primer tramo de trazabilidad: hojas originales hasta tablas estándar y composición (2026-12-18)

**Estado:** avance parcial de M3.2 por inspección estática. No se ejecutó R ni se accedió a microdatos.

### 11.1 Identificador y relación de hogares/personas

- La clave estándar del hogar se construye como concatenación de VIVIENDA y HOGAR con guion bajo: household_key().
- La razón documentada es que el número de hogar se repite entre viviendas.
- La hoja Base contiene personas; build_households() selecciona las variables de nivel hogar y exige que sean constantes entre miembros del mismo hogar. Si una variable difiere, el adaptador aborta. El comentario dice expresamente que el análisis original tomaba el primer miembro; el adaptador no reproduce esa selección silenciosa.
- La tabla households conserva una fila por clave y convierte FACTOR_EXPANSION a numérico. También deriva area = rural cuando DES_ESTRATO contiene "Rural", urban en caso contrario, y registra la regla.
- build_members() produce una fila por persona usando la misma clave, MIEMBRO como member_id, A403 como edad en años y A402 como sexo. Los códigos 1/2 se recodifican a male/female; cualquier otro código queda NA y se cuenta en auditoría.

**Control específico del adaptador:** además de validar estructura, check_counts() exige los conteos registrados para ENGIH: 8.892 hogares, 8 estratos, 933 pares estrato-UPM, 4 regiones, 5 quintiles y 32 provincias. Por tanto, este adaptador no es una plantilla abierta para cualquier encuesta ni para cualquier versión/tamaño del archivo ENGIH: comprueba una estructura y unos conteos concretos.

### 11.2 Cómo se forman las adquisiciones de las secciones 2 y 3A

Los registros de ambas hojas se convierten a una tabla común, pero mantienen el origen:

- Sec. 2: record_id S2- más número de fila; food_code S2: más VARIEDAD; quantity = CONSUMO_EXCLUSIVO_HOGAR; period_days = 7; unit prioriza la unidad de presentación y, si falta, la unidad base; origin y fortifiable quedan NA.
- Sec. 3A: record_id S3A- más número de fila; food_code S3A: más ID_VARIEDAD; quantity = CANTIDAD_ADQUIRIDA; period_days según los días distintos con registros del hogar (days = with_record) o 7 (days = design); unidad con la misma prioridad; procedencia desde QUIEN_PAGO1; participación del hogar desde PORCENTAJE_HOGAR / 100.
- Si ambas unidades (presentación y base) faltan, la unidad se convierte en el código explícito no_unit, para que pueda tener un factor propio.
- Los identificadores S2-/S3A- se generan por orden de fila de cada hoja. No se observó una unión de registros individuales de una sección con registros individuales de la otra.

### 11.3 Regla de agotamiento: relación entre Sec. 2 y Sec. 3A

La relación entre secciones no se hace por record_id ni por una unión directa de filas. Se hace mediante hogar + clave del alimento almacenable:

1. stock_table() crea una tabla de existencias finales de Sec. 2 con household_id, food_code S2:VARIEDAD y CANTIDAD_FINAL.
2. storable_key() asigna la clave de alimento almacenable desde la tabla congelada storable.csv, generada a partir de patrones sobre descripciones de alimentos.
3. Para cada hogar y clave almacenable, stored_purchases() suma la existencia final de Sec. 2.
4. Una adquisición de Sec. 3A se considera stored cuando pertenece al mismo hogar y clave almacenable y el total final es positivo.
5. Con sections = both_exhaustion (preset habitual), todas las filas Sec. 2 quedan fuera del cálculo principal y también quedan fuera las compras Sec. 3A clasificadas como stored. Las demás adquisiciones de Sec. 3A permanecen incluidas.
6. stock_missing = no_stock hace que una suma con algún valor final ausente quede NA y no se considere stock positivo; stock_missing = known suma los valores conocidos. Es una decisión explícita del adaptador que afecta la identificación de compras almacenadas.

Las opciones sections = both, sec2 o sec3a cambian qué se incluye. No son equivalentes a la configuración principal.

### 11.4 Procedencia y fortificabilidad

- QUIEN_PAGO1 se recodifica: compra, producción propia, negocio propio, en especie, regalo (códigos 5–10) y otro.
- own_production da fortifiable = FALSE; otras procedencias conocidas dan TRUE; procedencia ausente da NA.
- Sec. 2 no recibe esa clasificación y queda con fortifiable = NA.
- PORCENTAJE_HOGAR se valida en rango 0–100 y se convierte a proporción. Con share = absent, el adaptador elimina la columna y el core asume participación 1; con share = survey, usa la participación declarada.
- La regla fortifiable = use en el informe excluye los FALSE, pero los NA se cuentan como fortificables desconocidos y quedan señalados. No es una confirmación de fortificabilidad.

### 11.5 Exclusiones anteriores al núcleo

Después de construir las adquisiciones:
- se eliminan alimentos cuyo crosswalk tiene match_type = no_alimento_excluir;
- con water = non_food, se eliminan además dos códigos de agua de beber;
- se registran los conteos y los hogares cuyas adquisiciones eran todas agua (o agua y no alimentos);
- esos hogares pueden quedar sin registros de alimentos y salir del denominador de cobertura como no_food_records.

El adaptador no incorpora food_module_response a households. El núcleo, cuando esa columna falta, asume que todos respondieron al módulo (respuesta TRUE por defecto). Por tanto, en el flujo ENGIH actual el estado food_module_nonresponse no puede activarse a partir de una variable explícita de respuesta. Los hogares que quedan sin adquisiciones tras las exclusiones pueden recibir no_food_records, pero eso no permite distinguir no respuesta del módulo de ausencia de adquisiciones o de registros eliminados por filtros. No concluir todavía que existe una clasificación errónea: falta comprobar el cuestionario, el análisis original y la definición de población de los indicadores.

### 11.6 De unidades a nutrientes

- convert_units() conserva una fila por adquisición. Selecciona un factor por alimento/unidad o uno genérico según priority; convierte masa, volumen (con densidad) o conteo (con peso por pieza).
- Gramos por día = gramos adquiridos × household_share / period_days. Si no existe household_share, el núcleo usa 1. No aplica todavía porción comestible.
- Los registros no convertibles se conservan con qty_g ausente y un grams_status; el motivo queda en auditoría.
- link_composition() hace left join por food_code con crosswalk y, solo para filas validated = TRUE, enlaza composition_id. Aplica edible_portion y yield_factor; si yield_factor falta, asume 1 y lo registra.
- Un registro sin enlace validado, sin gramos o sin porción comestible queda sin nutrientes, pero no desaparece: recibe composition_status y permanece disponible para medir pérdida de cobertura.
- fill_composition() solo completa celdas nutricionales ausentes y registra las celdas rellenadas/no necesarias con su fuente. No modifica celdas que ya tienen valor.
- unfortified_baseline() aplica las reglas de enriquecimiento para construir la composición basal que después se enlaza a las adquisiciones.
- apparent_intake() conserva una fila por hogar de households. Suma los registros incluidos y enlazados, divide por AFE y mantiene hogares no estimados con su estado. Los valores nutricionales ausentes no se convierten explícitamente en cero: cada nutriente tiene su propia cobertura de gramos.

### 11.7 Preguntas aún abiertas

1. ¿Qué variable o regla del cuestionario y del análisis original identifica la respuesta efectiva al módulo alimentario? ¿Existe una variable que el adaptador no incorporó?
2. ¿Qué denominador utilizaba el análisis original para cobertura de vehículos: todos los hogares elegibles, hogares con módulo respondido, hogares con registros tras filtros u otra población?
3. ¿Qué efecto tienen los valores ausentes de GRUPO_REGION, QUINTIL, DES_ESTRATO, UPM y FACTOR_EXPANSION, frente a la ausencia completa de la columna?
4. ¿Qué denominador efectivo utiliza cada resultado del informe y cómo se reflejan hogares con dominios NA, no AFE, registros sin gramos o sin composición?
5. ¿Los filtros de agua/no alimentos y agotamiento se aplican igual en las cifras de control originales y en el flujo del adaptador actual?

No se han comparado cifras de salida ni ejecutado el análisis original. Las reglas descritas proceden de código estático; su adecuación al cuestionario y a la intención del análisis permanece pendiente.

## 12. M3.2 — Denominadores efectivos, disponibilidad parcial y frontera de validación (2026-12-18)

**Estado:** avance confirmado por inspección estática del core y de los constructores de resultados. No se ejecutó R, tests ni renders; no se accedió a microdatos. No implica aprobación de cambios.

### 12.1 Denominadores por bloque de resultados

La población efectiva debe leerse por resultado, no inferirse del total de hogares de la encuesta.

- **R1.1/R1.2 — cobertura de vehículos:** `vehicle_coverage()` produce estados por hogar y vehículo/grupo/combinación. Las proporciones se estiman con valores conocidos de `acquired`; `NA` no se convierte en no adquisición.
- **R1.3 — cantidad:** estima la cantidad entre hogares adquirentes con cantidad estimable. La adquisición puede ser conocida aunque la cantidad no sea estimable, por ejemplo, cuando falta AFE válida.
- **R1.4 — hogares sin vehículo:** usa el complemento de `acquired` para cualquier vehículo; los estados desconocidos permanecen desconocidos y no entran como ausencia.
- **R0/R2.1/R2.2 — riesgo:** `inadequacy()` produce `p_inadequate` por hogar y nutriente. La estimación utiliza los valores disponibles de cada nutriente y dominio; el denominador puede variar entre nutrientes.
- **R3.2/R3.4 — diferencias de escenarios:** `estimate_difference()` alinea por hogar los valores del escenario y su comparador; la diferencia utiliza pares con ambos valores disponibles. No equivale a comparar dos muestras independientes.
- **R3.3 — UL:** el resultado puede referirse a ingesta total o solo a la parte añadida cuando no está disponible la parte dietética. En este último caso el resultado es un límite inferior, no una estimación completa de ingesta total.
- **R4.1 — grupos alimentarios:** `food_group_shares()` calcula una razón de totales ponderados de aporte del grupo respecto al total del nutriente. No es una media de proporciones individuales; si el total ponderado es cero, la participación no se estima.

### 12.2 Información del estimador que no llega automáticamente a las tablas

- `estimate_households()` conserva `n`, `n_missing` y `n_effective` (cuando corresponde).
- `estimate_difference()` conserva `n` y `n_missing`.
- `food_group_shares()` conserva `n` y `n_missing`.
- `inst/report/_tables.R::display()` selecciona `n` y los campos de presentación, pero no incorpora automáticamente `n_missing` ni `n_effective`.
- `print_table()` puede omitir `n` cuando es idéntico en todas las filas.

**Hallazgo confirmado:** parte de la información de denominadores calculada por el núcleo no llega automáticamente a las tablas. **No demostrado:** que el lector pueda reconstruir los denominadores específicos de cada resultado usando el resto de los informes. Esto es una brecha de trazabilidad/presentación observada, no un error de estimación demostrado ni una propuesta de añadir columnas.

### 12.3 Disponibilidad de hogares, registros y valores nutricionales

Se distinguen al menos tres niveles:

1. **Registros:** `linkage_ladder()` sigue registros incluidos, con cantidad/unidad, convertidos a gramos y enlazados/validados. Las métricas por registros, gramos y gasto tienen bases distintas.
2. **Hogares:** `apparent_intake()` conserva una fila por hogar de `households` y asigna estados, incluidos `no_food_records`, `all_records_lost`, `no_afe` y `estimated`. La pérdida parcial de registros no implica necesariamente perder el hogar si quedan registros utilizables.
3. **Nutrientes:** un registro enlazado puede carecer del valor de un nutriente. No necesariamente se pierde el registro completo, pero ese nutriente no recibe su aporte y su cobertura debe examinarse por separado.

Estas medidas no son intercambiables. Un porcentaje de gramos enlazados no demuestra por sí solo la cobertura de valores para cada nutriente ni ausencia de sesgo.

### 12.4 Dominios y disponibilidad de columnas

- `readiness_inventory()` distingue insumos esenciales, tablas/columnas opcionales y variables de dominio solicitadas.
- La ausencia de una columna de dominio puede deshabilitar la desagregación correspondiente sin impedir necesariamente los resultados nacionales.
- Una columna presente con valores parciales ausentes no equivale a una columna ausente. Los valores NA de dominio se conservan como valores de dominio en los controles de celdas y en las estimaciones por dominios; para dominios derivados, una bandera NA puede excluir el hogar de ese dominio y quedar registrada.
- Los controles de celdas de dominio se basan en hogares con `intake_status == "estimated"`, no en el tamaño efectivo de la estimación. Se calculan antes de aplicar la exclusión energética que puede operar en resultados; por tanto, sus recuentos no tienen por qué ser idénticos a la población final de cada resultado.

### 12.5 Frontera entre inventario de disponibilidad y validación de contratos

- En `inst/report/_chain.R`, la cadena compartida se ejecuta solo si todos los insumos clasificados como esenciales aparecen presentes en `readiness_inventory()`.
- El inventario considera presente una columna que existe y no está completamente vacía; no comprueba por sí solo que todos sus valores cumplan el contrato.
- La validación posterior aplica reglas más estrictas. Por ejemplo, el esquema de hogares requiere `household_id`, `weight`, `stratum` y `psu`; las columnas de diseño tienen restricciones sobre valores NA. `validate_survey()` también comprueba tipos compatibles y referencias de hogar en las tablas de miembros y adquisiciones.
- Por tanto, una columna esencial presente con faltantes parciales puede superar el inventario y fallar después en validación. Esto se observó estáticamente; no se ejecutó un caso de prueba para reproducir el error.

**Interpretación:** el inventario de readiness no debe confundirse con validación integral del contrato. La condición global de insumos esenciales y la degradación parcial por dominios/resultados son niveles distintos del flujo.

### 12.6 Clasificación y cuestiones abiertas

**Confirmado por código estático:**
- Los constructores de resultados utilizan poblaciones efectivas que pueden variar por resultado, nutriente, dominio y escenario.
- Las comparaciones de escenarios requieren disponibilidad emparejada por hogar.
- El núcleo conserva algunos recuentos de ausentes/efectivos que no llegan automáticamente a las tablas.
- La pérdida de registros, la disponibilidad del hogar y la cobertura nutricional se controlan por separado.
- La detección de presencia en readiness precede a validaciones de contrato más estrictas.

**Pendiente:**
- Precisar el efecto de NA en peso, estrato y UPM y separar lo que el contrato genérico rechaza de lo que el adaptador ENGIH exige.
- Determinar cómo se tratan los hogares con dominios ausentes en cada estimador y qué se muestra en cada salida.
- Contrastar los denominadores de cobertura y riesgo con los del análisis original, sin asumir que todos los resultados comparten población.
- Determinar si el informe comunica suficientemente las diferencias de población y exclusión energética.

**No determinable todavía:**
- Si las diferencias observadas producen sesgo material en los resultados ENGIH.
- Si las reglas de exclusión y los requisitos de diseño son metodológicamente adecuados para todos los usos previstos.
- Si el lector puede reconstruir los denominadores por resultado con la información actual.

### 12.7 Control antideriva y siguiente paso único

No repetir:
- inventario estructural general de los HTML (M3.1);
- mapa inicial de hojas y transformaciones ya documentado en §11;
- reconstrucción general de los bloques de resultados y denominadores de esta sección;
- inspección o ejecución de microdatos, R, tests o renders.

**Paso completado:** el tratamiento de valores ausentes en las variables de diseño y dominio se inspeccionó de forma estática y quedó registrado en §13. El recorrido del adaptador se completó después en §14. La instrucción que sigue fue vigente en este punto histórico, no es la tarea actual.

En este punto histórico, M2.2 permanecía PAUSED bajo D-012 y M3.2 era la tarea ACTIVE. El estado vigente de los hitos se mantiene únicamente en `ROADMAP.md`.

## 13. M3.2 — Valores ausentes en variables de diseño y de dominio (2026-12-18)

**Estado:** inspección estática de core y adaptador ENGIH. La lectura del adaptador privado fue posible en esta sesión. No se ejecutó R, no se probaron datos y no se accedió a microdatos.

### 13.1 Contrato genérico del core: variables de diseño

En `R/schema-standard.R::schema_households()`:

- `household_id`, `weight`, `stratum` y `psu` son columnas obligatorias.
- `weight` debe ser numérico y estrictamente positivo.
- `stratum` y `psu` deben tener tipo identificador.
- Ninguna de esas cuatro columnas admite NA en el esquema.
- `food_module_response` es opcional; si está presente, es lógica y admite NA según el esquema.

En `R/schema-engine.R` y `R/schema-values.R`, la validación comprueba columnas, tipos, clave y valores. En `R/validate-standard.R::validate_households()`, se aplica el esquema y se inicia la auditoría. Por tanto, peso, estrato o UPM parcialmente ausentes no son aceptados por la validación estándar, aunque la columna exista.

`R/readiness-inventory.R::column_rows()` usa `share_missing < 1` para considerar presente una columna. En consecuencia, una columna esencial con algunos NA puede aparecer como presente en el inventario; la validación posterior puede rechazarla. Esto confirma la diferencia entre inventario de disponibilidad y cumplimiento del contrato.

### 13.2 Efecto del diseño muestral

`R/design.R::as_hces_design()` valida hogares antes de construir el diseño `survey/srvyr`, usando `weight`, `stratum` y `psu`. No se construye el diseño si esas columnas incumplen el esquema.

La documentación de `R/design.R` establece que los subconjuntos (regiones, hogares estimables, hogares con energía plausible) se tratan como dominios del diseño completo, no como diseños reducidos. La elección para estratos con una sola UPM se exige explícitamente mediante `lonely_psu`.

**Confirmado:** los NA en las variables esenciales del diseño se rechazan antes de estimar.  
**No demostrado:** que el flujo actual pueda recuperar o conservar hogares con peso/estrato/UPM ausentes mediante algún camino alternativo; no se inspeccionó ni ejecutó una ruta alternativa.

### 13.3 Variables de dominio en el core

Las variables de dominio como región, área o quintil no forman parte de las cuatro columnas obligatorias del diseño genérico. El esquema conserva columnas adicionales sin validarlas como columnas estándar del diseño.

El comportamiento depende de cómo se usan:

- **Como `by`:** `R/estimate-checks.R::by_cells()` obtiene los valores únicos de la columna en el diseño y crea una celda por combinación presente. Los valores ausentes se conservan como un nivel/celda de dominio, en vez de eliminar automáticamente el hogar.
- **Como bandera lógica `domain` en la tabla de diseño:** `R/estimate-domain.R::resolve_domain()` utiliza `vars[[domain]] %in% TRUE`. Los valores NA no entran en el dominio.
- **Como bandera en `domain_from`:** los NA también quedan fuera; `resolve_domain()` cuenta `n_missing` y `domain_log()` registra `domain_flag_missing`.
- **Como bandera lógica en `x`:** se aplica a los valores de la tabla antes de estimar; la auditoría específica de ausentes no es idéntica a la ruta `domain_from`.

En `R/readiness-domains.R::domain_cell_checks()`, los valores NA de una variable de dominio se convierten en un valor de celda adicional. Se comprueba cuántos hogares con ingesta estimada tiene cada valor, incluido ese grupo NA.

**Consecuencia confirmada:** no existe una única regla genérica para todos los usos de una variable de dominio. Un NA puede formar una celda explícita en una desagregación (`by`) o quedar fuera de una subpoblación definida por bandera lógica (`domain`). No debe describirse todo ello como una simple exclusión de hogares.

### 13.4 Requisitos de importación del adaptador ENGIH

En `hcesfort.engih2018/R/read.R`:

- La hoja de personas exige las columnas `ESTRATO`, `UPM`, `QUINTIL`, `DES_ESTRATO`, `GRUPO_REGION`, `FACTOR_EXPANSION` y otras variables identificadoras.
- La comprobación de hoja verifica nombres, duplicados y dimensiones registradas; no se observa en esa función una comprobación general de NA por celda.

En `R/households.R::build_households()`:

- Las variables de hogar se extraen de la tabla de personas y deben ser constantes entre miembros del hogar; si varían, el adaptador aborta.
- `FACTOR_EXPANSION` se convierte a numérico.
- `area` se deriva de `DES_ESTRATO` mediante búsqueda de la palabra “Rural”.
- `check_counts()` compara cantidades de hogares, estratos, pares estrato-UPM, regiones, quintiles y provincias con conteos esperados.

El adaptador exige las columnas de región/quintil/estrato descriptivo para su flujo, aunque el core genérico no exige esas variables como columnas de diseño. Son exigencias de importación y construcción del adaptador, no del contrato genérico del core.

**Límite:** no se inspeccionó en esta comprobación toda la cadena posterior de coerción/validación ni se ejecutó el adaptador. No afirmar que los NA de cada campo del adaptador pasan sin consecuencias: `check_counts()`, derivaciones y validación posterior pueden reaccionar de forma distinta.

### 13.5 Clasificación

**Confirmado por código estático:**
- El core exige peso, estrato y UPM completos y válidos antes de construir el diseño.
- El inventario puede marcar como presente una columna esencial parcialmente ausente; la validación posterior rechaza sus NA.
- Las variables de dominio no están sujetas a la misma regla genérica de completitud.
- En `by`, los valores NA se conservan como celda; en banderas lógicas de dominio, NA queda fuera.
- El adaptador ENGIH exige determinadas columnas de dominio/diseño en su importación, además del contrato genérico.

**Documentado pero no verificado en ejecución:**
- El flujo ENGIH completo que convierte los campos importados en tablas estándar y luego llama a validación del core.
- El efecto concreto de NA en cada variable ENGIH sobre los conteos de categorías y los resultados del informe.

**Pendiente:**
- Seguir en el adaptador el tratamiento exacto de NA en `FACTOR_EXPANSION`, `ESTRATO`, `UPM`, `GRUPO_REGION`, `QUINTIL` y `DES_ESTRATO` hasta la validación del core.
- Determinar si los NA de dominios se presentan como una categoría explícita o quedan fuera en cada resultado ENGIH.
- Verificar si los denominadores y la presentación hacen visible esa diferencia.

**No determinable todavía:**
- Cuántos hogares ENGIH reales tienen NA en esas variables y qué resultados se afectan; no se han inspeccionado microdatos ni ejecutado código.
- Si cualquier exclusión derivada de estos NA produce sesgo material.

### 13.6 Siguiente paso

**Paso completado:** el recorrido estático del adaptador hasta la validación del core y la matriz campo → regla → consecuencia → evidencia están registrados en §14. No repetir esa inspección salvo que una observación concreta revele una laguna.

## 14. M3.2 — Recorrido del adaptador ENGIH hasta la validación del core (2026-12-18)

**Estado:** recorrido estático completado para los campos de diseño y dominio enumerados. Repositorio privado del adaptador accesible durante esta sesión. No se ejecutó el adaptador ni se inspeccionaron microdatos.

### 14.1 Secuencia observada

1. `R/read.R::read_engih_sheet()` lee las hojas como texto, con `na = ""`, normaliza nombres y comprueba columnas requeridas, nombres duplicados y dimensiones esperadas.
2. La comprobación de hoja no realiza una validación general de valores ausentes por columna.
3. `R/households.R::build_households()` extrae las variables de hogar y exige que sean constantes entre los miembros de cada hogar. Si una variable cambia dentro del hogar, aborta.
4. `R/utils.R::as_num()` convierte texto vacío a NA y texto no numérico a error. Por tanto, un factor de expansión vacío se convierte en NA, no en cero ni en un valor imputado.
5. `build_households()` deriva `area` buscando “Rural” en `DES_ESTRATO`; los valores ausentes de la etiqueta pueden producir `area = NA`.
6. `check_counts()` compara los conteos observados de hogares, estratos, pares estrato-UPM, regiones, quintiles y provincias con los conteos registrados. No se observa una comprobación explícita de completitud de cada columna de dominio.
7. `R/survey.R::survey_from_sheets()` pasa la tabla de hogares, miembros y adquisiciones a `hcesfort::validate_survey()`.
8. La validación del core aplica el esquema genérico: NA en `weight`, `stratum` o `psu` no se acepta. Región, quintil, provincia, etiqueta de estrato y área son columnas adicionales, no columnas obligatorias del esquema genérico de hogares.

### 14.2 Matriz campo → regla → consecuencia → evidencia

| Campo de origen | Campo adaptado | Regla estática observada | Consecuencia |
|---|---|---|---|
| `FACTOR_EXPANSION` | `weight` | Texto vacío pasa a NA; texto no numérico no vacío aborta; core exige peso numérico > 0 y no NA. | Peso ausente puede llegar a la validación del core como NA y ser rechazado. |
| `ESTRATO` | `stratum` | Se conserva como identificador; la hoja exige la columna; core no acepta NA. | Estrato ausente puede ser rechazado por el core. |
| `UPM` | `psu` | Se conserva como identificador; la hoja exige la columna; core no acepta NA. | UPM ausente puede ser rechazado por el core. |
| `GRUPO_REGION` | `region` | Se conserva como variable adicional; `check_counts()` comprueba número de valores únicos, no una regla explícita de completitud. | NA puede afectar el conteo de categorías; si pasa, el core no lo rechaza por el esquema genérico. |
| `QUINTIL` | `quintile` | Igual: columna requerida y conteo de valores únicos; sin regla explícita de completitud en el esquema genérico. | NA puede afectar el conteo; si pasa, el core puede conservarlo como celda de dominio. |
| `DES_ESTRATO` | `stratum_label` | Columna requerida; usada para derivar `area`; no se observa validación genérica de completitud. | NA puede propagarse a `area`; ambas son variables adicionales para el core. |
| Derivado | `area` | `ifelse(grepl("Rural", stratum_label), "rural", "urban")`. | Etiqueta ausente puede dar `area = NA`; al usarse como `by`, NA puede constituir una celda. |

### 14.3 Límites y clasificación

**Confirmado por código estático:**
- El adaptador exige la presencia de las columnas de origen, pero `check_engih_sheet()` no valida la completitud general de sus celdas.
- Los textos vacíos se convierten en NA al convertir `FACTOR_EXPANSION`; los textos no numéricos no vacíos generan error.
- El core rechaza NA en peso, estrato y UPM durante validación.
- Las variables región, quintil y área son adicionales al contrato genérico y pueden conservar NA, que después tiene el comportamiento por uso descrito en §13.3.
- El adaptador compara conteos de categorías, pero esa comprobación no equivale a una regla general de no-missing.

**Pendiente:**
- Comprobar qué mensajes/errores concretos se producen con ejemplos sintéticos de NA. No ejecutar ahora, por el límite de solo lectura estática.
- Verificar cómo las tablas y etiquetas de los informes presentan las celdas NA de dominio y si el lector distingue esa categoría de una población sin dato.
- Reconciliar las categorías de dominio y denominadores de los informes con los del análisis original.

**No determinable:**
- Frecuencia real de NA en los archivos ENGIH y número de hogares afectados.
- Si los conteos esperados del adaptador pasan cuando hay NA en cada variable; depende de la distribución real de valores.
- Efecto numérico o sesgo resultante en ENGIH.

### 14.4 Siguiente paso único

**Paso completado:** la capa de presentación de las celdas NA y la información de denominador quedó inspeccionada y registrada en §15. La revisión de ejemplos en los HTML existentes se documentó en §16; no repetir la inspección de constructores/etiquetas.

## 15. M3.2 — Presentación de dominios sin dato en los resultados (2026-12-18)

**Estado:** confirmado por inspección estática de los constructores y recursos de etiquetas. No se re-renderizaron informes ni se inspeccionaron nuevos HTML.

### 15.1 Etiqueta de la celda NA

- `inst/report/_results.R::label_columns()` llama a `domain_label()` para las columnas de desagregación.
- `inst/report/_tables.R::domain_label()` utiliza las etiquetas del adaptador para valores conocidos y sustituye los NA por el término del paquete `no_data`.
- En `inst/report/es/terms.csv`, `format,no_data` se etiqueta **«Sin dato»**; en inglés, **“No data”**.
- La celda NA se conserva como fila/categoría separada, no se presenta como una estimación suprimida. Esta regla corresponde a la decisión documentada V-D23 en las notas históricas.

### 15.2 Qué información de denominador se muestra

- `display()` incluye `n` de cada estimación y las columnas adicionales solicitadas por cada constructor; no incorpora automáticamente `n_missing` ni `n_effective`.
- `print_table()` elimina la columna `n` si es idéntica en todas las filas; `exhibit_note()` muestra entonces una nota común `n = ... hogares`. Si varía entre filas, `n` permanece como columna.
- No se muestra automáticamente cuántos hogares de cada celda tenían el resultado ausente (`n_missing`) ni el tamaño efectivo (`n_effective`).
- La etiqueta «Sin dato» identifica la categoría ausente de la variable de dominio, pero por sí sola no cuantifica cuántos hogares la componen antes de la estimación ni permite distinguir todos los motivos por los que un hogar no contribuye al resultado.

### 15.3 Límites y clasificación

**Confirmado:**
- Los valores NA de las variables de desagregación se conservan como una categoría separada y se rotulan «Sin dato» / “No data”.
- La tabla puede mostrar el número de hogares que contribuyen a cada estimación mediante `n`, o una nota común cuando ese número es igual en todas las filas.
- `n_missing` y `n_effective` no se presentan automáticamente en las tablas.

**No demostrado:**
- Que el lector pueda reconstruir el total de hogares de cada categoría de dominio y separar los no contribuyentes por causa.
- Que la nota de población energética y la tabla D3 permitan reconstruir el denominador de cada resultado específico.

**Pendiente:**
- Contrastar estas reglas con las tablas/figuras concretas de los informes renderizados ya disponibles, sin repetir su inventario estructural.
- Comprobar si el lector puede seguir la diferencia entre población del dominio, hogares con valor estimable y tamaño efectivo en R1–R4.

### 15.4 Punto de control

La inspección de la presentación de celdas NA ya se completó. No volver a abrir `domain_label()`, `display()` ni `print_table()` salvo que una pregunta concreta sobre una tabla renderizada lo requiera.

**Paso completado:** la revisión de R1.4, R2.2 y R3.4 en los informes existentes se registró en §16. No volver a inspeccionar esos cuadros para repetir la misma comprobación; cualquier revisión posterior debe responder a una observación concreta.

## 16. M3.2 — Contraste de denominadores en los informes ENGIH renderizados (2026-12-18)

**Estado:** hallazgo observado en los HTML ya existentes y contrastado con el flujo estático del core. No se re-renderizó, no se ejecutó código y no se accedió a microdatos.

### 16.1 Recuentos visibles

En las tablas por quintil de gasto del informe de resultados:

- **R1.4 (hogares que no adquieren ningún vehículo):** los valores de `n` son 1.882, 1.756, 1.623, 1.525 y 1.210; suman **7.996**.
- **R2.2 (ingesta aparente inadecuada):** los valores de `n` son 1.880, 1.756, 1.621, 1.525 y 1.206; suman **7.988**.
- **R3.4 (diferencias entre escenarios):** los recuentos por quintil coinciden con R2.2; el denominador emparejado mostrado es **7.988**.

La frase de población del informe indica que se excluyen 790 hogares fuera del rango energético plausible, de 8.778 hogares con energía aparente estimada. La resta deja **7.988** hogares con energía estimada dentro del rango. En readiness D3 se muestran 106 hogares sin registros de alimentos, 8 con todos los registros perdidos, 0 sin AFE y 8.778 con estimación.

### 16.2 Interpretación de la diferencia de ocho hogares

La diferencia entre R1.4 (7.996) y R2.2/R3.4 (7.988) es exactamente ocho hogares, igual al recuento D3 de hogares con todos los registros perdidos.

El código de `vehicle_coverage()` no utiliza el estado `all_records_lost` de `apparent_intake()`: clasifica como `no_food_records` los hogares sin registros en la tabla de gramos y calcula adquisición con registros de vehículos, incluso cuando no existe enlace a composición nutricional. En cambio, R2.2/R3.4 dependen de ingesta estimada y del filtro energético.

**Interpretación fuertemente compatible con la evidencia:** los ocho hogares con registros perdidos para la ingesta pueden seguir teniendo estado de adquisición conocido para la cobertura de vehículos; por eso R1.4 puede incluirlos mientras R2.2/R3.4 no. La diferencia no demuestra por sí misma un error: las preguntas analíticas y sus poblaciones efectivas son distintas.

**Límite:** no se ha demostrado que sean exactamente los mismos ocho hogares, porque no se han vinculado registros individuales ni se han inspeccionado microdatos. La coincidencia de recuentos y la lógica del código constituyen evidencia convergente, no identificación individual.

### 16.3 Qué se muestra al lector

- Las tablas de R1.4, R2.2 y R3.4 sí muestran `n` por categoría de dominio; por tanto, el denominador de cada celda está visible en el apéndice de tablas.
- En estos tres conjuntos no aparece una fila «Sin dato». Esto confirma que la categoría no se muestra en estas salidas concretas; no demuestra por sí solo que las columnas originales estén completas ni explica posibles exclusiones anteriores.
- La frase de exclusión energética informa el número de hogares fuera de rango, pero no explica por qué R1.4 tiene ocho hogares más que R2.2/R3.4.
- R3.4 presenta el mismo `n` por quintil a través de los escenarios mostrados, consistente con comparaciones emparejadas sobre la misma población efectiva.

### 16.4 Clasificación

**Confirmado en los informes renderizados:**
- R1.4 suma 7.996; R2.2 y R3.4 suman 7.988 por quintil.
- D3 informa 8 hogares con todos los registros perdidos, 106 sin registros alimentarios, 0 sin AFE y 8.778 con estimación.
- La nota de energía informa 790 exclusiones de 8.778 hogares con energía estimada.
- Las tablas de los tres bloques muestran `n` por celda; no muestran una fila «Sin dato».

**Inferencia apoyada por código, no verificada a nivel de hogar:**
- Los ocho hogares con todos los registros perdidos para la ingesta explican la diferencia de ocho entre cobertura de vehículos y riesgo, porque la cobertura no exige enlace nutricional para conocer adquisición.

**Pendiente:**
- Determinar si el texto de los informes explica suficientemente esta diferencia de población entre R1.4 y R2.2/R3.4.
- Completar la secuencia R1.1–R1.3 solo si hace falta para cerrar el bloque de cobertura; no repetir los denominadores ya establecidos.

### 16.5 Punto de control antideriva

La revisión de R1.4, R2.2 y R3.4 en los HTML existentes queda completada. No volver a inspeccionar esos tres cuadros/figuras ni a reconstruir sus denominadores desde cero.

**Paso completado:** la matriz compacta de denominadores por bloque está registrada en §17. No repetir la síntesis ni abrir una nueva inspección general. La única cuestión que persistía —elegibilidad/respuesta del módulo alimentario para R1— fue contrastada y clasificada como No determinable en §§17.2–17.3.


## 17. M3.2 — Matriz de denominadores por bloque de resultados (2026-12-18)

**Estado:** síntesis documental basada exclusivamente en la evidencia ya reunida en §§11–16 y en los HTML renderizados previamente inspeccionados. No se abrió una nueva inspección de código, no se ejecutó R/tests/render y no se accedió a microdatos.

| Bloque | Población/denominador analítico | Recuento observado | Qué muestra el informe | Límite interpretativo |
|---|---|---:|---|---|
| **R1 — Cobertura/cantidad de vehículos** | R1.1/R1.2 estiman proporciones entre hogares con estado de adquisición conocido; los estados NA no se convierten en no adquisición. R1.3 estima cantidad entre hogares adquirentes con cantidad estimable. R1.4 usa el complemento de adquisición para cualquier vehículo; los estados desconocidos no cuentan como ausencia. | R1.4: **7.996** en total, suma de los cinco quintiles. No hay en la evidencia reunida un total consolidado equivalente para R1.1–R1.3. | R1.4 presenta n por quintil: 1.882, 1.756, 1.623, 1.525 y 1.210. No aparece fila «Sin dato» en esta tabla. | No debe generalizarse el total de R1.4 a todas las medidas R1. El informe no explica en esa tabla por qué su población difiere en ocho hogares de R2.2/R3.4. Tampoco se ha reconciliado el denominador de cobertura con el análisis original. |
| **R0/R2 — Ingesta aparente/riesgo** | R0 resume el contexto de resultados; R2.1/R2.2 estiman riesgo con valores disponibles por hogar, nutriente y dominio. Los hogares deben tener ingesta estimada y superar el filtro energético para los resultados sujetos a esa exclusión. El denominador puede variar por nutriente. | D3: **8.778** hogares con ingesta estimada; **790** excluidos por energía; quedan **7.988**. R2.2 suma 7.988 en sus cinco quintiles. No se ha establecido un recuento independiente para cada nutriente de R2.1. | R2.2 presenta n por quintil: 1.880, 1.756, 1.621, 1.525 y 1.206. La nota energética comunica 790 exclusiones de 8.778. | El total 7.988 no debe asumirse idéntico para todos los nutrientes, dominios o resultados sin comprobar sus valores disponibles. La información visible no reconstruye automáticamente n_missing ni n_effective. |
| **R3 — Escenarios y diferencias** | Las diferencias se estiman con pares de valores disponibles para el mismo hogar y escenario/comparador. La población es emparejada, no la unión de dos muestras independientes. | R3.4: **7.988**, con recuentos por quintil iguales a R2.2. | R3.4 muestra los mismos n por quintil a través de los escenarios comparados. | La igualdad observada respalda una comparación emparejada sobre esa población efectiva; no demuestra que todos los resultados R3 compartan siempre el mismo denominador ni que no existan ausencias específicas por nutriente/escenario. |
| **R4 — Aporte por grupos alimentarios** | R4.1 (food_group_shares()) calcula una razón entre totales ponderados de aporte del grupo y total del nutriente. No es una media de proporciones individuales. Si el total ponderado es cero, la participación no se estima. | No hay un total consolidado de hogares visible en la evidencia reunida para asignarlo a R4.1. El constructor conserva n y n_missing, pero la tabla no los recibe automáticamente todos. | La información general de presentación indica que las tablas pueden mostrar n o una nota común, pero no incorporan automáticamente n_missing/n_effective. No se documentó aquí un recuento renderizado específico de R4.1. | No se debe inventar ni trasladar a R4 el denominador de R2/R3. Para interpretar la participación hay que distinguir la razón de totales ponderados de un porcentaje de hogares. La población contribuyente y los faltantes no pueden reconstruirse con el material actualmente consolidado. |

### 17.1 Lectura transversal

1. **Los denominadores son específicos del resultado.** Cambian según adquisición conocida, cantidad estimable, ingesta estimada, nutriente disponible, filtro energético y disponibilidad emparejada entre escenarios.
2. **Los recuentos publicados son tamaños contribuyentes por celda**, no necesariamente el total de hogares elegibles antes de faltantes o exclusiones.
3. **La diferencia R1.4 (7.996) frente a R2.2/R3.4 (7.988)** coincide con los ocho hogares D3 clasificados como all_records_lost. El flujo de cobertura de vehículos puede conservar información de adquisición aunque no exista ingesta nutricional estimable. Es una explicación fuertemente compatible con la evidencia, no una identificación de los mismos ocho hogares.
4. **No se ha demostrado un defecto numérico ni sesgo material.** Sí se ha identificado una limitación de trazabilidad/presentación: el lector no recibe automáticamente todos los recuentos de ausentes y efectivos que conserva el core.
5. La categoría «Sin dato» no aparece en R1.4, R2.2 ni R3.4. Eso describe esas tablas concretas; no prueba que todas las variables de dominio estén completas ni explica exclusiones anteriores.

### 17.2 Contraste dirigido con el análisis original y el flujo actual

La comprobación dirigida sí identifica la regla **computacional** utilizada por el análisis original para la cobertura de vehículos. No identifica, sin embargo, la regla de elegibilidad o respuesta del cuestionario.

**Análisis original** — repositorio `maicel1978/analisis_ENGIH2018`, commit `7caab91`:

1. `scripts/01_import.R` importa `Sociodemograficas_e_ingresos.xlsx`, hoja `Base`, como fuente sociodemográfica.
2. `scripts/04_equivalente_adulto.R` agrupa los registros de personas por `id_hogar_unico`, construye `ema_hogar` y guarda `data_ema_hogar.csv`.
3. `scripts/06_escenarios_fortificacion.R` obtiene de `data_ema_hogar.csv` el marco de identificadores de hogar. Después agrega los registros observados por hogar y grupo de vehículo y ejecuta `complete(id_hogar_unico = hogar$id_hogar_unico, grupo, fill = list(g = 0))`. La cobertura se calcula posteriormente con `g > 0`.

Referencias de código: [`01_import.R`](https://github.com/maicel1978/analisis_ENGIH2018/blob/7caab91/scripts/01_import.R#L337-L345), [`04_equivalente_adulto.R`](https://github.com/maicel1978/analisis_ENGIH2018/blob/7caab91/scripts/04_equivalente_adulto.R#L181-L219) y [`06_escenarios_fortificacion.R`](https://github.com/maicel1978/analisis_ENGIH2018/blob/7caab91/scripts/06_escenarios_fortificacion.R#L50-L104).

**Consecuencia que sí puede afirmarse:** en esa implementación, para los hogares presentes en `data_ema_hogar.csv`, la ausencia de una fila hogar–grupo de vehículo se completa con cero antes de estimar `g > 0`. Por tanto, la operación computacional trata esa ausencia como cero adquisición para el indicador. El marco utilizado es el archivo de hogares derivado de la hoja `Base`; esto no demuestra que dicho marco sea idéntico a la población elegible o respondiente del módulo alimentario.

**Core actual de HCESfort:** en [`R/vehicle-use.R`](https://github.com/maicel1978/hcesfort/blob/desarrollo-v0.1/R/vehicle-use.R#L128-L139), cuando `food_module_response` no está presente no se activa `food_module_nonresponse`; si un hogar no aparece en los registros de gramos recibe `no_food_records`. En [la construcción de filas de uso](https://github.com/maicel1978/hcesfort/blob/desarrollo-v0.1/R/vehicle-use.R#L222-L236), `acquired` parte como `NA` y solo se completa para estados distintos de `food_module_nonresponse` y `no_food_records`. La inspección estática del adaptador complementario `maicel1978/hcesfort.engih2018` (commit `ff797b01ea3b91345afee4d718c45b67001ee4a8`), registrada en §§13–14, indica que `R/households.R::build_households()` no entrega `food_module_response` al core. Por tanto, los hogares sin ninguna fila en gramos quedan con `no_food_records` y `acquired = NA`. En cambio, para un hogar con registros de gramos, la ausencia de registros de un vehículo concreto sí se codifica como `acquired = FALSE` (`n_records > 0` no se cumple). La conservación de `NA` no se aplica indiscriminadamente a todas las combinaciones hogar–vehículo.

**Diferencia confirmada:** para hogares presentes en el marco original pero sin ninguna fila de gramos, el análisis original completa sus combinaciones con cero, mientras que el core actual conserva la adquisición como desconocida (`no_food_records`). Para hogares que sí tienen otros registros de gramos, el core sí produce `FALSE` cuando no hay registros de un vehículo concreto. La diferencia relevante se concentra, por tanto, en los hogares sin registros globales de alimentos; no permite afirmar que todos los ceros por vehículo se traten de modo distinto.

### 17.3 Límite que permanece no determinable

La inspección de los scripts que construyen el marco y calculan la cobertura permite describir la operación original, pero no establece:

- qué hogares eran elegibles para responder al módulo alimentario;
- qué variable o regla del cuestionario identificaba una respuesta válida;
- si la ausencia de registros significaba no adquisición, no respuesta, no aplicabilidad o pérdida/exclusión de registros;
- si la población de `data_ema_hogar.csv` coincide con la población elegible prevista para R1.

Por tanto, la **regla de elegibilidad/respuesta del cuestionario para R1 se clasifica como NO DETERMINABLE** con la evidencia documental y de código disponible en esta revisión. No debe inferirse a partir de los ocho hogares de diferencia entre R1.4 y R2.2/R3.4, ni a partir de la sola presencia/ausencia de filas. Tampoco se ha demostrado un defecto, sesgo o equivalencia entre ambos denominadores.

Esta limitación no justifica modificar el core, el adaptador, los métodos ni los resultados. Para resolver la semántica haría falta una fuente documental explícita del cuestionario o de la regla de elegibilidad/respuesta; no se solicitarán ni transferirán microdatos para sustituir esa documentación.

### 17.4 Cierre documental de M3.2 y transferencia

M3.2 queda **DONE con una limitación documental explícita**: el recorrido de fuentes, el tratamiento computacional original, el tratamiento actual de estados ausentes y la diferencia entre ambos quedan registrados; la semántica de elegibilidad/respuesta no se presenta como resuelta. Este cierre no significa que el denominador original haya sido validado, que R1 esté corregido ni que los informes hayan sido aceptados.

- No repetir el contraste de R1.4, R2.2 y R3.4 ni la inspección de los scripts ya citados.
- No convertir la diferencia de tratamiento en un cambio de código sin evidencia adicional y decisión metodológica del mantenedor.
- La única tarea activa siguiente es **M3.3: revisión crítica, sección por sección, de los informes renderizados existentes en español e inglés**, conforme al charter.
- Mantener intactos el núcleo, los métodos, el adaptador, las plantillas, los datos y los informes durante esta transición.
- No se ejecutó R, tests ni Quarto; no se accedió a microdatos.


## 18. M3.3 — Lectura crítica de readiness: D1–D3 (2026-12-19)

**Alcance:** revisión dirigida del contenido visible de las secciones 1–3 del HTML renderizado `readiness.html` disponible para esta sesión. Se contrastaron D2 y D3 con el comportamiento ya documentado del core. No se repitió el inventario estructural de M3.1 ni la conciliación de denominadores de M3.2.

### 18.1 Hallazgo: el cero de no respuesta no es una observación de respuesta del cuestionario

En D2, la variable `households$food_module_response` aparece como **opcional**, **no presente**, y con finalidad «estado de cada hogar». En D3, la fila «No respuesta al módulo de alimentos» presenta **n = 0**.

El comportamiento del core ya documentado en §11.5 y §17.2 se confirma en `R/vehicle-use.R`: cuando la columna `food_module_response` no existe, el estado `food_module_nonresponse` se inicializa como `FALSE` para todos los hogares. Por tanto, el cero mostrado en D3 significa que ningún hogar fue marcado por el core como no respondiente bajo esa entrada; **no demuestra que el cuestionario no tuviera hogares no respondientes ni que la respuesta del módulo se haya observado**.

La combinación de D2 y D3 puede inducir al lector a interpretar el cero como un recuento empírico. La ausencia de la variable y el comportamiento por defecto no se explican junto a la tabla.

### 18.2 Clasificación y límite

- **Confirmado:** D2 muestra la variable ausente; D3 muestra cero; el core no activa el estado de no respuesta cuando la columna falta.
- **Problema de presentación/interpretación:** el cero puede leerse como ausencia observada de no respuesta, aunque procede del comportamiento por defecto ante una variable no suministrada.
- **No determinable (sin cambio):** la elegibilidad y respuesta real del módulo alimentario en R1. Se mantiene el cierre de M3.2 en §17.3; este hallazgo no lo reabre.
- **No demostrado:** error computacional, sesgo o denominador alternativo correcto.

La condición «opcional» describe el contrato general del core; no significa que la variable sea prescindible para identificar empíricamente la no respuesta del módulo en una aplicación concreta.

### 18.3 Alcance de la revisión

D1–D3 se revisaron como contenido visible. Los aspectos de D1 sobre habilitación y umbral cero ya están tratados en las notas previas y no se vuelven a investigar aquí. No se propone todavía una redacción sustitutiva ni se modifica el informe.

En esta sesión se localizaron los HTML renderizados en español `readiness.html` y `results.html`. No se localizó un artefacto HTML renderizado en inglés en la Library accesible; por tanto, la revisión bilingüe de los resultados reales aún no puede darse por completada. Esto no contradice que las plantillas y etiquetas del paquete tengan versiones en ambos idiomas.

**No se ejecutó R, tests ni Quarto; no se accedió a microdatos y no se modificó código, método, adaptador, plantilla ni informe.**

### 18.4 Siguiente paso único

Continuar M3.3 con la revisión dirigida de la sección 4 de `readiness.html` (D4, escalera de vinculación), sin repetir la revisión estructural ni volver a inspeccionar D1–D3 salvo que aparezca evidencia nueva.


## 19. M3.3 — Lectura crítica de readiness: D4 (escalera de vinculación) (2026-12-19)

**Alcance:** revisión dirigida del contenido visible de la sección 4 y el Cuadro D4 de `readiness.html` en español. Se inspeccionaron los encabezados, las cinco etapas, los recuentos y la nota al pie. No se abrió código fuente para reconstruir los cálculos ni se re-renderizó el informe. No se accedió a microdatos.

### 19.1 Contenido observado

El Cuadro D4 presenta estas etapas:

| Paso | Registros | Hogares | Registros (%) | Gramos (%) |
|---|---:|---:|---:|---:|
| Registros incluidos | 378.197 | 8.786 | 100,0 | — |
| Con cantidad y unidad | 378.197 | 8.786 | 100,0 | — |
| Convertidos a gramos | 350.898 | 8.779 | 92,8 | 100,0 |
| Emparejados con la composición | 325.953 | 8.778 | 86,2 | 98,6 |
| Vinculados (emparejamiento validado, porción comestible) | 325.953 | 8.778 | 86,2 | 98,6 |

La nota informa 2.271 registros excluidos por la regla de inclusión del adaptador y aclara que la tabla de adquisiciones no contiene gasto, por lo que no se presentan proporciones de gasto.

### 19.2 Hallazgos de interpretación y presentación

1. **Denominadores de las proporciones insuficientemente explicitados.** Los porcentajes de registros son compatibles con usar 378.197 registros incluidos como denominador: 350.898/378.197 = 92,8 % y 325.953/378.197 = 86,2 % (redondeados). Sin embargo, el encabezado no declara esa base. La columna «Gramos (%)» pasa de 100,0 en «Convertidos a gramos» a 98,6 en los pasos posteriores, pero el informe no explica junto al cuadro que el 100,0 corresponde a los gramos convertidos ni cómo se define/pesa ese total. El lector debe inferir que las dos columnas porcentuales usan bases distintas.

2. **Dos etapas consecutivas con resultados idénticos.** «Emparejados con la composición» y «Vinculados (emparejamiento validado, porción comestible)» presentan exactamente los mismos recuentos de registros, hogares y porcentajes. Esto podría significar que todos los registros emparejados ya cumplen los requisitos de validación y porción comestible, pero el cuadro no lo explica. También puede hacer que las dos filas parezcan duplicadas. La igualdad observada no demuestra que las etapas sean conceptualmente idénticas ni que exista un error.

3. **La exclusión del adaptador queda sin trazabilidad local.** La nota comunica 2.271 registros excluidos por la regla de inclusión, pero no identifica cuál es la regla ni cuál era el total de registros antes de aplicarla. El lector no puede reconstruir con seguridad el universo de partida solo a partir del cuadro. No se afirma que el recuento sea incorrecto.

4. **Los recuentos de hogares son contribuyentes por etapa, no un denominador general.** La caída de 8.786 a 8.779 y luego a 8.778 es visible, pero no se explica qué significa que un hogar «contribuya» a cada etapa ni por qué desaparecen hogares. No debe interpretarse automáticamente como hogares excluidos por completo del análisis.

### 19.3 Clasificación y límites

- **Confirmado en el HTML:** los valores y rótulos transcritos arriba; las dos últimas etapas muestran los mismos recuentos; la nota menciona 2.271 exclusiones por la regla de inclusión del adaptador.
- **Comprobación aritmética limitada:** 350.898/378.197 redondea a 92,8 % y 325.953/378.197 redondea a 86,2 %. Esto respalda la base aparente de la columna «Registros (%)», pero no valida la procedencia de los recuentos ni los cálculos de gramos.
- **Problema confirmado de comunicación:** no se explicitan las bases de «Gramos (%)», el significado de la igualdad entre las dos etapas finales ni la regla que produce las 2.271 exclusiones.
- **Documentado, no verificado:** que la regla de inclusión pertenece al adaptador; el HTML lo afirma, pero esta revisión no inspeccionó su implementación.
- **No determinable en esta revisión:** si las dos últimas etapas son computacionalmente distintas, por qué no se pierde ningún registro entre ellas, cómo se construye el denominador ponderado de gramos y qué hogares explican las reducciones entre etapas.
- **No demostrado:** error de cálculo, sesgo, pérdida indebida de hogares o necesidad de modificar el core/adaptador.

### 19.4 Recomendación de revisión, no decisión de edición

Si el mantenedor decide revisar la redacción, la explicación mínima debería definir por separado: (a) la base de los porcentajes de registros; (b) la base ponderada de los porcentajes de gramos; (c) qué condición adicional representa la etapa «Vinculados» frente a «Emparejados»; y (d) la regla de inclusión que explica los 2.271 registros excluidos. No se propone cambiar cifras ni fusionar filas sin contrastar primero la definición del constructor y la regla del adaptador.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 19.5 Siguiente paso único

Continuar M3.3 con la sección 5 de `readiness.html` (D5, cola de trabajo), sin repetir D4 ni volver a D1–D3 salvo que aparezca evidencia nueva.

## 20. M3.3 — Lectura crítica de readiness: D5 y D6 (cola de trabajo) (2026-12-19)

**Alcance:** revisión dirigida de la tabla D5 y el rótulo/caption de la figura D6 en la sección 5 de `readiness.html` en español. Se inspeccionaron los encabezados, primeras filas, última fila y la continuidad de los valores acumulados; no se revisaron individualmente los 731 elementos. No se abrió código fuente ni se re-renderizó el informe. No se accedió a microdatos.

### 20.1 Contenido observado

- D5 contiene 731 filas numeradas y presenta: orden, código del alimento, motivo por el que no se vincula, unidades sin gramos, registros no vinculados, gramos (%) y gramos vinculados al resolverlo (%).
- En las primeras filas, la contribución de gramos es 0,2 %, 0,1 % y 0,1 %; el último campo pasa de 98,8 % a 98,9 % y 99,0 %, respectivamente.
- En la última fila visible (orden 731), el alimento S3A:97 tiene 56 unidades sin gramos, un registro no vinculado, «—» en gramos (%) y 100,0 % en gramos vinculados al resolverlo (%).
- D6 se titula «Proporción vinculada a medida que se resuelven los alimentos de la cola, %».
- D1 ya informa que quedan 731 alimentos por vincular y que representan 1,4 % de los gramos incluidos; esta revisión no vuelve a auditar ese agregado.

### 20.2 Hallazgos de interpretación y presentación

1. **La naturaleza acumulada de la última columna no queda explícita en D5.** La progresión 98,8 → 98,9 → 99,0 y el 100,0 de la última fila, junto con el título de D6, son compatibles con una proporción acumulada de gramos vinculados tras resolver cada alimento en el orden de la cola. El encabezado «Gramos vinculados al resolverlo (%)» no dice «acumulado» ni define la base. El lector puede confundirla con la contribución individual del alimento.

2. **«Unidades sin gramos» requiere definición.** La columna muestra listas de valores separados por punto y coma (por ejemplo, «24; 31» o «56»), pero D5 no explica si son códigos de unidad, valores/categorías originales u otra representación. Tampoco explica por qué un alimento puede tener unidades sin gramos y, simultáneamente, registros no vinculados.

3. **La cola mezcla alimentos con y sin contribución de gramos.** Algunas filas muestran «—» en «Gramos (%)» y aun así permanecen en la lista por unidades sin gramos o registros no vinculados. Por tanto, no todos los 731 elementos aportan una proporción de gramos cuantificable. La cifra agregada de 1,4 % debe entenderse como contribución conjunta de los gramos observables no vinculados, no como una contribución positiva de cada fila; esa distinción no se explica junto a D5.

4. **La tabla es una lista operativa extensa, no un resumen de decisión.** Sus 731 filas pueden servir como cola detallada, pero la sección no ofrece una síntesis breve que indique cuántos elementos tienen gramos cuantificables, cuántos carecen de gramos y qué criterio ordena la prioridad. El orden numérico por sí solo no informa al lector del criterio de priorización.

### 20.3 Clasificación y límites

- **Confirmado en el HTML:** D5 contiene 731 filas; las columnas y ejemplos descritos arriba; existen filas con «—» en gramos (%); D6 se presenta como proporción vinculada a medida que se resuelven los alimentos de la cola.
- **Inferencia apoyada por la secuencia visible, no verificada en código:** la última columna de D5 parece ser acumulada, ya que crece de forma secuencial y llega a 100,0 % al final. No se confirma la fórmula ni el denominador.
- **Problema de comunicación:** el carácter acumulado, el significado de «unidades sin gramos» y el criterio de orden/prioridad no se explican con claridad suficiente.
- **Documentado, no verificado:** que los 731 alimentos representan conjuntamente 1,4 % de los gramos incluidos; la cifra está declarada en D1, pero no se recalculó ni se reconstruyó desde los microdatos.
- **No demostrado:** error de cálculo, sesgo, que cada uno de los 731 alimentos aporte gramos positivos, ni que la cola esté ordenada por un criterio incorrecto.

### 20.4 Recomendación de revisión, no decisión de edición

Si se revisa esta sección, aclarar en una nota breve la base y el carácter acumulado de la última columna, definir qué representa «unidades sin gramos» y declarar el criterio de ordenación. Considerar un resumen compacto de la cola (elementos con/sin gramos y contribución agregada), manteniendo el detalle completo como tabla de trabajo o anexo. No cambiar el orden, eliminar filas ni redefinir la cola sin revisar primero su constructor y la regla del adaptador.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 20.5 Siguiente paso único

Continuar M3.3 con la sección 6 de `readiness.html` (regla de parada y su costo; D7/D8), sin repetir D5/D6 ni D1–D4 salvo que aparezca evidencia nueva.

## 21. M3.3 — Lectura crítica de readiness: D7–D8 (regla de parada y dominios) (2026-12-19)

**Alcance:** revisión dirigida del contenido visible de la sección 6 y los cuadros D7/D8 de `readiness.html` en español. Se inspeccionaron el texto de la regla, los recuentos, los intervalos y las notas. No se abrió código fuente para validar los estimadores ni se re-renderizó el informe. No se accedió a microdatos.

### 21.1 Contenido observado

- D7 informa una proporción no vinculada de **1,4 %** de los gramos, con IC 95 % **[1,3; 1,5]**, y declara: «Regla: vincular al menos el 0 % de los gramos incluidos. La regla se cumple»; el tamaño indicado es **8.892 hogares**.
- D8 por región presenta cuatro dominios: Este (n = 1.971; 1,7 %), Gran Santo Domingo (n = 1.959; 1,3 %), Norte o Cibao (n = 2.730; 1,4 %) y Sur (n = 2.232; 1,2 %). Los n suman 8.892.
- D8 por quintil presenta n = 2.023, 1.889, 1.757, 1.731 y 1.492; suman también 8.892. La proporción no vinculada va de 1,1 % en quintil 1 a 1,6 % en quintil 5.
- Las dos tablas D8 comparan cada dominio con el «resto de los hogares» e informan diferencia en puntos porcentuales, IC 95 % y una marca sí/no. La nota declara que no se ajusta por comparaciones múltiples.
- Tras la tabla por quintil, el texto indica que ningún valor de la variable de dominio «zona» difiere del resto de los hogares.

### 21.2 Hallazgos de interpretación y presentación

1. **La regla de parada sigue siendo no informativa con el umbral mostrado.** D7 vuelve a mostrar un umbral de 0 % y lo declara cumplido, pese a que la proporción no vinculada es 1,4 %. La cuestión del umbral cero ya estaba identificada en la revisión previa de D1; se registra aquí como persistencia en D7, no como una nueva auditoría del cálculo. No se concluye que el código haya aplicado mal el umbral: falta determinar si el valor cero es una configuración deliberada, un valor por defecto o una entrada de esta aplicación.

2. **El «costo» de la regla de parada no se define en términos interpretativos.** D7 muestra la proporción de gramos no vinculados, pero no explica en el texto qué representa ese 1,4 % como costo de detener la vinculación ni qué consecuencias analíticas tiene. No debe interpretarse como costo monetario.

3. **Los intervalos redondeados pueden parecer incompatibles con la marca sí/no.** En la tabla por quintil, quintil 2 aparece como «sí» aunque el límite superior mostrado es 0,0; quintil 5 también aparece como «sí» con límite inferior mostrado de 0,0. La nota define la diferencia mediante exclusión de cero. Es posible que los intervalos no redondeados excluyan cero y que el redondeo a una decimal produzca 0,0; sin valores de precisión completa no puede confirmarse una contradicción estadística. La presentación sí puede confundir al lector.

4. **La comparación con el resto de los hogares necesita una frase de interpretación.** El cuadro presenta contrastes de cada región/quintil contra su complemento, no comparaciones pareadas entre todas las regiones o entre todos los quintiles. Aunque el encabezado «Resto de los hogares» lo sugiere, una frase aclaratoria evitaría que las marcas «sí/no» se lean como diferencias entre todos los dominios.

5. **La advertencia por comparaciones múltiples está presente y debe conservarse.** La nota declara explícitamente que no se aplica ajuste por comparaciones múltiples. Por tanto, los resultados significativos por región/quintil deben interpretarse como contrastes exploratorios no ajustados, no como evidencia confirmatoria de diferencias globales.

### 21.3 Clasificación y límites

- **Confirmado en el HTML:** D7 muestra 1,4 % [1,3; 1,5] y una regla de al menos 0 %; los n de las cuatro regiones y cinco quintiles suman 8.892; las tablas comparan cada dominio con el resto; la nota de ausencia de ajuste por comparaciones múltiples está presente.
- **Problema de comunicación confirmado:** el umbral cero produce una declaración de cumplimiento poco informativa; no se explica el sentido del «costo»; la comparación con el resto puede beneficiarse de una frase interpretativa.
- **Ambigüedad de redondeo, no error demostrado:** las marcas «sí» de quintil 2 y 5 acompañan intervalos cuyos extremos se muestran como 0,0. Los intervalos sin redondear no están disponibles en el HTML.
- **No determinable:** si el umbral cero es deliberado o un valor por defecto; si los intervalos sin redondear excluyen cero; si las diferencias observadas son robustas a un ajuste por comparaciones múltiples.
- **No demostrado:** error en los estimadores, clasificación incorrecta de significación, sesgo o defecto de cobertura.

### 21.4 Recomendación de revisión, no decisión de edición

Si se revisa esta sección, explicar el significado sustantivo de la proporción no vinculada como costo, hacer visible el umbral configurado y su origen, y considerar mostrar más precisión en los extremos de los IC cuando la marca de diferencia dependa de un valor próximo a cero. Mantener la advertencia sobre comparaciones múltiples. No cambiar umbrales, intervalos ni criterios de significación sin inspeccionar el constructor y acordar una decisión metodológica.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 21.5 Siguiente paso único

Continuar M3.3 con la sección 7 de `readiness.html` (D9, plausibilidad de la energía), sin repetir D7/D8 ni D1–D6 salvo que aparezca evidencia nueva.

## 22. M3.3 — Lectura crítica de readiness: D9–D10 (plausibilidad energética y decisiones) (2026-12-19)

**Alcance:** revisión dirigida de la Figura D9, su texto explicativo y el Cuadro D10 de `readiness.html` en español. Se inspeccionó visualmente el histograma D9 y se extrajo el contenido tabular D10. Se contrastó una etiqueta de D10 con la decisión aprobada D-011. No se abrió código fuente para validar estimadores, umbrales o decisiones del adaptador. No se re-renderizó el informe ni se accedió a microdatos.

### 22.1 Contenido observado

- D9 presenta la distribución de ingesta aparente de energía por equivalente de mujer adulta. La mediana declarada es 2.249 kcal/día (IC 95 %: 2.205–2.304), equivalente al 98,2 % de la energía de referencia de 2.291 kcal/día. La razón 2.249/2.291 redondea a 98,2 %.
- El histograma muestra límites discontinuos en 500 y 6.000 kcal/día y una línea continua en 2.291 kcal/día. El eje vertical indica porcentaje de hogares.
- El texto indica n = 8.778 hogares, 524 hogares por encima de 6.000 kcal que no se representan y 790 hogares fuera del rango plausible que quedan fuera del informe de resultados mediante `energy_action = "exclude"`.
- D10 contiene 14 decisiones/supuestos de la aplicación y una columna de evidencia. Entre ellos declara que no hay mínimos de cobertura de composición, registros usados o gramos vinculados (umbral 0); que no se desactivan dominios por celdas pequeñas; y que la exclusión energética usa 500–6.000 kcal por equivalente/día por elección del análisis original, sin fuente publicada.
- En la fila «Dominios», D10 denomina la variable `QUINTIL` «quintil de gasto» y señala que su definición per cápita está pendiente de documentación de la ONE.

### 22.2 Hallazgos de interpretación y coherencia

1. **La figura explica la truncación superior, pero la relación entre n y hogares no representados puede aclararse.** El histograma termina en 6.000 kcal y la nota dice que 524 hogares por encima de ese límite no se representan. El informe no aclara si n = 8.778 describe el conjunto de hogares con AFE disponible antes de truncar la figura o solo los hogares efectivamente dibujados. No se afirma que la figura sea incorrecta.

2. **La proporción de 8,7 % no se reconcilia explícitamente con el recuento de 790 hogares.** 790/8.778 equivale aproximadamente a 9,0 %, mientras que el texto presenta 8,7 % (IC 95 %: 8,1–9,5). Una estimación ponderada puede explicar la diferencia, pero el texto de D9 no indica si la proporción y el intervalo son ponderados mientras el recuento es no ponderado. Esto es una ambigüedad de presentación, no evidencia de un error.

3. **La exclusión tiene una consecuencia analítica importante que conviene hacer explícita.** D9 y D10 dicen que los hogares fuera del rango plausible se excluyen de los resultados. El lector debe distinguir que la figura diagnóstica los describe/identifica, mientras que el informe de resultados trabaja con la población posterior a esa exclusión. El texto actual lo menciona, pero no cuantifica allí el tamaño de la población que queda para resultados ni explica que el filtro afecta sus denominadores.

4. **La procedencia del rango energético queda documentada como elección, no como criterio validado.** D10 atribuye el rango 500–6.000 kcal a la elección del análisis original y dice que no tiene fuente publicada. Esto es trazabilidad útil, pero no debe leerse como umbral normativo o validado externamente. No se revisó aquí su justificación científica.

5. **D10 mezcla decisiones, supuestos y asuntos pendientes sin una columna de estado.** Algunas filas describen opciones aplicadas; otras reconocen que falta documentación o una fuente publicada. El título «Decisiones tomadas con los datos» puede sugerir que todo está resuelto, aunque la propia tabla conserva incertidumbres. El cuadro es útil como registro de trazabilidad, pero su estado epistemológico no siempre se distingue.

6. **Conflicto confirmado con D-011 en la etiqueta del quintil.** D10 llama «quintil de gasto» a `QUINTIL`, aunque admite que su definición per cápita está pendiente. D-011 de `DECISIONS.md` aprobó expresamente el rótulo neutral «Quintil suministrado por la encuesta» / “Survey-provided quintile” hasta disponer de documentación directa. La denominación actual de D10 —y la usada en D8— no está alineada con esa decisión aprobada. Esto es una inconsistencia documental/terminológica; no autoriza a reinterpretar ni recalcular la variable.

### 22.3 Clasificación y límites

- **Confirmado en el HTML:** los valores y notas de D9; los 524 hogares sobre 6.000 no representados; los 790 hogares fuera del rango excluidos; los contenidos de D10 descritos; la denominación «quintil de gasto».
- **Comprobación aritmética limitada:** 2.249/2.291 ≈ 98,2 %; 790/8.778 ≈ 9,0 %, distinto del 8,7 % publicado.
- **Ambigüedad de presentación:** base de n frente a hogares no dibujados; posible diferencia entre porcentaje ponderado y recuento no ponderado; efecto de la exclusión energética sobre la población de resultados; ausencia de estado explícito para decisiones aún pendientes.
- **Conflicto documental confirmado:** la etiqueta «quintil de gasto» en D10/D8 contradice el rótulo neutral aprobado en D-011.
- **Documentado, no verificado:** el rango 500–6.000 como elección del análisis original; la tabla indica que no tiene fuente publicada. La lógica computacional de `energy_action` no se auditó en esta revisión.
- **No determinable:** si 8,7 % es ponderado, si n incluye los 524 hogares no representados, y la justificación científica independiente del rango energético.
- **No demostrado:** error en el histograma, estimador, intervalo, exclusión o cálculo de la energía de referencia.

### 22.4 Recomendación de revisión, no decisión de edición

Si se revisan estos apartados, indicar explícitamente la base de n y si los porcentajes/IC están ponderados; distinguir recuentos no ponderados de estimaciones de encuesta; resumir el efecto de la exclusión sobre la población de resultados; identificar el rango energético como elección de esta aplicación pendiente de justificación externa; y separar en D10 decisiones aprobadas, supuestos operativos y asuntos con fuente pendiente. La etiqueta de quintil debe armonizarse con D-011 antes de aceptar el informe. No cambiar el rango ni la exclusión sin un proceso metodológico separado.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 22.5 Siguiente paso único

Completar la revisión de `readiness.html` con su apéndice/inventario y luego pasar a la revisión sección por sección de `results.html`, sin repetir D1–D10.

## 23. M3.3 — Cierre de readiness: apéndice DA1 (2026-12-19)

**Alcance:** revisión de la estructura y el contenido tabular del apéndice DA1 de `readiness.html` en español. Se extrajeron las 36 filas de la tabla. No se contrastaron todos los campos con microdatos ni con el constructor del inventario.

### 23.1 Contenido observado

- DA1 es un inventario de 36 filas con las columnas: tabla, variable, papel, presente, faltantes (%) y necesaria para.
- DA1 contiene variables esenciales y opcionales, incluidas variables opcionales presentes y completas. El texto de D2 ya indica que esas variables opcionales presentes y completas solo aparecen en DA1; por tanto, DA1 y D2 cumplen funciones distintas y no son duplicados exactos.
- DA1 confirma que `households$food_module_response` es opcional y no está presente; la finalidad indicada es «estado de cada hogar». Este dato ya está tratado en §18 y no se reabre.
- DA1 describe `households$quintile` como necesaria para «análisis por quintil de gasto».

### 23.2 Hallazgo

**La etiqueta de quintil vuelve a contradecir D-011.** DA1 usa «análisis por quintil de gasto» para `households$quintile`, en línea con D8/D10, mientras que D-011 exige el rótulo neutral «Quintil suministrado por la encuesta» hasta que exista documentación directa de su definición. Se trata de la misma inconsistencia terminológica ya registrada en §22. No se cuenta como un hallazgo independiente ni se interpreta como prueba de que la variable esté mal calculada.

### 23.3 Clasificación y límites

- **Confirmado:** DA1 tiene 36 filas y distingue inventario completo de la selección más acotada de D2.
- **Confirmado:** la etiqueta de quintil no está alineada con D-011.
- **No demostrado:** duplicación funcional entre DA1 y D2, error en los datos de presencia/faltantes o problema computacional del inventario.
- **Límite:** no se auditó la exactitud de cada porcentaje de faltantes ni la correspondencia de todas las variables con sus contratos.

**Cierre de readiness:** la lectura dirigida de las secciones 1–8 y DA1 queda completada para el HTML en español disponible, con las limitaciones y hallazgos registrados en §§18–23. Esto no equivale a aceptación del informe, verificación de cálculos ni revisión bilingüe completa: el HTML renderizado en inglés sigue sin estar disponible en la Library accesible.

### 23.4 Siguiente paso único

Iniciar M3.3 sobre `results.html` en español, empezando por su primera sección y sin trasladar automáticamente los hallazgos de readiness: cada resultado debe revisarse en su propio contexto.

## 24. M3.3 — Lectura crítica de results: hallazgos principales y R1 (cobertura de vehículos) (2026-12-19)

**Alcance:** primera revisión del HTML `results.html` en español: figura R0 («Hallazgos principales») y figuras/cuadros R1.1–R1.4 («Cobertura de los vehículos»). Se inspeccionaron las figuras rasterizadas y las tablas correspondientes del apéndice. No se rehicieron estimaciones ni se abrió código fuente. No se accedió a microdatos.

### 24.1 Hallazgos principales (R0)

- R0 compara la línea de base sin fortificación con los escenarios aplicables por nutriente. El texto identifica expresamente el resultado como **ingesta aparente, no ingesta habitual**, y advierte que no debe leerse como prevalencia de inadecuación; esta cautela metodológica es importante y debe conservarse.
- La figura usa paneles por nutriente y muestra valores puntuales. El valor de vitamina D está muy próximo al límite derecho del panel (97,6 %), por lo que su etiqueta queda visualmente apretada junto al borde.
- El tamaño indicado es n = 7.988 hogares, consistente con la exclusión energética descrita en readiness y con el denominador documentado en §17. No se reabre aquí la diferencia de ocho hogares ya conciliada documentalmente en M3.2.

### 24.2 Cobertura de vehículos (R1.1–R1.4)

- R1.1 presenta hogares que adquieren cada vehículo y hogares que lo adquieren en forma fortificable. Las dos columnas tienen valores idénticos para los nueve vehículos; por eso las dos series se superponen visualmente y aparece un punto por vehículo. La nota indica además que el 100 % de los gramos de cada vehículo es fortificable. La superposición no es, por sí sola, un dato ausente.
- R1.2 resume la adquisición de trigo en cualquier forma (94,7 %) y de cualquier vehículo (99,1 %); las definiciones de ambos grupos aparecen en el texto.
- R1.3 presenta medianas de gramos por EMA y día entre hogares que adquieren cada vehículo. Galletas dulces y repostería muestran mediana 0 g, con IC 95 % [0, 1], pese a tener n = 1.682 y n = 829, respectivamente. Esto puede deberse al redondeo a gramos enteros o a la distribución de cantidades, pero el informe no lo explica. No se demuestra un error.
- El eje de R1.3 usa la abreviatura «EMA»; la leyenda del gráfico la utiliza sin desarrollarla, aunque el título del cuadro sí escribe «equivalente de mujer adulta». Conviene mantener la denominación desarrollada o definir la abreviatura.
- R1.4 presenta proporciones muy pequeñas de hogares que no adquieren ningún vehículo (0,3–2,1 %), pero los tres gráficos usan un eje horizontal de 0 a 100 %. La escala comprime los puntos y los IC, haciendo difícil apreciar las diferencias; los valores impresos ayudan, pero no compensan completamente la escala.
- Los recuentos de R1.4 suman 7.996 hogares en región (1.754 + 1.790 + 2.440 + 2.012), zona (5.818 + 2.178) y quintil (1.882 + 1.756 + 1.623 + 1.525 + 1.210).

### 24.3 Clasificación y límites

- **Confirmado en el HTML:** los valores de R0/R1, las columnas idénticas de R1.1, las medianas 0 de R1.3 con sus IC y los recuentos de R1.4.
- **Fortaleza de comunicación:** R0 aclara que la ingesta es aparente y no habitual, y que las cifras sirven para comparar escenarios sobre los mismos datos, no para estimar prevalencia de inadecuación.
- **Problemas de presentación:** etiqueta de vitamina D próxima al borde en R0; mediana 0 sin explicación en dos vehículos; abreviatura EMA sin desarrollo en el eje; escala 0–100 poco informativa en R1.4.
- **Confirmado como repetición del conflicto D-011:** R1.4 usa «quintil de gasto», la misma etiqueta no alineada ya identificada en readiness §§22–23. No se registra como un defecto nuevo.
- **No demostrado:** error en los cálculos de cobertura, medianas o intervalos; pérdida de la segunda serie de R1.1; ni error de denominador. La diferencia n = 7.996 frente a n = 7.988 está ya documentada en M3.2 y no se reabre.

### 24.4 Recomendación de revisión, no decisión de edición

Conservar la cautela metodológica de R0. Si se revisan las figuras, evitar el recorte de etiquetas cerca de los límites, explicar el redondeo/interpretación de medianas 0, desarrollar EMA en el eje y usar una escala que permita leer las proporciones pequeñas de R1.4. La etiqueta del quintil debe armonizarse con D-011. No modificar cifras ni métodos sin evidencia adicional.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 24.5 Siguiente paso único

Continuar M3.3 con la sección 2 de `results.html` (R2, ingesta aparente inadecuada), sin repetir R0 ni R1.

## 25. M3.3 — Lectura crítica de results: R2 (ingesta aparente inadecuada) (2026-12-19)

**Alcance:** revisión de las figuras R2.1 y R2.2 y sus cuadros correspondientes en el apéndice de `results.html` en español. Se inspeccionaron las figuras por nutriente, región, zona y quintil, y se contrastaron con los valores de las tablas. No se rehicieron estimaciones ni se abrió código fuente. No se accedió a microdatos.

### 25.1 Contenido observado

- R2.1 presenta la proporción de hogares con ingesta aparente inadecuada sin fortificación: hierro 79,7 %, zinc 44,6 %, folato 73,1 %, vitamina A 77,7 %, vitamina B12 47,7 %, vitamina D 97,6 % y vitamina E 88,4 %. Los valores coinciden con R0 y con el Cuadro R2.1.
- R2.2 presenta estimaciones por región, zona y quintil, con una línea discontinua para la estimación nacional. Los recuentos de hogares suman 7.988 en las tres particiones: región (1.750 + 1.790 + 2.437 + 2.011), zona (5.811 + 2.177) y quintil (1.880 + 1.756 + 1.621 + 1.525 + 1.206).
- Los valores que aparecen en las figuras coinciden con los de los cuadros del apéndice en los puntos revisados. La nota define de nuevo la medida como ingesta aparente, no habitual, y advierte que no es una prevalencia de inadecuación.

### 25.2 Hallazgos de interpretación y presentación

1. **Etiquetas de vitamina D próximas al límite del panel.** En las figuras por región y zona, varios valores de vitamina D se sitúan entre 97 % y 98 %; sus etiquetas quedan muy próximas al límite derecho del eje 0–100 y algunas aparecen visualmente apretadas. El patrón ya se observó en R0 y es una cuestión de presentación, no de cálculo.

2. **La denominación del quintil vuelve a contradecir D-011.** R2.2 y el cuadro por quintil usan «quintil de gasto». Es la misma inconsistencia terminológica registrada en readiness y R1; no se cuenta como un hallazgo independiente.

3. **La lectura descriptiva frente a una comparación inferencial no se explicita.** La línea discontinua representa la estimación nacional y cada punto representa un dominio. Aunque se muestran IC 95 %, el texto no debe interpretarse como una prueba de diferencias entre dominios: no se presentan contrastes pareados ni una regla de significación para estas figuras. La leyenda de la línea nacional está presente, pero una frase que aclare el carácter descriptivo evitaría sobreinterpretación.

### 25.3 Clasificación y límites

- **Confirmado en el HTML:** valores nacionales R2.1; particiones y n de R2.2; coincidencia de los valores revisados entre figuras y tablas; presencia de la línea nacional discontinua.
- **Comprobación aritmética limitada:** los n de región, zona y quintil suman 7.988 en cada partición.
- **Problemas de presentación:** etiquetas de vitamina D apretadas en el extremo derecho; carácter descriptivo de las comparaciones entre dominios no declarado explícitamente.
- **Conflicto documental repetido:** «quintil de gasto» contradice D-011; se trata del mismo hallazgo transversal ya registrado.
- **No demostrado:** error en estimaciones, intervalos, denominadores o valores de las figuras. No se auditó la construcción de los IC ni el diseño muestral.

### 25.4 Recomendación de revisión, no decisión de edición

Si se revisan estas figuras, mejorar el espacio disponible para etiquetas cercanas a 100 % y aclarar que la línea nacional es una referencia descriptiva, no una prueba de diferencias entre dominios. Armonizar la etiqueta del quintil con D-011. Mantener la advertencia sobre ingesta aparente. No cambiar cifras ni métodos sin evidencia adicional.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 25.5 Siguiente paso único

Continuar M3.3 con la sección 3 de `results.html` (R3, escenarios de fortificación), sin repetir R0–R2.

## 26. M3.3 — Lectura crítica de results: R3 (escenarios de fortificación) (2026-12-19)

**Alcance:** revisión de la estructura y las tablas R3.1–R3.4, y de las figuras R3.2, R3.3 y R3.4 del HTML `results.html` en español. Se inspeccionaron las cinco figuras R3.2, la figura R3.3 y una figura representativa R3.4; se contrastaron encabezados y valores tabulares disponibles. No se rehicieron estimaciones ni se abrió código fuente. No se accedió a microdatos.

### 26.1 Contenido observado

- R3.1 contiene 105 filas y documenta seis escenarios, sus vehículos, nutrientes, compuestos/formas, niveles, cumplimiento y fuentes.
- R3.2 presenta, por nutriente, la línea de base sin fortificación y los escenarios aplicables, junto con la diferencia pareada en puntos porcentuales. El Cuadro R3.2 contiene IC 95 % de las diferencias.
- R3.3 presenta hogares por encima del nivel máximo por escenario para hierro, zinc, folato y vitamina A; la figura muestra IC 95 % y sus barras son visibles.
- R3.4 presenta efectos por quintil y escenario para hierro, zinc, folato, vitamina A y vitamina B12. El panel de diferencias incluye intervalos y referencia de cero.
- R3.4 vuelve a usar «quintil de gasto», igual que R1/R2 y readiness; esta etiqueta no está alineada con D-011.

### 26.2 Hallazgos de interpretación y presentación

1. **Los IC de R3.2 no se representan de forma uniforme entre nutrientes.** En las figuras de zinc, vitamina A y vitamina B12 se distinguen barras horizontales de IC en el panel de diferencias. En la figura de folato, el panel derecho muestra los puntos sin barras visibles, aunque el Cuadro R3.2 sí contiene IC 95 % (por ejemplo, para el escenario 3: [-64,0; -61,1]). En hierro los intervalos son estrechos y pueden quedar ocultos por el marcador; en folato la anchura tabulada debería ser visualmente apreciable. Se confirma una discrepancia de presentación en la figura de folato, no un error en el cálculo del intervalo.

2. **La tabla R3.1 es extensa pero tiene función de trazabilidad.** Sus 105 filas detallan las combinaciones escenario–vehículo–nutriente. La extensión no demuestra redundancia; cualquier resumen debería complementar, no sustituir, el detalle de fuentes y niveles.

3. **Los escenarios acumulativos se explican en el texto.** El informe aclara que un escenario enumera todos los vehículos que fortifica y por eso repite los vehículos del anterior. También aclara que solo los gramos fortificables reciben fortificante y que producción propia/elaboración casera no reciben nada. Esta explicación debe conservarse.

4. **La etiqueta del quintil repite el conflicto transversal con D-011.** R3.4 denomina el dominio «quintil de gasto»; no es una nueva cuestión metodológica, sino la persistencia del mismo desacuerdo de rotulación documentado en readiness y R1/R2.

5. **La lectura de R3.4 es visualmente densa.** El gráfico apila cinco escenarios por cinco quintiles y coloca las etiquetas de escenario giradas en el borde derecho. La estructura permite comparar, pero exige esfuerzo de lectura. No se demuestra que el gráfico sea incorrecto; una versión complementaria por escenario o una tabla resumen podría facilitar la interpretación sin eliminar el detalle.

### 26.3 Clasificación y límites

- **Confirmado en el HTML:** estructura y número de filas de R3.1; seis escenarios; presencia de IC en Cuadro R3.2; figura R3.3 con barras de IC; R3.4 por quintil y escenario.
- **Discrepancia de presentación confirmada:** los IC de la figura R3.2 de folato no se ven, aunque están en la tabla. No se ha identificado la causa técnica.
- **Problemas de legibilidad:** densidad de R3.4 y rotulación repetida «quintil de gasto».
- **No demostrado:** error de estimación, de diferencia pareada, de IC o de cumplimiento de los escenarios. No se verificaron las 105 filas de R3.1 una por una.

### 26.4 Recomendación de revisión, no decisión de edición

Revisar el constructor/render de la figura R3.2 de folato para comprobar por qué no se muestran los IC que sí están tabulados. Conservar la nota sobre escenarios acumulativos. Considerar un resumen de R3.1/R3.4 como complemento, no sustituto, de las tablas detalladas. Armonizar la etiqueta de quintil con D-011. No alterar escenarios, fuentes, niveles ni resultados sin revisión metodológica específica.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 26.5 Siguiente paso único

Continuar M3.3 con la sección 4 de `results.html` (R4, aporte de cada grupo de alimentos), sin repetir R3.

## 27. M3.3 — Lectura crítica de results: R4 y nota técnica (2026-12-19)

**Alcance:** revisión de la figura/cuadro R4.1 y de los cuadros RT1–RT3 y notas técnicas de `results.html` en español. Se inspeccionó la figura R4.1 y se extrajeron sus 100 filas; se comprobaron sumas por nutriente y se revisaron las tablas de requerimientos, norma de presentación y sensibilidad del hierro. No se rehicieron estimaciones ni se abrió código fuente. No se accedió a microdatos.

### 27.1 Contenido observado

- R4.1 presenta la proporción de la ingesta aparente aportada por grupos de alimentos, por nutriente. El Cuadro R4.1 contiene 100 filas y proporciones con IC 95 %.
- Las proporciones publicadas suman, por nutriente, 100,0 % para hierro, zinc, vitamina A, vitamina B12 y vitamina D; 99,8 % para folato y 100,1 % para vitamina E. Las diferencias son compatibles con redondeo a una decimal.
- La nota técnica aclara que los 790 hogares con energía aparente fuera de 500–6.000 kcal por equivalente/día se excluyen de todas las estimaciones, aunque permanecen en el diseño muestral.
- RT1 documenta EAR y UL por nutriente con sus unidades y fuentes. RT2 documenta los criterios de presentación de estimaciones. RT3 presenta sensibilidad de hierro a 10 % y 18 % de biodisponibilidad (79,7 % y 48,1 % de ingesta aparente inadecuada, respectivamente).
- La nota de sensibilidad de vitamina A del azúcar explica que el informe, como el análisis original, interpreta los 10 mg/kg de NORDOM 602 como retinol hasta consultar el texto de la norma; la lectura como palmitato de retinilo cambia la estimación del escenario 1c de 35,6 % a 49,1 %.

### 27.2 Hallazgos de interpretación y presentación

1. **R4.1 recorta visualmente etiquetas de contribuciones pequeñas.** En la figura, los valores cercanos a 0 % quedan pegados al borde izquierdo de cada panel y algunos rótulos aparecen parcialmente cortados (por ejemplo, valores mostrados como «,0» o «,1»). El cuadro sí conserva los valores completos. El problema es de presentación, no de suma: los porcentajes por nutriente son compatibles con 100 % tras redondeo.

2. **Los IC de R4.1 no son legibles en la figura.** El título indica IC 95 % y la tabla los contiene, pero las barras no se distinguen con claridad en el gráfico, probablemente por su estrechez en la escala utilizada. La tabla aporta los intervalos; la figura no permite leerlos visualmente.

3. **RT2 utiliza una columna «Valor (%)» para magnitudes de unidades distintas.** La columna contiene 0,95 (nivel de confianza), 30 (número mínimo de hogares), 30 (tamaño efectivo mínimo), 0,05 y 0,30 (anchos absolutos en escala de proporción), 1,30 (ancho relativo) y 8 (grados de libertad). No son todos porcentajes ni comparten unidad. El encabezado es objetivamente inadecuado y puede inducir a interpretar 0,05 como 0,05 % en vez de 5 puntos porcentuales, o 30 como 30 % en vez de 30 hogares.

4. **La sensibilidad del hierro está identificada, pero su alcance debe mantenerse visible.** RT3 y la nota técnica muestran que cambiar la biodisponibilidad de 10 % a 18 % reduce la proporción estimada de 79,7 % a 48,1 %. La nota aclara que las demás exhibiciones usan 10 %. Esta es una sensibilidad sustantiva y no debe confundirse con una estimación alternativa de igual estatus en el cuerpo principal.

5. **La sensibilidad de vitamina A del azúcar sigue siendo una decisión pendiente de fuente.** La nota declara que la lectura como retinol se mantiene hasta consultar el texto de NORDOM 602 y cuantifica un cambio importante si se lee como palmitato de retinilo. La transparencia es adecuada; la interpretación no debe presentarse como resuelta o validada externamente.

### 27.3 Clasificación y límites

- **Confirmado en el HTML:** 100 filas en R4.1; valores e IC tabulados; sumas por nutriente dentro de 0,2 puntos porcentuales de 100; contenido de RT1–RT3 y notas de sensibilidad.
- **Problema de presentación confirmado:** encabezado «Valor (%)» de RT2 mezcla unidades incompatibles.
- **Problemas de legibilidad:** etiquetas pequeñas recortadas y IC de R4.1 no distinguibles en la figura.
- **Documentado, no verificado:** la interpretación de NORDOM 602 como retinol y la sensibilidad alternativa como palmitato; el informe declara que falta consultar el texto de la norma.
- **No demostrado:** error en las contribuciones por grupo, en los intervalos, en los requerimientos o en la sensibilidad.

### 27.4 Recomendación de revisión, no decisión de edición

Corregir conceptualmente el encabezado de RT2 para que el valor no lleve una unidad única; considerar una columna de unidad o valores con unidades explícitas por criterio. Ajustar R4.1 para evitar recortes y, si se desea mantener IC en el título, hacerlos legibles o aclarar que el detalle está en la tabla. Mantener explícitas las sensibilidades de hierro y vitamina A y el carácter pendiente de la fuente NORDOM. No cambiar requerimientos, fuentes o valores sin revisión metodológica.

**Límite de trabajo:** no se modificó el informe, su plantilla, el adaptador, el core ni los métodos. No se ejecutó R, tests ni Quarto y no se accedió a microdatos.

### 27.5 Siguiente paso único

Completar la revisión de las tablas del apéndice de `results.html` verificando estructura, rótulos y consistencia con las exhibiciones principales; no repetir la auditoría de los valores ya revisados.

## 28. M3.3 — Revisión estructural del apéndice de tablas de results (2026-12-19)

**Alcance:** inventario estructural de las 23 tablas del apéndice de `results.html` en español: encabezados, número de filas, correspondencia con las exhibiciones R0–R4/RT1–RT3 y coherencia de rótulos. Se hicieron comprobaciones aritméticas puntuales ya descritas en §§24–27; no se re-auditaron todos los valores de cada tabla.

### 28.1 Resultado del inventario

- Se identificaron 23 tablas: R0 (28 filas); R1.1 (9), R1.2 (2), R1.3 (9), R1.4 por región/zona/quintil (4/2/5); R2.1 (7), R2.2 por región/zona/quintil (28/14/35); R3.1 (105), R3.2 por nutriente (6/3/6/3/3), R3.3 (18), R3.4 por nutriente (30/15/30/15/15); R4.1 (100); RT1 (7), RT2 (7) y RT3 (2).
- Las tablas principales corresponden a las figuras y exhibiciones revisadas. Los encabezados de R1.3, R1.4, R2.2, R3.4 y RT2 conservan los problemas de rotulación ya registrados en §§24–27.
- En las tablas R3.2 y R3.4, la diferencia se presenta como contraste pareado. La resta de los porcentajes marginales ya redondeados puede diferir en 0,1 puntos de la diferencia publicada; la comprobación puntual no mostró discrepancias superiores a 0,1. No se interpreta como error.
- El apéndice ofrece detalle numérico y de IC que complementa las figuras. Las limitaciones visuales de las figuras no significan que los intervalos estén ausentes de las tablas.

### 28.2 Cierre y límites

- **Confirmado:** existen 23 tablas y su estructura corresponde a las secciones principales; los recuentos y rótulos se inventariaron.
- **Hallazgos ya registrados, no duplicados:** RT2 «Valor (%)» con unidades heterogéneas (§27); quintil «de gasto» contrario a D-011 (§22–26); IC no visibles en la figura R3.2 de folato (§26); recorte/legibilidad de R4.1 (§27).
- **No demostrado:** error generalizado en las tablas, incoherencia de los valores con las figuras o fallo de cálculo en las diferencias pareadas.
- **Límite:** no se verificaron una por una las 23 tablas contra código, microdatos o archivos fuente de resultados.

**Cierre de la revisión del HTML español:** se completó la lectura de las secciones principales, nota técnica y apéndice de tablas de `results.html` en español, con las comprobaciones y límites registrados en §§24–28. Esto no equivale a validación estadística integral, aceptación del informe ni revisión bilingüe completa. El HTML renderizado en inglés sigue sin estar disponible en la Library accesible.

### 28.3 Siguiente paso único

Consolidar los hallazgos de readiness y results en una matriz de cierre de M3.3, separando correcciones editoriales, cuestiones que requieren evidencia del adaptador/core y asuntos que exigen decisión metodológica del mantenedor. No modificar los informes todavía.

## 29. Matriz de cierre de M3.3 — hallazgos de readiness/results (2026-12-19)

Esta matriz consolida los hallazgos ya descritos en §§18–28. No crea hallazgos nuevos ni autoriza ediciones. La prioridad indica el orden recomendado para resolver la incertidumbre o preparar una revisión; no equivale a severidad científica ni a una decisión de aceptación.

| ID | Hallazgo consolidado | Estado de evidencia | Tipo | Siguiente paso antes de editar |
|---|---|---|---|---|
| M3.3-01 | D4: las bases de «Registros (%)» y «Gramos (%)» son distintas; las dos etapas finales representan condiciones diferentes; la nota de 2.271 registros no distingue la exclusión por agotamiento de la exclusión posterior de valores atípicos. | Constructor, denominadores y reglas de las etapas confirmados en código (§50); cifras del HTML documentadas, no reproducidas. | Trazabilidad y aclaración editorial. | Propuesta bilingüe aprobada editorialmente (§50.5); su incorporación a recursos/plantillas/informes y la verificación de salidas requieren autorización de implementación separada. |
| M3.3-02 | D5/D6: la última columna es acumulada; «unidades sin gramos» son códigos de unidad de registros sin gramos convertibles; la cola incluye alimentos con y sin contribución de gramos medible. | Semántica, fórmula acumulada y orden por defecto confirmados en el core (§51); los 731 elementos y los porcentajes del HTML están documentados, no reproducidos. | Trazabilidad de cola/constructor y aclaración editorial. | La recomendación es aclarar denominadores, acumulación, códigos de unidad y criterio de prioridad en una nota bilingüe; decidir su incorporación en M3.5. No reordenar ni eliminar filas por inferencia. |
| M3.3-03 | D7: `min_linked_share = 0` es el mínimo configurado de gramos vinculados, no un estándar de calidad; el 1,4 % de gramos no vinculados es una magnitud observada distinta. | Configuración y semántica confirmadas por inspección estática del adaptador y del core; cifra del HTML documentada, no reproducida (§52). | **Resuelto editorialmente** (§53); no es un error computacional demostrado. | Texto aprobado. La incorporación a CSV, recursos, plantillas o informes y su verificación requieren autorización de implementación separada. No proponer un umbral alternativo sin fuente. D10 permanece separado en M3.3-12. |
| M3.3-04 | D8: algunas marcas «Sí/No» acompañan límites de IC que, tras redondearse a una decimal, pueden mostrarse como 0,0. | Regla de redondeo y cálculo previo de la marca confirmados por inspección estática (§33); límites internos concretos ENGIH no determinables; error estadístico no demostrado. | **Resuelto editorialmente** (§43): conservar una decimal y explicar que la marca usa límites sin redondear. | Texto bilingüe aprobado. No inferir límites internos ni modificar estimador, IC o regla. Implementación y verificación de artefactos requieren autorización separada. |
| M3.3-05 | D9: distinguir el 8,7 % ponderado, el recuento no ponderado de 790 hogares y el origen de la columna n. | Distinción confirmada por la ruta del core y documentada en §34. | Aclaración editorial bilingüe aprobada en §46; incorporación a recursos/plantillas y verificación de salidas quedan pendientes de autorización de implementación. | No repetir la trazabilidad; implementar únicamente tras autorización específica. |
| M3.3-06 | La etiqueta «quintil de gasto» aparece en readiness y results (D8, D10, DA1, R1, R2, R3), en contradicción con D-011. | Contradicción documental confirmada; posición del mantenedor y etiqueta neutral registradas en §40.1. | Decisión terminológica aprobada; implementación no autorizada. | Usar «Quintil suministrado por la encuesta» / “Survey-provided quintile” cuando se autorice la implementación. No reinterpretar ni recalcular la variable; no afirmar que HCESfort la valida. |
| M3.3-07 | R1.3: las medianas de galletas dulces y repostería se muestran como 0 g, con IC [0, 1], pese a n positivos; EMA no se desarrolla en el rótulo corto. | Valores y ruta de estimación/presentación confirmados; causa de las medianas concretas de 0 g no determinable (§§35, 48). | **Resuelto editorialmente** (§48); causa concreta no determinable. | Expansión EMA/AFE aprobada para el primer uso visible. Implementación en recursos/plantillas e informes requiere autorización separada. Mantener estimaciones, IC y método sin cambios. |
| M3.3-08 | R1.4: eje 0–100 % para estimaciones 0,3–2,1 %. | Presentación poco informativa confirmada; recomendación específica aprobada editorialmente (§47). | **Resuelto editorialmente**; implementación pendiente y no autorizada. | Aplicar solo a R1.4 o figuras que demuestren el mismo problema: eje lineal desde 0 y límite superior basado en el mayor extremo superior del IC más margen razonable. No cambiar globalmente `fig_interval()`. |
| M3.3-09 | R3.2: el identificador común se repite para distintas instancias por nutriente; el mantenedor acepta conservarlo. | Correspondencia de exhibición, repetición por nutriente y claridad de identificación de cada figura/tabla confirmadas; no se identificó ambigüedad adicional en notas o referencias (§55). | **Resuelto analíticamente; decisión editorial aprobada para el título genérico de las tablas del apéndice.** No es un defecto de numeración. | Conservar R3.2 y los títulos específicos de cada figura. En una eventual implementación M3.5, usar «Efecto de cada escenario en la ingesta aparente inadecuada de los nutrientes seleccionados, % y puntos porcentuales (IC 95 %)» / “Effect of each scenario on inadequate apparent intake of selected nutrients, % and percentage points (95% CI)” para las tablas del apéndice; separar el título de tabla del título específico de figura. No reabrir M3.3-19. |
| M3.3-10 | R4.1: etiquetas cercanas a 0 % quedan recortadas y los IC son poco legibles en la figura, aunque están tabulados. | Mecanismo estructural del posible recorte confirmado en código; observación visual documentada, no reproducida. No se demuestra defecto de cálculo. | **Resuelto analíticamente con decisión editorial parcial aprobada:** conservar eje 0–100 %, no modificar globalmente `fig_interval()` y tratar la tabla como referencia completa de IC, con remisión clara desde la figura. | Cualquier ajuste futuro de etiquetas debe ser específico de R4.1 y selectivo para valores próximos a cero. La decisión de presentación/implementación concreta queda para M3.5; no cambiar la escala ni el constructor compartido por analogía. |
| M3.3-11 | RT2: «Valor (%)» contiene magnitudes con unidades incompatibles (confianza, recuentos, proporciones, razones y grados de libertad). | Error de rotulación y heterogeneidad de las siete magnitudes confirmados en recursos y ruta del constructor (§32.1, §57). | **Resuelto editorialmente:** encabezado genérico «Valor» / “Value”; aclarar la naturaleza/unidad por criterio y añadir una nota bilingüe de interpretación. | Conservar exactamente los siete valores y sus referencias. No añadir una columna ni alterar el contrato. La incorporación a recursos/plantillas/informes y su verificación requieren autorización de implementación separada. |
| M3.3-12 | D10 reúne opciones aplicadas, supuestos sin fuente publicada y asuntos pendientes, pero no dispone de una columna de estado; la columna «Evidencia» mezcla tipos de respaldo no equivalentes. | Estructura y contenido confirmados por inspección estática; validación externa de cada decisión no presumida (§52). | **Resuelto editorialmente** (§53); no se demuestra defecto computacional. | Título y nota bilingües aprobados. No añadir columna ni alterar el contrato. Implementación en recursos/plantillas y verificación requieren autorización separada. |
| M3.3-18 | Comunicación de resultados pequeños: no inferir mala calidad ni escasez de datos por la magnitud de una estimación. Una disponibilidad limitada de información o una población analítica efectiva reducida puede afectar precisión o estabilidad cuando exista evidencia para el resultado concreto. | Comentario del mantenedor y formulación bilingüe aprobada editorialmente (§49); no demuestra una causa para ningún resultado específico. | Cautela interpretativa/editorial. | Aplicar solo cuando la limitación esté documentada para el resultado; acompañar con recuentos e intervalos pertinentes y no atribuir causas sin evidencia. |
| M3.3-19 | R3.2: la figura de folato no muestra visualmente los IC 95 % que sí aparecen en la tabla. | La discrepancia en el HTML está documentada, no reproducida; la ruta estática prevista conserva `ci_low`/`ci_high`, pero los valores que llegaron a la capa y la causa visual son no determinables (§§36–37, 40.1). | Presentación de intervalos; causa no determinada; error de estimación no demostrado. | No ejecutar `results.qmd`, `_inputs.R` ni `_chain.R`, ni volver a procesar la encuesta. Mantener el hallazgo abierto solo si aparece una salida agregada ya existente y segura con las filas de folato y metadatos de la capa; no solicitar ni transferir microdatos. |

### 29.1 Elementos que deben conservarse

- La cautela de R0/R2: las cifras son de **ingesta aparente**, no ingesta habitual, y no deben presentarse como prevalencia de inadecuación usual.
- La nota de que los 790 hogares fuera del rango energético permanecen en el diseño muestral, aunque se excluyen de todas las estimaciones del informe de resultados.
- La explicación de escenarios acumulativos y de que solo gramos fortificables reciben fortificante.
- La nota de ausencia de ajuste por comparaciones múltiples en D8.
- La tabla de erratas ENGIH 12c.15 sigue siendo un entregable separado; esta revisión no la reemplaza.
- La diferencia de ocho hogares entre n = 7.996 en R1 y n = 7.988 en resultados nutricionales ya fue tratada en M3.2; no reabrir sin evidencia nueva.

### 29.2 Límites de la revisión

- Se revisaron los HTML renderizados en español existentes. Los HTML renderizados en inglés no se localizaron en la Library accesible; la revisión bilingüe sigue pendiente.
- Las comprobaciones numéricas fueron puntuales (recuentos, sumas, razones y concordancia de valores seleccionados entre figuras/tablas), no una auditoría de todos los estimadores ni una reproducción independiente con microdatos.
- No se inspeccionó el código del adaptador/core para resolver las cuestiones de trazabilidad; no se solicitaron ni utilizaron microdatos.
- No se modificaron informes, plantillas, código, métodos, APIs, contratos ni datos. Los únicos cambios de esta etapa son registros documentales de revisión y handoff.

### 29.3 Criterio de cierre parcial

El análisis crítico del contenido español queda registrado y listo para deliberación. M3.3 **no está DONE** hasta que se revise la versión renderizada en inglés o el mantenedor decida explícitamente limitar la aceptación de esta etapa al español, y hasta que se clasifiquen los hallazgos que requieran decisión o evidencia adicional. No se autoriza por esta matriz ninguna modificación de informe, adaptador, core o método.

## 30. M3.3 — Revisión de los HTML ingleses de ejemplo (2026-12-19)

**Artefactos revisados:** HTML aportados por el mantenedor, identificados como `readiness(1).html` y `results(1).html`. Se contrastaron con las plantillas y recursos vigentes en `inst/report/en/` y con sus equivalentes españoles en `inst/report/es/`, rama `desarrollo-v0.1`, HEAD `8c4fb63961b66e4c6baeaac3ed667ea11cebfa6e`.

### 30.1 Naturaleza de los HTML ingleses

- Ambos HTML declaran `lang="en"` y corresponden a los informes readiness y results.
- El contenido identifica explícitamente datos de `hces_example` como inventados para el ejemplo: factores de unidad y composición en readiness, y fuentes de niveles de fortificación en results.
- Por tanto, **son informes ingleses de ejemplo sintético, no versiones inglesas de los informes ENGIH 2018**. Sus cifras, denominadores y número de tablas no deben compararse con los HTML españoles ENGIH como si fueran dos renderizaciones del mismo análisis.
- El par inglés ENGIH renderizado sigue sin estar disponible en esta revisión. No se ha demostrado que no exista; su localización o generación queda pendiente de decisión/evidencia del mantenedor.

### 30.2 Correspondencia estructural y de recursos lingüísticos

- Los archivos `readiness.qmd` inglés y español conservan la misma secuencia de secciones y llamadas a exhibiciones.
- Los archivos `results.qmd` también conservan la misma secuencia de secciones y llamadas a exhibiciones.
- `terms.csv` contiene 259 códigos en cada idioma, sin códigos ausentes en uno u otro diccionario; `labels.csv` contiene 58 entradas en cada idioma.
- Los HTML renderizados declaran correctamente el idioma. El `.qmd` inglés no declara `lang: en` explícitamente en el encabezado, a diferencia del español, pero el HTML inspeccionado sí declara `lang="en"`; no se clasifica como defecto de salida.
- La correspondencia estructural y de claves no demuestra equivalencia completa de significado, calidad lingüística ni validez científica.

### 30.3 Hallazgos editoriales y de interpretación

| ID provisional | Hallazgo | Clasificación | Límite |
|---|---|---|---|
| M3.3-13 | El encabezado `Composition rows` corresponde a la columna `composition_id`, cuyos valores visibles son identificadores como `C08`; «Filas de composición» presenta la misma imprecisión. | Problema de rotulación confirmado en ambos idiomas. | La etiqueta no describe el contenido de la columna. No se ha cambiado. |
| M3.3-14 | `At compliance 1 (%)` / «Con cumplimiento 1 (%)» expresa una configuración codificada como 1, pero no es una etiqueta clara para el lector. | Problema de claridad confirmado en ambos idiomas. | La intención de la columna se explica en una nota, pero el encabezado no comunica directamente el 100 %. No se ha cambiado. |
| M3.3-15 | La nota energética produce `choice energy_action` en inglés y «elección `energy_action`» en español. | Redacción editorial mejorable en ambos idiomas. | El código se identifica, pero la frase no se integra naturalmente en el texto. No se ha cambiado. |
| M3.3-16 | La nota de R1.3/R3.2 explica que ciertos resultados no son proporciones y se juzgan con número de hogares y grados de libertad. | Documentado; claridad para lectores no especializados pendiente de deliberación. | No se concluye que el criterio estadístico sea incorrecto. |
| M3.3-17 | La advertencia de ingesta aparente, no habitual, y de que las cifras no son prevalencia de inadecuación aparece en el informe inglés junto a los resultados pertinentes. | Presencia confirmada; elemento que debe conservarse. | No constituye validación independiente del método que produce las cifras. |
| M3.3-18 | Comunicación de resultados pequeños: no inferir mala calidad ni escasez de datos por la magnitud de la estimación; describir limitaciones de disponibilidad o de población analítica efectiva solo con evidencia específica. | Formulación bilingüe aprobada editorialmente (§49); no constituye diagnóstico de resultados concretos. | Cautela interpretativa/editorial. | Aplicar solo cuando corresponda y documentar la limitación, con recuentos e intervalos pertinentes. |

La etiqueta `Expenditure quintile` del ejemplo sintético no se clasifica aquí como una nueva infracción de D-011: D-011 regula la presentación de la variable ENGIH de semántica no demostrada. No se debe generalizar esa restricción a una variable del ejemplo cuyo significado puede ser definido por sus propios datos sintéticos. La etiqueta ENGIH del adaptador sigue siendo el asunto separado ya registrado en M3.3-06.

### 30.4 Clasificación global y límites

- **Confirmado:** los HTML ingleses suministrados son ejemplos sintéticos; las plantillas inglesas y españolas tienen correspondencia estructural y cobertura de claves; se identificaron problemas editoriales compartidos.
- **Documentado, no verificado:** los HTML aportados corresponden exactamente a una ejecución de la revisión actual de la rama. No se ha verificado su commit de origen ni se ha repetido el render.
- **Pendiente:** localizar o aportar los HTML ingleses ENGIH, o decidir explícitamente si la aceptación de M3.3 se limita a la revisión española más la revisión estructural/lingüística de los ejemplos ingleses.
- **No determinable:** equivalencia numérica o metodológica bilingüe de los informes ENGIH, mientras no exista el par inglés de esos informes.
- No se modificaron plantillas, recursos de idioma, informes renderizados, código, métodos, API, contratos ni datos. No se ejecutó R ni Quarto y no se accedió a microdatos.

### 30.5 Siguiente paso único

Solicitar al mantenedor una decisión sobre la disponibilidad de los HTML ENGIH en inglés o sobre el límite de aceptación de M3.3. Después, continuar con la resolución de la matriz §29 y los hallazgos ingleses §§30.3, sin modificar plantillas hasta contar con decisiones específicas.



## 31. M3.3 — alcance bilingüe y simetría de arquitectura (2026-12-19)

El mantenedor confirma que no dispone de informes ingleses correspondientes al análisis ENGIH 2018: ese trabajo se realizó únicamente en español. Por tanto, no se espera ni se exige una comparación numérica ENGIH español–inglés para cerrar esta revisión histórica.

Esta limitación no reduce el requisito de simetría bilingüe del paquete. Para la versión publicable, la arquitectura de informes debe mantener equivalencia entre idiomas en:

- **Estructura:** mismas secciones, tablas, figuras, componentes y capacidades en las plantillas es y en.
- **Recursos:** cobertura equivalente y correspondencia coherente de términos, etiquetas, decisiones y demás textos gestionados por idioma.
- **Contenido metodológico y cautelas:** ambos idiomas deben comunicar los mismos conceptos, restricciones, advertencias y decisiones cuando se renderice un mismo análisis.
- **Resultados:** cuando se generen ambos idiomas para los mismos datos y configuración, deben corresponder al mismo análisis; no se exige igualdad entre ejemplos que utilicen datos diferentes.

Los HTML ingleses sintéticos disponibles permiten inspeccionar estructura y presentación del ejemplo, pero no prueban equivalencia de resultados ENGIH. La equivalencia integral de una misma ejecución en ambos idiomas queda como comprobación de publicación futura, cuando exista una ejecución bilingüe del mismo análisis.

**Clasificación:** inexistencia de informes ENGIH ingleses disponibles para esta revisión: Confirmado por el mantenedor. Correspondencia estructural y cobertura de recursos inspeccionadas: Confirmado en el alcance ya descrito en §30. Equivalencia semántica completa y renderizado bilingüe de una misma ejecución: Pendiente de verificación futura.

**Decisión de alcance para M3.3:** completar la revisión con los informes ENGIH españoles y la revisión estructural/editorial de los ejemplos sintéticos ingleses. No bloquear M3.3 por una pareja ENGIH inglesa inexistente. Mantener la simetría bilingüe como criterio de calidad de la versión publicable; no modificar plantillas ni recursos en esta etapa sin especificación y autorización concretas.


## 32. M3.3 — trazabilidad de RT2 y límite de acceso al adaptador (2026-12-19)

### 32.1 RT2 — origen del encabezado «Valor (%)»

Se inspeccionó la ruta de construcción en el repositorio `hcesfort`:

- `inst/report/exhibits.csv` registra RT2 como `standard_table`.
- `inst/report/_scenarios.R`, función `standard_table()` (líneas 192 en el HEAD inspeccionado), toma `presentation_standard` y construye la tabla con `criterion`, `value`, `source` y `location`. El campo `value` se pasa sin transformación y no se incorpora una columna de unidad.
- `inst/report/_inputs.R` obtiene `presentation_standard` de `hcesfort::ref_presentation_standard`.
- `data-raw/presentation_standard.csv` contiene valores de distinta naturaleza: nivel de confianza (0.95), tamaños mínimos (30), anchuras absolutas (0.05 y 0.30), anchura relativa (1.3) y grados de libertad (8). La documentación `man/ref_presentation_standard.Rd` distingue expresamente escala de proporción, razón y umbral de grados de libertad.

**Conclusión:** el problema de «Valor (%)» no es solo una preferencia tipográfica. La tabla RT2 presenta magnitudes heterogéneas bajo un encabezado porcentual y omite la unidad/naturaleza de cada valor. La ruta fuente confirma que la presentación actual hereda `value` y no añade esa distinción. El origen de los valores y sus escalas está documentado en el recurso de referencia; no se encontró evidencia para convertir todos los valores a porcentajes.

**Recomendación no aprobada:** presentar `Valor` sin `%` y añadir una columna `Unidad`/`Interpretación`, o describir cada criterio con una forma de valor inequívoca. La alternativa concreta debe revisarse en ambos idiomas y no debe alterar los valores ni la fuente. No se modificó el constructor ni el recurso de referencia.

**Clasificación:** problema de rotulación confirmado en el informe; causa de presentación confirmada en la ruta del constructor; significado/escala de los valores documentado en recurso y manual; solución final pendiente de decisión y revisión bilingüe.

### 32.2 M3.3-01 y M3.3-02 — límite del repositorio disponible

Los hallazgos D4 y D5/D6 requieren inspeccionar constructores y reglas del adaptador ENGIH. El documento `docs/design-adapter-engih.md` indica que la implementación del adaptador reside en el repositorio compañero `hcesfort.engih2018`; el árbol del repositorio `hcesfort` inspeccionado en este checkpoint no contiene sus fuentes R ejecutables. Por tanto, el código público del core no permite confirmar denominadores, etapas, cola ni reglas de inclusión específicas del adaptador.

No se intentará inferir esos detalles desde los cuadros HTML ni sustituir la inspección del adaptador por una lectura del documento de diseño. La resolución de M3.3-01 y M3.3-02 queda pendiente de acceso autorizado a los archivos fuente pertinentes del adaptador, sin solicitar ni transferir microdatos. Si el repositorio compañero no está accesible en esta sesión, se pedirá al mantenedor solo el fragmento de código necesario o una vía de acceso; no se solicitarán datos individuales.

**Clasificación:** ubicación de la implementación del adaptador en un repositorio compañero: Documentado; ausencia de sus fuentes ejecutables en el árbol de `hcesfort`: Confirmado; reglas exactas de D4/D5/D6: No determinable con el repositorio actual.

### 32.3 Siguiente paso único

Continuar la revisión de M3.3 con hallazgos resolubles desde las fuentes de `hcesfort`, sin abrir cambios de implementación. Mantener D4/D5/D6 pendientes hasta disponer de acceso autorizado al código del adaptador; llevar la recomendación de RT2 a la deliberación de cambios de M3.5, no aplicarla ahora.


### 32.3 R1.4 — escala de la figura

Se inspeccionó `inst/report/_coverage.R::no_vehicle_by_domain()` y la función compartida `inst/report/_figures.R::fig_interval()`. El builder de R1.4 calcula la proporción de hogares sin vehículo por dominio y llama a `fig_interval(..., percent = TRUE)`. Esta última función establece explícitamente los límites del eje en `c(0, 100)` cuando `percent = TRUE`.

**Conclusión:** la escala 0–100 % observada no es un artefacto aislado del HTML: está prescrita por la ruta compartida de presentación para figuras porcentuales. Eso explica el origen del eje, pero no demuestra que sea la escala más legible para una distribución cuyos valores observados son 0,3–2,1 %. La decisión entre conservar el marco completo 0–100 % (comparabilidad/interpretación directa) y usar una ventana más estrecha (detalle visual) es editorial y debe considerar el riesgo de exagerar diferencias pequeñas.

**Recomendación no aprobada:** valorar una ampliación visual acotada o una alternativa de presentación que mantenga explícito el rango completo de referencia y no oculte el cero. No cambiar automáticamente el helper compartido, porque afectaría otras figuras porcentuales; primero determinar si la excepción debe ser específica de R1.4 y revisar ambas lenguas.

**Clasificación:** origen técnico de la escala 0–100 %: Confirmado; adecuación de la escala al propósito del gráfico: juicio editorial pendiente; cambio del helper compartido: no autorizado ni recomendado sin análisis de impacto.


## 33. M3.3 — trazabilidad de D8: redondeo de los intervalos (2026-12-19)

Se completó la inspección de la ruta de presentación de D8 en el core, sobre el HEAD remoto `242c82429a60b4c44c9d414aeebcdbb2deaed2fb`:

- `inst/report/_readiness.R::unlinked_table()` transforma `estimate`, `ci_low`, `ci_high`, `rest_estimate`, `difference` y los límites de su intervalo mediante `pct()`; la marca `differs` se conserva por separado a partir de `e$differs`.
- `inst/report/_tables.R` define `pct <- function(x, digits = 1) round(100 * x, digits)`. Por tanto, los porcentajes y los extremos de los intervalos se muestran redondeados a una decimal.
- `R/estimate-unlinked-helpers.R::unlinked_cell()` deriva `differs` comparando los límites numéricos del intervalo con cero antes de la transformación de presentación. La documentación de `estimate_unlinked()` describe la marca como exclusión de cero.
- El HTML ENGIH español ya revisado en §21 muestra «sí» para quintiles 2 y 5 junto a extremos impresos como 0,0. El HTML no expone los valores internos sin redondear.

**Conclusión:** queda confirmado el mecanismo capaz de producir la apariencia observada: el intervalo se evalúa con valores numéricos y sus extremos se presentan redondeados a una decimal. Esto explica por qué un extremo pequeño, distinto de cero, puede mostrarse como 0,0 mientras la marca indica exclusión de cero. No demuestra que los límites internos concretos de quintiles 2 y 5 excluyan cero, porque esos valores no están disponibles en el HTML inspeccionado.

**Clasificación:** regla de redondeo a una decimal: Confirmado; cálculo de `differs` antes del redondeo de presentación: Confirmado; explicación del patrón visual mediante redondeo: Confirmada como mecanismo posible y coherente con la evidencia; valores internos concretos de los dos intervalos: No determinable con el HTML disponible; error estadístico: No demostrado.

**Implicación editorial:** mantener M3.3-04 como ambigüedad de presentación. Puede considerarse mostrar mayor precisión en los extremos o añadir una nota que explique la evaluación con valores no redondeados. No se recomienda cambiar el estimador, el intervalo ni la regla de decisión sin evidencia adicional y decisión metodológica expresa.

**Límites:** no se re-renderizaron informes; no se ejecutaron R ni tests; no se modificaron código, informes, plantillas, métodos, API, contratos, adaptadores ni datos; no se accedió a microdatos.

### 33.1 Siguiente paso único

Continuar M3.3 con el siguiente hallazgo resoluble desde las fuentes disponibles, sin reabrir D8 salvo que aparezcan valores de precisión completa o evidencia nueva. La resolución editorial de M3.3-04 se acordó posteriormente y está registrada en §43; no reabrir la trazabilidad de D8 sin evidencia nueva.


## 34. M3.3 — trazabilidad de D9: porcentaje ponderado y recuento de hogares (2026-12-19)

Se inspeccionó la ruta de construcción de D9 en el core, sin re-renderizar el informe ni acceder a microdatos:

- `inst/report/_readiness.R::energy_table()` calcula la mediana de energía y la proporción de hogares fuera del rango mediante dos llamadas separadas a `estimate_households()`. La columna `n` que se muestra en la tabla procede de la estimación de la mediana (`m$n`), mientras que el porcentaje y su IC proceden de la estimación de proporción (`o$estimate` y sus límites).
- `R/design.R::as_hces_design()` construye el diseño de encuesta con `weights = "weight"`, estratos y UPM. `R/estimate.R::estimate_households()` estima proporciones sobre ese diseño mediante `survey::svyciprop()` (o el método de proporciones configurado), y `estimate_cell()` calcula `n` como recuento no ponderado de hogares dentro de la celda con valor disponible.
- `inst/report/_readiness.R::energy_action_note()` obtiene el recuento mostrado de hogares fuera del rango mediante `sum(flagged$energy_outside %in% TRUE)`, también un recuento no ponderado.

**Conclusión acotada:** el 8,7 % de D9 es una estimación de proporción basada en el diseño ponderado; los 790 hogares son un recuento no ponderado. Por tanto, `790 / 8.778 ≈ 9,0 %` no tiene por qué coincidir con el 8,7 % ponderado. La diferencia aritmética observada no demuestra un error. El `n` de la tabla se toma de la estimación de la mediana y no se debe describir sin más como el denominador directo de la proporción ponderada.

**Clasificación:** uso de pesos en la estimación de proporción: Confirmado por la ruta del core; recuento de 790 como conteo no ponderado: Confirmado por el constructor de la nota; diferencia entre 9,0 % crudo y 8,7 % ponderado: explicable por la distinción de estimandos, no indicio suficiente de error; reproducción numérica independiente del 8,7 % y sus IC: Pendiente/no realizada; igualdad exacta de las poblaciones válidas de la mediana y de la proporción: no se afirma aquí.

**Implicación editorial:** D9 debería identificar explícitamente que el porcentaje/IC son estimaciones ponderadas y que 790 es un recuento de hogares. También conviene aclarar a qué estimación corresponde el `n` mostrado. Esto es una recomendación de comunicación, no una decisión de edición ni una validación independiente del estimador.

**Límites:** no se ejecutó R, tests ni Quarto; no se rehicieron estimaciones; no se modificaron código, informes, plantillas, métodos, API, contratos, adaptadores ni datos; no se accedió a microdatos.

### 34.1 Siguiente paso único

Continuar M3.3 con el siguiente hallazgo resoluble desde las fuentes disponibles, sin reabrir D9 salvo que aparezca evidencia nueva. Mantener la recomendación de aclaración de ponderación y recuentos para la deliberación editorial de M3.5.


## 35. M3.3 — trazabilidad de R1.3: cantidad por vehículo y EMA (2026-12-19)

Se inspeccionó la ruta de construcción en el core sobre la rama remota desarrollo-v0.1, HEAD inicial de esta revisión 3994a86bb27928686027a22166c0f70ba787310e. No se accedió a microdatos ni se re-renderizó el informe.

### 35.1 Construcción e interpretación de qty_vehicle_g_d

La variable que alimenta R1.3 se construye en varias etapas:

1. **Conversión a gramos y día:** inst/report/_chain.R prepara grams mediante make_grams(). R/units.R::convert_units() calcula qty_g = quantity * g_per_unit y qty_g_d = qty_g * household_share / period_days; si no existe household_share, usa 1. Los factores de masa, volumen (con densidad) y conteo (con peso por pieza) convierten la cantidad registrada a gramos. No se aplica aquí la porción comestible.
2. **Asignación al vehículo:** inst/report/_results.R construye use con vehicle_coverage(). En R/vehicle-use.R::use_rows(), cada registro se une con su vehículo y se multiplica por la fracción vehicle_fraction. La fracción se aplica a la cantidad adquirida, no a la porción comestible. Se suman los gramos por hogar y vehículo.
3. **Normalización por EMA:** la suma de gramos diarios del vehículo se divide por el AFE del hogar. qty_vehicle_g_d queda definida solo para hogares con use_status == "estimated" y filas de nivel "vehicle"; las filas combinadas no reciben esa cantidad. El contrato de vehicle_coverage() describe la variable como gramos de vehículo por equivalente de mujer adulta y día.
4. **Estimación de R1.3:** inst/report/_coverage.R::quantity_vehicle() llama a estimate_households(..., statistic = "median", domain = "acquired"). R/estimate.R usa survey::svyquantile() para la mediana 0,5 y el intervalo Woodruff. Por tanto, R1.3 es la mediana, sobre el diseño de encuesta, de la cantidad diaria por EMA entre los hogares clasificados como adquirentes de cada vehículo; no es la media ni una cantidad por persona.

La cantidad se define sobre base adquirida: la documentación de R/vehicle-use.R especifica que no se aplica porción comestible ni factor de rendimiento. Esto debe tenerse presente al interpretar «g» en R1.3.

### 35.2 Por qué «adquirido» no garantiza gramos observados

El código distingue adquisición de cantidad convertible:

- acquired se asigna como n_records > 0 para los estados conocidos. Es decir, la presencia de al menos un registro incluido del alimento/vehículo determina la adquisición.
- En el cálculo de gramos, use_rows() transforma cada cantidad diaria ausente en una contribución cero mediante ifelse(has, qty_g_d * fraction, 0), y luego suma las contribuciones por hogar y vehículo.
- En consecuencia, un hogar puede estar clasificado como adquirente aunque todos los registros de ese vehículo carezcan de gramos convertidos. En ese caso, su cantidad calculada puede ser cero; con registros parcialmente convertidos, los registros sin gramos también pueden reducir la suma. El contrato y el log reconocen expresamente el caso acquired_without_grams y advierten que la cantidad subestima el uso.

**Conclusión:** el cero de R1.3 no puede interpretarse automáticamente como consumo realmente nulo. El mecanismo permite que la condición acquired coexista con cantidad calculada cero cuando faltan gramos convertibles. También está confirmado que la presentación redondea a gramos enteros, por lo que una cantidad positiva suficientemente pequeña puede mostrarse como 0 g. Un cero exacto en la cantidad calculada también es posible. Sin microdatos no se puede determinar cuál de estas situaciones explica las medianas concretas de galletas dulces y repostería ni su contribución relativa.

### 35.3 Separación entre precisión y presentación

- inst/report/_results.R::precision() llama a flag_presentation(e, presentation_standard). Esta operación clasifica la estimación según el estándar de presentación; no es el redondeo de la mediana.
- quantity_vehicle() pasa explícitamente scale = round a coverage_exhibit().
- coverage_exhibit() llama a shown_pair(), que genera tabla y datos de figura mediante display().
- inst/report/_tables.R::display() aplica scale por separado a estimate, ci_low y ci_high. En R1.3, scale = round redondea a gramos enteros tanto la mediana como los límites del intervalo.

**Conclusión:** quedan confirmados dos mecanismos distintos: la evaluación de precisión/estado de presentación, y el redondeo posterior de los valores que se imprimen o grafican. El redondeo a gramos enteros puede producir una mediana presentada como 0 g; no demuestra que los valores internos concretos fueran positivos ni que todos los ceros observados tengan ese origen.

### 35.4 EMA/AFE: expansión y consistencia bilingüe

Los recursos vigentes presentan una correspondencia conceptual coherente, pero no desarrollan el acrónimo en el rótulo corto:

- Español, inst/report/es/terms.csv: median_g = «Mediana de g por EMA y día»; título R1.3 = «mediana en g por equivalente de mujer adulta por día».
- Inglés, inst/report/en/terms.csv: median_g = «Median g per AFE per day»; título R1.3 = «median g per adult female equivalent per day».
- Otras frases de ambos recursos escriben el término completo («equivalente de mujer adulta» / «adult female equivalent»), pero no introducen explícitamente la sigla entre paréntesis como EMA/AFE en el rótulo de R1.3.

**Conclusión:** el concepto y la unidad son estructuralmente paralelos en ambos idiomas; la abreviatura aparece en el rótulo de la tabla/figura sin una expansión parentética explícita identificada en los recursos inspeccionados. El título de R1.3 sí escribe el término completo, por lo que el contexto permite inferir la sigla, pero no sustituye una definición explícita en el primer uso.

**Recomendación aprobada editorialmente por el mantenedor:** la primera mención visible en cada informe debe escribir «equivalente de mujer adulta (EMA)» / «adult female equivalent (AFE)»; los usos posteriores pueden mantener la abreviatura. La aprobación no autoriza por sí sola cambios en recursos ni plantillas.

### 35.5 Clasificación y límites

- **Confirmado:** fórmula y unidad conceptual de qty_vehicle_g_d; mediana de hogares adquirentes mediante svyquantile(); separación entre clasificación de precisión y redondeo de presentación; redondeo a gramos enteros de estimación e intervalos; posibilidad de que hogares adquirentes con registros sin gramos contribuyan cantidad cero; correspondencia bilingüe de los términos completos y abreviados.
- **No determinable:** origen de las medianas concretas de 0 g en los vehículos del informe ENGIH; proporción de hogares adquirentes con todos o algunos registros sin gramos; si los valores internos concretos son cero o positivos pequeños.
- **Recomendación editorial aprobada:** expansión explícita de EMA/AFE en el primer uso visible. La incorporación a recursos, plantillas o informes queda pendiente de autorización de implementación.
- **Límites:** no se solicitaron ni consultaron microdatos; no se ejecutaron R, tests ni Quarto; no se re-renderizaron informes; no se modificaron código, informes, plantillas, métodos, API, contratos, adaptadores ni datos.

### 35.6 Resolución y límites

La trazabilidad estática de R1.3 está completada en este apartado. La referencia anterior a §36.1 era incorrecta: ese apartado corresponde a R3.2 (folato), no a R1.3, y no constituye una comprobación pendiente para este hallazgo. No se ejecutará el pipeline ENGIH ni se solicitarán microdatos para intentar identificar el origen de las medianas concretas.

La resolución editorial aprobada y sus límites se registran en §48. M3.3-07 queda **cerrado editorialmente**; la causa concreta de los valores 0 g permanece **No determinable**. La incorporación de la expansión EMA/AFE a recursos, plantillas o informes renderizados queda fuera de esta aprobación y requiere autorización específica.


## 36. M3.3 — trazabilidad de R3.2: constructor de diferencias y figura de folato (2026-12-19)

Se inspeccionó la ruta de construcción en el HEAD remoto de `desarrollo-v0.1`, sin ejecutar R ni re-renderizar:

1. `inst/report/_scenarios.R::compute_effects()` llama a `estimate_difference()` para cada comparador y conserva sus columnas `estimate`, `ci_low` y `ci_high`. Añade las estimaciones marginales `from` y `to` para el panel de niveles.
2. `effect_exhibit()` filtra por nutriente y construye una salida para tabla y otra para figura a partir de los mismos resultados.
3. `effect_display()` llama a `display()` con `extra = c("from", "to")`. Para la figura conserva los nombres `ci_low` y `ci_high`; para la tabla los renombra como `difference_ci_low` y `difference_ci_high`. La distinción depende del argumento lógico `figure`, que se transmite desde `shown(TRUE/FALSE)`.
4. `inst/report/_figures.R::fig_effect()` filtra las filas sin `from`, `to` o `difference`, y añade una capa de intervalo usando `ci_low` y `ci_high` en el panel de diferencias.
5. `inst/report/exhibits.csv` registra R3.2 con builder `effect_figure`, cuerpo `figure` y repetición por nutriente.

**Conclusiones confirmadas:** la ruta prevista conserva los límites del intervalo para la figura; el constructor no contiene una rama específica para folato; tabla y figura parten de los mismos resultados estimados, aunque reciben presentaciones con nombres de columnas distintos. El código estático inspeccionado no explica por sí solo la diferencia visual observada en folato.

**Pendiente:** comprobar los datos que llegan realmente a la capa de intervalos de la figura R3.2 de folato, incluidos `ci_low` y `ci_high`, y el estado de la capa tras la construcción. No se puede inferir desde la tabla renderizada que esos valores hayan llegado intactos a la figura. La comprobación debe ser dirigida y no requiere compartir microdatos: basta con salida agregada de las filas de folato y metadatos de la capa.

**No determinable:** causa concreta de la ausencia visual; no se ha establecido si se debe a valores, filtrado, mapeo/geom, escala o renderizado. No se ha demostrado un error en el estimador ni en los intervalos.

**Límites:** no se ejecutó R ni tests; no se re-renderizaron informes; no se accedió a microdatos; no se modificaron código, informes, plantillas, métodos, API, contratos, adaptadores ni datos.

### 36.1 Siguiente paso único

No ejecutar una comprobación dinámica mediante `results.qmd`, `_inputs.R` o `_chain.R`: la primera carga `setup`, `_inputs.R` llama a `engih2018_survey(engih2018_data_dir(), options)` y `_chain.R` ejecuta cálculos de preparación. Esto entraría en el flujo que lee microdatos y procesa la encuesta. La inspección dinámica queda descartada en esta revisión; mantener la causa visual como No determinable. No solicitar ni transferir microdatos. Solo reconsiderar R3.2 si aparece una salida agregada ya disponible que permita inspeccionar las filas de folato y los metadatos de la capa sin volver a ejecutar el flujo de la encuesta.


## 37. M3.3 — límite seguro de la investigación R3.2 folato (2026-12-19)

Se completó una inspección estática adicional de las carpetas locales de informes generadas mediante `use_report_template()`, sin ejecutar sus fuentes ni acceder a microdatos:

- `/c/trabajo/informe-engih2018/results.qmd` carga en el bloque `setup` `_inputs.R`, `_chain.R` y los componentes de construcción; después llama a `show_exhibit()` y `show_effects()`. El render también escribe `results-sessionInfo.txt`.
- `_inputs.R` carga `hcesfort` y `hcesfort.engih2018`, y llama a `engih2018_survey(engih2018_data_dir(), options)`. El propio archivo documenta que los microdatos se leen desde `engih2018_data_dir()` (variable `ENGIH2018_DATA`).
- `_chain.R`, después de definir funciones, ejecuta validaciones y operaciones en el nivel principal: `check_choices()`, `standard_thresholds()`, `keep_vehicles()`, `readiness_inventory()` y la construcción de objetos de estado (`ready`, `absent`, `domains`, entre otros). No es seguro cargarlo con `source()` como diagnóstico aislado.
- Los archivos `_scenarios.R` y `_figures.R` de las carpetas española e inglesa comparadas son idénticos según `diff -u` (sin salida). Esto solo confirma igualdad de esos dos archivos, no equivalencia de datos o resultados.
- La lista de nutrientes difiere entre los dos `_inputs.R`, pero el informe inglés disponible es un ejemplo sintético, no una versión inglesa del análisis ENGIH. Por D-014, esa diferencia no demuestra una falta de paridad de resultados ni un defecto.
- Una prueba sintética independiente con ggplot2 4.0.3 confirmó que `geom_linerange()` con `xmin`/`xmax` y la estética `y` heredada produce un intervalo horizontal (`flipped_aes = TRUE`). Por tanto, la incompatibilidad básica de esa geometría no explica el hallazgo.

**Conclusión:** la inspección estática confirma que la ruta de presentación conserva `ci_low`/`ci_high` para la figura y que la geometría admite intervalos horizontales. No explica por qué las barras no se ven en el panel de folato. Ejecutar `results.qmd` o hacer `source()` de `_inputs.R`/`_chain.R` no es una comprobación aislada segura: entraría en el flujo de lectura y procesamiento de la encuesta. Se detiene la investigación dinámica para no acceder ni procesar microdatos.

**Clasificación actualizada:**
- **Confirmado:** ruta estática de los límites del IC hasta la capa prevista; compatibilidad de `geom_linerange()` con intervalos horizontales; ausencia de una rama específica para folato en el constructor inspeccionado; carga de datos de encuesta desde `_inputs.R`; ejecución de operaciones en nivel principal por `_chain.R`.
- **Documentado, no verificado:** el informe HTML muestra puntos de folato sin barras mientras la tabla presenta IC.
- **No determinable:** valores exactos que llegaron a la capa en el render observado y causa concreta de la ausencia visual (datos, filtrado, escala o renderizado).
- **No demostrado:** error de estimación o del cálculo de los intervalos.

**Límites:** solo se leyeron fragmentos de texto con `sed` y se compararon archivos con `diff`; no se ejecutó R, Quarto, tests ni `source()`; no se accedió ni transfirió microdatos; no se modificaron código, informes, plantillas, métodos, API, contratos, adaptadores ni datos.

### 37.1 Siguiente paso único

Mantener M3.3-09 como pendiente/no determinable y continuar con el siguiente hallazgo de M3.3 que pueda resolverse mediante evidencia documental o fuentes del core sin ejecutar el flujo ENGIH ni acceder a microdatos. Reabrir R3.2 solo si aparece una salida agregada ya disponible que permita inspeccionar las filas de folato y la capa sin reprocesar la encuesta.


## 38. M3.3 — verificación documental de M3.3-13: encabezado composition_id (2026-12-19)

Se verificó el recurso lingüístico vigente en el HEAD remoto de `desarrollo-v0.1` (`8118a7b75e10f8af6f5f55b91553c2c219abcc37`):

- `inst/report/es/terms.csv` conserva `header,composition_id,Filas de composición`.
- `inst/report/en/terms.csv` conserva `header,composition_id,Composition rows`.
- El hallazgo de §30.3 identifica que la columna correspondiente muestra identificadores de composición (por ejemplo, `C08`), no filas de composición.

**Conclusión:** queda confirmada la persistencia del encabezado impreciso en ambos recursos lingüísticos. La discrepancia es semántica/editorial: el rótulo describe incorrectamente el tipo de contenido de la columna. Esta comprobación no demuestra un defecto en los identificadores, en la composición ni en los cálculos.

**Clasificación:** rótulos actuales en ambos idiomas: Confirmado; imprecisión del encabezado frente al contenido descrito en §30.3: Confirmado; defecto de datos o cálculo: No demostrado; formulación sustituta y decisión de edición: Pendiente.

**Límites:** solo se consultaron los dos archivos `terms.csv` del core y el hallazgo previo de §30.3. No se modificaron recursos, código, informes, plantillas, métodos, API, contratos, adaptadores ni datos. No se ejecutó R, Quarto ni tests; no se accedió a microdatos.

### 38.1 Siguiente paso único

Continuar M3.3 con el siguiente hallazgo complementario de la revisión bilingüe que pueda verificarse mediante recursos o fuentes del core, sin repetir archivos ya inspeccionados ni activar el flujo ENGIH. Mantener M3.3-13 como hallazgo confirmado y su corrección como pendiente de deliberación editorial.


## 39. M3.3 — trazabilidad de M3.3-14: columna «At compliance 1 (%)» (2026-12-19)

Se investigó el encabezado en los recursos lingüísticos y su ruta de construcción en el core y en el informe de resultados, desde el HEAD remoto `1a7a20ed0bad37eff6afe1a546d606a6e4cc1b3d` de `desarrollo-v0.1`.

### 39.1 Qué representa el valor 1

- `inst/report/en/terms.csv` define `header,above_ul_full,At compliance 1 (%)`; `inst/report/es/terms.csv` define `header,above_ul_full,Con cumplimiento 1 (%)`.
- Las notas `ul_compliance_1` de ambos idiomas explican que se conservan los mismos niveles del escenario, pero se fija todo cumplimiento en 1; la columna representa la cota superior de la proporción por encima del nivel máximo (UL) bajo cualquiera de los dos modelos.
- `R/scenario.R::apply_scenario()` documenta `compliance` como la fracción del vehículo fortificable que está fortificada. Por tanto, 1 es una proporción completa (100 %), no un cumplimiento observado del 1 % ni una proporción de hogares.
- `R/above-ul.R::above_ul()` documenta por qué el escenario con todos los cumplimientos en 1 sirve como cota superior de la proporción por encima del UL bajo los modelos `average_content` y `all_or_nothing`. También advierte que los dos modelos no están ordenados entre sí cuando el cumplimiento es inferior a 1.

### 39.2 Cómo se construye y utiliza la columna

La ruta de presentación queda trazada estáticamente:

1. `inst/report/_results.R` construye `s` con `apply_scenario(..., compliance_model = compliance_model)`. La elección del informe consultado en `inst/report/_inputs.R` es `average_content`.
2. `inst/report/_upper.R::above_ul_estimates()` llama a `above_ul()`, conserva los nutrientes y escenarios pertinentes y utiliza `above_ul_total` cuando está disponible; si no, utiliza `above_ul_added`.
3. `inst/report/_upper.R::with_ul_bound()` solo añade la columna si existe algún escenario con `compliance < 1`. Copia la tabla de escenarios, fija `full$compliance <- 1`, vuelve a aplicar los escenarios y calcula de nuevo la proporción por encima del UL. Empareja la estimación de referencia y la de cumplimiento completo por nutriente y escenario.
4. La columna resultante se llama `above_ul_full`, se expresa como porcentaje y se añade a la tabla; la figura la muestra como punto hueco. Los valores ocultos por el estándar de presentación permanecen ausentes.
5. `inst/report/_results.R::est()` utiliza `estimate_households()` sobre el diseño de encuesta y el método de intervalo Korn–Graubard. Por tanto, no es un recuento crudo ni una variable observada directamente: es una estimación de la proporción de hogares por encima del UL bajo un escenario contrafactual de cumplimiento completo.

La columna no representa la proporción de hogares que cumplen una norma, ni afirma que la encuesta haya observado cumplimiento del 100 %. Representa qué proporción estimada quedaría por encima del UL si, manteniendo los niveles y demás configuración de cada escenario, todo el vehículo fortificable tuviera cumplimiento completo.

### 39.3 Diagnóstico: encabezado, método y cálculo

- **Imprecisión del encabezado — Confirmado.** «At compliance 1» / «Con cumplimiento 1» deja el 1 como código numérico sin expresar que equivale al 100 %. Además, el lector puede no distinguir que el porcentaje entre paréntesis corresponde a la proporción estimada por encima del UL, no al cumplimiento.
- **Ambigüedad metodológica — acotada; no se identifica una contradicción en la definición documentada.** La nota explicativa y la documentación de `apply_scenario()`/`above_ul()` especifican la interpretación y la razón de la cota superior. El encabezado aislado no comunica esa interpretación con claridad. La afirmación de cota superior está documentada y es coherente con la ruta de construcción; esta revisión estática no constituye validación científica independiente de los resultados ENGIH.
- **Problema de cálculo — no demostrado.** La ruta inspeccionada recalcula el escenario con todos los cumplimientos fijados en 1 y empareja por nutriente y escenario. No se encontró en esta ruta una discrepancia que indique que la columna se calcule con otra configuración. No se reprodujeron los valores numéricos concretos del informe ni se inspeccionaron microdatos.

### 39.4 Alternativas editoriales para deliberación

No se selecciona ni aplica una etiqueta en esta revisión. Alternativas razonables:

- **“At 100% compliance (%)” / «Con cumplimiento del 100 % (%)».** Cambio mínimo; hace explícito que 1 equivale a 100 %. Mantiene la referencia al concepto de cumplimiento.
- **“At full fortification compliance (%)” / «Con cumplimiento completo de la fortificación (%)».** Más explícita para lectores que puedan interpretar «compliance» como cumplimiento normativo general; es más larga.
- **“Above UL at 100% compliance (%)” / «Por encima del UL con cumplimiento del 100 % (%)».** La más informativa fuera del contexto inmediato de la tabla, aunque puede resultar redundante si el resto de los encabezados ya identifica la medida.

Mi recomendación técnica es la primera si se prioriza concisión y la segunda si se prioriza la interpretación inequívoca. La elección es editorial y corresponde al mantenedor. La nota actual debe conservarse, porque explica el carácter de cota superior y la relación con ambos modelos.

### 39.5 Clasificación y límites

- **Confirmado:** significado de `compliance = 1` como 100 % del vehículo fortificable; carácter contrafactual de la columna; cálculo separado con todos los cumplimientos fijados en 1; emparejamiento por nutriente y escenario; expresión porcentual y presentación como punto hueco; uso de estimación sobre diseño de encuesta.
- **Documentado, no verificado:** el HTML renderizado conserva exactamente la tabla y los valores de la ejecución que originó el artefacto; no se volvió a abrir ni renderizar el HTML en esta comprobación.
- **Pendiente:** decisión editorial sobre el encabezado bilingüe. No se modificaron `terms.csv` ni los informes.
- **No determinable en esta revisión:** reproducción numérica de las estimaciones concretas ENGIH y validación independiente de la afirmación metodológica con datos externos. No eran necesarias para resolver la ambigüedad del encabezado.
- **No demostrado:** error de cálculo o de estimación.

**Límites:** se inspeccionaron únicamente recursos lingüísticos y fuentes del core/informe. No se ejecutó R, Quarto, tests ni el pipeline ENGIH; no se accedió a microdatos; no se modificaron código, recursos lingüísticos, informes, plantillas, adaptadores, métodos, API, contratos ni datos.

### 39.6 Siguiente paso único

M3.3-14 queda delimitado y cerrado como hallazgo editorial confirmado, con decisión de etiqueta pendiente del mantenedor. Continuar, cuando se reanude la revisión, con M3.3-15, ya registrado en §30.3; no aplicar cambios de etiqueta hasta la deliberación editorial correspondiente.


## 40. M3.3 — contraste del checklist del mantenedor y consolidación de respuestas (2026-12-19)

Este apartado registra el contraste del checklist cumplimentado por el mantenedor con la matriz de §29 y los hallazgos bilingües de §30.3. Registra respuestas y comentarios; no autoriza por sí solo cambios en código, recursos, plantillas ni informes. «Aceptado en principio» no equivale a implementación ni a cierre técnico.

### 40.1 Respuestas y comentarios conservados

| ID | Estado de deliberación | Respuesta/comentario del mantenedor y tratamiento documental |
|---|---|---|
| M3.3-01 | Aceptado en principio; trazabilidad de código completada en §50 | Aclarar qué significa «composición» y usar una denominación comprensible y verificable. §50 define las bases, las etapas y la regla que produce el recuento de 2.271. La propuesta editorial bilingüe queda pendiente de aprobación final; no se autoriza su implementación. |
| M3.3-02 | Aceptado en principio | Mejorar la interpretación de D5/D6 antes de decidir si se requiere interactividad. No convertir la interactividad en requisito aprobado. La fórmula, el orden y la semántica de la cola siguen pendientes de la fuente del adaptador (§32.2). |
| M3.3-03 | Aceptado en principio | Explicar la ausencia de un umbral mínimo de vinculación. Un resultado de 0 % no debe presentarse como garantía de calidad de los datos ni como validación externa. No introducir un umbral nuevo. |
| M3.3-04 | Aprobado editorialmente; formulación bilingüe acordada en §43 | Mantener los límites del IC a una decimal y añadir una nota que explique que la marca «Sí/No» se determina con límites no redondeados. No inferir los valores internos concretos de los intervalos ENGIH ni cambiar el estimador, el intervalo o la regla de decisión. |
| M3.3-05 | Comentario; requiere corregir la correspondencia del señalamiento | El mantenedor aclara que D9 es una figura de ingesta aparente de energía, D10 es el cuadro de decisiones y que el identificador `energy_action` aparece impreso en D9. Esta observación no resuelve ni sustituye la discrepancia aritmética/ponderada 790/8.778 frente a 8,7 % registrada en §29: la ponderación y la base del recuento siguen sin determinarse desde el HTML. Mantener separados ambos asuntos. |
| M3.3-06 | Comentario sustantivo; posición del mantenedor expresada | El quintil es suministrado por la encuesta; HCESfort no tiene como objetivo calcularlo. Mantener D-011 y la denominación «Quintil suministrado por la encuesta» / “Survey-provided quintile”. El paquete puede recibir y utilizar la variable, pero no atribuirle una construcción o semántica no demostrada ni afirmar que la valida. |
| M3.3-07 | Aprobado editorialmente; resolución registrada en §48 | Desarrollar EMA/AFE en el primer uso visible. Mantener los valores e IC sin cambios y no atribuir una causa a las medianas concretas de 0 g, que siguen siendo No determinable. La implementación en recursos/plantillas requiere autorización separada. |
| M3.3-18 | Aprobado editorialmente; formulación bilingüe acordada en §49 | No inferir mala calidad ni escasez de datos por la magnitud de una estimación. Cuando exista evidencia específica de disponibilidad limitada o de población analítica efectiva reducida, describir que puede afectar la precisión o estabilidad del resultado; acompañar la cautela con recuentos e intervalos pertinentes. No atribuir una causa sin evidencia. La implementación en recursos, plantillas o informes requiere autorización separada. |
| M3.3-09 | Comentario reconciliado; decisión editorial del mantenedor registrada | El mantenedor confirma que la observación del checklist se refiere a la repetición del identificador R3.2 para distintas instancias por nutriente y acepta conservar el identificador común, sin renumerar por ahora. La inspección estática de `exhibits.csv` y `_scenarios.R` confirma una única exhibición R3.2 que se invoca una vez por nutriente; el título bilingüe incluye `{instance}`. Revisar la claridad de cada instancia en títulos, notas y referencias, sin asumir que la repetición sea un defecto de numeración. Este asunto permanece separado del hallazgo de §29/§37 sobre IC 95 % de folato no visibles: no se elimina ni se cierra, y su causa visual sigue sin determinarse. |
| M3.3-10 | Decisión editorial parcial aprobada; diagnóstico analítico registrado en §56 | Mantener el eje 0–100 %, no modificar globalmente `fig_interval()` y usar la tabla como referencia completa de los IC, con remisión clara desde la figura. Cualquier tratamiento de etiquetas próximas a cero debe ser específico de R4.1 y selectivo; la solución concreta queda para M3.5. No se autoriza implementación ahora. |
| M3.3-11 | Aceptado en principio | Conservar la mejora editorial de RT2: el encabezado y las unidades deben permitir distinguir la naturaleza de cada valor. La evidencia y las alternativas no aprobadas permanecen en §32.1. |
| M3.3-12 | Aceptado en principio | Conservar la distinción explícita entre decisiones aplicadas, supuestos provisionales y documentación pendiente en D10. |
| M3.3-13 | Aprobado editorialmente; formulación bilingüe acordada en §44 | Para `composition_id`, usar «Identificador de composición» / “Composition identifier”. El contenido son identificadores como C08, no filas de composición. No repetir la inspección de recursos. |
| M3.3-14 | Aprobado editorialmente; formulación bilingüe acordada en §44 | Para `above_ul_full`, usar «Por encima del UL con cumplimiento del 100 % (%)» / “Above UL at 100% compliance (%)”. La etiqueta identifica el resultado y el escenario contrafactual de cumplimiento completo. No repetir la trazabilidad. |
| M3.3-15 | Aprobado editorialmente; incorporación a recursos lingüísticos pendiente y separada | El mantenedor aprueba la formulación bilingüe general registrada en §42. La nota debe expresar la acción efectivamente seleccionada (`exclude` o `keep`) sin exponer el identificador interno `energy_action`, y remitir a la decisión documentada en D10. La alternativa debe corresponder a la configuración efectiva de cada ejecución. No trasladar cifras ni límites específicos de ENGIH al core. Esta aprobación no autoriza editar `terms.csv`, plantillas ni informes renderizados. |
| M3.3-16 | Aprobado por el mantenedor; formulación bilingüe acordada; incorporación documental autorizada | Se sustituye la afirmación absoluta de `sentence,s1` («se muestra siempre» / “is always shown”) y se precisa `sentence,s3`. El mantenedor acepta las formulaciones generales de S1 y S3 registradas en §41, que distinguen el alcance de la norma NCHS para proporciones de las reglas generales y opciones configurables de las plantillas HCESfort. La aprobación es editorial/documental; no autoriza cambios en recursos lingüísticos, plantillas, código ni informes renderizados. |
| M3.3-17 | Aceptado en principio | Conservar la advertencia de que las cifras representan ingesta aparente, no ingesta habitual, y no equivalen a prevalencia de inadecuación. La presencia ya documentada en §29.1 y §30.3 no requiere nueva verificación. |

### 40.2 Criterio editorial transversal

El mantenedor prioriza que figuras, tablas y gráficos sean interpretables sin depender excesivamente del texto circundante; que títulos, encabezados, identificadores y referencias correspondan con los resultados que presentan; y que la terminología sea comprensible y consistente. Las notas deben aclarar lo necesario sin convertir el informe en un manual técnico. La presentación debe facilitar la lectura y evitar sobrecargar o desorientar al usuario. Este criterio orienta la revisión editorial; no constituye por sí solo una especificación de cambios ni autoriza modificaciones.

### 40.3 Estado y límites

- **Aceptados en principio:** M3.3-01, 02, 03, 06, 10, 11, 12 y 17. Para M3.3-01, la trazabilidad de D4 está completada en §50; la formulación editorial propuesta aún requiere decisión final y no autoriza implementación.
- **Aprobados editorialmente:** M3.3-04 (§43), M3.3-13 y M3.3-14 (§44), M3.3-15 (§42) y M3.3-16 (§41). La incorporación de estas formulaciones a recursos lingüísticos, plantillas o informes renderizados queda fuera de esta fase y requiere autorización de implementación.
- **Aprobado editorialmente:** M3.3-18 (§49). La formulación general no diagnostica resultados concretos; su aplicación debe apoyarse en evidencia específica. La implementación en recursos, plantillas o informes requiere autorización separada.
- **Aprobado editorialmente:** M3.3-05 (§46), además de M3.3-04, 13, 14, 15 y 16. La implementación en recursos/plantillas y la verificación de salidas requieren autorización separada.
- **Aprobado editorialmente:** M3.3-07 (§48). La causa concreta de las medianas de 0 g sigue siendo No determinable; la implementación en recursos/plantillas no está autorizada.
- **Correspondencia reconciliada:** M3.3-09: la repetición de R3.2 por nutriente es coherente con la ruta de exhibición inspeccionada y se conserva por decisión del mantenedor; queda pendiente la revisión de claridad de cada instancia. El hallazgo anterior sobre IC de folato permanece separado y no resuelto. M3.3-16: se identificó la contradicción entre `sentence,s1` y `sentence,s3`; las formulaciones S1/S3 quedaron aprobadas y registradas en §41.
- Las clasificaciones anteriores de evidencia de §§32–39 se conservan. No se repiten verificaciones respaldadas ni se convierte la aceptación editorial en validación científica.
- No se modificaron código, cálculos, métodos, API, contratos, adaptadores, plantillas, recursos lingüísticos ni informes; no se ejecutaron R, Quarto, tests ni pipelines; no se accedió a microdatos.

### 40.4 Siguiente paso único — sustituido por los checkpoints §§41–42

La revisión de R3.2 y el cotejo normativo de S1/S3 se completaron y quedaron registrados en §§41 y 42. M3.3-15 también recibió aprobación editorial en §42. No ejecutar de nuevo esas tareas. Mantener abierto M3.3-07 y no reabrir la investigación de folato sin nueva evidencia agregada segura. La siguiente acción de continuidad se define en el checkpoint más reciente de `docs/handoff.md`.


## 41. M3.3-16 — aprobación editorial de las formulaciones S1 y S3 (2026-12-19)

El mantenedor aceptó las formulaciones bilingües revisadas para describir las reglas generales de presentación de las plantillas HCESfort. La revisión contrastó su alcance con NCHS (2017), *National Center for Health Statistics Data Presentation Standards for Proportions*, Series 2, No. 175. La norma se refiere a proporciones; no establece umbrales específicos de amplitud de intervalos para medianas, diferencias pareadas u otros estimadores no proporcionales. La descripción de HCESfort se mantiene separada de las prescripciones de NCHS.

### 41.1 S1 — estimaciones no proporcionales

**ES**

> Desviación S1. La norma NCHS citada se aplica a proporciones y no establece umbrales de amplitud de los intervalos para otras estimaciones (medianas, diferencias pareadas y aportes de grupos de alimentos). En las plantillas HCESfort, estas estimaciones se suprimen cuando el número de hogares no alcanza el mínimo establecido y se señalan para revisión cuando los grados de libertad están por debajo del umbral correspondiente. No se les aplican los umbrales de amplitud de intervalo establecidos específicamente para proporciones. El intervalo se muestra cuando está definido y la estimación no se suprime.

**EN**

> Departure S1. The cited NCHS standard applies to proportions and does not establish confidence-interval width thresholds for other estimates (medians, paired differences, and food-group contributions). In HCESfort templates, these estimates are suppressed when the number of households falls below the specified minimum and flagged for review when the degrees of freedom fall below the corresponding threshold. The interval-width thresholds established specifically for proportions are not applied to these estimates. The interval is displayed when it is defined and the estimate is not suppressed.

### 41.2 S3 — estimaciones señaladas para revisión

**ES**

> Desviación S3. En el ámbito de las proporciones, la norma NCHS distingue las estimaciones identificadas como no fiables, que se suprimen, de las estimaciones señaladas para revisión estadística, que pueden presentarse o suprimirse según el resultado de la revisión. Cuando una estimación se señala o se suprime, debe indicarse el motivo mediante una nota. En las plantillas HCESfort, las estimaciones señaladas para revisión pueden mostrarse con la marca † y la nota del motivo, o suprimirse, según la configuración de presentación seleccionada.

**EN**

> Departure S3. For proportions, the NCHS standard distinguishes estimates identified as unreliable, which are suppressed, from estimates flagged for statistical review, which may be presented or suppressed depending on the outcome of the review. When an estimate is flagged or suppressed, the reason must be indicated in a footnote. In HCESfort templates, estimates flagged for review can be displayed with the † mark and a note giving the reason, or suppressed, depending on the selected presentation setting.

### 41.3 Fundamento, clasificación y límites

- **Confirmado:** el alcance de NCHS (2017) se limita a proporciones; la norma no proporciona umbrales de amplitud de intervalo para otros estimadores. El código del core permite supresión por tamaño muestral y señalamiento por grados de libertad para estimadores no proporcionales; no les aplica los umbrales de amplitud propios de proporciones. La capa de presentación puede ocultar valores e intervalos suprimidos y permite mostrar o suprimir estimaciones señaladas según la opción configurada.
- **Confirmado:** las formulaciones describen reglas generales de las plantillas y distinguen explícitamente las reglas NCHS de las opciones de HCESfort.
- **No demostrado:** que se haya realizado una revisión humana individual de cada estimación señalada en una ejecución concreta.
- **No determinable:** incidencia real de intervalos ausentes o supresiones en cada informe renderizado; no se hizo inventario fila a fila ni se ejecutó el flujo de encuesta.
- **Límites:** esta aprobación no modifica recursos lingüísticos, plantillas, código, cálculos, métodos, API, contratos, adaptadores ni informes. No se ejecutó R, Quarto ni tests; no se accedió a microdatos.

### 41.4 Estado y siguiente paso

M3.3-16 queda **resuelto en su componente editorial** para S1 y S3. La incorporación de estos textos a los recursos lingüísticos y la verificación de los informes renderizados son trabajo de implementación separado, no incluido en esta autorización documental. La revisión global M3.3 continúa ACTIVE; este cierre no acepta los informes ni altera la próxima prioridad de la hoja de ruta.


## 42. M3.3-15 — aprobación editorial de la nota energética (2026-12-19)

El mantenedor aprobó la formulación bilingüe general para reemplazar la exposición del identificador interno `energy_action` en la nota energética. La redacción debe describir la acción aplicada a los hogares cuya ingesta aparente de energía queda fuera del rango plausible especificado y remitir a la decisión registrada en el Cuadro D10. La plantilla debe utilizar la variante que corresponda a la configuración efectiva de la ejecución.

**ES — variante `exclude`**

> Los hogares cuya ingesta aparente de energía quedó fuera del rango plausible especificado se excluyeron del informe de resultados, según la decisión registrada en el Cuadro D10.

**ES — variante `keep`**

> Los hogares cuya ingesta aparente de energía quedó fuera del rango plausible especificado se mantuvieron en el informe de resultados, según la decisión registrada en el Cuadro D10.

**EN — variant `exclude`**

> Households whose apparent energy intake fell outside the specified plausible range were excluded from the results report, as recorded in Table D10.

**EN — variant `keep`**

> Households whose apparent energy intake fell outside the specified plausible range were retained in the results report, as recorded in Table D10.

### 42.1 Fundamento y clasificación

- **Confirmado:** `choices$energy_action` admite `keep` y `exclude`; la validación está en `inst/report/_chain.R`. `inst/report/_readiness.R::energy_action_note()` selecciona la nota según esa opción y `inst/report/_results.R::population_sentence()` selecciona la descripción de la población de resultados.
- **Confirmado:** el ejemplo de `inst/report/_inputs.R` usa `exclude`, pero la configuración es una elección por ejecución y no una regla universal de HCESfort.
- **Aprobado editorialmente:** las variantes ES/EN anteriores eliminan el nombre interno de la opción y describen la acción correspondiente, con referencia a D10.
- **Pendiente:** incorporar las variantes a los recursos lingüísticos y verificar su correspondencia con la configuración efectiva. Esto requiere una autorización de implementación separada.
- **No realizado:** no se modificaron `terms.csv`, plantillas, código, adaptadores ni informes renderizados; no se ejecutó R, Quarto ni tests; no se accedió a microdatos.

### 42.2 Alcance

M3.3-15 queda cerrado en su componente editorial. La aprobación no constituye autorización para implementar el cambio en recursos lingüísticos ni para re-renderizar informes. M3.3 permanece ACTIVE; no cambia la hoja de ruta ni las decisiones del proyecto.


## 43. M3.3-04 — resolución editorial de los intervalos redondeados de D8 (2026-12-19)

El mantenedor acepta resolver la ambigüedad de presentación mediante una nota explicativa bilingüe, sin aumentar por ahora la precisión numérica de los límites ni modificar el criterio estadístico.

**Texto acordado:**

- **Español:** «La marca “Sí/No” se determina a partir de los límites del intervalo de confianza del 95 % sin redondear; los límites mostrados se redondean a una cifra decimal. Por ello, un extremo mostrado como 0,0 puede ser distinto de cero antes del redondeo».
- **English:** “The Yes/No indicator is determined from the unrounded 95% confidence interval limits; the displayed limits are rounded to one decimal place. Therefore, a displayed endpoint of 0.0 may differ from zero before rounding.”

**Fundamento y evidencia:** §33 confirma que `inst/report/_readiness.R::unlinked_table()` transforma los límites para presentación mediante `pct()`, definida en `inst/report/_tables.R` como `round(100 * x, 1)`, mientras que `differs` se conserva desde `R/estimate-unlinked-helpers.R::unlinked_cell()` y se calcula antes del redondeo. La nota evita que un extremo impreso como 0,0 se interprete como necesariamente idéntico a cero.

**Clasificación:**
- Regla de redondeo a una decimal y cálculo previo de la marca: **Confirmado** (§33).
- Explicación del patrón visual como posible efecto del redondeo: **Confirmada como mecanismo coherente**.
- Límites internos concretos de los intervalos ENGIH: **No determinable** con el HTML disponible.
- Error estadístico o de estimación: **No demostrado**.

**Decisión editorial:** conservar el formato actual de una decimal y añadir la nota anterior. No se aumenta el número de decimales porque no se dispone de los límites internos concretos y no hay evidencia de que una precisión adicional elegida arbitrariamente resuelva la ambigüedad. No se cambia el estimador, los intervalos, la regla de decisión ni la interpretación estadística.

**Alcance y límites:** esta es una resolución editorial/documental. No autoriza ni implica modificar `terms.csv`, plantillas, código, recursos lingüísticos, adaptadores o informes renderizados. No se ejecutó R, Quarto, tests ni pipeline ENGIH; no se accedió a microdatos ni se reprodujeron estimaciones. La nota acordada queda especificada para una futura tarea de implementación, que requerirá autorización expresa y verificación bilingüe de los artefactos afectados.

**Estado:** M3.3-04 queda **resuelto editorialmente**. La implementación permanece pendiente y fuera del alcance actual.


## 44. M3.3-13 y M3.3-14 — decisiones editoriales bilingües (2026-12-19)

El mantenedor aprueba las siguientes denominaciones para corregir los encabezados ambiguos ya documentados en §§38–39:

| ID | Campo | Español | English |
|---|---|---|---|
| M3.3-13 | `composition_id` | Identificador de composición | Composition identifier |
| M3.3-14 | `above_ul_full` | Por encima del UL con cumplimiento del 100 % (%) | Above UL at 100% compliance (%) |

**Fundamento:** en M3.3-13, los valores como `C08` identifican composiciones y no filas. En M3.3-14, el valor `compliance = 1` representa el escenario contrafactual con cumplimiento del 100 % del vehículo fortificable; el encabezado debe comunicar tanto el resultado por encima del UL como ese escenario.

**Clasificación:** problemas de claridad/rotulación: **Confirmados** (§§38–39); denominaciones sustitutas: **Aprobadas editorialmente por el mantenedor**; defecto de datos o cálculo: **No demostrado**.

**Alcance:** estas aprobaciones afectan exclusivamente a la formulación editorial. No autorizan la edición de `inst/report/es/terms.csv`, `inst/report/en/terms.csv`, plantillas, código, adaptadores ni informes renderizados. La incorporación y la verificación bilingüe de las salidas pertenecen a una tarea de implementación posterior con autorización específica.

## 45. M3.3-05 — propuesta editorial para distinguir porcentaje ponderado y recuentos de hogares (2026-12-19)

La evidencia y la trazabilidad de D9 permanecen en §34; no se repiten. La propuesta se limita a hacer explícita la diferencia entre la estimación ponderada, los recuentos no ponderados y el origen de la columna `n`.

**Propuesta de nota — español**

> El porcentaje de hogares fuera del rango y su intervalo de confianza del 95 % son estimaciones ponderadas según el diseño de la encuesta. El recuento de 790 hogares es un conteo no ponderado. La columna `n` corresponde al recuento de hogares utilizado en la estimación de la mediana y no debe interpretarse como el denominador directo del porcentaje ponderado.

**Proposed note — English**

> The percentage of households outside the range and its 95% confidence interval are estimates weighted according to the survey design. The count of 790 households is an unweighted count. The `n` column corresponds to the household count used for the median estimate and should not be interpreted as the direct denominator of the weighted percentage.

**Fundamento y límites**

- **Confirmado (§34):** el porcentaje y su intervalo proceden de una estimación de proporción basada en el diseño ponderado; el recuento de 790 se obtiene mediante un conteo no ponderado; la columna `n` mostrada procede de la estimación de la mediana.
- **No afirmado:** que el recuento de hogares usado para la mediana sea idéntico a la población válida de la estimación de proporción; tampoco se identifica `n` como denominador de esta última.
- **Pendiente:** aprobación editorial del mantenedor y, si se aprueba, autorización independiente para incorporar la nota en los recursos/plantillas y verificar las salidas bilingües.
- **No realizado:** no se reprodujeron el 8,7 % ni sus intervalos; no se ejecutó R, Quarto, tests ni el pipeline ENGIH; no se accedió a microdatos.

**Estado:** propuesta editorial bilingüe aprobada por el mantenedor; la decisión se registra en §46. No se ha declarado un error estadístico ni se ha modificado ningún artefacto del paquete.


## 46. M3.3-05 — aprobación editorial de la aclaración ponderada/no ponderada (2026-12-19)

El mantenedor aprueba la nota bilingüe propuesta en §45 para distinguir la estimación ponderada del porcentaje y su IC 95 %, el recuento no ponderado de 790 hogares y el origen de la columna `n` en la estimación de la mediana.

**Decisión:** M3.3-05 queda **resuelto editorialmente**. La aprobación no demuestra igualdad entre las poblaciones válidas de las estimaciones de mediana y proporción, ni convierte `n` en denominador directo del porcentaje ponderado. No se identifica un error estadístico.

**Alcance:** la incorporación a recursos lingüísticos, plantillas o informes renderizados y la verificación posterior requieren una tarea de implementación separada y autorización expresa. No se modificaron esos artefactos ni se ejecutaron R, Quarto, tests o pipeline ENGIH; no se accedió a microdatos.


## 47. R1.4 — aprobación editorial de escala ampliada y criterio para figuras comparables (2026-12-19)

El mantenedor aprueba aplicar una escala porcentual ampliada, específica de la figura, cuando una escala fija de 0–100 % comprima estimaciones pequeñas hasta hacerlas poco legibles. La decisión se aplica a R1.4 y establece un criterio editorial reutilizable para otras figuras que cumplan realmente la misma condición; no ordena ampliar indiscriminadamente todos los ejes porcentuales.

### 47.1 Especificación editorial aprobada

- Mantener un eje lineal que comience en **0 %**.
- Determinar el límite superior a partir del mayor extremo superior de los IC 95 % representados, añadiendo un margen visual razonable. No fijar un máximo arbitrario ni basarlo solo en la estimación puntual máxima.
- Mantener sin modificación las estimaciones, los IC 95 %, los pesos, los denominadores y los datos.
- Identificar claramente que se utiliza una escala ampliada. La tabla conserva los valores e intervalos numéricos completos.
- Limitar la excepción a R1.4 o a otras figuras que demuestren el mismo problema; no cambiar el comportamiento general de fig_interval() sin análisis de impacto.

**Nota editorial condicionada a la implementación — ES:**

> La figura utiliza una escala ampliada del eje porcentual para facilitar la lectura de estimaciones pequeñas. Los valores estimados y sus intervalos de confianza del 95 % se mantienen sin modificación.

**Conditional editorial note — EN:**

> The figure uses an expanded percentage-axis scale to improve the readability of small estimates. The estimated values and their 95% confidence intervals remain unchanged.

La nota solo debe incorporarse si la figura efectivamente adopta esa escala.

### 47.2 Aplicabilidad a otros hallazgos ya registrados

La revisión de los hallazgos existentes no justifica extender automáticamente esta solución:

- **R4.1 (§27):** las contribuciones pequeñas se recortan y los IC son poco legibles, pero la figura representa contribuciones de grupos que, en conjunto, suman aproximadamente 100 %. El hallazgo requiere resolver márgenes/etiquetas y visibilidad de IC; no se ha demostrado que una escala ampliada desde cero sea adecuada para toda la figura.
- **R2.2 (§25):** el problema registrado es el amontonamiento de etiquetas cerca del extremo superior, no la compresión de estimaciones pequeñas junto a cero.
- **D6 (§2):** la curva acumulada comienza cerca de 99 % y alcanza 100 %; su semántica y el rango de variación son distintos de una figura de estimaciones pequeñas. No se le aplica esta decisión.

Por tanto, **R1.4 es el único caso actualmente confirmado** en la revisión donde se ha documentado exactamente el patrón de estimaciones pequeñas (0,3–2,1 %) comprimidas por el eje 0–100 %. Otros casos futuros deberán evaluarse por separado antes de aplicar el criterio.

### 47.3 Colisión de identificador y límites

La reconciliación conserva **M3.3-08** para el hallazgo gráfico de R1.4, ya incluido en la matriz de §29, y asigna **M3.3-18** al comentario general del mantenedor sobre la comunicación de resultados pequeños y las limitaciones de disponibilidad. Este segundo asunto queda incorporado como fila independiente en §29 y vinculado a la respuesta de §40.1. No se fusionan: la aprobación de escala ampliada para R1.4 no implica atribuir la magnitud de sus estimaciones a escasez de datos ni a mala calidad.

**Clasificación:** problema de legibilidad de R1.4 y origen del eje 0–100 %: Confirmados (§32.3); recomendación de escala ampliada específica: Aprobada editorialmente por el mantenedor; aplicabilidad a R4.1, R2.2 y D6: No establecida y no autorizada por analogía; identificadores M3.3-08 (R1.4) y M3.3-18 (cautela interpretativa): reconciliados documentalmente.

**Alcance:** esta aprobación es editorial. No autoriza cambios en _figures.R, _coverage.R, plantillas, recursos, informes renderizados ni otros componentes. No se ejecutó R, Quarto ni tests; no se accedió a microdatos ni se modificaron cálculos, métodos, API, contratos o adaptadores.

## 48. M3.3-07 — resolución editorial de R1.3 (2026-12-19)

El mantenedor aprueba la resolución editorial propuesta para R1.3, con la cautela expresa de no atribuir una causa a las medianas presentadas como 0 g para galletas dulces y repostería.

### 48.1 Decisión aprobada

- Desarrollar la abreviatura en el primer uso visible de cada informe: **«equivalente de mujer adulta (EMA)»** / **“adult female equivalent (AFE)”**. Los usos posteriores pueden mantener EMA/AFE.
- Conservar sin cambios las estimaciones, los intervalos de confianza, los recuentos y el método de estimación.
- No añadir una explicación causal para las medianas concretas de 0 g. La revisión confirma que el redondeo a gramos enteros y la contribución cero de registros sin gramos convertibles son mecanismos posibles en la ruta documentada; no determina cuál explica los valores concretos ni su contribución relativa.
- No interpretar automáticamente 0 g como consumo realmente nulo ni como prueba de un error de cálculo.

### 48.2 Clasificación de evidencia

- **Confirmado:** definición de la cantidad estimada como mediana de gramos diarios por EMA/AFE entre hogares clasificados como adquirentes; uso de survey::svyquantile() con intervalo Woodruff; redondeo de estimación e intervalos a gramos enteros; posibilidad documentada de hogares adquirentes con cantidad calculada cero cuando faltan gramos convertibles; coherencia conceptual bilingüe de los términos completos y abreviados.
- **No determinable:** origen concreto de las medianas de 0 g para galletas dulces y repostería; proporción de hogares adquirentes afectados por ausencia total o parcial de gramos convertibles; contribución relativa del redondeo y de las cantidades calculadas en cero.
- **Aprobado editorialmente:** expansión EMA/AFE en el primer uso visible.
- **Pendiente de autorización:** incorporación de la formulación a terms.csv, plantillas o informes renderizados, y verificación de cualquier salida modificada.

### 48.3 Límites

Esta decisión no autoriza cambios en código, cálculos, métodos, contratos, API, adaptadores, recursos lingüísticos, plantillas ni informes. No se ejecutaron R, Quarto, tests ni el pipeline ENGIH; no se accedió a microdatos ni se solicitaron o transfirieron datos individuales. No constituye validación científica externa ni reproducción independiente de los valores ENGIH.


## 49. M3.3-18 — aprobación editorial sobre resultados pequeños y disponibilidad de datos (2026-12-19)

El mantenedor aprueba la formulación bilingüe propuesta para comunicar resultados pequeños y limitaciones de disponibilidad, manteniendo separados el tamaño de la estimación, la calidad de los datos y la cantidad/calidad de información disponible para el análisis.

### 49.1 Formulación aprobada

**Español**

> Una estimación de magnitud reducida no indica, por sí sola, problemas de calidad ni escasez de datos. Cuando la información disponible para un resultado concreto o su población analítica efectiva sea limitada, esto puede afectar la precisión o estabilidad de la estimación. La limitación debe describirse para el resultado correspondiente, junto con los recuentos y los intervalos de confianza pertinentes. No debe atribuirse una causa específica sin evidencia que la sustente.

**English**

> A small estimate does not, by itself, indicate poor data quality or limited data availability. When the information available for a particular result or its effective analytical population is limited, this may affect the estimate's precision or stability. The limitation should be described for the relevant result, alongside the applicable counts and confidence intervals. A specific cause should not be assigned without supporting evidence.

### 49.2 Interpretación y límites

- La magnitud de una estimación y el tamaño de la población analítica efectiva son conceptos distintos; ninguno permite inferir automáticamente el otro.
- La disponibilidad de variables, la población analítica efectiva, la precisión y la calidad de los datos deben describirse por separado.
- La formulación no debe añadirse indiscriminadamente a todos los resultados pequeños. Su aplicación requiere evidencia de una limitación concreta pertinente para el resultado.
- Cuando corresponda, la descripción debe apoyarse en los recuentos y los intervalos de confianza pertinentes. No se atribuirá una causa específica sin evidencia.
- La cautela general no demuestra que la disponibilidad limitada explique un resultado particular ni autoriza diagnósticos sobre R1.4 u otros resultados revisados.

### 49.3 Clasificación y alcance

- **Aprobado editorialmente:** formulación bilingüe de §49.1.
- **Confirmado:** el comentario general del mantenedor y la necesidad de no confundir magnitud de estimación, disponibilidad de información y calidad de datos están documentados en §§29, 30.3 y 40.1.
- **No determinable sin evidencia específica:** si una limitación de disponibilidad o de población analítica efectiva afectó un resultado concreto y en qué medida.
- **Pendiente de autorización:** incorporación de la formulación a recursos lingüísticos, plantillas o informes renderizados, así como verificación de las salidas modificadas.

Esta aprobación es editorial y documental. No autoriza cambios en código, métodos, cálculos, API, contratos, adaptadores, recursos lingüísticos, plantillas, datos ni informes renderizados. No se ejecutaron R, Quarto, tests ni el pipeline ENGIH; no se accedió a microdatos ni se solicitaron o transfirieron datos individuales. No constituye validación científica externa ni reproducción independiente.


## 50. M3.3-01 — trazabilidad de la escalera D4 y de las exclusiones (2026-12-19)

### 50.1 Alcance y fuentes inspeccionadas

Se completó una inspección estática y de solo lectura del constructor de D4 en el core y de las funciones del adaptador ENGIH que preparan la tabla de adquisiciones y aplican sus reglas de inclusión. La limitación de acceso al repositorio compañero descrita en §32.2 era válida en el checkpoint en que se registró; en esta sesión se obtuvo acceso de lectura al repositorio privado `maicel1978/hcesfort.engih2018`.

- **Core:** `maicel1978/hcesfort`, rama `desarrollo-v0.1`, HEAD `815655a2e8fe5c1e8615a24a72354546c3c6d3e2`.
  - `inst/report/_readiness.R::ladder_table()`: presenta las columnas y genera la nota de registros no incluidos.
  - `inst/report/_chain.R`: construye `grams` mediante `make_grams(acquisitions, unit_factors)`, después `content` y `ladder`; no reasigna el objeto original `acquisitions`.
  - `R/linkage-ladder.R::linkage_ladder()`: define las etapas y sus proporciones.
  - `R/record-measures.R::record_measures()`: define los indicadores por registro y los gramos ponderados.
  - `R/units.R::convert_units()` y `R/composition.R::link_composition()`: definen gramos diarios y estados de vinculación.
- **Adaptador:** `maicel1978/hcesfort.engih2018`, repositorio privado, rama `main` de solo lectura, HEAD `ff797b01ea3b91345afee4d718c45b67001ee4a8`.
  - `inst/report/_inputs.R::make_grams()`: aplica conversión y regla de valores atípicos.
  - `R/options.R::engih2018_options()`: define la configuración `corrected`.
  - `R/acquisitions.R::build_acquisitions()` y `R/sections.R::include_by_section()`: asignan la inclusión inicial de los registros.
  - `R/survey.R::engih2018_survey()`: prepara adquisiciones y elimina los alimentos clasificados como no alimentos antes de construir los informes.
  - `R/report.R::engih2018_exclude_outliers()`: excluye los registros marcados como valores atípicos y los registra en la auditoría.

La inspección se limitó a código y documentación. No se descargaron ni abrieron microdatos, archivos individuales, hojas de encuesta ni resultados de auditoría que contengan datos individuales. No se ejecutaron R, Quarto, tests ni el pipeline ENGIH; no se modificó el repositorio del adaptador.

### 50.2 Bases exactas de las columnas porcentuales

**«Registros (%)»**

- Es una proporción **no ponderada**.
- El denominador es el número de registros incluidos en la primera etapa: `sum(m$included)` en `R/linkage-ladder.R`.
- Para cada etapa, el numerador es el número de registros que satisface la condición de esa etapa.
- En el HTML revisado, el denominador visible de la primera etapa es 378.197 registros. La comprobación aritmética ya registrada en §19.3 (350.898/378.197 = 92,8 %; 325.953/378.197 = 86,2 %) es coherente con esta definición, pero no reproduce el pipeline.

**«Gramos (%)»**

- Es una proporción de gramos diarios adquiridos, **ponderados por el peso del hogar**.
- El denominador es la suma de `grams_w` de todos los registros incluidos que tienen gramos convertibles (`with_grams`), no el número de registros ni la suma de gramos sin ponderar.
- En el core, `grams_w = qty_g_d * weight`; `qty_g_d` procede de gramos convertidos, multiplicados por `household_share` y divididos por `period_days`. En la configuración ENGIH `corrected`, la participación del hogar procede de la encuesta y los días se determinan a partir de los días con registro.
- Por ello, la primera etapa con valor definido para esta columna es «Convertidos a gramos», que representa el 100,0 % de los gramos convertibles incluidos. Las dos primeras etapas no tienen porcentaje de gramos porque todavía no se conoce la cantidad en gramos.

**«Hogares»** presenta el número de hogares distintos con al menos un registro en cada etapa. Es un recuento de contribuyentes por etapa, no el denominador de las columnas porcentuales.

### 50.3 Significado de las dos etapas finales

La ruta del core establece cinco condiciones anidadas:

1. `records`: registros con `include = TRUE` después de las reglas de inclusión que llegan a la escalera.
2. `with_quantity`: registros incluidos con cantidad y unidad no ausentes.
3. `with_grams`: registros incluidos con gramos diarios convertibles.
4. `matched`: registros incluidos, con gramos y con estado de coincidencia de composición `matched`, `not_validated` o `missing_edible_portion`. Por tanto, la etapa admite coincidencias no validadas o sin porción comestible disponible.
5. `validated`: registros incluidos cuyo `composition_status` es `linked`; requiere gramos, coincidencia validada y porción comestible disponible.

En el HTML, «Emparejados con la composición» y «Vinculados (emparejamiento validado, porción comestible)» muestran los mismos 325.953 registros, 8.778 hogares y porcentajes. Como `validated` es una condición más restrictiva dentro de `matched`, la igualdad de recuentos indica que, en esta ejecución, no hubo pérdida de registros entre ambas etapas. No significa que las etapas sean conceptualmente equivalentes ni que deban fusionarse.

### 50.4 Alcance exacto de los 2.271 registros

El constructor `ladder_table()` genera la nota mediante `sum(!acquisitions$include)`. En `_chain.R`, `acquisitions` es el objeto original preparado por el adaptador; `make_grams()` produce un objeto separado (`grams`) y aplica después la regla de valores atípicos. El objeto `acquisitions` usado por la nota no se reasigna con ese resultado.

La configuración ENGIH `corrected` usa `sections = "both_exhaustion"`. La regla `include_by_section()` excluye de la tabla analítica las compras de la sección 3A que corresponden a alimentos que el hogar aún tenía en existencias al final del período, según la regla de agotamiento y el stock final de la sección 2. Por tanto, el recuento que genera la nota de 2.271 se refiere a registros excluidos por esa regla de sección, entre las adquisiciones que permanecen en la tabla después del filtrado de no alimentos.

**No equivale al total de registros excluidos antes de la escalera:** no incluye las exclusiones posteriores por valores atípicos, que se aplican sobre el objeto `grams` y tienen su propio registro de auditoría. Tampoco es el total de registros de las hojas originales antes de la depuración del adaptador.

El valor 2.271 y los recuentos de las etapas se observan en el HTML existente, pero no se reprodujeron numéricamente. La inspección de código confirma qué expresión y regla los definen; no confirma que el valor mostrado sea el resultado correcto de una ejecución actual.

### 50.5 Propuesta editorial bilingüe — aprobada editorialmente por el mantenedor (2026-12-19)

**Español**

> «Registros (%)» muestra la proporción no ponderada de registros que alcanza cada etapa, respecto de los registros incluidos en la primera etapa. «Gramos (%)» muestra la proporción de gramos diarios adquiridos, ponderados por el peso del hogar, respecto del total de gramos convertibles de los registros incluidos; por eso su denominador es distinto y el 100,0 % corresponde a «Convertidos a gramos». «Emparejados» incluye registros con una coincidencia de composición, esté o no validada y aunque falte la porción comestible; «Vinculados» requiere una coincidencia validada y porción comestible disponible. En esta ejecución, ambas etapas presentan el mismo recuento, pero representan condiciones distintas. Los 2.271 registros mencionados en la nota corresponden a compras de la sección 3A excluidas por la regla de agotamiento porque el alimento permanecía en existencias del hogar al final del período; este recuento no incluye las exclusiones posteriores por valores atípicos.

**English**

> “Records (%)” shows the unweighted proportion of records reaching each step, relative to the records included at the first step. “Grams (%)” shows the proportion of acquired grams per day, weighted by household survey weights, relative to the total convertible grams among included records; it therefore has a different denominator, and 100.0% corresponds to “Converted to grams.” “Matched” includes records with a composition match, whether or not it is validated and even when edible portion is missing; “Linked” requires a validated match and an available edible portion. The two steps have the same count in this run but represent different conditions. The 2,271 records mentioned in the note are Section 3A purchases excluded under the exhaustion rule because the food remained in household stocks at the end of the period; this count does not include subsequent outlier exclusions.

Esta propuesta busca aclarar la interpretación sin cambiar estimaciones, denominadores, reglas, etiquetas de datos ni cálculos. El mantenedor la **aprueba editorialmente el 2026-12-19**. La aprobación no autoriza modificar recursos lingüísticos, plantillas o informes renderizados; su implementación y la verificación de las salidas requieren autorización separada.

### 50.6 Clasificación y cierre de la inspección

- **Confirmado:** el constructor de D4; la fórmula de `share_records`; la base ponderada de `share_grams`; la definición de los cinco pasos; el significado de `n_households`; la configuración ENGIH `corrected`; la regla de agotamiento; y que la nota de 2.271 cuenta exclusiones de `acquisitions$include` anteriores a la exclusión de valores atípicos.
- **Documentado, no verificado:** los recuentos y porcentajes concretos del HTML, incluido 2.271; no se ejecutó el pipeline.
- **No determinable sin ejecución:** el número de registros excluidos por valores atípicos en esa ejecución y la reproducción independiente de todos los recuentos y proporciones.
- **No demostrado:** error de cálculo, pérdida indebida de registros, sesgo o necesidad de cambiar el core o el adaptador.
- **Aprobado editorialmente:** propuesta bilingüe de §50.5, por decisión explícita del mantenedor el 2026-12-19.
- **Pendiente:** autorización independiente para incorporar la formulación a recursos lingüísticos, plantillas o informes renderizados y verificar las salidas.

M3.3-01 queda **resuelto en su componente de trazabilidad de código**. La ambigüedad de comunicación queda documentada con propuesta editorial pendiente; no se declara aceptado el informe ni se autoriza implementación.

## 51. M3.3-02 — trazabilidad de la cola D5 y la curva D6 (2026-12-19)

### 51.1 Alcance y fuentes inspeccionadas

Se completó una inspección estática, de solo lectura y limitada al código de construcción de D5/D6. No se re-renderizaron los informes ni se ejecutó R. No se accedió a microdatos ni a resultados individuales.

- **Plantilla/core:** `inst/report/es/readiness.qmd` y `inst/report/en/readiness.qmd` llaman D5 y, cuando la cola no está vacía, D6. `inst/report/_readiness.R` construye `queue <- unmatched_foods(content, households)`, prepara la tabla mediante `format_queue()` y la curva mediante `queue_curve()`.
- **Core:** `R/unmatched.R::unmatched_foods()`; `R/unmatched-helpers.R::food_counts()`, `food_reasons()`, `add_food_shares()`, `measure_totals()`, `rank_foods()` y `add_cumulative()`; `R/record-measures.R::record_measures()`; `inst/report/_figures.R::fig_coverage_curve()`.
- **Adaptador ENGIH:** `inst/report/_inputs.R::make_grams()` aplica `convert_units()`, `flag_outliers()` y `engih2018_exclude_outliers()`. En `R/report.R`, esta última función marca `include = FALSE` para los registros incluidos que fueron señalados como valores atípicos. La cola se calcula después sobre `content`, y `unmatched_foods()` filtra los registros con `include = TRUE`.

La inspección del adaptador fue exclusivamente de código y documentación. No se consultaron los microdatos, archivos de datos ni registros de auditoría individuales.

### 51.2 Semántica confirmada en el código

1. **Qué entra en la cola.** Hay una fila por alimento con al menos un registro incluido que no está validado (`n_not_linked > 0`). `n_not_linked` cuenta esos registros no vinculados, no todos los registros del alimento. En la ejecución ENGIH, los registros excluidos por la regla de valores atípicos no entran en esta cola porque el adaptador ya ha marcado `include = FALSE` antes de construir `content`.

2. **«Unidades sin gramos».** `units_no_grams` reúne los valores distintos de `unit` correspondientes a registros sin `qty_g_d`, ordenados y separados por «; ». Es una lista de códigos de unidad, no un recuento de unidades ni una medida de cantidad. Se muestra como ausente cuando no hay registros sin gramos. La presencia de estos códigos junto a registros no vinculados es compatible con que un alimento tenga varios registros y más de una condición de vinculación.

3. **Razones.** Para registros sin gramos se recogen los estados de conversión (`grams_status`); para registros con gramos pero no validados se recoge el estado de emparejamiento cuando no es `matched`. La tabla presenta las razones distintas por alimento, no una frecuencia por razón.

4. **«Gramos (%)».** `share_grams` es la suma de gramos diarios de los registros no vinculados que sí tienen gramos, ponderados por el peso del hogar, dividida por la suma de gramos diarios ponderados de todos los registros incluidos que tienen gramos. Es la contribución de cada alimento a los gramos incluidos, no el porcentaje de los gramos del propio alimento ni una proporción calculada sobre el número de registros. Si no hay gramos cuantificables para ese alimento, el valor es `NA` y se presenta como «—».

5. **Orden de prioridad.** El informe utiliza el orden por defecto `order = "grams"`: gramos ponderados no vinculados en orden descendente; los empates se resuelven por número de registros no vinculados descendente y, después, por `food_code`. Las cantidades ausentes quedan al final. La función también permite órdenes por registros o gasto, pero el informe no selecciona esas alternativas.

6. **Columna acumulada y D6.** `cum_share_grams` parte de la proporción de gramos ya vinculados/validados y añade, en el orden de la cola, la contribución de cada alimento. Las contribuciones `NA` se tratan como cero para la acumulación. La curva D6 incluye un punto inicial con cero alimentos resueltos y la proporción ya vinculada; después muestra la proporción acumulada al resolver cada alimento. La línea discontinua representa el umbral `choices$min_linked_share`. Si existe `expenditure_lcu`, el constructor también prepara las columnas y la curva de gasto; el HTML ENGIH revisado muestra la versión de gramos.

### 51.3 Relación con lo observado en el HTML y límites

- **Confirmado en el HTML ya revisado (§20.1):** D5 contiene 731 filas; aparecen filas con «—» en gramos (%) y aun así permanecen en la cola; la última columna alcanza 100,0 % al final; D6 se titula como proporción vinculada a medida que se resuelven los alimentos.
- **Confirmado en código:** el carácter acumulado de la última columna; la definición de `units_no_grams`; el denominador de `share_grams`; el orden por defecto; la inclusión de alimentos sin gramos cuantificables; y la exclusión de registros marcados como valores atípicos antes de construir la cola.
- **Documentado, no verificado:** los 731 alimentos y los porcentajes concretos observados en el HTML. No se reprodujeron ejecutando el pipeline.
- **No determinable sin ejecución:** la reproducción numérica de los recuentos, porcentajes y curva D6 de esa ejecución.
- **No demostrado:** error de cálculo, orden incorrecto o necesidad de eliminar alimentos sin gramos cuantificables.

### 51.4 Recomendación editorial y estado

La ambigüedad de presentación identificada en §20 queda explicada por la ruta del código. Para una eventual revisión editorial, conviene:

- identificar expresamente la última columna como proporción acumulada y explicar que parte de los gramos ya vinculados;
- definir «unidades sin gramos» como códigos de unidad de registros sin gramos convertibles;
- aclarar que la cola incluye alimentos sin contribución de gramos medible, porque también pueden tener registros no vinculados por otras razones;
- declarar el criterio de orden por defecto: gramos ponderados no vinculados, con desempates por registros y código del alimento.

**Clasificación:** semántica, fórmula y orden de D5/D6 **Confirmados en código**; cifras concretas del HTML **Documentadas, no verificadas por reproducción**; defecto de cálculo **No demostrado**. La recomendación de redacción queda para deliberación en M3.5; no se aprueba ni implementa aquí.

No se modificaron código, métodos, cálculos, API, contratos, adaptador, recursos lingüísticos, plantillas ni informes. No se ejecutaron R, tests o Quarto; no se accedió a microdatos.

## 52. M3.3-03 / M3.3-12 — D7 y D10: umbral de vinculación y trazabilidad de decisiones (2026-12-19)

### 52.1 Alcance y fuentes

Revisión estática, de solo lectura, de D7 y D10, limitada a la configuración y a la semántica que puede establecerse desde los archivos del core y del adaptador. Se reutilizó la evidencia visual ya registrada sobre el 1,4 % de gramos no vinculados. No se reabrieron D8 ni D9, no se ejecutó el pipeline y no se inspeccionaron microdatos.

- **Core:** `R/readiness-checks.R` define `min_linked_share` como la proporción mínima de gramos incluidos que deben estar vinculados a la tabla de composición; la regla se satisface cuando el valor observado es mayor o igual que el umbral. `inst/report/_readiness.R` prepara D7 y presenta el resultado de la regla.
- **Adaptador ENGIH:** `inst/report/_inputs.R` configura `min_linked_share = 0`; el comentario asociado indica que no se fija un umbral sin una fuente que lo respalde.
- **D10:** se revisaron `inst/report/es/decisions.csv`, `inst/report/en/decisions.csv`, `inst/report/_inputs.R` y `R/report.R` del adaptador, junto con `inst/report/_readiness.R` y las plantillas `readiness.qmd` del core.
- **Versión del adaptador:** `maicel1978/hcesfort.engih2018`, rama `main`, commit `ff797b01ea3b91345afee4d718c45b67001ee4a8`, inspeccionado en modo de solo lectura.

### 52.2 D7 — significado del umbral cero

- **Confirmado en configuración:** `min_linked_share = 0`. No es un umbral observado ni un porcentaje de gramos sin vincular; es el mínimo exigido por la regla.
- **Confirmado en el core:** el valor observado se compara con el umbral mediante `observed >= threshold`. Con un mínimo de cero, la regla no exige que exista una proporción positiva de gramos vinculados.
- **Documentado en el HTML revisado:** D7 informa aproximadamente **1,4 % de gramos no vinculados** y presenta la regla configurada como cumplida. Esa cifra no se reprodujo ejecutando el pipeline.
- **Interpretación:** «cumplido» significa únicamente que el valor observado satisface el umbral configurado para esa ejecución. No significa que todos los gramos estén vinculados, que la cobertura sea suficiente para cualquier propósito, que el crosswalk sea científicamente válido ni que exista una certificación externa de calidad.
- El umbral cero es coherente con la decisión explícita de no establecer un mínimo sin fuente. No hay evidencia en esta revisión para recomendar un umbral alternativo. Elegirlo sería una decisión metodológica que requiere fundamento documental y aprobación del mantenedor.

**Propuesta editorial bilingüe — pendiente de aprobación**

Español:

> «No se estableció un umbral mínimo de gramos vinculados. La regla se muestra como cumplida cuando la proporción observada alcanza el mínimo configurado (0 %); esto no constituye una evaluación de calidad ni garantiza que todos los gramos estén vinculados. En esta ejecución, aproximadamente el 1,4 % de los gramos incluidos permaneció sin vincular.»

English:

> “No minimum threshold for linked grams was set. The rule is shown as met when the observed proportion reaches the configured minimum (0%); this is not a quality assessment and does not guarantee that all grams are linked. In this run, approximately 1.4% of included grams remained unlinked.”

La formulación debe conservar el carácter aproximado de la cifra observada y no presentar el cero como estándar recomendado. La incorporación a recursos, plantillas o informes requiere autorización separada.

### 52.3 D10 — qué comunica y qué no comunica la tabla

- **Confirmado en los recursos inspeccionados:** D10 contiene 14 filas y tres columnas (`decision`, `choice`, `evidence`). No hay una columna explícita de estado. El core entrega la tabla como datos tabulares; no añade una clasificación de estado.
- Las filas reúnen situaciones distintas: opciones aplicadas con una fuente identificada; opciones aplicadas cuyo fundamento no tiene fuente publicada (por ejemplo, el rango energético configurado); cuestiones expresamente pendientes de consulta o documentación (por ejemplo, la fuente normativa para vitamina A o la definición per cápita del quintil); y decisiones conservadas por falta de información suficiente.
- La columna «Evidencia» no constituye una escala homogénea: contiene referencias, anotaciones de auditoría, resultados de ejecución, remisiones a otras tablas e inventarios de fuentes.
- Las expresiones «sin fuente publicada», «pendiente» y «hasta consultar la fuente» aportan señales de incertidumbre en algunas filas, pero no ofrecen una clasificación uniforme para las 14 decisiones.
- El título actual («Decisiones tomadas con los datos» / “Decisions taken with the data”) puede inducir a pensar que todas las cuestiones están resueltas. El problema demostrado es de comunicación y trazabilidad, no un error computacional.
- El asunto del quintil se mantiene bajo D-007/D-011 y el hallazgo M3.3-06: no se reinterpreta ni se reabre aquí.

**Propuesta editorial bilingüe — pendiente de aprobación**

Título:

- Español: **«Decisiones, supuestos y fuentes pendientes de esta aplicación»**.
- English: **“Application decisions, assumptions and pending sources.”**

Nota introductoria:

Español:

> «Este cuadro documenta las opciones aplicadas en esta ejecución, los supuestos asociados y la evidencia disponible. Que una opción figure como aplicada no significa que su fundamento esté validado externamente. Las expresiones «sin fuente publicada», «pendiente de documentación» y «hasta consultar la fuente» identifican aspectos todavía no resueltos. La columna «Evidencia» señala las referencias disponibles, pero no representa una escala uniforme de validación.»

English:

> “This table documents the choices applied in this run, the associated assumptions and the available evidence. The fact that a choice is applied does not mean that its rationale has been externally validated. Phrases such as “no published source,” “documentation pending” and “until the source is checked” identify unresolved items. The “Evidence” column points to the available references but does not represent a uniform validation scale.”

La recomendación es editorial: no propone añadir una columna de estado, alterar los 14 registros ni cambiar el contrato de la tabla. Una clasificación explícita por fila podría ser útil en otra fase, pero requeriría especificación y autorización separadas.

### 52.4 Clasificación, límites y estado

- **Confirmado:** configuración `min_linked_share = 0`; significado de la regla en el core; ausencia de un umbral mínimo de calidad documentado; estructura de D10 (14 filas, tres columnas y ausencia de campo de estado); heterogeneidad de la columna «Evidencia».
- **Documentado, no verificado por reproducción:** el 1,4 % de gramos no vinculados y el estado mostrado en el HTML de D7.
- **Problema de presentación/interpretación confirmado:** el término «cumplido» puede sobreinterpretarse si no se explica el umbral cero; el título y la tabla D10 pueden sugerir que todas las decisiones están cerradas.
- **No demostrado:** error aritmético, defecto de implementación o fundamento para introducir un umbral distinto de cero.
- **Pendiente:** aprobación o revisión por el mantenedor de las dos propuestas editoriales. No se autoriza su implementación en recursos, plantillas o informes renderizados.
- **No realizado:** no se ejecutaron R, tests, Quarto ni el pipeline ENGIH; no se accedió a microdatos; no se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos lingüísticos, plantillas ni informes.

M3.3-03 queda trazado en su componente de configuración/semántica. M3.3-12 queda trazado en su componente de presentación. Las propuestas editoriales de ambos apartados fueron aprobadas expresamente por el mantenedor el 2026-12-19. La aprobación es de redacción y no equivale a autorización para modificar recursos, plantillas o informes.


## 53. Aprobación editorial de D7/D10 y siguiente revisión (2026-12-19)

El mantenedor aprobó expresamente las dos propuestas bilingües de §52.2 (D7) y §52.3 (D10), sin solicitar cambios de redacción.

- **D7:** queda aprobada la nota que explica que no se estableció un umbral mínimo positivo, que el 0 % es el mínimo configurado y que el 1,4 % observado de gramos no vinculados no debe confundirse con una evaluación de calidad.
- **D10:** queda aprobado el título «Decisiones, supuestos y fuentes pendientes de esta aplicación» / “Application decisions, assumptions and pending sources”, junto con la nota introductoria bilingüe que explica el alcance y la heterogeneidad de la evidencia.
- **Alcance de la aprobación:** aprobación editorial del texto propuesto. No autoriza todavía cambios en los CSV del adaptador, recursos lingüísticos, plantillas Quarto ni informes renderizados. La implementación y su verificación requieren autorización específica posterior.
- **Estado:** propuestas editoriales aprobadas; implementación pendiente y no realizada. La aprobación no convierte en validación externa los fundamentos documentales de las decisiones ni reproduce las cifras del HTML.

### 53.1 Siguiente elemento de la matriz

La siguiente revisión pendiente por orden de la matriz es **M3.3-04 / D8**: recuperar y contrastar los límites de los intervalos de confianza sin redondear para las marcas «sí» cuyo extremo se presenta como 0,0, y determinar si la ambigüedad procede del redondeo de presentación. La tarea se limitará a trazabilidad y propuesta editorial; no modificar estimadores, métodos, cálculos, recursos ni figuras. No reabrir D7/D10 salvo evidencia nueva.

## 54. Reconciliación de la matriz M3.3 y del handoff (2026-12-19)

La matriz de §29 y los siguientes pasos de los handoffs §§23–24 habían quedado desactualizados respecto de decisiones y verificaciones posteriores. Este apartado reconcilia el estado operativo sin reescribir los registros históricos ni convertir aprobaciones editoriales en autorizaciones de implementación.

### 54.1 Correcciones de continuidad

- **M3.3-04 / D8:** resuelto editorialmente en §43. Se conserva el redondeo a una decimal y se explica que la marca Sí/No utiliza límites sin redondear. Los límites internos concretos ENGIH no son determinables; no se demostró error estadístico. La indicación de §53.1 y del handoff §24 que proponía iniciar D8 queda sustituida.
- **M3.3-07:** resuelto editorialmente en §48; la causa concreta de las medianas 0 g sigue no determinable.
- **M3.3-08:** resolución editorial de R1.4 aprobada en §47. La aplicación y su verificación requieren autorización de implementación.
- **M3.3-09:** se refiere exclusivamente a conservar el identificador común R3.2 para las instancias por nutriente y revisar la claridad de títulos, notas y referencias.
- **M3.3-12 / D10:** propuesta bilingüe aprobada en §53. La implementación sigue pendiente de autorización específica.
- **M3.3-19 (nuevo identificador):** separa el hallazgo independiente de IC 95 % de folato no visibles en la figura R3.2, previamente mezclado con M3.3-09. La ruta estática y los límites de seguridad constan en §§36–37; la causa visual sigue No determinable.

### 54.2 Regla de lectura de la matriz

La matriz de §29 refleja ahora el estado editorial más reciente de los hallazgos indicados. «Resuelto editorialmente» significa que existe una formulación o decisión aprobada; no significa que se haya implementado, verificado en una salida nueva o validado científicamente. Los elementos aceptados en principio permanecen sujetos a especificación y decisión; ninguna fila autoriza por sí sola cambios en recursos, plantillas, informes, adaptadores o código.

### 54.3 Estado y límites de esta reconciliación

- **Confirmado:** D8 no es la siguiente tarea; su resolución editorial está en §43. D7 y D10 tienen aprobación editorial en §53.
- **Confirmado:** la observación sobre repetición de R3.2 y la ausencia visual de IC de folato son asuntos distintos y deben mantenerse separados.
- **Documentado, no verificado:** los artefactos HTML ENGIH y los valores que originaron las observaciones no se reprodujeron en esta reconciliación.
- **Confirmado y resuelto analíticamente:** revisión de claridad de las instancias R3.2 (M3.3-09), registrada en §55. La decisión sobre el título genérico de las tablas del apéndice fue aprobada por el mantenedor en esta sesión; su eventual implementación permanece para M3.5.
- **No determinable:** causa concreta de la ausencia visual de los IC de folato (M3.3-19) sin una salida agregada ya existente y segura.

No se ejecutaron R, Quarto, tests ni el pipeline ENGIH; no se accedió ni transfirió microdatos. No se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos lingüísticos, plantillas ni informes renderizados. Esta actualización es exclusivamente documental.


## 55. M3.3-09 — Claridad de las instancias R3.2 por nutriente (2026-12-19)

### 55.1 Objetivo y alcance

Comprobar si la repetición del identificador R3.2 para distintas instancias por nutriente permite al lector distinguir los resultados, y si títulos, notas y referencias mantienen esa distinción. La pregunta pertenece a la evaluación de la capacidad genérica de HCESfort para producir informes comprensibles al aplicarse a encuestas distintas; los HTML ENGIH son una aplicación de referencia, no la definición del core.

Se reutilizó la inspección de los HTML readiness/results en español e inglés ya disponible y se contrastó con los recursos y constructores compartidos. No se re-renderizaron informes, no se ejecutó R ni se accedió a microdatos.

### 55.2 Evidencia estructural

- `inst/report/exhibits.csv` registra R3.2 como figura construida por `effect_figure`, habilitada por la sección `scenarios` y repetida por `nutrient`.
- En `inst/report/_scenarios.R`, `show_effects()` identifica los nutrientes añadidos por los escenarios y llama a `show_exhibit("R3.2", n)` para cada nutriente. La función `effect_figure()` construye la figura para la instancia recibida.
- `inst/report/es/terms.csv` y `inst/report/en/terms.csv` incorporan `{instance}` al título R3.2. El constructor común de títulos (`exhibit_title()`) localiza el título e inserta la instancia; la tabla del apéndice reutiliza actualmente ese mismo título.
- El esquema de escenarios vincula `nutrient` con los nutrientes definidos en el registro suministrado por el usuario. El contrato genérico no limita el conjunto a micronutrientes; el registro contempla también energía. Por ello, «micronutrientes» sería demasiado restrictivo como denominación genérica.
- En los HTML ya revisados, cada figura R3.2 identifica el nutriente en su título y/o leyenda. Las tablas del apéndice identifican la instancia en su columna «Nutriente» / “Nutrient”. Las notas metodológicas comunes no introducen una ambigüedad adicional observada.
- La diferencia en el número de instancias entre los HTML españoles ENGIH y los ejemplos ingleses responde a que no representan la misma encuesta ni el mismo conjunto de datos. No constituye una falta de paridad numérica.

### 55.3 Deliberación terminológica y decisión del mantenedor

Se evaluaron tres posibles objetos del título: micronutrientes, nutrientes seleccionados y vehículos seleccionados para fortificación.

- «Micronutrientes» restringiría indebidamente el alcance del contrato genérico, que admite nutrientes definidos por el usuario y no excluye energía.
- «Vehículos seleccionados para fortificación» no describe el resultado R3.2: los vehículos son los alimentos portadores de la intervención; R3.2 presenta el efecto de los escenarios sobre la ingesta aparente inadecuada de nutrientes. Los vehículos se describen en otros resultados, no son la unidad de resultado de R3.2.
- El mantenedor confirmó «nutrientes seleccionados» / “selected nutrients” como formulación genérica para las tablas del apéndice.

Texto aprobado para el título genérico de las tablas del apéndice:

**Español:** «Efecto de cada escenario en la ingesta aparente inadecuada de los nutrientes seleccionados, % y puntos porcentuales (IC 95 %).»

**English:** “Effect of each scenario on inadequate apparent intake of selected nutrients, % and percentage points (95% CI).”

La decisión se refiere al título genérico de la tabla que agrupa las instancias. No sustituye los títulos específicos de las figuras, que deben seguir identificando el nutriente correspondiente.

### 55.4 Dictamen y clasificación

- **Confirmado:** R3.2 se genera por instancia de nutriente y conserva un identificador común. La instancia se identifica en los títulos de las figuras y en la columna de las tablas del apéndice.
- **Confirmado:** no se observó ambigüedad adicional en las notas o referencias de las instancias revisadas.
- **Confirmado:** el constructor compartido reutiliza actualmente el mismo título dinámico para figura y tabla del apéndice.
- **Decisión editorial aprobada:** título genérico de las tablas del apéndice con «nutrientes seleccionados» / “selected nutrients”.
- **Pendiente para M3.5:** si se implementan cambios editoriales, separar el título específico de cada figura del título genérico de la tabla del apéndice mediante una solución común, bilingüe y compatible con adaptadores. Esta observación no autoriza por sí sola la modificación de recursos o plantillas.
- **Separado y no reabierto:** M3.3-19, ausencia visual de los IC 95 % de folato en la figura. La causa sigue No determinable según §§36–37.

M3.3-09 queda **resuelto analíticamente**. No se renumera R3.2. No se declara aceptado el informe ni validada científicamente la ejecución.

No se modificaron código, métodos, cálculos, API, contratos, adaptador, recursos lingüísticos, plantillas ni informes renderizados. No se ejecutaron R, tests o Quarto; no se accedió ni transfirió microdatos.


## 56. M3.3-10 — R4.1: etiquetas próximas a cero e intervalos de confianza (2026-12-19)

### 56.1 Objetivo, alcance y fuentes

Determinar si las observaciones de legibilidad de R4.1 tienen una explicación estructural en el constructor de la figura y separar las opciones editoriales de cualquier cambio de cálculo o de alcance.

Revisión estática de la rama `desarrollo-v0.1`, HEAD previo a esta actualización `cbb9719232646aae9e3493c8defe30fdb50a5125`:

- `inst/report/_scenarios.R::food_group_figure()`
- `inst/report/_figures.R::fig_interval()`
- `inst/report/_exhibits.R::save_figure()`
- Registro y hallazgos visuales anteriores de R4.1 en §§27 y 29.

No se re-renderizaron informes ni se ejecutaron R, tests o Quarto. No se accedió a microdatos.

### 56.2 Evidencia estructural

- `food_group_figure()` construye R4.1 llamando a `fig_interval(..., percent = TRUE)`.
- En `fig_interval()`, `geom_text()` centra la etiqueta en la coordenada horizontal del punto; `nudge_y = 0.3` solo desplaza verticalmente. No hay una alineación horizontal alternativa ni una expansión específica para etiquetas próximas a cero.
- Para `percent = TRUE`, el eje X se limita explícitamente a `c(0, 100)`. Por tanto, cuando el punto está muy cerca de cero, una etiqueta centrada puede extenderse más allá del límite izquierdo del panel y quedar recortada.
- La figura incluye los IC mediante `geom_linerange()` con `ci_low` y `ci_high`. El mismo eje 0–100 % y el ancho de salida de 7 pulgadas pueden hacer que intervalos estrechos sean difíciles de distinguir. La tabla de R4.1 conserva los valores e intervalos completos.
- `fig_interval()` es un helper compartido por otras figuras. Una modificación global para resolver un caso específico de R4.1 podría alterar resultados ajenos a este hallazgo.

### 56.3 Decisión editorial del mantenedor

El mantenedor aprueba los siguientes criterios para orientar cualquier revisión posterior:

1. **Conservar el eje 0–100 %.** No ampliar, truncar ni hacer zoom en la escala de R4.1 para aumentar visualmente los IC. La escala completa mantiene la referencia composicional de las contribuciones por grupos alimentarios y evita que una mejora de legibilidad distorsione la lectura del conjunto.
2. **No modificar ahora el constructor compartido `fig_interval()`.** El problema debe tratarse, si se decide hacerlo, en el contexto específico de R4.1; no se generaliza a otras figuras por analogía.
3. **Etiquetas próximas a cero:** una eventual solución debe actuar selectivamente sobre esas etiquetas (por ejemplo, una alineación horizontal específica), sin desplazar indiscriminadamente todas las etiquetas. Su diseño concreto queda para M3.5.
4. **Intervalos de confianza:** la tabla es la referencia para consultar los límites completos. La figura puede cumplir una función de resumen visual, pero su relación con la tabla debe quedar explícita para no sugerir que los IC son legibles en el gráfico cuando no lo son.

Esta decisión no cambia los valores, los intervalos, el estimador, la escala ni el contrato de R4.1. Tampoco autoriza una edición de la plantilla o del informe en esta etapa.

### 56.4 Clasificación y estado

- **Confirmado en código:** R4.1 usa el helper compartido con eje 0–100 %; las etiquetas se centran en el punto y no reciben desplazamiento horizontal; los IC se dibujan mediante `geom_linerange()`.
- **Documentado, no reproducido:** el recorte visible de algunas etiquetas y la escasa legibilidad de los IC observados en el HTML existente. La inspección estática explica un mecanismo compatible con el recorte, pero no constituye una nueva reproducción visual.
- **Confirmado en la estructura de presentación:** la tabla de R4.1 contiene los valores y los IC; la figura no sustituye esa referencia tabular.
- **No demostrado:** error en las contribuciones, en sus sumas o en los intervalos de confianza.
- **Decisión editorial aprobada:** mantener el eje 0–100 %, no modificar globalmente `fig_interval()` y hacer explícita la consulta de los IC en la tabla.
- **Pendiente para M3.5:** decidir si se implementa una solución específica y selectiva para las etiquetas próximas a cero y definir la remisión textual exacta entre figura y tabla.
- **Estado de M3.3-10:** resuelto analíticamente en cuanto a la causa estructural y los criterios editoriales; no implica implementación ni aceptación del informe.

No se modificaron código, cálculos, métodos, API, contratos, adaptador, recursos, plantillas ni informes renderizados. No se ejecutaron R, tests o Quarto; no se accedió ni transfirió microdatos.


## 57. M3.3-11 — RT2: decisión editorial aprobada (2026-12-19)

Tras revisar el recurso fuente `data-raw/presentation_standard.csv`, su documentación `man/ref_presentation_standard.Rd`, los términos bilingües y `inst/report/_scenarios.R::standard_table()`, el mantenedor aprobó la solución editorial siguiente:

1. Sustituir el encabezado español «Valor (%)» por «Valor» y el inglés “Value (%)” por “Value”.
2. Precisar en la descripción de cada criterio la naturaleza/unidad del valor correspondiente.
3. Añadir una nota explicativa bilingüe que indique que los valores no comparten una unidad: nivel de confianza y anchuras absolutas en escala de proporción (0–1); 0,05 y 0,30 equivalen a 5 y 30 puntos porcentuales; tamaños muestrales como recuentos; anchura relativa como razón (1,30 = 130 %); y el último criterio en grados de libertad.

**Base confirmada:** los siete valores actuales son 0,95; 30; 30; 0,05; 0,30; 1,30 y 8. El recurso y la documentación distinguen proporciones, razón y grados de libertad; los criterios de tamaño muestral son recuentos. El constructor transmite `value` sin transformación y la tabla no dispone de una columna de unidad. Por tanto, el encabezado porcentual es objetivamente inadecuado.

**Límites de la decisión:** conservar sin cambios los siete valores, los criterios sustantivos, las fuentes y las referencias. No añadir una columna nueva ni modificar el contrato de presentación. No convertir los valores a porcentajes ni alterar umbrales o métodos.

**Clasificación:**
- **Confirmado:** encabezado inadecuado; heterogeneidad de las siete magnitudes; origen del encabezado en los términos bilingües y ruta del constructor.
- **Documentado:** escalas y significado de los valores en el CSV de referencia y su manual.
- **Decisión editorial aprobada:** encabezado genérico, descripciones específicas por criterio y nota bilingüe explicativa.
- **Pendiente:** implementación y verificación de la presentación resultante.
- **No realizado:** no se modificaron recursos, plantillas, constructor, informes ni valores. Esta aprobación editorial no sustituye la autorización específica de implementación.

La referencia NCHS de Parker et al. (2017) se conserva. No se ejecutaron R, tests o Quarto ni se accedió o transfirió microdatos.


## 58. M3.3 — Revisión estructural/editorial de readiness en inglés (ejemplo sintético) (2026-12-19)

**Artefactos revisados:** `readiness(3).html` (HTML en inglés, actualizado el 2026-12-19) y, únicamente para paridad estructural/terminológica, `readiness(2).html` (HTML en español, actualizado el 2026-12-19). Se inspeccionó el HTML existente; no se renderizó de nuevo. La revisión no compara cifras del ejemplo inglés con ENGIH ni valida numéricamente el contenido.

### 58.1 Estructura y paridad bilingüe

- **Confirmado:** ambos informes contienen las mismas ocho secciones numeradas —veredicto, variables, cantidad/calidad, escalera de vinculación, cola de trabajo, regla de parada, plausibilidad energética y decisiones— y un apéndice. La secuencia principal de exhibits D1–D10 es estructuralmente paralela.
- **Confirmado:** las tablas conservan encabezados y funciones equivalentes en ambos idiomas. Las diferencias de columnas y valores asociadas a la disponibilidad de datos del ejemplo no se interpretan como defectos de traducción ni se comparan numéricamente.
- **Pendiente de armonización terminológica:** el dominio interno `area` aparece como “Area” en inglés y «Zona» en español. La correspondencia puede ser válida para el vocabulario del proyecto, pero debe contrastarse con el glosario/convención aprobada antes de cerrar la paridad semántica; esta inspección no basta para declarar error.
- **Confirmado:** el título inglés es “Data readiness report”; el cuerpo no presenta en su encabezado una identificación prominente de “synthetic example”. El apéndice sí identifica como inventados los factores de conversión y la tabla de composición de `hces_example`. **No determinable solo a partir del HTML:** si todos los registros de encuesta del ejemplo están inequívocamente identificados como sintéticos en otra fuente/artefacto. La transparencia de los datos de demostración debe quedar clara al lector del informe, no solo en los recursos auxiliares.

### 58.2 Hallazgos de contenido e interpretación

1. **Ambigüedad editorial en D2 — variables opcionales y AFE.** Las variables `age_months`, `meals_home_share` y `weight_kg` aparecen ausentes, como opcionales, y con “adult female equivalents” en la columna “Needed by”. A la vez, D3 informa 1.928 hogares con estimación de AFE (96,4 %) y D9 presenta resultados por equivalente de mujer adulta. No se demuestra una contradicción de cálculo: el texto no aclara si esas variables son refinamientos opcionales, vías alternativas o requisitos para subcomponentes concretos. **Confirmado:** la ambigüedad existe en la presentación. **Pendiente:** precisar qué función cumplen y qué cambia cuando faltan, sin alterar cálculos.

2. **D9/D10 — justificación del rango y de la exclusión energética.** El informe muestra el rango plausible 500–6.000 kcal por equivalente de mujer adulta y registra en D10 que los hogares fuera del rango quedan excluidos de los resultados. La explicación menciona errores de registro, compras almacenadas y alimentos regalados, pero no aporta en el propio informe una referencia o justificación explícita para los límites ni desarrolla suficientemente el efecto del filtro sobre la población/denominadores de resultados. **Confirmado:** los límites y la decisión de exclusión se muestran; la justificación documental no queda trazada en el HTML. **Pendiente:** identificar el origen de los límites y explicar que el filtro es una elección analítica de esta aplicación y afecta la población de las estimaciones. No se cuestiona ni modifica el rango ni la decisión en esta revisión.

3. **D1/D3 — alcance del veredicto.** D1 declara que las secciones se soportan nacionalmente y en todos los dominios; D3 registra dominios con pocos hogares y marca el control correspondiente como cumplido. La tabla muestra el porcentaje de categorías afectadas y el umbral, por lo que no se confirma contradicción interna. **Confirmado:** el informe presenta el veredicto y el control de celdas pequeñas. **Pendiente:** comprobar que una nota explique al lector qué significa “supported” y cómo interpretar el control de dominios pequeños, especialmente antes de aplicar el informe a encuestas reales.

4. **Visualización.** El HTML contiene las figuras D6 y D9 incrustadas como imágenes. La inspección disponible permitió confirmar presencia, títulos y texto explicativo, pero no evaluar de forma fiable la legibilidad visual de los píxeles/etiquetas en esta sesión. **Pendiente:** revisión visual de las figuras en el artefacto HTML por el mantenedor; no se solicita un nuevo render.

### 58.3 Clasificación y límites

- **Confirmado:** estructura de ocho secciones y apéndice; exhibits principales paralelos; variables opcionales de AFE ausentes con descripción ambigua; rango 500–6.000 y elección de exclusión documentados en D9/D10; las dos figuras están presentes.
- **Documentado, no verificado:** la revisión es de estructura, texto y tablas HTML; no constituye validación de los datos sintéticos, cálculos, estimadores, IC, diseño muestral ni comportamiento del paquete.
- **Pendiente:** aclaración de la columna “Needed by”; trazabilidad y explicación del rango/filtro energético; identificación prominente del carácter sintético; confirmación de la equivalencia terminológica “Area”/«Zona»; revisión visual de D6 y D9.
- **No determinable:** si el conjunto completo de registros del ejemplo queda identificado como sintético fuera de las notas parciales del apéndice; calidad visual efectiva de las figuras en pantalla; validez externa de los límites energéticos.
- **No realizado:** no se compararon cifras con ENGIH; no se accedió a microdatos; no se ejecutaron R, tests o Quarto; no se modificaron código, recursos, plantillas ni informes.

La siguiente revisión dentro de M3.3 es el HTML inglés de resultados del ejemplo sintético, siguiendo el charter. No reabrir RT2 ni implementar los puntos pendientes sin decisión y autorización específicas.

## 59. M3.3 — revisión estructural/editorial del informe inglés de resultados (ejemplo sintético) (2026-12-19)

**Artefacto:** results(3).html, HTML actualizado el 2026-12-19, con lang="en" y título “Fortification of staple foods: results”. Se revisó el texto, los encabezados, las leyendas y la estructura de tablas del artefacto existente. No se volvió a renderizar.

### 59.1 Estructura y alcance

- **Confirmado:** el informe presenta “Main findings”, cuatro secciones numeradas (cobertura de vehículos; ingesta aparente inadecuada; escenarios de fortificación; contribución por grupo alimentario), “Technical note” y “Appendix of tables”.
- **Confirmado:** se identificaron 21 leyendas de figuras y 25 leyendas de tablas en el HTML: una tabla de escenarios, tres tablas de nota técnica y 21 tablas de apéndice. Los identificadores principales R0–R4 y RT1–RT3 están presentes. Las repeticiones por nutriente o dominio responden a las instancias que contiene este ejemplo; no se comparan sus cantidades ni sus cifras con ENGIH.
- **Confirmado:** el informe contiene la cautela de que la ingesta es aparente, no usual, y que las estimaciones sirven para comparar escenarios sobre los mismos datos, no para estimar prevalencia de inadecuación. La explicación remite a las fuentes IOM citadas.
- **Confirmado:** la nota técnica declara que 33 de 1.928 hogares con energía aparente estimada, fuera del rango de 500–6.000 kcal por EMA y día, se excluyen de todas las estimaciones pero permanecen en el diseño de encuesta. El total general mostrado es 1.895; la resta 1.928 − 33 coincide con ese total. Esto es coherencia aritmética interna de lo impreso, no reproducción de los datos ni validación del filtro.
- **Confirmado:** la tabla de escenarios y la nota técnica contienen varias marcas “Invented for the example”. Sin embargo, el título y el encabezado inicial del informe no identifican de forma prominente que el conjunto sea un ejemplo sintético. La procedencia se comunica parcialmente en tablas auxiliares, no mediante una advertencia general visible al inicio. Este hallazgo complementa la observación equivalente de readiness en §58; no demuestra que falte la procedencia en otros artefactos.
- **No se interpreta como defecto:** “Expenditure quintile” aparece en este ejemplo inglés. D-011 regula la interpretación y etiqueta del campo ENGIH no resuelto; no debe extenderse automáticamente a la variable distinta del ejemplo sintético.

### 59.2 Interpretación y presentación

1. **R3.2 — comparación emparejada:** las leyendas explican que el panel izquierdo distingue el escenario de comparación (punto hueco) del escenario evaluado (punto lleno), y que el panel derecho muestra la diferencia emparejada en puntos porcentuales con su IC del 95 %. La cautela de ingesta aparente acompaña estas figuras. **Confirmado en el texto:** la naturaleza emparejada y la unidad de la diferencia se explican; no se verificaron estimaciones ni intervalos.
2. **R3.3 — ausencia de eventos sobre UL:** el texto indica que no se observaron hogares por encima del UL para zinc en los escenarios y comunica el límite superior del IC del 95 % (0,19 %). La redacción evita presentar el cero observado como certeza de riesgo nulo. **Documentado, no verificado:** no se reprodujeron el estimador ni el intervalo.
3. **R3.4 — cumplimiento fijado en 1:** el texto explicativo aclara que la columna “At compliance 1” representa los mismos niveles con todos los valores de cumplimiento fijados en 1 y que funciona como cota superior bajo los dos modelos descritos. El encabezado visible “At compliance 1 (%)” sigue siendo menos explícito que la explicación. Este es el hallazgo M3.3-14 ya registrado; no se reabre ni se propone una segunda solución en esta revisión.
4. **RT2 — estándar de presentación:** el HTML conserva el encabezado “Value (%)”. Es el hallazgo RT2 ya documentado en §57, cuya solución editorial fue aprobada, pero cuya implementación no está autorizada en esta etapa. Su persistencia en el HTML no constituye un hallazgo nuevo ni motivo para repetir el análisis.
5. **Nota técnica:** S1–S4 describen desviaciones y reglas de presentación, incluidos el tratamiento de estimaciones no proporcionales, el enfoque de probabilidad para hierro, la marca de revisión estadística y la presentación de proporciones con cero eventos. La presencia de estas explicaciones es **Confirmada**; no se verificó independientemente la adecuación estadística de cada regla.
6. **Figuras:** el HTML contiene las figuras incrustadas, pero esta revisión textual no evaluó visualmente la legibilidad efectiva de píxeles, etiquetas, escalas o intervalos. Esa comprobación permanece **Pendiente** y no justifica un nuevo render.

### 59.3 Clasificación y límites

- **Confirmado:** idioma y título del artefacto; estructura de secciones; presencia de 21 leyendas de figuras y 25 de tablas; cautela de ingesta aparente; explicación de la exclusión energética y coherencia aritmética de los totales mostrados; presencia de disclosures de ejemplo inventado en tablas auxiliares; explicaciones de R3.2, R3.3, R3.4 y S1–S4.
- **Documentado, no verificado:** valores, estimaciones, intervalos, denominadores efectivos, configuración y comportamiento numérico del ejemplo sintético. No se ejecutó el análisis que los produjo.
- **Pendiente:** advertencia general y prominente de que el informe es un ejemplo sintético; revisión visual de las figuras incrustadas; completar la revisión detallada de la presentación de las tablas donde una cuestión concreta lo requiera.
- **No determinable:** si la identificación del carácter sintético se hace suficientemente visible en una página de introducción o material externo no incluido en este HTML; calidad visual efectiva de las figuras sin inspección de sus imágenes.
- **No realizado:** no se compararon cifras con ENGIH ni con readiness; no se validaron cálculos, estimadores, IC o diseño muestral; no se ejecutaron R, tests, Quarto ni el pipeline ENGIH; no se accedió ni transfirió microdatos; no se modificaron código, datos, métodos, API, contratos, adaptador, recursos, plantillas o informes renderizados.

La revisión textual/estructural de results(3).html queda registrada como avance, no como aceptación del informe ni como cierre de M3.3. La siguiente fase debe completar la revisión visual/dirigida del HTML inglés de resultados y después consolidar conjuntamente los pendientes bilingües de readiness/results, sin repetir las observaciones ya resueltas ni iniciar implementaciones no autorizadas.

## 60. M3.3 — revisión visual del informe inglés de resultados y consolidación de pendientes bilingües (2026-12-19)

### 60.1 Alcance y evidencia inspeccionada

Se completó la inspección visual del HTML existente `results(3).html`, Library file ID `file_000000001a0481fd89288a64c3e06737`, versión 1, idioma inglés, título “Fortification of staple foods: results”. Se inspeccionaron las 21 imágenes PNG incrustadas, incluidos títulos, etiquetas, escalas y representación visible de intervalos. Se revisaron de forma dirigida las tablas R0, R1.2, R2.1 y R3.3 porque sus leyendas o figuras planteaban dudas concretas. La inspección fue del artefacto HTML aportado; no se volvió a renderizar.

### 60.2 Hallazgos visuales nuevos

1. **R0, R1.2 y R2.1 — intervalos anunciados, pero no distinguibles en las figuras.** Las leyendas de las tres figuras indican IC del 95 %, pero en las imágenes incrustadas no se distinguen barras/segmentos de intervalo. Las tablas correspondientes sí contienen IC no degenerados: por ejemplo, R0 presenta 79.4 % [77.6, 81.2] para hierro; R1.2 presenta 96.6 % [95.5, 97.5] y 99.9 % [99.6, 100.0]; R2.1 conserva los IC de los cuatro nutrientes. **Confirmado en la presentación del HTML:** la información de incertidumbre está tabulada, pero no es visible en esas figuras. **Tipo:** discrepancia editorial/visual entre leyenda, figura y tabla. **No demostrado:** que los IC estén ausentes de los cálculos o que exista un defecto del estimador. La causa de que no se vean en las imágenes no se determinó. **Pendiente para M3.5:** decidir si se deben mostrar los intervalos en las figuras o ajustar la leyenda/función de cada figura; no cambiar métodos ni cálculos por esta observación.

2. **R3.3 — etiquetas de estimaciones cero recortadas en el borde del panel.** En los paneles correspondientes a hierro, folato y vitamina A, varias etiquetas `0.0†` situadas junto al valor cero quedan parcialmente fuera del área visible. La tabla R3.3 conserva los valores `0.0†` y sus IC `[0.00, 0.19]`. **Confirmado en la presentación del HTML:** el recorte de etiquetas es visible; la tabla permite recuperar el valor y el intervalo. **Tipo:** problema editorial de colocación/recorte de etiquetas. **No demostrado:** error numérico, error del IC o ausencia de observaciones fuera del límite. **Pendiente para M3.5:** decidir un ajuste selectivo de etiquetas sin alterar valores, intervalos ni escala.

Las demás figuras inspeccionadas no dieron lugar a un hallazgo visual nuevo que justifique abrir otra incidencia en esta revisión. La inspección no reabre M3.3-10/R4.1, M3.3-14/R3.4, RT2 ni M3.3-19/R3.2 folato; se conservan sus estados y límites previos.

### 60.3 Revisión dirigida de tablas

- **R0:** se contrastó la figura con la tabla; los IC están presentes en la tabla y no se distinguen en la figura.
- **R1.2:** se confirmó la misma diferencia entre la leyenda de la figura y la disponibilidad tabular de IC.
- **R2.1:** se confirmó la misma diferencia para los cuatro nutrientes.
- **R3.3:** la tabla conserva los valores cero marcados con `†` y los límites superiores de IC; la dificultad detectada es de legibilidad de las etiquetas de la figura.
- No se detectó una duda tabular adicional que justifique ampliar la inspección de las otras tablas. No se validaron numéricamente los resultados sintéticos ni se compararon con ENGIH o con readiness.

### 60.4 Consolidación bilingüe: qué queda en M3.3 y qué debe pasar a M3.5

La lectura conjunta de §§29–31 y §§58–60 permite separar la terminación de la revisión de la decisión/implementación editorial:

| Asunto | Estado tras esta revisión | Destino recomendado |
|---|---|---|
| Revisión textual/estructural de readiness inglés (§58) y results inglés (§59) | Confirmada como realizada; no repetir. | Cerrable como inspección documental. |
| Revisión visual de results inglés (21 figuras) y tablas R0, R1.2, R2.1 y R3.3 | Confirmada como realizada; dos hallazgos visuales nuevos en §60.2. | Cerrable como inspección visual; deliberación/posible edición en M3.5. |
| Revisión visual de readiness inglés D6 y D9 | Sigue pendiente; §58 solo confirmó presencia, no legibilidad visual efectiva. | Permanece en M3.3; no declarar completa la revisión visual bilingüe de ambos informes. |
| Identificación prominente del carácter sintético en readiness y results ingleses | Hallazgo compartido confirmado en §§58–59; la identificación parcial en tablas auxiliares no sustituye una advertencia general visible. | M3.5: decidir formulación, ubicación y alcance bilingüe. |
| Readiness D2: variables opcionales relacionadas con AFE | Ambigüedad editorial confirmada; no demuestra contradicción de cálculo. | M3.5: decidir aclaración sin cambiar requisitos ni cálculos. |
| Readiness D9/D10: origen del rango energético y efecto de la exclusión | Falta trazabilidad/explicación suficiente en el HTML; no se cuestiona el rango ni se propone cambiarlo. | M3.5: decidir documentación de fuente, carácter de elección analítica y efecto sobre población/denominadores. |
| Readiness D1/D3: significado de “supported” y control de dominios pequeños | Presentación observada; explicación para el lector pendiente. | M3.5: deliberación editorial; no inferir defecto del control. |
| Readiness “Area” / results “Area” frente a «Zona» | Equivalencia semántica no resuelta por la inspección HTML. | M3.5: contrastar con glosario/convención aprobada antes de cambiar recursos. |
| Results R0, R1.2 y R2.1: IC no visibles pese a anunciarse en la leyenda | Discrepancia visual confirmada; IC disponibles en tablas. | M3.5: decisión editorial específica por figura. |
| Results R3.3: etiquetas cero recortadas | Problema visual confirmado; tabla conserva valores e IC. | M3.5: decisión editorial selectiva. |
| Hallazgos M3.3-01 a M3.3-18 de la matriz §29 y decisiones §§41–57 | Se mantienen con sus estados históricos; las aprobaciones editoriales no equivalen a autorización de implementación. | M3.5: consolidar especificaciones y obtener autorización específica antes de editar recursos/plantillas/informes. No reabrir hallazgos resueltos. |
| M3.3-19, IC de folato en R3.2 | Sigue pendiente de evidencia agregada segura ya existente; no ejecutar pipeline ni solicitar microdatos. | Mantener como pendiente acotado; solo reconsiderar si aparece la salida agregada prevista en §29. |
| Renderizado inglés/español de una misma ejecución | No disponible en esta revisión; D-014 lo mantiene como comprobación de publicación. | Verificación futura de publicación; no exigir una pareja ENGIH inglesa inexistente para cerrar M3.3. |

**Conclusión de estado:** la revisión visual de results inglés puede darse por completada. No puede afirmarse todavía que toda la revisión visual de los dos informes ingleses esté completa, porque readiness D6/D9 permanece sin inspección de píxeles. Por tanto, M3.3 no se declara cerrado en este checkpoint. Tras completar esa comprobación pendiente, el mantenedor podrá decidir si cierra M3.3 con las limitaciones documentadas y transfiere a M3.5 las decisiones/implementaciones editoriales listadas arriba.

### 60.5 Límites y acciones no realizadas

No se compararon cifras con ENGIH ni con readiness; no se validaron numéricamente los datos sintéticos, estimadores, intervalos o diseño muestral; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos. No se modificaron HTML, código, datos, métodos, API, contratos, adaptador, recursos, plantillas o informes renderizados. No se implementó ninguna decisión editorial previamente aprobada. La revisión editorial no constituye aceptación del informe ni validación científica externa.



## 61. M3.3 — inspección visual de readiness inglés D6/D9 (2026-12-19)

### 61.1 Artefacto y alcance

Se inspeccionó visualmente el HTML existente `readiness(3).html`, Library file ID `file_000000000d3881fdba6d4d0c080ee22d`, versión 1, idioma inglés, título “Data readiness report”. La inspección se limitó a las figuras D6 y D9, que §58 había identificado como pendientes de evaluación visual. Se extrajeron y visualizaron las imágenes PNG incrustadas en el HTML; no se re-renderizó el informe.

### 61.2 Figura D6 — curva acumulada de vinculación

- **Confirmado visualmente:** las dos series (gramos y gasto) se distinguen mediante colores y marcadores diferentes; la leyenda identifica ambas medidas. Los ejes, las etiquetas y la línea horizontal discontinua del 90 % son legibles. La curva muestra la concentración de los valores cerca del 100 %, sin que ello impida distinguir su progresión.
- **Interpretación limitada:** la proximidad al techo de la escala reduce el espacio visual entre puntos, pero la figura conserva la referencia del 90 % y permite leer el comportamiento general. No se identifica un defecto de recorte, solapamiento o ilegibilidad que requiera una incidencia nueva.
- **No se infiere:** la inspección visual no valida los porcentajes, el orden de resolución, el umbral configurado ni la adecuación del criterio de priorización; esos aspectos tienen evidencia y límites propios en §§9–10 y §51.

### 61.3 Figura D9 — plausibilidad energética

- **Confirmado visualmente:** el histograma, los límites discontinuos del rango 500–6.000 kcal y la línea vertical continua de referencia energética son distinguibles. Los ejes y las unidades se leen correctamente; no se observan recortes ni solapamientos relevantes.
- **Confirmado en la presentación:** el pie que acompaña la figura informa que nueve hogares por encima de 6.000 kcal no se muestran y que los 33 hogares fuera del rango plausible se excluyen del informe de resultados según la decisión registrada en D10.
- **Límite:** la legibilidad de la figura no demuestra que el rango esté científicamente justificado, que la exclusión sea adecuada ni que los valores/estimaciones se hayan reproducido. La trazabilidad del rango y el efecto de la exclusión siguen siendo asuntos editoriales documentados en §58 y destinados a la deliberación de M3.5; no se altera la decisión ni el filtro.

### 61.4 Clasificación y cierre de la inspección

- **Confirmado:** la inspección visual de D6 y D9 en el HTML inglés de readiness está completada; ambas figuras son legibles en el artefacto revisado y no se detectó un defecto visual nuevo que justifique abrir otra incidencia.
- **Documentado, no verificado:** los valores, porcentajes, intervalos, configuración y resultados que acompañan las figuras; no se reprodujeron.
- **Pendiente:** decisión del mantenedor sobre el cierre global de M3.3 con las limitaciones ya documentadas y el traslado de las deliberaciones/implementaciones editoriales a M3.5. M3.3-19 (IC de folato de R3.2) conserva su condición acotada: solo reconsiderar si aparece una salida agregada segura ya existente; no ejecutar el pipeline ni solicitar microdatos.
- **No determinable:** validez externa de los límites energéticos y efecto de cualquier exclusión sobre los resultados reales, dentro de esta inspección visual.
- **No realizado:** no se compararon cifras con ENGIH ni con results; no se validaron cálculos, estimadores, IC o diseño muestral; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; no se modificaron HTML, código, datos, métodos, API, contratos, adaptador, recursos, plantillas o informes renderizados.

**Conclusión:** queda completada la inspección visual de los dos informes ingleses en el alcance de M3.3: results (§60) y readiness (esta sección). Esto permite someter al mantenedor una decisión explícita de cierre de M3.3 con limitaciones, pero no equivale por sí solo a aceptar los informes ni a autorizar la implementación de cambios editoriales.

## 62. M3.5 — matriz preliminar de decisiones editoriales (2026-12-19)

### 62.1 Alcance y regla de lectura

Esta matriz convierte los hallazgos de §§29–31 y 58–61 en recomendaciones para deliberación. No añade hallazgos técnicos ni autoriza cambios.

- **Conservar:** mantener contenido/presentación actual.
- **Revisar:** existe una mejora editorial respaldada que debe someterse a decisión.
- **Diferir:** no cambiar ahora por falta de evidencia, dependencia o porque corresponde a una fase posterior.

Las aprobaciones editoriales previas respaldan orientaciones de texto/presentación, pero no autorizan por sí solas a editar recursos, plantillas o informes. M3.4 debe completarse antes de cualquier implementación y cada cambio requiere autorización específica. No se autorizan cambios de métodos, cálculos, API, contratos, adaptador o core.

### 62.2 Matriz de decisiones

| ID/tema | Artefacto | Evidencia | Recomendación | Impacto/justificación | Dependencias y autorización |
|---|---|---|---|---|---|
| M3.3-01 — bases y etapas | Readiness D4 | Denominadores/reglas confirmados en código; cifras HTML no reproducidas (§50). | **Revisar** | Distinguir bases de «Registros (%)» y «Gramos (%)» y las dos exclusiones. | Texto aprobado (§50.5); autorización específica para recursos/plantillas y verificación. No cambiar filtros ni recuentos. |
| M3.3-02 — cola acumulada | Readiness D5/D6 | Semántica, fórmula y orden confirmados en core; cifras no reproducidas (§51). | **Revisar** | Aclarar acumulación, denominadores, códigos de unidad y prioridad. | No reordenar/eliminar filas. Autorización específica de edición/verificación. |
| M3.3-03 — mínimo configurado | Readiness D7 | min_linked_share = 0 es configuración, no estándar de calidad (§52). | **Revisar** | Incorporar aclaración aprobada (§53). | No proponer otro umbral. Autorización específica de implementación. |
| M3.3-04 — marcas e IC redondeados | Readiness D8 | Regla de redondeo y marca previa confirmadas; límites internos no determinables (§33). | **Revisar** | Explicar que la marca usa límites sin redondear. | No inferir límites ni cambiar estimador/IC. Texto aprobado (§43); autorización específica. |
| M3.3-05 — porcentaje ponderado y n | Readiness D9 | Diferencia entre 8,7 % ponderado y 790 hogares no ponderados documentada (§34). | **Revisar** | Incorporar aclaración aprobada (§46). | No recalcular ni confundir n con porcentaje. Autorización específica. |
| M3.3-06 — quintil ENGIH | Readiness/results D8, D10, DA1, R1–R3 | Contradicción con D-011 confirmada (§40.1). | **Revisar** | Etiqueta neutral «Quintil suministrado por la encuesta» / “Survey-provided quintile”. | D-007/D-011: no reinterpretar ni recalcular. Solo adaptador ENGIH. Decisión terminológica aprobada; autorización de edición/verificación pendiente. |
| M3.3-07 — EMA/AFE | Results R1.3 | Ruta confirmada; causa de medianas 0 g no determinable (§§35, 48). | **Revisar** | Expandir EMA/AFE en primer uso visible, según texto aprobado. | No cambiar estimaciones, IC ni método. Autorización específica. |
| M3.3-08 — escala poco informativa | Results R1.4 | Eje 0–100 % para estimaciones 0,3–2,1 % confirmado (§47). | **Revisar** | Ajuste local aprobado: eje desde cero y máximo basado en extremo superior del IC más margen. | Solo R1.4 o casos equivalentes demostrados; no modificar globalmente fig_interval(). Autorización específica. |
| M3.3-09 — identificador repetido | Results R3.2 y apéndice | Repetición por nutriente confirmada; sin ambigüedad adicional (§55). | **Conservar** | Mantener identificador R3.2 y títulos específicos de figuras; título genérico aprobado solo para tablas de apéndice. | No reabrir como error de numeración. Cualquier edición requiere autorización específica. |
| M3.3-10 — R4.1, IC/etiquetas próximos a cero | Results R4.1 | Posible recorte y dificultad visual documentados; no defecto de cálculo demostrado (§29). | **Conservar** | Mantener eje 0–100 % y no cambiar el constructor compartido; tabla como referencia completa de IC. | Cualquier ajuste de etiqueta debe ser selectivo y específico. No sacrificar referencia de escala. |
| M3.3-11 — encabezado RT2 | Results RT2 | «Valor (%)» agrupa magnitudes heterogéneas (§32.1, §57). | **Revisar** | Encabezado «Valor» / “Value” y nota aprobada. | Conservar siete valores y referencias; no añadir columna ni alterar contrato. Autorización específica. |
| M3.3-12 — estado/evidencia D10 | Readiness D10 | Mezcla de opciones, supuestos y pendientes confirmada (§52). | **Revisar** | Incorporar título y nota bilingües aprobados (§53). | No añadir columna ni presentar evidencia documental como validación externa. Autorización específica. |
| M3.3-13 — “Composition rows” | Results, tabla de composición | Columna `composition_id` contiene identificadores como C08 (§§30.3, 38). | **Revisar — orientación aprobada** | Usar «Identificador de composición» / “Composition identifier”. | Decisión editorial aprobada en §44. Implementación pendiente; no autoriza editar recursos/plantillas ni re-renderizar. |
| M3.3-14 — “At compliance 1” | Results, escenarios | `compliance = 1` representa cumplimiento completo del vehículo fortificable (§39). | **Revisar — orientación aprobada** | Usar «Por encima del UL con cumplimiento del 100 % (%)» / “Above UL at 100% compliance (%)”. | Decisión editorial aprobada en §44. No cambiar valores ni función de cota superior. Implementación pendiente y requiere autorización específica. |
| M3.3-15 — frase energy_action | Readiness, nota energética | `energy_action` admite `keep` y `exclude`; el texto actual expone el identificador interno (§§30.3, 42). | **Revisar — orientación aprobada** | Usar la variante bilingüe aprobada en §42 según la configuración efectiva, sin exponer el identificador interno y remitiendo a D10. | Decisión editorial aprobada en §42. No convertir `exclude` en regla universal. Implementación pendiente y requiere autorización específica. |
| M3.3-16 — resultados no proporcionales | Results R1.3/R3.2 | Las formulaciones S1 y S3 y su fundamento ya fueron aprobados y documentados (§41). | **Conservar — orientación editorial aprobada** | Mantener S1 y S3 separadas: S1 delimita el alcance de NCHS y las salvaguardas para estimadores no proporcionales; S3 distingue estimaciones suprimidas de estimaciones señaladas para revisión. | La aprobación cubre las formulaciones editoriales, no su incorporación en recursos/plantillas ni re-renderizado. M3.4 y autorización específica siguen siendo requisitos de implementación. |
| M3.3-17 — cautela de ingesta aparente | Results R0/R2 | Presencia de advertencia confirmada (§30.3). | **Conservar** | Mantener que es ingesta aparente, no habitual, y no prevalencia de inadecuación usual. | D-010 y D-014; conservar equivalencia semántica bilingüe. |
| M3.3-18 — resultados pequeños | Readiness/results, cuando aplique | Formulación bilingüe aprobada (§49), no diagnóstico de resultados concretos. | **Conservar** | No inferir mala calidad/escasez por magnitud; describir limitaciones solo con evidencia específica. | No atribuir causas sin recuentos, IC u otra evidencia. |
| M3.3-19 — IC folato R3.2 | Results R3.2 | Discrepancia documentada; valores de capa y causa no determinables (§§36–37, 40.1). | **Diferir** | Esperar salida agregada preexistente y segura. | No ejecutar pipeline ni solicitar/transferir microdatos. |
| Disclosure de ejemplo sintético | Readiness/results de demostración sintéticos | Falta advertencia general prominente en los HTML de demostración inspeccionados (§§58–59). | **Revisar — orientación editorial aprobada** | Aplicar aviso bilingüe específico de datos sintéticos inmediatamente debajo del título de cada informe de demostración; no incorporarlo de forma fija a plantillas genéricas ni aplicarlo a informes de encuestas reales. | Alternativa C y texto aceptados en §68. No afirmar procedencia individual de cada registro ni automatizar detección sin señal explícita. Implementación y autorización específica siguen pendientes. |
| D2 — variables opcionales y AFE | Readiness D2/D3/D9 | “Needed by” ambiguo; el flujo inspeccionado documenta alternativas/condiciones y no demuestra contradicción de cálculo (§58.2, §69). | **Revisar — orientación editorial aprobada** | Incorporar nota bilingüe que explique las alternativas para edad mensual de lactantes y peso individual de adultos, y que `meals_home_share` solo se aplica si se activa explícitamente `meal_share` (no activado por el helper actual). | Orientación y propuesta inglesa aceptadas en §69. Falta formular el texto español equivalente y fijar ubicación. Conservar requisitos y comportamiento; no modificar `make_afe()`, `adult_equivalents()` ni contratos. Implementación requiere autorización específica. |
| D9/D10 — rango y exclusión energética | Readiness D9/D10; results | Procedencia heredada de ENGIH 2018 y efecto operativo documentados; no se identificó fuente publicada ni validación independiente en materiales inspeccionados (§70). | **Revisar — orientación editorial aprobada** | Usar como base el texto bilingüe de §70.5: elección específica de la aplicación, no umbral universal/validado; explicar la exclusión solo cuando `energy_action = exclude` sea la configuración efectiva. | Texto base aceptado en §70.5 y §70.7. Ubicación y división final entre D9/D10 pendientes. No cambiar límites, filtro, población, denominadores ni cálculos; implementación requiere autorización específica. |
| D1/D3 — “supported” y dominios pequeños | Readiness D1/D3 | Veredicto/control presentes; explicación al lector pendiente (§58.2). | **Revisar** | Explicar alcance de “supported” e interpretación del control. | No atribuir garantías no demostradas; cambio del criterio requiere aprobación metodológica. |
| “Area” / «Zona» | Readiness/results, ambos idiomas | Correspondencia observada; equivalencia semántica no resuelta (§§58, 60.4). | **Diferir** | Esperar glosario o confirmación del mantenedor. | D-014 requiere equivalencia semántica, no traducción literal. |
| IC no visibles R0/R1.2/R2.1 | Results, tres figuras | Leyendas anuncian IC 95 %; figuras no los distinguen; tablas sí conservan IC (§60.2–60.3). | **Revisar** | Decidir por figura entre mostrar IC o ajustar leyenda para describir lo visible. | Causa no determinada. No cambiar cálculos ni constructor global. Autorización tras M3.4. |
| Etiquetas cero recortadas R3.3 | Results R3.3 | Recorte visible; tabla conserva valores e IC (§60.2–60.3). | **Revisar** | Considerar colocación local más legible. | No alterar valores, IC, marcas ni escala. Autorización tras M3.4. |
| D6/D9, legibilidad visual | Readiness inglés | Inspección completada; ambas figuras legibles, sin defecto visual nuevo (§61). | **Conservar** | No abrir corrección innecesaria. | La legibilidad no valida cifras ni justificación del rango. |
| Paridad de una misma ejecución | Readiness/results bilingües | No hay render ENGIH inglés equivalente; D-014 establece gate de publicación (§31 y D-014). | **Diferir** | Mantener como verificación de publicación, no como re-render inmediato ni bloqueo de M3.3. | No comparar ejemplo sintético con ENGIH español. Decisión de publicación del mantenedor. |

### 62.3 Dependencias y salvaguardas transversales

1. M3.4 debe preceder a toda implementación: trabajar sobre copias, localizar la fuente, revisar diff y determinar si requiere re-render.
2. Aprobación editorial previa no equivale a permiso de escritura; cada cambio requiere autorización específica.
3. D-007/D-011: no atribuir semántica al quintil ENGIH; etiqueta neutral solo en el adaptador.
4. D-010: core genérico y survey-agnostic; cambios ENGIH permanecen en el adaptador.
5. D-013: distinguir inputs esenciales, de dominio y complementarios; no convertir ausencias parciales en bloqueo global ni alterar cálculos por inferencia.
6. D-014: conservar equivalencia semántica/estructural bilingüe; el render de una misma ejecución es gate de publicación.
7. D-012: M2.2 permanece pausada mientras siga abierta la consolidación de informes.
8. D-009: trabajar solo en desarrollo-v0.1; main permanece de solo lectura.

### 62.4 Clasificación y límites

- **Confirmado:** la matriz recoge los hallazgos de §§29–31 y 58–61 y separa recomendación de autorización.
- **Documentado, no verificado:** cifras y cálculos no reproducidos; esta matriz no añade validación numérica/científica.
- **Pendiente:** completar la reconciliación de estados de la matriz y deliberar solo los ítems aún abiertos; las orientaciones ya aceptadas no se vuelven a someter a aprobación. La implementación de cualquier cambio requiere autorización específica.
- **No determinable:** causa de IC no visibles en R0/R1.2/R2.1 y equivalencia semántica de “Area”/«Zona» sin glosario/evidencia.
- **No realizado:** no se modificaron código, métodos, cálculos, API, contratos, adaptador, recursos, plantillas ni informes; no se ejecutaron R, tests, Quarto o pipeline ENGIH; no se accedió ni transfirió microdatos; main no se modificó.

**Estado:** matriz preliminar para deliberación del mantenedor; no es aceptación de los informes ni orden de implementación.

## 63. M3.5 — decisiones del mantenedor: readiness D4–D9 (2026-12-19)

El mantenedor acepta las cinco recomendaciones provisionales de §62.2 como **orientación editorial**:

| Ítem | Orientación aceptada | Límite explícito |
|---|---|---|
| M3.3-01 — D4, bases y etapas | **Revisar** | Aclarar denominadores y etapas; no cambiar filtros, recuentos ni secuencia analítica. |
| M3.3-02 — D5/D6, cola acumulada | **Revisar** | Aclarar acumulación, denominadores, unidades y prioridad; no reordenar ni eliminar filas por inferencia. |
| M3.3-03 — D7, mínimo configurado | **Revisar** | Explicar que el cero es configuración, no estándar; no proponer otro umbral ni cambiar configuración. |
| M3.3-04 — D8, marcas e IC | **Revisar** | Explicar la evaluación con límites no redondeados; no cambiar estimador, IC ni regla. |
| M3.3-05 — D9, porcentaje ponderado y n | **Revisar** | Distinguir porcentaje ponderado y recuento no ponderado; no recalcular ni confundir sus significados. |

**Alcance de la aceptación:** se aprueba la orientación editorial de estos cinco ítems, no el texto final ni su ubicación exacta. No se autoriza editar fuentes, recursos, plantillas o informes, ni re-renderizar. M3.4 sigue siendo prerrequisito para cualquier implementación y cada cambio requerirá autorización específica.

**Evidencia:** respuesta explícita del mantenedor en la deliberación de M3.5: «SI», en respuesta a la pregunta que enumeró los cinco ítems y pidió aceptar sus orientaciones dejando pendiente la autorización de implementación.

**Clasificación:** decisión de orientación editorial confirmada; contenido exacto y ejecución pendientes. Las cifras que no fueron reproducidas permanecen documentadas, no verificadas. No se modifica la clasificación de evidencia de los hallazgos subyacentes.

Los demás ítems de §62.2 permanecen sin deliberar y conservan su estado preliminar.

## 64. M3.5 — decisiones del mantenedor: quintil y presentación de resultados (2026-12-19)

El mantenedor acepta las cinco recomendaciones presentadas para M3.3-06 a M3.3-10 como **orientación editorial**:

| Ítem | Orientación aceptada | Límites |
|---|---|---|
| M3.3-06 — quintil ENGIH | **Revisar** la denominación por «Quintil suministrado por la encuesta» / “Survey-provided quintile”. | Conservar valores y clasificación de origen; no recalcular ni reinterpretar. Cualquier cambio específico corresponde al adaptador ENGIH, no al core. |
| M3.3-07 — EMA/AFE, R1.3 | **Revisar** y desarrollar cada sigla en su primera aparición visible; después puede usarse la sigla. | No cambiar estimaciones, IC, método ni atribuir una causa a las medianas de 0 g. |
| M3.3-08 — escala R1.4 | **Revisar** con ajuste local: eje desde cero y límite superior basado en el extremo superior de los IC representados más un margen visual razonable. | No truncar el eje por encima de cero ni modificar globalmente `fig_interval()`; no alterar datos o IC. |
| M3.3-09 — identificador R3.2 | **Conservar** la numeración actual y los títulos específicos que distinguen nutrientes. | No renumerar por una repetición que no se ha demostrado ambigua. |
| M3.3-10 — presentación R4.1 | **Conservar** la escala 0–100 % y el constructor compartido. | Si se justifica una mejora de etiquetas, deberá ser local y selectiva; no alterar valores, IC, marcas ni escala. |

**Alcance de la aceptación:** se aprueban estas orientaciones editoriales, no el texto definitivo, los detalles finales de implementación ni la edición de archivos. No se autoriza modificar adaptador, fuentes, recursos, plantillas o informes, ni re-renderizar. M3.4 sigue siendo prerrequisito de implementación y cada cambio requerirá autorización específica.

**Evidencia:** aceptación explícita del mantenedor en la deliberación de M3.5: «Estoy de acuerdo con todas tus propuestas», en respuesta a la explicación y recomendación de los cinco ítems.

**Clasificación:** decisiones de orientación editorial confirmadas. La causa de las medianas de 0 g continúa No determinable; las cifras no reproducidas siguen Documentadas, no verificadas. La aceptación no modifica la clasificación de evidencia de los hallazgos originales.

Los ítems restantes de §62.2, así como los asuntos transversales no deliberados, conservan su estado preliminar.


## 65. M3.5 — reconciliación de decisiones editoriales M3.3-11 a M3.3-15 (2026-12-19)

La revisión de continuidad identificó que la matriz preliminar de §62.2 no reflejaba por completo decisiones editoriales ya aprobadas en secciones anteriores del mismo documento. Para evitar repetir deliberaciones o tratar decisiones aprobadas como pendientes, se reconcilian sus estados:

| Ítem | Decisión vigente | Registro de autoridad |
|---|---|---|
| M3.3-11 — RT2 | «Valor» / “Value”; descripciones específicas por criterio y nota bilingüe sobre la naturaleza/unidad de los siete valores. | §57 |
| M3.3-12 — D10 | Título «Decisiones, supuestos y fuentes pendientes de esta aplicación» / “Application decisions, assumptions and pending sources”, con nota introductoria bilingüe. | §53 |
| M3.3-13 — composition_id | «Identificador de composición» / “Composition identifier”. | §44 |
| M3.3-14 — above_ul_full | «Por encima del UL con cumplimiento del 100 % (%)» / “Above UL at 100% compliance (%)”. | §44 |
| M3.3-15 — energy_action | Frase bilingüe que describe la acción efectiva `exclude` o `keep` y remite a D10, sin exponer el identificador interno. | §42 |

**Diagnóstico documental:** las aprobaciones de §42, §44, §53 y §57 son decisiones editoriales explícitas del mantenedor. Las filas de M3.3-13 a M3.3-15 en la matriz §62.2 se encontraban desactualizadas al describir aprobación como pendiente; ahora se reflejan como orientaciones aprobadas. M3.3-11 y M3.3-12 ya estaban respaldados por §§57 y 53, respectivamente.

**Límite común:** ninguna de estas aprobaciones autoriza por sí sola la implementación. No se han editado recursos lingüísticos, plantillas, código, adaptador ni informes; no se ha autorizado re-renderizar. M3.4 continúa siendo prerrequisito de cualquier implementación y cada cambio requerirá autorización específica. Se conservan los valores, cálculos, contratos y semántica de las opciones.

**Clasificación:** decisiones editoriales previas **Confirmadas documentalmente**; implementación **Pendiente**; necesidad de una nueva aprobación de estas cinco orientaciones **No existe**, salvo que el mantenedor decida revisarlas expresamente.


## 66. M3.5 — reconciliación de M3.3-16 con la aprobación editorial previa (2026-12-19)

La continuidad de M3.5 confirmó que M3.3-16 ya estaba resuelto en su componente editorial: §41.1 contiene la formulación S1 para estimaciones no proporcionales y §41.2 contiene la formulación S3 para estimaciones señaladas para revisión. §41.3 documenta el fundamento y los límites; §41.4 declara expresamente resuelto el componente editorial. Por tanto, la clasificación preliminar «Diferir» de la fila M3.3-16 en §62.2 estaba desactualizada y no representaba una cuestión editorial aún pendiente.

El mantenedor aceptó la recomendación de reconciliar la matriz, sin reabrir el contenido aprobado. La fila de §62.2 se actualiza a **«Conservar — orientación editorial aprobada»**.

**Alcance de la decisión y fundamento:**

- **S1:** mantener separada la explicación de que NCHS (2017) se refiere a proporciones y no establece umbrales de amplitud de intervalos para medianas, diferencias pareadas y aportes de grupos de alimentos. Conservar la descripción de las salvaguardas HCESfort documentadas para esos estimadores, sin atribuirlas a NCHS.
- **S3:** mantener separada la distinción entre estimaciones suprimidas por considerarse no fiables y estimaciones señaladas para revisión estadística, cuya presentación depende de la configuración. Conservar la exigencia de explicar mediante nota el motivo de señalamiento o supresión.
- No fusionar S1 y S3: describen cuestiones distintas (alcance de criterios aplicables a estimadores y tratamiento de presentación de estimaciones señaladas). No añadir umbrales, garantías ni afirmaciones sobre revisión humana individual que no estén demostradas.

**Separación de autorizaciones:** esta reconciliación confirma la orientación editorial ya aprobada; no constituye autorización para editar recursos lingüísticos, plantillas, código, adaptador o informes, ni para re-renderizar. M3.4 continúa siendo prerrequisito de cualquier implementación y cada cambio requerirá autorización específica. No se cambia ningún método, cálculo, API, contrato ni comportamiento de supresión/señalamiento.

**Clasificación de evidencia:**

- **Confirmado:** las formulaciones bilingües y su aprobación editorial constan en §41; la matriz §62.2 contenía una clasificación desactualizada.
- **Documentado, no verificado:** las afirmaciones de §41 sobre comportamiento del core y la capa de presentación se conservan como evidencia documental de la revisión previa; esta reconciliación no vuelve a ejecutar ni verificar el código.
- **Pendiente:** implementación editorial, sujeta a M3.4 y autorización específica.
- **No determinable:** incidencia de intervalos ausentes/supresiones en cada informe y revisión humana individual de cada estimación señalada, según los límites ya indicados en §41.3.

**No realizado:** no se modificaron recursos, plantillas, código, cálculos, métodos, API, contratos, adaptador ni informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; no se modificó `main`.

**Siguiente paso:** continuar M3.5 con el siguiente ítem que permanezca realmente sin deliberar en §62.2, M3.3-17. No reabrir S1/S3 ni interpretar esta reconciliación como permiso de implementación.


## 67. M3.5 — verificación documental de la cautela sobre ingesta aparente (M3.3-17, 2026-12-19)

Se contrastó la fila M3.3-17 de §62.2 con las fuentes vigentes de los informes en la rama `desarrollo-v0.1`.

**Evidencia de fuente:**

- `inst/report/en/terms.csv:228` contiene la nota `usual_intake`: identifica explícitamente el resultado como *apparent intake, not usual intake*, describe la proporción de hogares cuyas adquisiciones quedan por debajo del requerimiento, aclara que el punto de corte y el enfoque probabilístico se definen sobre ingesta habitual y concluye que la cifra sirve para comparar escenarios sobre los mismos datos, no como prevalencia de inadecuación.
- `inst/report/es/terms.csv:228` contiene la formulación equivalente: «Ingesta aparente, no ingesta habitual», explica el punto de corte y el enfoque probabilístico definidos sobre ingesta habitual y aclara que la cifra permite comparar escenarios sobre los mismos datos, no estimar una prevalencia de inadecuación.
- `inst/report/_results.R:153–164` incorpora esa nota mediante `method_note()`; la función se utiliza en los resultados de riesgo pertinentes. Las fuentes Quarto identifican la sección de resultados de riesgo en `inst/report/en/results.qmd:71–75` y `inst/report/es/results.qmd:73–77`.

**Evaluación:** el texto vigente comunica los tres límites relevantes: ingesta aparente (no habitual), uso comparativo de los resultados y ausencia de interpretación como prevalencia de inadecuación. La referencia a que los métodos de punto de corte/enfoque probabilístico se definen sobre ingesta habitual aporta el fundamento interpretativo. Las formulaciones inglesa y española mantienen equivalencia semántica suficiente; no se identifica una ambigüedad material que justifique reescritura en esta revisión.

**Recomendación y estado:** **Conservar**, conforme a la decisión ya reflejada en M3.3-17 de §62.2. No se requiere una nueva decisión editorial ni se propone cambiar los textos. Esto no demuestra por sí solo que un HTML renderizado concreto corresponda al HEAD actual: la presencia en los HTML inspeccionados previamente consta en §30.3, mientras que esta comprobación confirma las fuentes actuales. La comprobación de un mismo análisis renderizado en ambos idiomas permanece sujeta al gate de publicación D-014.

**Clasificación:** contenido bilingüe en las fuentes y su conexión con los resultados de riesgo: **Confirmado** por inspección estática; presencia en los HTML revisados anteriormente: **Documentado** en §30.3, no vuelto a renderizar en esta tarea; equivalencia de una misma ejecución bilingüe: **Pendiente** del gate de publicación; necesidad de una corrección editorial adicional: **No identificada**.

**Límites:** no se modificaron fuentes, recursos, plantillas, informes, métodos, cálculos, API, contratos ni adaptador. No se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; `main` no se modificó.


## 68. M3.5 — disclosure de datos sintéticos en informes de demostración (2026-12-19)

El mantenedor acepta la **alternativa C** para el disclosure de ejemplo sintético de la matriz §62.2: el aviso debe ser visible y específico de los informes de demostración basados en datos sintéticos, sin incorporarlo de forma fija a las plantillas genéricas ni aplicarlo automáticamente a informes de encuestas reales.

**Texto editorial aceptado como propuesta de aviso:**

- **English:** “**Synthetic demonstration data.** This report is an illustrative example based on synthetic data. It does not describe an actual survey or population.”
- **Español:** “**Datos sintéticos de demostración.** Este informe es un ejemplo ilustrativo basado en datos sintéticos. No describe una encuesta ni una población reales.”

**Ubicación propuesta:** inmediatamente debajo del título de cada informe de demostración. La formulación española representa la versión equivalente para un caso demostrativo; esta decisión no propone añadirla a los informes ENGIH existentes.

**Fundamento y alcance:** la revisión de §§58–59 documentó que los HTML ingleses de demostración contienen algunas identificaciones parciales de elementos inventados para el ejemplo, pero carecen de una advertencia general prominente. Las fuentes Quarto genéricas no incluyen actualmente ese aviso. Una inserción estática en esas plantillas podría etiquetar falsamente futuras ejecuciones con datos reales. Por ello, la orientación aprobada limita el aviso a artefactos de demostración sintéticos identificados como tales.

**Límites:** la aceptación es editorial y no autoriza modificar archivos .qmd, recursos, plantillas, código, adaptador o informes ni re-renderizar. M3.4 sigue siendo prerrequisito de implementación y cada cambio requiere autorización específica. No se define en esta decisión ningún mecanismo automático de detección/procedencia; cualquier automatización futura necesitaría una señal explícita y verificable que distinga los datos sintéticos de los reales. No se afirma que cada registro de los ejemplos actuales tenga procedencia individual demostrada.

**Clasificación:** falta de aviso general prominente en los HTML ingleses revisados y ausencia del aviso en las fuentes Quarto inspeccionadas: **Confirmado** por la revisión documental previa (§§58–59 y fuentes citadas allí); orientación editorial y texto propuesto: **Confirmados** por aceptación explícita del mantenedor; identificación de procedencia de cada registro y mecanismo de selección del aviso: **No determinable** con la evidencia actual; implementación: **Pendiente** de M3.4 y autorización específica.

**No realizado:** no se modificaron plantillas, recursos, informes, código, métodos, cálculos, API, contratos ni adaptador; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; main no se modificó.


## 69. M3.5 — D2, variables opcionales y AFE (2026-12-19)

El mantenedor acepta la recomendación de **revisar D2 mediante una nota explicativa bilingüe**, conservando la estructura del inventario y los cálculos actuales. La aceptación es una orientación editorial; no autoriza todavía modificar fuentes, recursos, plantillas o informes.

### 69.1 Evidencia de flujo inspeccionada

Se contrastó la ambigüedad descrita en §58.2 con las fuentes actuales de la rama `desarrollo-v0.1`:

- `R/readiness-map.R`: `readiness_needs()` asigna `age_months`, `meals_home_share` y `weight_kg` a la categoría `adult_equivalents`; `needed_by()` devuelve esa categoría. La etiqueta de la columna es, por tanto, una categoría general del inventario y no especifica por sí sola la condición de uso de cada variable.
- `R/afe.R`: `adult_equivalents()` documenta el uso de edad en meses para el cálculo mensual de lactantes; permite usar una media anual cuando no se dispone de la edad mensual; utiliza el peso individual cuando está disponible y, en caso contrario, el peso por sexo suministrado en el argumento `weight_kg`. El argumento `meal_share` controla expresamente si se aplica `meals_home_share`.
- `R/afe-energy.R`: confirma que, si no se puede usar la edad mensual, el requerimiento del lactante se obtiene como media de los requerimientos mensuales del primer año por sexo; para adultos, el peso individual no ausente sustituye al peso de referencia por sexo.
- `inst/report/_inputs.R`: el helper `make_afe()` suministra pesos de referencia de 55 kg para mujeres y 65 kg para hombres, usa `infant_food_share = 1`, `pregnancy_kcal = 0` y `lactation_kcal = 0`; no pasa `meal_share`. Por tanto, el helper actual no activa la aplicación de `meals_home_share`.
- `inst/report/en/terms.csv` y `inst/report/es/terms.csv`: traducen la categoría `adult_equivalents` como “adult female equivalents” / «equivalentes de mujer adulta», sin detallar las condiciones anteriores.

### 69.2 Decisión editorial

La orientación aceptada es incorporar una nota breve que comunique que estas entradas son opcionales y que su ausencia no impide automáticamente estimar AFE; su función es condicional y varía por variable. La nota debe explicar que:

1. Si no está disponible la edad en meses de un lactante, el flujo puede usar la media de los requerimientos energéticos mensuales del primer año, por sexo.
2. Si no está disponible el peso individual de un adulto, se usa el peso de referencia por sexo suministrado en los inputs del informe.
3. La proporción de comidas consumidas en el hogar solo se aplica cuando se activa explícitamente `meal_share`; el helper actual `make_afe()` no pasa esa opción y no aplica actualmente esa proporción.

**Propuesta inglesa aceptada como orientación, pendiente de edición final:**

> **Optional inputs for adult female equivalents (AFE).** These variables may refine or condition the AFE calculation, but their absence does not automatically prevent AFE estimates. When infant age in months is unavailable, the calculation uses the mean monthly energy requirement for the first year of life. When individual adult weight is unavailable, sex-specific reference weights supplied in the report inputs are used. The share of meals consumed at home is applied only when explicitly enabled; it is not enabled by the current report helper.

La futura formulación española deberá conservar estos mismos matices; el texto final bilingüe y su ubicación exacta quedan pendientes de la fase de edición segura.

### 69.3 Límites y clasificación

- **Confirmado:** la categoría “Needed by” agrupa las variables bajo AFE, pero no expresa las condiciones individuales de uso; las alternativas de edad mensual y peso individual están documentadas en el flujo; el helper actual suministra pesos de referencia y no activa `meal_share`.
- **Documentado, no verificado:** esta revisión de fuentes no ejecutó el helper ni reprodujo numéricamente las estimaciones D3/D9; no valida cifras, estimadores, denominadores ni el comportamiento integral del informe.
- **Pendiente:** redactar y ubicar la nota final equivalente en ambos idiomas durante una implementación autorizada, después de M3.4.
- **No determinable:** efecto numérico que tendría habilitar `meal_share` en una ejecución concreta; no se evaluó ni se solicitó tal cambio.
- **No realizado:** no se modificaron código, cálculos, métodos, API, contratos, adaptador, fuentes Quarto, recursos, plantillas o informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se accedió ni transfirió microdatos; `main` no se modificó.




## 70. M3.5 — D9/D10, trazabilidad del rango y exclusión energética (2026-12-19)

### 70.1 Objetivo y alcance

Se recuperó la evidencia de §§58.2 y 61.3 y se contrastó con las fuentes actuales de configuración y flujo del informe en la rama `desarrollo-v0.1`. El objetivo es separar la procedencia documentada del rango 500–6.000 kcal por AFE/día, la justificación científica que no está trazada y el efecto operativo de la exclusión.

No se evaluaron nuevos límites ni se reprodujeron estimaciones. No se modificaron filtros, población, denominadores, cálculos, código, informes, plantillas, recursos o adaptadores.

### 70.2 Evidencia documental y técnica

1. **Procedencia declarada del rango.** En `inst/report/_inputs.R:107–112`, los comentarios que preceden a `energy_lower = 500` y `energy_upper = 6000` dicen que el análisis original ENGIH 2018 utilizó esos valores «without a published source» y solicitan justificar los valores propios en `decisions.csv`. El mismo archivo advierte al inicio que los valores suministrados son ejemplos de `hces_example`, no recomendaciones. Por tanto, la procedencia que puede sostenerse es la continuidad con una elección del análisis original ENGIH 2018; no una referencia científica publicada ni una recomendación universal de HCESfort.

2. **Naturaleza configurable.** `inst/report/_inputs.R` define los dos límites dentro de `choices`; `inst/report/_chain.R::check_choices()` exige que las opciones estén declaradas y valida `energy_action` como `keep` o `exclude`. La configuración de ejemplo selecciona `exclude`. Esto confirma que el rango y la acción son elecciones de la aplicación, no una regla universal inmutable del core.

3. **Efecto operativo de la exclusión.** En `inst/report/_chain.R`, cuando hay una variable energética, `flag_energy_plausibility()` clasifica los hogares según los límites configurados. Si `energy_action == "exclude"`, sus identificadores se incorporan a `excluded`. La función `drop_excluded()` retira esos hogares de los datos que recibe y registra la acción en el audit log como `energy_outside_plausible_range`. En `inst/report/_results.R`, esta función se aplica, entre otros recorridos, a la cobertura de vehículos y a los datos usados para riesgo. El comentario del helper indica que los hogares excluidos permanecen en el diseño de encuesta y quedan fuera de los dominios de estimación correspondientes.

4. **Comunicación en D9/D10.** Las fuentes bilingües `inst/report/en/terms.csv` y `inst/report/es/terms.csv` describen el rango como «plausible» y la acción aplicada a los hogares fuera de él. §58.2 ya había identificado que el HTML no trazaba la justificación del rango ni explicaba suficientemente su efecto sobre población/denominadores. §61.3 confirmó visualmente la legibilidad de D9 y la nota de exclusión, pero advirtió expresamente que la legibilidad no valida la justificación científica ni el filtro.

5. **Límite sobre denominadores.** La exclusión modifica la población disponible para las estimaciones a las que se aplica. No debe afirmarse que todos los resultados, nutrientes, dominios o tablas comparten automáticamente un único denominador posterior al filtro: la disponibilidad de valores y los requisitos de cada estimación pueden producir bases distintas. Esta revisión no reconstruye ni recalcula esos denominadores.

### 70.3 Qué explicación está respaldada

Puede afirmarse que el intervalo 500–6.000 kcal por AFE/día fue heredado de la elección utilizada en el análisis original ENGIH 2018, que el material de configuración declara no disponer de una fuente publicada y que, en la configuración de ejemplo, se excluyen los hogares que quedan fuera del rango de las estimaciones correspondientes, aunque permanecen en el diseño muestral.

No puede afirmarse que el intervalo sea un umbral científicamente validado, universalmente aceptado o respaldado por una referencia externa concreta. Tampoco puede concluirse que no exista ninguna publicación pertinente en el mundo: lo que falta es una fuente identificada y trazable en los materiales disponibles del proyecto. No se encontró una derivación independiente ni una validación externa del rango en las fuentes inspeccionadas.

### 70.4 Alternativas editoriales para deliberación

- **A — Transparencia de procedencia y límite epistemológico (recomendada).** Explicar que el rango se heredó del análisis original ENGIH 2018, que la documentación disponible no identifica una fuente publicada ni una validación independiente y que debe entenderse como una elección analítica específica de la aplicación, no como umbral universal. Añadir que la configuración `exclude` deja fuera de las estimaciones correspondientes a los hogares fuera del rango, aunque permanecen en el diseño muestral. Esta opción comunica lo que sí se sabe sin legitimar científicamente lo que no está demostrado.
- **B — Presentar el rango como criterio científico validado.** No recomendada: la evidencia inspeccionada no permite sostener esa afirmación ni atribuir una fuente.
- **C — Describir solo la operación del filtro, sin explicar su procedencia.** Es prudente en cuanto a las afirmaciones científicas, pero omite una información de trazabilidad disponible y deja al lector sin saber que el intervalo proviene de una elección anterior sin fuente publicada identificada.

### 70.5 Formulación bilingüe aprobada como base editorial (opción A; 2026-12-19)

**Español**

> El rango de 500–6.000 kcal por equivalente de mujer adulta y día se heredó de la elección utilizada en el análisis original ENGIH 2018. La documentación disponible no identifica una fuente publicada ni una validación independiente de estos límites; por tanto, deben interpretarse como una elección analítica específica de esta aplicación, no como umbrales universales o validados externamente. En esta aplicación, los hogares cuya ingesta aparente de energía queda fuera del rango se excluyen de las estimaciones correspondientes, pero permanecen en el diseño muestral.

**English**

> The range of 500–6,000 kcal per adult female equivalent per day was carried over from the choice used in the original ENGIH 2018 analysis. The available documentation does not identify a published source or independent validation for these cutoffs; they should therefore be understood as an application-specific analytical choice, not as universal or externally validated thresholds. In this application, households whose apparent energy intake falls outside the range are excluded from the corresponding estimates but remain in the survey design.

La formulación debe adaptarse a la función de D9 y D10 y a la configuración efectiva de cada ejecución. No debe quedar redactada como si `exclude` fuera una regla obligatoria para todas las aplicaciones. La ubicación y división final del texto entre D9 y D10 siguen pendientes. La aprobación de esta formulación es editorial: no autoriza modificar fuentes, recursos, plantillas, código o informes ni re-renderizar. La redacción final deberá ajustarse a la configuración efectiva de cada ejecución y evitar atribuir `exclude` a aplicaciones que no lo hayan configurado.

### 70.6 Clasificación y límites

- **Confirmado:** `inst/report/_inputs.R` declara que los valores 500 y 6.000 se usaron en el análisis original ENGIH 2018 sin fuente publicada identificada; la configuración de ejemplo usa `exclude`; `_chain.R` y `_results.R` muestran la ruta de clasificación, exclusión y registro de auditoría; los hogares excluidos permanecen en el diseño muestral.
- **Documentado, no verificado:** los recuentos y porcentajes históricos mostrados en los HTML de §§22, 58 y 61; no se reprodujeron en esta revisión.
- **Pendiente:** ubicación final y división del texto entre D9/D10; completar M3.4 y obtener autorización específica antes de cualquier implementación.
- **No determinable:** validez científica externa de los límites; existencia de publicaciones no incorporadas a los materiales inspeccionados; adecuación del rango para otras encuestas; denominadores efectivos de cada resultado concreto sin reproducir las estimaciones.
- **No realizado:** no se cambiaron límites, filtros, población, denominadores, cálculos, código, métodos, API, contratos, adaptador, recursos, plantillas ni informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.

**Estado:** análisis documental completado; orientación editorial y formulación bilingüe de la alternativa A aceptadas por el mantenedor el 2026-12-19. La aprobación no autoriza implementación.

### 70.7 Alcance de la aceptación

La aceptación comprende la orientación de transparencia de procedencia y el texto bilingüe de §70.5 como base para la futura edición. No fija todavía la ubicación exacta ni la distribución del contenido entre D9 y D10, no convierte los límites en una recomendación científica y no modifica la configuración de energía ni el comportamiento de exclusión. La opción `exclude` debe describirse solo cuando corresponda a la configuración efectiva de la aplicación.

### 70.8 Única próxima acción

Completar M3.4: enseñar y verificar el flujo seguro de edición local sobre copias, identificando fuentes `.qmd`, helpers, recursos y HTML generado, y distinguiendo edición directa de cambios que requieren re-renderizado. No implementar todavía los cambios editoriales aceptados; después de M3.4, definir su ubicación exacta y solicitar autorización específica.


## 71. Revisión crítica independiente de la etapa M3 (2026-12-19)

### 71.1 Alcance y criterio

Se realizó una segunda lectura crítica de la etapa M3 a partir de `ROADMAP.md`, `DECISIONS.md`, este documento, `docs/report-review-charter.md`, `docs/report-pipeline-map.md`, `DESCRIPTION` y `R/report-template.R`. El objetivo fue evaluar coherencia de decisiones, arquitectura, límites científicos, mantenibilidad y preparación para continuar hacia v0.1.0. Esta es una revisión crítica documental del estado del repositorio; no es una segunda evaluación humana/externa, una auditoría completa del código, una reproducción numérica ni validación científica externa.

### 71.2 Evaluación global

**Conclusión:** la dirección de diseño de M3 es coherente y debe conservarse. No se identificó evidencia que justifique una refactorización de la arquitectura de informes ni cambios metodológicos o de API durante esta etapa. Sin embargo, M3 no está cerrada como producto: quedan decisiones editoriales, prerrequisitos de edición segura e implementación/verificación pendientes.

Fortalezas:

- La separación entre core survey-agnostic y adaptadores específicos (D-006/D-010) protege la generalidad del paquete.
- La disponibilidad progresiva de variables (D-013) es apropiada para encuestas heterogéneas y evita bloquear resultados independientes sin justificación.
- La paridad bilingüe semántica/estructural (D-014) es un criterio de publicación más sólido que la traducción literal.
- La cautela sobre semántica no demostrada del quintil (D-007/D-011) y sobre ingesta aparente frente a ingesta usual preserva la honestidad interpretativa.
- La separación entre revisión editorial, autorización de implementación y verificación reduce el riesgo de cambios prematuros.
- El uso de copias locales antes de modificar plantillas es una salvaguarda adecuada para el mantenedor.

### 71.3 Riesgos y limitaciones que deben permanecer visibles

1. **Revisión no equivale a validación.** La inspección de HTML, recursos y constructores, junto con comprobaciones puntuales, no valida integralmente los estimadores ni reproduce los resultados ENGIH. Las cifras históricas no reproducidas deben permanecer como documentadas, no verificadas.
2. **Denominadores y poblaciones efectivas.** M3.2 identificó una diferencia entre el tratamiento de combinaciones hogar–vehículo en el análisis original y el core actual, pero no determinó la regla de elegibilidad/respuesta del cuestionario para R1. Esta limitación no demuestra un defecto ni valida el denominador original. M2.2 debe abordar contratos, llaves, joins, unidades, faltantes y audit log cuando se reanude.
3. **Ejecución independiente de informes.** Readiness y results vuelven a ejecutar `_inputs.R` y `_chain.R`. No es por sí mismo un defecto, pero requiere inputs y choices coherentes para que ambos informes representen el mismo análisis. No se recomienda introducir ahora objetos intermedios compartidos sin evidencia de un problema concreto.
4. **Niveles de personalización.** Editar inputs, etiquetas o decisiones de una copia no tiene el mismo riesgo que modificar helpers, constructores, `exhibits.csv` o la cadena compartida. M3.4 debe enseñar esa diferencia y no presentar todo archivo editable como punto de extensión igualmente seguro.
5. **Paridad bilingüe.** La correspondencia estructural y de recursos inspeccionada no demuestra equivalencia semántica completa ni equivalencia numérica de una misma ejecución. La verificación bilingüe de una misma configuración permanece como gate de publicación según D-014.
6. **Pruebas de informes.** Los tests basados en `knitr::knit()` no equivalen a un render Quarto completo; el test de render puede omitirse según el entorno. La existencia del test no prueba que el render se haya ejecutado en una validación concreta.
7. **Rango energético.** La orientación A aceptada en §70 es epistemológicamente prudente, pero no aporta validación científica al rango 500–6.000 kcal por AFE/día ni valida su idoneidad para otras encuestas.

### 71.4 Reconciliación documental necesaria

- La cabecera de `docs/report-review-charter.md` seguía mostrando M3.3 ACTIVE, en contradicción con el estado más reciente de `ROADMAP.md`. Se actualiza en este checkpoint para reflejar M3.0–M3.3 completadas con sus límites, M3.5 activa y M3.4 pendiente como prerrequisito de implementación.
- La matriz general de §62.2 no refleja todavía de forma uniforme las orientaciones editoriales aceptadas posteriormente para D2 (§69) y D9/D10 (§70). Debe reconciliarse cuando se complete la deliberación de M3.5, sin convertir aceptación editorial en autorización o verificación de implementación.
- La secuencia no debe interpretarse como contradicción entre roadmap y handoff: M3.5 sigue siendo la etapa activa de decisiones y cambios controlados, mientras M3.4 es el prerrequisito práctico que debe completarse antes de implementar. La siguiente acción inmediata registrada en el handoff es M3.4.

### 71.5 Recomendaciones independientes

1. Conservar la arquitectura actual y evitar refactorizaciones no justificadas.
2. Completar M3.4 sobre copias locales, sin editar plantillas activas ni procesar microdatos ENGIH.
3. Reconciliar la matriz de decisiones de M3.5 con las decisiones posteriores, manteniendo estados distintos para orientación aceptada, autorización, implementación y verificación.
4. Tras M3, reanudar M2.2 según D-012 y ROADMAP; no interpretar la revisión de informes como sustituto de la verificación del core.
5. Antes de v0.1.0, exigir evidencia trazable para contratos, comportamiento de faltantes/exclusiones, denominadores, estimadores, resultados numéricos independientes y render bilingüe de una misma ejecución cuando corresponda.
6. Mantener el alcance v0.1.0 genérico y survey-agnostic; los asuntos específicos de ENGIH deben permanecer en su adaptador o entregables separados.

Estas recomendaciones no crean nuevas decisiones metodológicas, arquitectónicas o de alcance. No autorizan cambios de código, métodos, API, contratos, adaptadores, recursos, plantillas ni informes.

### 71.6 Clasificación y estado

- **Confirmado:** la dirección de diseño descrita en 71.2 coincide con los principios aprobados en `DECISIONS.md`; la arquitectura documentada separa inputs/configuración, cadena compartida, informes, recursos lingüísticos y presentación; el estado del charter requería reconciliación.
- **Documentado, no verificado:** cifras históricas de HTML no reproducidas; afirmaciones de ejecuciones previas sin salida de validación disponible en esta revisión.
- **Pendiente:** completar M3.4; reconciliar la matriz M3.5; resolver/diferir explícitamente los asuntos abiertos; autorizar e implementar solo cambios concretos; verificar sus salidas.
- **No determinable:** validez científica externa de todos los procedimientos/umbrales; equivalencia numérica bilingüe de una misma ejecución no realizada; validez de denominadores R1 sin la evidencia de cuestionario necesaria; preparación integral para publicación.
- **No realizado:** no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; no se modificaron código, métodos, API, contratos, adaptadores, recursos, plantillas o informes; `main` no se modificó.

**Estado:** revisión crítica documental completada. M3 permanece abierta; esta evaluación no constituye aceptación final de los informes ni validación científica externa.

### 71.7 Única próxima acción

Completar M3.4 mediante un ejercicio de edición segura sobre una copia local controlada, una vez verificados rama y estado local; no implementar todavía los cambios editoriales aceptados.


## 72. Reconciliación de la matriz M3.5 tras las decisiones §§68–70 (2026-12-19)

Se actualizan en §62.2 las filas de disclosure sintético, D2 y D9/D10 para que reflejen las decisiones posteriores del mantenedor y no presenten como pendientes orientaciones ya aceptadas.

- **Disclosure de demostración (§68):** alternativa C, texto bilingüe y ubicación inmediatamente debajo del título de cada informe sintético aceptados. El aviso no se incorpora a plantillas genéricas ni se aplica a informes de encuestas reales. No se ha definido automatización de detección de procedencia.
- **D2, variables opcionales y AFE (§69):** orientación de nota bilingüe aceptada. La propuesta inglesa está documentada; la formulación española equivalente y la ubicación exacta siguen pendientes. No se altera el cálculo ni los contratos.
- **D9/D10, rango energético (§70):** alternativa A y formulación bilingüe aceptadas como base. La distribución final entre D9 y D10 sigue pendiente; la descripción de exclusión debe corresponder a la configuración efectiva, no presentarse como regla universal.

**Separación de estados:** estas aceptaciones son decisiones editoriales. No autorizan editar fuentes, recursos, plantillas o informes, ni re-renderizar. La implementación y su verificación siguen pendientes y requieren autorización específica. No se modifican métodos, cálculos, filtros, población, denominadores, API, contratos o adaptadores.

**Clasificación:** decisiones editoriales de §§68–70 — **Confirmadas** por los registros de aceptación; ubicación final de D2 y D9/D10 — **Pendiente**; procedencia individual de cada registro sintético y mecanismo automático para mostrar el aviso — **No determinable**; resultados numéricos históricos — **Documentados, no verificados**.

**No realizado:** no se modificaron código, métodos, cálculos, API, contratos, adaptadores, fuentes Quarto, recursos, plantillas o informes; no se ejecutaron R, tests, Quarto ni pipeline ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.


## 73. M3.5 — D1/D3, explicación del veredicto y dominios pequeños (2026-12-20)

### 73.1 Decisión y alcance

El mantenedor acepta la orientación editorial bilingüe propuesta para explicar el veredicto D1 y el control de dominios pequeños mostrado en D3. También acepta sustituir «No se permite» por «No habilitadas» en español. La implementación se limita a las fuentes de los informes de preparación y sus recursos lingüísticos; no cambia el comportamiento del core.

### 73.2 Evidencia técnica contrastada

- `R/readiness-verdict.R`: cada sección se habilita según sus insumos requeridos y los controles aplicables. Los controles que no tienen un resultado evaluable (`met = NA`) no se consideran fallidos por esta lógica; la redacción evita afirmar que todos los controles necesariamente se han demostrado cumplidos.
- `R/readiness-checks.R` y `R/readiness-domains.R`: `domain_cells` calcula la proporción de valores/categorías del dominio con menos de `min_n` hogares cuyo estado de ingesta es `estimated`; se cumple cuando la proporción es menor o igual que `max_small_cells`.
- `R/readiness-verdict.R::small_cells()` y `disable_small_cells()`: si el control no se cumple, se deshabilitan las filas del dominio afectado. Esto no deshabilita por sí solo la fila nacional ni las de otros dominios.
- `inst/report/_verdict.R`: las frases de resumen distinguen secciones habilitadas nacionalmente, dominios donde también pueden informarse y limitaciones por dominio.

### 73.3 Cambios implementados

- `inst/report/en/readiness.qmd` y `inst/report/es/readiness.qmd`: se añadió una explicación inmediatamente después de D1 sobre el significado operativo de que los datos permitan/habiliten una sección y la ausencia de garantía de calidad global, precisión o validez de cada estimación.
- En las mismas fuentes, después de D3, se añadió la explicación bilingüe del control de dominios pequeños, su umbral y su efecto limitado al dominio afectado.
- `inst/report/en/terms.csv`: `Not supported: {items}.` pasó a `Not enabled: {items}.`.
- `inst/report/es/terms.csv`: `No se permite: {items}.` pasó a `No habilitadas: {items}.`; el mensaje de estado completo también usa «habilitadas» para mantener la terminología coherente.

### 73.4 Verificación y límites

- **Confirmado:** las fuentes actuales del core sustentan el significado operativo descrito y el alcance local del control de dominios pequeños; los textos se incorporaron a las dos fuentes Quarto y a los dos recursos lingüísticos.
- **Pendiente:** renderizar y revisar las versiones inglesa y española con la misma configuración y datos sintéticos, comprobando ubicación, legibilidad, equivalencia semántica y frases D1. No re-renderizar informes ENGIH solo para duplicar una ejecución histórica.
- **No realizado:** no se modificaron métodos, cálculos, código del core, API, contratos, adaptadores, configuración, denominadores o filtros; no se ejecutaron R, tests ni Quarto; no se accedió ni transfirió microdatos; no se modificó `main`.

**Estado:** orientación editorial aceptada e implementada en fuentes; verificación de renderizado pendiente. M3.5 continúa ACTIVE.


## 74. M3.5 — verificación del render bilingüe de readiness D1/D3 (2026-12-20)

### 74.1 Ejecución y procedencia de los artefactos

El mantenedor aportó la salida completa del proceso R que instaló HCESfort en una biblioteca temporal, resolvió las plantillas desde esa instalación y renderizó las dos versiones de `readiness` con el mismo ejemplo sintético y configuración.

- HCESfort: `0.0.0.9000`; Quarto: `1.7.32`.
- Los hashes de `_inputs.R` y `_chain.R` coincidieron entre EN/ES: `19588f9d54e3debdeebc801019c0d62` y `0bf43c787eccd333fd3c26853d634d89`, respectivamente.
- Render inglés: código de salida 0.
- Render español: código de salida 0.
- Proceso R global: código de salida 0.
- Artefactos aportados: `readiness.html` inglés y español, generados en el directorio temporal informado por el mantenedor; no se incorporaron al repositorio.

### 74.2 Revisión estructural y semántica

Se inspeccionaron ambos HTML aportados:

- Ambos contienen ocho secciones de informe y once tablas.
- D1 conserva seis filas y cinco columnas; D3 conserva dieciocho filas y seis columnas; D3.1 conserva dos filas y ocho columnas.
- Los valores, umbrales, estados y estructura de D1/D3/D3.1 coinciden entre idiomas en los elementos revisados.
- La explicación de D1 delimita «habilitada» a la disponibilidad de insumos y al resultado de los controles aplicables; no lo presenta como garantía de calidad global, precisión o validez de cada estimación.
- La explicación de D3 define la proporción de categorías por debajo del mínimo y el límite de aceptación. El ejemplo de 16,7 % frente a un límite de 50 % es coherente con el estado mostrado. La consecuencia de un fallo queda limitada al dominio afectado.
- Las advertencias de D3.1 sobre valores nutricionales ausentes y su efecto en la ingesta permanecen presentes en ambas versiones.

### 74.3 Inspección visual del mantenedor

El mantenedor abrió las dos versiones y comunicó: «todo luce bien». Por tanto, la ubicación, legibilidad y presentación visual de D1/D3 quedan **confirmadas por inspección del mantenedor**. Esta confirmación se registra como evidencia aportada por el mantenedor; no se afirma que esta sesión haya inspeccionado directamente el navegador o sus capturas.

### 74.4 Clasificación y límites

- **Confirmado:** los dos renders terminaron con código 0 según la salida aportada; los hashes de los insumos compartidos coinciden; la revisión de los HTML confirma paridad estructural y numérica de los elementos D1/D3/D3.1 inspeccionados y equivalencia semántica de las explicaciones; el mantenedor confirma que la presentación visual es satisfactoria.
- **Documentado, no verificado:** los resultados ENGIH históricos y su validez científica; no forman parte de esta ejecución sintética.
- **Pendiente:** continuar M3.5 con el siguiente asunto editorial genuinamente no resuelto. La nota D2 sobre variables opcionales/AFE todavía necesita formulación española equivalente y ubicación; la explicación D9/D10 del rango energético todavía necesita ubicación y división final. Las orientaciones ya aceptadas no se vuelven a deliberar.
- **No determinable:** equivalencia numérica con los informes ENGIH reales; validez científica externa de los procedimientos o umbrales.
- **No realizado:** no se modificaron código, métodos, cálculos, API, contratos, adaptadores, configuración o datos; no se re-renderizaron informes ENGIH; no se solicitaron ni transfirieron microdatos; `main` no se modificó.

**Estado:** gate de verificación del cambio editorial D1/D3 — **CERRADO**. M3.5 continúa **ACTIVE**; este cierre no equivale a completar M3.5 ni a aceptar globalmente los informes.

### 74.5 Única próxima acción

Continuar M3.5 con D2: preparar la formulación española equivalente a la orientación inglesa ya aceptada en §69 y proponer una ubicación concreta en readiness, sin cambiar `make_afe()`, `adult_equivalents()`, cálculos, contratos ni recursos; presentar la propuesta al mantenedor antes de editar.


## 75. M3.5 — D2, nota bilingüe sobre variables opcionales y AFE (2026-12-20)

### 75.1 Implementación editorial autorizada

Tras la aceptación expresa del mantenedor, se incorporó la nota explicativa bilingüe inmediatamente después de D2 en:

- `inst/report/en/readiness.qmd`
- `inst/report/es/readiness.qmd`

La nota conserva el inventario D2 y los cálculos existentes. Explica las condiciones de uso de edad mensual del lactante, peso individual del adulto y proporción de comidas en el hogar; aclara que el helper actual no activa `meal_share`; y delimita que la ausencia de una entrada opcional no invalida por sí sola resultados independientes.

Para que la nota se muestre también cuando el informe no supera el veredicto de preparación, se separó la impresión de D2 del bloque que evalúa `ready` y ejecuta `knit_exit()`. La salida temprana permanece después de la nota y antes de D3. No se alteró su condición ni su mensaje.

### 75.2 Correspondencia semántica y alcance

- La versión inglesa y la española expresan los mismos cuatro puntos; la redacción española es idiomática y no una traducción literal.
- La explicación sobre edad mensual conserva la alternativa de usar el requerimiento energético mensual medio del primer año de vida, por sexo.
- La explicación sobre peso conserva el uso del peso de referencia específico por sexo suministrado en los inputs del informe cuando falta el peso individual.
- La proporción de comidas en el hogar se describe como condicional a la activación explícita de `meal_share`; no se presenta como aplicada por el helper actual.
- La nota no afirma que todas las variables sean obligatorias, que los faltantes se imputen, ni que se haya validado el efecto numérico de las alternativas.

### 75.3 Archivos y exclusiones

**Modificados:** únicamente las dos fuentes readiness QMD indicadas arriba.

**No modificados:** `make_afe()`, `adult_equivalents()`, `R/afe.R`, `R/afe-energy.R`, `inst/report/_inputs.R`, `inst/report/_chain.R`, recursos `terms.csv`, inventario/exhibits, métodos, cálculos, API, contratos, adaptadores, datos, plantillas compartidas y los informes ENGIH.

No se ejecutaron R, tests ni Quarto; no se generaron ni re-renderizaron informes. No se solicitaron, accedieron ni transfirieron microdatos. `main` no se modificó.

### 75.4 Clasificación y verificación pendiente

- **Confirmado:** las dos fuentes contienen la nota bilingüe después de D2; el bloque de salida temprana queda después de la nota y antes de D3; el cambio está limitado a las dos fuentes autorizadas.
- **Documentado, no verificado:** el comportamiento de las alternativas de edad/peso y la ausencia de activación de `meal_share` se sustentan en la inspección de fuentes registrada en §69; esta edición no vuelve a ejecutar esos flujos.
- **Pendiente:** renderizar readiness EN/ES con el mismo ejemplo sintético/configuración y revisar que la nota aparezca en ambos idiomas, también en el escenario no-ready, con ubicación, legibilidad y equivalencia semántica correctas. El mantenedor debe realizar la inspección visual. No repetir D1/D3 ni re-renderizar informes ENGIH.
- **No determinable:** efecto numérico de activar `meal_share`; equivalencia numérica con informes ENGIH reales; validez científica externa de las estimaciones.
- **No realizado:** no se cambiaron cálculos, métodos, API, contratos, adaptadores ni resultados; no se ejecutaron validaciones R/Quarto.

**Estado:** D2 — nota editorial implementada en las fuentes bilingües; gate de render y revisión pendiente. M3.5 permanece ACTIVE.
