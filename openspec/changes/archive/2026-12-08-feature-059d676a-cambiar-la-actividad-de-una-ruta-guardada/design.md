# Design

## Context

`Sesion` es inmutable y `copiaCon` solo admite `exportada`. El nombre de archivo
exportado incluye `actividad.clave` (`nombreBaseSesion`). `HistorialController` cachea
las estadísticas por id y estas dependen de la actividad (velocidad máxima plausible,
`usaRitmo`). Ver proposal.md para motivación y alcance.

## Goals / Non-Goals

**Goals:**
- Cambio persistente y coherente en todas las pantallas sin reiniciar.
- Estado de exportación correcto tras el cambio.

**Non-Goals:**
- Tocar la carpeta SAF, migrar el formato JSON o permitir editar otros campos.

## Decisions

- **`Sesion.copiaCon({bool? exportada, Actividad? actividad})`**: se extiende la copia
  existente; el JSON ya serializa `actividad`, sin cambio de formato.
- **`HistorialController.cambiarActividad(Sesion, Actividad)`** devuelve `bool`: si es la
  misma actividad no hace nada; si no, crea la copia con `exportada: false`, la guarda en
  el repositorio, sustituye la sesión en memoria, elimina su entrada de
  `_cacheEstadisticas` y notifica. Si el guardado falla, no cambia el estado en memoria.
  Alternativa descartada: copiar y guardar en el widget (rompe «sin lógica en widgets»).
- **Pendiente en vez de reexportar automáticamente**: no se escribe en la carpeta sin
  acción del usuario; sigue la política de exportación manual.
- **UI**: acción «Cambiar actividad» en la barra del detalle que abre un selector con
  `Actividad.values` (icono y color del tema). Si `sesion.exportada`, un diálogo de
  confirmación explica que pasará a pendiente y que los archivos antiguos quedan en la
  carpeta.
- **Detalle reactivo**: la pantalla lee la sesión viva del controlador (ya lo hace para
  el check) para refrescar título, icono y estadísticas tras el cambio.

- **Ajuste `actividadPorDefecto`**: nuevo campo de `Ajustes` (clave
  `config.actividad.defecto`, `Actividad.desdeClave` tolerante: clave inválida o ausente
  = Correr) con `ConfiguracionController.cambiarActividadPorDefecto`.
- **Aplicación a la grabación**: `GrabacionController.aplicarActividadPorDefecto` guarda
  el valor y, solo si cambia y la grabación está inactiva, lo copia a la actividad
  seleccionada; así los cambios de otros ajustes (tema, mapas) no pisan la elección
  puntual del usuario. `main.dart` la llama tras cargar los ajustes y desde un listener
  de `ConfiguracionController`. Con grabación en curso no se altera la sesión; el valor
  se usa en el siguiente arranque. Alternativa descartada: leer el ajuste con un callback
  en cada inicio (reiniciaría la elección puntual tras cada grabación).
- **UI**: sección «Actividad» en Ajustes con los chips de `SelectorActividad`, reutilizado.

## Risks / Trade-offs

- [Archivos huérfanos en la carpeta tras reexportar] → se avisa en el diálogo; borrado
  automático queda fuera de alcance.
- [Estadísticas obsoletas por caché] → se invalida la entrada del id y se cubre con test.
- [Cambiar el ajuste durante una grabación no se refleja hasta reabrir la app] →
  aceptable y documentado; la grabación en curso no debe cambiar de actividad.
- [Fallo al guardar] → el estado en memoria no se modifica y se informa al usuario.
