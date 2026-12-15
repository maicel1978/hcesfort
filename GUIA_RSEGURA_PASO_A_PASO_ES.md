# Guía segura paso a paso para conservar el trabajo y continuar en RStudio

Esta guía evita sobrescribir tu copia local, tocar `main` por accidente o
confundir los archivos de Arena con los de tu computadora. Sigue el orden y
**detente en cualquier punto cuyo resultado no coincida con lo indicado**.

## Antes de empezar: dos copias distintas

Ahora existen dos lugares separados:

1. **Tu copia local de GitHub** en tu computadora. RStudio sí puede abrirla.
2. **La copia de trabajo de Arena** en la rama `arena/f9ed814f-hcesfort`.
   Tiene los cambios de documentación de esta sesión, pero tu RStudio local no
   puede leerlos automáticamente.

El ZIP `hcesfort-work-2026-12-15.zip` está en el espacio de Arena. Si no
puedes descargarlo desde el visor, no hay una ruta directa desde RStudio para
leerlo. No simules una sincronización ni sobrescribas archivos locales para
“recuperar” algo que tu computadora todavía no tiene. El trabajo de Arena
permanece separado; la copia local puede usarse en paralelo sin tocarlo.

## Parte A — Proteger la copia local existente

### Paso 1. Cierra proyectos de RStudio que no estés usando

Guarda cualquier archivo abierto. No ejecutes `git pull`, `git reset`, no
cambies de rama y no uses botones de descarte todavía.

### Paso 2. Haz una copia de seguridad con el explorador de archivos

1. En RStudio, usa **File > Show Folder in New Window** (o localiza la carpeta
   del proyecto desde el panel Files).
2. Cierra el proyecto para evitar archivos bloqueados.
3. En el explorador de archivos de tu sistema, copia toda la carpeta del
   repositorio a otra ubicación. Nómbrala, por ejemplo,
   `hcesfort-respaldo-AAAA-MM-DD`.
4. No trabajes en esa copia de respaldo. No borres la copia original.

Este respaldo de carpeta es una red de seguridad sencilla; no es un mecanismo
para sincronizar con Arena.

### Paso 3. Abre la copia de trabajo en RStudio

Abre el proyecto local habitual y verifica en la consola:

```r
getwd()
file.exists("DESCRIPTION")
read.dcf("DESCRIPTION", fields = c("Package", "Version"))
```

`file.exists("DESCRIPTION")` debe devolver `TRUE`. Si no, estás en otra carpeta:
no ejecutes comandos de Git hasta abrir la raíz correcta.

### Paso 4. Lee el estado de Git sin cambiar nada

En RStudio, abre el panel **Git**. También puedes ejecutar en la Terminal de
RStudio:

```sh
git status --short
git branch --show-current
git log -1 --oneline
```

Anota los resultados. Si ves cambios que no reconoces, **detente** y conserva
el respaldo. No uses “Discard”, “Revert”, `reset --hard` ni elimines archivos.

## Parte B — Crear una rama local segura

### Paso 5. Crea una rama de trabajo, no trabajes en `main`

Si el panel muestra que estás en `main` y entiendes el estado de los archivos:

1. En el panel Git, abre **More > New Branch** (el nombre exacto del menú puede
   variar según la versión de RStudio).
2. Escribe un nombre descriptivo, por ejemplo `docs/reproducibilidad-local`.
3. Deja seleccionada la opción de cambiar a esa rama y créala.
4. Confirma en el panel Git o en la Terminal:

```sh
git branch --show-current
```

Debe mostrar `docs/reproducibilidad-local`.

Si ya hay cambios locales sin commit, la creación de una rama normalmente los
mantiene en el árbol de trabajo. Aun así, el respaldo del paso 2 es obligatorio
antes de continuar. Si RStudio no permite crear la rama por cambios pendientes,
no fuerces nada: toma una captura/anota el mensaje y detente.

**Regla:** no hagas merge, push ni commit en `main`. Una rama local puede
recibir commits y seguir aislada de `main`.

## Parte C — Qué hacer con el trabajo de Arena

### Opción preferida: descargar el ZIP

1. Vuelve al archivo presentado en Arena y busca la función de descargar o
   guardar del visor.
2. Guarda el ZIP en una carpeta conocida de tu computadora, por ejemplo
   `Descargas`.
3. Verifica que el archivo exista y que el tamaño sea distinto de cero. No lo
   abras ni extraigas encima de tu copia original.
4. En RStudio ejecuta:

```r
zip <- file.choose()
file.info(zip)[, c("size", "mtime")]
```

Selecciona el ZIP y confirma que `size` es mayor que cero.

5. Extrae primero a una carpeta temporal para inspeccionarlo:

```r
tmp <- tempfile("hcesfort-archive-")
dir.create(tmp)
unzip(zip, exdir = tmp)
list.files(tmp, recursive = TRUE)
```

6. Confirma que aparecen `hcesfort-work/RESTORE.txt`,
   `hcesfort-work/changes-tracked.patch` y `hcesfort-work/worktree/`.
   Lee `RESTORE.txt` antes de copiar nada.
7. Si decides importar esos cambios, usa **solo la rama de trabajo** creada en
   el paso 5, confirma que el respaldo existe y que el ZIP declara como base
   `d6d319fedd15fe9ba117b22145e322cd3a25f0cc`. Copia el contenido de
   `worktree/` sobre la raíz de esa rama conservando las rutas; nunca sobre
   `main` ni sobre una carpeta con cambios que no hayas identificado.
8. En la Terminal de RStudio revisa:

```sh
git status --short
git diff --check
git diff --stat
```

No aceptes ni reviertas cambios solo porque aparecen muchos archivos.
Inspecciona el diff. El ZIP es un respaldo del árbol de trabajo, no una
confirmación de que el contenido compile o haya pasado pruebas.

### Si el visor no deja descargar el ZIP

Detente aquí. No hay una forma de que RStudio local lea los archivos de Arena
sin transferirlos. **No modifiques `main` para intentar recuperarlos.** Deja la
copia de Arena intacta y trabaja en tu rama local con los archivos que sí tienes.
Más adelante puedes elegir una transferencia autorizada (por ejemplo,
descarga del visor, copia manual de documentos concretos o publicación
explícita de una rama de respaldo). Cada método requiere una decisión aparte;
no publiques en GitHub resultados de informes sin revisar antes autorización y
riesgo de divulgación.

## Parte D — Trabajar poco a poco y poder volver atrás

### Paso 6. Una tarea pequeña por vez

Antes de editar, escribe en una nota:

- problema que intentas resolver;
- archivo(s) que esperas cambiar;
- comportamiento o texto que esperas ver;
- cómo comprobarás el resultado;
- datos/supuestos que deben permanecer iguales.

No mezcles en una misma tarea cambios de cálculo, etiquetas, documentación y
resultados de datos reales si pueden revisarse por separado.

### Paso 7. Revisa el cambio antes de guardarlo como checkpoint

En RStudio usa **Diff** desde el panel Git. Para verificación básica:

```sh
git diff --check
git diff --stat
```

Lee los cambios. Si entiendes el diff y quieres guardar un punto recuperable,
usa **Commit** desde el panel Git estando en la rama de trabajo. Escribe un
mensaje concreto, por ejemplo `docs: aclarar lectura del informe readiness`.
Un commit en esa rama **no modifica `main`**.

No tienes que hacer push. Si en otro momento decides respaldar una rama en
GitHub, primero revisa qué archivos contiene, especialmente informes HTML.

### Paso 8. Prueba lo que cambiaste

Cuando tengas R y dependencias instaladas, desde la raíz del paquete:

```r
devtools::document()
devtools::test()
lintr::lint_package()
devtools::check()
```

No ejecutes todo como ritual antes de saber qué cambiaste: para una tarea
editorial comienza con `git diff --check`; si editas roxygen, regenera ayuda;
si cambias código, añade/prueba tests; antes de una candidata de versión,
haz el check completo. Registra comandos, entorno y fallos. Una prueba no
hecha no se marca como aprobada.

Para informes usa datos sintéticos al familiarizarte. Los datos reales deben
quedarse en un entorno autorizado. Renderiza primero preparación, inspecciona
sus pérdidas y decisiones y después resultados; muestra y revisa warnings,
no los ocultes para limpiar el HTML.

### Paso 9. Cerrar la sesión sin perder continuidad

Al terminar, anota en un archivo de bitácora local o en un issue privado si
corresponde:

- rama y último commit;
- archivos cambiados;
- comandos ejecutados y resultados;
- cuestiones pendientes/no demostradas;
- siguiente tarea pequeña.

Conserva la rama y la copia de respaldo hasta que estés segura de que el
trabajo ya está guardado en un lugar adecuado. No borres una rama por verla
“vieja” sin revisar su diff.

## Recordatorio de datos y revisión externa

- No pongas microdatos ni rutas privadas en Git.
- Revisa autorización y divulgación antes de publicar informes agregados.
- La coincidencia con una implementación independiente puede detectar errores
  de software, pero no valida supuestos compartidos ni demuestra validez
  metodológica.
- Las guías de *R Packages* y rOpenSci sirven para elevar calidad; seguirlas
  no implica aprobación de CRAN, rOpenSci, WFP ni de especialistas externos.
