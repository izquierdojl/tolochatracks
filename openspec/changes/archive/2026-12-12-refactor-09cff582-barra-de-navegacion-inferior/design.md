# Design

## Context

`ShellPantalla` envuelve un `Scaffold` con `AppBar(CabeceraTolocha)`, `drawer: MenuLateral` y cuerpo con `IndexedStack` sobre `SeccionApp.values`, instanciando cada pantalla solo tras su primera visita. El shell ya escucha `GrabacionController` para ocultar el aviso de actualización durante la grabación, así que el estado «hay sesión en curso» ya está disponible en esta capa sin nuevas suscripciones.

## Goals / Non-Goals

**Goals:**

- Los tres destinos visibles siempre, a un toque, con el activo indicado según Material 3.
- Señalizar en el destino Grabar que hay una grabación en curso, sin abrir esa pantalla.
- Cero cambios de comportamiento: mismo `IndexedStack`, mismo `ShellController`, mismas pantallas.

**Non-Goals:**

- Rail adaptativo, FAB central o destinos adicionales.
- Animación de pulso en el indicador (eso es del change de acabado, si procede en la barra).

## Decisions

- **`NavigationBar` inferior con `NavigationDestination`s** etiquetados (Grabar/Historial/Ajustes): es el patrón que prescribe M3 para 3 destinos en compacto. Alternativa descartada: mantener el drawer pulido (sigue escondiendo el destino activo).
- **Indicador con `Badge`/`NavigationDestination.icon` condicional**: el shell ya observa `GrabacionController` (estados iniciando/grabando/pausado/guardando y pausa automática); se muestra un punto junto al icono de Grabar, sin texto, para no competir con la etiqueta. Si `Badge` no estuviera disponible en `material_ui`, un contenedor circular pequeño cumple lo mismo.
- **La AppBar conserva `CabeceraTolocha` como título** y pierde el botón hamburguesa implícito del drawer; no se añade título de sección (la barra inferior ya lo indica).
- **Se elimina `menu_lateral.dart`** si ningún otro código lo usa, para no dejar código muerto.

## Risks / Trade-offs

- La barra inferior resta ~80 dp verticales al contenido, en especial durante la grabación → se asume y se compensa con el change de controles fijos; las demás pantallas ya hacen scroll.
- Tests que abrían el drawer para navegar → se actualizan a tocar el destino de la barra; el riesgo es de buscadores, no de comportamiento.
- En pantallas muy estrechas, «Configuración» no, pero «Ajustes» (la etiqueta real) cabe sin truncar en tres destinos.
