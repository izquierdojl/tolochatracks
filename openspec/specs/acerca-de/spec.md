# acerca-de Specification

## Purpose
Información transparente sobre la app, su versión, privacidad y las licencias de los
datos y mapas que utiliza.

## Requirements

### Requirement: Pantalla Acerca de

La app SHALL mostrar una pantalla «Acerca de» accesible desde Ajustes con el nombre y la
versión de la app, un resumen de privacidad, un botón para comprobar manualmente si hay
una actualización disponible, las atribuciones de los proveedores de mapas y un enlace
al repositorio público. El resumen de privacidad SHALL mencionar las teselas del mapa, la
consulta de versión en GitHub, sin datos personales, y el envío de rutas solo al servidor
que configure el usuario.

#### Scenario: Abrir Acerca de

- **WHEN** el usuario pulsa «Acerca de» en Ajustes
- **THEN** se muestra la versión instalada, la política de privacidad y las atribuciones

#### Scenario: Atribución de mapas ampliada

- **WHEN** el usuario consulta las atribuciones
- **THEN** se listan OpenStreetMap (ODbL), OpenTopoMap y CyclOSM con enlaces a sus
  páginas de licencia

#### Scenario: Privacidad de la consulta de versión

- **WHEN** el usuario lee el resumen de privacidad en Acerca de
- **THEN** el texto dice que, además de las teselas del mapa, la app puede consultar en
  GitHub cuál es la última versión al abrirse, sin enviar rutas ni datos personales, y
  que esa comprobación automática se puede desactivar en Ajustes

#### Scenario: Privacidad de la sincronización

- **WHEN** el usuario lee el resumen de privacidad en Acerca de
- **THEN** el texto dice que las rutas solo se envían a un servidor si el usuario lo
  configura, y que se puede quitar en Ajustes

### Requirement: Enlace al proyecto

La pantalla SHALL incluir un enlace al repositorio `github.com/izquierdojl/tolochatracks`
y SHALL abrirlo en el navegador sin bloquear la app si no hay navegador.

#### Scenario: Abrir el repositorio

- **WHEN** el usuario pulsa el enlace del proyecto
- **THEN** se abre el repositorio en el navegador externo

### Requirement: Licencia del código

La pantalla SHALL indicar que el código de TolochaTracks se distribuye bajo licencia MIT
y que la tipografía Inter se distribuye bajo SIL Open Font License 1.1.

#### Scenario: Licencia visible

- **WHEN** el usuario abre Acerca de
- **THEN** puede leer que el código usa licencia MIT y que la tipografía Inter usa SIL
  Open Font License 1.1
