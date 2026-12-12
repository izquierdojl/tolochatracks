# Proposal

## Why

En el detalle de una ruta, la cifra protagonista de la cabecera es el tiempo activo mientras que la distancia —el dato que primero se mira al terminar una ruta— queda enterrada en la rejilla, y el tiempo activo aparece repetido hasta tres veces en la misma pantalla (cabecera, rejilla y tarjeta inferior). Además, la AppBar acumula cuatro iconos sin etiqueta junto a un título largo, con la acción destructiva (eliminar) al mismo nivel visual que compartir o exportar.

## What Changes

- La cabecera del detalle muestra la **distancia como cifra héroe** (tipografía grande, cifras tabulares), seguida del ritmo o velocidad media y, en secundario, el tiempo activo; se elimina la duplicidad del tiempo activo en la rejilla.
- Compartir y Exportar permanecen como botones con icono en la AppBar (con su tooltip actual).
- Cambiar actividad y Eliminar pasan al menú desbordante (⋮) con etiqueta visible e icono; Eliminar conserva su icono de papelera dentro del menú.
- Sin cambios en cálculos, diálogos (cambiar actividad, eliminar con archivos), exportación ni compartir: mismos callbacks y mismos flujos.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

Ninguna. Mismos datos y mismas acciones; solo cambia su jerarquía y ubicación visual. El change marca `skip_specs: true`.

## Impact

- Código: `lib/features/sesiones/ui/sesion_detalle_pantalla.dart` únicamente.
- Dependencias: ninguna.
- Tests: se actualizan los buscadores de iconos en la AppBar a los nuevos puntos de acceso (menú ⋮), reforzando que las acciones siguen existiendo.

## Fuera de alcance

- Botones etiquetados en fila bajo la cabecera (alternativa evaluada: los iconos con tooltip en la AppBar dan abasto para dos acciones frecuentes).
- Cambiar la rejilla de estadísticas más allá de desduplicar el tiempo activo.
- Nuevas acciones sobre la sesión.
