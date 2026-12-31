# Carpeta de intercambio — temporal

Propósito: material de trabajo y relevo para sesiones o modelos, en la rama actual
y fuera de `main`. `docs/` está excluido del paquete compilado por `.Rbuildignore`;
esto no convierte la carpeta en parte del núcleo.

## Fuente de verdad

- Estado actual y siguiente acción: `docs/handoff.md` §0.
- Tareas y prioridades: `ROADMAP.md`.
- Decisiones duraderas: `DECISIONS.md`.
- Este archivo solo explica la carpeta; no duplica el estado ni la memoria del chat.

## Contenido permitido

- Notas de revisión, parches y helpers temporales autorizados por el mantenedor.
- Cada artefacto debe indicar rama, commit o HEAD, archivos afectados, riesgo y
  siguiente acción.
- No guardar microdatos, credenciales ni resultados sensibles.

## Reglas de relevo

1. Una tarea activa y un responsable de escritura a la vez.
2. Antes de editar, mostrar el texto exacto y el diff; registrar cuántos archivos
   cambian, los riesgos y las alternativas.
3. No depender de la memoria del chat: actualizar el relevo cuando cambie el estado.
4. La validación manual de los hogares 1, 13 y 40 pertenece al mantenedor; un agente
   no la da por hecho ni la reemplaza con pruebas propias.
5. Los cambios tracked se revisan antes de publicar; esta carpeta no autoriza merge,
   deploy ni release. Antes de congelar v0.1.0 se revisará si se elimina o se mantiene
   fuera de la versión.
