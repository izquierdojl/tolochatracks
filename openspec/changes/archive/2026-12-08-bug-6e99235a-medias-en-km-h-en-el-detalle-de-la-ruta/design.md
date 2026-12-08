# Design

## Context

`EstadisticasRuta` ya ofrece `velocidadMediaTotal` y `velocidadMediaMovimiento`. El detalle
compone la tarjeta de datos con `_FilaDatos` separadas por `Divider`.

## Goals / Non-Goals

**Goals:** recolocar los datos reutilizando los cálculos y componentes existentes.

**Non-Goals:** cambiar cómo se calculan las medias.

## Decisions

- La fila nueva es otra `_FilaDatos` entre la de velocidad máxima y la de desniveles.
- Ambas pantallas usan `formatearVelocidad` sin mirar la actividad.
- En la tarjeta, la media va sin etiqueta junto a distancia y tiempo, como antes de añadir
  la segunda fila.

## Risks / Trade-offs

- [En bicicleta el detalle muestra tres medias en km/h] → etiquetas distintas; el usuario
  ha decidido mantener «Velocidad media».
