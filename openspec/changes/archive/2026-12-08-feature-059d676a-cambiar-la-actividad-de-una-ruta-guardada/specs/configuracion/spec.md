# Spec Delta

## ADDED Requirements

### Requirement: Actividad por defecto

Ajustes SHALL permitir elegir la actividad por defecto entre Correr, Caminar,
Senderismo, Bicicleta y Otras, con Correr seleccionada si no hay elección. La app SHALL
recordarla entre arranques y SHALL usar Correr si el valor guardado no es una actividad
admitida.

#### Scenario: Elegir la actividad por defecto

- **WHEN** el usuario abre la sección Actividad de Ajustes y elige Bicicleta
- **THEN** Bicicleta queda seleccionada y se conserva al reiniciar la app

#### Scenario: Primera apertura

- **WHEN** no hay preferencias guardadas
- **THEN** Ajustes muestra Correr como actividad por defecto

#### Scenario: Valor guardado inválido

- **WHEN** la preferencia guardada no corresponde a una actividad admitida
- **THEN** la app usa Correr sin romper el arranque
