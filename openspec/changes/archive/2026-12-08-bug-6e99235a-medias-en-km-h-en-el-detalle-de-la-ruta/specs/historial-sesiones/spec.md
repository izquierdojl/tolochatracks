# Spec Delta

## MODIFIED Requirements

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
