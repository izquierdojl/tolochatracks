# Tasks

## 1. Widget de miniatura

- [ ] 1.1 Crear `lib/core/widgets/miniatura_trazado.dart`: painter que normaliza y diezma (≤200 puntos) el trazado, pinta la línea en el color de ruta del tema y los puntos de inicio/fin, con caché del `Path` por sesión y repaint condicionado
- [ ] 1.2 Degradar a icono de actividad cuando haya menos de dos puntos válidos o rango degenerado; añadir etiqueta semántica («Trazado de la ruta») al conjunto

## 2. Historial

- [ ] 2.1 Usar la miniatura en `_TarjetaSesion` en lugar del icono-contenedor, manteniendo título, fecha, cifras, check de exportada, chevron y botón compartir
- [ ] 2.2 Agrupar visualmente la lista por fecha («Hoy», «Ayer», «<mes año>») sin alterar orden, filtros, resumen superior ni «Exportar pendientes»
- [ ] 2.3 Añadir al estado vacío el botón «Empezar mi primera ruta» que lleva a la sección Grabar vía `ShellController`
- [ ] 2.4 Confirmar que la miniatura se dibuja igual con los mapas desactivados o sin conexión (datos locales únicamente)

## 3. Verificación

- [ ] 3.1 Widget tests: tarjeta con ruta de varios puntos muestra la miniatura; ruta de un punto/un punto válido degrada al icono; estado vacío muestra el CTA
- [ ] 3.2 Medir el scroll del historial con una sesión larga de fixture (miles de puntos) y confirmar que la miniatura diezmada mantiene el filtrado fluido
- [ ] 3.3 `npm run verify` en verde (analyze + tests + formato)
- [ ] 3.4 Comprobación manual en claro y oscuro con varias rutas y con mapas desactivados en Ajustes
