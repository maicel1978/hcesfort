# hcesfort <img src="man/figures/hcesfort-logo.svg" align="right" height="96" alt="hcesfort: encuestas de hogares, nutrición y fortificación" />

[English](README.md) | Español

<!-- badges: start -->
[![R-CMD-check](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**Estima disponibilidad aparente de micronutrientes en hogares y explora
escenarios de fortificación** con Encuestas de Gastos y Consumo de los
Hogares (HCES). `hcesfort` ofrece un flujo R independiente de la encuesta:
el adaptador transforma los archivos originales en tablas estándar; el
núcleo convierte cantidades, vincula composición de alimentos, calcula
ingesta aparente por equivalente de mujer adulta (EMA), modela escenarios y
estima resúmenes respetando el diseño complejo de encuesta.

> **La interpretación importa.** Una HCES registra adquisiciones del hogar
durante un periodo, no el consumo usual individual. Los resultados son
indicadores exploratorios de hogares, basados en supuestos, para comparar
escenarios sobre los mismos datos. **No son prevalencias de inadecuación
individual, diagnósticos clínicos, efectos causales ni prueba de seguridad**
de un programa de fortificación. Lea las viñetas de resultados y convenciones antes de
interpretarlos.

**Estado:** experimental, antes de la primera versión estable. Las interfaces
y métodos pueden cambiar. El flujo tiene pruebas y un ejemplo sintético,
pero el paquete no ha recibido revisión externa independiente. Los datos de
ejemplo no son evidencia empírica.

## Preguntas que ayuda a investigar

`hcesfort` está dirigido a equipos de nutrición y análisis de encuestas que
adaptan una HCES. Ofrece un flujo de análisis reutilizable; no sustituye el
sistema de procesamiento de la encuesta, una autoridad de composición de
alimentos ni la revisión científica del método. Los informes organizan el
análisis alrededor de estas preguntas:

1. **¿Están las tablas necesarias y dónde se pierden registros antes de
   vincular la composición?** Los esquemas y diagnósticos de preparación
   muestran insumos ausentes, alimentos no emparejados, fallos de conversión,
   valores de composición faltantes por nutriente y cobertura por registros/
   gramos (y gasto si se suministra). Cumplir un umbral configurable no
   demuestra que los faltantes sean inocuos ni que los datos sean
   científicamente suficientes.
2. **¿Qué vehículos de fortificación adquieren los hogares y en qué
   cantidad?** `vehicle_coverage()` resume adquisiciones registradas y puede
   distinguir una forma potencialmente fortificable si el adaptador aporta
   esa información. Adquisición no equivale a consumo confirmado ni a
   exposición a producto fortificado.
3. **¿Cómo se compara la disponibilidad aparente del hogar con una
   referencia nutricional bajo los supuestos declarados?** `inadequacy()`
   aplica el punto de corte del EAR o un método probabilístico cuando se
   proporciona y resulta apropiado. El resultado se basa en adquisiciones
   distribuidas por equivalentes de mujer adulta; no es prevalencia de
   inadecuación de ingesta usual individual.
4. **¿Cómo cambian esos indicadores bajo escenarios hipotéticos y qué
   muestran las comparaciones modeladas con el límite superior?**
   `apply_scenario()`, `inadequacy()` y `above_ul()` comparan escenarios
   explícitos sobre la misma encuesta. Son simulaciones condicionales, no
   efectos causales ni pruebas de seguridad; importan la forma, el
   cumplimiento, las exposiciones faltantes y los límites por edad.
5. **¿Qué grupos de alimentos contribuyen a la disponibilidad aparente en la
   línea de base sin fortificar?** `food_group_shares()` estima partes de la
   ingesta media según la clasificación del analista; no representa el aporte
   de fortificación ni dietas individuales.

El flujo valida tablas contra esquemas documentados, conserva una auditoría y
usa estimadores del diseño para la incertidumbre de muestreo. Esa
incertidumbre no incorpora automáticamente error de medición, enlace,
composición o modelo.

El núcleo no distribuye microdatos, tablas nacionales de composición de
alimentos, correspondencias de códigos ni normas nacionales de fortificación.
Esos insumos siguen bajo control del propietario de los datos y del
analista. Las tablas de referencia pequeñas y el ejemplo inventado se
documentan en `data-raw/SOURCES.md`.

## Probar el proyecto en local y plan de cierre

Para una comprobación ordenada desde RStudio, con comandos para pruebas,
viñetas, informes y revisión final sin publicar cambios, siga
[`GUIA_PRUEBA_LOCAL_ES.md`](GUIA_PRUEBA_LOCAL_ES.md). El plan progresivo para
cerrar la versión inicial, documentar validación independiente y preparar
revisión externa está en
[`docs/PLAN_CIERRE_PAQUETE_ES.md`](docs/PLAN_CIERRE_PAQUETE_ES.md).

## Inicio rápido

`hces_example` es sintético. Las elecciones de persona de referencia, PAL,
umbrales de cobertura y biodisponibilidad de hierro son ilustrativas; deben
justificarse para cada estudio.

```r
library(hcesfort)
ex <- hces_example

nutrients <- nutrient_registry(ex$nutrients)
grams <- convert_units(ex$acquisitions, ex$unit_factors,
                       priority = "food")
baseline <- unfortified_baseline(ex$composition, ex$enrichment, nutrients)
content <- link_composition(grams, ex$crosswalk, baseline)

afe <- adult_equivalents(
  ex$members,
  reference_kcal = reference_energy("female", 25, 55, pal = 1.76),
  weight_kg = c(female = 55, male = 65), pal = 1.76,
  infant_food_share = 1, pregnancy_kcal = 0, lactation_kcal = 0
)
intake <- apparent_intake(content, afe, ex$households)

use <- vehicle_coverage(grams, ex$vehicles, afe, ex$households,
                        fortifiable = "use")
scenario_intake <- apply_scenario(
  intake, use, ex$scenarios, compliance_model = "average_content"
)

iron <- ref_iron_requirements[
  ref_iron_requirements$group == "females_menstruating_adult", ]
risk <- inadequacy(
  scenario_intake, ref_requirements,
  distribution = list(iron = iron),
  bioavailability = list(iron = 0.10),
  min_coverage = 0.8, min_records_used = 0.8
)
design <- as_hces_design(ex$households, lonely_psu = "adjust")
folate <- risk[risk$nutrient == "folate", ]
estimates <- estimate_households(
  design, folate, "p_inadequate", by = "expenditure_group",
  ci_method = "korn_graubard"
)
estimates[c("scenario", "expenditure_group", "estimate", "ci_low",
             "ci_high", "n")]
audit_summary(risk)
```

Las proporciones corresponden a hogares y disponibilidad aparente bajo los
supuestos especificados. No estiman la proporción de personas con ingesta
usual inadecuada.

## Instalación

El paquete está en desarrollo; no se presenta aquí como versión publicada en
CRAN. Instale la versión de desarrollo con `pak`:

```r
install.packages("pak")
pak::pak("maicel1978/hcesfort")
```

## Aprender el flujo y las convenciones de los informes

El paquete ofrece tres viñetas en inglés y español. Ábralas con `vignette()`
después de instalar el paquete:

```r
vignette("readiness-en", package = "hcesfort")
vignette("readiness-es", package = "hcesfort")
vignette("results-en", package = "hcesfort")
vignette("results-es", package = "hcesfort")
vignette("conventions-en", package = "hcesfort")
vignette("conventions-es", package = "hcesfort")
```

- **Readiness:** contratos de entrada, frontera del adaptador, diagnósticos e
  informe técnico de preparación.
- **Resultados:** cadena de análisis, exhibiciones, incertidumbre e
  interpretación del informe de resultados.
- **Conceptos y convenciones:** unidades, términos, supuestos de escenarios,
  incertidumbre, etiquetas de informes y trazabilidad de fuentes.

Las seis viñetas siguen las dos plantillas y usan datos sintéticos del
paquete. No ofrecen un adaptador universal para transformar los archivos
originales de cada encuesta.

Consulte `help(package = "hcesfort")`, `?hces_schema` y
`data-raw/SOURCES.md` antes de reutilizar valores de referencia.

## Informes por país

`use_report_template()` copia plantillas Quarto en inglés o español a una
carpeta nueva. No constituye aprobación científica automática: el analista
aporta tablas, etiquetas, decisiones, umbrales, referencias y justificaciones.
El render requiere Quarto y los paquetes R sugeridos indicados en
`?use_report_template`.

```r
report_dir <- tempfile("hcesfort-informe-")
use_report_template(report_dir, lang = "es")
list.files(report_dir)
```

Edite `_inputs.R` y los archivos de etiquetas/decisiones destinados al
analista; renderice primero `readiness.qmd` y luego `results.qmd` con Quarto.
Mantenga los microdatos privados fuera del paquete y respete las reglas de
confidencialidad de la encuesta.

## Límites importantes

- **Adquisiciones no son consumo.** Existencias, autoconsumo, comidas fuera
  del hogar, regalos, desperdicio y frecuencia de compra pueden alterar la
  disponibilidad aparente.
- **La asignación intrahogar es un supuesto.** EMA se basa en energía; no
  observa distribución real ni establece ingesta individual.
- **No se estima ingesta usual.** EAR y UL se definen generalmente para
  ingesta usual individual; aplicarlos a adquisiciones sin ajuste produce
  comparaciones exploratorias, no prevalencia individual.
- **Importa la población de referencia.** Los EAR/UL cubren formas y etapas
  de vida específicas. UL de adultos no evalúan exposición infantil.
- **Los enlaces faltantes pueden sesgar.** Mucho gramaje vinculado no asegura
  representar alimentos importantes para un nutriente. Revise
  `linkage_ladder()`, `missing_values()`, `unmatched_foods()` y la auditoría.
- **Los escenarios son simulaciones condicionales.** Cantidad fortificable,
  cumplimiento, composición, niveles y exposición no observada son
  supuestos, no efectos observados ni pruebas de seguridad.

## Proyecto, cita y licencia

El paquete se originó en un análisis de ENGIH 2018 de República Dominicana;
`docs/analysis-map.md` documenta el mapa del método y las correcciones. El
proyecto se desarrolló con ayuda de herramientas de IA bajo supervisión de la
autoría; las decisiones metodológicas y la validación son responsabilidad de
la autoría.

Reporte errores reproducibles y solicitudes en
[GitHub Issues](https://github.com/maicel1978/hcesfort/issues). Consulte
[`CONTRIBUTING.md`](CONTRIBUTING.md) y
[`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md).

Cite el software con `citation("hcesfort")`. Licencia MIT; el texto está en
[`LICENSE.md`](LICENSE.md).
