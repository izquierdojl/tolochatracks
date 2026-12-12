# Proposal

## Why

La pantalla de arranque sigue siendo el fondo blanco de la plantilla de Flutter (`launch_background.xml`), con un destello blanco incluso en modo oscuro, pese a que la identidad de marca es pine950 y ese color ya existe en `colors.xml` para el icono adaptativo. Además, la pantalla de grabación cambia de estado (inactivo, preparando GPS, en curso, guardando) con cortes secos, sin la transición suave que da sensación de producto acabado.

## What Changes

- El splash muestra fondo pine950 con el emblema centrado, tanto en esquema claro como en oscuro (variante noche del drawable), sin destello blanco al arrancar.
- Los cambios de estado de la pantalla de grabación se animan con un fundido/deslizamiento corto (~200 ms) vía `AnimatedSwitcher`, respetando la opción del sistema de reducir animaciones (con ella, el cambio es instantáneo).
- El indicador «Grabando» de la cabecera en curso pulsa suavemente (animación del framework) y se detiene en pausa, error o con las animaciones del sistema desactivadas.
- Sin dependencias nuevas y sin tocar el servicio en primer plano ni la notificación.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

Ninguna. Es acabado de presentación: mismos estados, mismos textos, arrancar y grabar funcionan igual. El change marca `skip_specs: true`.

## Impact

- Código Android: `android/app/src/main/res/drawable/launch_background.xml` (+ variante `drawable-night`), y revisión de `values/styles.xml` y `values-night/styles.xml` para el splash API 31+.
- Código Dart: `lib/features/grabacion/ui/grabacion_pantalla.dart` (transición entre estados e indicador pulsante) y, si el shell lo requiere, `lib/app/shell/shell_pantalla.dart`.
- Dependencias: ninguna.
- Tests: los widget tests existentes deben seguir en verde; las animaciones repetitivas (pulso) se desactivan en tests vía `disableAnimations` para no dejar timers vivos.

## Fuera de alcance

- Animaciones de navegación entre secciones (el `IndexedStack` no re-anima por diseño) o transiciones de página personalizadas al detalle.
- Librerías de animación (Lottie, etc.): el framework cubre lo necesario.
- Cambiar el emblema, el icono adaptativo o la notificación.
