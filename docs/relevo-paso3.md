# Relevo: Paso 3 (pulido), rama `arena/e58cb077-hcesfort`

> **Nota de relevo (2026-12-30):** este archivo es histórico y específico del Paso 3
> en otra rama. El relevo vivo es `docs/handoff.md` §0 en
> `arena/a66ed774-hcesfort`; las prioridades las fija `ROADMAP.md`. No ejecutar sus
> comandos como orden operativa actual sin reactivación explícita.

**Estado.** El Paso 3 sigue abierto. No se publica nada hasta que el mantenedor lo cierre. El núcleo (`R/`, `data/`, pruebas) no ha cambiado.

## 1. Actualizar la copia local y regenerar iconos
Mantenedor: `git pull --ff-only`, luego `pkgdown::build_favicons(overwrite = TRUE)`, y revisar el icono en el sitio.

## 2. Generar el PNG del sticker y reinstalar el paquete
Mantenedor: ejecutar `source("data-raw/sticker.R")` desde la raíz del repositorio, subir `man/figures/logo.png` y reinstalar el paquete para que la ayuda de R lo muestre. Si hexSticker no lee el SVG, el error se resuelve cambiando la línea `subplot`.

## 3. Encabezado del README
El encabezado ya apunta a `man/figures/logo.png` en ambos idiomas. Se verá cuando el PNG esté subido. Revisarlo entonces.

## 4. Sensibilidad en inglés
La sección 2 ya está aplicada. Revisar en el sitio.

## 5. Registro del punto 3 de D-024
Elegir una de las tres opciones mostradas: nota de estado en `DECISIONS.md`, no registrar nada, o registro completo cuando haya evidencia.

## 6. Diagrama Mermaid
Pendiente. Espera la sesión de pensamiento separada. No está dibujado.

## 7. Revisión visual
Revisar en el PC los artículos y el ejemplo del README. La figura de decisiones del README necesita renderizarse.

## 8. D-024, puntos 1 y 2
Solo el mantenedor puede hacerlos a mano: el hogar 416 de las guías y los hogares 1, 13 y 40 de ENGIH. El punto 3 está hecho según el mantenedor, sin evidencia guardada.

## 9. Textos por revisar
- `getting-started`: el caso de folato con `above_ul_added` no dice que la cifra es una cota inferior.
- Una frase de resultados sobre `_inputs.R` no está verificada.
- Unificar «usted» y «tú» en el español.
- `getting-started` no tiene versión en español.
- El artículo 3 (alcance de la fortificación) no tiene esquema.

## 10. Decisiones del mantenedor al final
Si los artículos quedan solo en inglés o son bilingües, y la política bilingüe del sitio.

## 11. Verificación en el portátil
Pendiente de disponibilidad.

## Reglas vigentes
- Ningún archivo cambia sin un «sí» explícito al texto exacto, mostrado antes.
- No tocar `main`, `R/`, `data/` ni las pruebas.
- Nunca `pkgdown::clean_site(force = TRUE)` sobre `docs/`. El sitio se construye en `site/`.
- Los datos de ENGIH no van al repositorio.
- No publicar el sitio.

## Para retomar
Leer este archivo y `docs/handoff.md`, sección 0. Antes de tocar algo, preguntar al mantenedor los puntos 5 y 8.
