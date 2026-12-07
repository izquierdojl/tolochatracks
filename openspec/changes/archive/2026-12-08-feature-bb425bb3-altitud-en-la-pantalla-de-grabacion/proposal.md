# feature: Altitud en la pantalla de grabación

## Why

Durante la grabación se ven tiempo, distancia, ritmo o velocidad y desnivel, pero no la
altitud a la que se está, un dato habitual en senderismo y bicicleta.

## What Changes

- La tarjeta de estadísticas en vivo muestra la altitud actual en metros, para todas las
  actividades, también en pausa.
- Si no hay medida de altitud se muestra «—». Para ello, una posición sin altitud deja de
  registrarse como 0 m y se guarda sin altitud.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `grabacion-rutas`: la pantalla de grabación muestra la altitud actual.

## Impact

- `lib/features/grabacion/ui/widgets/estadisticas_grabacion.dart` y
  `lib/core/servicios/ubicacion.dart`, con sus tests. Sin dependencias nuevas ni cambios
  de formato (la altitud ya es opcional en el JSON y el GPX). Funciona sin conexión.

## Fuera de alcance

- Altitud en la notificación, altitud mínima o máxima en vivo y desnivel negativo en vivo.
- Corregir altitudes de sesiones ya guardadas o usar altímetro barométrico o mapas de
  elevación.
