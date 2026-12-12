# Tasks

## 1. Splash pine

- [x] 1.1 Cambiar `launch_background.xml` a fondo `ic_launcher_background` (pine950) con el emblema centrado (bitmap con gravity y tamaño fijo), y crear su variante `drawable-night` con el mismo fondo (nunca blanco)
- [x] 1.2 Ajustar `values/styles.xml` y `values-night/styles.xml` para el splash API 31+ (`windowSplashScreenBackground` pine e icono animado) tras comprobarlo en emulador

## 2. Micro-animaciones de estado

- [x] 2.1 Envolver los estados de `GrabacionPantalla` en un `AnimatedSwitcher` de ~200 ms con fundido y desplazamiento leve, instantáneo si `disableAnimations` está activo
- [x] 2.2 Animar con pulso el indicador «Grabando» de `_EnCurso` solo en grabación activa, deteniéndolo en pausa/error y con las animaciones del sistema desactivadas, liberando el controlador en `dispose`

## 3. Verificación

- [x] 3.1 `npm run verify` en verde (analyze + tests + formato), con los tests de grabación en curso pasando sin timers repetitivos
- [ ] 3.2 Comprobación manual del arranque en claro y oscuro (sin destello blanco) en emuladores API <31 y ≥31
- [ ] 3.3 Comprobación manual con «reducir animaciones» del sistema activado: los cambios de estado son instantáneos y el pulso no aparece
