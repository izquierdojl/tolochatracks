import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/core/models/modo_actuacion_grabacion.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';

void main() {
  test('guarda y recarga las preferencias de actualización', () async {
    SharedPreferences.setMockInitialValues({});
    final repositorio = ConfiguracionRepositorio();
    await repositorio.guardar(
      Ajustes(
        comprobarActualizaciones: false,
        ultimaComprobacionActualizacion: DateTime.fromMillisecondsSinceEpoch(
          1700000000000,
        ),
        versionActualizacionDescartada: 'v0.11.0',
      ),
    );

    final ajustes = await ConfiguracionRepositorio().cargar();
    expect(ajustes.comprobarActualizaciones, isFalse);
    expect(
      ajustes.ultimaComprobacionActualizacion?.millisecondsSinceEpoch,
      1700000000000,
    );
    expect(ajustes.versionActualizacionDescartada, 'v0.11.0');
  });

  test('sin valores guardados usa los defectos tolerantes', () async {
    SharedPreferences.setMockInitialValues({});
    final ajustes = await ConfiguracionRepositorio().cargar();
    expect(ajustes.comprobarActualizaciones, isTrue);
    expect(ajustes.ultimaComprobacionActualizacion, isNull);
    expect(ajustes.versionActualizacionDescartada, isNull);
    expect(ajustes.modoActuacion, ModoActuacionGrabacion.automatico);
  });

  test('guarda y recarga el modo de actuación', () async {
    SharedPreferences.setMockInitialValues({});
    final repositorio = ConfiguracionRepositorio();
    await repositorio.guardar(
      const Ajustes(modoActuacion: ModoActuacionGrabacion.avisar),
    );

    final ajustes = await ConfiguracionRepositorio().cargar();
    expect(ajustes.modoActuacion, ModoActuacionGrabacion.avisar);
  });

  test('un modo guardado inválido asume Automático', () async {
    SharedPreferences.setMockInitialValues({'config.grabacion.modo': 'basura'});
    final ajustes = await ConfiguracionRepositorio().cargar();
    expect(ajustes.modoActuacion, ModoActuacionGrabacion.automatico);
  });
}
