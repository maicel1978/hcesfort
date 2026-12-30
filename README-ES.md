# hcesfort <img src="man/figures/logo.png" align="right" height="139" />

<!-- badges: start -->
[![R-CMD-check](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/maicel1978/hcesfort/actions/workflows/R-CMD-check.yaml)
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

**[Leer en inglés](README.md)**

Paquete de R para estimar la ingesta aparente de micronutrientes y modelar
escenarios de fortificación de alimentos a partir de encuestas de hogares de
consumo y gasto (HCES, por sus siglas en inglés).

**Estado: experimental, antes de su primera versión.** La cadena, desde las
tablas estándar hasta las estimaciones con diseño muestral, funciona y está
probada; las interfaces aún pueden cambiar y el método no ha sido revisado
por expertos externos. El plan está en [`docs/roadmap.md`](docs/roadmap.md)
y el diseño, en [`docs/specification.md`](docs/specification.md).

## Para quién es y dónde encaja en el análisis

Los **analistas** usan el paquete para saber, antes de cualquier estimación, si una encuesta de hogares puede sostener un análisis de fortificación, y qué falta. El informe de preparación de datos lista las tablas y variables presentes, la proporción de alimentos adquiridos que se puede convertir a gramos y vincular a una tabla de composición, y una cola de alimentos por resolver primero. La mayor parte del trabajo está en dos pasos que siguen siendo del analista: los pesos por pieza de los alimentos que se venden por pieza o por manojo, y el emparejamiento entre los códigos de alimento de la encuesta y las tablas de composición. El paquete hace visibles esos huecos y registra cada elección; no aporta los pesos ni los emparejamientos.

Los **decisores** usan el informe de resultados para ver dónde se concentra la inadecuación de la ingesta aparente, qué escenario de fortificación la reduciría más y con qué incertidumbre. Las cifras son resultados de cribado sobre la ingesta aparente, no prevalencias en personas (véase más abajo).

El orden es el del análisis: primero el diagnóstico de preparación (viñeta `readiness`), luego las estimaciones, escenarios e informe de resultados (viñeta `results`).

## La cadena

Desde tres tablas estándar (hogares, miembros y adquisiciones de alimentos)
y las tablas que aporta el analista (factores de unidad, composición de
alimentos y escenarios de fortificación), sobre el ejemplo sintético
`hces_example`:

```r
library(hcesfort)
ex <- hces_example
nutrients <- nutrient_registry(ex$nutrients)
baseline <- unfortified_baseline(ex$composition, ex$enrichment, nutrients)
grams <- convert_units(ex$acquisitions, ex$unit_factors, priority = "food")
content <- link_composition(grams, ex$crosswalk, baseline)
afe <- adult_equivalents(ex$members,
  reference_kcal = reference_energy("female", 25, 55, pal = 1.76),
  weight_kg = c(female = 55, male = 65), pal = 1.76,
  infant_food_share = 1, pregnancy_kcal = 0, lactation_kcal = 0)
intake <- apparent_intake(content, afe, ex$households)
use <- vehicle_coverage(grams, ex$vehicles, afe, ex$households,
                        fortifiable = "use")
scenarios <- apply_scenario(intake, use, ex$scenarios,
                            compliance_model = "average_content")
folate <- ref_requirements[ref_requirements$nutrient == "folate", ]
risk <- inadequacy(scenarios, folate, min_coverage = 0.8,
                   min_records_used = 0.8)
design <- as_hces_design(ex$households, lonely_psu = "adjust")
estimate_households(design, risk, "p_inadequate",
                    ci_method = "korn_graubard")
audit_log(risk)  # cada exclusión, marca y supuesto de la cadena
```

La viñeta `getting-started` recorre la cadena paso a paso, con el
enfoque de probabilidad para el hierro y los niveles superiores. Dos
viñetas compañeras continúan ese recorrido: `readiness` diagnostica si
una encuesta puede sostener el análisis antes de estimar nada, y
`results` convierte las estimaciones y los escenarios en el informe de
resultados. `use_report_template()` escribe ambos informes desde las
tablas propias del analista.

El hogar 416 del ejemplo —dos personas, 15 alimentos— fue recalculado a
mano desde los datos crudos, con fórmulas escritas fuera del paquete, y
su energía coincide con la del paquete de principio a fin. Esa hoja de
cálculo es la misma que usarán las guías para mostrar el camino
completo.

## La ecuación de la ingesta aparente

Para el hogar $h$ y el nutriente $n$, sumando los registros $r$ del hogar que están incluidos y vinculados a la tabla de composición:

$$\text{ingesta aparente}_{h,n} = \frac{\sum_{r \in h} \dfrac{g_r \cdot c_{r,n}}{100}}{\text{AFE}_h}$$

- $g_r$: gramos comestibles del registro por día;
- $c_{r,n}$: contenido del nutriente por 100 g de porción comestible, de la tabla de composición (línea base sin fortificar);
- $\text{AFE}_h$: equivalentes adultos femeninos del hogar.

Es la forma que usan los estudios de ingesta aparente: véase FAO, *Computing food consumption statistics*, y Tang et al. (2021), *Annals of the New York Academy of Sciences*.

La inadecuación de cada hogar es un valor entre 0 y 1 a partir de esa ingesta: para el folato, 1 cuando está bajo el EAR; para el hierro, la probabilidad de inadecuación. La proporción de hogares bajo el requerimiento es el promedio ponderado por el diseño muestral de esos valores, con su intervalo. Un escenario suma al numerador los nutrientes de los vehículos fortificados, y la diferencia contra la línea base se estima bajo el mismo diseño. Esta es ingesta aparente: lo que el hogar adquirió, no lo que cada persona consume usualmente (véase más abajo).

## Un ejemplo para decisores

La pregunta de un decisor es cuántos hogares quedarían bajo el requerimiento de folato con cada escenario de fortificación, y qué tan seguros estamos de ese número. La cadena de arriba da la cifra en una tabla; aquí, en una figura:

```r
library(ggplot2)
est <- estimate_households(design, risk, "p_inadequate",
                           ci_method = "korn_graubard")
ggplot(est, aes(scenario, estimate, ymin = ci_low, ymax = ci_high)) +
  geom_pointrange() +
  coord_flip() +
  scale_y_continuous(labels = function(x) paste0(round(100 * x), "%")) +
  labs(x = NULL, y = "Hogares bajo el requerimiento de folato (IC 95 %)")
```

La figura es una versión simplificada de la figura de hallazgos del informe de resultados: la proporción de hogares bajo el requerimiento en la línea base y en cada escenario, con su intervalo del 95 %. Compare los escenarios sobre los mismos datos. El nivel es una cifra de cribado sobre la ingesta aparente, no una prevalencia en personas.

## Qué son y qué no son las cifras

El punto de corte EAR y el enfoque de probabilidad para el hierro están
definidos sobre la ingesta *habitual* de las personas (IOM 2000b; IOM 2001).
Una HCES registra lo que un hogar adquirió durante un periodo, no lo que
cada persona suele comer. `hcesfort` aplica los métodos a esa ingesta
aparente, por equivalente de mujer adulta, sin ajuste:

- las cifras describen **hogares, no personas**: se supone que el alimento
  se comparte en proporción a los requerimientos de energía;
- la frecuencia de compra y las existencias añaden varianza que la ingesta
  habitual no tiene, así que la proporción bajo el requerimiento se acerca
  al 50 % y la proporción sobre un nivel superior sube;
- los niveles superiores son los de adultos; los niños, los más expuestos
  al exceso por alimentos fortificados básicos, no se evalúan;
- bajo el modelo de cumplimiento por contenido promedio, la proporción
  sobre un nivel superior queda subestimada; los mismos niveles con
  cumplimiento 1 dan su cota superior.

Los resultados son cifras de cribado para comparar escenarios sobre los
mismos datos, no prevalencias de inadecuación. Cada uno de estos límites
queda escrito en el registro de auditoría del resultado.

## Principios de diseño

- **Independiente de la encuesta.** Una encuesta nueva necesita un adaptador
  que produzca las tablas estándar; el núcleo no cambia.
- **Sin datos dentro.** Los microdatos, las tablas de composición y las
  normas nacionales se quedan con sus dueños. El paquete trae solo tablas
  de referencia pequeñas, con su fuente, cada una reemplazable por
  argumento, y un ejemplo sintético.
- **Conecta, no reemplaza.** Tibbles de entrada y salida,
  estimación de varianza a través de `survey` y `srvyr`, resultados listos
  para `ggplot2`.

## Instalación

Todavía no hay versión publicada. Hasta la 0.1.0, instale la rama de desarrollo desde GitHub:

```r
# install.packages("pak")
pak::pak("maicel1978/hcesfort@desarrollo-v0.1")
```

## Origen del método

El método viene de un análisis de la encuesta ENGIH 2018 de la República
Dominicana (<https://github.com/maicel1978/analisis_ENGIH2018>).
[`docs/analysis-map.md`](docs/analysis-map.md) mapea ese análisis a este
paquete y enumera los errores que se corrigen en lugar de portarlos.

## Referencias clave

- Institute of Medicine. 2000b. *Dietary Reference Intakes: Applications in
  Dietary Assessment.* Washington, DC: The National Academies Press.
  doi:10.17226/9956.
- Institute of Medicine. 2001. *Dietary Reference Intakes for Vitamin A,
  Vitamin K, Arsenic, Boron, Chromium, Copper, Iodine, Iron, Manganese,
  Molybdenum, Nickel, Silicon, Vanadium, and Zinc.* Washington, DC: The
  National Academies Press. doi:10.17226/10026.
- Tang et al. 2021. *Modeling food fortification contributions to micronutrient
  requirements in Malawi using Household Consumption and Expenditure Surveys.*
  Annals of the New York Academy of Sciences 1508: 105–122. doi:10.1111/nyas.14697.
- FAO. *Computing food consumption statistics.*
  <https://www.fao.org/measuring-hunger/food-consumption/computing-food-consumption-statistics/en>.

La lista completa de fuentes está en la ayuda del paquete (por ejemplo,
`inadequacy()`) y en [`data-raw/SOURCES.md`](data-raw/SOURCES.md).

## Uso de herramientas de IA

Desarrollado con ayuda de herramientas de IA bajo la supervisión del autor;
las decisiones metodológicas y la validación son del autor.

## Código de conducta

El proyecto hcesfort se acoge al
[Código de conducta para contribuyentes](CODE_OF_CONDUCT.md). Al
contribuir, aceptas participar en él.
