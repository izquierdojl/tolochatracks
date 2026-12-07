# Proposal

**Tipo:** feature

## Why

La actividad se elige al empezar a grabar y no se puede corregir después. Si el usuario
se equivoca (grabó «Correr» y era «Caminar») o la ruta acaba clasificada como «Otras», el
historial, los filtros, el ritmo/velocidad y las estadísticas quedan mal sin remedio.

## What Changes

- El detalle de una ruta guardada ofrece «Cambiar actividad» con las cinco actividades.
- Al confirmar, la sesión se guarda con la nueva actividad y se recalculan estadísticas,
  ritmo o velocidad media, filtro de puntos válidos, color e icono.
- Si la ruta estaba marcada como exportada, pasa a **pendiente** (se quita el check),
  porque los archivos de la carpeta contienen la actividad antigua y el nombre de archivo
  incluye la actividad. La app no toca la carpeta de exportación; los archivos antiguos
  quedan huérfanos y se borran a mano. La siguiente «Exportar pendientes» o «Exportar
  ruta» genera los archivos con el nombre nuevo.
- Se informa al usuario de ese efecto antes de confirmar, solo si la ruta estaba exportada.

- Ajustes permite elegir la **actividad por defecto** (Correr, Caminar, Senderismo,
  Bicicleta u Otras). Se conserva entre arranques y es la actividad preseleccionada en
  la pantalla de grabar al abrir la app. El usuario puede elegir otra antes de cada
  grabación sin alterar el ajuste.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `historial-sesiones`: nuevo requisito para cambiar la actividad de una ruta guardada.
- `configuracion`: nuevo requisito para elegir y recordar la actividad por defecto.
- `grabacion-rutas`: nuevo requisito para preseleccionar esa actividad al grabar.
- `exportacion-sesiones`: nuevo requisito que deja pendiente la ruta exportada cuyo
  contenido cambia por la actividad.

## Impact

- `lib/core/models/sesion.dart` (`copiaCon` admite actividad).
- `lib/features/sesiones/ui/historial_controller.dart` (cambio, guardado, caché de
  estadísticas) y `sesion_detalle_pantalla.dart` (acción y diálogo).
- `lib/features/configuracion` (ajuste, repositorio, controlador y pantalla) y
  `GrabacionController` (actividad inicial).
- Tests de modelo, controlador y widget. Sin cambios de formato JSON ni dependencias.
- Relacionado con el change `feature-3537c0f0-exportar-solo-las-rutas-pendientes`: la
  ruta que queda pendiente es la que ese botón exporta.

## Fuera de alcance

- Cambiar la actividad de una ruta que se está grabando o está en el borrador.
- Cambiar la actividad de la grabación en curso y actividades definidas por el usuario.
- Cambio de actividad por lotes desde el historial.
- Borrar o renombrar los archivos antiguos de la carpeta de exportación.
- Reescribir el JSON interno de forma distinta a cambiar el campo `actividad`.
