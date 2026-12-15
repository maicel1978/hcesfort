# Tutorial para principiantes: el paquete `hcesfort`

*Un recorrido paso a paso, sin conocimientos previos de nutrición ni de encuestas.*

> **Aviso importante — léelo primero.** `hcesfort` es un paquete **experimental e
> incompleto** (versión `0.0.0.9000`, antes de su primera versión pública). Sirve para
> aprender y para trabajar con datos de práctica, pero **todavía puede cambiar**: nombres
> de funciones, argumentos y salidas pueden ser distintos en versiones futuras. Todas las
> cifras que produce son **cifras de tamizaje** (para comparar escenarios entre sí), no
> prevalencias oficiales de desnutrición. El paquete nunca debe ser la única fuente de una
> cifra oficial.

---

## 1. ¿De qué trata este paquete?

Imagina que un país hace una encuesta y les pregunta a miles de familias: *"¿qué alimentos
compraron, produjeron o recibieron esta semana?"*. Eso es una **encuesta de consumo y
gasto de los hogares** (en inglés, *HCES*).

Con esa información uno puede hacerse tres preguntas:

1. **¿Cuánto hierro, zinc, folato y vitamina A "llega" a cada hogar?** — no cuánto come
   cada persona exactamente, sino cuánto aportan los alimentos que el hogar adquirió,
   dividido entre las "bocas" de la casa.
2. **¿Qué pasaría si se agregaran vitaminas y minerales a la harina, el arroz, el azúcar
   o el aceite?** — es decir, simular un programa de **fortificación de alimentos**.
3. **¿Cuántos hogares quedarían por debajo de lo que necesitan (o por encima de lo
   seguro) en cada escenario?** — respetando el diseño de la encuesta (pesos, estratos,
   conglomerados) para que las cifras representen al país.

`hcesfort` hace exactamente eso, paso a paso, y **anota en un "diario" (log de auditoría)
cada exclusión, cada supuesto y cada dato que faltaba**, para que nada se pierda en
silencio.

### Lo que el paquete NO es

- No es una tabla de composición de alimentos: usted trae la suya.
- No es un programa estadístico general: hace una cadena concreta de análisis.
- No reemplaza al juicio de un experto: automatiza cálculos y deja rastro de cada
  decisión.

### Los tres principios del diseño

- **No conoce ninguna encuesta en particular.** Cada encuesta se "adapta" a unas tablas
  estándar (ver sección 4). El núcleo del paquete siempre es el mismo.
- **No trae datos reales.** Solo trae tablas de referencia pequeñas (con su fuente
  documental) y un **ejemplo inventado** para practicar.
- **Se conecta, no compite.** Entra y salen tablas normales de R (`tibbles`), y la
  estimación usa los paquetes `survey` y `srvyr`, los estándares en encuestas complejas.

---

## 2. Palabras que hay que conocer (glosario)

No hace falta memorizarlo: vuelve aquí cuando lo necesites.

| Palabra | Qué significa, en una frase |
|---|---|
| **R** | Un lenguaje de programación para estadística, gratis. |
| **Paquete** | Un conjunto de funciones de R que se instala y se carga con `library()`. |
| **Función** | Una "máquina" a la que le das datos (los *argumentos*) y devuelve un resultado. Ejemplo: `convert_units(...)` convierte kilos y libras a gramos. |
| **Argumento** | Cada dato que le pasas a una función, con su nombre. Ejemplo: `priority = "food"`. |
| **Tabla (data frame / tibble)** | Una hoja de cálculo dentro de R: filas = registros, columnas = variables. |
| **HCES** | *Household Consumption and Expenditure Survey*: encuesta que registra lo que los hogares adquirieron (compras, cosechas, regalos). En México se parecería a la ENIGH. |
| **Micronutriente** | Un nutriente que el cuerpo necesita en cantidades pequeñas: hierro, zinc, folato, vitamina A… |
| **EAR** | *Estimated Average Requirement*: la cantidad diaria que cubre las necesidades de la mitad de las personas. Es el umbral para calcular "cuántos se quedan cortos". |
| **UL** | *Tolerable Upper Intake Level*: el tope seguro. Más de esto, de forma habitual, puede ser dañino. |
| **DFE** | *Dietary Folate Equivalents*: equivalentes de folato. El ácido fólico de los alimentos fortificados "vale más" que el folato natural (1 µg de ácido fólico = 1.7 µg DFE). |
| **RAE** | *Retinol Activity Equivalents*: equivalentes de vitamina A. El betacaroteno de las verduras "vale menos" que el retinol. |
| **Ingesta aparente** | Lo que los alimentos del hogar aportan, dividido entre sus miembros según necesidades. **No** es lo que come cada persona: es un promedio del hogar. |
| **AFE (equivalente adulto)** | Una "persona tipo" (una mujer adulta de referencia). Una familia con dos adultos y un niño puede valer, digamos, 2.3 AFE. La comida del hogar se divide entre esos 2.3. |
| **Vehículo de fortificación** | El alimento al que se le agregan nutrientes: harina de trigo, arroz, azúcar, aceite… |
| **Escenario** | Un "¿qué pasaría si…?" con niveles concretos de fortificación (por ejemplo: hierro 30 mg por kg de harina). |
| **Cumplimiento (compliance)** | Qué porcentaje del vehículo realmente está fortificado. Si se promete 100 % pero solo se cumple el 80 %, eso se modela. |
| **Diseño muestral complejo** | Las encuestas nacionales no preguntan a todo el mundo: usan **pesos** (cuántos hogares representa cada uno), **estratos** (agrupaciones geográficas) y **PSU** (conglomerados o "manzanas" muestreadas). Ignorar esto da cifras equivocadas. |
| **Dominio** | Un subgrupo del que se quiere una cifra aparte: región norte, área urbana, quintil de gasto… |
| **Log de auditoría** | El "diario" del análisis: qué recibió cada paso, qué excluyó, qué marcó y qué supuso. Se consulta con `audit_log()`. |
| **Tablas estándar** | Las 3 tablas de la encuesta + 6 tablas auxiliares con nombres y columnas fijas que el paquete exige (`households`, `members`, `acquisitions`, etc.). |
| **Adaptador** | El código (de usted) que traduce los archivos crudos de una encuesta real a las tablas estándar. El paquete no incluye ninguno todavía. |

---

## 3. Instalación y primer contacto

Necesita **R** (gratis, de <https://cran.r-project.org>) y, recomendado, **RStudio**.

```r
# 1. Una sola vez en la vida: instalar el instalador de paquetes "pak"
# install.packages("pak")

# 2. Instalar hcesfort desde GitHub
pak::pak("maicel1978/hcesfort")

# 3. Cargar el paquete en cada sesión de trabajo
library(hcesfort)
```

Compruebe que funciona:

```r
data(hces_example)   # carga el ejemplo inventado
names(hces_example)  # lista las 11 tablas del ejemplo
```

Si algo falla aquí, el problema es de instalación, no del tutorial. Revise que tiene la
versión de R que pide el paquete (`R >= 4.1.0`).

---

## 4. Los datos de práctica: `hces_example`

`hces_example` es una encuesta **completamente inventada** (2 000 hogares ficticios) que
viaja dentro del paquete para practicar. **Ningún dato es real.** Tiene 11 tablas:

| Tabla | Qué contiene | Ejemplo de fila |
|---|---|---|
| `households` | Los hogares: identificador, **peso muestral**, **estrato**, **PSU**, región, área urbana/rural, quintil de gasto. | hogar 101, peso 750, estrato 3, región norte |
| `members` | Las personas de cada hogar: edad, sexo, si está embarazada o dando pecho. | hogar 101, persona 2, 34 años, mujer |
| `acquisitions` | **El corazón de la encuesta**: cada alimento que el hogar adquirió, cuánto, en qué unidad (libras, piezas, latas…), durante cuántos días, y de dónde vino (compra, cosecha, regalo). | hogar 101, arroz, 2, "lb", 7 días |
| `unit_factors` | La tabla de conversiones: 1 libra = 453.6 g, 1 lata = X gramos, 1 pieza = Y gramos. | "lb" → 453.6 g |
| `crosswalk` | El puente entre los nombres de la encuesta y las tablas de composición: "arroz" → alimento C01, con la parte comestible (cáscara, hueso…). | "rice" → C01, comestible 100 % |
| `nutrients` | El registro de nutrientes: qué nutrientes se analizan y en qué unidad (hierro en mg, folato en µg DFE…). | folate = "ug_dfe" |
| `composition` | Cuánto de cada nutriente aporta cada alimento por 100 g comestibles. | C01: hierro 0.8 mg/100 g |
| `enrichment` | Lo que la industria ya le agrega hoy a algunos alimentos (enriquecimiento), para poder quitarlo y partir de "cero fortificación". | la pasta enriquecida C04 |
| `vehicles` | Qué alimentos son "vehículos" de fortificación y qué fracción del alimento es el vehículo (el pan es 70 % harina de trigo). | bread → wheat_flour, 0.70 |
| `scenarios` | Los escenarios "¿qué pasaría si…?" y sus niveles de fortificación (mg por kg de vehículo). | wheat_flour: hierro 30 mg/kg |
| `food_groups` | Clasificación de cada alimento en grupos (cereales, tubérculos, carnes…) para análisis por grupo. | rice → cereals |

El ejemplo tiene **5 nutrientes** (energía, hierro, zinc, folato, vitamina A) y
**5 escenarios** (`wheat_flour`, `plus_maize`, `plus_rice`, `plus_sugar`, `plus_oil`), más
el escenario `baseline` (sin fortificar) que el paquete agrega solo.

Para ver cualquier tabla:

```r
head(hces_example$acquisitions)  # primeras filas de las compras
str(hces_example$households)     # estructura de los hogares
```

---

## 5. El plan completo en un vistazo

Toda la análisis es una **cadena**: cada paso recibe la salida del anterior. Este es el
mapa; en la sección 6 se recorre despacio.

```
 0. nutrient_registry()        → qué nutrientes y unidades analizamos
 1. unfortified_baseline()     → composición "cero fortificación"
 2. convert_units()            → compras convertidas a GRAMOS
 3. link_composition()         → cada gramo sabe qué nutrientes aporta
 4. adult_equivalents()        → cuántas "personas tipo" (AFE) hay en cada hogar
    (reference_energy() define a la persona tipo)
 5. apparent_intake()          → nutrientes por AFE por día en cada hogar
 6. vehicle_coverage()         → qué vehículos consume cada hogar
 7. apply_scenario()           → qué pasaría con la fortificación
 8. inadequacy() / above_ul()  → probabilidad de quedar corto / pasar del tope
 9. as_hces_design() + estimate_households()  → cifras nacionales y por dominio
10. audit_log()                → el diario completo del análisis
```

La regla de oro: **cada tabla que sale lleva dentro su log de auditoría**. Si un paso
excluye registros, queda anotado; nada desaparece en silencio.

---

## 6. El recorrido paso a paso

Los códigos de este tutorial están copiados del `README` y de la viñeta oficial del
paquete (`vignettes/getting-started.Rmd`), así que son el análisis "de verdad", no una
versión simplificada. Cópielos en R y ejecútelos en orden.

### Paso 0 — Cargar el paquete y el ejemplo

```r
library(hcesfort)
ex <- hces_example
names(ex)
```

### Paso 1 — El registro de nutrientes

Antes que nada se declara **qué** se va a medir y en qué unidades. Los nombres de las
columnas de nutrientes llevan la unidad dentro (`iron_mg`, `folate_ug_dfe`), para que
nunca haya confusiones.

```r
nutrients <- nutrient_registry(ex$nutrients)
nutrients
```

En el ejemplo esto dice: energía en kcal, hierro y zinc en mg, folato en µg DFE y vitamina
A en µg RAE.

### Paso 2 — La línea de base sin fortificar

Hoy, algunos alimentos ya vienen **enriquecidos** (por ejemplo, la pasta). Para simular
*"¿y si empezamos a fortificar desde cero?"* hay que quitar primero lo que la industria
agrega. Eso hace `unfortified_baseline()`:

```r
baseline <- unfortified_baseline(ex$composition, ex$enrichment, nutrients)
```

Las filas corregidas quedan marcadas en la columna `baseline_status`
(`enrichment_removed`). Si su encuesta no tiene enriquecimiento previo, pase una tabla de
`enrichment` sin filas y no se quita nada.

### Paso 3 — Convertir todo a gramos

Las encuestas dicen "2 libras de arroz", "3 latas", "1 manojo". El paquete necesita
gramos:

```r
grams <- convert_units(ex$acquisitions, ex$unit_factors, priority = "food")
table(grams$grams_status)
audit_log(grams)
```

- `priority = "food"` significa: si existe una conversión **específica para ese alimento**,
  gana sobre la genérica. El argumento es obligatorio porque es una decisión suya.
- La columna `grams_status` dice `"converted"` cuando todo salió bien, o el motivo si no
  se pudo convertir (por ejemplo, que faltaba la conversión de esa unidad).

### Paso 4 — Cruzar con la tabla de composición

Cada alimento en gramos se "cruza" con `crosswalk` (¿a qué fila de composición
corresponde?) y con `composition` (¿cuántos nutrientes aporta?):

```r
content <- link_composition(grams, ex$crosswalk, baseline, nutrients)
table(content$composition_status)
```

`composition_status == "linked"` significa: cruce completo. Los demás casos dicen el
motivo (alimento sin equivalente en la tabla de composición, sin parte comestible
declarada…). **Un alimento sin cruzar no aporta nutrientes**, y eso se contará como
cobertura insuficiente más adelante si son muchos.

### Paso 5 — Los equivalentes de adulto (AFE)

La comida del hogar se divide entre sus miembros **según sus necesidades de energía**: un
hombre adulto activo "pesa" más que un bebé. La persona de referencia es una mujer adulta
de 25 años, 55 kg y actividad física moderada, cuya necesidad se calcula con las ecuaciones
oficiales FAO/WHO/UNU 2004:

```r
# La persona tipo: ~2.291 kcal al día
reference <- reference_energy("female", 25, weight_kg = 55, pal = 1.76)

afe <- adult_equivalents(
  ex$members,
  reference_kcal = reference,
  weight_kg = c(female = 55, male = 65),  # peso promedio de los adultos
  pal = 1.76,                             # nivel de actividad física
  infant_food_share = 1,                  # los bebés comen de la comida del hogar
  pregnancy_kcal = 0,                     # en el ejemplo se simplifica a 0
  lactation_kcal = 0
)
```

Sale una tabla con **una fila por hogar** y la suma de AFE de sus miembros. Notas:

- `pal` es el *Physical Activity Level*: 1.76 corresponde a actividad moderada (el valor
  del ejemplo y del análisis original).
- `infant_food_share`, `pregnancy_kcal` y `lactation_kcal` son **decisiones explícitas**:
  el paquete no las esconde con valores por defecto. Si su encuesta tiene bebés o mujeres
  embarazadas, debe pensar estos números (hay guía en `?adult_equivalents` y valores en la
  tabla `ref_energy_additions`).

### Paso 6 — La ingesta aparente

El gran momento: nutrientes del hogar divididos entre sus AFE y los días del periodo:

```r
intake <- apparent_intake(content, afe, ex$households)
table(intake$intake_status)
head(intake[intake$intake_status == "estimated", 1:6], 3)
```

- Una fila **por hogar** (la unidad de análisis es el hogar, no la persona).
- `intake_status == "estimated"`: cálculo completo. Los demás valores explican por qué no
  (hogar sin compras registradas, sin AFE calculable…), y esos hogares quedan con `NA`.
- Columnas típicas: `energy_kcal`, `iron_mg`, `zinc_mg`, `folate_ug_dfe`,
  `vitamin_a_ug_rae` — todo **por AFE por día**.

### Paso 7 — ¿Qué vehículos consume cada hogar?

Para simular fortificación hay que saber qué hogares adquieren la harina, el arroz, etc.,
y en qué cantidad:

```r
use <- vehicle_coverage(grams, ex$vehicles, afe, ex$households,
                        fortifiable = "use")
table(use$vehicle, use$acquired, useNA = "ifany")
```

- `fortifiable = "use"`: respeta la columna `fortifiable` de las compras (un alimento
  artesanal o de autoconsumo quizás no pudo estar fortificado industrialmente).
- La tabla distingue entre el vehículo **en cualquier forma** (todo el pan) y el vehículo
  **fortificable** (solo la harina industrial dentro del pan).
- `combine = list(any = c("wheat_flour", "sugar"))` (opcional) permite crear grupos de
  vehículos combinados — útil para preguntar "¿qué hogares toman al menos un vehículo?".

### Paso 8 — Los escenarios de fortificación

Con la ingesta base y el uso de vehículos, cada escenario agrega el fortificante **solo a
los gramos fortificables**:

```r
scenarios <- apply_scenario(intake, use, ex$scenarios,
                            compliance_model = "average_content")
unique(scenarios$scenario)
```

- La tabla de salida tiene la ingesta de cada hogar bajo **cada** escenario (`baseline`
  incluido: el mundo sin fortificar).
- `compliance_model = "average_content"` modela cumplimiento parcial: cada gramo lleva
  *cumplimiento × nivel*. La alternativa `"all_or_nothing"` modela que un porcentaje de
  lotes lleva el nivel completo. **El modelo importa** y se anota en el log.
- Con `tapply(scenarios$iron_mg, scenarios$scenario, mean, na.rm = TRUE)` puede ver cómo
  sube el hierro medio escenario por escenario.

### Paso 9 — ¿Cuántos hogares quedan cortos? (y ¿cuántos pasan del tope?)

Ahora vienen las dos preguntas de política pública.

**a) Riesgo de inadecuación** (`inadequacy()`): para cada hogar, la probabilidad de estar
por debajo del EAR. Para la mayoría de nutrientes se usa el método del "punto de corte"
(*EAR cut-point*); **el hierro es especial** (sus necesidades no son simétricas) y usa el
*método de probabilidad* con una distribución de requerimientos y un valor de
biodisponibilidad:

```r
iron <- ref_iron_requirements
iron <- iron[iron$group == "females_menstruating_adult", ]
risk <- inadequacy(
  scenarios, ref_requirements, distribution = list(iron = iron),
  bioavailability = list(iron = 0.10), min_coverage = 0.8,
  min_records_used = 0.8
)
```

- `ref_requirements` es la tabla oficial de EAR y UL que trae el paquete (fuente IOM,
  documentada fila por fila). Puede sustituirla por la de su país.
- `min_coverage = 0.8` y `min_records_used = 0.8` son **puertas de calidad**: si menos del
  0.8 de los gramos tiene valor nutricional conocido (o menos del 0.8 de los registros se
  usó), el paquete se niega a dar un número para ese nutriente. Usted elige los umbrales.
- La columna clave es `p_inadequate` (entre 0 y 1).

**b) ¿Se pasa del nivel seguro?** (`above_ul()`):

```r
ul <- above_ul(scenarios, ref_requirements, min_coverage = 0.8,
               min_records_used = 0.8)
```

Cuidado honesto: los UL son de **adultos**; los niños (los más expuestos al exceso de
cereales fortificados) no quedan evaluados, y el log lo advierte.

### Paso 10 — Estimar para el país (el diseño muestral)

Las cifras anteriores son por hogar. Para decir *"el 34 % de los hogares del país…"* hay
que usar los pesos y el diseño complejo:

```r
design <- as_hces_design(ex$households, lonely_psu = "adjust")
```

(`lonely_psu = "adjust"` decide qué hacer si algún estrato tiene una sola PSU — pasa en
encuestas reales.)

Ahora, estimemos la proporción de hogares por debajo del EAR de folato, por grupo de
gasto:

```r
folate <- risk[risk$nutrient == "folate", ]
by_group <- estimate_households(
  design, folate, "p_inadequate", by = "expenditure_group",
  ci_method = "korn_graubard"
)
by_group <- flag_presentation(by_group)
head(by_group[c("scenario", "expenditure_group", "estimate", "ci_low",
                "ci_high", "n", "presentation")], 5)
```

- `value = "p_inadequate"` es la columna que se estima; `statistic = "proportion"` es el
  default correcto aquí (una probabilidad promedio sobre hogares).
- `by = "expenditure_group"` pide la cifra por dominio (quintiles de gasto). Puede ser
  `"region"`, `"area"`, o varias a la vez.
- `ci_method = "korn_graubard"`: el método de intervalos que los estándares de
  presentación (NCHS) recomiendan para proporciones.
- `flag_presentation()` marca las celdas que los estándares dicen que no deben publicarse
  (muy pocos hogares, intervalos enormes…). Revise `presentation` antes de copiar cifras
  en un informe.

¿Diferencia entre escenarios? Todo con la misma muestra, así que la comparación es
**apareada** y hay una función para eso:

```r
estimate_difference(design, folate, "p_inadequate", reference = "baseline")
```

También puede pedir medias (`statistic = "mean"`, por ejemplo la ingesta media de hierro)
o medianas, y graficar con `ggplot2` — la viñeta oficial incluye un ejemplo de gráfico.

### Paso 11 — El diario de auditoría

Este es el sello del paquete: **cada exclusión queda contada**.

```r
audit_summary(intake)   # resumen: qué excluyó, marcó o rellenó cada paso
log <- audit_log(risk)  # el diario completo, fila por evento
```

Dos cosas que debe mirar siempre:

```r
# 1. La advertencia de fondo: esto NO es ingesta habitual individual
log[log$cause == "apparent_intake_not_usual_intake", c("cause", "detail")]

# 2. Cuánto se perdió en cada paso (conversiones, cruces, cobertura…)
subset(log, kind == "excluded")
```

Si trabaja con una encuesta real, el adaptador también puede anotar sus propios pasos con
`audit_record()`, y `restore_audit()` recupera el log si un `dplyr` lo pierde.

---

## 7. La receta completa copiable

Todo lo anterior en un solo bloque, para pegar en R de una vez (es el ejemplo del README):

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

> Nota: observe que este bloque pasa `baseline` a `link_composition()`, no la composición
> original. Es intencional: `apply_scenario()` exige que la ingesta esté construida sobre
> la línea de base sin fortificar.

---

## 8. Cómo leer los resultados con honestidad

Los métodos (punto de corte EAR y método de probabilidad para el hierro) están definidos
para la **ingesta habitual de personas**. Una encuesta de hogares registra lo que el
hogar *adquirió*, no lo que cada persona come todos los días. `hcesfort` aplica los
métodos a la ingesta aparente sin ajuste, y por eso:

- las cifras describen **hogares, no personas** (la comida se reparte en proporción a las
  necesidades energéticas — un supuesto, no un hecho);
- la frecuencia de compra y las existencias en almacén agregan "ruido": la proporción por
  debajo del EAR tiende a moverse hacia el 50 % y la proporción sobre el UL tiende a
  subir;
- los UL son de adultos: los niños no quedan evaluados;
- con cumplimiento parcial, la proporción sobre el UL queda subestimada (el mismo
  escenario con cumplimiento 1 da su cota superior).

Por eso las cifras sirven para **comparar escenarios sobre los mismos datos**, no como
prevalencias oficiales. Cada una de estas limitaciones está escrita en el log del
resultado — búsquela antes de citar cualquier número.

---

## 9. Si algo falla

- **Errores con clase.** Todos los errores del paquete son de clase `hcesfort_error` con
  un tipo específico (`?hcesfort_errors`). El mensaje dice qué columna o fila está mal.
- **"¿Qué columnas exige esta tabla?"** — `hces_schema("acquisitions")` (o
  `"households"`, `"members"`, `"unit_factors"`, `"crosswalk"`, `"composition"`,
  `"enrichment"`, `"vehicles"`, `"scenarios"`, `"food_groups"`…) devuelve la lista de
  columnas, su tipo y si son obligatorias.
- **"¿Mis tres tablas principales están bien?"** —
  `validate_survey(households, members, acquisitions)` las revisa juntas. Hay validadores
  para cada tabla auxiliar (`validate_vehicles()`, `validate_scenarios()`, etc.).
- **"¿Cuánto se perdió?"** — `audit_log()` y `audit_summary()` en cualquier tabla de la
  cadena.
- **Valores faltantes.** Un nutriente sin dato **no es cero**: se cuenta como faltante por
  nutriente y afecta las puertas de cobertura. Eso está hecho a propósito.
- **"¿Está mi encuesta lista para el informe?"** — funciones de preparación
  (`linkage_ladder()`, `unmatched_foods()`, `missing_values()`, `readiness_inventory()`,
  `readiness_checks()`, `readiness_verdict()`) revisan qué tanto de sus datos se pudo
  cruzar y qué secciones de un informe se pueden publicar. Son los siguientes pasos
  naturales después de dominar la cadena básica.

---

## 10. Cómo seguir aprendiendo (y qué falta en el paquete)

**Para seguir:**

- `vignettes/getting-started.Rmd` — la viñeta oficial (en inglés): la misma cadena, más
  el gráfico con `ggplot2` y el ejemplo de niveles superiores con cumplimiento.
- `?apparent_intake`, `?adult_equivalents`, `?inadequacy`… — la ayuda de cada función
  tiene los detalles y la fuente de cada decisión.
- `docs/specification.md` — la especificación completa (en inglés): por qué cada función
  es como es.
- `data-raw/SOURCES.md` — de qué documento y página salió cada valor de las tablas de
  referencia.

**Qué falta (por eso el paquete es incompleto):**

- **No hay adaptadores para encuestas reales todavía.** Cada país necesita escribir el
  suyo (traducir sus archivos a las tablas estándar). El primero en prepararse es el de
  la encuesta ENGIH 2018 de República Dominicana.
- Faltan viñetas nuevas (incluida la versión en español de esta guía), el sitio web del
  paquete, y muchas mejoras planificadas (ver `docs/roadmap.md`).
- Faltan ajustes por cocción (*factores de retención*) y otras mejoras de método
  deliberadamente pospuestas.
- La versión `0.0.0.9000` no tiene garantía de estabilidad: antes de la primera versión
  pública, cualquier función puede cambiar.

---

*Glosario rápido de las funciones de la cadena:*
`nutrient_registry` (registro) → `unfortified_baseline` (línea base) → `convert_units`
(gramos) → `link_composition` (cruce) → `adult_equivalents` (AFE) → `apparent_intake`
(ingesta) → `vehicle_coverage` (vehículos) → `apply_scenario` (escenarios) →
`inadequacy`/`above_ul` (riesgo) → `as_hces_design` + `estimate_households` (cifras
finales) → `audit_log` (el diario).

---

## Guías relacionadas: el flujo en dos pantallas

Este tutorial es la introducción suave. El camino completo — desde una encuesta real
hasta cifras para la toma de decisiones — se organiza en **dos pantallas (etapas)**, con
una guía cada una:

1. **Pantalla 1 · Preprocesamiento** — [`docs/guia-1-preprocesamiento.md`](guia-1-preprocesamiento.md):
   cómo transformar los archivos crudos de una encuesta de gastos y consumo en las
   tablas estándar del paquete (escribir el adaptador, validar, diagnosticar).
2. **Pantalla 2 · Análisis** — [`docs/guia-2-analisis.md`](guia-2-analisis.md): la cadena
   de análisis, la estimación por grupos y la redacción de resultados para quien decide.
