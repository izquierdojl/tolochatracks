import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utilidades/formato.dart';
import 'actualizaciones_controller.dart';

Future<void> mostrarDialogoActualizacion(BuildContext context) async {
  final controlador = context.read<ActualizacionesController>();
  final enCurso = controlador.actualizar();
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _DialogoDescarga(controlador: controlador),
  );
  await enCurso;
}

class _DialogoDescarga extends StatefulWidget {
  const _DialogoDescarga({required this.controlador});

  final ActualizacionesController controlador;

  @override
  State<_DialogoDescarga> createState() => _DialogoDescargaState();
}

class _DialogoDescargaState extends State<_DialogoDescarga> {
  bool _cerrando = false;

  ActualizacionesController get _controlador => widget.controlador;

  @override
  void initState() {
    super.initState();
    _controlador.addListener(_alCambiar);
  }

  @override
  void dispose() {
    _controlador.removeListener(_alCambiar);
    super.dispose();
  }

  void _alCambiar() {
    if (_cerrando || _controlador.actualizando) return;
    if (_controlador.errorDescarga != null ||
        _controlador.mensajePermiso != null) {
      return;
    }
    _cerrando = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controlador,
      builder: (context, _) {
        final tema = Theme.of(context);
        final error = _controlador.errorDescarga;
        final permiso = _controlador.mensajePermiso;
        final String cuerpo;
        if (error != null) {
          cuerpo = error;
        } else if (permiso != null) {
          cuerpo = permiso;
        } else if (_controlador.progresoTotal > 0) {
          cuerpo =
              'Descargando actualización… '
              '${formatearTamanoArchivo(_controlador.progresoRecibidos)} de '
              '${formatearTamanoArchivo(_controlador.progresoTotal)}';
        } else {
          cuerpo = 'Preparando la descarga…';
        }
        return AlertDialog(
          title: const Text('Actualizar TolochaTracks'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (error == null && permiso == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: LinearProgressIndicator(
                    value: _controlador.progresoFraccion,
                  ),
                ),
              Text(
                cuerpo,
                style: tema.textTheme.bodyMedium?.copyWith(
                  color: error == null ? null : tema.colorScheme.error,
                ),
              ),
            ],
          ),
          actions: [
            if (_controlador.descargando)
              TextButton(
                onPressed: _controlador.cancelarDescarga,
                child: const Text('Cancelar'),
              )
            else
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Entendido'),
              ),
          ],
        );
      },
    );
  }
}
