# Guía 1 · Preprocesamiento — de la encuesta de gastos y consumo a las tablas estándar

*Primera pantalla del flujo de trabajo con `hcesfort`. Aquí se transforma una encuesta
real, desordenada y con datos faltantes, en las tablas limpias que el paquete exige.*

> **Aviso.** `hcesfort` es **experimental e incompleto** (versión `0.0.0.9000`). No
> incluye todavía ningún adaptador para una encuesta real: cada país debe escribir el
> suyo. Esta guía enseña **cómo se escribe ese adaptador** usando los contratos oficiales
> del paquete (`hces_schema()`), sus validadores y el ejemplo inventado `hces_example`,
> que está construido exactamente como si fuera un adaptador de una encuesta real.

---

## El mapa: dos pantallas

El trabajo con `hcesfort` se organiza en **dos pantallas** (dos etapas, dos documentos):

```
   ENCUESTA REAL (archivos crudos, desordenados)
        │
        ▼
┌─────────────────────────────────────────────┐
│  PANTALLA 1 · PREPROCESAMIENTO  (esta guía) │
│  Escribir el adaptador:                     │
│   - tablas households/members/acquisitions  │
│   - tablas auxiliares (unidades, cruces,    │
│     composición, vehículos, escenarios…)    │
│   - validar todo (validate_*)               │
│   - diagnosticar (linkage_ladder,           │
│     unmatched_foods, missing_values…)       │
└─────────────────────────────────────────────┘
        │  tablas estándar validadas + diario (audit log)
        ▼
┌─────────────────────────────────────────────┐
│  PANTALLA 2 · ANÁLISIS  (Guía 2)            │
│  La cadena: ingesta aparente, escenarios    │
│  de fortificación, riesgo, estimación       │
│  nacional y por grupos, informe final       │
└─────────────────────────────────────────────┘
        │
        ▼
   CIFRAS PARA LA TOMA DE DECISIONES
```

**Esta guía es la Pantalla 1.** Al terminarla tendrá:

1. Las **3 tablas de la encuesta** (`households`, `members`, `acquisitions`).
2. Las **tablas auxiliares** que usted aporta (`unit_factors`, `crosswalk`,
   `composition`, `enrichment`, `vehicles`, `scenarios`, `food_groups`).
3. El **registro de nutrientes** (`nutrient_registry`).
4. Un **diagnóstico honesto**: cuánto de sus datos se pudo usar y qué falta.
5. Un **diario de auditoría** que registra cada decisión del adaptador.

> **Por qué importa tanto esta pantalla.** En proyectos reales, ~80 % del trabajo está
> aquí. Un análisis brillante sobre un cruce mal hecho da cifras falsas. El paquete está
> diseñado para que cada cruce quede validado y contado.

---

## 1. ¿Qué trae una encuesta típica… y qué necesita el paquete?

Una encuesta de gastos y consumo (ENIGH, ENAHO, EPH…) llega como varios archivos:

| Archivo típico | Qué contiene | Problemas habituales |
|---|---|---|
| **Hogares** | Identificador, peso muestral, estrato, conglomerado (PSU), región, área | Pesos con ceros o faltantes; estratos mal nombrados |
| **Nómina de miembros** | Quién vive en la casa: edad, sexo, parentesco, embarazo/lactancia | Edades como texto ("34 años"); sexos con códigos ("1", "M") |
| **Diario de alimentos** | Compras de la semana: alimento, cantidad, unidad, precio | Unidades mezcladas: libras, latas, "manojos", "bolsas", tazas |
| **Recuerdo (30 días)** | Compras menos frecuentes del último mes | Duplicados con el diario; periodos distintos |
| **Autoconsumo / regalos** | Cosechas, trueques, donaciones | Secciones que se solapan con el diario |
| **Gasto** | Monto pagado por cada registro | Moneda local; gasto cero en trueques |

`hcesfort` **no lee esos archivos**. Su trabajo (el *adaptador*) es traducirlos a un
formato fijo: las **tablas estándar**. La regla de oro es:

> **Cada decisión del adaptador se documenta y se anota en el diario de auditoría.**
> Si una regla deja registros fuera (`include = FALSE`, por ejemplo), el porqué queda
> escrito — nunca se borran filas en silencio.

---

## 2. Los contratos: `hces_schema()` es su hoja de especificación

Cada tabla estándar tiene un **contrato de datos**: qué columnas lleva, cuáles son
obligatorias, cuáles aceptan faltantes y qué valores son válidos. Véalo en R:

```r
library(hcesfort)
hces_schema("households")
hces_schema("acquisitions")
hces_schema("crosswalk")
```

Tipos de dato que exige el paquete: `id` (texto o entero — **un factor de R se
rechaza**), `number` (numérico finito), `flag` (lógico `TRUE`/`FALSE`), `text`
(carácter). **Las columnas extra que no están en el esquema se conservan tal cual** —
así puede agregar dominios (`region`, `area`, `expenditure_group`) sin pedir permiso.

### 2.1 Las 3 tablas de la encuesta

**`households`** — una fila por hogar. *Clave: `household_id`.*

| Columna | ¿Obligatoria? | Qué es | Notas |
|---|---|---|---|
| `household_id` | sí | identificador del hogar | mismo tipo (texto o número) en las 3 tablas |
| `weight` | sí | peso muestral (expansión) | > 0 |
| `stratum` | sí | estrato de diseño | sin estratos: una constante |
| `psu` | sí | conglomerado (PSU) | sin conglomerados: use `household_id` |
| `food_module_response` | no | `FALSE` si el hogar no respondió el módulo de alimentos | |
| *(dominios)* | — | `region`, `area`, `expenditure_group`… | columnas extra: se conservan y sirven para estimar por grupos |

**`members`** — una fila por persona. *Clave: `household_id` + `member_id`.*

| Columna | ¿Obligatoria? | Qué es | Notas |
|---|---|---|---|
| `household_id`, `member_id` | sí | identificadores | `member_id` único dentro del hogar (basta un número de fila) |
| `age_years` | sí | edad en años | puede ser `NA` (se cuenta en el diario) |
| `sex` | sí | `"female"` / `"male"` | puede ser `NA` |
| `age_months` | no | edad en meses totales | útil para bebés |
| `pregnant`, `lactating` | no | embarazo / lactancia | |
| `meals_home_share` | no | proporción de comidas hechas en casa | |
| `weight_kg` | no | peso corporal en kg | mejora el cálculo de energía de adultos |

**`acquisitions`** — una fila por alimento adquirido. *Clave: `record_id`.*

| Columna | ¿Obligatoria? | Qué es | Notas |
|---|---|---|---|
| `record_id` | sí | identificador del registro | basta un número de fila |
| `household_id` | sí | hogar que lo adquirió | debe existir en `households` |
| `food_code` | sí | código de alimento de la encuesta | el de SU encuesta, no uno estándar |
| `quantity` | sí (puede ser `NA`) | cantidad en la unidad reportada | los faltantes se cuentan, no se inventan |
| `unit` | sí (puede ser `NA`) | unidad reportada (`"lb"`, `"l"`, `"can"`…) | se cruza con `unit_factors` |
| `section` | sí | módulo o sección del cuestionario | `"diary"`, `"recall_30d"`, `"own_production"`… |
| `period_days` | sí | días que cubre la cantidad reportada | **el adaptador documenta su regla** (7 para diario semanal, 30 para recuerdo mensual…) |
| `include` | sí | `FALSE` si la regla de combinación de secciones lo deja fuera | **el adaptador documenta su regla** |
| `origin` | no | `"purchase"`, `"own_production"`, `"gift"`… | |
| `household_share` | no | fracción destinada al consumo del hogar | 0 a 1 |
| `fortifiable` | no | ¿el alimento pudo venir fortificado industrialmente? | `FALSE` para autoconsumo o procesamiento artesanal; solo se lee para alimentos que son vehículos |
| `expenditure_lcu` | no | monto pagado, moneda local, por el periodo | sirve para diagnósticos de cobertura por gasto |

### 2.2 Las tablas que usted aporta (no son encuesta)

**`unit_factors`** — la tabla de conversiones a gramos. *Clave: `unit` + `food_code`.*

| Columna | Qué es |
|---|---|
| `unit` | la unidad como la escribe la encuesta |
| `food_code` | alimento específico, o `NA` = regla genérica para todos |
| `factor` | gramos (o mL, o piezas) que equivale **una** unidad |
| `factor_type` | `"mass_g"`, `"volume_ml"` o `"count"` |
| `density_g_ml` | densidad, necesaria para filas de volumen (1 L de leche ≠ 1 kg) |
| `piece_weight_g` | peso de una pieza, necesario para filas de conteo (1 huevo ≈ 50 g) |
| `source` | de dónde salió el factor |

**`crosswalk`** — el puente: alimento de la encuesta → fila de la tabla de composición.
*Clave: `food_code`.*

| Columna | Qué es |
|---|---|
| `food_code` | código de la encuesta |
| `composition_id` | fila de `composition`; `NA` = sin equivalente encontrado |
| `match_type` | tipo de equivalencia (`"exact"`, `"similar"`, `"proxy"`…); obligatorio si `validated` es `TRUE` |
| `validated` | **solo las filas validadas entran al cálculo** |
| `edible_portion` | fracción comestible (0–1]: quita cáscara, hueso, espinas |
| `yield_factor` | opcional: gramos de alimento de composición por gramo comprado (mermas de cocción) |

**`composition`** — cuánto nutriente aporta cada alimento. *Clave: `composition_id`.*

| Columna | Qué es |
|---|---|
| `composition_id` | identificador del alimento de composición |
| `<nutriente>_<unidad>` | por cada nutriente del registro: contenido **por 100 g comestibles** (`iron_mg`, `folate_ug_dfe`…) |
| `basis` | siempre `"per_100g_edible"` |
| `food_state` | `"raw"`, `"cooked"`, `"as_consumed"` o `"unknown"` |
| `source` | tabla de composición y edición (la nacional, si existe) |
| `fortified` | `TRUE` si la fila describe un alimento ya enriquecido |

**`composition_fills`** *(opcional)* — valores para llenar huecos, cada uno con su
fuente ("prestado de alimento similar", "cero en vegetales sin procesar"). Nunca
rellene un hueco sin anotar de dónde salió el valor.

**`enrichment`** — lo que la industria **ya** agrega hoy, para poder quitarlo.
*Clave: `composition_id` + `nutrient`.* Dos reglas, elige una:
- **Regla de par**: `enriched_ref_id` + `unenriched_ref_id` + `ingredient_fraction`
  ("esta pasta se hace 100 % con la harina enriquecida C90").
- **Cantidad agregada**: `added` ("este cereal aporta 10 mg de hierro por 100 g
  añadidos").

**`vehicles`** — qué alimentos son vehículos de fortificación. *Clave: `food_code` +
`vehicle`.*

| Columna | Qué es |
|---|---|
| `food_code` | el alimento de la encuesta (el pan, por ejemplo) |
| `vehicle` | el vehículo (la harina de trigo dentro del pan) |
| `vehicle_fraction` | fracción del alimento que es vehículo (el pan ≈ 0.6–0.7 harina) |
| `vehicle_group` | vehículos que comparten una sustancia (harina, pan y pasta: grupo "wheat_flour") |
| `source` | origen de la fracción (`"SOURCE PENDING"` se acepta y se cuenta) |

**`scenarios`** — los "¿qué pasaría si…?". *Clave: `scenario` + `vehicle` + `nutrient`.*

| Columna | Qué es |
|---|---|
| `scenario` | nombre del escenario (`"wheat_flour"`, `"plus_rice"`…) |
| `vehicle` | vehículo que se fortifica |
| `nutrient` | nutriente del registro |
| `level_mg_kg` | nivel agregado, mg por kg de vehículo |
| `level_basis` | `"nutrient"` (el nivel es el nutriente) o `"compound"` (es el compuesto: sulfato ferroso, ácido fólico…) |
| `compound` | nombre del compuesto (opcional) |
| `form` | forma del nutriente, requerido si la unidad es un equivalente (DFE, RAE) |
| `nutrient_fraction` | masa de la forma por masa de compuesto (solo con `level_basis = "compound"`) |
| `compliance` | fracción realmente fortificada; si falta, se asume 1 **y se anota en el diario** |
| `source` | norma o documento del nivel |

**`food_groups`** — clasificación por grupos de alimentos. *Clave: `food_code`.*

---

## 3. Mini-ejemplo: una encuesta inventada de 3 hogares

Antes de enfrentarse a 2 000 hogares, veamos el objetivo con una encuesta mínima. Estas
tablas son las del sistema de pruebas del paquete (datos inventados, no reales) y
**pasan la validación oficial**, así que usted puede copiarlas y ejecutarlas:

```r
library(hcesfort)

# --- 3 tablas de la encuesta -------------------------------------------
households <- data.frame(
  household_id = 1:3, weight = c(100, 200, 300), stratum = c(1L, 1L, 2L),
  psu = 1:3, region = c("north", "north", "south")
)
members <- data.frame(
  household_id = c(1L, 1L, 2L, 2L), member_id = c(1L, 2L, 1L, 2L),
  age_years = c(34, NA, 70, 5), sex = c("female", "male", NA, "female")
)
acquisitions <- data.frame(
  record_id = 1:4, household_id = c(1L, 1L, 2L, 2L),
  food_code = c("rice", "oil", "rice", "beans"),
  quantity = c(2, NA, 1, 0.5), unit = c("lb", "l", NA, "kg"),
  section = "diary", period_days = 7,
  include = c(TRUE, TRUE, TRUE, FALSE)
)

# --- validar las tres juntas -------------------------------------------
survey <- validate_survey(households, members, acquisitions)
audit_log(survey$households)
```

Fíjese en los "defectos" a propósito — exactamente lo que trae una encuesta real:

- 1 persona sin edad y 1 sin sexo → el paquete las **cuenta** como faltantes.
- 1 compra sin cantidad y 1 sin unidad → también se cuentan.
- 1 registro con `include = FALSE` → la regla de secciones del adaptador lo dejó fuera,
  y el porqué queda documentado.

Y las tablas auxiliares del mismo ejemplo:

```r
unit_factors <- data.frame(
  unit = c("lb", "lb", "l", "piece"),
  food_code = c(NA, "rice", NA, "egg"),
  factor = c(453.6, 453.6, 1000, 1),
  factor_type = c("mass_g", "mass_g", "volume_ml", "count"),
  density_g_ml = NA_real_, piece_weight_g = c(NA, NA, NA, 50),
  source = "invented"
)
crosswalk <- data.frame(
  food_code = c("rice", "oil", "beans"),
  composition_id = c("C01", "C02", NA),
  match_type = c("exact", NA, NA), validated = c(TRUE, FALSE, FALSE),
  edible_portion = c(1, NA, 0.9)
)
```

En `crosswalk`: "beans" no tiene equivalente en composición (queda pendiente), y "oil"
tiene fila pero **no está validada** — las dos cosas se reflejan en los diagnósticos de
la sección 5. Así se ven, en miniatura, los problemas de un cruce real.

---

## 4. Paso a paso: escribir su adaptador

### Paso 0 — Escriba primero sus REGLAS (antes de programar)

El paquete exige tres reglas del adaptador, documentadas. Redáctelas en un comentario o
en un archivo `REGLAS.md`:

1. **Regla de periodo** (`period_days`): ¿la cantidad del diario cubre 7 días? ¿el
   recuerdo cubre 30? ¿o los días con registro? La encuesta lo sabe; el adaptador lo
   fija y lo documenta.
2. **Regla de combinación de secciones** (`include`): si un alimento aparece en el
   diario Y en el recuerdo, ¿cuál gana? ¿se suman? ¿se deja uno fuera? Ejemplo típico:
   "el recuerdo entra solo para alimentos no listados en el diario".
3. **Regla de fortificabilidad** (`fortifiable`): un alimento de autoconsumo o
   procesado artesanalmente **no pudo estar fortificado por la industria** →
   `fortifiable = FALSE`. Solo se lee para alimentos que son vehículos.

### Paso 1 — `households`

```r
households <- datos_crudos_hogares |>
  transform(
    household_id = as.character(id_hogar),   # el tipo debe coincidir en las 3 tablas
    weight       = peso_final,
    stratum      = interaction(region, area, drop = TRUE),
    psu          = conglomerado
  )
households$region <- datos_crudos_hogares$region   # dominios: columnas extra
```

Consejos: sin estratos use una constante; sin conglomerados use `household_id` como
`psu`. No redondee los pesos.

### Paso 2 — `members`

```r
members <- data.frame(
  household_id = nomina$id_hogar,
  member_id    = nomina$numero_persona,
  age_years    = suppressWarnings(as.numeric(nomina$edad)),
  sex          = c("male", "female")[match(nomina$sexo, c("M", "F"))],
  pregnant     = nomina$embarazada == "Sí",
  lactating    = nomina$lactancia == "Sí"
)
```

Edades faltantes o sexos faltantes: **déjelos como `NA` y siga**. El paquete los cuenta
y, si un hogar pierde a su mujer adulta, simplemente no tendrá equivalentes calculables
— con su caso anotado en el diario. No invente datos.

### Paso 3 — `acquisitions`

Aquí viven las tres reglas del Paso 0:

```r
acquisitions <- data.frame(
  record_id    = seq_len(nrow(diario)),
  household_id = diario$id_hogar,
  food_code    = diario$cod_alimento,
  quantity     = diario$cantidad,
  unit         = diario$unidad,        # tal como la reporta la encuesta
  section      = diario$seccion,       # "diary", "recall_30d", "own_production"...
  period_days  = ifelse(diario$seccion == "diary", 7, 30),  # REGLA 1
  include      = !duplicado_secciones(diario),               # REGLA 2
  origin       = diario$origen,        # "purchase", "own_production", "gift"
  fortifiable  = diario$origen == "purchase",                # REGLA 3
  expenditure_lcu = diario$monto_pago
)
```

Si su encuesta tiene registros de autoconsumo o regalos, **no los elimine**: póngales su
`section` y `origin` y deje que la regla de `include` decida. Así todo queda contado.

### Paso 4 — `unit_factors` (la conversión a gramos)

Construya una tabla con **una fila por unidad usada en la encuesta**:

1. Liste las unidades: `table(acquisitions$unit, useNA = "ifany")`.
2. Para cada unidad, decida su `factor` y `factor_type`.
3. Unidades de volumen (`"l"`, `"cup"`): necesitan `density_g_ml` **por alimento**
   (1 taza de arroz ≠ 1 taza de leche). Si no tiene la densidad de un alimento,
   deje la conversión sin hacer — el paquete la contará como no convertida.
4. Unidades de conteo (`"piece"`, `"can"`, `"bunch"`): necesitan `piece_weight_g`.
   Las latas pueden llevar un factor genérico de gramos si su contenido es estándar.
5. Unidades sin factor posible (`"sack"`, `"bundle"`): déjelas sin fila. El registro
   quedará sin convertir y aparecerá en los diagnósticos. **Es preferible a inventar.**

Regla de prioridad: `convert_units(..., priority = "food")` usa primero el factor
específico del alimento y luego el genérico; con `priority = "generic"` al revés.
Escriba cuál usará y por qué.

### Paso 5 — Registro de nutrientes + `composition`

```r
nutrients <- nutrient_registry(c(
  energy = "kcal", iron = "mg", zinc = "mg",
  folate = "ug_dfe", vitamin_a = "ug_rae"
))
```

Los nombres de columna de composición llevan la unidad dentro: `iron_mg`,
`folate_ug_dfe`. Luego, con la tabla de composición de su país (o una reconocida,
citando edición y página en `source`):

- Una fila por alimento de composición; contenido **por 100 g comestibles**.
- `food_state`: crudo, cocido o tal como se consume — sea consistente.
- Si va a calcular niveles superiores (UL) de vitamina A o folato, agregue las columnas
  de formas: `retinol_ug`, `folic_acid_ug` (el UL se aplica a la forma, no al total).
- Huecos: use `fill_composition()` con una tabla `composition_fills` y **fuente por
  valor**, o déjelos como `NA` (se cuentan por nutriente).

### Paso 6 — `crosswalk` (el trabajo artesanal)

Empareje cada `food_code` de la encuesta con un `composition_id`:

1. Empiece por los nombres exactos (`match_type = "exact"`).
2. Los casi-iguales quedan `"similar"`; los sustitutos razonables, `"proxy"`.
3. **`validated = TRUE` solo cuando un revisor humano aprobó el par.** Las filas no
   validadas existen pero no entran al cálculo.
4. `edible_portion`: cáscaras, huesos, espinas. Si lo ignora, ponga 1 y anótelo.
5. Pase revisión con el auditor del paquete:

```r
crosswalk <- check_crosswalk(
  crosswalk, composition, nutrients,
  grams = grams,                                   # opcional: agrega los gramos en juego
  review_types = c("similar", "proxy"),            # marcas para revisión humana
  ranges = data.frame(column = "iron_mg", min = 0, max = 15)
)
```

`check_crosswalk()` devuelve el cruce con marcas de revisión: tipos dudosos, valores
imposibles, alimentos sin par. **Esta tabla es la cola de trabajo humana**: resuélvala
antes de pasar a la Pantalla 2.

### Paso 7 — `enrichment`, `vehicles`, `scenarios`, `food_groups`

- **`enrichment`**: investigue qué marcas del mercado ya vienen enriquecidas (leyes de
  enriquecimiento del país, etiquetas). Sin reglas, `unfortified_baseline()` no quita
  nada — pero entonces su "línea base" ya incluye la fortificación actual.
- **`vehicles`**: qué alimentos son candidatos a fortificarse y qué fracción son el
  vehículo (pan → harina ≈ 0.6–0.7). Fuente de cada fracción.
- **`scenarios`**: los niveles salen de normas (OMS 2009 para harinas —
  `who2009_levels()` ayuda a elegirlos según disponibilidad per cápita), no de la
  imaginación. Documente cada nivel.
- **`food_groups`**: clasifique cada alimento (cereales, tubérculos, carnes…); el paquete
  no impone ninguna clasificación.

### Paso 8 — Validar TODO

```r
survey  <- validate_survey(households, members, acquisitions)
uf      <- validate_unit_factors(unit_factors)
cw      <- validate_crosswalk(crosswalk)
comp    <- validate_composition(composition, nutrients)
enr     <- validate_enrichment(enrichment, nutrients)
veh     <- validate_vehicles(vehicles)
sc      <- validate_scenarios(scenarios, nutrients)
fg      <- validate_food_groups(food_groups)
```

Cada `validate_*` devuelve la tabla limpia **o un error con clase** que dice qué celda
falla. Los valores imposibles (una cantidad negativa, una porción comestible de 5) son
**errores**: corríjalos. Los valores faltantes (`NA`) se **cuentan** en el diario y se
sigue.

### Paso 9 — Anotar sus decisiones en el diario

```r
acquisitions <- audit_record(
  acquisitions, step = "adaptador", kind = "excluded",
  cause = "section_combination_rule",
  n_records = 234, n_households = 180L,
  detail = "recall duplica alimentos del diario"
)
```

Si un `dplyr` intermedio borra el diario, recupérelo: `restore_audit(tabla, original)`.

### Paso 10 — Diagnóstico: ¿cuánto de mis datos sirve?

Con las tablas ya en la cadena mínima (gramos + cruce de composición) corra los
diagnósticos de calidad:

```r
grams   <- convert_units(acquisitions, unit_factors, priority = "food")
content <- link_composition(grams, crosswalk, composition, nutrients)

linkage_ladder(content, households)   # cuánto se conserva en cada paso del cruce
unmatched_foods(content, households)  # cola de trabajo: alimentos sin equivalente
missing_values(content, households)   # por nutriente: huecos y su cobertura
```

- **`linkage_ladder()`** muestra, paso a paso, qué porcentaje de registros, gramos y
  gasto sobrevive hasta el cruce validado. Si la escalera se desploma en un paso, ahí
  está su problema.
- **`unmatched_foods()`** lista los alimentos pendientes ordenados por los gramos que
  pesan — resuélvalos por orden y vea cómo sube la cobertura.
- **`missing_values()`** dice, por nutriente, qué alimentos tienen hueco y cuánto
  subiría la cobertura al llenarlos (un nutriente concentrado en pocos alimentos puede
  tener cobertura engañosa).

Con el diseño muestral puede además estimar el peso de lo no vinculado en la población:

```r
design <- as_hces_design(households, lonely_psu = "adjust")
estimate_unlinked(design, content, measure = "grams")        # nacional
estimate_unlinked(design, content, by = "region", measure = "grams")  # por dominio
```

**El veredicto final de preparación** (`readiness_inventory()` + `readiness_checks()` +
`readiness_verdict()`) necesita además una primera corrida de la ingesta base, así que
se calcula al inicio de la **Guía 2** (Pantalla 2): allí se decide qué secciones del
informe se pueden publicar.

---

## 5. Errores comunes y cómo evitarlos

| Síntoma | Causa típica | Solución |
|---|---|---|
| Error `hcesfort_error_join`: `household_id` de otro tipo | unas tablas con texto y otras con números | unifique el tipo antes de validar |
| Filas huérfanas: "belong to no household" | `members` o `acquisitions` con hogares que no están en `households` | agregue los hogares o quite las filas **y diga por qué** en el diario |
| Muchos registros sin convertir | unidades sin factor (latas, manojos) | complete `unit_factors` con pesos por pieza o densidades |
| Cobertura de cruce baja | `crosswalk` sin validar o sin equivalente | trabaje la cola de `unmatched_foods()` |
| `validate_*` rechaza un factor de R | R convirtió texto en factor al leer el CSV | `read.csv(..., stringsAsFactors = FALSE)` o `as.character()` |
| Un hogar no tiene AFE | personas sin edad/sexo válidas | revise el archivo de miembros; si el dato no existe, déjelo así (queda contado) |
| "No sé qué columna pide esta función" | — | `hces_schema("nombre_de_la_tabla")` |

---

## 6. Lista de verificación de la Pantalla 1

Antes de pasar a la Guía 2, todo esto debería ser cierto:

- [ ] Las 3 reglas del adaptador (periodo, secciones, fortificabilidad) están escritas
      en un documento y aplicadas en las columnas `period_days`, `include`, `fortifiable`.
- [ ] `validate_survey()` y todos los `validate_*` corren sin error.
- [ ] `table(grams$grams_status)` muestra un porcentaje alto de `"converted"`.
- [ ] `table(content$composition_status)` muestra un porcentaje alto de `"linked"`.
- [ ] La cola de `unmatched_foods()` está revisada por un humano (pares validados con
      `validated = TRUE` y `match_type` documentado).
- [ ] Los huecos de `missing_values()` están llenados con fuente, o aceptados y contados.
- [ ] Cada nivel de `scenarios` tiene `source` (norma o documento real).
- [ ] Cada `unit_factors` y `vehicles` tiene `source` (o `"SOURCE PENDING"` explícito).
- [ ] El diario (`audit_log`) de cada tabla refleja las exclusiones del adaptador con
      `audit_record()`.
- [ ] Los pesos, estratos y PSU de `households` están completos y son los oficiales.

✅ ¿Todo en verde? Pase a la **Guía 2 · Análisis**.

---

## 7. El ejemplo completo como modelo

`hces_example` (el dataset inventado del paquete) **es un adaptador terminado**: 2 000
hogares, 6 estratos, 200 PSUs, las 11 tablas, defectos reales sembrados a propósito
(edades faltantes, unidades sin conversión, alimentos sin cruce, registros extremos).
Su generador está en `data-raw/hces_example.R` y su lista de alimentos en
`data-raw/example_foods.csv` — **léalo como el modelo de cómo estructurar el suyo**.

```r
data(hces_example)
names(hces_example)   # las 11 tablas
str(hces_example$acquisitions)
```

La Guía 2 usa exactamente este ejemplo para el análisis.

---

*Esta es la Pantalla 1 (preprocesamiento). La Pantalla 2 (análisis para la toma de
decisiones) está en [`guia-2-analisis.md`](guia-2-analisis.md). Una introducción más
suave al paquete está en [`tutorial-principiantes.md`](tutorial-principiantes.md).*
