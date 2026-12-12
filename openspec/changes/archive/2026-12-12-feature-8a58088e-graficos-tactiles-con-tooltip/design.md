# Design

## Context

`GraficoSesion` mantiene `_metrica` y `_ejeX` en un `State` y los renderiza con el widget privado `_Desplegable<T>` (un `InputDecorator` + `DropdownButton`) por cada selector. Las series ya vienen calculadas en `EstadisticasRuta` (`serieDistancia`, `serieVelocidad*`, `serieAltitud*`, `porMinuto`), y tanto `_GraficoLinea` como `_GraficoMinutos` desactivan el toque (`LineTouchData(enabled: false)`, `BarTouchData(enabled: false)`).

## Goals / Non-Goals

**Goals:**

- Cambiar de métrica o eje en un toque, con las opciones visibles.
- Leer valores arrastrando sobre la gráfica, con formato español y unidades coherentes con los ejes.
- Mantener intactos series, escalas, estados vacíos y la regla de eje X no aplicable.

**Non-Goals:**

- Zoom, scroll de la gráfica o sincronización con el mapa.
- Tocar los cálculos que producen las series.

## Decisions

- **Chips en fila desplazable** (`SingleChildScrollView` + `Row` de `ChoiceChip`) para métrica y, cuando aplica, para el eje X. Cuatro métricas no caben con etiqueta completa en 360 dp; el scroll horizontal es preferible a abreviar («Por minuto» perdería claridad). Se conserva la restricción actual: con Distancia el eje X queda fijo en Tiempo (con su texto de ayuda) y con Por minuto no se muestra selector de eje.
- **Tooltip nativo de `fl_chart`** (`LineTouchData.handleBuiltInTouches: true` con `LineTouchTooltipData`, y `BarTouchData` equivalente) estilado desde el tema: fondo `surfaceContainer`, radio 8, texto `onSurface` en `labelMedium`, y `getTooltipItems` formatea el valor con la coma decimal española y la unidad de la métrica/eje. Verificar la API exacta en la versión 1.3.1 fijada antes de implementar.
- **Sin cambios en el estado**: `_metrica`/`_ejeX` y sus transiciones (forzar Tiempo en Distancia/Por minuto) se quedan como están; solo cambia el control que los edita y se elimina `_Desplegable`.

## Risks / Trade-offs

- El tooltip por defecto de `fl_chart` puede mostrar valores con punto decimal si no se formatea → el formateo en español es requisito del change, verificado en test/manual.
- En rutas con miles de puntos, el arrastre busca el spot más cercano: `fl_chart` lo resuelve sobre la serie ya muestreada por `EstadisticasRuta` (con su propio muestreo), así que el coste no crece con este change.
- Los tests que abrían desplegables por clave (`grafico-metrica`, `grafico-eje-x`) se reescriben a chips manteniendo las claves en los nuevos controles.
