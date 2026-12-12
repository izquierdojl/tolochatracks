# Proposal

## Why

Las tarjetas del historial son solo icono y cifras: todas las rutas «parecen» iguales y hay que leer la fecha para distinguirlas. Dibujar el trazado de cada ruta en miniatura —sin teselas del mapa ni conexión, solo la línea con inicio y fin— da a cada sesión su identidad visual, en la línea de lo que las apps deportivas han normalizado, manteniendo la regla del proyecto de que los mapas son opcionales y la app funciona sin red.

## What Changes

- Cada tarjeta del historial muestra una miniatura del trazado (widget nuevo compartido en `core/widgets`): línea normalizada de los puntos ya cargados, con puntos de inicio y fin en los colores `ColoresRuta` del tema, diezmada para pintar ligero y con etiqueta semántica.
- El listado se agrupa visualmente por fecha («Hoy», «Ayer», «<mes año>») sin cambiar orden, filtros ni datos.
- El estado vacío del historial gana un botón «Empezar mi primera ruta» que lleva a la sección Grabar (el `ShellController` ya está en el árbol).
- La miniatura se dibuja con datos locales: funciona con los mapas desactivados o sin conexión, y con menos de dos puntos degradados al icono de actividad actual.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `historial-sesiones`: nuevo requisito observable — miniatura del trazado de cada ruta en su tarjeta, dibujada sin red ni teselas, con degradación al icono cuando no hay línea que dibujar.

## Impact

- Código: nuevo `lib/core/widgets/miniatura_trazado.dart`; `lib/features/sesiones/ui/historial_pantalla.dart` (tarjeta, agrupación y estado vacío).
- Dependencias: ninguna; un `CustomPainter` del framework, sin teselas ni paquetes de mapas para la miniatura.
- Tests: widget tests del historial y del nuevo painter (ruta con puntos, un punto, sin puntos), más una comprobación de rendimiento con una sesión larga de fixture.
- Rendimiento: la lista puede pintar decenas de tarjetas; la miniatura diezma los puntos (≤200) y cachea el trazado por sesión, a verificar con la tarea de medición.

## Fuera de alcance

- Miniaturas con teselas reales del mapa (sería red y caché de imágenes, contra la regla de mapas opcionales).
- Tocar el `MapaRuta` del detalle o de la grabación.
- Agrupar/filtrar por otros criterios (distancia, actividad ya cubiertos por los chips de filtro).
- Swipe-to-delete en el historial: el borrado sigue en el detalle, con su opción de archivos exportados.
