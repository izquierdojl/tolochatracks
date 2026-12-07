# Design

## Context

`calcularEstadisticas` ya obtiene `duracionTotal` (fin menos inicio) y `_acumular` recorre
los puntos válidos sumando distancia solo cuando `_DetectorMovimiento` detecta movimiento.
El historial cachea las estadísticas por sesión.

## Goals / Non-Goals

**Goals:** medias testeables como cálculo puro, coherentes con la distancia mostrada.

**Non-Goals:** cambiar el detector de movimiento o `velocidadMedia` (sobre tiempo activo),
que siguen usando el detalle y el resumen.

## Decisions

- El tiempo en movimiento se acumula en `_acumular`, en la misma condición que suma
  distancia, y se limita a `duracionActiva`. Alternativa descartada: un umbral de
  velocidad aparte, que podría no coincidir con la distancia.
- `EstadisticasRuta` gana `velocidadMediaTotal` y `velocidadMediaMovimiento`, opcionales y
  nulas sin tiempo o distancia; los formateadores ya pintan «—» para nulo.
- La fila usa un `Wrap` con las etiquetas junto a cada valor, para que baje de línea en
  móviles estrechos.
- Se retira la media sin etiqueta de la primera fila: con las dos nuevas serían tres
  cifras parecidas.

## Risks / Trade-offs

- [Con huecos de señal dentro de un segmento, el hueco cuenta como movimiento si hay
  desplazamiento] → es coherente con la distancia que se suma en ese tramo.
- [En un borrador recuperado, la media total incluye el tiempo con la app cerrada] → es el
  tiempo transcurrido real, según la definición.
- [La media del historial puede diferir de la del detalle, que usa tiempo activo] →
  etiquetas explícitas en el historial; alinear el detalle sería otro change.
