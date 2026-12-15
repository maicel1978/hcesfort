# Guía 2 · Análisis — de las tablas estándar a las cifras para la toma de decisiones

*Segunda pantalla del flujo de trabajo con `hcesfort`. Aquí las tablas limpias de la
Guía 1 se convierten en cifras que un ministerio puede usar para decidir: ¿fortificamos
la harina? ¿a qué nivel? ¿a quién beneficia? ¿hay riesgo de exceso?*

> **Aviso.** `hcesfort` es **experimental e incompleto** (versión `0.0.0.9000`). Las
> cifras que produce son **cifras de tamizaje para comparar escenarios sobre los mismos
> datos**, no prevalencias oficiales de desnutrición. Cada límite de interpretación está
> escrito en el diario de auditoría del resultado — siempre que cite un número, adjunte
> su diario.

---

## El mapa: dónde estamos

```
   PANTALLA 1 · PREPROCESAMIENTO (Guía 1) — terminada ✅
        │  tablas estándar validadas + diario
        ▼
┌─────────────────────────────────────────────┐
│  PANTALLA 2 · ANÁLISIS  (esta guía)         │
│   0. Puerta de entrada: ¿están listos       │
│      mis datos? (readiness)                 │
│   1. La cadena: ingesta → escenarios → riesgo│
│   2. Estimación nacional y por grupos       │
│   3. Redacción para quien decide            │
│   4. Informe listo (plantillas Quarto)      │
└─────────────────────────────────────────────┘
        │
        ▼
   CIFRAS PARA LA TOMA DE DECISIONES
```

**Qué necesita tener listo** (salida de la Guía 1): `households`, `members`,
`acquisitions`, `unit_factors`, `crosswalk`, `composition`, `enrichment`, `vehicles`,
`scenarios`, `food_groups` y el registro de nutrientes. En esta guía trabajamos con el
ejemplo inventado `hces_example`, que tiene exactamente esas tablas.

---

## 1. Las preguntas de un decisor (y qué función las responde)

Antes de correr nada, tenga claras las preguntas. Todo lo demás es mecánica:

| # | Pregunta de política | Función(es) | Columna clave | Cómo se dice en un informe |
|---|---|---|---|---|
| 1 | ¿Qué tan grande es el déficit de micronutrientes **hoy**? | `inadequacy()` sobre el escenario `baseline` | `p_inadequate` | "El 41 % de los hogares tiene una ingesta aparente de folato por debajo del EAR" |
| 2 | ¿Qué escenario **cierra más la brecha**? | `apply_scenario()` + `estimate_difference()` | `estimate` (diferencia apareada) | "Fortificar el arroz reduce la proporción en 9 puntos porcentuales frente a no hacer nada" |
| 3 | ¿**Quién** se beneficia más? | `estimate_households(by = ...)` | `estimate` por dominio | "La mejora es mayor en el quintil de gasto Q1" |
| 4 | ¿Hay **riesgo de exceso**? | `above_ul()` (+ escenario a cumplimiento 1) | `above_ul_added`, `above_ul_total` | "A cumplimiento completo, hasta el 3 % de los hogares podría superar el UL de ácido fólico" |
| 5 | ¿Qué **vehículos** cubren a más hogares? | `vehicle_coverage()` + `estimate_households()` | `acquired` | "El 88 % de los hogares adquiere harina de trigo; el 61 %, azúcar" |
| 6 | ¿A qué **nivel** fortificar? | `who2009_levels()` + los escenarios | filas de nivel | "La OMS 2009 recomienda 20–30 mg/kg de hierro para esta disponibilidad de harina" |
| 7 | ¿Qué **grupo de alimentos** aporta más? | `food_group_intake()` + `food_group_shares()` | `share` | "Los cereales aportan el 46 % del hierro aparente" |
| 8 | ¿Son **publicables** estas cifras? | `flag_presentation()`, `flag_precision()`, `readiness_verdict()` | `presentation`, `low_precision` | (control interno antes de publicar) |

---

## 2. Puerta de entrada: ¿están listos mis datos para el informe?

Antes de analizar, el paquete ofrece un veredicto: qué secciones del informe se pueden
publicar con la calidad actual de los datos, nacionalmente y por dominio. Necesita los
diagnósticos de la Guía 1 (`linkage_ladder`) más una primera corrida de la ingesta base
(pasos 1–6 de la sección 3):

```r
ladder <- linkage_ladder(content, ex$households)

inventory <- readiness_inventory(
  tables = list(
    households = ex$households, members = ex$members,
    acquisitions = ex$acquisitions, unit_factors = ex$unit_factors,
    crosswalk = ex$crosswalk, composition = ex$composition,
    enrichment = ex$enrichment, vehicles = ex$vehicles,
    scenarios = ex$scenarios, food_groups = ex$food_groups
  ),
  domains = c("region", "area", "expenditure_group")
)

checks <- readiness_checks(
  intake, ladder,
  nutrients = c("iron", "zinc", "folate", "vitamin_a"),
  min_records_used = 0.8, min_coverage = 0.8, min_linked_share = 0.9,
  households = ex$households,
  domains = c("region", "area", "expenditure_group"),
  min_n = 30, max_small_cells = 0.2
)

verdict <- readiness_verdict(inventory, checks,
                             domains = c("region", "area", "expenditure_group"))
verdict
```

- `readiness_inventory()`: qué variables y tablas están presentes.
- `readiness_checks()`: qué umbrales se cumplen (cobertura de cruce, cobertura por
  nutriente, tamaño mínimo por dominio). **Los umbrales los elige usted** y quedan
  documentados.
- `readiness_verdict()`: una fila por sección del informe y por dominio — qué se publica,
  qué se publica con advertencia y qué se omite.

Si un dominio no pasa, **no publique su cifra**: mejor un vacío honesto que un número
engañoso.

---

## 3. La cadena paso a paso

Los bloques de código de esta sección son los oficiales del `README` y la viñeta del
paquete: cópielos y ejecútelos en orden.

### Paso 1 — Registro de nutrientes

```r
library(hcesfort)
ex <- hces_example
nutrients <- nutrient_registry(ex$nutrients)
```

Declara **qué** se mide y en qué unidades; los nombres de columna llevan la unidad
dentro (`iron_mg`, `folate_ug_dfe`).

### Paso 2 — Línea de base sin fortificar

Para medir el efecto de una fortificación nueva hay que partir del mundo **sin** ella.
Los alimentos que hoy ya vienen enriquecidos se corrigen con las reglas de
`enrichment`:

```r
baseline <- unfortified_baseline(ex$composition, ex$enrichment, nutrients)
```

`apply_scenario()` exige que la ingesta esté construida sobre esta línea de base — es la
garantía de que "antes y después" sean comparables.

### Paso 3 — Todo a gramos

```r
grams <- convert_units(ex$acquisitions, ex$unit_factors, priority = "food")
table(grams$grams_status)
```

`priority = "food"`: la conversión específica del alimento gana sobre la genérica (es
una decisión suya, por eso el argumento es obligatorio).

### Paso 4 — Cruce con la composición

```r
content <- link_composition(grams, ex$crosswalk, baseline)
table(content$composition_status)
```

### Paso 5 — Equivalentes de adulto (AFE)

La comida del hogar se reparte según necesidades energéticas. La persona de referencia:
mujer de 25 años, 55 kg, actividad física 1.76 (~2 291 kcal/día, ecuaciones
FAO/WHO/UNU 2004):

```r
afe <- adult_equivalents(
  ex$members,
  reference_kcal = reference_energy("female", 25, 55, pal = 1.76),
  weight_kg = c(female = 55, male = 65), pal = 1.76,
  infant_food_share = 1, pregnancy_kcal = 0, lactation_kcal = 0
)
```

`infant_food_share`, `pregnancy_kcal` y `lactation_kcal` son **decisiones explícitas**
(el paquete no las esconde): si su encuesta tiene bebés o embarazadas, calíbrelas con
guía experta — `?adult_equivalents` y la tabla `ref_energy_additions` ayudan.

### Paso 6 — Ingesta aparente por hogar

```r
intake <- apparent_intake(content, afe, ex$households)
table(intake$intake_status)
```

Una fila **por hogar**; `intake_status == "estimated"` = cálculo completo. Complementos
útiles para el análisis:

```r
intake <- flag_energy_plausibility(intake, "energy_kcal", lower = 1500, upper = 5000)
nutrient_density(intake, "energy_kcal", per = 1000)  # nutrientes por 1 000 kcal
```

(Los límites de plausibilidad energética los fija el analista con criterio experto y
documentado; no hay valores por defecto.)

### Paso 7 — Uso de vehículos

```r
use <- vehicle_coverage(grams, ex$vehicles, afe, ex$households,
                        fortifiable = "use")
table(use$vehicle, use$acquired, useNA = "ifany")
```

Distinción clave para decidir: el vehículo **en cualquier forma** (todo el pan) frente al
vehículo **fortificable** (solo la harina industrial dentro del pan, la que realmente se
podría fortificar). La columna `fortifiable` de la encuesta marca los registros que no
pudieron venir fortificados (autoconsumo, procesamiento artesanal).

### Paso 8 — Los escenarios "¿qué pasaría si…?"

```r
scenarios <- apply_scenario(intake, use, ex$scenarios,
                            compliance_model = "average_content")
unique(scenarios$scenario)
tapply(scenarios$iron_mg, scenarios$scenario, mean, na.rm = TRUE)
```

**El modelo de cumplimiento importa para la decisión:**

- `"average_content"`: cada gramo lleva *cumplimiento × nivel* (si se cumple el 80 %,
  todo el mundo recibe un 80 % del beneficio).
- `"all_or_nothing"`: un porcentaje de lotes lleva el nivel completo y el resto nada
  (modela controles de calidad irregulares). Genera una tabla de "estados"
  (`2^k` combinaciones para `k` vehículos con cumplimiento parcial — use `max_states`
  para limitarla).

Regla práctica: presente el resultado principal al cumplimiento declarado, **y siempre**
la cota de seguridad a cumplimiento 1 para las cifras de exceso (sección 5).

### Paso 9 — Riesgo: quedar corto y pasarse

**a) Por debajo del requerimiento** (`inadequacy()`):

```r
iron <- ref_iron_requirements
iron <- iron[iron$group == "females_menstruating_adult", ]
risk <- inadequacy(
  scenarios, ref_requirements, distribution = list(iron = iron),
  bioavailability = list(iron = 0.10), min_coverage = 0.8,
  min_records_used = 0.8
)
```

- Para la mayoría de nutrientes: método del **punto de corte EAR**.
- Para el **hierro**: método de **probabilidad** (sus requerimientos no son simétricos),
  con distribución de requerimientos (`ref_iron_requirements`, elija el grupo) y
  **biodisponibilidad** declarada (0.10 = dieta a base de cereales; puede pasar varios
  valores, por ejemplo `c(0.10, 0.18)`, y el resultado trae cada uno).
- **Puertas de calidad**: `min_coverage` y `min_records_used` — si menos del 80 % de los
  gramos tiene valor nutricional conocido (o de los registros se usó), el paquete se
  niega a dar número para ese nutriente. Los umbrales los elige usted.
- La columna para estimar es `p_inadequate` (probabilidad, entre 0 y 1).

**b) Por encima del nivel seguro** (`above_ul()`):

```r
ul <- above_ul(scenarios, ref_requirements, min_coverage = 0.8,
               min_records_used = 0.8)
table(ul$nutrient, ul$ul_scope)
```

- Los UL se aplican a veces al total y a veces a **una forma** (el UL del folato es del
  ácido fólico fortificado, no del folato natural; el de la vitamina A es del retinol
  preformado) — la columna `ul_scope` lo dice.
- Los UL son de **adultos**: los niños quedan fuera (y son los más expuestos al exceso
  de cereales fortificados). El diario lo advierte — repítalo en el informe.
- Columnas: `above_ul_added` (solo la parte agregada por la fortificación) y
  `above_ul_total` (total), como expectativas entre 0 y 1.

### Paso 10 — Estimar para el país (diseño muestral complejo)

```r
design <- as_hces_design(ex$households, lonely_psu = "adjust")
```

**Regla de oro:** los subgrupos se estiman como **dominios del diseño completo** — nunca
filtre filas del diseño para estimar "solo el norte"; pida `by = "region"` o
`domain = ...`. Filtrar rompe la varianza y las cifras dejan de ser válidas.

```r
# Proporción de hogares bajo el EAR de folato, por grupo de gasto y escenario
folate <- risk[risk$nutrient == "folate", ]
by_group <- estimate_households(
  design, folate, "p_inadequate", by = "expenditure_group",
  ci_method = "korn_graubard"
)
by_group <- flag_presentation(by_group)
head(by_group[c("scenario", "expenditure_group", "estimate", "ci_low",
                "ci_high", "n", "presentation")], 5)
```

- `statistic`: `"proportion"` (default, para `p_inadequate` o `above_ul_*`), `"mean"`
  (ingesta media) o `"median"`.
- `ci_method = "korn_graubard"`: el intervalo que evalúan los estándares de presentación
  NCHS para proporciones.
- `flag_presentation()` marca las celdas que **no deben publicarse** (muy pocos hogares,
  intervalos enormes). Revise `presentation` antes de copiar cifras.

**Comparar escenarios entre sí** (misma muestra ⇒ comparación **apareada**):

```r
estimate_difference(design, folate, "p_inadequate", reference = "baseline")
```

Y para responder preguntas de cobertura o composición:

```r
estimate_households(design, use, "acquired", by = "vehicle")      # ¿qué vehículos cubren?
group_intake <- food_group_intake(content, ex$food_groups, afe, ex$households)
food_group_shares(design, group_intake)                           # qué aporta cada grupo
```

**¿Qué nivel recomendar?** La tabla OMS 2009 de niveles para harina, según la
disponibilidad per cápita:

```r
who2009_levels(availability_g_d = 250, extraction = "low")
```

---

## 4. Redactar los resultados para quien decide

Una cifra bien calculada puede comunicarse mal. Reglas del paquete y del método:

**Sí se puede decir:**

> "Fortificar la harina de trigo al nivel OMS reduciría la proporción de hogares con
> ingesta aparente de hierro por debajo del EAR de 38 % a 29 % (IC 95 %: …), con una
> mejora mayor en el quintil de gasto Q1."

**No se puede decir:**

> ~~"La fortificación eliminaría la anemia por deficiencia de hierro en el 29 % de la
> población."~~ — tres errores: esto mide hogares, no personas; ingesta aparente, no
> estatus clínico (la anemia tiene otras causas); y es un escenario, no un hecho.

Los cuatro límites que **siempre** van en la nota metodológica (están también en el
diario del resultado, `cause = "apparent_intake_not_usual_intake"`):

1. Las cifras describen **hogares, no personas** (la comida se reparte en proporción a
   las necesidades energéticas: un supuesto).
2. La variación de compras y existencias empuja las proporciones de riesgo **hacia el
   50 %** y las de exceso **hacia arriba**.
3. Los UL son de **adultos**; los niños no quedan evaluados.
4. Con cumplimiento parcial, el exceso queda **subestimado** — presente siempre la cota
   a cumplimiento 1.

Y el respaldo de cada cifra:

```r
audit_log(risk)      # exclusiones, marcas y supuestos, evento por evento
audit_summary(risk)  # resumen por paso
```

---

## 5. El informe: plantillas listas

El paquete incluye plantillas de informe **en español e inglés** (Quarto), organizadas
por preguntas de decisión:

```r
use_report_template("informe_pais", lang = "es")
```

Copia dos informes que comparten sus insumos (`_inputs.R`):

- **`readiness.qmd`** — informe de preparación de datos: qué tan listos están los datos,
  nacional y por dominio.
- **`results.qmd`** — informe de resultados: **solo renderiza las secciones que el
  veredicto de preparación habilita** (una sección sin calidad de datos suficiente no se
  publica — decisión automática y honesta).

Las decisiones de `_inputs.R` que afectan a la población son:

| Opción | Valores | Qué decide |
|---|---|---|
| `energy_action` | `"keep"` / `"exclude"` | qué hacer con hogares de energía implausible (excluirlos de resultados, contados en el diario) |
| `vehicles` | vector de vehículos | qué vehículos entran al informe |
| `fortifiable_choice` | `"use"` / `"ignore"` | si se respeta la columna `fortifiable` |
| `compliance_model` | `"average_content"` / `"all_or_nothing"` | el modelo de cumplimiento |
| `max_states` | número o `NULL` | tope de estados del modelo todo-o-nada |

Cada gráfico y tabla del informe tiene un identificador en el registro de exhibits
(`exhibits.csv`), para que los comentarios de expertos citen figuras exactas.

---

## 6. La receta completa copiable

Todo lo esencial en un bloque (es el ejemplo del README):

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

---

## 7. Errores comunes de la Pantalla 2

| Síntoma | Causa típica | Solución |
|---|---|---|
| `apply_scenario()` rechaza la ingesta | la ingesta no se construyó sobre `unfortified_baseline()` | use el `baseline` en `link_composition()` (receta de arriba) |
| `NA` en todas las filas de un nutriente | puertas `min_coverage` / `min_records_used` no cumplidas | revise `missing_values()` de la Guía 1; no baje el umbral solo para "que salga un número" |
| Cifras distintas al filtrar la muestra | subgrupos estimados por filtrado en vez de dominios | use `by` / `domain` en `estimate_households()` |
| "Todos los hogares alrededor del 50 %" | varianza de compras + puertas de cobertura | es el comportamiento esperado del método; ver límites, sección 4 |
| El exceso da 0 en todos lados | cumplimiento parcial + UL de formas | revise `ul_scope`; calcule la cota a cumplimiento 1 |
| Error con `all_or_nothing` | demasiados estados (`2^k`) | use `max_states` |
| Un `dplyr` perdió el diario | verbos que rompen atributos | `restore_audit(tabla, original)` |

---

## 8. Lista de verificación antes de publicar una cifra

- [ ] La cifra viene de `estimate_households()` (o `estimate_difference()`) sobre el
      diseño completo, con dominios — no de un filtrado manual.
- [ ] El intervalo usa `ci_method = "korn_graubard"` para proporciones.
- [ ] `flag_presentation()` revisado: la celda no está marcada `suppress`.
- [ ] `flag_precision()` revisado si aplica (`low_precision`).
- [ ] Los umbrales de cobertura (`min_coverage`, `min_records_used`) son los mismos en
      todos los escenarios comparados.
- [ ] Las comparaciones entre escenarios usan `estimate_difference()` (apareadas).
- [ ] Las cifras de exceso incluyen la cota a cumplimiento 1.
- [ ] La nota metodológica contiene los cuatro límites (sección 4).
- [ ] El `audit_log()` del resultado está adjunto y revisado.
- [ ] La frase describe **hogares** y **ingesta aparente**, sin diagnósticos clínicos.

✅ ¿Todo en verde? La cifra está lista para el decisor.

---

## Para seguir

- [`guia-1-preprocesamiento.md`](guia-1-preprocesamiento.md) — la Pantalla 1, por si
  necesita revisar el adaptador.
- [`tutorial-principiantes.md`](tutorial-principiantes.md) — introducción suave al
  paquete con glosario.
- `vignettes/getting-started.Rmd` — la viñeta oficial (inglés), con el gráfico
  `ggplot2` del ejemplo.
- `?inadequacy`, `?above_ul`, `?estimate_households` — detalles y fuentes de cada
  método.
- `docs/specification.md` — la especificación completa del paquete.

*Esta es la Pantalla 2 (análisis). Con la Guía 1 (preprocesamiento) completa el camino
desde una encuesta de gastos y consumo típica hasta cifras accionables — con cada
decisión documentada en el diario.*
