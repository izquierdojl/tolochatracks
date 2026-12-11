import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../features/actualizaciones/ui/aviso_actualizacion.dart';
import '../../features/configuracion/ui/configuracion_pantalla.dart';
import '../../features/grabacion/ui/grabacion_controller.dart';
import '../../features/grabacion/ui/grabacion_pantalla.dart';
import '../../features/sesiones/ui/historial_pantalla.dart';
import 'cabecera_tolocha.dart';
import 'menu_lateral.dart';
import 'seccion_app.dart';
import 'shell_controller.dart';

class ShellPantalla extends StatefulWidget {
  const ShellPantalla({super.key});

  @override
  State<ShellPantalla> createState() => _ShellPantallaState();
}

class _ShellPantallaState extends State<ShellPantalla> {
  late final ShellController _shell;

  @override
  void initState() {
    super.initState();
    _shell = ShellController();
  }

  @override
  void dispose() {
    _shell.dispose();
    super.dispose();
  }

  void _seleccionar(SeccionApp seccion) {
    _shell.irA(seccion);
    Navigator.of(context).pop();
  }

  Widget _construir(SeccionApp seccion) => switch (seccion) {
    SeccionApp.grabar => const GrabacionPantalla(),
    SeccionApp.historial => const HistorialPantalla(),
    SeccionApp.configuracion => const ConfiguracionPantalla(),
  };

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _shell,
      child: Consumer<ShellController>(
        builder: (context, shell, _) => Scaffold(
          appBar: AppBar(title: const CabeceraTolocha()),
          drawer: MenuLateral(
            seccion: shell.seccion,
            onSeleccionar: _seleccionar,
          ),
          body: Column(
            children: [
              Consumer<GrabacionController>(
                builder: (context, grabacion, _) => AvisoActualizacion(
                  sesionActiva:
                      grabacion.estado == EstadoGrabacion.iniciando ||
                      grabacion.estado == EstadoGrabacion.grabando ||
                      grabacion.estado == EstadoGrabacion.pausado ||
                      grabacion.estado == EstadoGrabacion.guardando,
                ),
              ),
              Expanded(
                child: IndexedStack(
                  index: SeccionApp.values.indexOf(shell.seccion),
                  children: [
                    for (final seccion in SeccionApp.values)
                      if (shell.visitada(seccion))
                        _construir(seccion)
                      else
                        const SizedBox.shrink(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
