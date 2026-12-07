import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/actividad_visual.dart';
import '../../../core/models/actividad.dart';
import '../../../core/models/estadisticas_ruta.dart';
import '../../../core/models/sesion.dart';
import '../../../core/utilidades/formato.dart';
import '../../compartir/ui/compartir_controller.dart';
import '../../exportacion/ui/acciones_exportacion.dart';
import '../../exportacion/ui/exportacion_controller.dart';
import 'historial_controller.dart';
import 'sesion_detalle_pantalla.dart';

class HistorialPantalla extends StatelessWidget {
  const HistorialPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    final historial = context.watch<HistorialController>();
    return switch (historial.estado) {
      EstadoHistorial.cargando => const Center(
        child: CircularProgressIndicator(),
      ),
      EstadoHistorial.error => _ErrorHistorial(
        mensaje: historial.error ?? 'No se pudo leer el historial.',
        onReintentar: historial.cargar,
      ),
      EstadoHistorial.vacio => const _HistorialVacio(),
      EstadoHistorial.datos => _ListaHistorial(historial: historial),
    };
  }
}

class _ListaHistorial extends StatelessWidget {
  const _ListaHistorial({required this.historial});

  final HistorialController historial;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final exportacion = context.watch<ExportacionController>();
    final compartir = context.watch<CompartirController>();
    final sesiones = historial.sesionesFiltradas;
    final pendientes = historial.sesionesPendientes.length;
    return RefreshIndicator(
      onRefresh: historial.cargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tema.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Resumen(
                    etiqueta: 'Rutas',
                    valor: '${sesiones.length}',
                  ),
                ),
                Expanded(
                  child: _Resumen(
                    etiqueta: 'Distancia',
                    valor: formatearDistanciaCorta(
                      historial.distanciaTotalMetros,
                    ),
                  ),
                ),
                Expanded(
                  child: _Resumen(
                    etiqueta: 'Tiempo',
                    valor: formatearDuracion(historial.duracionTotal),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Todas'),
                selected: historial.filtro == null,
                onSelected: (_) => historial.cambiarFiltro(null),
              ),
              for (final actividad in Actividad.values)
                ChoiceChip(
                  avatar: Icon(actividad.icono, size: 18),
                  label: Text(actividad.etiqueta),
                  selected: historial.filtro == actividad,
                  onSelected: (_) => historial.cambiarFiltro(actividad),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (sesiones.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: exportacion.exportando || pendientes == 0
                    ? null
                    : () => _exportarPendientes(context, historial),
                icon: exportacion.exportando
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.file_download_outlined),
                label: Text(
                  pendientes == 0
                      ? 'Todo exportado'
                      : 'Exportar pendientes ($pendientes)',
                ),
              ),
            ),
          const SizedBox(height: 8),
          if (sesiones.isEmpty)
            _FiltroVacio(actividad: historial.filtro)
          else
            for (final sesion in sesiones) ...[
              _TarjetaSesion(
                sesion: sesion,
                estadisticas: historial.estadisticas(sesion),
                compartir: compartir,
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          valor,
          style: tema.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          etiqueta,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.onSecondaryContainer,
          ),
        ),
      ],
    );
  }
}

class _TarjetaSesion extends StatelessWidget {
  const _TarjetaSesion({
    required this.sesion,
    required this.estadisticas,
    required this.compartir,
  });

  final Sesion sesion;
  final EstadisticasRuta estadisticas;
  final CompartirController compartir;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = sesion.actividad.color(context);
    final formatearMedia = sesion.actividad.usaRitmo
        ? formatearRitmo
        : formatearVelocidad;
    final compartiendo = compartir.compartiendoSesion(sesion.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SesionDetallePantalla(sesion: sesion),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(sesion.actividad.icono, color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sesion.actividad.etiqueta,
                            style: tema.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            formatearFechaHora(sesion.inicio),
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: tema.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            children: [
                              _Dato(
                                valor: formatearDistanciaCorta(
                                  estadisticas.distanciaMetros,
                                ),
                              ),
                              _Dato(
                                valor: formatearDuracion(sesion.duracionActiva),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            children: [
                              _Dato(
                                valor:
                                    'Media total ${formatearMedia(estadisticas.velocidadMediaTotal)}',
                              ),
                              _Dato(
                                valor:
                                    'En movimiento ${formatearMedia(estadisticas.velocidadMediaMovimiento)}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (sesion.exportada)
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Tooltip(
                          message: 'Exportada a disco',
                          child: Icon(
                            Icons.check_circle,
                            size: 18,
                            color: tema.colorScheme.primary,
                            semanticLabel: 'Exportada a disco',
                          ),
                        ),
                      ),
                    Icon(
                      Icons.chevron_right,
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              tooltip: 'Compartir ruta',
              onPressed: compartir.compartiendo
                  ? null
                  : () => _compartirSesion(context, sesion),
              icon: compartiendo
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.share_outlined),
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltroVacio extends StatelessWidget {
  const _FiltroVacio({required this.actividad});

  final Actividad? actividad;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final nombre = actividad?.etiqueta ?? 'esta actividad';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.filter_alt_off_outlined,
              size: 40,
              color: tema.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              'No hay rutas de $nombre',
              style: tema.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () =>
                  context.read<HistorialController>().cambiarFiltro(null),
              child: const Text('Ver todas'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.valor});

  final String valor;

  @override
  Widget build(BuildContext context) {
    return Text(
      valor,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(fontWeight: FontWeight.w500),
    );
  }
}

class _HistorialVacio extends StatelessWidget {
  const _HistorialVacio();

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.route_outlined,
              size: 64,
              color: tema.colorScheme.tertiary,
            ),
            const SizedBox(height: 16),
            Text(
              'Todavía no hay rutas',
              style: tema.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Pulsa Grabar para registrar tu primera ruta. Aparecerá aquí al '
              'terminar.',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorHistorial extends StatelessWidget {
  const _ErrorHistorial({required this.mensaje, required this.onReintentar});

  final String mensaje;
  final Future<void> Function() onReintentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onReintentar,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _exportarPendientes(
  BuildContext context,
  HistorialController historial,
) async {
  if (historial.sesionesPendientes.isEmpty) return;
  final disponible = await asegurarDirectorioExportacion(context);
  if (!disponible || !context.mounted) return;
  final exportacion = context.read<ExportacionController>();
  final sesiones = historial.sesionesPendientes;
  if (sesiones.isEmpty) return;
  final resultado = await exportacion.exportar(sesiones);
  if (!context.mounted) return;
  final guardado = await historial.actualizarExportadas(
    intentadas: {for (final sesion in sesiones) sesion.id},
    correctas: resultado?.sesionesExportadas ?? const <String>{},
  );
  if (!context.mounted) return;
  if (resultado != null && !guardado) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No se pudo guardar el estado de exportación.'),
      ),
    );
  }
  mostrarResultadoExportacion(context, resultado, exportacion.error);
}

Future<void> _compartirSesion(BuildContext context, Sesion sesion) async {
  final compartir = context.read<CompartirController>();
  final exito = await compartir.compartir(sesion);
  if (!context.mounted || exito) return;
  final mensaje = compartir.error ?? 'No se pudo compartir la ruta.';
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  compartir.limpiarError();
}
