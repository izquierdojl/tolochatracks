# Tasks

## 1. Modelo y controlador

- [x] 1.1 Extender `Sesion.copiaCon` con `actividad` y verificar con un test de modelo que el resto de campos se conserva y que el JSON round-trip guarda la nueva clave.
- [x] 1.2 Añadir `HistorialController.cambiarActividad` (misma actividad = sin cambios, desmarca `exportada`, guarda, actualiza memoria, invalida la caché de estadísticas); verificar con tests unitarios con repositorio fake: cambio correcto, misma actividad, ruta exportada pasa a pendiente, estadísticas recalculadas (ritmo vs velocidad) y fallo de guardado sin cambiar la memoria.

## 2. Interfaz del detalle

- [x] 2.1 Añadir la acción «Cambiar actividad» con selector de las cinco actividades y diálogo de confirmación solo si la ruta estaba exportada; verificar con tests de widget: selector con la actual marcada, cancelar, confirmar y aviso presente solo en rutas exportadas.
- [x] 2.2 Hacer que el detalle y la tarjeta del historial reflejen la nueva actividad (título, icono, color, ritmo/velocidad, filtro y totales); verificar con un test de widget que, con filtro Correr, la ruta cambiada a Caminar desaparece de la lista y los totales se recalculan.
- [x] 2.3 Verificar con un test que tras cambiar la actividad de una ruta exportada, exportarla genera nombres de archivo con la clave nueva y la deja marcada, y que los archivos antiguos no se piden borrar.

## 3. Actividad por defecto

- [x] 3.1 Añadir `actividadPorDefecto` a `Ajustes`, `ConfiguracionRepositorio` y `ConfiguracionController.cambiarActividadPorDefecto`; verificar con tests de que el valor inicial es Correr, se persiste entre instancias y una clave inválida cae a Correr.
- [x] 3.2 Añadir `GrabacionController.aplicarActividadPorDefecto` y conectarlo en `main.dart`; verificar con tests unitarios: se aplica con la grabación inactiva, no pisa la elección puntual al repetirse el mismo valor y no cambia la sesión en curso.
- [x] 3.3 Añadir la sección «Actividad» en Ajustes con el selector; verificar con tests de widget: aparece Correr por defecto, elegir Bicicleta la deja seleccionada y la pantalla de grabar la muestra preseleccionada.

## 4. Cierre

- [x] 4.1 Ejecutar `npm run verify` (analyze, test, format) y `bash scripts/check_changes.sh` en verde.
