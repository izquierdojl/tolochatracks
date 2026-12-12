# Tasks

## 1. Tarjetas seleccionables

- [ ] 1.1 Reimplementar `SelectorActividad` como fila horizontal desplazable de tarjetas icono + etiqueta con alto ≥48 dp, seleccionada con tinte y borde del color de la actividad
- [ ] 1.2 Mantener semántica de seleccionado y estado deshabilitado (bloqueado por borrador) sin cambiar la API pública del widget
- [ ] 1.3 Garantizar que la actividad seleccionada por defecto es visible sin desplazar la fila al abrir la pantalla

## 2. Verificación

- [ ] 2.1 Actualizar widget tests que buscaban `ChoiceChip` en este selector (grabación y ajustes) conservando las aserciones de comportamiento
- [ ] 2.2 `npm run verify` en verde (analyze + tests + formato)
- [ ] 2.3 Comprobación manual: inicio con «Senderismo» por defecto y en Ajustes con cada actividad; las cinco opciones son alcanzables y la seleccionada se reconoce sin mirar el color
