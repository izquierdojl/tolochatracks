# Spec Delta

## ADDED Requirements

### Requirement: Actividad inicial según Ajustes

La pantalla de grabar SHALL preseleccionar la actividad por defecto de Ajustes al abrir
la app y al cambiarla en Ajustes con la grabación inactiva. El usuario SHALL poder elegir
otra actividad antes de empezar sin modificar el ajuste. Cambiar el ajuste durante una
grabación SHALL NOT alterar la actividad de la sesión en curso.

#### Scenario: Abrir la app con una actividad por defecto

- **WHEN** el usuario tiene Bicicleta como actividad por defecto y abre la app
- **THEN** la pantalla de grabar muestra Bicicleta seleccionada y la grabación empieza
  con esa actividad

#### Scenario: Elegir otra para una grabación

- **WHEN** el usuario elige Caminar en la pantalla de grabar con Bicicleta por defecto
- **THEN** esa grabación usa Caminar y el ajuste sigue siendo Bicicleta

#### Scenario: Cambiar el ajuste con la grabación inactiva

- **WHEN** el usuario cambia la actividad por defecto en Ajustes sin grabar
- **THEN** la pantalla de grabar muestra la nueva actividad seleccionada

#### Scenario: Cambiar el ajuste grabando

- **WHEN** el usuario cambia la actividad por defecto durante una grabación
- **THEN** la sesión en curso conserva su actividad
