# Proposal

## Why

La stable de Flutter vigente es **3.50.3** (Dart 3.14.3, publicada el 10 de diciembre de
2026), mientras que el SDK local, la CI y el APK se compilan con Flutter 3.50.1
(Dart 3.14.0). Mantener las tres puntas en la misma versión evita diferencias entre lo
probado y lo publicado y incorpora las correcciones del parche.

Además, tras actualizar el SDK conviene revisar de nuevo las dependencias de `pub` y
subir todas las que resuelvan, elevando sus restricciones mínimas a las versiones
probadas.

## What Changes

- Fijar **Flutter 3.50.3** en `.github/workflows/ci.yml` (dos jobs) y
  `.github/workflows/release.yml`, sustituyendo 3.50.1.
- Actualizar el SDK local `~/flutter` del tag 3.50.1 al tag 3.50.3 (checkout superficial
  y parcial existente; sin tocar el árbol de trabajo).
- Subir `environment.sdk` de `pubspec.yaml` a `^3.14.3` (Dart incluido en Flutter
  3.50.3), regenerar `pubspec.lock` con `flutter pub upgrade` y actualizar todas las
  dependencias que resuelvan con el SDK nuevo, elevando sus restricciones `^`.
- Actualizar referencias documentales a la versión fijada (`AGENTS.md`,
  `docs/desarrollo.md`).
- Verificar con `npm run verify` y `flutter build apk --release`; corregir solo lo
  mínimo si el parche introduce avisos o rompe el build.
- Archivar el change y commitear todo en `dev`.

## Capabilities

### New Capabilities

_(ninguna: es infraestructura; no cambia comportamiento observable)_

### Modified Capabilities

_(ninguna)_

## Impact

- `.github/workflows/ci.yml`, `.github/workflows/release.yml`, `AGENTS.md` y
  `docs/desarrollo.md`.
- `pubspec.yaml` y `pubspec.lock`.
- SDK local `~/flutter` (checkout del tag 3.50.3 y caché de artefactos).
- Posibles ajustes mínimos en `lib/`, `test/` o `android/` si 3.50.3 introduce avisos o
  requisitos de build.
- Release: `version.yml` aplicará un bump de patch al fusionar en `dev`.

## Fuera de alcance

- Cambios de comportamiento, UI o funcionalidades.
- Forzar dependencias que sigan bloqueadas por restricciones de otros paquetes
  (`flutter_launcher_icons` → `cli_util ^0.4.1`, `geolocator_linux` → `dbus ^0.7.3` y
  `gsettings ^0.2.5`, versiones fijadas por Flutter) o cambiar de librerías base.
- Subir la versión a `1.0.0`, tocar `main`, Play Store, iOS, escritorio, web o Docker.
