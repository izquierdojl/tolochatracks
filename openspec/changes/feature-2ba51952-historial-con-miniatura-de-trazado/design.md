# Design

## Context

`HistorialController` carga las sesiones completas (con puntos) en memoria y la lista pinta `_TarjetaSesion` por sesión con `historial.estadisticas(sesion)`. El `ListView` no acota el número de tarjetas: usuarios con cientos de rutas pintan todo en una sola lista (sin constructor perezoso por tarjeta más allá del propio `ListView` de widgets). Una miniatura ingenua por tarjeta podría pintar miles de puntos por sesión en cada frame de scroll.

## Goals / Non-Goals

**Goals:**

- Identidad visual por ruta sin red, sin teselas y sin conexión.
- Coste de pintado acotado y constante por tarjeta (puntos diezmados y caché por sesión).
- Degradación elegante: sin línea dibujable, icono de actividad como hoy.

**Non-Goals:**

- Imitar el mapa real (calles, relieve) ni cachear imágenes de teselas.
- Cambiar la carga de sesiones del repositorio ni introducir paginación.

## Decisions

- **`CustomPainter` en `core/widgets`**: normaliza lat/lng al cuadro de la miniatura conservando aspecto (mismo factor de escala en ambos ejes, centrado), diezma tomando una muestra de ≤200 puntos equiespaciados, y pinta polilínea de 2 dp en `ColoresRuta.ruta` con puntos de inicio (`inicio`) y fin (`fin`). El widget recibe los puntos y los colores ya resueltos desde el tema, para poder testear el painter sin contexto.
- **Caché por sesión en un widget con estado**: el `Path` normalizado se calcula una vez por `sesion.id` + nº de puntos y se reutiliza en repaint; `shouldRepaint` compara id, tamaño y tema. Alternativa descartada: calcular en `build` del padre (repite trabajo en cada rebuild de la lista).
- **Sustituir el icono-contenedor de la tarjeta por la miniatura** en un cuadro de ~56×56 con fondo `surfaceContainerHigh` y radio 12; si hay <2 puntos válidos o el rango es cero, se pinta el icono de la actividad en su lugar. La actividad sigue legible por el título y el color.
- **Agrupación por fecha en la vista**: cabeceras «Hoy», «Ayer» y «<mes> <año>» derivadas de `sesion.inicio` en `_ListaHistorial`, sin reordenar (la lista ya viene de más reciente a más antigua) ni tocar filtros; el resumen superior y «Exportar pendientes» quedan fuera de la agrupación.
- **CTA en el estado vacío**: `TextButton`/`FilledButton.tonal` «Empezar mi primera ruta» que invoca `ShellController.irA(SeccionApp.grabar)`, disponible por provider desde el shell.

## Risks / Trade-offs

- **Rendimiento con historiales grandes**: mitigado con decimación a ≤200 puntos, caché del `Path` y la tarea de medición con una sesión larga; si el scroll se resintiera, el siguiente paso sería un `ListView.builder`, fuera de este change.
- **Trazados casi rectos o de un punto** (calentamiento GPS) pueden parecer «una línea» o degradar al icono → aceptable: la miniatura es identidad, no evidencia; el detalle conserva el mapa completo.
- Rutas que cruzan el antimeridiano o con rangos extremos rompen la normalización → normalizar con `min/max` simples es suficiente para rutas locales; un rango degenerado degrada al icono.
