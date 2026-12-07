# Design

## Context

`GrabacionController.altitudActual` ya existe y no se muestra en ningún sitio.
`convertirPosicion` copia `posicion.altitude` siempre; el plugin entrega 0.0 cuando Android
no tiene altitud y lo indica con `hasAltitude`.

## Goals / Non-Goals

**Goals:** mostrar el dato existente sin lógica en el widget.

**Non-Goals:** suavizar o corregir la altitud mostrada.

## Decisions

- La altitud ocupa una tercera fila de la rejilla de dos columnas de
  `EstadisticasGrabacion`, con la segunda celda vacía. Alternativa descartada: tres
  columnas, que aprieta las cifras en móviles estrechos.
- Se muestra el valor del punto, no la serie suavizada que usa el desnivel: es lo que se
  guarda y exporta.
- `convertirPosicion` usa `hasAltitude` igual que ya hace con `hasSpeed`. Alternativa
  descartada: tratar 0.0 como ausente en la UI, que ocultaría el nivel del mar.
- Se formatea con `formatearMetros`; el nulo se resuelve a «—».

## Risks / Trade-offs

- [La altitud GPS oscila varios metros] → se muestra sin decimales y no se promete
  precisión.
