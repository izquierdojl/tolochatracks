# feature: Sincronización de rutas con TolochaTracks-web

## Why

Ya existe [TolochaTracks-web](https://github.com/izquierdojl/tolochatracks-web), un
servidor autoalojado para archivar y analizar rutas, pero hoy hay que exportar cada ruta
y subirla a mano. La app debe poder enviarlas sola al servidor propio del usuario, sin
obligar a nadie a tenerlo.

## What Changes

- Sección «Servidor» en Ajustes con URL, correo y contraseña, y un botón «Probar
  servicio…» que comprueba la configuración.
- Al guardar una ruta con el servidor configurado, se sube sola. Si no se puede, queda
  pendiente y se reintenta al abrir o volver a la app.
- Distintivo en las rutas sincronizadas y en las pendientes.
- «Sincronizar pendientes (N)» en el historial, de una pulsación como «Exportar
  pendientes», y «Sincronizar» en el detalle. Sirven también para las rutas anteriores a
  configurar el servidor.
- Un cambio de actividad en una ruta subida la actualiza en el servidor.
- La contraseña se guarda cifrada y fuera de la copia de seguridad de Android.
- Sin servidor configurado, la app se comporta como hasta ahora. La exportación a
  carpeta no cambia.
- Cambio de gobernanza: `AGENTS.md` y `openspec/config.yaml` pasan de «sin backend ni
  subida» a «solo al servidor que configure el usuario».

## Capabilities

### New Capabilities

- `sincronizacion-servidor`: configuración del servidor propio, comprobación, subida de
  rutas, reintentos y estado de sincronización de cada ruta.

### Modified Capabilities

- `acerca-de`: el resumen de privacidad menciona la subida al servidor propio.

## Impact

- Plataforma: Android.
- Dependencia nueva: `flutter_secure_storage`. La red usa `dart:io`, como las
  actualizaciones.
- Código: modelo `Sesion`, grabación (aviso al guardar), historial, detalle, Ajustes,
  arranque y reglas de copia de seguridad del manifiesto.
- Servidor: se usa su API actual (`/api/v1/sesion` y `/api/v1/importaciones`), **sin
  cambios en TolochaTracks-web**.
- Documentación: `AGENTS.md`, `openspec/config.yaml`, `README.md`,
  `docs/privacidad-y-mapas.md`.

## Fuera de alcance

- Cambios en TolochaTracks-web, incluidos los tokens para la app.
- Traer rutas del servidor al móvil.
- Borrar en el servidor las rutas borradas en el móvil.
- Sincronizar con la app cerrada o en tareas programadas.
- HTTP sin cifrar y certificados no reconocidos por el sistema.
- Varios servidores o cuentas a la vez.
