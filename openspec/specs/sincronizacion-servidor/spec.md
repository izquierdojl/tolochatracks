# sincronizacion-servidor Specification

## Purpose

Permite enviar las rutas guardadas al servidor TolochaTracks-web propio del usuario, de
forma opcional, y saber cuáles están ya en él.

## Requirements

### Requirement: Servidor opcional

La app SHALL funcionar sin servidor configurado igual que hasta ahora: sin conexiones a
ningún servidor de rutas, sin distintivos de sincronización ni acciones para sincronizar.

#### Scenario: Sin configurar

- **WHEN** el usuario graba una ruta sin haber configurado un servidor
- **THEN** la ruta se guarda, no se envía nada y no aparece nada sobre sincronización
  fuera de Ajustes

### Requirement: Configuración del servidor

Ajustes SHALL permitir guardar y quitar la URL, el correo y la contraseña de un servidor,
y SHALL explicar antes de guardar que las rutas nuevas se enviarán solas a él. Guardar
SHALL NOT exigir conexión.

#### Scenario: Guardar el servidor

- **WHEN** el usuario introduce una URL `https`, correo y contraseña y pulsa Guardar
- **THEN** la configuración se conserva al reiniciar la app

#### Scenario: Datos incompletos o URL sin cifrar

- **WHEN** falta un campo o la URL no empieza por `https://`
- **THEN** no se guarda y se explica el motivo en español

#### Scenario: Quitar el servidor

- **WHEN** el usuario quita el servidor y confirma
- **THEN** se borran la URL, el correo y las credenciales, las rutas se conservan y la app
  deja de enviar y de mostrar distintivos

### Requirement: Protección de la contraseña

La app MUST guardar cifradas la contraseña y la sesión del servidor, MUST excluirlas de la
copia de seguridad de Android y SHALL NOT mostrarlas, registrarlas ni incluirlas en
exportaciones.

#### Scenario: Móvil restaurado

- **WHEN** la app se restaura en otro móvil y no puede leer la contraseña
- **THEN** no falla, no envía nada y Ajustes pide escribirla de nuevo

### Requirement: Probar el servicio

Ajustes SHALL ofrecer «Probar servicio…», que comprueba los datos escritos en pantalla
iniciando sesión, sin guardar la configuración ni enviar rutas, y muestra el resultado en
español.

#### Scenario: Configuración correcta

- **WHEN** el servidor responde y acepta las credenciales
- **THEN** se indica que el servicio está bien configurado y con qué cuenta

#### Scenario: Comprobación en curso

- **WHEN** la comprobación no ha terminado
- **THEN** se muestra un indicador y el botón no admite otra pulsación

#### Scenario: Fallo identificado

- **WHEN** no hay conexión, el certificado no es válido, la dirección no es un servidor
  TolochaTracks-web, las credenciales son incorrectas, la cuenta está desactivada, hay
  demasiados intentos o el servidor exige HTTPS en su proxy
- **THEN** se muestra un mensaje distinto para cada caso y la configuración guardada no
  cambia

#### Scenario: Cambio de contraseña pendiente

- **WHEN** las credenciales son correctas pero la cuenta debe cambiar su contraseña
- **THEN** se pide hacerlo desde la web antes de sincronizar

### Requirement: Subida automática al guardar

Con el servidor configurado, al guardar una ruta finalizada la app SHALL enviarla completa
sin intervención del usuario y sin retrasar el guardado local.

#### Scenario: Con conexión

- **WHEN** finaliza una ruta desde la app o desde la notificación y el servidor responde
- **THEN** la ruta queda marcada como sincronizada

#### Scenario: Sin conexión

- **WHEN** finaliza una ruta y el servidor no es accesible
- **THEN** la ruta se guarda en el móvil y queda pendiente, sin interrumpir al usuario

#### Scenario: Borrador recuperado

- **WHEN** el usuario recupera un borrador y lo finaliza
- **THEN** la ruta se envía como cualquier otra

### Requirement: Reintento de pendientes

La app SHALL reintentar las rutas pendientes al abrirse y al volver a primer plano, y
SHALL NOT enviar nada en tareas programadas con la app cerrada.

#### Scenario: Vuelve la conexión

- **WHEN** hay rutas pendientes y el usuario abre la app con conexión
- **THEN** se envían de una en una y quedan sincronizadas

#### Scenario: Rutas anteriores a la configuración

- **WHEN** existen rutas guardadas antes de configurar el servidor
- **THEN** no se envían solas

### Requirement: Sincronizar pendientes

Con servidor configurado, el historial SHALL ofrecer junto a «Exportar pendientes» el
botón «Sincronizar pendientes» con el número de rutas visibles que no están en el servidor
actual, incluidas las anteriores a configurarlo. Con una sola pulsación SHALL enviarlas,
sin pedir confirmación.

#### Scenario: Sincronizar todo

- **WHEN** hay rutas sin sincronizar, antiguas o pendientes, y el usuario pulsa el botón
- **THEN** se envían de una en una, se muestra el progreso y al terminar se indica cuántas
  se sincronizaron y cuántas fallaron

#### Scenario: Con filtro activo

- **WHEN** el historial está filtrado por una actividad
- **THEN** el número y el envío incluyen solo las rutas visibles

#### Scenario: Nada que sincronizar

- **WHEN** todas las rutas visibles están sincronizadas
- **THEN** el botón aparece desactivado con el texto «Todo sincronizado»

### Requirement: Sincronizar una ruta

Con servidor configurado, el detalle SHALL ofrecer «Sincronizar» para una ruta que no
esté sincronizada.

#### Scenario: Desde el detalle

- **WHEN** el usuario pulsa «Sincronizar» en una ruta pendiente y el servidor responde
- **THEN** la ruta queda sincronizada y se informa del resultado

### Requirement: Sin duplicados

La app SHALL marcar como sincronizada una ruta que el servidor ya tenga, y reintentar un
envío SHALL NOT crear otra copia.

#### Scenario: Respuesta perdida

- **WHEN** el servidor recibió la ruta pero la app no recibió la respuesta y la reenvía
- **THEN** la ruta queda sincronizada y el servidor conserva una sola

### Requirement: Rutas no aceptadas

Cuando el servidor no acepte una ruta, la app SHALL conservarla, guardar el motivo,
mostrarlo en el detalle y SHALL NOT reintentarla sola.

#### Scenario: Ruta rechazada

- **WHEN** el servidor rechaza la ruta, por ejemplo por tener menos de dos puntos
- **THEN** el detalle muestra el motivo y permite reintentar a mano

#### Scenario: Ruta en la papelera del servidor

- **WHEN** el servidor indica que la ruta está en su papelera
- **THEN** la app no la restaura, no la marca como sincronizada e informa de ello

### Requirement: Credenciales que dejan de valer

Si el servidor no acepta las credenciales, la app SHALL dejar de intentar iniciar sesión
hasta que el usuario guarde de nuevo la configuración o la pruebe con éxito, y SHALL
avisar en Ajustes.

#### Scenario: Contraseña cambiada en la web

- **WHEN** la sesión caduca y la contraseña guardada ya no vale
- **THEN** se hace un solo intento, las rutas quedan pendientes y Ajustes pide revisar la
  contraseña

#### Scenario: Sesión caducada

- **WHEN** la sesión caduca y las credenciales siguen valiendo
- **THEN** la app inicia sesión de nuevo y envía la ruta sin preguntar

### Requirement: Estado visible de cada ruta

El historial y el detalle SHALL mostrar un distintivo accesible para las rutas
sincronizadas y otro para las pendientes, independientes del check de exportada.

#### Scenario: Ruta sincronizada y exportada

- **WHEN** una ruta está sincronizada y exportada
- **THEN** se muestran los dos distintivos

#### Scenario: Cambio de servidor o de cuenta

- **WHEN** el usuario configura otra URL u otro correo
- **THEN** las rutas sincronizadas con el anterior no muestran el distintivo

### Requirement: Cambios de actividad

Al cambiar la actividad de una ruta sincronizada, la app SHALL dejarla pendiente y SHALL
actualizar la misma ruta en el servidor. Una actividad corregida en la web SHALL
prevalecer allí.

#### Scenario: Corregir la actividad en el móvil

- **WHEN** el usuario cambia de Correr a Caminar una ruta sincronizada
- **THEN** el servidor actualiza esa ruta sin crear otra

### Requirement: Borrado local

Eliminar una ruta en la app SHALL NOT eliminarla del servidor, y el diálogo SHALL decirlo
si la ruta está sincronizada.

#### Scenario: Borrar una ruta sincronizada

- **WHEN** el usuario elimina una ruta sincronizada
- **THEN** desaparece del móvil y sigue en el servidor

#### Scenario: Borrar durante la subida

- **WHEN** el usuario elimina una ruta mientras se está enviando
- **THEN** la ruta no reaparece en el móvil
