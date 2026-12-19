# Tasks

## 1. Dependencias

- [x] 1.1 Elevar las restricciones mínimas `^` de las dependencias directas actualizadas en `pubspec.yaml` y ejecutar `flutter pub upgrade` para regenerar `pubspec.lock`
- [x] 1.2 Revisar `git diff pubspec.lock` y comprobar con `flutter pub outdated` que no quedan actualizaciones resolubles con el SDK actual

## 2. Verificación

- [x] 2.1 Ejecutar `npm run verify` (configuración OpenSpec, formato, análisis y tests) y dejar todo en verde
- [x] 2.2 Compilar `flutter build apk --release` y verificar que el APK se genera correctamente

## 3. Cierre

- [x] 3.1 Archivar el change con `openspec archive` y commitear todo en `dev` con `git status` limpio
