import 'package:flutter_test/flutter_test.dart';
import 'package:tolochatracks/core/models/modo_actuacion_grabacion.dart';

void main() {
  test('reconoce las claves guardadas de cada modo', () {
    expect(
      ModoActuacionGrabacion.desdeClave('automatico'),
      ModoActuacionGrabacion.automatico,
    );
    expect(
      ModoActuacionGrabacion.desdeClave('avisar'),
      ModoActuacionGrabacion.avisar,
    );
    expect(
      ModoActuacionGrabacion.desdeClave('ninguno'),
      ModoActuacionGrabacion.noHacerNada,
    );
  });

  test('sin clave o con clave inválida asume Automático', () {
    expect(
      ModoActuacionGrabacion.desdeClave(null),
      ModoActuacionGrabacion.automatico,
    );
    expect(
      ModoActuacionGrabacion.desdeClave('basura'),
      ModoActuacionGrabacion.automatico,
    );
  });
}
