import 'package:flutter_test/flutter_test.dart';
import 'package:tolochatracks/core/calculos/calculos_ruta.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/punto_ruta.dart';

const _metroPorGrado = 111195.0;
final _t0 = DateTime(2026, 11, 20, 18);

PuntoRuta _punto(int segundo, double metrosLat, {double? velocidad}) =>
    PuntoRuta(
      latitud: 37.3891 + metrosLat / _metroPorGrado,
      longitud: -5.9845,
      tiempo: _t0.add(Duration(seconds: segundo)),
      precision: 5,
      velocidad: velocidad,
    );

DetectorActuacionGrabacion _detector(Actividad actividad) =>
    DetectorActuacionGrabacion(actividad: actividad);

List<PuntoRuta> _marcha({
  required int desde,
  required int hasta,
  required double metrosPorSegundo,
  double? velocidad,
}) => [
  for (var s = desde; s <= hasta; s++)
    _punto(s, (s - desde) * metrosPorSegundo, velocidad: velocidad),
];

void main() {
  test('parado en casa entra en pausa por inmovilidad tras el periodo', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 10,
      metrosPorSegundo: 1.4,
      velocidad: 1.4,
    )) {
      detector.agregar(punto);
    }
    for (var s = 12; s <= 82; s += 2) {
      detector.agregar(_punto(s, 14, velocidad: 0.1));
    }
    expect(detector.pausaPorInmovilidad, isTrue);
    expect(
      detector.inicioPausaPorInmovilidad,
      _t0.add(const Duration(seconds: 10)),
    );
  });

  test('una parada breve no pausa y se reanuda sin reiniciar la cuenta', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 10,
      metrosPorSegundo: 1.4,
      velocidad: 1.4,
    )) {
      detector.agregar(punto);
    }
    for (var s = 12; s <= 30; s += 2) {
      detector.agregar(_punto(s, 14, velocidad: 0.1));
    }
    expect(detector.pausaPorInmovilidad, isFalse);
    for (var s = 32; s <= 44; s += 2) {
      detector.agregar(_punto(s, 14 + (s - 32) * 1.4, velocidad: 1.4));
    }
    expect(detector.inicioPausaPorInmovilidad, isNull);
  });

  test('evaluar sin puntos también detecta la inmovilidad sostenida', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 6,
      metrosPorSegundo: 1.4,
      velocidad: 1.4,
    )) {
      detector.agregar(punto);
    }
    detector.evaluar(_t0.add(const Duration(seconds: 80)));
    expect(detector.pausaPorInmovilidad, isTrue);
  });

  test('caminata lenta sostenida a 0,8 m/s es movimiento plausible', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 25,
      metrosPorSegundo: 0.8,
      velocidad: 0.8,
    )) {
      detector.agregar(punto);
    }
    expect(detector.ultimaClasificacion, ClasificacionMovimiento.plausible);
    expect(detector.reanudacionLista, isTrue);
    expect(detector.pausaPorInmovilidad, isFalse);
  });

  test('el ruido GPS estando parado no es movimiento plausible', () {
    final detector = _detector(Actividad.caminar);
    detector.agregar(_punto(0, 0));
    for (var s = 1; s <= 70; s++) {
      detector.agregar(_punto(s, s.isEven ? 3 : -3));
    }
    expect(detector.reanudacionLista, isFalse);
    expect(detector.pausaPorInmovilidad, isTrue);
  });

  test('el coche sostenido grabando a pie es velocidad imposible', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 40,
      metrosPorSegundo: 50 / 3.6,
      velocidad: 50 / 3.6,
    )) {
      detector.agregar(punto);
    }
    expect(
      detector.ultimaClasificacion,
      ClasificacionMovimiento.velocidadImposible,
    );
    expect(detector.pausaPorImposible, isTrue);
    expect(detector.inicioPausaPorImposible, isNotNull);
  });

  test(
    'el coche sostenido se detecta aunque la velocidad reportada sea ~0',
    () {
      final detector = _detector(Actividad.caminar);
      for (final punto in _marcha(
        desde: 0,
        hasta: 40,
        metrosPorSegundo: 50 / 3.6,
        velocidad: 0.0003,
      )) {
        detector.agregar(punto);
      }
      expect(
        detector.ultimaClasificacion,
        ClasificacionMovimiento.velocidadImposible,
      );
      expect(detector.pausaPorImposible, isTrue);
    },
  );

  test('un pico aislado no completa la sospecha', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 10,
      metrosPorSegundo: 1.4,
      velocidad: 1.4,
    )) {
      detector.agregar(punto);
    }
    detector.agregar(_punto(11, 214, velocidad: 1));
    for (var s = 12; s <= 22; s++) {
      detector.agregar(_punto(s, 15.4 + (s - 11) * 1.4, velocidad: 1.4));
    }
    expect(detector.pausaPorImposible, isFalse);
  });

  test('con velocidad reportada a cero manda el desplazamiento neto', () {
    final detector = _detector(Actividad.caminar);
    for (final punto in _marcha(
      desde: 0,
      hasta: 25,
      metrosPorSegundo: 1.4,
      velocidad: 0,
    )) {
      detector.agregar(punto);
    }
    expect(detector.ultimaClasificacion, ClasificacionMovimiento.plausible);
    expect(detector.reanudacionLista, isTrue);
  });

  test('con muestreo disperso y velocidad cero también reanuda', () {
    final detector = _detector(Actividad.caminar);
    detector.agregar(_punto(0, 0, velocidad: 0));
    for (var s = 5; s <= 60; s += 5) {
      detector.agregar(_punto(s, s * 1.4, velocidad: 0));
    }
    expect(detector.ultimaClasificacion, ClasificacionMovimiento.plausible);
    expect(detector.reanudacionLista, isTrue);
  });

  test('50 km/h en bicicleta no es velocidad imposible', () {
    final detector = _detector(Actividad.bicicleta);
    for (final punto in _marcha(
      desde: 0,
      hasta: 40,
      metrosPorSegundo: 50 / 3.6,
      velocidad: 50 / 3.6,
    )) {
      detector.agregar(punto);
    }
    expect(detector.ultimaClasificacion, ClasificacionMovimiento.plausible);
    expect(detector.pausaPorImposible, isFalse);
  });
}
