# Proposal

## Why

**feature — Pausa automática ante inmovilidad y velocidad imposible.** Es
frecuente olvidar detener la grabación al llegar: la sesión queda parada horas
en casa (el tiempo activo y el ritmo medio se falsean, aunque la distancia ya
está protegida del ruido GPS) o sigue grabando un trayecto en coche (la ruta y
las estadísticas quedan arruinadas). La app debe protegerse sola sin exigir
atención al usuario, con un comportamiento configurable en Ajustes.

## What Changes

- Nuevo ajuste de grabación con tres modos — **Automático** (por defecto),
  **Avisar** y **No hacer nada** — persistido entre arranques y aplicado a la
  siguiente grabación; cambiarlo durante una grabación no altera la sesión en
  curso.
- En modo Automático, la grabación entra en pausa automática tras un periodo
  sostenido sin movimiento válido: el tiempo activo se congela, se sigue
  escuchando el GPS en perfil Ahorro para detectar la reanudación y la
  notificación persistente muestra el estado y el motivo.
- La pausa automática se reanuda sola solo ante movimiento **plausible**
  sostenido para la actividad grabada (velocidad sostenida entre el mínimo de
  movimiento ya usado por el detector y la velocidad máxima plausible de la
  actividad), abriendo un segmento nuevo.
- En modo Automático, una velocidad imposible sostenida para la actividad
  (típicamente un trayecto en coche grabando una actividad a pie) descarta el
  tramo desde el inicio de la sospecha y mantiene la grabación en pausa
  automática; al finalizar desde ese estado, la sesión se guarda recortada.
- En modo Avisar no se pausa ni se recorta nada: la notificación persistente
  anuncia la inmovilidad o la velocidad imposible y la grabación continúa.
- El usuario puede reanudar manualmente desde la pausa automática
  (interpretación: reanudar a mano no vuelve a pausar automáticamente hasta el
  próximo movimiento plausible) y finalizar en cualquier momento.
- Textos en español en Ajustes y en la pantalla de grabación, incluida la
  limitación de que en Bicicleta y Otras no se puede distinguir un coche por
  velocidad.

## Capabilities

### New Capabilities

- Ninguna.

### Modified Capabilities

- `grabacion-rutas`: pausa automática por inmovilidad, reanudación automática
  solo con movimiento plausible, descarte de velocidad imposible sostenida,
  estados de notificación y de pantalla asociados, y recorte al finalizar en
  modo Automático.
- `configuracion`: nueva preferencia persistente de modo de actuación ante
  inmovilidad/velocidad imposible, con valor por defecto Automático y
  tolerancia a valores guardados inválidos.

## Impact

- **Código**: modelo y repositorio de Ajustes (`lib/features/configuracion`),
  detector puro reutilizable a partir de `_DetectorMovimiento`
  (`lib/core/calculos/calculos_ruta.dart`), `GrabacionController` y su pantalla
  (`lib/features/grabacion`), contrato de la notificación
  (`lib/core/servicios/notificacion_ruta.dart` y
  `RutaForegroundService.kt`), más tests de detector, controlador,
  configuración y widgets clave.
- **Compatibilidad**: las sesiones ya guardadas no se reinterpretan ni se
  reescriben; el comportamiento nuevo aplica a grabaciones nuevas. El formato
  JSON de sesión no cambia (la pausa automática abre segmento con la
  infraestructura existente).
- **Sin conexión**: todo el mecanismo funciona sin red y sin mapas; no añade
  permisos ni dependencias (en particular, no requiere Play Services).

## Fuera de alcance

- Detectar un coche por velocidad en Bicicleta u Otras: un coche urbano y una
  bajada legítima en bicicleta son indistinguibles por velocidad, y cualquier
  heurística adicional arriesga falsos cortes. En esas actividades solo actúa
  la pausa por inmovilidad.
- Reconocimiento de actividad del sistema (Activity Recognition / Play
  Services): contradice la decisión de usar `LocationManager` sin depender de
  Play Services.
- Reinterpretar o reescribir sesiones antiguas ya guardadas con olvidos.
- Umbrales configurables por el usuario: los periodos de histéresis son
  constantes internas calibradas con tests, no una preferencia expuesta.
