# Spec Delta

## ADDED Requirements

### Requirement: Cambiar la actividad de una ruta

El detalle de una sesión guardada SHALL ofrecer «Cambiar actividad» con las cinco
actividades y la actual marcada. Al confirmar, la app SHALL guardar la sesión con la
nueva actividad y SHALL recalcular con ella las estadísticas, el ritmo o la velocidad
media y los puntos válidos. Si la ruta estaba exportada, la app SHALL avisar antes de
confirmar de que pasará a pendiente. Elegir la actividad actual SHALL NOT modificar nada.

#### Scenario: Corregir una actividad

- **WHEN** el usuario cambia una ruta de Correr a Caminar y confirma
- **THEN** el detalle, la tarjeta del historial y el filtro la muestran como Caminar, con
  ritmo en min/km, y el cambio persiste tras reiniciar la app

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
