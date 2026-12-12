# Tasks

## 1. Sistema en el tema

- [ ] 1.1 Añadir `moss700` y `ochre700` a `Paleta` y usarlos en claro en `ColoresRuta` (`inicio`, `ritmo`, `altitud`); claro y oscuro quedan con ratios ≥3:1 en los pares de gráficos e iconos
- [ ] 1.2 Definir `textTheme` en `AppTheme._construir` (títulos semibold, `labelSmall` con tracking 0,8, color de apoyo donde ya se aplica)
- [ ] 1.3 Definir en el tema: `chipTheme`, `segmentedButtonTheme`, `inputDecorationTheme` (radio 12), `dialogTheme` (radio 24), `snackBarTheme` con forma, `navigationBarTheme` y altura mínima 48 dp en botones principales
- [ ] 1.4 Retirar los `copyWith` de widgets que queden exactamente cubiertos por el tema, sin cambios visuales en esos puntos

## 2. Verificación

- [ ] 2.1 Comprobar con script los ratios de contraste de los pares Paleta/superficie antes y después, y registrar los valores en el PR
- [ ] 2.2 `npm run verify` en verde (analyze + tests + formato)
- [ ] 2.3 Revisión visual en emulador/dispositivo en claro y oscuro: inicio de grabación, grabación en curso, historial, detalle, ajustes y acerca de
