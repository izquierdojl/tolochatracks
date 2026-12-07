# exportacion-sesiones Specification

## Purpose
Permite sacar las rutas del dispositivo en formatos abiertos y elegir una vez la carpeta
de destino, con control total del usuario.

## Requirements

### Requirement: Formatos de exportación

La app SHALL exportar cada sesión en dos archivos: GPX 1.1 válido, con metadatos y un
`<trkseg>` por segmento, con un `trkpt` por punto con latitud, longitud, altitud (si
existe) y tiempo; y JSON nativo con la sesión completa serializada, incluidos los cortes
de segmento. Las sesiones antiguas con huecos superiores a 60 segundos SHALL exportarse
con un `<trkseg>` por hueco, sin modificar el JSON interno.

#### Scenario: Exportar una ruta con altitudes

- **WHEN** el usuario exporta una sesión con altitudes
- **THEN** el GPX contiene un `trkpt` por punto con `<ele>` y `<time>` y el JSON conserva
  la sesión íntegra

#### Scenario: Ruta sin altitudes

- **WHEN** la sesión no tiene altitud en sus puntos
- **THEN** el GPX omite `<ele>` en esos puntos sin dejar el archivo inválido

#### Scenario: Ruta con pausas

- **WHEN** la sesión tiene dos pausas
- **THEN** el GPX contiene tres `<trkseg>` y ningún segmento contiene el tramo recto entre
  los extremos de una pausa

#### Scenario: Sesión antigua con un hueco

- **WHEN** se exporta una sesión guardada antes de existir los segmentos y tiene un hueco
  de más de 60 segundos
- **THEN** el GPX separa el hueco en dos `<trkseg>` y el JSON exportado conserva la
  información sin alterar el archivo interno

### Requirement: Nombres de archivo

Los nombres SHALL ser estables, sin caracteres problemáticos y distinguir sesión y
formato, con la fecha, la actividad y un identificador de la sesión.

#### Scenario: Actividad con acentos

- **WHEN** la actividad es «Senderismo» o el nombre contiene acentos
- **THEN** el nombre del archivo usa solo caracteres ASCII seguros y no se sobrescribe
  con otra sesión

### Requirement: Selección de carpeta

La app SHALL usar el selector SAF de Android para que el usuario elija la carpeta de
exportación y SHALL conservar el permiso entre arranques. La carpeta y su nombre SHALL
poder cambiarse o quitarse desde Ajustes.

#### Scenario: Elegir carpeta

- **WHEN** el usuario elige una carpeta en Ajustes
- **THEN** la app guarda su URI persistente y muestra el nombre de la carpeta

#### Scenario: Cancelar la selección

- **WHEN** el usuario cierra el selector sin elegir carpeta
- **THEN** no se exporta nada y se conserva la carpeta anterior si existía

#### Scenario: Permiso perdido

- **WHEN** la carpeta guardada ya no es accesible
- **THEN** la exportación falla con un mensaje que pide volver a elegirla

### Requirement: Exportar una sesión

El detalle SHALL ofrecer «Exportar ruta». Si no hay carpeta configurada, SHALL pedir
elegirla antes de exportar. Al terminar, SHALL informar de los archivos escritos o del
error, sin borrar la sesión local, y SHALL actualizar el estado de exportación de la
sesión según el resultado.

#### Scenario: Exportación correcta

- **WHEN** hay carpeta configurada y el usuario exporta una sesión
- **THEN** se escriben el GPX y el JSON, se muestra un mensaje de éxito y la sesión queda
  marcada como exportada

#### Scenario: Sin carpeta

- **WHEN** no hay carpeta configurada y el usuario pulsa exportar
- **THEN** se abre el selector y, si se elige una, continúa la exportación

#### Scenario: Exportación incompleta

- **WHEN** solo uno de los dos archivos se escribe correctamente
- **THEN** se informa del error y la sesión no queda marcada como exportada

### Requirement: Exportar el historial visible

El historial SHALL ofrecer «Exportar pendientes» para las sesiones visibles según el
filtro activo que no estén marcadas como exportadas, con el mismo comportamiento de
carpeta y el mismo informe. El botón SHALL mostrar el número de rutas pendientes y SHALL
estar desactivado si no hay ninguna. Al terminar, SHALL actualizar el estado de
exportación solo de las sesiones cuyos dos archivos se escribieron correctamente. Las
sesiones ya marcadas SHALL NOT reescribirse.

#### Scenario: Exportar todas las rutas

- **WHEN** el historial muestra todas las rutas, ninguna exportada, y el usuario pulsa
  «Exportar pendientes»
- **THEN** se exportan dos archivos por cada sesión visible y todas quedan marcadas

#### Scenario: Exportar las rutas pendientes

- **WHEN** el historial muestra cinco rutas, dos ya exportadas, y el usuario pulsa
  «Exportar pendientes»
- **THEN** se escriben dos archivos por cada una de las tres pendientes, las dos
  marcadas no se tocan y las tres quedan marcadas

#### Scenario: Contador en el botón

- **WHEN** hay tres rutas pendientes en el filtro activo
- **THEN** el botón indica tres pendientes y el número cambia al cambiar de filtro

#### Scenario: Nada pendiente

- **WHEN** todas las rutas visibles están marcadas como exportadas
- **THEN** el botón está desactivado, la app indica que todo está exportado y no abre el
  selector de carpeta

#### Scenario: Pendientes sin carpeta configurada

- **WHEN** hay rutas pendientes, no hay carpeta configurada y el usuario pulsa el botón
- **THEN** se abre el selector y, si se elige una carpeta, continúa la exportación

#### Scenario: Error parcial en una sesión

- **WHEN** una sesión pendiente falla al exportar y las demás terminan correctamente
- **THEN** las correctas quedan marcadas y la fallida sigue pendiente, y el mensaje
  informa del error

#### Scenario: Reexportar una ruta ya marcada

- **WHEN** el usuario exporta desde el detalle una ruta ya marcada como exportada
- **THEN** se reescriben sus dos archivos y la marca se actualiza según el resultado

### Requirement: Estado de exportación de una sesión

La app SHALL recordar si la última exportación intentada de cada sesión completó su GPX y
su JSON. El estado SHALL persistir entre arranques y SHALL mostrarse con un check en el
historial y en el detalle. Una exportación fallida o incompleta SHALL desmarcar la
sesión; una exportación correcta posterior SHALL marcarla.

#### Scenario: Primera exportación correcta

- **WHEN** el usuario exporta una sesión y se escriben los dos archivos
- **THEN** la sesión queda marcada y el check sigue visible tras reiniciar la app

#### Scenario: Reexportación fallida

- **WHEN** una sesión ya marcada se vuelve a exportar y falla
- **THEN** la sesión deja de mostrarse como exportada, porque la última exportación no
  completó los dos archivos

#### Scenario: Sesión antigua sin estado

- **WHEN** la app abre una sesión guardada antes de existir este estado
- **THEN** se trata como no exportada y se puede exportar con normalidad

#### Scenario: Cambiar de carpeta

- **WHEN** el usuario cambia la carpeta de exportación
- **THEN** las marcas existentes se conservan y las nuevas exportaciones usan la carpeta
  actual

### Requirement: Borrado de los archivos exportados

Al eliminar una sesión marcada como exportada, la app SHALL ofrecer borrar también su GPX
y su JSON de la carpeta de exportación actual. La opción SHALL estar desmarcada por
defecto y SHALL indicar la carpeta. Si no hay carpeta o el permiso se perdió, la app SHALL
explicarlo y SHALL permitir eliminar solo la sesión local.

#### Scenario: Borrar ruta y archivos

- **WHEN** el usuario confirma la eliminación con la opción de borrar archivos marcada
- **THEN** se borran la sesión local, el GPX y el JSON de la carpeta actual

#### Scenario: Conservar los archivos

- **WHEN** el usuario confirma la eliminación sin marcar la opción
- **THEN** se borra solo la sesión local y los archivos exportados permanecen

#### Scenario: Sin carpeta configurada

- **WHEN** la sesión está marcada pero no hay carpeta de exportación configurada
- **THEN** la app explica que no puede borrar los archivos y permite eliminar solo la
  sesión

#### Scenario: Permiso perdido

- **WHEN** la carpeta ya no es accesible al borrar los archivos
- **THEN** la sesión local se elimina y la app informa de que los archivos no se pudieron
  borrar

#### Scenario: Archivos ya ausentes

- **WHEN** los archivos ya no están en la carpeta actual
- **THEN** la sesión local se elimina y la app informa de que no se encontraron los
  archivos

### Requirement: Errores parciales

Si algunos archivos fallan, la app SHALL informar de cuántos se exportaron y qué errores
hubo, sin marcar la operación como totalmente correcta.

#### Scenario: Una carpeta deja de aceptar escritura

- **WHEN** la escritura de uno de los archivos falla
- **THEN** el mensaje indica los exportados y los errores, y los archivos correctos se
  conservan

### Requirement: Exportación de la ruta válida

La exportación SHALL usar los mismos puntos válidos que las estadísticas y el mapa. Los
puntos descartados por precisión o por salto SHALL NOT aparecer en el GPX ni en el JSON
exportado, aunque la sesión interna los conserve. El GPX y el JSON exportados SHALL
contener la misma ruta y los mismos segmentos.

#### Scenario: Punto descartado

- **WHEN** una sesión tiene un punto descartado por precisión
- **THEN** no aparece en el GPX ni en el JSON exportado y la ruta coincide con el mapa y
  las estadísticas

#### Scenario: Sesión antigua con puntos descartados

- **WHEN** se exporta una sesión antigua que contiene un punto de 54,7 m de precisión
- **THEN** se omite y el resto de la ruta se exporta con sus segmentos

### Requirement: Cambio de actividad de una ruta exportada

Cuando cambia la actividad de una sesión marcada como exportada, la app SHALL
desmarcarla como exportada, porque los archivos exportados contienen la actividad
anterior y su nombre la incluye. La app SHALL NOT borrar ni modificar archivos de la
carpeta de exportación por este motivo. La siguiente exportación SHALL escribir los
archivos con el nombre correspondiente a la actividad nueva.

#### Scenario: Ruta exportada que cambia de actividad

- **WHEN** el usuario cambia la actividad de una ruta marcada como exportada
- **THEN** la ruta deja de mostrar el check, entra en las pendientes de exportación y los
  archivos antiguos permanecen en la carpeta

#### Scenario: Reexportar tras el cambio

- **WHEN** el usuario exporta la ruta tras cambiar su actividad
- **THEN** se escriben un GPX y un JSON con la actividad y el nombre nuevos y la ruta
  queda marcada

#### Scenario: Ruta no exportada

- **WHEN** el usuario cambia la actividad de una ruta que no estaba exportada
- **THEN** sigue sin estar exportada y no aparece ningún aviso sobre archivos
