# Design

## Context

`SelectorActividad` pinta un `Wrap(spacing: 8)` de `ChoiceChip` con avatar de icono de 18 dp por cada valor de `Actividad`. Lo consumen `_Inicio` en grabación (con `habilitado: !bloqueadoPorBorrador`) y la sección «Actividad» de Ajustes. El color por actividad ya existe en `ActividadVisual.color(context)` vía `ColoresRuta`.

## Goals / Non-Goals

**Goals:**

- Objetivos táctiles cómodos (≥48 dp de alto) y lectura de un vistazo con el móvil en la mano.
- Estado seleccionado reconocible también sin color (borde + fondo), y semántica correcta para lectores de pantalla.
- Un solo widget para las dos pantallas, sin API nueva para los consumidores.

**Non-Goals:**

- Rejilla de dos columnas o acordeón: cinco opciones en una fila desplazable bastan.
- Mantener `ChoiceChip` con más padding (alternativa mínima descartada: seguiría pareciendo un filtro, no una elección principal).

## Decisions

- **Fila horizontal con `SingleChildScrollView`** de tarjetas de ancho intrínseco por etiqueta: «Senderismo» y «Bicicleta» no caben a partes iguales en 360 dp sin truncar; el scroll horizontal es el patrón habitual en selectores de actividad de apps deportivas y evita textos cortados.
- **Tarjeta = `InkWell` sobre contenedor** con radio del tema (12–16), icono de actividad sobre la etiqueta; seleccionada: fondo `color.withValues(alpha: 0.16)` + borde 1,5 dp del color de la actividad; no seleccionada: `surfaceContainer` + borde `outlineVariant`. El color sale de `Actividad.color(context)`, nunca literal en el widget.
- **Semántica explícita**: cada tarjeta envuelve su contenido en `Semantics(selected:..., button: true)` o usa un botón material equivalente, de forma que el estado seleccionado se anuncia incluso sin ver el color.
- **Deshabilitado**: con `habilitado: false` las tarjetas no responden y se atenúan con `onSurface` (alpha), igual que hoy hace el chip nulo.

## Risks / Trade-offs

- El scroll horizontal puede ocultar «Otras» a primera vista → se acepta (es la menos frecuente y la fila sugiere desplazamiento); la tarjeta seleccionada por defecto (la de Ajustes) debe quedar visible inicialmente: se desplaza el scroll para mostrarla si hace falta, o queda la primera visible cuando la elegida es la primera. Verificar con la actividad por defecto en «Senderismo».
- Tests que buscaban `ChoiceChip` por etiqueta → migrar a buscar por texto/semántica manteniendo las mismas claves cuando existan.
