# Guía para probar `hcesfort` en local con RStudio

Esta guía permite comprobar el estado de esta copia de trabajo **sin publicar
ni fusionar nada en `main`**. Ejecuta primero las pruebas del código y después
la documentación. Los comandos de comprobación no suben cambios a GitHub.

> **Alcance:** el ejemplo incluido es sintético. Que pase `R CMD check` o las
> pruebas no valida el método con datos reales ni sustituye la revisión
> científica y del diseño de encuesta. Usa datos reales solo con autorización
> y en un proyecto privado.

## 0. Preparar el entorno

1. Instala una versión de R compatible con `DESCRIPTION` (`R >= 4.1.0`) y
   RStudio Desktop.
2. Instala Quarto si vas a probar las plantillas de informes. Para compilar
   viñetas instala también las dependencias declaradas por el paquete.
3. Descarga o clona el repositorio y abre **`hcesfort.Rproj`** en RStudio, si
   existe; si no, usa **File > Open Project > Existing Directory** y elige la
   carpeta raíz que contiene `DESCRIPTION`.
4. En **Terminal** o consola, confirma que R está en la raíz del repositorio:

```r
getwd()
file.exists("DESCRIPTION")
read.dcf("DESCRIPTION", fields = c("Package", "Version"))
```

El segundo resultado debe ser `TRUE`. No cambies de rama para esta prueba; los
cambios se mantienen en la rama de trabajo actual.

## 1. Instalar herramientas de desarrollo

En la consola de RStudio, ejecuta:

```r
install.packages("devtools")
devtools::install_deps(dependencies = TRUE)
install.packages(c("roxygen2", "lintr"))
```

`install_deps()` instala las dependencias declaradas en `DESCRIPTION`, incluidas
las de desarrollo y compilación de viñetas. Instala además Quarto desde su instalador oficial. Comprueba desde R:

```r
R.version.string
Sys.which("quarto")
```

Si `Sys.which("quarto")` devuelve `""`, RStudio no encuentra Quarto. Cierra y
vuelve a abrir RStudio después de instalarlo, o configura su ruta antes de
renderizar. La compilación puede requerir herramientas del sistema indicadas
por las dependencias de R y Quarto.

## 2. Comprobar paquete y ejemplos de datos

En la consola:

```r
devtools::load_all()
library(hcesfort)
packageVersion("hcesfort")
class(hces_example)
names(hces_example)
```

`load_all()` carga la copia local para desarrollo; no instala ni modifica la
versión que tengas instalada desde otro origen. Si algo falla aquí, guarda el
mensaje completo y detente: primero hay que resolverlo antes de interpretar
fallos posteriores.

## 3. Ejecutar las pruebas automatizadas

Primero ejecuta la suite completa:

```r
devtools::test(reporter = "summary")
```

Comprueba que termina sin errores ni fallos. Después ejecuta la revisión de
estilo:

```r
lintr::lint_package()
```

Revisa cada aviso; no silencies hallazgos automáticamente. La suite y el linter
son comprobaciones de software, no validación metodológica.

## 4. Revisar y regenerar la ayuda de funciones

Los archivos en `man/` se generan desde comentarios roxygen en `R/`. Si se
editó esa documentación, ejecuta:

```r
devtools::document()
git diff --check
```

En RStudio inspecciona el panel **Git** y revisa los cambios en `man/`:
solo deberían reflejar comentarios fuente. No aceptes cambios generados que no
entiendas; verifica que cada afirmación coincida con el código y las firmas
reales.

## 5. Probar las viñetas

Compila las viñetas en una biblioteca temporal, evitando reemplazar tu
instalación personal:

```r
tmp_lib <- tempfile("hcesfort-lib-")
dir.create(tmp_lib)
devtools::install(build_vignettes = TRUE, lib = tmp_lib, dependencies = TRUE)
.libPaths(c(tmp_lib, .libPaths()))
```

Si termina correctamente, abre cada viñeta desde R:

```r
vignette("readiness-en", package = "hcesfort")
vignette("readiness-es", package = "hcesfort")
vignette("results-en", package = "hcesfort")
vignette("results-es", package = "hcesfort")
vignette("conventions-en", package = "hcesfort")
vignette("conventions-es", package = "hcesfort")
```

Lee el HTML completo, no solo si se generó: busca errores, resultados vacíos,
referencias incorrectas, etiquetas incoherentes, tablas cortadas y
advertencias de interpretación. Anota y corrige cada problema y vuelve a
compilar.

## 6. Probar instalación y verificación del paquete

Desde la raíz del repositorio:

```r
devtools::check(document = FALSE, vignettes = TRUE, error_on = "never")
```

Inspecciona el resumen: **0 errors, 0 warnings y 0 notes** es la meta, aunque
una nota ambiental debe leerse y explicarse, no ocultarse. Comprueba también
que la versión instalada funciona desde una sesión limpia de RStudio:

1. Reinicia R (**Session > Restart R**).
2. Ejecuta `library(hcesfort)` desde la biblioteca temporal configurada o
   instala el tarball local en una biblioteca temporal.
3. Vuelve a abrir la ayuda y las viñetas; no dependas de objetos que dejó
   `load_all()` en memoria.

Opcionalmente construye el archivo de paquete:

```r
tarball <- devtools::build()
tarball
```

No hace falta subir el tarball al repositorio. El archivo se puede borrar una
vez revisado.

## 7. Probar las plantillas de informes sin datos reales

Primero prueba únicamente que el paquete copia los archivos:

```r
library(hcesfort)
report_dir <- tempfile("hcesfort-report-")
files <- use_report_template(report_dir, lang = "es")
stopifnot(all(file.exists(files)))
list.files(report_dir, recursive = TRUE)
```

Haz una segunda copia con `lang = "en"` si quieres verificar ambos idiomas.
Copiar plantillas **no** ejecuta el análisis. Para renderizar informes se
requieren `_inputs.R` y tablas preparadas que respeten los contratos; no
inventes ni pegues microdatos en los archivos de plantilla. Con datos
sintéticos autorizados y adaptador configurado, desde la carpeta de informe:

```sh
quarto render readiness.qmd
quarto render results.qmd
```

Renderiza primero `readiness.qmd`; revisa los insumos, enlaces y controles.
Solo después interpreta `results.qmd`. El veredicto de preparación significa
que ciertas secciones pasan los controles configurados; **no certifica** la
calidad científica ni representatividad.

## 8. Revisión específica de los dos informes

La última bitácora del proyecto deja explícito que se renderizaron ambos
informes con el ejemplo inventado, pero que faltaba la revisión del
responsable con los microdatos autorizados. Este repositorio no contiene esos
microdatos ni el adaptador ENGIH; no se puede completar esa comprobación desde
este paquete aislado. No copies datos confidenciales aquí ni los subas a Git.

### 8.1 Prueba reproducible con el ejemplo sintético

1. Copia plantillas en carpetas separadas para que no se mezclen los archivos
   ni salidas de los dos idiomas:

```r
library(hcesfort)
reports_es <- file.path(tempdir(), "hcesfort-report-es")
reports_en <- file.path(tempdir(), "hcesfort-report-en")
use_report_template(reports_es, lang = "es")
use_report_template(reports_en, lang = "en")
```

2. Abre cada carpeta como proyecto/carpeta de trabajo en RStudio. Confirma
   que `_inputs.R` usa `hces_example` y que las opciones de ejemplo están
   identificadas como ilustrativas. No cambies los datos para hacer pasar un
   resultado. Renderiza en este orden desde la terminal de RStudio:

```sh
quarto render readiness.qmd
quarto render results.qmd
```

3. Abre ambos HTML y revisa **cada exhibit** de la tabla de contenidos,
   figuras, notas, apéndice y decisiones. Para `readiness.html`, confirma que
   los denominadores, pérdidas por etapa, valores faltantes por nutriente,
   umbral de enlace, controles por dominio y la explicación del veredicto
   concuerdan con el ejemplo. El veredicto solo habilita secciones según los
   controles: no equivale a autorización para una conclusión científica.
4. En `results.html`, revisa los IDs R0–R4 y RT1–RT3. Comprueba visualmente
   que valores e intervalos no se cortan, etiquetas estén en el idioma
   elegido, comparadores y diferencias pareadas estén identificados, y que
   cada escenario y su línea de base sean los esperados. Lee en particular
   las notas de ingesta aparente, EAR, UL, forma del nutriente, cumplimiento,
   exclusiones por energía y límites de las exposiciones no observadas.
5. Comprueba que las advertencias del render se revisen en la consola y el
   archivo de log. Las plantillas ya no desactivan su impresión. No ocultes
   una advertencia solo para que el HTML parezca limpio; determina si revela
   un problema de datos, método, R, Quarto o dependencia.
6. Repite en español e inglés. Busca texto de prueba, códigos sin etiqueta,
   traducciones literales confusas, secciones habilitadas sin explicación,
   figuras vacías, tablas duplicadas o discrepancias entre el texto y los
   valores. Guarda las salidas fuera del repositorio salvo que se decida
   expresamente versionar un artefacto no confidencial.

### 8.2 Adaptación a una encuesta real (solo en entorno autorizado)

1. Trabaja en el proyecto privado de su adaptador y confirma autorización,
   versión de datos, diccionario, población, ronda, diseño y reglas de
   confidencialidad.
2. Traduce los archivos de la encuesta a los contratos de `hces_schema()`;
   valida tablas y claves, cuenta filas antes/después de cada join y registra
   exclusiones. No trates un validador aprobado como prueba de validez
   nutricional.
3. Reemplaza los datos sintéticos en `_inputs.R`; justifica individualmente
   cada parámetro, requerimiento, UL, forma química, comparador, umbral,
   exclusión y supuesto de cumplimiento. Completa `labels.csv` y `decisions.csv`
   con fuentes comprobables. No mantengas valores ilustrativos por comodidad.
4. Genera primero preparación, resuelve y documenta pérdidas; luego resultados.
   Compara los conteos, cantidades, denominadores, estimaciones e intervalos
   principales contra cálculos independientes apropiados. Para una réplica de
   un análisis previo, usa cifras de control etapa por etapa, no solo el
   parecido visual del informe.
5. Pide revisión independiente de una persona experta en nutrición y otra en
   muestreo complejo. Archiva decisiones, versiones/commit, `sessionInfo()`,
   versión de Quarto y logs sin incluir identificadores ni microdatos.

**Bloqueo importante antes de afirmar que el reporte representa ENGIH real:**
la bitácora `docs/handoff.md` registra campos de contexto que quedaron sin
confirmar en la revisión anterior (definición per cápita del quintil y
codificación de región), y pide el render con microdatos. Aunque el informe
sintético compile, esos puntos deben cerrarse en el adaptador y revisarse en
los informes reales antes de usarlos como evidencia o presentarlos a expertos.

## 9. Prueba de documentación como primer usuario (sin usar el código como mapa)

Este ejercicio responde una pregunta distinta de `R CMD check`: **¿puede
alguien reconstruir el análisis leyendo la documentación, sin depender de la
memoria del autor ni de inspeccionar primero las funciones internas?** Hazlo
antes de repetirlo por una vía independiente.

1. Abre solo README, viñetas, contratos y esta guía. No abras todavía el
   código de las funciones ni la bitácora de soluciones. Parte de los archivos
   originales autorizados y escribe qué dato necesitas transformar para cada
   tabla estándar.
2. Sigue el proceso y registra en una bitácora de usuario: archivo de origen,
   transformación, decisión, fuente de la decisión, función/comando ejecutado,
   resultado esperado, resultado observado, duda y error. Si debes adivinar,
   detenerte o preguntarle al autor, cuenta como una brecha de documentación,
   no como un fallo del lector.
3. Comprueba si la documentación explica cómo construir cada entrada exigida
   por `hces_schema()`, validar claves y unidades, preparar pesos/estratos/PSU,
   revisar pérdidas y mantener la trazabilidad desde el archivo original
   hasta cada cifra de los informes. No supongas que un ejemplo de tabla
   equivale a una receta para transformar los microdatos.
4. Solo después de completar esa ruta, vuelve al código y consulta dudas. No
   rellenes de memoria pasos que la documentación omitió: anótalos para
   convertirlos en instrucciones reutilizables.
5. El repositorio ya incluye una referencia útil para aprender este patrón:
   `data-raw/golden_example.R` calcula valores de control del ejemplo con
   base R y `survey`, sin llamar a funciones de `hcesfort`, y
   `tests/testthat/test-golden-example.R` compara la cadena del paquete con
   esos valores. Puedes inspeccionarlo y ejecutarlo con:

```r
devtools::test(filter = "golden-example")
```

   Esto es una comprobación independiente del flujo sintético y una buena
   plantilla de diseño; no es validación con ENGIH/Perú ni demuestra que todas
   las decisiones metodológicas sean correctas. No copies sus resultados
   como cifras esperadas de tus microdatos.
6. En una sesión separada, reproduce cálculos clave por una segunda vía
   independiente. Fija de antemano filas, unidades, población, pesos y
   estimando; compara conteos y cantidades por etapas, después estimaciones e
   intervalos. La segunda vía no debe llamar al mismo helper ni derivar sus
   valores esperados del informe que se quiere verificar. Explica los casos
   donde ambas vías comparten supuestos: coincidencia numérica no valida por
   sí sola esos supuestos.
7. Haz que otra persona repita al menos el recorrido documental. Pregunta qué
   entiende cada tabla, cada control y cada frase del informe, sin explicarle
   previamente la respuesta. Registra los pasos que no pudo completar y
   revisa la guía con esa evidencia.

**Límite actual:** `hcesfort` define contratos y funciones para tablas
estándar; el paso desde archivos originales a esas tablas depende de cada
encuesta. Sin el adaptador, las instrucciones autorizadas de acceso y los
microdatos, no se puede escribir ni validar aquí la receta exacta para
ENGIH/Perú. Debe documentarse en el proyecto del adaptador o en un anexo
reproducible compatible con las restricciones de confidencialidad.

## 10. Camino prudente hacia una primera versión

No hay una prueba única que vuelva el paquete “impecable” o garantice aceptación.
La hoja de ruta del repositorio mantiene trabajo futuro explícito, y la
integración que sigue no sustituye esas tareas. Una secuencia defendible es:

1. **Cerrar esta revisión técnica:** corregir los fallos reproducibles; tener
   suite, lint, documentación y `R CMD check` satisfactorios en un entorno
   limpio; renderizar ambas viñetas y los cuatro informes (dos idiomas × dos
   tipos) con salida inspeccionada.
2. **Cerrar la revisión de los informes aplicados:** ejecutar con adaptador y
   microdatos autorizados, verificar cada denominador y cifra contra cálculos
   de control, resolver los campos contextuales pendientes anotados en
   `docs/handoff.md`, y obtener revisión independiente de nutrición y diseño
   muestral. No atribuir a los informes reales lo que solo se probó con el
   ejemplo sintético.
3. **Cerrar fuentes y alcance:** auditar `data-raw/SOURCES.md`, filas pendientes,
   supuestos del ejemplo y límites de uso. Decidir públicamente qué entra en
   la versión inicial y qué queda en la hoja de ruta (por ejemplo, el paquete
   no implementa prevalencia por persona ni un adaptador general para cada
   encuesta).
4. **Preparar distribución:** revisión final de versión, NEWS, cita, licencia,
   dependencias, archivos incluidos, sitio/ayuda y reproducibilidad; ejecutar
   `R CMD check` sobre el tarball construido, además de la copia de trabajo.
5. **Solicitar revisión externa sin anticipar su resultado:** si se elige
   rOpenSci, seguir el proceso y alcance que el proyecto determine; la revisión
   no es una aprobación previa. CRAN revisa requisitos de distribución, no
   certifica validez nutricional ni científica. Una evaluación experta de WFP
   requiere invitación/acuerdo real y autorización para cualquier marca o
   afiliación; no se debe sugerir patrocinio o aval antes de tenerlo.

## 11. Revisión final antes de decidir sobre `main`

En la pestaña **Git** de RStudio revisa `git diff` archivo por archivo y
confirma que el cambio contiene solo lo esperado. También puedes comprobar:

```r
system("git status --short")
system("git diff --check")
```

Decide sobre la integración solo tras completar las comprobaciones disponibles
y revisar el diff. Esta guía no publica, fusiona ni cambia ramas. Si las
pruebas fallan, no presentes el paquete como verificado: conserva el log,
corrige, repite desde el paso afectado y registra explícitamente cualquier
prueba que no pudiste ejecutar (por ejemplo, Quarto o una plataforma no
probada).
