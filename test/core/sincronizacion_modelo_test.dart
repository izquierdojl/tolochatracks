import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolochatracks/core/exportacion/exportacion_sesion.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/sesion.dart';
import 'package:tolochatracks/core/models/sincronizacion.dart';

void main() {
  final sesion = Sesion(
    id: 's',
    actividad: Actividad.correr,
    inicio: DateTime(2026, 11, 20),
    duracionActiva: const Duration(minutes: 1),
    puntos: const [],
    sincronizacion: const Sincronizacion(
      estado: EstadoSincronizacion.sincronizada,
      destino: 'd',
      idRemoto: 4,
    ),
  );

  test('se guarda, se relee y se conserva al copiar', () {
    final leida = Sesion.desdeJson(
      jsonDecode(jsonEncode(sesion.aJson())) as Map<String, Object?>,
    ).copiaCon(exportada: true);
    expect(leida.formato, 3);
    expect(leida.sincronizacion!.idRemoto, 4);
    expect(leida.sincronizacion!.estado, EstadoSincronizacion.sincronizada);
  });

  test('un valor inválido se ignora', () {
    for (final malo in [
      'x',
      {'estado': 'otro', 'destino': 'd'},
      {'estado': 'pendiente'},
    ]) {
      final json = {...sesion.aJson(), 'sincronizacion': malo};
      expect(Sesion.desdeJson(json).sincronizacion, isNull);
    }
  });

  test('no viaja en la exportación ni en el envío', () {
    expect(jsonDeSesion(sesion), isNot(contains('sincronizacion')));
    expect(
      sesion.aJson(incluirSincronizacion: false),
      isNot(contains('sincronizacion')),
    );
  });
}
