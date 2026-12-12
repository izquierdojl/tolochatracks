# historial-sesiones Specification

## Purpose
Permite consultar y gestionar las rutas guardadas en el dispositivo, con un resumen
agregado y una ficha detallada por sesión.

## Requirements

### Requirement: Listado del historial

La app SHALL mostrar las sesiones guardadas ordenadas de la más reciente a la más antigua,
con la actividad, la fecha y, en una misma fila, la distancia, la duración y la media total
en km/h, cualquiera que sea la actividad. Las sesiones marcadas como exportadas SHALL
mostrar un check visible y accesible.

#### Scenario: Varias rutas

- **WHEN** existen varias sesiones guardadas
- **THEN** se listan de la más reciente a la más antigua con sus datos resumidos

#### Scenario: Sin rutas

- **WHEN** no hay sesiones guardadas
- **THEN** se muestra un estado vacío en español que invita a grabar la primera ruta

#### Scenario: Ruta exportada

- **WHEN** una sesión está marcada como exportada
- **THEN** su tarjeta muestra un check con una etiqueta accesible que indica que tiene
  copia en disco

#### Scenario: Ruta no exportada

- **WHEN** una sesión no está marcada como exportada
- **THEN** su tarjeta no muestra el check

#### Scenario: Medias en bicicleta

- **WHEN** la sesión es de bicicleta
- **THEN** la tarjeta muestra solo la media total, en km/h y sin la media en movimiento

#### Scenario: Medias al correr o caminar

- **WHEN** la actividad de la sesión usa ritmo
- **THEN** la tarjeta muestra la media total en km/h y no en min/km

### Requirement: Totales del historial

La parte superior del historial SHALL mostrar el número de rutas, la distancia total y el
tiempo total de las sesiones visibles según el filtro activo.

#### Scenario: Totales sin filtro

- **WHEN** el historial muestra todas las rutas
- **THEN** los totales suman todas las sesiones guardadas

#### Scenario: Totales con filtro

- **WHEN** el usuario filtra por una actividad
- **THEN** los totales y la lista se recalculan solo con las sesiones de esa actividad

### Requirement: Filtro por actividad

El historial SHALL ofrecer un filtro por actividad (todas, correr, caminar, senderismo,
bicicleta, otras). El filtro SHALL conservarse mientras dure la pantalla y SHALL mostrar
un estado vacío específico si no hay sesiones de esa actividad.

#### Scenario: Filtrar por bicicleta sin rutas

- **WHEN** el usuario selecciona Bicicleta y no hay sesiones de bicicleta
- **THEN** se muestra un mensaje de vacío para ese filtro sin perder las demás rutas

### Requirement: Detalle de una sesión

Al pulsar una tarjeta, la app SHALL abrir una pantalla con la actividad, la fecha, la
duración y las estadísticas completas calculadas a partir de los puntos: distancia,
tiempo activo, tiempo total, ritmo o velocidad media, velocidad máxima, desnivel positivo
y negativo, altitud mínima y máxima y número de puntos. El detalle SHALL incluir además
una tarjeta de gráficos conmutables (Distancia, Velocidad, Altitud y Por minuto), una
tabla de parciales por kilómetro y el mapa de la ruta. Si la sesión está marcada como
exportada, el detalle SHALL mostrar el check «Exportada a disco».

#### Scenario: Fila de medias

- **WHEN** el usuario abre el detalle de una sesión de cualquier actividad
- **THEN** justo encima de los desniveles ve una fila con «Media total» y «En movimiento»
  en km/h, y conserva el ritmo o velocidad media y la velocidad máxima

#### Scenario: Medias sin movimiento

- **WHEN** la sesión no acumula distancia
- **THEN** «Media total» y «En movimiento» muestran «—»

#### Scenario: Detalle de una ruta con altitudes

- **WHEN** la sesión tiene puntos con altitud
- **THEN** el detalle muestra los desniveles y las altitudes mínima y máxima

#### Scenario: Sesión sin altitudes

- **WHEN** la sesión no tiene datos de altitud
- **THEN** el detalle muestra «—» en los campos de altitud sin fallar

#### Scenario: Actividad de bicicleta

- **WHEN** la sesión es de bicicleta
- **THEN** el detalle usa velocidad en km/h en lugar de ritmo min/km

#### Scenario: Detalle con gráficos y parciales

- **WHEN** el usuario abre una sesión con puntos suficientes
- **THEN** el detalle muestra la tarjeta de gráficos y la tabla de parciales junto a las
  estadísticas existentes

#### Scenario: Detalle con mapa

- **WHEN** el usuario abre una sesión con puntos
- **THEN** el detalle muestra el mapa de la ruta junto a las estadísticas y los gráficos

#### Scenario: Sesión exportada

- **WHEN** el usuario abre una sesión marcada como exportada
- **THEN** el detalle muestra el check «Exportada a disco»

#### Scenario: Sesión no exportada

- **WHEN** el usuario abre una sesión sin marcar como exportada
- **THEN** el detalle no muestra el check

### Requirement: Eliminación de sesiones

La app SHALL permitir eliminar una sesión desde su detalle, pidiendo confirmación. Al
confirmar, SHALL borrar el archivo interno, volver al historial y actualizar los totales;
si no quedan sesiones, SHALL mostrar el estado vacío. Si la sesión está marcada como
exportada, el diálogo SHALL ofrecer, desmarcada por defecto, la opción de borrar también
su GPX y su JSON de la carpeta de exportación actual, e indicará la carpeta. La
eliminación local SHALL completarse aunque falle el borrado de los archivos externos,
informando del resultado.

#### Scenario: Eliminar la única ruta

- **WHEN** el usuario confirma la eliminación de la única sesión
- **THEN** el archivo se borra, el historial queda vacío y se muestra el estado vacío

#### Scenario: Cancelar la eliminación

- **WHEN** el usuario abre la confirmación y pulsa Cancelar
- **THEN** la sesión sigue existiendo y el detalle permanece abierto

#### Scenario: Eliminar ruta y archivos exportados

- **WHEN** el usuario marca la opción de borrar los archivos y confirma
- **THEN** se borran la sesión local, el GPX y el JSON de la carpeta indicada, y se
  informa de que la ruta y sus archivos se eliminaron

#### Scenario: Conservar los archivos exportados

- **WHEN** el usuario no marca la opción de borrar los archivos y confirma
- **THEN** se borra solo la sesión local y los archivos exportados permanecen en la
  carpeta

#### Scenario: Ruta no exportada

- **WHEN** la sesión no está marcada como exportada
- **THEN** el diálogo no ofrece borrar archivos y se elimina solo la sesión local

#### Scenario: Sin carpeta configurada

- **WHEN** la sesión está marcada pero no hay carpeta de exportación configurada
- **THEN** el diálogo explica que los archivos no se pueden borrar y permite eliminar
  solo la sesión local

#### Scenario: Error al borrar los archivos

- **WHEN** la sesión local se elimina pero el borrado de los archivos falla
- **THEN** se informa de los archivos que no se pudieron borrar sin deshacer la
  eliminación de la ruta

### Requirement: Estados y errores del historial

El historial SHALL mostrar estados de carga, error y vacío; un error de lectura SHALL
ofrecer reintento en español y no impedir volver a grabar.

#### Scenario: Error al leer

- **WHEN** el repositorio falla al listar las sesiones
- **THEN** el historial muestra un mensaje de error con un botón de reintentar

### Requirement: Cambiar la actividad de una ruta

El detalle de una sesión guardada SHALL ofrecer «Cambiar actividad» con las cinco
actividades y la actual marcada. Al confirmar, la app SHALL guardar la sesión con la
nueva actividad y SHALL recalcular con ella las estadísticas, el ritmo o la velocidad
media y los puntos válidos. Si la ruta estaba exportada, la app SHALL avisar antes de
confirmar de que pasará a pendiente. Elegir la actividad actual SHALL NOT modificar nada.

#### Scenario: Corregir una actividad

- **WHEN** el usuario cambia una ruta de Correr a Caminar y confirma
- **THEN** el detalle, la tarjeta del historial y el filtro la muestran como Caminar, el
  detalle usa ritmo en min/km y el cambio persiste tras reiniciar la app

#### Scenario: De ritmo a velocidad

- **WHEN** el usuario cambia una ruta de Caminar a Bicicleta
- **THEN** las estadísticas pasan a mostrar velocidad en km/h en lugar de ritmo

#### Scenario: Misma actividad

- **WHEN** el usuario elige la actividad que ya tiene la ruta
- **THEN** no se guarda nada y la ruta no cambia de estado de exportación

#### Scenario: Cancelar

- **WHEN** el usuario cierra el selector o rechaza la confirmación
- **THEN** la ruta conserva su actividad y su estado

#### Scenario: Error al guardar

- **WHEN** no se puede escribir la sesión en el almacenamiento interno
- **THEN** la app informa del error en español y la ruta conserva su actividad anterior

#### Scenario: Con filtro activo

- **WHEN** el filtro está en Correr y el usuario cambia una ruta a Caminar
- **THEN** la ruta deja de aparecer en la lista filtrada y los totales se recalculan

#### Scenario: Sin conexión ni mapa

- **WHEN** no hay conexión o el mapa no carga
- **THEN** el cambio de actividad funciona igualmente

### Requirement: Cálculo de las medias total y en movimiento

La media total SHALL ser la distancia entre el tiempo transcurrido de inicio a fin,
incluidas pausas y paradas. La media en movimiento SHALL ser la distancia entre el tiempo
de los tramos que suman distancia, sin superar el tiempo activo. Ambas SHALL calcularse en
m/s a partir de los datos guardados. Sin tiempo o sin distancia SHALL mostrarse «—».

#### Scenario: Ruta con una parada y una pausa

- **WHEN** una ruta suma 1.200 m en 600 s de movimiento, con 200 s parado grabando y 200 s
  en pausa
- **THEN** la media total es 1,2 m/s y la media en movimiento es 2,0 m/s

#### Scenario: Sin movimiento

- **WHEN** la ruta no acumula distancia o tiene un solo punto
- **THEN** las dos medias muestran «—»

#### Scenario: Ruta guardada antes del cambio

- **WHEN** se lista una sesión antigua
- **THEN** sus medias se calculan de sus puntos sin reescribir el archivo

### Requirement: Miniatura del trazado en el historial

La app SHALL mostrar en la tarjeta de cada sesión del historial una miniatura con el trazado de su ruta —línea normalizada con sus puntos de inicio y fin— dibujada únicamente con los datos locales de la sesión, sin teselas, sin conexión y sin depender del proveedor de mapas elegido. Cuando una sesión no tenga una línea dibujable (menos de dos puntos válidos o rango degenerado), la tarjeta SHALL degradar al icono de actividad en su lugar.

#### Scenario: Ruta con trazado en el historial

- **WHEN** el historial muestra una sesión con varios puntos GPS
- **THEN** su tarjeta incluye la miniatura del trazado con inicio y fin distinguibles, y el resto de datos de la tarjeta permanecen

#### Scenario: Miniatura sin mapas ni conexión

- **WHEN** los mapas están desactivados en Ajustes o el dispositivo no tiene conexión
- **THEN** la miniatura del trazado se sigue mostrando a partir de los datos locales de la sesión

#### Scenario: Sesión sin línea dibujable

- **WHEN** una sesión tiene menos de dos puntos válidos
- **THEN** su tarjeta muestra el icono de la actividad en lugar de la miniatura, sin errores

#### Scenario: Primera ruta desde el estado vacío

- **WHEN** el usuario abre el historial sin ninguna ruta guardada
- **THEN** además del texto de invitación se ofrece una acción que lleva directamente a la sección de grabación
