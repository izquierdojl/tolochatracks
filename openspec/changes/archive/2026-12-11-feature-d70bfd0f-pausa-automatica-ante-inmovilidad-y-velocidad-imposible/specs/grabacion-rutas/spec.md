# Spec Delta

## ADDED Requirements

### Requirement: Modo de actuación de la grabación

La grabación SHALL aplicar el modo configurado en Ajustes en el momento de
iniciar (Automático, Avisar o No hacer nada). Cambiar el ajuste durante una
grabación SHALL NOT alterar la sesión en curso.

#### Scenario: Inicio con modo Automático

- **WHEN** el usuario inicia una grabación con el modo Automático configurado
- **THEN** la protección ante inmovilidad y velocidad imposible está activa
  durante toda la sesión

#### Scenario: Cambio de ajuste grabando

- **WHEN** el usuario cambia el modo en Ajustes durante una grabación
- **THEN** la sesión en curso conserva el modo con el que empezó y el cambio
  aplica a la siguiente grabación

#### Scenario: Modo No hacer nada

- **WHEN** el usuario inicia una grabación con el modo No hacer nada
- **THEN** no hay pausa, descarte ni aviso automáticos y la grabación se
  comporta como antes de existir la preferencia

### Requirement: Pausa automática por inmovilidad

En modo Automático, tras un periodo sostenido sin movimiento válido la app
SHALL entrar en pausa automática: el tiempo activo y la distancia se detienen,
la pantalla y la notificación lo indican con el motivo, y la captura continúa
en segundo plano solo para detectar la reanudación.

#### Scenario: Parado en casa tras llegar

- **WHEN** la persona llega a casa y permanece sin movimiento válido un tiempo
  sostenido con la grabación activa
- **THEN** la grabación pasa a pausa automática, el tiempo activo deja de
  avanzar y la pantalla muestra que está en pausa automática sin movimiento

#### Scenario: Parada breve

- **WHEN** la persona se detiene brevemente (por ejemplo en un semáforo) y
  vuelve a moverse antes de completar el periodo sostenido
- **THEN** no hay pausa automática y el tiempo activo sigue contando

#### Scenario: Sin puntos válidos sostenidos

- **WHEN** dejan de llegar puntos válidos de forma sostenida (interior o falta
  de señal) en modo Automático
- **THEN** la grabación entra en pausa automática en vez de seguir contando
  tiempo activo sin señal

### Requirement: Reanudación automática solo con movimiento plausible

La pausa automática SHALL reanudarse sola únicamente ante movimiento plausible
sostenido para la actividad: velocidad sostenida entre el mínimo de
movimiento y la velocidad máxima plausible de la actividad. Al reanudar SHALL
abrirse un segmento nuevo, sin sumar distancia ni trazar el hueco de la pausa.

#### Scenario: Reanudación tras una parada

- **WHEN** tras una pausa automática la persona camina de forma sostenida a
  velocidad plausible, también si avanza despacio pero sostenido (0,8 m/s)
- **THEN** la grabación se reanuda sola en un segmento nuevo y la distancia no
  cruza el hueco de la pausa

#### Scenario: No reanuda con ruido estando parado

- **WHEN** la persona sigue parada y el GPS oscila por ruido
- **THEN** la grabación permanece en pausa automática y el tiempo no avanza

#### Scenario: No reanuda en coche en actividad a pie

- **WHEN** tras la pausa automática aparece una velocidad sostenida superior a
  la máxima plausible de la actividad grabada (por ejemplo, en coche grabando
  Caminar)
- **THEN** la grabación no se reanuda y ese movimiento no se incorpora a la ruta

### Requirement: Descarte de velocidad imposible sostenida

En modo Automático, una velocidad superior a la máxima plausible de la
actividad sostenida durante el periodo definido SHALL descartar el tramo
desde el inicio de la sospecha y mantener la pausa automática. Un pico
aislado SHALL NOT descartar tramos legítimos. Al finalizar en ese estado, la
sesión SHALL guardarse sin el tramo descartado.

#### Scenario: Trayecto en coche olvidado

- **WHEN** grabando Caminar aparece velocidad sostenida de coche durante el
  periodo definido
- **THEN** el tramo en coche no forma parte de la sesión guardada ni del mapa
  ni de la exportación, y la grabación queda en pausa automática

#### Scenario: Pico aislado de GPS

- **WHEN** una sola velocidad imposible aparece y el movimiento vuelve a ser
  plausible sin completarse el periodo sostenido
- **THEN** el tramo legítimo no se descarta

#### Scenario: Velocidad plausible en bicicleta

- **WHEN** grabando Bicicleta la velocidad sostenida es de 50 km/h
- **THEN** no se considera imposible para la actividad y no se descarta por
  esta regla (un coche en bicicleta no es detectable por velocidad)

#### Scenario: Finalizar durante la sospecha

- **WHEN** el usuario finaliza desde la pausa automática provocada por
  velocidad imposible sostenida
- **THEN** la sesión se guarda terminada en el último movimiento plausible y
  sin el tiempo ni la distancia del tramo en coche

### Requirement: Modo Avisar sin intervención

En modo Avisar la app SHALL NOT pausar, descartar ni recortar por inmovilidad
o velocidad imposible; SHALL limitarse a anunciarlo en la notificación
persistente y en la pantalla de grabación, sin alertas sonoras nuevas.

#### Scenario: Aviso estando parado

- **WHEN** en modo Avisar la persona permanece sin movimiento válido un tiempo
  sostenido
- **THEN** la notificación y la pantalla avisan de que sigue grabando sin
  movimiento y el tiempo activo continúa avanzando

#### Scenario: Aviso con velocidad imposible

- **WHEN** en modo Avisar aparece velocidad imposible sostenida para la
  actividad
- **THEN** se muestra el aviso y, al finalizar, no se recorta ningún tramo por
  esta regla

### Requirement: Intervención manual sobre la pausa automática

Desde la pantalla y desde la notificación el usuario SHALL poder reanudar o
finalizar una pausa automática con los mismos controles que la pausa manual.
Reanudar manualmente SHALL inhibir una nueva pausa automática hasta el próximo
movimiento plausible.

#### Scenario: Reanudar a mano estando parado

- **WHEN** el usuario pulsa Reanudar en una pausa automática sin haberse movido
- **THEN** la grabación vuelve a contar tiempo y no se auto-pausa de nuevo
  hasta que haya movimiento plausible y después otra parada sostenida

#### Scenario: Finalizar desde la notificación en pausa automática

- **WHEN** el usuario pulsa Finalizar en la notificación estando en pausa
  automática
- **THEN** la sesión se guarda sin contar el periodo en pausa automática

### Requirement: Estados visibles de la notificación

La notificación persistente SHALL distinguir pausa manual, pausa automática y
aviso sin intervención en su texto, manteniendo siempre las acciones de
pausar/reanudar y finalizar que correspondan al estado.

#### Scenario: Pausa automática visible

- **WHEN** la grabación entra en pausa automática
- **THEN** la notificación indica la pausa automática por inmovilidad o
  velocidad imposible y ofrece Reanudar y Finalizar

#### Scenario: Aviso visible grabando

- **WHEN** en modo Avisar se cumple la condición de inmovilidad sostenida
- **THEN** la notificación sigue mostrando la grabación activa con el aviso y
  las acciones Pausar y Finalizar
