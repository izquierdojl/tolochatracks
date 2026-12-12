# Proposal

## Why

Los gráficos del detalle se cambian con dos desplegables estilo escritorio (`DropdownButtonFormField`), que exigen dos toques por cambio, y la gráfica no responde al tacto: `LineTouchData` y `BarTouchData` están deshabilitados, así que no se puede arrastrar para leer el valor en un punto concreto de la ruta. Es la pantalla de análisis principal de la app y hoy funciona como una imagen estática.

## What Changes

- El selector de métrica (Distancia, Velocidad, Altitud, Por minuto) y el de eje X pasan a filas de `ChoiceChip` con desplazamiento horizontal, visibles de un vistazo sin abrir ningún desplegable.
- La gráfica de líneas responde al arrastre con un tooltip temático (superficie del tema) que muestra el valor formateado en español con su unidad, y el gráfico por minuto responde igual sobre sus barras.
- Se conservan las series, escalas, estados sin datos y la lógica que impide elegir eje X donde no aplica (Distancia siempre frente al tiempo; Por minuto sin eje X).
- Sin tocar `calcularEstadisticas` ni los modelos de series.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

- `estadisticas-ruta`: nuevo requisito observable — lectura táctil de los gráficos con valores al arrastrar, y selección de métrica/eje sin desplegables.

## Impact

- Código: `lib/features/sesiones/ui/widgets/grafico_sesion.dart`.
- Dependencias: ninguna nueva; el tooltip es la API nativa de `fl_chart` 1.3.1, ya en el proyecto.
- Tests: `grafico_sesion_test.dart` se actualiza a los chips y añade una comprobación de que el tooltip responde (al menos, datos de tooltip configurados / gesto sin errores).

## Fuera de alcance

- Zoom/pan sobre la gráfica o ejes conmutables en tiempo real más allá del selector actual.
- Nuevas métricas o series.
- Cambiar escalas, intervalos ni el muestreo de puntos.
