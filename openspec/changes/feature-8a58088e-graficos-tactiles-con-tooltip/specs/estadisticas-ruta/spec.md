# Spec Delta

## ADDED Requirements

### Requirement: Lectura táctil de los gráficos

La app SHALL permitir leer el valor de un punto de los gráficos de la ruta arrastrando el dedo sobre ellos, mostrando un tooltip con el valor formateado en español y su unidad según la métrica y el eje elegidos. La selección de métrica y de eje X SHALL poder hacerse con controles siempre visibles, sin abrir desplegables. Las reglas actuales de ejes (la distancia siempre frente al tiempo; «Por minuto» sin eje X) SHALL mantenerse.

#### Scenario: Leer un valor de velocidad

- **WHEN** el usuario arrastra sobre la gráfica de velocidad por distancia
- **THEN** se muestra el valor de velocidad en km/h con formato español en el punto más cercano al dedo

#### Scenario: Cambiar de métrica con las opciones visibles

- **WHEN** el usuario abre los gráficos del detalle
- **THEN** Distancia, Velocidad, Altitud y Por minuto son seleccionables directamente sin abrir ningún menú desplegable

#### Scenario: Eje X no aplicable

- **WHEN** la métrica elegida es Distancia o Por minuto
- **THEN** no se ofrece selector de eje X y la gráfica se dibuja frente al tiempo, con la ayuda existente para Distancia

#### Scenario: Sin datos en la lectura táctil

- **WHEN** una métrica no tiene datos suficientes (p. ej. altitud en una ruta sin altitud)
- **THEN** se muestra el estado vacío habitual en lugar de la gráfica y no hay tooltip que leer
