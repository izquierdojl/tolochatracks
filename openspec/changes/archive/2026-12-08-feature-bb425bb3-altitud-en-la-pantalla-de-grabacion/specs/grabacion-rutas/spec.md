# Spec Delta

## ADDED Requirements

### Requirement: Altitud actual en vivo

Durante la grabación, la pantalla SHALL mostrar con la etiqueta «Altitud» la altitud del
último punto registrado, en metros sin decimales y para cualquier actividad. Antes del
primer punto SHALL usar la de la última posición recibida. Si esa posición no tiene
medida de altitud, SHALL mostrar «—» en lugar de 0 m.

#### Scenario: Grabando con altitud

- **WHEN** el último punto registrado está a 452,6 m
- **THEN** la pantalla muestra «453 m» con la etiqueta «Altitud»

#### Scenario: GPS sin altitud

- **WHEN** las posiciones llegan sin medida de altitud
- **THEN** la pantalla muestra «—», los puntos se guardan sin altitud y la grabación sigue

#### Scenario: En pausa o sin señal

- **WHEN** la grabación está en pausa o dejan de llegar posiciones
- **THEN** se mantiene la última altitud conocida

#### Scenario: Sin conexión ni mapa

- **WHEN** no hay conexión o el mapa no carga
- **THEN** la altitud se muestra igualmente
