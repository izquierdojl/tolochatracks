# Design

## Context

`launch_background.xml` es un `layer-list` con `@android:color/white` y el bitmap del emblema comentado; no existe variante `drawable-night`. En Android 12+ (API 31) el sistema impone su propio splash a partir del tema de la ventana (`windowSplashScreenBackground`/`windowSplashScreenAnimatedIcon`, por defecto el icono adaptativo sobre el fondo), así que el arreglo debe cubrir ambas vías: el drawable heredado y los atributos del tema en `styles.xml`/`values-night`. En Dart, `GrabacionPantalla` conmuta entre `_Inicio`, `_PreparandoGps`, `_EnCurso` y `_Guardando` con condicionales directos; el punto de estado en `_EnCurso` es un `Icon(Icons.circle)` estático.

## Goals / Non-Goals

**Goals:**

- Arranque sin destello: fondo pine950 y emblema centrados en claro y en oscuro.
- Transiciones de estado de grabación cortas y sobrias, anuladas si el sistema pide reducir animaciones.
- Pulso del indicador «Grabando» que no deja animaciones vivas en tests ni consume en segundo plano (solo existe mientras la pantalla está visible).

**Non-Goals:**

- Coreografías entre pantallas, héroes compartidos o animaciones de cifras.
- Tocar el arranque en frío más allá del fondo/emblema (el motor de Flutter manda en el primer frame).

## Decisions

- **Splash vía `layer-list` con color pine + bitmap centrado**: reutilizar `@color/ic_launcher_background` (ya #08100B) como fondo y el primer plano del icono adaptativo como bitmap con `gravity=center` y tamaño fijo en dp. Crear `drawable-night/launch_background.xml` con el mismo pine (la marca no cambia con el modo; la garantía es «nunca blanco»). En `values/styles.xml` y `values-night/styles.xml`, fijar `windowSplashScreenBackground` al mismo pine y el icono animado al foreground cuando se verifique en un emulador API 31+.
- **`AnimatedSwitcher` (200 ms, fade + desplazamiento vertical leve)** envolviendo el `switch` de estado de `GrabacionPantalla`, con `duration: 0` si `MediaQuery.disableAnimationsOf(context)`. Los hijos llevan `Key` por estado para que el switch detecte el cambio. Alternativa descartada: transición personalizada con `PageRouteBuilder` (solo hay dos destinos conmutados, sobra).
- **Pulso con `AnimationController` + `FadeTransition`/`ScaleTransition`** sobre el punto de estado cuando está grabando de verdad (no en pausa/error): se crea al montar `_EnCurso`, se repite en reversa, se detiene si el estado cambia a pausa o si `disableAnimations` está activo, y se libera en `dispose`. En tests se fuerza `disableAnimations` para evitar timers repetitivos.

## Risks / Trade-offs

- El splash de Android 12+ ignora en parte `windowBackground` → la verificación con emulador API 31+ es tarea explícita; si el sistema impone solo el icono, el fondo pine por tema debe bastar para eliminar el blanco.
- Densidades del bitmap del emblema: usar el drawable `drawable-xxhdpi` del foreground existente y tamaño fijo en dp para evitar borrones en pantallas grandes.
- Un `AnimationController` repetitivo mal liberado drena batería y rompe tests → ciclo de vida atado a `_EnCurso` y condición de parada por estado; el test de grabación en curso debe pasar sin `pumpAndSettle` interminables.
