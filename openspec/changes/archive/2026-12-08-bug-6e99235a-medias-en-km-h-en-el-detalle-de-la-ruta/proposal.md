# bug: Medias en km/h en el detalle de la ruta

## Why

Las medias total y en movimiento se colocaron en las tarjetas del historial, pero la fila
pedida era la del detalle de la ruta, encima de los desniveles.

## What Changes

- El detalle gana una fila «Media total» y «En movimiento», en km/h para todas las
  actividades, justo encima de los desniveles.
- La tarjeta del historial vuelve a una sola fila: distancia, tiempo activo y media total
  en km/h. Desaparecen la segunda fila y la media en movimiento.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `historial-sesiones`: contenido de la tarjeta y del detalle.

## Impact

- `lib/features/sesiones/ui/historial_pantalla.dart` y `sesion_detalle_pantalla.dart`, con
  sus tests. Los cálculos y el formato de las sesiones no cambian. Funciona sin conexión.

## Fuera de alcance

- Quitar o cambiar «Ritmo medio» o «Velocidad media» del detalle (tiempo activo).
- La grabación en vivo, el resumen al finalizar y los totales del historial.
