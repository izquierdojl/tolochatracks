# Tasks

## 1. Barra de navegación en el shell

- [x] 1.1 Sustituir `drawer` por `bottomNavigationBar: NavigationBar` con los tres `NavigationDestination` de `SeccionApp` (iconos y etiquetas actuales) en `shell_pantalla.dart`
- [x] 1.2 Retirar el botón de menú de la AppBar; `CabeceraTolocha` queda como título directo
- [x] 1.3 Eliminar `lib/app/shell/menu_lateral.dart` si queda sin referencias y retirar su tema del change de tema si aplica

## 2. Indicador de grabación

- [x] 2.1 Mostrar un indicador (insignia o punto) en el destino Grabar cuando el `GrabacionController` esté en iniciando/grabando/pausado/pausa automática/guardando, reutilizando la observación ya existente en el shell
- [x] 2.2 Añadir etiqueta semántica al indicador («grabación en curso») sin duplicar la etiqueta del destino

## 3. Verificación

- [x] 3.1 Actualizar widget tests que navegaban vía drawer para usar la barra inferior, sin debilitar aserciones
- [x] 3.2 `npm run verify` en verde (analyze + tests + formato)
- [ ] 3.3 Comprobación manual: cambiar entre las tres secciones conserva el estado de cada pantalla (IndexedStack), y el indicador aparece/desaparece al grabar/finalizar
