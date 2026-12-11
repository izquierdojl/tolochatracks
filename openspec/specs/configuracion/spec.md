# configuracion Specification

## Purpose
Preferencias persistentes de la app y pantalla de ajustes.

## Requirements

### Requirement: Preferencias persistentes

La app SHALL recordar el tema (sistema, claro u oscuro), el proveedor de mapas
(OpenStreetMap, OpenTopoMap, CyclOSM o sin mapas), la carpeta de exportación, el perfil
de calidad GPS (Ahorro, Equilibrada o Máxima), los parciales (por distancia o por tiempo
y su paso) y si la comprobación automática de actualizaciones está activada entre
arranques; los valores por defecto SHALL ser tema del sistema, OpenStreetMap, sin
carpeta, Equilibrada, parciales cada 1 km y comprobación automática activada.

#### Scenario: Cambiar el tema

- **WHEN** el usuario elige Oscuro en Ajustes
- **THEN** la app cambia inmediatamente y conserva la elección al reiniciar

#### Scenario: Cambiar el proveedor de mapas

- **WHEN** el usuario elige OpenTopoMap en Ajustes
- **THEN** el mapa usa OpenTopoMap y la elección se conserva al reiniciar

#### Scenario: Cambiar el perfil GPS

- **WHEN** el usuario elige Máxima en Ajustes
- **THEN** la siguiente grabación usa el perfil Máxima y la elección se conserva al
  reiniciar

#### Scenario: Cambiar los parciales

- **WHEN** el usuario elige parciales cada 5 minutos
- **THEN** el detalle usa ese paso y la elección se conserva al reiniciar

#### Scenario: Primera apertura

- **WHEN** no hay preferencias guardadas
- **THEN** la app usa el tema del sistema, OpenStreetMap, sin carpeta, el perfil
  Equilibrada, parciales cada 1 km y la comprobación automática de actualizaciones
  activada

#### Scenario: Valor guardado inválido

- **WHEN** la preferencia guardada no es un modo o un paso admitido
- **THEN** la app usa parciales cada 1 km sin romper el arranque

#### Scenario: Desactivar la comprobación automática

- **WHEN** el usuario desactiva la comprobación automática de actualizaciones en Ajustes
- **THEN** la elección se conserva al reiniciar y ningún arranque comprueba versiones
  por iniciativa propia

#### Scenario: Valor de actualización inválido

- **WHEN** el valor guardado de la comprobación automática no es válido
- **THEN** la app asume que está activada, sin romper el arranque
### Requirement: Pantalla de Ajustes

Ajustes SHALL permitir cambiar el tema, elegir el proveedor de mapas o desactivarlos,
elegir o quitar la carpeta de exportación, elegir el perfil de calidad GPS (Ahorro,
Equilibrada o Máxima) con una explicación del intercambio entre precisión y batería,
elegir los parciales (por distancia o por tiempo y su paso), activar o desactivar la
comprobación automática de actualizaciones al abrir la app con una explicación de qué
consulta se hace y abrir la pantalla Acerca de, con textos en español y sin opciones
que no funcionen.

#### Scenario: Quitar la carpeta

- **WHEN** el usuario pulsa quitar la carpeta
- **THEN** la app olvida la URI y las siguientes exportaciones piden elegir una de nuevo

#### Scenario: Acerca de

- **WHEN** el usuario pulsa «Acerca de…»
- **THEN** se abre la pantalla informativa

#### Scenario: Elegir perfil GPS

- **WHEN** el usuario abre la sección GPS y elige Máxima
- **THEN** el perfil queda seleccionado y el texto explica que registra más puntos y
  puede consumir más batería

#### Scenario: Perfil por defecto

- **WHEN** el usuario abre Ajustes sin haber elegido perfil
- **THEN** aparece seleccionado Equilibrada

#### Scenario: Elegir parciales

- **WHEN** el usuario abre la sección Parciales, elige Por tiempo y 5 minutos
- **THEN** la preferencia queda guardada y el siguiente detalle usa tramos de 5 min

#### Scenario: Parciales por defecto

- **WHEN** el usuario abre Ajustes sin haber elegido parciales
- **THEN** aparece «Cada 1 km» y el detalle usa parciales por kilómetro

#### Scenario: Interruptor de actualización

- **WHEN** el usuario abre la sección Actualizaciones en Ajustes sin haber elegido nada
- **THEN** el interruptor «Comprobar actualizaciones al abrir la app» aparece activado y
  el texto explica que la app consulta a GitHub la última versión al abrirse, como
  mucho una vez al día, sin enviar datos personales
### Requirement: Exención de optimización de batería

Ajustes SHALL mostrar si la app está exenta de la optimización de batería del sistema y
SHALL permitir solicitar la exención. El estado SHALL actualizarse al volver a la app y
SHALL explicar que mejora la grabación con la pantalla apagada a cambio de más consumo.

#### Scenario: Sistema optimiza la app

- **WHEN** el usuario abre Ajustes y Android no tiene la app exenta
- **THEN** se muestra «Optimizado por el sistema» y un botón para permitir sin
  restricciones

#### Scenario: Exención concedida

- **WHEN** el usuario concede la exención y vuelve a la app
- **THEN** Ajustes muestra que la grabación no será limitada

#### Scenario: Plataforma sin el canal

- **WHEN** el estado de batería no está disponible
- **THEN** Ajustes lo indica sin romper la pantalla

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
