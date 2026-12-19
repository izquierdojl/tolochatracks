# Design

## Context

Ver `proposal.md`. Las dependencias se declaran con rangos `^` en `pubspec.yaml` y se
fijan en `pubspec.lock`, que está versionado. El proyecto compila con Flutter 3.50.1
(Dart 3.14.0) en local y CI. `flutter pub outdated` muestra actualizaciones
resolubles dentro de esas restricciones y otras que exigen un SDK más nuevo.

## Goals / Non-Goals

**Goals:**

- Actualizar todas las dependencias directas y transitivas que resuelvan con
  Flutter 3.50.1 / Dart 3.14.0.
- Dejar `pubspec.yaml` y `pubspec.lock` coherentes con las versiones probadas.
- Mantener el APK y los tests en verde sin cambios de comportamiento.

**Non-Goals:**

- Cambiar la versión de Flutter o Dart.
- Forzar versiones con `dependency_overrides` o bajar restricciones de paquetes.
- Añadir o quitar dependencias.

## Decisions

### 1. `flutter pub upgrade` respetando restricciones, sin forzar resoluciones

Se usa el resolvedor de `pub` para obtener la última versión compatible de cada
paquete con el SDK actual. Alternativa considerada: editar `pubspec.lock` a mano; se
descarta porque puede dejar el grafo inconsistente y no verifica compatibilidad real.

### 2. Elevar el mínimo de las dependencias directas actualizadas

En `pubspec.yaml` se sube el límite inferior `^` de cada dependencia directa que
cambia a la versión resuelta. Así una resolución futura sin `pubspec.lock` no vuelve a
versiones antiguas probadas. Se mantiene el rango `^` para seguir recibiendo parches.

### 3. El SDK no se toca por avisos de `pub`

`flutter_svg 2.6.0` y varias transitivas requieren un Dart/Flutter posterior;
`AGENTS.md` §11.9 prohíbe cambiar el SDK por estos avisos. Se quedan en la última
versión resoluble (`flutter_svg 2.5.1` y compañía) y se documenta que Flutter 3.50.3
queda como possible change `infra` aparte.

### 4. Verificación completa antes de archivar

`npm run verify` (configuración OpenSpec, formato, análisis y tests) y
`flutter build apk --release` deben pasar sin cambios de código. Si alguna versión
rompiera una API, se corregiría lo mínimo o se revertiría esa dependencia y se
replantearía el alcance.

## Risks / Trade-offs

- **`material_ui` 1.11 → 1.14 o `flutter_map` 8.3 → 8.4 introducen avisos o cambios de
  API** → `flutter analyze` y los tests lo detectan antes de commitear; si exige tocar
  código, se hace de forma mínima.
- **Plugin nativo actualizado (`geolocator_android`, `path_provider_android`, `jni`)
  rompe el build Android** → se compila el APK release en local.
- **`flutter pub upgrade` actualiza transitivas no listadas en el proposal** → se
  revisa `git diff pubspec.lock` y se documentan en el commit.
- **Rollback**: `git revert` del commit deja de nuevo el lock anterior; no hay cambios
  de datos ni de esquema.

## Migration Plan

1. Actualizar restricciones en `pubspec.yaml` y ejecutar `flutter pub upgrade`.
2. Ejecutar `npm run verify` y `flutter build apk --release`.
3. Archivar el change y commitear en `dev`; el push a `dev` dispara CI, bump de patch
   y release del APK cuando el usuario lo decida.

## Open Questions

_(ninguna)_
