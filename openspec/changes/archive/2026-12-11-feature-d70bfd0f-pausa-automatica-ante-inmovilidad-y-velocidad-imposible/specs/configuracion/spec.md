# Spec Delta

## ADDED Requirements

### Requirement: Preferencia de modo de actuación

La app SHALL recordar entre arranques el modo de actuación ante inmovilidad o
velocidad imposible (Automático, Avisar o No hacer nada). Sin elección previa
o con un valor guardado no admitido, SHALL asumir Automático sin romper el
arranque.

#### Scenario: Cambiar el modo de grabación

- **WHEN** el usuario elige Avisar en Ajustes
- **THEN** la siguiente grabación solo avisa ante inmovilidad o velocidad
  imposible y la elección se conserva al reiniciar

#### Scenario: Valor de modo inválido

- **WHEN** el valor guardado del modo de actuación no corresponde a un modo
  admitido
- **THEN** la app asume el modo Automático, sin romper el arranque

### Requirement: Sección Grabación en Ajustes

Ajustes SHALL permitir elegir el modo de actuación con una explicación en
español de cada opción: Automático pausa y reanuda solo, Avisar solo muestra
un aviso en la notificación sin pausar ni recortar, No hacer nada mantiene el
comportamiento clásico, y en Bicicleta y Otras no se puede distinguir un coche
por velocidad.

#### Scenario: Elegir el modo de actuación

- **WHEN** el usuario abre la sección Grabación en Ajustes
- **THEN** aparecen las opciones Automático, Avisar y No hacer nada con la
  explicación de cada modo y de la limitación en Bicicleta y Otras

#### Scenario: Modo por defecto

- **WHEN** el usuario abre la sección Grabación sin haber elegido nada
- **THEN** aparece seleccionado Automático
