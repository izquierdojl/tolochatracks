# Design

## Context

La cabecera actual pinta en una fila el icono de actividad sobre fondo tintado y, a la derecha, etiqueta, fecha/hora, marca de exportada y el tiempo activo en `headlineMedium`. Debajo están el mapa y una tarjeta con seis métricas en tres filas con divisores (distancia/tiempo activo, ritmo/velocidad máxima, medias, desniveles, altitudes) y otra con tiempos totales e inicio/fin/puntos. La AppBar tiene cuatro `IconButton` (swap, compartir, descargar, borrar) con tooltips.

## Goals / Non-Goals

**Goals:**

- Distancia legible de un vistazo al abrir el detalle, en grande y con cifras tabulares.
- Cada dato una sola vez en su sitio protagonista; la tarjeta inferior de tiempos conserva inicio/fin/puntos y tiempo total.
- Acciones frecuentes a un toque (compartir/exportar), destructiva separada en el menú ⋮.

**Non-Goals:**

- Tocar el mapa, los gráficos o los parciales (tienen changes propios).
- Convertir acciones en botones con texto en la AppBar (no caben junto al título).

## Decisions

- **Cabecera reordenada**: distancia en `headlineMedium`/`displaySmall` tabular con su etiqueta «Distancia», debajo «ritmo medio» o «velocidad media» según actividad, y el tiempo activo como dato secundario junto a la fecha. En la rejilla, la primera fila pasa a [Tiempo activo, Velocidad máxima] y se eliminan los duplicados, conservando el resto de filas y divisores.
- **Menú desbordante para las dos acciones frías**: `PopupMenuButton` con «Cambiar actividad» y «Eliminar ruta» (con sus iconos actuales). Compartir y Exportar se quedan como `IconButton` con tooltip y su indicador de progreso inline cuando aplica, como ahora.
- **Sin estados deshabilitados nuevos en el menú**: el menú se deshabilita igual que hoy cuando hay una eliminación en curso (sale con la pantalla al eliminarla, así que el caso práctico es exportando/compartiendo, donde cambiar actividad ya era posible igual que ahora).

## Risks / Trade-offs

- Eliminar deja de estar a un toque: es intencionado (acción destructiva y poco frecuente), y su diálogo de confirmación no cambia.
- Tests que buscaban los iconos de la AppBar directamente → pasar por el menú ⋮ en el test o buscar por tooltip tras abrirlo; el coste es de test, no de UX.
- Si en el futuro hay más de dos acciones frías, el menú crecerá: aceptable a este tamaño de app.
