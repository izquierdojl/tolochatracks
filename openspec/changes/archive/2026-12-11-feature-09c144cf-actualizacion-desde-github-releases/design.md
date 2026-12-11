# Design

## Context

Ver `proposal.md` (motivación) y las specs de este change (comportamiento observable).
Restricciones del estado actual que determinan el diseño:

- El flujo de release ya publica en cada `vX.Y.Z` el asset `tolochatracks.apk` con nombre
  estable y su `tolochatracks.apk.sha256`, firmado con el keystore de siempre; además la
  API pública de GitHub devuelve por asset `size` y `digest` (`sha256:...`) — verificado
  contra la release `v0.10.1` al explorar.
- No hay paquete `http` en `pubspec.yaml` y ninguna pantalla habla con nada que no sean
  las teselas del mapa elegido. Los servicios de plataforma viven tras interfaces en
  `lib/core/servicios/` (p. ej. `bateria.dart`, `compartir.dart`) con fakes en tests.
- `MainActivity.kt` ya sigue el patrón canal Dart + `Intent` en Kotlin para compartir
  (con `FileProvider`) y para la exención de batería; `file_paths.xml` solo expone la
  ruta `cache/compartir/`.
- `package_info_plus` ya aporta la versión instalada (Acerca de la muestra).
- La constitución (`AGENTS.md` §4/§5) solo permitía hasta hoy hablar con el proveedor
  de teselas y cerraba la lista de permisos; este change necesita dos enmiendas
  explícitas, recogidas como tarea.

## Goals / Non-Goals

**Goals:**

- Comprobar la última release estable con una única petición pequeña, tanto al abrir la
  app (limitada) como a demanda, sin bloquear el arranque ni la grabación.
- Descargar el APK dentro de la app con progreso, cancelación y verificación de
  integridad, y entregarlo al instalador del sistema sin pasar por el navegador.
- Mantener la app totalmente usable sin red y sin esta capacidad (grabación, historial,
  estadísticas y exportación intactos si GitHub no responde).

**Non-Goals:**

- Instalación desatendida, pre-descarga automática o comprobaciones con la app cerrada
  (ver «Fuera de alcance» de la propuesta).
- Reanudar descargas interrumpidas ni descargar en segundo plano con la app en pausa.
- Mostrar notas de la release más allá de versión y tamaño (el `body` de la release no
  se renderiza en esta versión).

## Decisions

### 1. Fuente de datos: API pública de GitHub, un solo GET

`GET https://api.github.com/repos/izquierdojl/tolochatracks/releases/latest` sin token,
con cabecera `User-Agent: TolochaTracks` (la API la exige). De la respuesta se usan
`tag_name` y el asset `tolochatracks.apk` (`browser_download_url`, `size`, `digest`).
`/releases/latest` excluye por construcción pre-releases y borradores, que es justo el
canal deseado.

*Alternativas descartadas:* descargar `releases/latest/download/tolochatracks.apk`
directamente (no da versión, tamaño ni digest en la misma petición, y la descarga sería
opaca); token autenticado (secretos en el APK, innecesario: el límite sin token de
60 peticiones/hora por IP sobra con una comprobación diaria por dispositivo).

### 2. Servicio inyectable sobre `dart:io`, sin paquete `http`

Interfaz `ServicioActualizaciones` en `lib/core/servicios/actualizaciones.dart` con dos
operaciones: obtener la última release y descargar el APK a un `File` informando del
progreso por bytes. La implementación usa `HttpClient` (sigue redirecciones por defecto,
necesario para el enlace de descarga de GitHub) y escribe en
`getTemporaryDirectory()/actualizacion/`, igual que `compartir.dart` organiza su
temporal en `cache/compartir/`. Los tests usan un fake de la interfaz con JSON de
fixture, sin red ni `HttpClient` real.

*Alternativa descartada:* el paquete `http` (una dependencia más para lo que `dart:io`
ya cubre tras la interfaz; el patrón del repo es envolver plataforma tras interfaces).

### 3. Modelo y comparación de versiones como funciones puras

Un modelo inmutable en `lib/core/models/version_release.dart` con el parseo tolerante
del JSON (tag, url, tamaño, digest; cualquier campo ausente o mal formado → resultado
nulo) y la comparación de la tripleta `X.Y.Z` (se ignora el `+build` de
`PackageInfo.version` y la `v` inicial de la etiqueta). Todo ello es unit-testeable sin
plataforma, como los cálculos de ruta.

### 4. sha256 calculado en Dart durante la descarga (`crypto`)

Se añade el paquete `crypto` (oficial del equipo de Dart) y el digest se calcula
alimentando el mismo stream que escribe el archivo — sin releer ~53 MB al terminar. Se
compara contra el `digest` del asset (`sha256:<hex>`) de la misma respuesta. Si el digest
viniera ausente, se trata como no verificable: se borra la descarga y no se abre el
instalador (falla seguro).

*Alternativa descartada:* calcular el hash en Kotlin con `MessageDigest` dentro del canal
de instalación — duplica la lógica fuera de Dart, no es testeable con los fakes actuales
y no aporta nada: el instalador de Android ya rechaza APKs firmados con otra clave, el
hash protege de la descarga corrupta o manipulada en tránsito.

### 5. Controlador de la feature con estado observable

`ActualizacionesController` (`ChangeNotifier`, `lib/features/actualizaciones/ui/`),
registrado en el `MultiProvider` de `main.dart` como el resto. Recibe el servicio de red,
el servicio de instalador, la versión instalada (resuelta una vez en `main` desde
`PackageInfo`) y el `ConfiguracionController`. Estados: sin comprobar, comprobando
(solo manual), al día, actualización disponible (con su `VersionRelease`), descargando
(bytes/total), y error ya traducido a mensaje en español para la UI. La UI no conoce
GitHub ni Kotlin: solo observa estados y llama a `comprobarAlAbrir()`,
`comprobarManual()`, `descartarAhora()`, `descartarVersion()`, `actualizar()` y
`cancelarDescarga()`.

### 6. Throttle, descarte y preferencia en `ConfiguracionRepositorio`

Tres claves nuevas siguiendo el patrón tolerante existente (valor ausente o inválido →
defecto, sin romper el arranque):

- `config.actualizaciones.auto` (bool, defecto `true`) — expone el interruptor de Ajustes.
- `config.actualizaciones.ultima` (int, millis epoch) — última comprobación **con
  respuesta recibida** (también manual): si la petición falla por red no se sella la
  fecha, para reintentarlo en el siguiente arranque en frío.
- `config.actualizaciones.descartada` (String) — etiqueta `vX.Y.Z` cuyo aviso se suprimió
  con «No avisar de esta versión».

El throttle automático es «han pasado ≥24 h desde `ultima`». «Ahora no» no persiste
nada: solo oculta el aviso en la sesión actual del controlador.

### 7. Comprobación al abrir sin bloquear el arranque

En `main()`, tras `configuracion.cargar()`, se lanza `comprobarAlAbrir()` **sin await**
(fire-and-forget con captura de errores): el arranque no espera a la red. El resultado
llega por el controlador y el banner aparece cuando la UI lo observe.

### 8. Banner en el shell, diferido durante la grabación

La pantalla principal (`ShellPantalla`) muestra el aviso como banner no modal sobre el
contenido cuando el controlador tiene una versión disponible no descartada **y** no hay
sesión activa. La visibilidad se calcula en el shell observando también al
`GrabacionController`: grabando o pausada → banner oculto; al finalizar la sesión,
`notifyListeners` lo hace aparecer sin tocar código de grabación. El diálogo de descarga
(progreso + cancelar) solo lo abre la pulsación de «Actualizar», nunca en solitario.

### 9. Instalador del sistema vía nuevo canal, siguiendo `compartirArchivo`

Interfaz `ServicioInstalador` en `lib/core/servicios/instalador.dart` sobre el canal
`com.izquierdojl.tolochatracks/actualizacion`, con tres operaciones en `MainActivity.kt`:

- `puedeInstalar()` → `packageManager.canRequestPackageInstalls()`.
- `pedirPermisoInstalacion()` → `Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES)`
  con la URI del paquete (equivalente al patrón de `pedirExencionBateria`).
- `abrirInstalador(ruta)` → `FileProvider.getUriForFile` + `ACTION_VIEW` con MIME
  `application/vnd.android.package-archive` y `FLAG_GRANT_READ_URI_PERMISSION`, sin
  chooser (a diferencia de compartir, aquí el destino es único).

Cambios nativos asociados: permiso `REQUEST_INSTALL_PACKAGES` en el manifest y una
segunda ruta en `file_paths.xml`:
`<cache-path name="actualizacion" path="actualizacion/" />`. Si el permiso falta, el
controlador ofrece primero la pantalla de ajustes de Android y reintento al volver
(refrescando `puedeInstalar()`, como hace la sección Batería con su estado).

### 10. Enmiendas a la constitución y a los textos de Privacidad

`AGENTS.md`: §4 pasa a enumerar dos únicos destinos externos (teselas del mapa elegido
y, solo al abrir la app y como mucho una vez al día si no se desactiva, la API pública
de GitHub para consultar la última versión, sin datos personales ni envíos en segundo
plano); §5 añade `REQUEST_INSTALL_PACKAGES` con su motivo; §12 deja de listar la
capacidad como «siguiente paso». Se actualizan los textos de la tarjeta de Privacidad de
Acerca de y de «Tus rutas se quedan en tu móvil» en Ajustes con la misma redacción
honesta.

## Risks / Trade-offs

- **[Límite de 60 peticiones/hora por IP de la API sin token, con IP compartidas (NAT
  móvil)]** → Mitigación: una petición al día por dispositivo en automático + manuales
  del usuario; un fallo por límite se trata como «sin respuesta» silencioso y se reintenta
  en el siguiente arranque.
- **[La descarga se pausa si el sistema congela el proceso con la app en segundo plano]**
  → Se acepta en esta versión: la descarga está ligada al diálogo en primer plano;
  cancelar o perder la red borra el parcial y se puede reintentar. Sin servicio en
  segundo plano para este caso (fuera de alcance).
- **[Fabricantes agresivos con ajustes de instalación distintos]** → El flujo usa los
  `Intent` estándar de Android (los mismos que la exención de batería, ya probada ahí);
  la tarea de verificación manual en emulador y, si es posible, un dispositivo real
  forma parte del change antes de darlo por terminado.
- **[El `digest` desaparece de la respuesta en el futuro]** → Falla seguro: sin digest no
  hay instalación; el asset `.sha256` ya publicado queda como vía de rescate futura sin
  cambiar la spec.
- **[Gasto de datos (~53 MB) sin que el usuario lo espere]** → La descarga solo arranca
  tras «Actualizar», y el banner/diálogo anuncia el tamaño antes de empezar.
- **[Doble toque o reentrada (banner + Acerca de)]** → El controlador ignora
  `actualizar()`/`comprobarManual()` si ya hay una operación en curso; el diálogo es el
  único punto de entrada a la descarga.

## Migration Plan

- Sin migración de datos: las claves nuevas de `SharedPreferences` son tolerantes
  (defecto activado, sin fecha, sin versión descartada) y las sesiones JSON no se tocan.
- La capacidad llega con la release que dispare el merge a `dev` (flujo §8); las
  instalaciones anteriores simplemente no ofrecerán el aviso hasta actualizar a esa
  versión, que es exactamente el comportamiento buscado (el aviso solo puede mostrarse
  cuando el código que lo muestra ya está instalado).
- Rollback: revertir el change; las claves nuevas quedarían huérfanas en
  `SharedPreferences` sin efecto, y GitHub Releases no se ve afectado.
