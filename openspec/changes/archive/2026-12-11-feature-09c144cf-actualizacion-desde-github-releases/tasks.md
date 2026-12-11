# Tasks

## 1. Modelo, versiones y persistencia

- [x] 1.1 Añadir la dependencia `crypto` a `pubspec.yaml` y verificar con
  `flutter pub get` que se resuelve sin tocar el resto de dependencias.
- [x] 1.2 Crear `lib/core/models/version_release.dart` con el modelo de release
  (etiqueta, url del APK, tamaño, digest), el parseo tolerante del JSON de GitHub y la
  comparación de tripleta `X.Y.Z` ignorando el build; verificar con tests unitarios
  nuevos que cubren: tag con `v`, misma versión con distinto build, release menor,
  JSON mal formado y asset ausente.
- [x] 1.3 Extender `Ajustes` y `ConfiguracionRepositorio` con la comprobación automática
  (defecto activada), la fecha de la última comprobación recibida y la versión
  descartada, con lectura tolerante a valores ausentes o inválidos; verificar con los
  tests de repositorio y controlador de configuración existentes ampliados, en verde con
  `flutter test test/features/configuracion_repositorio_test.dart test/features/configuracion_controller_test.dart`
  (crear el primero si no existe).

## 2. Servicios de red e instalación

- [x] 2.1 Crear `lib/core/servicios/actualizaciones.dart` con la interfaz
  `ServicioActualizaciones` (obtener última release; descargar el APK a
  `cache/actualizacion/` informando progreso y admitiendo cancelación) y su
  implementación con `HttpClient`, cabecera `User-Agent: TolochaTracks`, cálculo del
  sha256 durante la descarga con `crypto` y borrado del parcial si se cancela, falla la
  red o el digest no coincide o falta; verificar que `flutter analyze` no reporta errores
  y que el parseo queda cubierto por los tests del modelo (1.2).
- [x] 2.2 Crear `lib/core/servicios/instalador.dart` con la interfaz `ServicioInstalador`
  (`puedeInstalar`, `pedirPermisoInstalacion`, `abrirInstalador`) sobre el canal
  `com.izquierdojl.tolochatracks/actualizacion`, implementado en `MainActivity.kt`
  siguiendo el patrón de `compartirArchivo`; añadir `REQUEST_INSTALL_PACKAGES` al
  manifest y la ruta `cache/actualizacion/` en `file_paths.xml`; verificar que el APK de
  debug compila (`flutter build apk --debug`) y que sin canal los métodos degradan sin
  lanzar en tests.
- [x] 2.3 Añadir los fakes de `ServicioActualizaciones` y `ServicioInstalador` a
  `test/apoyo/falsos.dart` (release configurable, progreso, digest coincidente o no,
  permiso concedido o no); verificar con `flutter analyze` y que los tests existentes
  siguen en verde.

## 3. Controlador de actualizaciones

- [x] 3.1 Crear `ActualizacionesController` en `lib/features/actualizaciones/ui/` con
  los estados de comprobación (automática/manual), disponible, al día, descargando con
  progreso, instalación y error en español; implementar el throttle de 24 h (solo se
  sella la fecha al recibir respuesta), «Ahora no», «No avisar de esta versión»,
  `actualizar()` (permiso → descarga → digest → instalador, con guarda de reentrada) y
  `cancelarDescarga()`; verificar con tests unitarios nuevos usando los fakes: throttle
  dentro/fuera de plazo, silencio automático sin red frente a error manual visible,
  descarte que solo suprime esa versión, cancelación que no abre el instalador, digest
  no coincidente que no abre el instalador y permiso ausente que deriva a ajustes.
- [x] 3.2 Registrar el controlador en `main.dart` (resolviendo la versión instalada con
  `PackageInfo` una sola vez) y lanzar `comprobarAlAbrir()` sin await tras cargar la
  configuración; verificar que `flutter analyze` y la suite completa siguen en verde y
  que el arranque no espera a la red (arranque en frío sin conexión en emulador).

## 4. Interfaz: Ajustes, Acerca de y banner

- [x] 4.1 Añadir en Ajustes la sección «Actualizaciones» con el interruptor «Comprobar
  actualizaciones al abrir la app» (activado por defecto, con el texto explicativo de la
  consulta a GitHub y su límite diario) y actualizar el subtítulo de la tarjeta de
  Privacidad; verificar con widget tests que el interruptor refleja y persiste el valor
  y que el texto menciona la desactivación posible.
- [x] 4.2 Añadir en Acerca de el botón «Comprobar ahora» con estados de carga, al día,
  sin conexión y versión disponible (versión + tamaño), y actualizar el resumen de
  Privacidad para mencionar la consulta de versión en GitHub; verificar con widget tests
  de Acerca de para los cuatro estados usando el fake.
- [x] 4.3 Mostrar en el shell el banner no modal de actualización (versión, tamaño,
  «Actualizar», «Ahora no», «No avisar de esta versión») oculto mientras haya sesión
  activa grabando o pausada y visible al finalizar, más el diálogo de descarga con
  progreso y «Cancelar» al pulsar «Actualizar»; verificar con widget tests del banner y
  del diálogo (oculto grabando, aparece al finalizar, cancelar no instala).

## 5. Gobernanza y verificación completa

- [x] 5.1 Enmendar `AGENTS.md`: §4 declara GitHub (solo al abrir la app, máx. una vez al
  día si no se desactiva, sin datos personales ni segundo plano) junto a las teselas;
  §5 añade `REQUEST_INSTALL_PACKAGES` con su motivo; §12 retira la actualización de los
  siguientes pasos; verificar con `grep` que no queda la redacción antigua de «un único
  punto» ni la lista de permisos sin el nuevo permiso.
- [x] 5.2 Ejecutar `bash scripts/check_changes.sh` y `openspec validate
  feature-09c144cf-actualizacion-desde-github-releases`; verificar que ambos terminan
  sin errores (los avisos de longitud sobre los bloques MODIFIED copiados íntegros de
  `configuracion` y `acerca-de` son esperados y no bloqueantes).
- [x] 5.3 Ejecutar `npm run verify` (`dart format` + `flutter analyze` + `flutter test`)
  y dejarlo en verde.
- [x] 5.4 Verificación manual en emulador (y dispositivo real si se tiene): instalar el
  APK, comprobar desde Acerca de sin red y con red, descargar la actualización más
  reciente publicada, conceder el permiso de instalación la primera vez desde el flujo
  guiado, completar la instalación con el instalador del sistema y confirmar que la app
  abre en la versión nueva y que el historial previo sigue intacto; anotar el resultado
  en la descripción del PR/commit.
  Resultado (emulador `Medium_Phone_API_37.0`, 2026-12-11): instalada una build
  release firmada con el keystore local como `0.9.0+20` (certificado idéntico al de la
  APK publicada, verificado con `apksigner`); la comprobación automática mostró el
  banner de `v0.10.1`; «Actualizar» llevó a los ajustes de Android para conceder el
  permiso una vez, descargó los ~53 MB dentro de la app verificando el sha256 y abrió
  el instalador del sistema. Play Protect interceptó la primera instalación («App scan
  recommended»); tras «Scan app» dictaminó «This app looks safe» y la actualización se
  completó: `versionName=0.10.1`, `versionCode=21`, `firstInstallTime` conservado
  (datos intactos) y la app reabrió sin banner. Nota: una build debug no puede actualizar
  a la release publicada (firma distinta), como es esperable en Android.

## Workflow follow-up

- Al terminar la implementación: commitear código y specs en la rama `dev` del change
  (verificar con `git status` que no queda nada sin commitear) antes de fusionar;
  la versión y la release APK las disparará `version.yml` al llegar a `dev`.
- Archivar el change con el flujo OpenSpec habitual una vez fusionado y verificado.
