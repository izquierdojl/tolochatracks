import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/actividad_visual.dart';
import '../../../../core/models/actividad.dart';

class SelectorActividad extends StatefulWidget {
  const SelectorActividad({
    super.key,
    required this.seleccionada,
    required this.onSeleccionar,
    this.habilitado = true,
  });

  final Actividad seleccionada;
  final ValueChanged<Actividad> onSeleccionar;
  final bool habilitado;

  @override
  State<SelectorActividad> createState() => _SelectorActividadState();
}

class _SelectorActividadState extends State<SelectorActividad> {
  final ScrollController _scroll = ScrollController();
  final Map<Actividad, GlobalKey> _claves = {
    for (final actividad in Actividad.values) actividad: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _asegurarVisible(widget.seleccionada),
    );
  }

  @override
  void didUpdateWidget(covariant SelectorActividad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.seleccionada != widget.seleccionada) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _asegurarVisible(widget.seleccionada),
      );
    }
  }

  void _asegurarVisible(Actividad actividad) {
    final contexto = _claves[actividad]?.currentContext;
    if (contexto == null || !_scroll.hasClients) return;
    Scrollable.ensureVisible(contexto, alignment: 0.5, duration: Duration.zero);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < Actividad.values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _TarjetaActividad(
              key: _claves[Actividad.values[i]],
              actividad: Actividad.values[i],
              seleccionada: Actividad.values[i] == widget.seleccionada,
              habilitada: widget.habilitado,
              onTap: () => widget.onSeleccionar(Actividad.values[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _TarjetaActividad extends StatelessWidget {
  const _TarjetaActividad({
    super.key,
    required this.actividad,
    required this.seleccionada,
    required this.habilitada,
    required this.onTap,
  });

  final Actividad actividad;
  final bool seleccionada;
  final bool habilitada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final color = actividad.color(context);
    final colorTenue = tema.colorScheme.onSurfaceVariant.withValues(
      alpha: habilitada ? 1 : 0.5,
    );
    return Semantics(
      button: true,
      selected: seleccionada,
      enabled: habilitada,
      label: actividad.etiqueta,
      child: InkWell(
        onTap: habilitada ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 86,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: seleccionada
                ? color.withValues(alpha: 0.16)
                : tema.colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: seleccionada
                  ? color
                  : tema.colorScheme.outlineVariant.withValues(alpha: 0.6),
              width: seleccionada ? 1.5 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                actividad.icono,
                size: 24,
                color: seleccionada && habilitada ? color : colorTenue,
              ),
              const SizedBox(height: 6),
              Text(
                actividad.etiqueta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: seleccionada && habilitada
                      ? tema.colorScheme.onSurface
                      : colorTenue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
