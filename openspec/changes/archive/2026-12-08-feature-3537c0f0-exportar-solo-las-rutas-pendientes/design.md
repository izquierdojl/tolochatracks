# Design

## Context

La marca `Sesion.exportada` ya existe, persiste y se actualiza tras cada exportación
(`HistorialController.actualizarExportadas`). «Exportar todo» envía hoy
`sesionesFiltradas` completo a `ExportacionController.exportar`. Ver proposal.md.

## Goals / Non-Goals

**Goals:**
- Que el botón del historial opere solo sobre las pendientes del filtro.
- Mantener sin cambios `ExportacionController` y el flujo de la ruta individual.

**Non-Goals:**
- Verificar el contenido de la carpeta de destino.
- Cambiar el modelo o su serialización.

## Decisions

- **Selección en `HistorialController`**: nuevo getter `sesionesPendientes` =
  `sesionesFiltradas.where((s) => !s.exportada)`. Mantiene la lógica fuera del widget y
  se testea sin plugins. Alternativa descartada: filtrar en la pantalla.
- **Contador reactivo**: el botón lee `sesionesPendientes.length`; como
  `actualizarExportadas` ya notifica, se refresca solo.
- **Sin pendientes**: botón con `onPressed: null`; se evita así abrir el selector SAF.
  Se muestra un texto de apoyo «Todo exportado» en lugar del contador.
- **Ruta individual intacta**: el detalle sigue llamando a `exportar([sesion])`, por lo
  que permite reexportar tras cambiar de carpeta.
- **Intentadas = pendientes**: `actualizarExportadas(intentadas: ...)` recibe solo los ids
  pendientes, de modo que las marcas de las demás no se tocan.

## Risks / Trade-offs

- [Archivos borrados a mano de la carpeta siguen marcados] → se reexportan desde el
  detalle; fuera de alcance comprobar el disco.
- [Cambio de carpeta deja marcas antiguas] → comportamiento ya especificado; se mantiene.
