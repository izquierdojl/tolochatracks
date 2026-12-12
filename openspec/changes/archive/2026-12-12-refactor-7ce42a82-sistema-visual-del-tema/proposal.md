# Proposal

## Why

El aspecto se construye hoy con `copyWith` repetidos en cada widget (peso de fuente, color de apoyo, cifras tabulares), radios de esquina ad-hoc (6/12/16/20) y diálogos con la forma por defecto, mientras que dos tonos de la paleta en tema claro no alcanzan el contraste mínimo para gráficos e iconos (`moss500` ≈ 2,2:1 sobre `pine50`). Centralizar el sistema en el tema hace la consistencia automática y corrige la accesibilidad sin tocar pantallas.

## What Changes

- Definir en `AppTheme` la escala tipográfica (`textTheme`): títulos semibold, etiquetas con tracking y cifras tabulares donde ya se usan.
- Definir temas de componentes en el tema: chips, `SegmentedButton`, inputs con radio 12, diálogos (radio 24), `SnackBar` flotante con forma, `NavigationBar` y botones con altura mínima de 48 dp.
- Añadir a `Paleta` los tonos `moss700` (#5F7238) y `ochre700` (#8A5A24) y usarlos en tema claro para inicio/ritmo y altitud vía `ColoresRuta`; el tema oscuro mantiene los tonos actuales.
- Retirar los `copyWith` redundantes que el tema pase a cubrir, sin cambio visual en esos puntos.

Plataforma afectada: Android (única plataforma de la app).

## Capabilities

### New Capabilities

Ninguna.

### Modified Capabilities

Ninguna. Es una refactorización de presentación sin cambios de comportamiento; por eso el change marca `skip_specs: true`.

## Impact

- Código: `lib/app/theme/app_theme.dart` principalmente; retirada de `copyWith` redundantes en widgets existentes.
- Dependencias: ninguna nueva.
- APIs públicas: ninguna. Los controladores, cálculos y repositorios no cambian.

## Fuera de alcance

- Color dinámico del sistema (Material You): rompería la identidad pine/ochre acordada en `AGENTS.md`.
- Cambios de navegación, pantallas o widgets nuevos: cada uno tiene su propio change en esta ronda.
- Nuevas dependencias de tema o tipografía: Inter ya está empaquetada.
