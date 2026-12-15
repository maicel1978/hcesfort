# Plan de cierre progresivo de `hcesfort`

**Propósito:** conservar el trabajo y ofrecer una ruta verificable desde el
estado experimental actual hasta una versión inicial mantenible. Este plan
no declara el paquete listo, validado científicamente ni aceptado por CRAN,
rOpenSci, WFP u otra entidad.

**Ámbito:** repositorio del núcleo `hcesfort`. Las adaptaciones y resultados
específicos de ENGIH/Perú pertenecen a sus repositorios y entornos autorizados.
El plan de coordinación general debe mantenerse en `hcesfort-project`; este
archivo es una copia de trabajo específica del paquete para que el criterio no
se pierda al retomar desde esta rama.

## 1. Principios de trabajo

1. La evidencia y el código vigente prevalecen sobre conversaciones y notas
   antiguas; registrar discrepancias en vez de resolverlas por intuición.
2. Separar cuatro cuestiones: que el código funcione, que reproduzca un
   cálculo conocido, que el método sea defendible y que los resultados sean
   publicables/compartibles.
3. No poner microdatos ni resultados agregados no revisados en repositorios
   públicos. Antes de publicar informes, valorar autorización y riesgo de
   divulgación, incluidas celdas pequeñas.
4. Mantener ejemplos sintéticos claramente identificados. No presentar su
   salida como evidencia de ENGIH, Perú u otra población real.
5. Cada cambio sustantivo debe tener especificación, criterio observable,
   prueba y revisión proporcional al riesgo. Las tareas editoriales pequeñas
   pueden usar una lista de comprobación más ligera.
6. Usar IA de forma opcional. Una revisión por otro modelo no equivale por sí
   sola a independencia; registrar herramientas/entorno cuando sean relevantes
   y prohibir el envío de datos sensibles a herramientas no autorizadas.
7. No prometer “impecable” ni aprobación externa. Mantener límites conocidos,
   decisiones abiertas y pruebas no ejecutadas explícitos.

## 2. Estado de partida conocido

- El paquete está en etapa experimental/pre-lanzamiento (`0.0.0.9000`).
- La rama de trabajo de esta sesión es `arena/f9ed814f-hcesfort`, basada en
  `d6d319fedd15fe9ba117b22145e322cd3a25f0cc`. Los cambios están sin confirmar;
  no deben confundirse con `main` ni con una versión publicada.
- En esta sesión se modificaron documentación bilingüe, viñetas, etiquetas de
  informes, snapshots y guías locales. Después se reorganizaron las viñetas en
  tres pares inglés/español: `readiness-en/es`, `results-en/es` y
  `conventions-en/es`; las viñetas anteriores se retiraron y se actualizaron
  referencias en README y ayuda. Esta reorganización solo tiene revisión
  estática; requiere render de las seis viñetas y chequeo de API/ejemplos.
  `git diff --check` se ha ejecutado en los puntos registrados; no se
  ejecutaron R, tests, `R CMD check` ni Quarto porque no estaban disponibles
  en el entorno.
- `data-raw/golden_example.R` y
  `tests/testthat/test-golden-example.R` proveen controles independientes
  para el ejemplo sintético. Son una referencia útil de diseño, no validación
  con microdatos de ENGIH/Perú ni prueba de que sus supuestos sean correctos.
- La bitácora previa del proyecto registra como pendientes el render y la
  revisión de los informes con datos reales, la tabla de erratas ENGIH 12c.15
  y la correspondencia exacta del campo `quintil` con la clasificación
  publicada. Confirmar el estado actual en `hcesfort-project` y el adaptador
  antes de actuar; no asumir que las notas previas siguen al día.
- Se observó en el repositorio público de coordinación una rama que añade dos
  informes HTML con referencias a ENGIH. La autorización/divulgación de esos
  artefactos debe aclararse antes de volver a publicar informes. No se presume
  que contengan microdatos ni que sean identificables: requiere revisión del
  responsable y de las reglas de la encuesta.

## 3. Fases y criterios de salida

### Fase 0 — Congelar y proteger el estado

**Trabajo**
- Registrar ramas, commits, `git status`, archivos modificados y artefactos
  externos pertinentes en la bitácora de coordinación.
- Clasificar cambios existentes en: mantenidos, revertidos o pendientes de
  validar; no descartar trabajo silenciosamente.
- Resolver, con el responsable, si los HTML de informes presentes en la rama
  pública de coordinación están autorizados. Si hay duda de sensibilidad,
  evitar nuevas publicaciones y decidir una remediación del historial con
  conocimiento de las implicaciones de GitHub.
- Mantener los microdatos únicamente en almacenamiento autorizado.

**Salida verificable**
- Estado base identificado por commit, lista de cambios y decisión documentada
  sobre artefactos potencialmente sensibles.

**No avanzar a compartir resultados reales** hasta que se complete la revisión
 de autorización/divulgación aplicable.

### Fase 1 — Revisión documental como usuario nuevo

**Trabajo**
- Seguir README, viñetas, contratos y `GUIA_PRUEBA_LOCAL_ES.md` usando solo la
  documentación al inicio; llevar registro de dudas, pasos implícitos y
  decisiones no reproducibles.
- Verificar que cada función, argumento, columna, tabla, plantilla y salida
  descritos existan en el paquete vigente.
- Comprobar que una persona no autora pueda distinguir contratos estructurales,
  controles técnicos, estimaciones, supuestos y límites científicos.
- Mantener en el paquete las instrucciones genéricas; documentar las
  transformaciones desde archivos originales en el repositorio del adaptador
  correspondiente.

**Salida verificable**
- Matriz “paso / referencia documental / comando / resultado esperado /
  resultado observado / duda / acción” y cambios documentales derivados.

### Fase 2 — Prueba técnica reproducible en entorno R limpio

**Trabajo**
- Seguir la guía local: instalar dependencias, ejecutar tests y lint, generar
  documentación, compilar viñetas, construir y revisar el tarball y ejecutar
  `R CMD check`.
- Renderizar `readiness.qmd` y `results.qmd` en inglés y español usando datos
  sintéticos; inspeccionar tablas, figuras, notas, etiquetas, warnings, HTML y
  privacidad de los artefactos.
- Regenerar snapshots desde las pruebas, no a mano, y revisar el diff
  resultante contra la semántica de las etiquetas.
- Registrar R, sistema operativo, versiones de dependencias/Quarto, commit,
  comandos, resultado y logs relevantes.

**Criterio de salida**
- Comprobaciones ejecutadas en entorno limpio; fallos corregidos o anotados
  como limitación justificada. No llamar “verde” a una prueba omitida.

### Fase 3 — Recorrido de datos reales y reproducción del adaptador

**Trabajo**
- En el entorno autorizado del responsable, documentar archivos de origen,
  diccionarios, población, periodos, claves, conversión de unidades, reglas de
  inclusión, composición, referencias, diseño de encuesta y opciones.
- Validar cada tabla adaptada; conservar conteos, unidades, pérdidas, joins y
  auditoría desde el original hasta el análisis.
- Ejecutar primero preparación, revisar sus controles y pérdidas, resolver
  decisiones; después renderizar resultados.
- Contrastar cifras por etapa con la reproducción histórica y registrar
  discrepancias; no tratar el análisis original como verdad metodológica
  automática.

**Salida verificable**
- Registro privado/local de reproducción, versiones y resultados de control;
  resumen público solo si se autoriza y supera revisión de divulgación.

**Límite**
- El paquete genérico no puede dar la receta exacta de importación de una
  encuesta no especificada. El adaptador debe explicar esa parte.

### Fase 4 — Validación independiente contra circularidad

**Trabajo**
- Seleccionar los cálculos de mayor impacto, no intentar validar todo con una
  sola cifra agregada.
- Definir antes de calcular los datos/fila, denominador, unidades, población,
  pesos, estimando, tratamiento de faltantes y tolerancia.
- Recalcular componentes clave con código independiente que no llame a las
  mismas funciones internas ni derive la referencia del informe generado.
- Comparar en orden: cantidades/AFE, enlace y cobertura, totales de nutrientes,
  escenarios, estimadores puntuales, errores estándar e intervalos.
- Anotar supuestos compartidos por ambas vías. La igualdad bajo supuestos
  comunes no valida esos supuestos; la revisión nutricional/estadística debe
  abordar su pertinencia por separado.
- Repetir el recorrido documental con una persona que no haya implementado el
  análisis, en un entorno autorizado.

**Salida verificable**
- Matriz de validación con componente, referencia independiente, método,
  tolerancia, resultado, evidencia, limitación y revisor.

### Fase 5 — Revisión científica y de informes

**Trabajo**
- Revisar requisitos y UL por forma química, población y fuentes de
  exposición; supuestos de equivalentes, distribución de adquisiciones,
  biodisponibilidad y cumplimiento; diseño, dominios y PSU solitarias.
- Comprobar que las etiquetas eviten atribuir efecto causal, prevalencia
  individual, inocuidad o certificación a los indicadores.
- Pedir revisión humana pertinente en nutrición y muestreo complejo; cada
  revisor recibe preguntas acotadas, datos autorizados y documentación
  suficiente.
- Resolver de forma trazable comentarios sobre el veredicto de preparación y
  las cifras de ambos informes.

**Salida verificable**
- Observaciones, respuesta, decisión y evidencia; limitaciones abiertas
  visibles. Ninguna revisión de IA se presenta como aprobación de un experto.

### Fase 6 — Preparación externa y primera versión

**Trabajo**
- Definir alcance explícito de la versión: qué incluye, qué no, y para qué
  estimandos/usuarios está pensado.
- Revisar versión, NEWS, CITATION, licencia, dependencias, archivos del
  paquete, ejemplos, soporte, accesibilidad de informes y política de datos.
- Completar instalación/check desde el tarball, CI y revisión final del diff.
- Revisar por separado las expectativas de CRAN, el proceso elegido de
  rOpenSci y, si procede, JOSS. No inferir que una aprobación equivale a otra
  ni a validación científica.
- No atribuir patrocinio, afiliación o aval de WFP sin autorización escrita.

**Salida verificable**
- Candidata reproducible, limitaciones y expediente de evidencia. El mantenedor
  decide si solicita revisión externa o prepara publicación.

## 4. Ciclo de trabajo para cada cambio

1. Abrir una tarea con ID, riesgo y pregunta concreta.
2. Escribir especificación breve: problema, contrato, unidades/supuestos,
   comportamiento esperado, invariantes, aceptación y pruebas.
3. Implementar en rama del repositorio pertinente, manteniendo el cambio
   pequeño y reversible.
4. Probar y registrar evidencia; no cambiar fixtures/snapshots solo para
   silenciar un fallo.
5. Revisar independientemente el diff frente a la especificación; pedir
   revisión humana cuando el riesgo científico, legal o de privacidad lo
   requiera.
6. El responsable acepta/rechaza; actualizar bitácora, estado, NEWS y ayuda
   cuando corresponda.
7. Integrar en la rama estable solo tras aceptación explícita.

### Uso de modelos

- **Con IA:** suministrar especificación y archivos no sensibles; pedir primero
  diagnóstico y luego propuesta acotada; registrar modelo/herramientas y
  revisar diffs. Un modelo implementador no se autocertifica.
- **Sin IA:** ejecutar los mismos criterios mediante R, revisión manual, tests,
  literatura/fuentes primarias y especialistas humanos. La ruta no debe depender
  de texto generado.
- **Revisión cruzada:** usar otro modelo solo como revisor adversarial
  independiente cuando aporte valor. No compartir microdatos con herramientas
  externas; el número de modelos no sustituye independencia metodológica.

## 5. Registro requerido al cerrar una sesión

Actualizar el repositorio de coordinación con:

- tarea y estado (**Verificado / Pendiente / No demostrado**);
- repositorio, rama y commit exacto;
- cambios y decisiones;
- pruebas: comandos, entorno, logs/artefactos seguros y resultado;
- revisión realizada y limitaciones;
- datos/artefactos no ejecutados o no accesibles;
- siguiente tarea, criterio de salida y acción requerida al responsable.

No registrar rutas locales sensibles, microdatos ni agregados no autorizados.
Este archivo se conserva como plan del núcleo; la bitácora de
`hcesfort-project` es el registro cronológico principal entre repositorios.

## 6. Tareas candidatas inmediatas

Orden sugerido, sujeto a la revisión de seguridad de Fase 0:

1. Revisar y decidir la publicación/remediación de los HTML en la rama pública
   `maicel1978-patch-1` de `hcesfort-project`.
2. Reconciliar el estado/plan de coordinación con el propósito actual del
   responsable: recorrer primero la documentación, luego contrastar por otra
   vía y preparar el paquete progresivamente.
3. En el núcleo, cerrar la documentación estática pendiente y regenerar
   snapshots/tests en R local; actualmente no están verificados en esta rama.
4. En el entorno autorizado, realizar la revisión de informes reales y
   reproducción del adaptador; mantener resultados confidenciales privados.
5. Crear la matriz de validación independiente y resolver primero los riesgos
   metodológicos de mayor impacto.

Este orden no implica que la Fase 0 ya se haya completado ni que las tareas de
los repositorios adaptador/coordinación correspondan a este paquete.
