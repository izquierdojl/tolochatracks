# Proposal

## Why

Las tres secciones principales (Grabar, Historial, Ajustes) están ocultas tras el menú lateral: cambiar de sección cuesta dos gestos y el destino activo no es visible. La guía de Material 3 recomienda para 3–5 destinos en pantallas compactas una barra de navegación inferior siempre visible, y reserva el cajón para aplicaciones con 5 o más destinos o jerarquías. `material_ui` ya incluye `NavigationBar`, sin dependencias nuevas.

## What Changes

- Sustituir el `NavigationDrawer` y su botón de hamburguesa por una `NavigationBar` inferior con los destinos Grabar (`fiber_manual_record`), Historial (`route`) y Ajustes (`settings`), con indicadores de estado seleccionado de Material 3.
- La AppBar muestra directamente la cabecera de marca (emblema + «TolochaTracks»), sin botón de menú.
- El destino Grabar lleva un indicador visible (punto/insignia) cuando hay una grabación en curso, en pausa o guardando, reutilizando el estado que el shell ya observa para el aviso de actualizaciones; al terminar vuelve a su estado normal.
- Se mantienen intactos `ShellController`, el `IndexedStack` (estado de cada pantalla) y el `AvisoActualizacion` sobre el contenido.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

Ninguna. Las secciones, su contenido y la conservación de estado no cambian; solo cambia el contenedor de navegación, sin requisitos SHALL afectados. El change marca `skip_specs: true`.

## Impact

- Código: `lib/app/shell/shell_pantalla.dart`; se elimina `lib/app/shell/menu_lateral.dart` si queda sin uso. `seccion_app.dart` conserva claves y títulos (se ajustan los iconos si el diseño lo requiere).
- Dependencias: ninguna; `NavigationBar` forma parte de `material_ui` 1.11.1 (verificado en el paquete).
- Tests: se actualizan los buscadores de widget tests que supusieran el drawer (p. ej. llegada a Ajustes), sin cambiar las aserciones de comportamiento.

## Fuera de alcance

- Navigation rail adaptativo en pantallas anchas: la app es solo móvil y tres destinos no lo justifican.
- Librerías de navegación (go_router, etc.) o rutas con nombre: sobredimensionan una app de tres secciones.
- Cambios en el contenido de Grabación, Historial o Ajustes (tienen sus propios changes).
