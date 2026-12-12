# Tasks

## 1. Selectores por chips

- [ ] 1.1 Sustituir los dos `_Desplegable` por filas desplazables de `ChoiceChip` (métrica siempre; eje X solo cuando `minutos` no está seleccionado), conservando estado, claves de test y la regla de eje forzado a Tiempo para Distancia/Por minuto
- [ ] 1.2 Eliminar el widget privado `_Desplegable` si queda sin uso

## 2. Lectura táctil

- [ ] 2.1 Habilitar el tooltip de `fl_chart` en `_GraficoLinea` con estilo del tema y valores formateados en español con unidad según métrica y eje
- [ ] 2.2 Habilitar el tooltip equivalente en `_GraficoMinutos` mostrando los metros de la barra tocada
- [ ] 2.3 Confirmar que los estados sin datos (`_SinDatos`) se comportan igual que antes

## 3. Verificación

- [ ] 3.1 Actualizar `grafico_sesion_test.dart` a los chips y cubrir que arrastrar sobre la gráfica no produce errores y ofrece datos de tooltip
- [ ] 3.2 `npm run verify` en verde (analyze + tests + formato)
- [ ] 3.3 Comprobación manual: arrastrar en velocidad por distancia y en altitud por tiempo comprobando comas decimales y unidades; cambiar de métrica a «Por minuto» sin datos muestra el estado vacío correcto
