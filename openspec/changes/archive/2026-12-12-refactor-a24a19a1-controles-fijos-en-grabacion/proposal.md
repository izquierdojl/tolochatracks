# Proposal

## Why

Durante una grabación, los botones Pausar/Reanudar y Finalizar están al final de una lista desplazable precedidos por bandas de aviso, el mapa y la tarjeta de estadísticas: en pantallas bajas quedan fuera de la vista y obligan a hacer scroll en plena actividad, justo cuando la aplicación debe exigir la mínima atención posible. Además, la tarjeta de estadísticas deja la fila «Altitud» huérfana junto a un hueco vacío.

## What Changes

- La pantalla de grabación en curso pasa a una columna con el contenido desplazable (estado, avisos, mapa y estadísticas) y una **barra de acciones fija** en la parte inferior, con área segura, siempre visible sin scroll: Pausar/Reanudar + Finalizar en el curso normal y las variantes de error existentes (Guardar de nuevo/Descartar y Reintentar/Finalizar).
- La tarjeta de estadísticas cierra su rejilla 2×2 emparejando Altitud con la precisión GPS actual (dato ya expuesto por el controlador, «—» si aún no hay); el tiempo activo sigue siendo la cifra protagonista.
- «Descartar grabación» permanece como acción secundaria dentro del contenido desplazable (no entra en la barra principal por ser destructiva).
- Sin cambios en el controlador, los diálogos de confirmación ni la notificación.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `grabacion-rutas`: nuevo requisito observable — durante la grabación en curso, los controles principales permanecen siempre visibles sin necesidad de desplazar el contenido.

## Impact

- Código: `lib/features/grabacion/ui/grabacion_pantalla.dart` (clase `_EnCurso`) y `lib/features/grabacion/ui/widgets/estadisticas_grabacion.dart`.
- Dependencias: ninguna.
- Tests: se añade cobertura de widget con superficie pequeña comprobando que Pausar/Finalizar se renderizan sin scroll; los tests existentes de grabación deben seguir en verde.

## Fuera de alcance

- Mantener la pantalla encendida (wakelock): dependencia nueva innecesaria; el servicio en primer plano ya mantiene la captura con la pantalla apagada.
- Cambios en la lógica de pausa automática, avisos o guardado.
- Reordenar el mapa o reducir su altura (se valora aparte si la experiencia lo pide).
