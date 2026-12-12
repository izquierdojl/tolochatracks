# Tasks

## 1. Barra de acciones fija

- [x] 1.1 Reestructurar `_EnCurso` como columna: contenido desplazable en `Expanded` y barra inferior de acciones con `SafeArea`, manteniendo intactos callbacks y diálogos
- [x] 1.2 Mover a la barra las tres variantes de acciones existentes (curso normal, error de guardado y error reintentable) sin cambiar sus textos ni destinos
- [x] 1.3 Dejar «Descartar grabación» como acción secundaria dentro del contenido desplazable

## 2. Rejilla de estadísticas cerrada

- [x] 2.1 Emparejar Altitud con precisión GPS actual en `EstadisticasGrabacion` (con «—» cuando aún no hay precisión), eliminando la fila huérfana

## 3. Verificación

- [x] 3.1 Añadir widget test con superficie pequeña (p. ej. 360×640) que compruebe que Pausar y Finalizar se renderizan en pantalla sin hacer scroll, y que la barra refleja el estado de error
- [x] 3.2 `npm run verify` en verde (analyze + tests + formato)
- [x] 3.3 Comprobación manual en dispositivo/emulador: grabar con bandas visibles (sin señal/pausa automática) y confirmar que las acciones quedan siempre alcanzables
