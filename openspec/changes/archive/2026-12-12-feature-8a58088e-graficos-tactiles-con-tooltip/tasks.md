# Tasks

## 1. Selectores por chips

- [x] 1.1 Sustituir los dos `_Desplegable` por filas desplazables de `ChoiceChip` (métrica siempre; eje X solo cuando `minutos` no está seleccionado), conservando estado, claves de test y la regla de eje forzado a Tiempo para Distancia/Por minuto
- [x] 1.2 Eliminar el widget privado `_Desplegable` si queda sin uso

## 2. Lectura táctil

- [x] 2.1 Habilitar el tooltip de `fl_chart` en `_GraficoLinea` con estilo del tema y valores formateados en español con unidad según métrica y eje
- [x] 2.2 Habilitar el tooltip equivalente en `_GraficoMinutos` mostrando los metros de la barra tocada
- [x] 2.3 Confirmar que los estados sin datos (`_SinDatos`) se comportan igual que antes

## 3. Verificación

- [x] 3.1 Actualizar `grafico_sesion_test.dart` a los chips y cubrir que arrastrar sobre la gráfica no produce errores y ofrece datos de tooltip
- [x] 3.2 `npm run verify` en verde (analyze + tests + formato)
- [x] 3.3 Comprobación manual: arrastrar en velocidad por distancia y en altitud por tiempo comprobando comas decimales y unidades; cambiar de métrica a «Por minuto» sin datos muestra el estado vacío correcto
