# Design

## Context

Ver `proposal.md`. El proyecto fija Flutter en tres workflows (dos jobs de `ci.yml` y
uno de `release.yml`), lo documenta en `AGENTS.md` y `docs/desarrollo.md`, y declara en
`pubspec.yaml` una restricción mínima de Dart (`^3.14.0`). El SDK local es un clon
superficial y parcial (`blob:none`) en `~/flutter`, limpio y en el tag `3.50.1`.

## Goals / Non-Goals

**Goals:**

- Que SDK local, CI y APK usen Flutter 3.50.3 / Dart 3.14.3.
- Actualizar todas las dependencias de `pub` que resuelvan con el SDK nuevo.
- Dejar `npm run verify` y `flutter build apk --release` en verde.

**Non-Goals:**

- Cambiar de canal (beta/master) ni de gestor de SDK (FVM).
- Forzar versiones bloqueadas por restricciones de dependencias o con
  `dependency_overrides`.
- Cambiar comportamiento de la app.

## Decisions

### 1. Una sola cifra de versión replicada en workflows y documentación

Se sustituye `3.50.1` por `3.50.3` en `ci.yml`, `release.yml`, `AGENTS.md` y
`docs/desarrollo.md`. Se mantiene `channel: stable` con versión explícita para
reproducibilidad.

### 2. Actualizar el SDK local con git, sin reinstalar

El checkout `~/flutter` es superficial y parcial, pero está limpio. Se descarga el tag
`3.50.3` (con `--depth=1` si hace falta), se hace checkout y se deja que Flutter
descargue los artefactos con `flutter --version`/`flutter precache`. No se borra ni se
reinstala el SDK.

### 3. Dart va incluido en Flutter; la restricción de `pubspec.yaml` se alinea

`environment.sdk` pasa de `^3.14.0` a `^3.14.3` para reflejar el Dart real de
compilación. Después se ejecuta `flutter pub upgrade` y se elevan las restricciones `^`
de las dependencias directas que cambien.

### 4. Verificar y corregir solo lo mínimo

Se ejecutan `npm run verify` y `flutter build apk --release`. Si 3.50.3 introduce avisos
o requisitos de Gradle/AGP/Kotlin, se corrigen de forma mínima dentro de este change; si
el alcance crece, se para y se propone otro change.

## Risks / Trade-offs

- **El clon superficial no trae el tag 3.50.3** → `git fetch origin tag 3.50.3
  --depth=1`; si el filtro parcial falla, ampliar profundidad sin borrar el checkout.
- **La caché de `subosito/flutter-action` reutiliza artefactos** → la clave incluye la
  versión; se comprueba `flutter --version` en el log de CI.
- **3.50.3 rompe el build Android** → se corrige lo mínimo o se revierte el change.
- **Dependencias nuevas no resuelven** → `flutter pub outdated` y se queda la última
  versión resoluble, documentando el bloqueo.
- **Rollback**: revertir el commit del change y volver al tag 3.50.1 del SDK local.

## Migration Plan

1. Crear el change y actualizar workflows, documentación y restricción de Dart.
2. Actualizar `~/flutter` a 3.50.3 y ejecutar `flutter pub upgrade`.
3. Ejecutar `npm run verify` y `flutter build apk --release`.
4. Archivar el change y commitear en `dev`; el push a `dev` dispara CI, bump de patch
   y release del APK cuando el usuario lo decida.

## Open Questions

_(ninguna)_
