# feature: Velocidades medias en el historial

## Why

Cada tarjeta del historial muestra una única media sin etiqueta, calculada sobre el tiempo
activo. No permite comparar la media de toda la salida con la media mientras se avanzaba.

## What Changes

- Cada tarjeta del historial gana una fila con «Media total» (distancia entre el tiempo de
  inicio a fin, con pausas y paradas) y «En movimiento» (distancia entre el tiempo en
  movimiento).
- La media sin etiqueta de la primera fila se retira de la tarjeta; quedan distancia y
  tiempo activo.
- Correr, caminar y las demás actividades con ritmo muestran min/km; el resto, km/h.
- Se calcula el tiempo en movimiento a partir de los puntos, también en rutas antiguas.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `historial-sesiones`: cambia el contenido del listado y se definen las dos medias.

## Impact

- `lib/core/calculos/calculos_ruta.dart`, `lib/core/models/estadisticas_ruta.dart` y
  `lib/features/sesiones/ui/historial_pantalla.dart`, con sus tests. Sin dependencias ni
  cambios en el formato de las sesiones. Funciona sin conexión.

## Fuera de alcance

- Cambiar las medias del detalle, del resumen al finalizar o de la grabación en vivo.
- Medias agregadas en los totales del historial.
- Pausa automática y mostrar el tiempo en movimiento como dato propio.
