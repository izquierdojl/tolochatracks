import 'package:material_ui/material_ui.dart';

import '../../../core/models/sincronizacion.dart';
import 'sincronizacion_controller.dart';

extension EstadoSincronizacionVisual on EstadoSincronizacion {
  String get texto => switch (this) {
    EstadoSincronizacion.sincronizada => 'Sincronizada con el servidor',
    EstadoSincronizacion.pendiente => 'Pendiente de sincronizar',
    EstadoSincronizacion.rechazada => 'No aceptada por el servidor',
  };

  IconData get icono => switch (this) {
    EstadoSincronizacion.sincronizada => Icons.cloud_done_outlined,
    EstadoSincronizacion.pendiente => Icons.cloud_upload_outlined,
    EstadoSincronizacion.rechazada => Icons.cloud_off_outlined,
  };

  Color color(ColorScheme colores) => switch (this) {
    EstadoSincronizacion.sincronizada => colores.primary,
    EstadoSincronizacion.pendiente => colores.onSurfaceVariant,
    EstadoSincronizacion.rechazada => colores.error,
  };
}

void mostrarResumenSincronizacion(
  ScaffoldMessengerState messenger,
  ResumenSincronizacion resumen,
) {
  final correctas = resumen.correctas == 1
      ? '1 ruta sincronizada'
      : '${resumen.correctas} rutas sincronizadas';
  final fallidas = resumen.fallidas == 0
      ? ''
      : '; ${resumen.fallidas} sin sincronizar';
  final error = resumen.error == null ? '' : ' ${resumen.error}';
  messenger.showSnackBar(SnackBar(content: Text('$correctas$fallidas.$error')));
}
