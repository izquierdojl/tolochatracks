import 'dart:math';

import 'package:flutter/foundation.dart';

import 'actividad.dart';
import 'punto_ruta.dart';
import 'sincronizacion.dart';

const formatoSesionActual = 3;

@immutable
class Sesion {
  const Sesion({
    required this.id,
    required this.actividad,
    required this.inicio,
    required this.duracionActiva,
    required this.puntos,
    this.fin,
    this.formato = formatoSesionActual,
    this.exportada = false,
    this.sincronizacion,
  });

  final String id;
  final int formato;
  final Actividad actividad;
  final DateTime inicio;
  final DateTime? fin;
  final Duration duracionActiva;
  final List<PuntoRuta> puntos;
  final bool exportada;
  final Sincronizacion? sincronizacion;

  bool get abierta => fin == null;

  Sesion copiaCon({
    bool? exportada,
    Actividad? actividad,
    Sincronizacion? sincronizacion,
  }) => Sesion(
    id: id,
    formato: formatoSesionActual,
    actividad: actividad ?? this.actividad,
    inicio: inicio,
    fin: fin,
    duracionActiva: duracionActiva,
    puntos: puntos,
    exportada: exportada ?? this.exportada,
    sincronizacion: sincronizacion ?? this.sincronizacion,
  );

  static String generarId(DateTime inicio) {
    final local = inicio.toLocal();
    String dos(int valor) => valor.toString().padLeft(2, '0');
    final base =
        '${local.year}${dos(local.month)}${dos(local.day)}'
        'T${dos(local.hour)}${dos(local.minute)}${dos(local.second)}';
    final sufijo = Random().nextInt(0x10000).toRadixString(16).padLeft(4, '0');
    return '$base-$sufijo';
  }

  Map<String, Object?> aJson({bool incluirSincronizacion = true}) => {
    'formato': formato,
    'id': id,
    'actividad': actividad.clave,
    'inicio': inicio.toUtc().toIso8601String(),
    if (fin != null) 'fin': fin!.toUtc().toIso8601String(),
    'duracionSegundos': duracionActiva.inSeconds,
    'exportada': exportada,
    if (incluirSincronizacion && sincronizacion != null)
      'sincronizacion': sincronizacion!.aJson(),
    'puntos': [for (final punto in puntos) punto.aJson()],
  };

  factory Sesion.desdeJson(Map<String, Object?> json) {
    final id = json['id']?.toString();
    final inicio = _fecha(json['inicio']);
    if (id == null || id.isEmpty || inicio == null) {
      throw const FormatException('Sesión sin id o fecha de inicio');
    }
    final formato = json['formato'];
    final formatoLeido = formato is num ? formato.toInt() : 2;
    final duracion = json['duracionSegundos'];
    final puntosJson = json['puntos'];
    final puntos = <PuntoRuta>[];
    if (puntosJson is List) {
      for (final elemento in puntosJson) {
        if (elemento is Map) {
          try {
            puntos.add(
              PuntoRuta.desdeJson(Map<String, Object?>.from(elemento)),
            );
          } on FormatException {
            continue;
          }
        }
      }
    }
    puntos.sort((a, b) => a.tiempo.compareTo(b.tiempo));
    final puntosNormalizados = formatoLeido < 3
        ? _inferirSegmentos(puntos)
        : List<PuntoRuta>.unmodifiable(puntos);
    return Sesion(
      id: id,
      formato: formatoLeido,
      actividad: Actividad.desdeClave(json['actividad']?.toString()),
      inicio: inicio,
      fin: _fecha(json['fin']),
      duracionActiva: Duration(seconds: duracion is num ? duracion.toInt() : 0),
      puntos: puntosNormalizados,
      exportada: json['exportada'] == true,
      sincronizacion: Sincronizacion.desdeJson(json['sincronizacion']),
    );
  }

  static List<PuntoRuta> _inferirSegmentos(List<PuntoRuta> puntos) {
    if (puntos.isEmpty) return const [];
    final resultado = <PuntoRuta>[];
    var segmento = 0;
    PuntoRuta? anterior;
    for (final punto in puntos) {
      final corte =
          anterior != null &&
          punto.tiempo.difference(anterior.tiempo) >
              const Duration(seconds: 60);
      if (corte) segmento += 1;
      resultado.add(
        punto.segmento == segmento ? punto : punto.conSegmento(segmento),
      );
      anterior = punto;
    }
    return List.unmodifiable(resultado);
  }

  static DateTime? _fecha(Object? valor) {
    if (valor is! String) return null;
    return DateTime.tryParse(valor)?.toLocal();
  }
}
