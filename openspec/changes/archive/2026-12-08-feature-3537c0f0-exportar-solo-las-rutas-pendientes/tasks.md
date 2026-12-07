# Tasks

## 1. Selección de pendientes

- [x] 1.1 Añadir `sesionesPendientes` a `HistorialController` y verificar con tests unitarios que respeta el filtro, excluye las marcadas y se actualiza tras `actualizarExportadas`.

## 2. Botón del historial

- [x] 2.1 Cambiar `_exportarTodo` para exportar solo `sesionesPendientes` y pasar esos ids como `intentadas`; verificar con un test de widget con un fake de exportación que solo se escriben los archivos de las pendientes y que las marcadas no cambian.
- [x] 2.2 Renombrar el botón a «Exportar pendientes» con contador, desactivarlo si no hay pendientes y mostrar «Todo exportado»; verificar con tests de widget de los estados con pendientes, sin pendientes y con filtro.
- [x] 2.3 Verificar con un test que sin carpeta configurada y con pendientes se pide la carpeta, y que sin pendientes no se abre el selector.

## 3. Cierre

- [x] 3.1 Ejecutar `npm run verify` (analyze, test, format) y `bash scripts/check_changes.sh` en verde.
