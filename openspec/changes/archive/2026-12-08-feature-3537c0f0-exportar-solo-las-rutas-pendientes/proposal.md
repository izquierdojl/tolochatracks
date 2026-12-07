# Proposal

**Tipo:** feature

## Why

«Exportar todo» reescribe en la carpeta de exportación todas las rutas visibles, aunque
la mayoría ya estén exportadas. Con un historial grande es lento, repite escrituras
innecesarias y no distingue qué falta por sacar del dispositivo.

## What Changes

- «Exportar todo» pasa a exportar únicamente las sesiones visibles según el filtro que
  **no** están marcadas como exportadas (pendientes).
- El botón muestra cuántas rutas pendientes hay y se renombra a «Exportar pendientes».
- Si no hay ninguna pendiente, el botón queda desactivado y la app informa de que todo
  está exportado, sin abrir el selector de carpeta.
- Exportar una ruta desde su detalle sigue reexportándola siempre, esté o no marcada.

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `exportacion-sesiones`: el requisito «Exportar el historial visible» pasa a exportar
  solo las pendientes del filtro activo.

## Impact

- `lib/features/sesiones/ui/historial_pantalla.dart` y `historial_controller.dart`
  (selección de pendientes y botón).
- Tests de controlador y widget del historial.
- Sin cambios en modelo, formato de archivo, permisos ni dependencias.

## Fuera de alcance

- Detectar si los archivos siguen existiendo en la carpeta (el estado es la marca
  persistida, no una comprobación del disco).
- Reexportar a una carpeta nueva las rutas ya marcadas (se hace desde el detalle).
- Cambiar la actividad de una ruta (change independiente).
- Exportación automática o en segundo plano.
