# Tasks

## 1. Preferencia de modo en Ajustes

- [x] 1.1 Crear el modelo del modo de actuación (Automático/Avisar/No hacer nada) en `lib/core/models` con clave, etiqueta, descripción y `desdeClave` tolerante con defecto Automático, y verificar con tests unitarios los valores válido, ausente e inválido.
- [x] 1.2 Añadir la preferencia a `Ajustes` y a `ConfiguracionRepositorio` (`config.grabacion.modo`) con su `copyWith`, y verificar con tests del repositorio que se conserva entre arranques y que un valor guardado inválido asume Automático.
- [x] 1.3 Añadir la sección «Grabación» en la pantalla de Ajustes con el selector de tres modos, la explicación de cada uno y la limitación en Bicicleta y Otras, y verificar con un widget test que aparece Automático seleccionado por defecto y que elegir otro modo lo persiste.

## 2. Detector puro de actuación

- [x] 2.1 Extraer/ampliar el detector de movimiento de `lib/core/calculos/calculos_ruta.dart` a una pieza pura que clasifique movimiento plausible, inmovilidad, velocidad imposible sostenida y desconocido reutilizando la velocidad reportada/derivada por ventana, el mínimo de 0,6 m/s y la velocidad máxima plausible de la actividad; verificar que los tests existentes de cálculos siguen en verde.
- [x] 2.2 Implementar las constantes de histéresis iniciales (parar 60 s, sospecha 30 s, reanudar 10 s) y calibrarlas en tests con los escenarios de la spec: parada en casa, parada breve sin pausa, caminata sostenida a 0,8 m/s que reanuda, ruido GPS parado que no reanuda, coche sostenido grabando Caminar, pico aislado que no descarta y 50 km/h en Bicicleta que no es imposible.
- [x] 2.3 Verificar el grupo con `flutter analyze` y los tests de cálculos del detector en verde.

## 3. Estados en el controlador de grabación

- [x] 3.1 Capturar el modo configurado al iniciar (y al recuperar un borrador) mediante callback inyectado como el perfil GPS, de forma que cambiar Ajustes grabando no altere la sesión; verificar con tests del controlador usando fakes de ubicación y repositorio.
- [x] 3.2 Implementar la entrada en pausa automática por inmovilidad o por velocidad imposible sostenida: cierre del tramo en el inicio de la ventana, congelación del tiempo activo, resuscripción en perfil Ahorro y borrador sin búfer tentativo; verificar con tests que el tiempo se detiene y que llegada la reanudación se restaura el perfil elegido.
- [x] 3.3 Implementar el búfer de puntos en pausa y la reanudación automática solo con movimiento plausible sostenido abriendo segmento nuevo sin sumar el hueco, descartando el búfer si la ventana es velocidad imposible; verificar con tests los escenarios de reanudación tras parada, no reanudación con ruido y no reanudación en coche grabando a pie.
- [x] 3.4 Implementar el descarte en vivo de la sospecha confirmada truncando `_puntos` al inicio de la ventana y reconstruyendo el acumulador por replay, y la inhibición de nueva pausa automática tras reanudar a mano hasta el próximo movimiento plausible; verificar con tests el truncado, la distancia resultante y la inhibición/rearme.
- [x] 3.5 Verificar con tests que finalizar desde pausa automática guarda la sesión sin el periodo en pausa ni el tramo sospechoso, y que en modo Avisar no hay pausa, búfer ni recorte sino solo aviso.

## 4. Notificación y pantalla de grabación

- [x] 4.1 Cambiar el contrato de `ServicioNotificacionRuta.actualizar` de `pausado: bool` a estado explícito (grabando, pausa manual, pausa automática, avisos) y reflejarlo en `RutaForegroundService.kt` con título, cuerpo y acciones en español por estado y liberación del wake lock en ambas pausas; verificar con `npm run verify` y que las acciones Reanudar/Finalizar desde la notificación actúan igual en pausa automática.
- [x] 4.2 Mostrar en la pantalla de grabación el estado de pausa automática y las bandas de aviso del modo Avisar con textos en español desde el controlador, sin lógica en el widget; verificar con widget tests los estados grabando, pausa automática y aviso.
- [x] 4.3 Comprobar manualmente en dispositivo con pantalla apagada: pausa automática al llegar a casa, reanudación al salir a caminar, no reanudación en coche grabando Caminar y acciones desde la notificación sin abrir la app, anotando cualquier ajuste de umbral necesario (sin cambiar las specs).

## 5. Verificación final

- [x] 5.1 Ejecutar `npm run verify` (`dart format`, `flutter analyze`, `flutter test`, `check_changes.sh`) en verde y confirmar que ningún archivo de sesión existente cambia de formato ni se reescribe.
