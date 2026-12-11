import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utilidades/formato.dart';
import 'actualizaciones_controller.dart';
import 'dialogo_descarga.dart';

class AvisoActualizacion extends StatelessWidget {
  const AvisoActualizacion({super.key, required this.sesionActiva});

  final bool sesionActiva;

  @override
  Widget build(BuildContext context) {
    if (sesionActiva) return const SizedBox.shrink();
    final controlador = context.watch<ActualizacionesController>();
    if (!controlador.avisoVisible) return const SizedBox.shrink();
    final release = controlador.actualizacionDisponible!;
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      color: tema.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.system_update, color: tema.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Nueva versión disponible',
                    style: tema.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'TolochaTracks ${release.etiqueta} está disponible. '
              'La descarga ocupará unos '
              '${formatearTamanoArchivo(release.tamanoBytes)}.',
              style: tema.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => mostrarDialogoActualizacion(context),
                  icon: const Icon(Icons.download),
                  label: const Text('Actualizar'),
                ),
                TextButton(
                  onPressed: controlador.descartarAhora,
                  child: const Text('Ahora no'),
                ),
                TextButton(
                  onPressed: controlador.descartarVersion,
                  child: const Text('No avisar de esta versión'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
