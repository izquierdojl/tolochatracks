# Spec Delta

## MODIFIED Requirements

### Requirement: Listado del historial

La app SHALL mostrar las sesiones guardadas ordenadas de la más reciente a la más antigua,
con la actividad, la fecha, la distancia y la duración y, en una fila adicional, la media
total y la media en movimiento. Las sesiones marcadas como exportadas SHALL mostrar un
check visible y accesible.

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
- **THEN** la fila muestra «Media total» y «En movimiento» en km/h

#### Scenario: Medias al correr o caminar

- **WHEN** la actividad de la sesión usa ritmo
- **THEN** la fila muestra «Media total» y «En movimiento» en min/km

## ADDED Requirements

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
