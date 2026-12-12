# Proposal

## Why

El selector de actividad es el control más importante de la pantalla de inicio («elige y pulsa empezar»), pero hoy son `ChoiceChip` de unos 32 dp de alto en un `Wrap`: pequeños para tocarse con la mano en marcha y poco legibles de un vistazo al aire libre. El mismo widget se reutiliza para la actividad por defecto en Ajustes, así que mejorarlo en un único punto beneficia a las dos pantallas.

## What Changes

- Sustituir el `Wrap` de `ChoiceChip` por una fila horizontal desplazable de tarjetas seleccionables icono + etiqueta (alto cómodo ≥48 dp, objetivo ~72 dp con icono sobre el texto).
- La actividad seleccionada se distingue con el tinte de su color (`Actividad.color`) y un borde de ese color; las demás usan superficie neutra con borde suave.
- Se mantiene la semántica de seleccionado y el estado deshabilitado (bloqueado por borrador en la pantalla de inicio).
- Sin cambios en el modelo `Actividad`, en la actividad por defecto ni en ningún controlador.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

Ninguna. Es una refactorización de presentación: mismas cinco actividades, misma selección única, mismo estado deshabilitado. El change marca `skip_specs: true`.

## Impact

- Código: `lib/features/grabacion/ui/widgets/selector_actividad.dart` principalmente; consumidores sin cambios (`grabacion_pantalla.dart`, `configuracion_pantalla.dart`).
- Dependencias: ninguna.
- Tests: se actualizan los buscadores que inspeccionaban `ChoiceChip` en este selector; las aserciones de comportamiento (seleccionar, deshabilitado) se mantienen o refuerzan.

## Fuera de alcance

- Nuevas actividades o iconos propios por actividad.
- Cambiar cómo se recuerda la actividad por defecto entre sesiones.
- El botón grande de Empezar (su acabado forma parte del change de micro-animaciones).
