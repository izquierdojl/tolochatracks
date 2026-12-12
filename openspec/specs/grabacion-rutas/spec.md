# grabacion-rutas Specification

## Purpose
Permite capturar una ruta GPS con la mínima interacción posible, guardarla en el
dispositivo y no perderla si la app se interrumpe. Es la base del historial y de las
estadísticas.

## Requirements

### Requirement: Inicio rápido de una grabación

La app SHALL permitir iniciar una grabación en un solo paso desde la pantalla principal,
con una actividad seleccionada (correr, caminar, senderismo, bicicleta u otras) y sin
pedir datos adicionales.

#### Scenario: Inicio con actividad por defecto

- **WHEN** el usuario abre la app y pulsa el botón de grabar
- **THEN** la grabación comienza con la actividad seleccionada (Correr por defecto) y el
  tiempo empieza a contar

#### Scenario: Cambio de actividad antes de empezar

- **WHEN** el usuario elige otra actividad con la grabación inactiva
- **THEN** la siguiente grabación usa esa actividad y el cambio se refleja en la pantalla

### Requirement: Permiso de ubicación bajo demanda

La app SHALL solicitar el permiso de ubicación solo al iniciar la primera grabación y
SHALL explicar en español el motivo. Si el permiso se deniega o el servicio de ubicación
está desactivado, SHALL mostrar un mensaje accionable y no iniciar la grabación.

#### Scenario: Permiso concedido

- **WHEN** el usuario concede el permiso de ubicación al pulsar grabar
- **THEN** la app empieza a recibir posiciones y muestra el estado «Buscando señal GPS»
  hasta la primera posición válida

#### Scenario: Permiso denegado

- **WHEN** el usuario deniega el permiso de ubicación
- **THEN** la app permanece inactiva, muestra un aviso en español y ofrece abrir los
  ajustes del sistema cuando la denegación es permanente

#### Scenario: GPS desactivado

- **WHEN** la ubicación del dispositivo está desactivada
- **THEN** la app no inicia la grabación y ofrece abrir los ajustes de ubicación

### Requirement: Grabación con pantalla apagada

Mientras hay una grabación activa, la app SHALL usar un servicio en primer plano con una
notificación persistente que indique que la ubicación se está usando, para seguir
capturando puntos con la pantalla apagada o la app en segundo plano. En Android 13 o
superior SHALL solicitar el permiso de notificaciones al iniciar la primera grabación; si
se deniega, la grabación SHALL continuar sin bloquearse y se informará de que la
notificación puede no ser visible.

#### Scenario: App en segundo plano

- **WHEN** el usuario cambia de app o apaga la pantalla durante una grabación
- **THEN** la notificación de grabación sigue visible y la captura de posiciones continúa

#### Scenario: Permiso de notificaciones denegado

- **WHEN** el usuario deniega el permiso de notificaciones
- **THEN** la grabación continúa y la app explica que la notificación del servicio puede
  no mostrarse

### Requirement: Calidad de los puntos y distancia

La app SHALL descartar las posiciones cuya precisión supere el umbral del perfil GPS
seleccionado (40, 30 o 20 m), ignorar los saltos incompatibles con la velocidad máxima
plausible de la actividad y calcular la distancia con Haversine. La distancia SHALL
contar el movimiento sostenido aunque cada muestra avance menos de 1,5 m y SHALL NOT
sumar el ruido de una persona parada; para ello SHALL evaluar una ventana temporal y la
velocidad reportada cuando exista, no un umbral fijo por muestra. El desnivel SHALL
acumularse en el SI. Los puntos descartados SHALL NOT formar parte de la ruta, el mapa ni
la exportación.

#### Scenario: Punto con mala precisión

- **WHEN** llega una posición con precisión superior al umbral del perfil
- **THEN** no se añade a la ruta ni suma distancia y no aparece en el mapa ni en el GPX

#### Scenario: Salto imposible de GPS

- **WHEN** dos posiciones consecutivas implican una velocidad superior a la máxima
  plausible de la actividad (30 km/h al correr, 12 al caminar, 80 en bicicleta)
- **THEN** ese segmento no suma distancia

#### Scenario: Precisión aceptable

- **WHEN** el perfil es Equilibrada y llega una posición de 25 m de precisión
- **THEN** se acepta y suma distancia

#### Scenario: Perfil de ahorro

- **WHEN** el perfil es Ahorro y llega una posición de 35 m de precisión
- **THEN** se acepta, porque su umbral es 40 m

#### Scenario: Muestreo denso a ritmo de caminata

- **WHEN** el perfil es Máxima y una persona camina a 1,4 m/s con una posición por segundo
- **THEN** la distancia suma el movimiento sostenido y no lo confunde con ruido, aunque
  cada segmento mida 1,4 m

#### Scenario: Velocidad reportada en muestreo denso

- **WHEN** el GPS reporta 1,4 m/s en cada posición de una caminata con una posición por
  segundo
- **THEN** la distancia suma todos los segmentos, incluido el primero de cada tramo

#### Scenario: Parado con ruido GPS

- **WHEN** la persona está parada y las posiciones oscilan varios metros por el ruido
- **THEN** la distancia no aumenta por esas oscilaciones

#### Scenario: Movimiento lento

- **WHEN** la persona avanza a 0,8 m/s con una posición por segundo
- **THEN** la distancia suma el movimiento sostenido y no lo confunde con ruido

#### Scenario: Cambio de segmento

- **WHEN** una pausa abre un segmento nuevo
- **THEN** la ventana de movimiento se reinicia y la distancia no cruza el hueco

### Requirement: Estadísticas en vivo

Durante la grabación, la pantalla SHALL mostrar tiempo activo, distancia, ritmo medio
(min/km) o velocidad media (km/h) según la actividad, velocidad instantánea y desnivel
positivo, actualizados al menos una vez por segundo. La velocidad instantánea SHALL usar
la velocidad reportada por el GPS cuando exista y la derivada como respaldo. Cuando
exista al menos una posición, SHALL mostrar también el mapa de la traza sin que impida
pausar o finalizar.

#### Scenario: Grabación de carrera

- **WHEN** hay una grabación de «Correr» en curso
- **THEN** la pantalla muestra el ritmo en min/km y la distancia en kilómetros

#### Scenario: Grabación de bicicleta

- **WHEN** hay una grabación de «Bicicleta» en curso
- **THEN** la pantalla muestra la velocidad en km/h

#### Scenario: Grabación con mapa

- **WHEN** hay una grabación con posiciones
- **THEN** se ven el mapa y las estadísticas en vivo, y los controles siguen disponibles

#### Scenario: Velocidad reportada

- **WHEN** el GPS reporta 3,8 km/h y la distancia entre dos posiciones implicaría 52,5
  km/h
- **THEN** la velocidad instantánea usa el valor reportado y no el salto de posición

#### Scenario: Sin velocidad reportada

- **WHEN** el GPS no entrega velocidad
- **THEN** la velocidad instantánea usa la velocidad derivada de las posiciones

### Requirement: Pausa y reanudación

La app SHALL permitir pausar y reanudar una grabación sin perder los puntos ni la
distancia acumulada. El tiempo activo SHALL excluir los periodos en pausa. Al reanudar
SHALL comenzar un segmento nuevo: la distancia, la velocidad y la traza SHALL NO cruzar
el hueco de la pausa.

#### Scenario: Pausa

- **WHEN** el usuario pausa la grabación
- **THEN** dejan de capturarse posiciones, el tiempo activo se detiene y la distancia no
  cambia

#### Scenario: Reanudación

- **WHEN** el usuario reanuda la grabación
- **THEN** la captura continúa en un segmento nuevo, el tiempo activo vuelve a contar y no
  se suma la distancia recorrida durante la pausa

#### Scenario: Movimiento durante la pausa

- **WHEN** el usuario se desplaza mientras la grabación está en pausa y después reanuda
- **THEN** ese desplazamiento no se suma a la distancia activa, no genera velocidad y no
  aparece como una línea recta entre los extremos de la pausa

### Requirement: Finalización y guardado local

Al finalizar, la app SHALL guardar la sesión de forma atómica en el registro interno
(documentos de la app, una sesión por archivo JSON versionado) antes de confirmar el
resultado. Una sesión sin posiciones SHALL descartarse con un aviso, sin crear archivos
vacíos.

#### Scenario: Finalización correcta

- **WHEN** el usuario finaliza una grabación con al menos una posición válida
- **THEN** se escribe el archivo JSON de la sesión y se muestra un resumen con distancia,
  tiempo y actividad

#### Scenario: Grabación sin señal

- **WHEN** el usuario finaliza sin ninguna posición válida
- **THEN** la app avisa de que no hay ruta que guardar y no crea una sesión

#### Scenario: Fallo al guardar

- **WHEN** el guardado local falla
- **THEN** la app muestra un error, conserva el borrador y permite reintentar

### Requirement: Borrador recuperable

Mientras hay una grabación activa, la app SHALL autoguardar un borrador periódicamente.
Al abrir la app, si existe un borrador, SHALL ofrecer recuperar la sesión o descartarla.

#### Scenario: Cierre inesperado

- **WHEN** la app se cierra durante una grabación y se vuelve a abrir
- **THEN** se muestra un aviso con la fecha y la actividad del borrador y las opciones
  Recuperar y Descartar

#### Scenario: Recuperar

- **WHEN** el usuario pulsa Recuperar
- **THEN** la sesión vuelve en estado pausado, con sus puntos, distancia y tiempo activo,
  y puede reanudarse o finalizarse

### Requirement: Estados de señal y errores

La pantalla SHALL indicar «Buscando señal GPS» cuando no hay posiciones recientes
(>15 segundos) y SHALL permitir finalizar o pausar sin bloquearse. Los errores del
servicio de ubicación SHALL mostrarse en español con acción de reintento o ajustes.

#### Scenario: Pérdida de señal

- **WHEN** pasan más de 15 segundos sin una posición válida durante la grabación
- **THEN** se muestra el aviso de búsqueda de señal y la grabación sigue activa

#### Scenario: Error del servicio

- **WHEN** el flujo de posiciones emite un error
- **THEN** la app muestra un mensaje en español y permite reintentar sin perder los puntos

### Requirement: Controles desde la notificación

La notificación del servicio en primer plano SHALL mostrar acciones para pausar o
reanudar la grabación y para finalizarla. Las acciones SHALL afectar al mismo estado que
los botones de la app y, al finalizar, SHALL guardar la sesión antes de retirar la
notificación. Tocar la notificación SHALL abrir la app.

#### Scenario: Pausar desde la notificación

- **WHEN** la grabación está activa y el usuario pulsa Pausar en la notificación
- **THEN** la captura se pausa, el tiempo activo se detiene y la notificación cambia a
  Reanudar

#### Scenario: Reanudar desde la notificación

- **WHEN** la grabación está en pausa y el usuario pulsa Reanudar
- **THEN** la captura continúa y la notificación vuelve a mostrar Pausar

#### Scenario: Finalizar desde la notificación

- **WHEN** el usuario pulsa Finalizar en la notificación
- **THEN** la sesión se guarda en el registro interno y la notificación se retira

#### Scenario: Abrir la app desde la notificación

- **WHEN** el usuario toca el cuerpo de la notificación
- **THEN** se abre TolochaTracks en la pantalla de grabación

### Requirement: Segmentos de la ruta

La sesión SHALL guardar los cortes entre segmentos de grabación. El primer punto de un
segmento SHALL marcar su inicio sin sumar distancia ni velocidad desde el segmento
anterior. Las sesiones antiguas sin cortes guardados SHALL interpretarse con un corte en
cada hueco superior a 60 segundos, sin modificar el archivo original.

#### Scenario: Sesión con dos pausas

- **WHEN** una sesión se guarda después de dos pausas
- **THEN** conserva tres segmentos y la distancia de cada segmento empieza en cero
  respecto al anterior

#### Scenario: Sesión antigua con un hueco

- **WHEN** se abre una sesión guardada antes de existir los segmentos y tiene un hueco de
  más de 60 segundos
- **THEN** la app la muestra y la exporta con un corte en ese hueco, sin reescribir el
  archivo interno

#### Scenario: Borrador con segmentos

- **WHEN** la app recupera un borrador que tenía pausas
- **THEN** conserva los segmentos y no une los extremos de la pausa

### Requirement: Calentamiento de la señal

Al iniciar una grabación y al reanudar tras una pausa, la app SHALL descartar para
distancia y velocidad las posiciones de los primeros 5 segundos o hasta disponer de dos
posiciones consecutivas con precisión aceptable, lo que ocurra antes. El primer punto
aceptado SHALL marcar el inicio del segmento; el tiempo activo SHALL seguir contando.

#### Scenario: Arranque con posiciones imprecisas

- **WHEN** las primeras posiciones tienen 25 m de precisión con el perfil Equilibrada
- **THEN** se descartan, la distancia sigue en cero y la ruta empieza en la primera
  posición aceptada

#### Scenario: Reanudación tras pausa

- **WHEN** la primera posición tras una pausa reporta 33,9 km/h y la siguiente 21,4 km/h
- **THEN** no se usan para la velocidad y el segmento empieza en la primera posición
  aceptada después del calentamiento

#### Scenario: Señal buena desde el principio

- **WHEN** las dos primeras posiciones tienen precisión aceptable
- **THEN** el calentamiento termina en la segunda y la ruta empieza sin esperar los 5 s

### Requirement: Indicador de precisión

La pantalla de grabación SHALL mostrar la precisión del último punto válido en metros y
SHALL avisar de señal débil cuando esa precisión supere el umbral del perfil o pasen más
de 5 segundos sin un punto válido. El aviso SHALL desaparecer en cuanto llegue un punto
válido.

#### Scenario: Precisión buena

- **WHEN** el último punto válido tiene 8 m de precisión
- **THEN** la pantalla muestra «±8 m» sin el aviso de señal débil

#### Scenario: Precisión débil

- **WHEN** el último punto válido tiene 35 m de precisión con el perfil Equilibrada
- **THEN** la pantalla muestra el aviso de señal débil

#### Scenario: Sin puntos recientes

- **WHEN** pasan más de 5 segundos sin un punto válido
- **THEN** la pantalla muestra el aviso de señal débil y lo retira al llegar el siguiente
  punto válido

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

### Requirement: Controles de grabación siempre visibles

Durante una grabación en curso, la app SHALL mantener visibles sin necesidad de desplazamiento las acciones principales sobre la grabación (Pausar/Reanudar y Finalizar, o sus variantes cuando hay un error), tanto en pantalla completa como con avisos de estado visibles. Las acciones destructivas secundarias (descartar) SHALL NOT ocupar la barra principal de acciones.

#### Scenario: Controles visibles al grabar

- **WHEN** la grabación está en curso en una pantalla de altura reducida y hay avisos de estado visibles
- **THEN** Pausar y Finalizar se muestran en pantalla sin desplazar el contenido

#### Scenario: Controles en pausa y en error

- **WHEN** la grabación está en pausa, hay pausa automática o se ha producido un error de guardado
- **THEN** la barra de acciones muestra la acción correspondiente a ese estado (Reanudar, Guardar de nuevo/Reintentar) junto a Finalizar o Descartar según el caso

#### Scenario: Precisión junto a la altitud en vivo

- **WHEN** el controlador dispone de precisión GPS actual durante la grabación
- **THEN** la tarjeta de estadísticas la muestra emparejada con la altitud; si aún no hay precisión, muestra «—»
