# Tasks

Cada tarea termina con `flutter analyze` y `flutter test` en verde.

## 1. Gobernanza y dependencia

- [x] 1.1 Actualizar `AGENTS.md` (§1, §2, §4, §11.2 y §12) y el contexto y las reglas de `openspec/config.yaml` para permitir el envío solo al servidor que configure el usuario; verificar con `bash scripts/check_openspec_config.sh`
- [x] 1.2 Añadir `flutter_secure_storage` y las reglas de exclusión de la copia de seguridad en el manifiesto; verificar que `flutter build apk` compila

## 2. Modelo y servicios

- [x] 2.1 Añadir `sincronizacion` a `Sesion` (parseo tolerante, `copiaCon`, omisión en exportación y envío, `formato` 3); verificar con tests de serialización y exportación
- [x] 2.2 Crear el almacén de credenciales inyectable y el repositorio de ajustes del servidor, con validación y normalización de la URL; verificar con tests, incluida la contraseña ilegible
- [x] 2.3 Implementar el cliente del servidor (acceso, cierre e importación) con sus errores tipificados; verificar con tests contra un `HttpServer` local, con la exigencia de `https` sustituible solo en tests

## 3. Ajustes del servidor

- [x] 3.1 Sección «Servidor» en Ajustes (guardar, quitar, aviso de envío automático); verificar con widget tests de vacío, configurado, datos inválidos y contraseña por reescribir
- [x] 3.2 Botón «Probar servicio…» con indicador y un mensaje por cada resultado de la spec; verificar con widget tests usando un servidor falso

## 4. Sincronización

- [x] 4.1 Controlador con cola de un envío y la tabla de respuestas del diseño, incluidos reemplazo, bloqueo por credenciales y borrado o cambio durante la subida; verificar con tests unitarios
- [x] 4.2 Sustitución de una sesión en `HistorialController` y marcado como pendiente al cambiar la actividad; verificar que exportar después no pierde el estado
- [x] 4.3 Enganchar el guardado de `GrabacionController`, el arranque y la vuelta a primer plano en `main.dart`; verificar con tests de finalizar, finalizar sin red y borrador recuperado

## 5. Interfaz de rutas

- [x] 5.1 Distintivos de sincronizada y pendiente en historial y detalle, con motivo del rechazo y aviso en el diálogo de borrado; verificar con widget tests, también sin servidor
- [x] 5.2 Botón «Sincronizar pendientes (N)» junto a «Exportar pendientes», sin confirmación y según el filtro, y «Sincronizar» en el detalle; verificar con widget tests de progreso, resultado, «Todo sincronizado», sin servidor y pantalla estrecha

## 6. Documentación y comprobación final

- [x] 6.1 Actualizar el texto de privacidad de Ajustes y Acerca de, `README.md` y `docs/privacidad-y-mapas.md`; verificar con los widget tests de ambas pantallas
- [ ] 6.2 Prueba en un móvil contra el servidor real (probar servicio, grabar con y sin red, subir antiguas, cambiar actividad, contraseña errónea y ficheros excluidos de la copia) y `npm run verify`
