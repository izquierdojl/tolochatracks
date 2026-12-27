# Design

## Context

Ver `proposal.md`. API del servidor usada:

| Operación | Detalle |
|---|---|
| `POST /api/v1/sesion` | `{correo, clave, mantener}`. Responde `{cuenta:{correo, nombre, cambioPendiente, …}}` y la cookie `tolochatracks_sesion`. Caduca a los 30 días sin uso o a los 90. |
| `DELETE /api/v1/sesion` | Cierra la sesión. |
| `POST /api/v1/importaciones[?reemplazar=<id>]` | Cuerpo: el JSON de una sesión. Responde `resultados[0]` con `estado`, `ruta.id` y `motivo`. Límite 25 MB. |

Errores: `{error:{code,message}}`. 5 fallos de acceso bloquean la cuenta 15 minutos.
El servidor rechaza `formato` mayor que 3.

## Goals / Non-Goals

**Goals:** guardar en local siempre antes de enviar; reintentos idempotentes; todo
comprobable con fakes, sin red ni plugins.

**Non-Goals:** los de «Fuera de alcance»; no se crea una abstracción para otros
servidores.

## Decisions

1. **Cookie con la contraseña guardada**, no tokens: no exige tocar la web. La cookie se
   reutiliza; ante un 401 se vuelve a entrar una vez. Alternativa: token por dispositivo,
   mejor en seguridad y revocable, aplazada a un change en la web.
2. **`flutter_secure_storage` ^11.2.0** (minSdk 24, el actual) para contraseña y cookie.
   URL, correo y marca de bloqueo van en `shared_preferences`. Alternativa: canal propio
   con Keystore, descartada para no mantener código criptográfico.
3. **Copia de seguridad**: excluir solo los ficheros del almacén seguro con
   `fullBackupContent` y `dataExtractionRules`; `allowBackup` no cambia, para no alterar
   la copia de las rutas. Comprobar en el dispositivo los nombres de fichero que crea la
   librería.
4. **`dart:io` `HttpClient`**, como en actualizaciones: sin dependencia HTTP. Sin seguir
   redirecciones, sin cabecera `Origin`, con tiempos límite (15 s acceso, 60 s subida).
   La app exige `https` ella misma, porque `usesCleartextTraffic` no garantiza nada en
   Dart.
5. **Estado en la sesión**: campo opcional `sincronizacion` con `estado`
   (`pendiente|sincronizada|rechazada`), `destino` (URL normalizada y correo), `idRemoto`
   y `motivo`. Ausente = nunca encolada, así las rutas antiguas no se suben solas.
   `formato` sigue en 3. El campo se omite en la exportación y en el envío.
6. **Envío sin filtrar**: todos los puntos, no la versión filtrada de la exportación; el
   servidor filtra al calcular y así las cifras coinciden.
7. **Estructura**: `lib/core/servicios/servidor.dart` (interfaz y cliente HTTP),
   `lib/core/servicios/credenciales.dart` (almacén inyectable) y
   `lib/features/sincronizacion/{data,ui}` (ajustes, controlador con cola de un solo
   envío y sección de Ajustes).
8. **Disparadores**: `GrabacionController` avisa de cada sesión guardada (cubre app,
   notificación y borrador) sin esperar a la subida; arranque y `resumed` procesan las
   pendientes.
9. **Escritura del estado**: el repositorio ofrece `actualizar`, que relee y escribe la
   sesión en exclusiva con `guardar` y `eliminar`; si ya no existe no se escribe, y si
   cambió la actividad sigue pendiente. El historial sustituye
   esa sesión en memoria sin recargar toda la lista, para que un guardado posterior no
   pise el estado.
10. **Respuestas**:

| Respuesta | Estado local |
|---|---|
| `importada`, `reemplazada`, `repetida` | `sincronizada` con `ruta.id` |
| `repetida` con otra actividad y `reemplazable` | un único `reemplazar` |
| `papelera`, `rechazada`, 413, 422 | `rechazada` con motivo |
| 404 o 409 al reemplazar | un envío normal, sin `reemplazar` |
| sin red, tiempo agotado, 5xx, 429 | `pendiente`; se detiene la cola |
| credenciales, cuenta o contraseña no válidas | `pendiente`; bloqueo hasta revisar Ajustes |

11. **Probar servicio**: inicia sesión con lo escrito y la cierra al momento. Si la
    contraseña está vacía y ya hay una guardada para esa URL y correo, usa esa.

## Risks / Trade-offs

- [La contraseña permite entrar en la web] → cifrada, fuera de copias y borrable.
- [Android mata el proceso tras finalizar desde la notificación] → queda pendiente y se
  envía al abrir.
- [Proxy sin `TRUSTED_PROXIES`: `HTTPS_REQUIRED` u `ORIGIN_NOT_ALLOWED`] → mensaje
  específico en «Probar servicio…».
- [Certificado propio instalado en el móvil que Dart no reconozca] → fuera de alcance; se
  informa como certificado no válido.
- [La API del servidor cambia] → el cliente trata como error cualquier respuesta que no
  reconozca.
- [Ruta borrada definitivamente en la web y cambiada de actividad en el móvil] → se
  vuelve a crear; es una acción del usuario sobre esa ruta.

## Migration Plan

Las sesiones sin `sincronizacion` siguen siendo válidas. Volver a una versión anterior
ignora el campo y lo pierde al reescribir la sesión; reenviarla no duplica.
