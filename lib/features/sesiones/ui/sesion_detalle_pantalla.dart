import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/actividad_visual.dart';
import '../../../core/calculos/calculos_ruta.dart';
import '../../../core/models/actividad.dart';
import '../../../core/models/configuracion_parciales.dart';
import '../../../core/models/estadisticas_ruta.dart';
import '../../../core/models/sesion.dart';
import '../../../core/models/sincronizacion.dart';
import '../../../core/utilidades/formato.dart';
import '../../../core/widgets/selector_parciales.dart';
import '../../compartir/ui/compartir_controller.dart';
import '../../configuracion/ui/configuracion_controller.dart';
import '../../exportacion/ui/acciones_exportacion.dart';
import '../../exportacion/ui/exportacion_controller.dart';
import '../../sincronizacion/ui/estado_sincronizacion.dart';
import '../../sincronizacion/ui/sincronizacion_controller.dart';
import 'historial_controller.dart';
import 'widgets/grafico_sesion.dart';
import 'widgets/mapa_ruta.dart';
import 'widgets/tabla_parciales.dart';

class SesionDetallePantalla extends StatefulWidget {
  const SesionDetallePantalla({super.key, required this.sesion});

  final Sesion sesion;

  @override
  State<SesionDetallePantalla> createState() => _SesionDetallePantallaState();
}

class _SesionDetallePantallaState extends State<SesionDetallePantalla> {
  late EstadisticasRuta _estadisticas;
  late ConfiguracionParciales _parciales;
  bool _eliminando = false;
  bool _exportando = false;

  @override
  void initState() {
    super.initState();
    _parciales = context.read<ConfiguracionController>().parciales;
    _estadisticas = _calcularEstadisticas(_parciales);
  }

  Sesion get _sesionActual =>
      context.read<HistorialController>().sesionPorId(widget.sesion.id) ??
      widget.sesion;

  EstadisticasRuta _calcularEstadisticas(ConfiguracionParciales parciales) {
    final sesion = _sesionActual;
    return calcularEstadisticas(
      sesion.puntos,
      duracionActiva: sesion.duracionActiva,
      inicio: sesion.inicio,
      fin: sesion.fin,
      actividad: sesion.actividad,
      parciales: parciales,
    );
  }

  Future<void> _configurarParciales() async {
    final configuracion = context.read<ConfiguracionController>();
    final nueva = await mostrarSelectorParciales(context, actual: _parciales);
    if (!mounted || nueva == null || nueva == _parciales) return;
    setState(() {
      _parciales = nueva;
      _estadisticas = _calcularEstadisticas(nueva);
    });
    try {
      await configuracion.cambiarParciales(nueva);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar la preferencia de parciales.'),
        ),
      );
    }
  }

  Future<void> _cambiarActividad() async {
    final historial = context.read<HistorialController>();
    final sesion = _sesionActual;
    final nueva = await showDialog<Actividad>(
      context: context,
      builder: (context) => _DialogoCambiarActividad(sesion: sesion),
    );
    if (nueva == null || nueva == sesion.actividad || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final cambiada = await historial.cambiarActividad(sesion, nueva);
    if (!mounted) return;
    if (!cambiada) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            historial.error ?? 'No se pudo cambiar la actividad de la ruta.',
          ),
        ),
      );
      return;
    }
    setState(() => _estadisticas = _calcularEstadisticas(_parciales));
    messenger.showSnackBar(
      SnackBar(content: Text('Actividad cambiada a ${nueva.etiqueta}.')),
    );
  }

  Future<void> _exportar() async {
    final disponible = await asegurarDirectorioExportacion(context);
    if (!disponible || !mounted) return;
    setState(() => _exportando = true);
    final exportacion = context.read<ExportacionController>();
    final historial = context.read<HistorialController>();
    final resultado = await exportacion.exportar([_sesionActual]);
    if (!mounted) return;
    setState(() => _exportando = false);
    final guardado = await historial.actualizarExportadas(
      intentadas: {widget.sesion.id},
      correctas: resultado?.sesionesExportadas ?? const <String>{},
    );
    if (!mounted) return;
    if (resultado != null && !guardado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar el estado de exportación.'),
        ),
      );
    }
    mostrarResultadoExportacion(context, resultado, exportacion.error);
  }

  Future<void> _sincronizar(SincronizacionController sincronizacion) async {
    final messenger = ScaffoldMessenger.of(context);
    final resumen = await sincronizacion.sincronizar([_sesionActual]);
    if (!mounted) return;
    final motivo = sincronizacion.motivoDe(_sesionActual);
    mostrarResumenSincronizacion(
      messenger,
      ResumenSincronizacion(
        correctas: resumen.correctas,
        fallidas: resumen.fallidas,
        error: resumen.error ?? motivo,
      ),
    );
  }

  Future<void> _compartir() async {
    final compartir = context.read<CompartirController>();
    final exito = await compartir.compartir(_sesionActual);
    if (!mounted || exito) return;
    final mensaje = compartir.error ?? 'No se pudo compartir la ruta.';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
    compartir.limpiarError();
  }

  Future<void> _eliminar() async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final historial = context.read<HistorialController>();
    final exportacion = context.read<ExportacionController>();
    final configuracion = context.read<ConfiguracionController>();
    final sesion = historial.sesionPorId(widget.sesion.id) ?? widget.sesion;
    final sincronizacion = context.read<SincronizacionController?>();
    final enServidor =
        sincronizacion?.estadoDe(sesion) != null &&
        (sincronizacion?.estadoDe(sesion) ==
                EstadoSincronizacion.sincronizada ||
            sesion.sincronizacion?.idRemoto != null);
    final opciones = await showDialog<_OpcionesEliminacion>(
      context: context,
      builder: (context) => _DialogoEliminarSesion(
        sesion: sesion,
        tieneDirectorio: configuracion.tieneDirectorio,
        nombreDirectorio: configuracion.directorioExportacionNombre,
        enServidor: enServidor,
      ),
    );
    if (opciones == null || !mounted) return;
    setState(() => _eliminando = true);
    final eliminada = await historial.eliminar(sesion);
    if (!mounted) return;
    if (!eliminada) {
      setState(() => _eliminando = false);
      messenger.showSnackBar(
        SnackBar(
          content: Text(historial.error ?? 'No se pudo eliminar la ruta.'),
        ),
      );
      return;
    }
    var mensaje = 'Ruta eliminada.';
    if (opciones.borrarArchivos) {
      final borrado = await exportacion.borrarArchivosDeSesion(sesion);
      if (!mounted) return;
      if (borrado == null) {
        mensaje =
            'Ruta eliminada; no se pudieron borrar los archivos exportados.';
      } else if (!borrado.correcto) {
        if (borrado.noEncontrados > 0 && borrado.errores.isEmpty) {
          mensaje =
              'Ruta eliminada; no se encontraron los archivos exportados en '
              'la carpeta actual.';
        } else if (borrado.errores.isNotEmpty) {
          mensaje =
              'Ruta eliminada; no se pudieron borrar '
              '${borrado.errores.length} archivo(s) exportado(s).';
        } else {
          mensaje =
              'Ruta eliminada; no se pudieron borrar todos los archivos '
              'exportados.';
        }
      } else {
        mensaje = 'Ruta y archivos exportados eliminados.';
      }
    }
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(mensaje)));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final proveedorMapas = context
        .watch<ConfiguracionController>()
        .proveedorMapas;
    final compartir = context.watch<CompartirController>();
    final historial = context.watch<HistorialController>();
    final sesion = historial.sesionPorId(widget.sesion.id) ?? widget.sesion;
    final sesionActual = sesion;
    final compartiendo = compartir.compartiendoSesion(sesion.id);
    final sincronizacion = context.watch<SincronizacionController?>();
    final estado = sincronizacion?.estadoDe(sesion);
    final motivo = sincronizacion?.motivoDe(sesion);
    final usaRitmo = sesion.actividad.usaRitmo;
    final color = sesion.actividad.color(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${sesion.actividad.etiqueta} · ${formatearFecha(sesion.inicio)}',
        ),
        actions: [
          IconButton(
            tooltip: 'Compartir ruta',
            onPressed: compartir.compartiendo ? null : _compartir,
            icon: compartiendo
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: 'Exportar ruta',
            onPressed: _exportando ? null : _exportar,
            icon: _exportando
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.file_download_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: 'Más acciones',
            enabled: !_eliminando,
            onSelected: (accion) {
              if (accion == 'cambiar') {
                _cambiarActividad();
              } else if (accion == 'eliminar') {
                _eliminar();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'cambiar',
                child: Row(
                  children: [
                    Icon(Icons.swap_horiz),
                    SizedBox(width: 12),
                    Expanded(child: Text('Cambiar actividad')),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'eliminar',
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Eliminar ruta',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(sesion.actividad.icono, color: color, size: 30),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sesion.actividad.etiqueta,
                        style: tema.textTheme.titleLarge,
                      ),
                      Text(
                        formatearFechaHora(sesion.inicio),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (sesionActual.exportada) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 16,
                              color: tema.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Exportada a disco',
                              style: tema.textTheme.bodySmall?.copyWith(
                                color: tema.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (estado != null) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              estado.icono,
                              size: 16,
                              color: estado.color(tema.colorScheme),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                estado.texto,
                                style: tema.textTheme.bodySmall?.copyWith(
                                  color: estado.color(tema.colorScheme),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (motivo != null)
                          Text(motivo, style: tema.textTheme.bodySmall),
                      ],
                      if (sincronizacion != null &&
                          sincronizacion.sinSincronizar(sesion))
                        TextButton.icon(
                          onPressed: sincronizacion.sincronizando
                              ? null
                              : () => _sincronizar(sincronizacion),
                          icon: const Icon(Icons.cloud_upload_outlined),
                          label: const Text('Sincronizar'),
                        ),
                      const SizedBox(height: 10),
                      Text(
                        'Distancia',
                        style: tema.textTheme.labelSmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        formatearDistancia(_estadisticas.distanciaMetros),
                        style: tema.textTheme.headlineMedium,
                      ),
                      Text(
                        usaRitmo
                            ? 'Ritmo medio ${formatearRitmo(_estadisticas.velocidadMedia)}'
                            : 'Velocidad media ${formatearVelocidad(_estadisticas.velocidadMedia)}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        'Tiempo activo ${formatearDuracion(sesion.duracionActiva)}',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MapaRuta(
            puntos: puntosValidosDeSesion(
              sesion.puntos,
              actividad: sesion.actividad,
            ),
            altura: 280,
            proveedor: proveedorMapas,
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _FilaDatos(
                    izquierda: _Dato(
                      etiqueta: 'Tiempo activo',
                      valor: formatearDuracion(sesion.duracionActiva),
                      icono: Icons.timer_outlined,
                    ),
                    derecha: _Dato(
                      etiqueta: 'Velocidad máxima',
                      valor: _estadisticas.tieneVelocidad
                          ? formatearVelocidad(_estadisticas.velocidadMaxima)
                          : '—',
                      icono: Icons.bolt_outlined,
                    ),
                  ),
                  const Divider(height: 28),
                  _FilaDatos(
                    izquierda: _Dato(
                      etiqueta: 'Media total',
                      valor: formatearVelocidad(
                        _estadisticas.velocidadMediaTotal,
                      ),
                      icono: Icons.av_timer,
                    ),
                    derecha: _Dato(
                      etiqueta: 'En movimiento',
                      valor: formatearVelocidad(
                        _estadisticas.velocidadMediaMovimiento,
                      ),
                      icono: Icons.moving,
                    ),
                  ),
                  const Divider(height: 28),
                  _FilaDatos(
                    izquierda: _Dato(
                      etiqueta: 'Desnivel positivo',
                      valor: _estadisticas.tieneAltitud
                          ? '+${formatearDesnivel(_estadisticas.desnivelPositivo)}'
                          : '—',
                      icono: Icons.trending_up,
                    ),
                    derecha: _Dato(
                      etiqueta: 'Desnivel negativo',
                      valor: _estadisticas.tieneAltitud
                          ? '−${formatearDesnivel(_estadisticas.desnivelNegativo)}'
                          : '—',
                      icono: Icons.trending_down,
                    ),
                  ),
                  const Divider(height: 28),
                  _FilaDatos(
                    izquierda: _Dato(
                      etiqueta: 'Altitud mínima',
                      valor: _estadisticas.altitudMinima == null
                          ? '—'
                          : formatearMetros(_estadisticas.altitudMinima!),
                      icono: Icons.terrain,
                    ),
                    derecha: _Dato(
                      etiqueta: 'Altitud máxima',
                      valor: _estadisticas.altitudMaxima == null
                          ? '—'
                          : formatearMetros(_estadisticas.altitudMaxima!),
                      icono: Icons.landscape_outlined,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GraficoSesion(estadisticas: _estadisticas),
          const SizedBox(height: 16),
          TablaParciales(
            estadisticas: _estadisticas,
            actividad: sesion.actividad,
            configuracion: _parciales,
            onConfigurar: _configurarParciales,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: const Text('Tiempo total'),
                  subtitle: const Text('Incluye las pausas'),
                  trailing: Text(
                    formatearDuracion(_estadisticas.duracionTotal),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Inicio'),
                  trailing: Text(formatearHora(sesion.inicio)),
                ),
                if (sesion.fin != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.sports_score),
                    title: const Text('Fin'),
                    trailing: Text(formatearHora(sesion.fin!)),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: const Text('Puntos GPS'),
                  trailing: Text('${_estadisticas.puntos}'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            estado == EstadoSincronizacion.sincronizada
                ? 'Ruta guardada en este dispositivo y en tu servidor.'
                : 'Ruta guardada solo en este dispositivo.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaDatos extends StatelessWidget {
  const _FilaDatos({required this.izquierda, required this.derecha});

  final Widget izquierda;
  final Widget derecha;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: izquierda),
        const SizedBox(width: 12),
        Expanded(child: derecha),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({
    required this.etiqueta,
    required this.valor,
    required this.icono,
  });

  final String etiqueta;
  final String valor;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 20, color: tema.colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(valor, style: tema.textTheme.titleMedium),
              Text(
                etiqueta,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: tema.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OpcionesEliminacion {
  const _OpcionesEliminacion({required this.borrarArchivos});

  final bool borrarArchivos;
}

class _DialogoEliminarSesion extends StatefulWidget {
  const _DialogoEliminarSesion({
    required this.sesion,
    required this.tieneDirectorio,
    required this.nombreDirectorio,
    required this.enServidor,
  });

  final Sesion sesion;
  final bool tieneDirectorio;
  final String? nombreDirectorio;
  final bool enServidor;

  @override
  State<_DialogoEliminarSesion> createState() => _DialogoEliminarSesionState();
}

class _DialogoEliminarSesionState extends State<_DialogoEliminarSesion> {
  bool _borrarArchivos = false;

  @override
  Widget build(BuildContext context) {
    final sesion = widget.sesion;
    final nombre = widget.nombreDirectorio ?? 'la carpeta actual';
    return AlertDialog(
      title: const Text('Eliminar ruta'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Se borrará la ruta de '
              '${sesion.actividad.etiqueta.toLowerCase()} del '
              '${formatearFechaHora(sesion.inicio)}. Esta acción no se puede '
              'deshacer.',
            ),
            if (widget.enServidor) ...[
              const SizedBox(height: 12),
              const Text('La copia del servidor no se borra.'),
            ],
            if (sesion.exportada) ...[
              const SizedBox(height: 12),
              if (widget.tieneDirectorio)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _borrarArchivos,
                  onChanged: (valor) =>
                      setState(() => _borrarArchivos = valor ?? false),
                  title: const Text(
                    'Borrar también los archivos exportados (GPX y JSON)',
                  ),
                  subtitle: Text('Carpeta: $nombre'),
                )
              else
                Text(
                  'Esta ruta se exportó, pero no hay carpeta de exportación '
                  'configurada; los archivos GPX y JSON no se pueden borrar '
                  'desde la app.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context)
                  .pop(_OpcionesEliminacion(borrarArchivos: _borrarArchivos)),
          child: const Text('Eliminar'),
        ),
      ],
    );
  }
}

class _DialogoCambiarActividad extends StatefulWidget {
  const _DialogoCambiarActividad({required this.sesion});

  final Sesion sesion;

  @override
  State<_DialogoCambiarActividad> createState() =>
      _DialogoCambiarActividadState();
}

class _DialogoCambiarActividadState extends State<_DialogoCambiarActividad> {
  late Actividad _elegida = widget.sesion.actividad;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cambia = _elegida != widget.sesion.actividad;
    return AlertDialog(
      title: const Text('Cambiar actividad'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RadioGroup<Actividad>(
              groupValue: _elegida,
              onChanged: (valor) {
                if (valor != null) setState(() => _elegida = valor);
              },
              child: Column(
                children: [
                  for (final actividad in Actividad.values)
                    RadioListTile<Actividad>(
                      contentPadding: EdgeInsets.zero,
                      value: actividad,
                      secondary: Icon(
                        actividad.icono,
                        color: actividad.color(context),
                      ),
                      title: Text(actividad.etiqueta),
                    ),
                ],
              ),
            ),
            if (widget.sesion.exportada) ...[
              const SizedBox(height: 8),
              Text(
                'Esta ruta está exportada. Al cambiar la actividad pasará a '
                'pendiente de exportar y los archivos antiguos seguirán en '
                'la carpeta de exportación.',
                style: tema.textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: cambia ? () => Navigator.of(context).pop(_elegida) : null,
          child: const Text('Cambiar'),
        ),
      ],
    );
  }
}
