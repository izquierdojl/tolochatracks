# Design

## Context

`AppTheme._construir` genera el `ColorScheme` desde `ochre500` y solo personaliza fondo, dos contenedores de superficie, `CardTheme`, `NavigationDrawerTheme` y un `SnackBarTheme` sin forma. El resto del sistema (tipografía semibold, tracking de etiquetas, `tabularFigures`, radios, formas de diálogo e input) se repite con literales en cada pantalla. La paleta tiene tonos medios claros pensados para oscuro (`moss400/500`, `ochre400`) reutilizados en claro como gráficos e iconos, con contraste medido insuficiente: `moss500` sobre `pine50` = 2,21:1; sobre blanco = 2,44:1 (mínimo 3:1 para gráficos y componentes).

## Goals / Non-Goals

**Goals:**

- Que el tema defina una vez tipografía, formas y componentes, y los widgets dejen de repetir `copyWith`.
- Corregir en claro los pares por debajo de 3:1 sin cambiar la identidad de marca.
- Mantener la paleta y el emblema actuales; el cambio debe ser invisible como "rediseño" y visible como "acabado profesional".

**Non-Goals:**

- Cambiar estructura de pantallas, navegación o widgets (changes siguientes de la ronda).
- Añadir dependencias, color dinámico o más tipografías.

## Decisions

- **Tonos nuevos en `Paleta`, uso solo en claro vía `ColoresRuta`**: `moss700` #5F7238 (5,32:1 sobre blanco, 4,82:1 sobre `pine50`) para `inicio` y `ritmo`; `ochre700` #8A5A24 (5,88:1 / 5,33:1) para `altitud`. En oscuro se conservan `moss400/500` y `ochre400`, ya ≥8:1. Alternativa descartada: oscurecer los tonos existentes, porque cambiaría el aspecto en oscuro y en el SVG de marca. Medido tras implementar (script WCAG): antes, `moss500`/`pine50` = 2,21:1 y `ochre600`/`pine50` = 3,69:1; después, `moss700`/`pine50` = 4,82:1 y `ochre700`/`pine50` = 5,33:1; en oscuro, ruta 10,23:1, fin 8,59:1, velocidad 8,22:1 (sin cambio).
- **Centralizar primero, limpiar después**: se definen `textTheme`, `chipTheme`, `segmentedButtonTheme`, `inputDecorationTheme`, `dialogTheme`, `navigationBarTheme`, botones y `snackBarTheme` con forma en `_construir`; después se retiran solo los `copyWith` exactamente equivalentes, dejando el resto intacto.
- **Radios del tema, no barrido de literales**: tarjetas y banners ya usan 12/16; se fijan por tema los radios de diálogo (24), input (12) y snackbar, y se deja el resto para los changes de pantalla correspondientes.
- **Verificar ratios con script** antes/después sobre los pares Paleta/superficie, y dejar constancia de los valores en el PR.

## Risks / Trade-offs

- Un tema global mal definido afecta a todas las pantallas a la vez → mitigación: `npm run verify` (analyze + tests existentes en verde) y revisión visual claro/oscuro de las cuatro pantallas principales en emulador.
- `labelSmall` con tracking afecta a las etiquetas de ejes de `fl_chart` → se acepta: son texto pequeño de apoyo y el tracking moderado (0,8) ya se usa en cabeceras de sección.
- La limpieza de `copyWith` puede introducir diferencias píxel si un `copyWith` no era equivalente → se retiran solo equivalencias exactas y se revisa el diff pantalla a pantalla.
