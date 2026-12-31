# Política del paquete y revisión de la versión 0.1.0

**Estado:** política actual del mantenedor, 2026-12-30.
**Autoridad:** `docs/specification.md` es la referencia técnica; `DECISIONS.md` registra las decisiones aprobadas; `ROADMAP.md` define prioridades; `docs/handoff.md` §0 guarda el estado actual.

## Propósito

Preparar una primera versión clara, verificable y publicable del paquete general `hcesfort`, sin ampliar funcionalidades ni tocar el núcleo durante esta revisión documental.

## Alcance del paquete general

El núcleo actual incluye:

- `R/`;
- las pruebas;
- los dos informes generados desde `inst/`.

Esas partes ya están revisadas según indicación del mantenedor. Si aparece un error nuevo, se anotará y se tratará aparte, sin modificar el núcleo automáticamente.

Los adaptadores específicos de encuestas quedan fuera del paquete general y no son requisitos ni bloqueos para la primera versión.

## Flujo de ramas y publicación

1. Una rama activa se usa para preparar cambios; no se mantienen copias idénticas sin necesidad.
2. `revision-v0.1` será la rama previa a `main`, creada desde el commit revisado y con todos los archivos necesarios para instalar y probar el paquete.
3. `main` permanece en la última versión publicada hasta que la candidata pase las pruebas y el mantenedor apruebe la integración.
4. Después de publicar la versión, se abrirá otra rama de desarrollo para el trabajo posterior; `revision-v0.1` quedará como referencia de la primera versión.
5. La etiqueta `v0.1.0` identificará el commit publicado.

## Revisión y verificación

- La revisión función por función será posterior a la primera versión.
- Las pruebas y comparaciones se repetirán cuando cambie código, datos de referencia o dependencias.
- Ninguna prueba o validación se dará por completada sin evidencia local.
- Las comprobaciones manuales específicas de encuestas no bloquean la primera versión; quedan como trabajo posterior.

## Sitio y publicación

- El sitio se construirá con pkgdown desde el commit de la versión en un entorno limpio.
- El repositorio ya contiene un proceso para GitHub Pages; Netlify será una alternativa, no una necesidad doble.
- No se borrará ni se reconstruirá sobre la carpeta local `site/`.
- La publicación requerirá autorización expresa del mantenedor. Preparar el sitio no equivale a publicarlo.
- El proceso automático actual debe revisarse antes de usarlo, porque puede publicar al subir cambios a ramas de desarrollo.

## Reglas de edición

- Mostrar texto exacto y diff antes de cada cambio.
- El mantenedor aprobará cada cambio antes de aplicarlo.
- No se borrarán decisiones históricas ni archivos locales.
- El documento se actualizará cuando cambie el estado real, no solo cuando cambie una conversación.
- El histórico se conserva en Git y en `DECISIONS.md`; no se crea otro handoff paralelo.
