# Proposal

Tipo de change: `feature` (declarado en `meta.yaml`). Plataforma afectada: solo Android (APK).

## Why

TolochaTracks se distribuye como APK en GitHub Releases, pero la app instalada no sabe si
existe una versión más nueva: el usuario tiene que enterarse por fuera de la app,
descargar el APK con el navegador e instalarlo a mano. Un aviso dentro de la app, con
descarga e instalación iniciadas desde la propia app, cierra ese ciclo sin abrir el
navegador y sin backend propio, aprovechando que cada merge en `dev` ya publica una
release `vX.Y.Z` con `tolochatracks.apk` y su sha256.

## What Changes

- Nueva capacidad de **comprobación de actualizaciones** contra la API pública de GitHub
  (`releases/latest` del repositorio `izquierdojl/tolochatracks`), sin autenticación:
  - Comprobación **automática al abrir la app en frío, como mucho una vez al día**,
    desactivable en Ajustes; si no hay red o la petición falla, se ignora en silencio y
    la app sigue funcionando sin conexión.
  - Comprobación **manual** desde Acerca de («Comprobar ahora»), siempre disponible,
    con respuesta inmediata («Ya estás en la última versión» o el aviso de nueva versión).
- Cuando la versión publicada es mayor que la instalada, la app muestra un **banner no
  modal** en el shell con la versión disponible, el tamaño de descarga y las acciones
  «Actualizar», «Ahora no» y «No avisar de esta versión». El banner nunca interrumpe
  una grabación en curso: se difiere hasta que no hay sesión activa.
- **Descarga directa desde la app** al pulsar «Actualizar»: descarga del asset
  `tolochatracks.apk` con progreso y cancelación, **sin abrir el navegador**, verificación
  del sha256 contra el `digest` que publica la API de GitHub, y apertura del instalador
  del sistema Android vía FileProvider. Si falta el permiso de instalación por app, se
  guía al usuario a Ajustes de Android una sola vez.
- Nueva preferencia persistente en Ajustes: «Comprobar actualizaciones al abrir la app»
  (activada por defecto).
- Actualización del texto de Privacidad en Acerca de y de `AGENTS.md` (§4, §5 y §12)
  para declarar la excepción: además de las teselas del mapa, la app consulta a GitHub
  qué versión es la última, sin enviar datos personales y sin peticiones en segundo plano.

## Capabilities

### New Capabilities

- `actualizaciones`: comprobación automática y manual de la última release en GitHub,
  comparación de versiones, aviso no intrusivo con descarte por versión, descarga
  in-app del APK con verificación de integridad e inicio del instalador del sistema.

### Modified Capabilities

- `configuracion`: la pantalla de Ajustes gana el interruptor «Comprobar actualizaciones
  al abrir la app» y la preferencia se persiste entre arranques (activada por defecto).
- `acerca-de`: Acerca de gana el botón de comprobación manual y su texto de Privacidad
  pasa a mencionar la consulta de versión a GitHub.

## Fuera de alcance

- **Instalación silenciosa o desatendida**: Android no la permite a una app normal; el
  instalador del sistema siempre pide confirmación. No se usará PackageInstaller API
  con sesión propia ni ningún truco de device-owner.
- **Pre-descarga automática** de la nueva versión en segundo plano al detectarla: la
  descarga solo empieza cuando el usuario pulsa «Actualizar» (un APK son ~53 MB).
- **Comprobaciones en segundo plano** con la app cerrada: no hay servicio periódico ni
  tarea programada; la única automática es al abrir la app, una vez al día como máximo.
- **Canales distintos de la release estable**: `/releases/latest` excluye pre-releases
  y borradores; no habrá canal beta ni downgrade a versiones anteriores.
- **Play Store** y cualquier backend propio: la fuente sigue siendo GitHub Releases.
- **Reanudación de descargas interrumpidas** (rangos/resume): cancelar borra el parcial;
  se podrá comprobar y descargar de nuevo.

## Impact

- **Nuevo código Dart**: servicio de actualizaciones inyectable (interfaz + implementación
  sobre `dart:io`), comparación de versiones como función pura, controlador de la feature
  `lib/features/actualizaciones/` (data + ui) y banner en `lib/app/shell/`.
- **Nueva dependencia**: `crypto` (paquete oficial de Dart) para el sha256 de la descarga;
  sin dependencia `http` (se usa `HttpClient` tras la interfaz).
- **Android**: permiso `REQUEST_INSTALL_PACKAGES` en el manifest (enmienda a §5), nueva
  ruta `cache-path` para las descargas en `res/xml/file_paths.xml`, y un canal
  `com.izquierdojl.tolochatracks/actualizacion` en `MainActivity.kt` para consultar el
  permiso de instalación, abrir los ajustes correspondientes y lanzar el instalador,
  siguiendo el patrón de los canales `compartir` y `bateria` existentes.
- **Persistencia**: nuevas claves en `ConfiguracionRepositorio` (interruptor de
  comprobación automática, fecha de la última comprobación, versión descartada).
- **UI**: botón en Acerca de, interruptor en Ajustes, banner en el shell y diálogo de
  descarga con progreso; textos actualizados de Privacidad en Acerca de y en la tarjeta
  «Tus rutas se quedan en tu móvil» de Ajustes.
- **Gobernanza**: enmienda de `AGENTS.md` §4 (excepción GitHub junto a las teselas),
  §5 (permiso de instalación) y §12 (capacidad entregada).
- **Sin red**: todo el flujo degrada a silencio o a un aviso «sin conexión»; grabación,
  historial, estadísticas y exportación no dependen de esta capacidad.
