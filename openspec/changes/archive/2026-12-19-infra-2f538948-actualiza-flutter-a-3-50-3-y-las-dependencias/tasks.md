# Tasks

## 1. Versión fijada y documentación

- [x] 1.1 Cambiar `flutter-version` a `3.50.3` en los dos jobs de `.github/workflows/ci.yml` y en `.github/workflows/release.yml`; verificar con `grep` que no queda `3.50.1` en workflows
- [x] 1.2 Actualizar `AGENTS.md` (§2) y `docs/desarrollo.md` a 3.50.3; verificar que no queda `3.50.1` fuera del historial de changes archivados

## 2. Dart y dependencias

- [x] 2.1 Subir `environment.sdk` de `pubspec.yaml` a `^3.14.3`
- [x] 2.2 Ejecutar `flutter pub upgrade`, revisar `git diff pubspec.lock` y elevar las restricciones `^` de las dependencias directas actualizadas; comprobar con `flutter pub outdated` que no queda ninguna actualización resoluble pendiente

## 3. SDK local

- [x] 3.1 Descargar el tag `3.50.3` en `~/flutter` (clon superficial/parcial), hacer checkout y verificar con `flutter --version` que informa Flutter 3.50.3 y Dart 3.14.3

## 4. Verificación e integración

- [x] 4.1 Ejecutar `npm run verify` completo (OpenSpec, formato, análisis y tests) y dejar todo en verde
- [x] 4.2 Compilar `flutter build apk --release` y verificar que el APK se genera correctamente

## Workflow follow-up

- [x] 5.1 Archivar el change con `openspec archive` y commitear todo en `dev` con `git status` limpio
