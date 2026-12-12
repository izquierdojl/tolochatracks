# Spec Delta

## ADDED Requirements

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
