import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../models/punto_ruta.dart';

class MiniaturaTrazado extends StatefulWidget {
  const MiniaturaTrazado({
    super.key,
    required this.puntos,
    required this.iconoFallback,
    required this.colorFallback,
  });

  final List<PuntoRuta> puntos;
  final IconData iconoFallback;
  final Color colorFallback;

  @override
  State<MiniaturaTrazado> createState() => _MiniaturaTrazadoState();
}

class _MiniaturaTrazadoState extends State<MiniaturaTrazado> {
  List<Offset>? _normalizados;
  String? _clave;

  String _claveDe(List<PuntoRuta> puntos) {
    if (puntos.isEmpty) return 'vacia';
    return '${puntos.length}-${puntos.first.tiempo.microsecondsSinceEpoch}'
        '-${puntos.last.tiempo.microsecondsSinceEpoch}';
  }

  List<Offset>? _normalizar(List<PuntoRuta> puntos) {
    final validos = [
      for (final punto in puntos)
        if (punto.latitud.isFinite && punto.longitud.isFinite) punto,
    ];
    if (validos.length < 2) return null;

    final paso = (validos.length / 200).ceil();
    final muestra = [
      for (var i = 0; i < validos.length; i += paso) validos[i],
      if (validos.last != validos[(validos.length - 1) ~/ paso * paso])
        validos.last,
    ];

    var minLat = double.infinity;
    var maxLat = double.negativeInfinity;
    var minLng = double.infinity;
    var maxLng = double.negativeInfinity;
    for (final punto in muestra) {
      minLat = math.min(minLat, punto.latitud);
      maxLat = math.max(maxLat, punto.latitud);
      minLng = math.min(minLng, punto.longitud);
      maxLng = math.max(maxLng, punto.longitud);
    }
    final rangoLat = maxLat - minLat;
    final rangoLng = maxLng - minLng;
    if (rangoLat == 0 && rangoLng == 0) return null;

    final latMedia = (minLat + maxLat) / 2;
    final factorLng = math.cos(latMedia * math.pi / 180);
    final ancho = rangoLng * factorLng;
    return [
      for (final punto in muestra)
        Offset(
          ancho == 0 ? 0.5 : (punto.longitud - minLng) * factorLng / ancho,
          rangoLat == 0 ? 0.5 : 1 - (punto.latitud - minLat) / rangoLat,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final clave = _claveDe(widget.puntos);
    if (clave != _clave) {
      _clave = clave;
      _normalizados = _normalizar(widget.puntos);
    }
    final normalizados = _normalizados;
    if (normalizados == null) {
      return Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(widget.iconoFallback, color: widget.colorFallback),
      );
    }
    final colores = context.coloresRuta;
    return Semantics(
      label: 'Trazado de la ruta',
      child: CustomPaint(
        size: const Size(56, 56),
        painter: _PainterTrazado(
          puntos: normalizados,
          colorRuta: colores.ruta,
          colorInicio: colores.inicio,
          colorFin: colores.fin,
          colorBorde: Theme.of(context).colorScheme.surface,
        ),
      ),
    );
  }
}

class _PainterTrazado extends CustomPainter {
  const _PainterTrazado({
    required this.puntos,
    required this.colorRuta,
    required this.colorInicio,
    required this.colorFin,
    required this.colorBorde,
  });

  final List<Offset> puntos;
  final Color colorRuta;
  final Color colorInicio;
  final Color colorFin;
  final Color colorBorde;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = 7.0;
    final util = Size(size.width - inset * 2, size.height - inset * 2);
    Offset mapear(Offset unidad) =>
        Offset(inset + unidad.dx * util.width, inset + unidad.dy * util.height);

    final ruta = Path();
    for (var i = 0; i < puntos.length; i++) {
      final destino = mapear(puntos[i]);
      if (i == 0) {
        ruta.moveTo(destino.dx, destino.dy);
      } else {
        ruta.lineTo(destino.dx, destino.dy);
      }
    }
    canvas.drawPath(
      ruta,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = colorRuta,
    );

    void punto(Offset unidad, Color color, double radio) {
      final centro = mapear(unidad);
      canvas.drawCircle(centro, radio + 1.2, Paint()..color = colorBorde);
      canvas.drawCircle(centro, radio, Paint()..color = color);
    }

    if (puntos.isNotEmpty) {
      punto(puntos.first, colorInicio, 3);
      if (puntos.length > 1) punto(puntos.last, colorFin, 3.2);
    }
  }

  @override
  bool shouldRepaint(_PainterTrazado old) {
    if (old.colorRuta != colorRuta ||
        old.colorInicio != colorInicio ||
        old.colorFin != colorFin ||
        old.colorBorde != colorBorde) {
      return true;
    }
    if (old.puntos.length != puntos.length) return true;
    for (var i = 0; i < puntos.length; i++) {
      if (old.puntos[i] != puntos[i]) return true;
    }
    return false;
  }
}
