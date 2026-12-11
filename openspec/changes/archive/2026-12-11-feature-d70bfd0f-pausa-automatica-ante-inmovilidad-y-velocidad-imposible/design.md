# Design

## Context

Ver `proposal.md` para la motivación. Estado actual relevante:

- `lib/core/calculos/calculos_ruta.dart` ya contiene un detector de movimiento
  privado (`_DetectorMovimiento`, ventana de 12 s) que evita sumar distancia
  con la persona parada, y usa velocidad reportada + derivada por ventana
  (10–15 s) para la velocidad máxima fiable. Los cálculos de ruta son funciones
  puras testeables, y eso debe seguir siendo así.
- `GrabacionController.pauser()` cancela temporizador y suscripción GPS,
  cierra el tramo de tiempo activo (`_cerrarTramo`) y persiste borrador; al
  reanudar abre segmento nuevo con calentamiento de 5 s. La pausa automática
  no puede reutilizar ese camino tal cual: necesita seguir escuchando.
- La notificación (`notificacion_ruta.dart` + `RutaForegroundService.kt`)
  recibe solo un booleano `pausado`; sus textos se construyen en Kotlin y el
  wake lock se libera cuando `pausado == true`.
- La suscripción GPS se crea con un `PerfilGps` (Ahorro 5 s/10 m, Equilibrada
  2 s/3 m, Máxima 1 s/1 m) y puede recrearse con otro perfil.
- Las sesiones guardan `duracionActiva` e `inicio`/`fin` además de los puntos
  segmentados; el formato JSON no debe cambiar para dar cabida a esta
  funcionalidad.

## Goals / Non-Goals

**Goals:**

- Detector puro y testeable que clasifique el movimiento en vivo y emita
  transiciones, sin lógica en widgets ni en el servicio Android.
- Pausa automática reversible desde pantalla y notificación, con reanudación
  automática solo ante movimiento plausible y override manual sin pelea.
- Coste de batería contenido durante la pausa automática (nada de GPS a 1 Hz
  toda la noche) y textos honestos sobre la limitación en Bicicleta/Otras.

**Non-Goals:**

- Distinguir un coche de una bicicleta por velocidad o heurísticas de
  constancia/rectitud.
- Reinterpretar sesiones ya guardadas.
- Exponer los umbrales temporales como preferencia de usuario.

## Decisions

### 1. Detector puro en `lib/core/calculos`, clasificación por ventanas

Se extrae y amplía el detector privado a una pieza pública y pura (p. ej.
`DetectorActuacionGrabacion`) que recibe puntos GPS y la actividad, y clasifica
cada ventana como movimiento plausible, inmovilidad, velocidad imposible
sostenida o desconocido (precisión inaceptable o sin datos suficientes). Reutiliza
los criterios ya validados: velocidad reportada cuando existe combinada con la
derivada por ventana de 10–15 s, mínimo de movimiento de 0,6 m/s y máximo
plausible de la actividad (`Actividad.velocidadMaximaPlausible`). La velocidad
imposible se decide sobre la derivada sostenida de la ventana (no sobre el
mínimo con la reportada, que una velocidad reportada ~0 dejaría siempre en
plausible), y la inmovilidad con reportada baja se confirma con la derivada
reciente de ~3 s; ambas cosas se calibraron contra el emulador, cuyo GPS
reporta velocidad ≈ 0 en continuo.

Las constantes iniciales de histéresis (a calibrar con tests contra los
escenarios existentes, en especial caminar sostenido a 0,8 m/s) son:

| Constante | Valor inicial | Significado |
|---|---|---|
| Parar | 60 s sin movimiento válido | Entrar en pausa automática / emitir aviso |
| Sospecha | 30 s de velocidad imposible sostenida | Descartar desde el inicio de la ventana |
| Reanudar | 10 s de movimiento plausible sostenido | Salir de la pausa automática |

Alternativa descartada: lógica de detección dentro de `GrabacionController`.
El controlador ya mezcla estado, persistencia y plataforma; meter ahí la
clasificación la haría no testeable sin fakes de temporizador, contra la regla
del proyecto de cálculos puros.

### 2. Pausa automática como estado propio del controlador, con escucha degradada

Se añade un estado distinguible de la pausa manual (nuevo valor en
`EstadoGrabacion` o flag equivalente tipado) y estas reglas:

- Al entrar: se cierra el tramo de tiempo en la fecha de inicio de la ventana
  (último movimiento válido, o inicio de la sospecha), **sin** cancelar la
  suscripción; esta se recrea con el intervalo y filtro de distancia de
  `PerfilGps.ahorro` pero con precisión alta pedida al sistema, para que los
  puntos de detección de la reanudación no queden fuera del umbral del perfil
  elegido. El borrador se guarda
  sin el búfer tentativo.
- Durante la pausa, los puntos plausibles se guardan en un búfer en memoria,
  no en `_puntos`. Al confirmarse la reanudación tras 10 s plausibles, el
  búfer entra como segmento nuevo (`_segmentoActual++`) sin pasar por el
  calentamiento de 5 s, porque esos segundos ya son la confirmación sostenida;
  los puntos posteriores continúan el segmento con el perfil GPS elegido,
  recreando la suscripción.
- Si la ventana confirmada es de velocidad imposible, el búfer se descarta y
  se permanece en pausa automática.
- Reanudar manualmente desde pausa automática restaura el perfil elegido,
  abre segmento nuevo y activa una inhibición: no habrá nueva pausa automática
  hasta que el detector observe movimiento plausible y después otra parada
  sostenida. Reanudar automáticamente no usa el camino público `reanudar()`
  (sin nueva petición de permisos: la sesión ya los tiene concedidos).

Alternativa descartada: reusar `pausar()` cancelando la suscripción. Hace
imposible la reanudación automática y obligaría a pulsar Reanudar al volver a
moverse, que es justo el olvido que se quiere cubrir.

### 3. Descarte de la sospecha en vivo por truncado y replay

Los puntos de la ventana de sospecha ya entraron en `_puntos` antes de
confirmarse (30 s). Al confirmarse se truncan hasta el inicio de la ventana,
se reconstruye `AcumuladorRuta` por replay (patrón ya usado en
`recuperarBorrador`) y el siguiente autoguardado de borrador persiste la
versión truncada. No se añaden puntos marcados ni campos nuevos al JSON.

Consecuencia aceptada: si el proceso muere dentro de la ventana de sospecha,
el borrador recuperado puede contener unos segundos de puntos imposibles;
`calcularEstadisticas` ya descarta segmentos imposibles para la distancia, así
que el daño queda acotado a la traza recuperada de esa ventana.

### 4. Notificación con estado explícito en vez de booleano

`ServicioNotificacionRuta.actualizar` pasa de `pausado: bool` a un estado
(`grabando`, `pausaManual`, `pausaAutomatica`, `avisoSinMovimiento` /
`avisoVelocidadImposible`); Dart envía el estado por el canal existente y
Kotlin construye título, cuerpo y acciones en español como hasta ahora. En
pausa automática las acciones son Reanudar y Finalizar; en aviso, Pausar y
Finalizar. El wake lock se libera en pausa automática igual que en pausa
manual (la escucha en perfil Ahorro no debe mantener despierta la CPU toda la
noche); el servicio en primer plano y `LocationManager` siguen entregando
puntos sin lock sostenido.

Solo se notifica al cambiar de estado, nunca por segundo: el temporizador de
1 s del controlador evalúa el detector, pero el canal con Kotlin se invoca en
las transiciones.

Alternativa descartada: notificación emergente (`heads-up`) en modo Avisar.
Sonaría en mitad de una actividad y en el coche no se vería igualmente; el
aviso pasivo en la notificación persistente y la banda en pantalla bastan.

### 5. Preferencia tipada en el patrón de Ajustes existente

Nuevo modelo en `lib/core/models` (análogo a `PerfilGps`: clave, etiqueta,
descripción y `desdeClave` tolerante con defecto Automático), persistido en
`Ajustes` con clave `config.grabacion.modo`. `GrabacionController` lo recibe
por callback inyectado igual que el perfil GPS y lo captura en `iniciar()`;
cambiarlo grabando no afecta a la sesión. Un borrador recuperado no guarda el
modo en disco: al recuperarlo se aplica el ajuste vigente, porque la sesión
recuperada nace en pausa y aún no está grabando.

### 6. Modo Avisar reutiliza el detector sin actuar

En modo Avisar el mismo detector se evalúa en vivo, pero sus transiciones solo
actualizan el estado de notificación y una banda informativa en la pantalla de
grabación; no hay búfer, truncado, cambio de perfil ni recorte al finalizar
(más allá de los filtros por punto ya existentes).

## Risks / Trade-offs

- [Falsa pausa en senderismo técnico o paradas lentas] → umbrales de histéresis
  conservadores y mínimo de movimiento ya calibrado (0,8 m/s sostenido cuenta
  como movimiento); la reanudación automática limita el daño a la ventana de
  confirmación, cuyos puntos se conservan en el búfer.
- [Actividad mal elegida: grabar en bici con «Correr»] → en Automático la
  velocidad de bicicleta se trata como imposible y se descarta; el texto de
  Ajustes y la posibilidad de elegir «No hacer nada» son la salida, además de
  que la actividad se ve en pantalla y en la notificación.
- [Túneles e interior sin señal] → sin puntos válidos también se entra en
  pausa automática; al salir, la reanudación plausible abre segmento nuevo, lo
  que además evita la recta entre extremos del hueco sin señal.
- [Entrega de puntos con la CPU dormida en pausa automática larga] → se
  degrada a perfil Ahorro y se libera el wake lock; puede haber retraso en
  detectar la reanudación en dispositivos con optimización agresiva, ya
  cubierto en parte por la sección de batería de Ajustes.
- [Reanudación en coche con actividad Bicicleta u Otras] → limitación asumida
  y documentada en la propuesta y en los textos; no se promete detección.

## Migration Plan

- Sin migración de datos: la preferencia nueva nace con defecto Automático si
  no existe clave guardada, y el JSON de sesión no cambia.
- Rollback: revertir el change devuelve el comportamiento anterior; la clave
  `config.grabacion.modo` guardada queda ignorada por versiones anteriores.
- Verificación: `npm run verify` (analyze + test + format) y comprobación
  manual en dispositivo de pausa/reanudación automática y de las acciones de
  la notificación con pantalla apagada.

## Open Questions

- Valores finales de las tres constantes de histéresis tras calibrar con
  rutas reales: los valores de la tabla son el punto de partida para los
  tests del detector y pueden ajustarse sin cambiar specs ni tarea alguna.
- Textos exactos de título/cuerpo de cada estado en Kotlin: se redactan al
  implementar siguiendo el estilo de los actuales; no afectan al contrato.
