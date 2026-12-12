# Design

## Context

`GrabacionPantalla` construye un único `ListView` con tres estados (`_Inicio`, `_PreparandoGps`, `_EnCurso`). En `_EnCurso`, tras la cabecera de actividad y las bandas condicionales, van el `MapaRuta` (220 dp), `EstadisticasGrabacion`, la fila de acciones y el enlace de descarte. `GrabacionController` ya expone `precisionActual`, `altitudActual`, `sinSenal`, `senalDebil` y los avisos, así que no hace falta tocar lógica.

## Goals / Non-Goals

**Goals:**

- Pausar/Reanudar y Finalizar (y sus variantes de error) alcanzables sin scroll, con el pulgar, en cualquier tamaño de pantalla.
- Rejilla de estadísticas cerrada 2×2 sin huecos, con la precisión emparejada a la altitud.
- Cero cambios de comportamiento: mismos callbacks, mismos diálogos, misma notificación.

**Non-Goals:**

- Cambiar el mapa, los avisos o el contenido desplazable más allá de sacar las acciones.
- Añadir gestos (p. ej. doble toque para pausar) o atajos nuevos.

## Decisions

- **`Column` con `Expanded(ListView)` + barra inferior** en lugar de un `CustomScrollView` con sliver fijado: con tres estados de pantalla y una sola zona fija, la columna es más sencilla y no altera el resto del layout. La barra usa `surfaceContainer` con borde superior `outlineVariant` y `SafeArea`, y respeta los rellenos del shell.
- **`Descartar grabación` fuera de la barra**, como enlace secundario en el contenido: es destructiva y la barra principal debe quedar para Pausar/Finalizar. Se mantiene su confirmación actual.
- **Precisión como dato emparejado**: en `EstadisticasGrabacion`, la tercera fila pasa de [Altitud, hueco] a [Altitud, Precisión ±X m | —], reutilizando `precisionActual` que ya se muestra como texto junto al estado (allí se conserva; la tarjeta pasa a ser la cifra legible de un vistazo). Alternativa descartada: dejar el hueco y quitar la fila de altitud (se perdería un dato en vivo ya acordado en la spec).

## Risks / Trade-offs

- En pantallas muy bajas, la zona desplazable se estrecha; las bandas de aviso y el mapa deben seguir siendo legibles → comprobar a 640 dp de alto con avisos visibles.
- La barra fija compite en vertical con la barra de navegación inferior del change anterior → el orden de implementación (navegación antes que este change) permite verificar el conjunto; la barra de acciones se apoya sobre la navegación, no la sustituye.
