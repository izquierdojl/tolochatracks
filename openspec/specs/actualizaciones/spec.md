# actualizaciones Specification

## Purpose

Permite saber desde la propia app si existe una versión más nueva de TolochaTracks en
GitHub Releases, avisar de ello sin interrumpir el uso y descargar e instalar la
actualización desde la app, sin abrir el navegador y sin backend propio.

## Requirements

### Requirement: Comprobación automática al abrir la app

La app SHALL, al arrancar en frío y solo si la preferencia de comprobación automática
está activada, consultar como mucho una vez al día cuál es la última release publicada
en GitHub. Si la consulta falla o no hay red, la app SHALL continuar en silencio y sin
cambios visibles.

#### Scenario: Arranque con versión nueva disponible

- **WHEN** la app arranca en frío, ha pasado al menos un día desde la última
  comprobación automática y la última release es mayor que la instalada
- **THEN** la app deja disponible el aviso de la nueva versión para mostrarlo según la
  regla del banner

#### Scenario: Segunda apertura en el mismo día

- **WHEN** la app arranca en frío el mismo día en que ya se hizo una comprobación
  automática
- **THEN** no se hace ninguna petición nueva a GitHub

#### Scenario: Sin conexión al abrir

- **WHEN** la app arranca sin red y vence el plazo de la comprobación automática
- **THEN** la app arranca con normalidad, sin avisos de error, y lo intentará en un
  arranque posterior

#### Scenario: Comprobación automática desactivada

- **WHEN** el usuario ha desactivado la comprobación automática en Ajustes
- **THEN** ningún arranque hace peticiones a GitHub por este motivo

### Requirement: Comprobación manual desde Acerca de

Acerca de SHALL ofrecer un botón «Comprobar ahora» que consulta la última release en
demanda, independientemente de la preferencia automática y del límite diario, y SHALL
mostrar el resultado: la nueva versión disponible, «Ya estás en la última versión» o un
aviso de falta de conexión. Mientras comprueba, el botón SHALL mostrar estado de carga.

#### Scenario: Comprobación manual con actualización disponible

- **WHEN** el usuario pulsa «Comprobar ahora» y la última release es mayor que la
  instalada
- **THEN** se muestra la versión disponible con su tamaño de descarga

#### Scenario: Comprobación manual estando al día

- **WHEN** el usuario pulsa «Comprobar ahora» y la versión instalada es igual o mayor
  que la última release
- **THEN** se muestra «Ya estás en la última versión» sin ofrecer descarga alguna

#### Scenario: Comprobación manual sin conexión

- **WHEN** el usuario pulsa «Comprobar ahora» sin red o la petición falla
- **THEN** se muestra un aviso de falta de conexión y el botón vuelve a estar disponible

### Requirement: Comparación de versiones

La app SHALL ofrecer una actualización solo cuando la versión de la última release sea
estrictamente mayor que la instalada, comparando la tripleta mayor.menor.parche e
ignorando el número de build local. Una respuesta mal formada de GitHub SHALL ignorarse
sin romper la app. Solo cuentan las releases estables publicadas (no pre-releases ni
borradores).

#### Scenario: Release mayor que la instalada

- **WHEN** la última release es `v0.11.0` y la instalada es `0.10.1`
- **THEN** la app trata la release como actualización disponible

#### Scenario: Misma versión con distinto build

- **WHEN** la última release es `v0.10.1` y la instalada es `0.10.1+21`
- **THEN** la app no ofrece actualización

#### Scenario: Release menor que la instalada

- **WHEN** la última release es menor que la versión instalada
- **THEN** la app no ofrece actualización ni sugiere instalar una versión anterior

#### Scenario: Respuesta mal formada

- **WHEN** la respuesta de GitHub no contiene una etiqueta de versión válida o no trae
  el APK esperado
- **THEN** la app ignora el resultado, sin banner ni error visible en la comprobación
  automática, y el historial y la grabación siguen funcionando

### Requirement: Aviso no intrusivo y descarte por versión

Con una actualización disponible, la app SHALL mostrar un aviso no bloqueante en la
pantalla principal con la versión disponible y el tamaño de descarga, y las acciones
«Actualizar», «Ahora no» y «No avisar de esta versión». «Ahora no» SHALL ocultar el
aviso en la sesión actual; «No avisar de esta versión» SHALL suprimir el aviso para esa
versión aunque siga siendo la última publicada.

#### Scenario: Aviso mostrado tras comprobar

- **WHEN** una comprobación detecta una versión mayor no descartada y la app está en
  la pantalla principal sin grabación activa
- **THEN** el aviso se muestra sin bloquear el uso de la app

#### Scenario: «Ahora no»

- **WHEN** el usuario pulsa «Ahora no» en el aviso
- **THEN** el aviso desaparece en esa sesión y podrá volver a aparecer en una
  comprobación posterior

#### Scenario: «No avisar de esta versión»

- **WHEN** el usuario pulsa «No avisar de esta versión» para `v0.11.0`
- **THEN** esa versión no vuelve a anunciarse, pero una posterior (`v0.12.0`) sí podrá
  anunciarse

### Requirement: El aviso nunca interrumpe una grabación

El aviso de actualización SHALL NOT aparecer mientras haya una sesión activa grabando o
pausada, ni abrir diálogos encima de la pantalla de grabación. Si se detecta una
actualización durante la grabación, el aviso SHALL mostrarse cuando la sesión finalice
o se descarte, y SHALL seguir disponible en Acerca de.

#### Scenario: Nueva versión detectada grabando

- **WHEN** la app detecta la nueva versión mientras una ruta se está grabando o está
  pausada
- **THEN** no aparece ningún aviso ni diálogo hasta que la sesión termina, momento en
  el que el aviso puede mostrarse

#### Scenario: Comprobación manual durante la grabación

- **WHEN** el usuario abre Acerca de durante una grabación (si la navegación lo permite)
  y pulsa «Comprobar ahora»
- **THEN** el resultado se muestra en Acerca de sin alterar la grabación en curso

### Requirement: Descarga desde la app al pulsar «Actualizar»

Al pulsar «Actualizar», la app SHALL descargar el APK de la release dentro de la propia
app, sin abrir el navegador, mostrando el progreso y el tamaño total (~53 MB, avisado
antes de empezar) y permitiendo cancelar. La descarga SHALL NOT empezar por iniciativa
propia: solo arranca con esa acción explícita. Cancelar SHALL borrar el archivo parcial.

#### Scenario: Descarga en curso cancelada

- **WHEN** el usuario cancela la descarga a mitad
- **THEN** esta se detiene, el parcial se borra y la app instalada sigue siendo la
  versión anterior, sin error

#### Scenario: Descarga interrumpida por falta de red

- **WHEN** la red cae durante la descarga
- **THEN** la descarga se detiene con un aviso comprensible en español, el parcial se
  borra y el usuario puede reintentarlo

### Requirement: Verificación de integridad antes de instalar

Antes de ofrecer el instalador, la app SHALL verificar que el sha256 del APK descargado
coincide con el digest publicado para ese asset en la respuesta de la release. Si no
coincide, la app SHALL borrar el archivo, SHALL NOT abrir el instalador y SHALL avisar
del fallo.

#### Scenario: Huella no coincidente

- **WHEN** el sha256 del archivo descargado difiere del digest de la release
- **THEN** el archivo se borra, no se abre el instalador del sistema y se muestra un
  aviso de descarga no válida reintentable

#### Scenario: Huella coincidente

- **WHEN** el sha256 coincide con el digest publicado
- **THEN** la app ofrece el instalador del sistema sobre el archivo verificado

### Requirement: Instalación con el instalador del sistema

Con el APK verificado, la app SHALL abrir el instalador del sistema Android. Si la app
aún no tiene permitido instalar paquetes, SHALL explicar que Android exige ese permiso
una sola vez y SHALL llevar al usuario a los ajustes de Android para concederlo; al
volver podrá reintentar la instalación. La confirmación final de instalar SHALL ser
siempre del sistema, nunca de la app.

#### Scenario: Permiso de instalación ya concedido

- **WHEN** la app puede instalar paquetes y el usuario acepta actualizar
- **THEN** se abre el instalador del sistema con el APK verificado y Android pide la
  confirmación habitual

#### Scenario: Permiso de instalación no concedido

- **WHEN** la app no puede instalar paquetes todavía
- **THEN** se explica el motivo en español y se abre la pantalla de ajustes de Android
  para conceder «Permitir instalar»; al volver, el usuario puede reintentar y esta vez
  se abre el instalador

#### Scenario: Instalación rechazada en el sistema

- **WHEN** el usuario cancela en el instalador de Android
- **THEN** la app sigue en la versión anterior y el aviso puede volver a mostrarse en
  una próxima comprobación

### Requirement: Privacidad de la comprobación

La comprobación SHALL limitarse a pedir la información pública de la última release
(versión y asset APK). La app SHALL NOT enviar rutas, identificadores del dispositivo
ni ningún dato personal en estas peticiones, y SHALL NOT hacerlas en segundo plano con
la app cerrada. El texto de Privacidad de Acerca de SHALL describir esta consulta.

#### Scenario: Consulta sin datos personales

- **WHEN** la app comprueba si hay una versión nueva
- **THEN** la petición solo identifica la versión buscada, sin rutas ni identificadores
  del usuario o del dispositivo
