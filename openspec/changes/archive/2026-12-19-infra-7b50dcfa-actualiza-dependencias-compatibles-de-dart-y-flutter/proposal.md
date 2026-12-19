# Proposal

## Why

La app fija las dependencias con rangos `^` en `pubspec.yaml`, pero `pubspec.lock`
mantiene versiones anteriores de varias dependencias directas y transitivas que ya
tienen parche o versión menor publicada y compatible con Flutter 3.50.1 / Dart 3.14.0.
Actualizarlas aporta correcciones y mejoras sin cambiar el SDK ni el comportamiento.

Algunas versiones más nuevas (`flutter_svg 2.6.0`, `xml 7.2.0`,
`vector_graphics_compiler 1.3.9`, `dbus 0.8.1`, `cli_util 0.6.2`, etc.) no resuelven
con el SDK actual; según `AGENTS.md` §11.9, los avisos de `pub` no justifican cambiar
el SDK, así que quedan fuera de este change.

## What Changes

- Ejecutar `flutter pub upgrade` con Flutter 3.50.1 / Dart 3.14.0 para actualizar las
  dependencias dentro de las restricciones vigentes:
  - Directas: `fl_chart` 1.3.1 → 1.3.2, `flutter_map` 8.3.2 → 8.4.0,
    `flutter_svg` 2.5.0 → 2.5.1, `geolocator` 14.1.2 → 14.2.0,
    `material_ui` 1.11.1 → 1.14.0, `path_provider` 2.1.6 → 2.1.7 y
    `provider` 6.1.5+1 → 6.1.6.
  - Transitivas: `geolocator_*`, `jni`, `jni_flutter`, `http`, `http_parser`,
    `petitparser`, `proj4dart`, `uuid`, `vector_graphics`, `cupertino_ui` y
    `path_provider_*`, entre otras.
- Elevar las restricciones mínimas `^` de las dependencias directas actualizadas en
  `pubspec.yaml` a la versión probada y regenerar `pubspec.lock`.
- Verificar con `npm run verify` y compilar el APK release.
- Archivar el change y commitear todo en `dev`.

## Capabilities

### New Capabilities

_(ninguna: es mantenimiento de dependencias; no cambia comportamiento observable)_

### Modified Capabilities

_(ninguna)_

## Impact

- `pubspec.yaml` y `pubspec.lock`.
- Posibles ajustes mínimos en `lib/` o `test/` solo si el análisis o los tests lo
  exigen por cambios de API en las versiones nuevas.
- No toca Android, permisos, red, almacenamiento ni comportamiento.
- Release: `version.yml` aplicará un bump de patch al fusionar en `dev`.

## Fuera de alcance

- Actualizar Flutter (3.50.1) o Dart (3.14.0) en CI, workflows o SDK local; la stable
  3.50.3 requiere un change `infra` propio.
- Forzar versiones no resolubles con el SDK actual (`flutter_svg 2.6.0`, `xml 7.2.0`,
  `vector_graphics_compiler 1.3.9`, `dbus 0.8.1`, `cli_util 0.6.2`,
  `material_color_utilities 0.13.1`, etc.).
- Añadir dependencias nuevas o sustituir librerías base.
- Cambios de comportamiento, UI o funcionalidades.
- `main`, Play Store, iOS, escritorio, web o Docker.
