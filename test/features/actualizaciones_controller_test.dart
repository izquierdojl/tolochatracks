import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';

import '../apoyo/falsos.dart';

void main() {
  late ConfiguracionController configuracion;
  late ServicioActualizacionesFalso servicioActualizaciones;
  late ServicioInstaladorFalso servicioInstalador;
  late DateTime ahora;

  Future<ActualizacionesController> crearControlador() async {
    SharedPreferences.setMockInitialValues({});
    configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: ServicioExportacionFalso(),
    );
    addTearDown(configuracion.dispose);
    await configuracion.cargar();
    servicioActualizaciones = ServicioActualizacionesFalso(
      release: releaseDePrueba(),
    );
    servicioInstalador = ServicioInstaladorFalso();
    ahora = DateTime(2026, 12, 11, 10);
    final controlador = ActualizacionesController(
      servicio: servicioActualizaciones,
      instalador: servicioInstalador,
      configuracion: configuracion,
      versionInstalada: '0.10.1',
      ahora: () => ahora,
    );
    addTearDown(controlador.dispose);
    return controlador;
  }

  test(
    'al abrir comprueba y deja el aviso visible sellando la fecha',
    () async {
      final controlador = await crearControlador();
      await controlador.comprobarAlAbrir();
      expect(servicioActualizaciones.consultas, 1);
      expect(controlador.avisoVisible, isTrue);
      expect(controlador.actualizacionDisponible?.version, '0.11.0');
      expect(configuracion.ultimaComprobacionActualizacion, ahora);
    },
  );

  test('al abrir respeta el plazo de 24 horas', () async {
    final controlador = await crearControlador();
    await configuracion.registrarComprobacionActualizacion(
      ahora.subtract(const Duration(hours: 1)),
    );
    await controlador.comprobarAlAbrir();
    expect(servicioActualizaciones.consultas, 0);

    ahora = ahora.add(const Duration(hours: 24));
    await controlador.comprobarAlAbrir();
    expect(servicioActualizaciones.consultas, 1);
  });

  test('al abrir no comprueba si el usuario lo desactivó', () async {
    final controlador = await crearControlador();
    await configuracion.cambiarComprobacionActualizaciones(false);
    await controlador.comprobarAlAbrir();
    expect(servicioActualizaciones.consultas, 0);
  });

  test(
    'sin red al abrir no avisa ni sella la fecha y reintenta luego',
    () async {
      final controlador = await crearControlador();
      servicioActualizaciones.release = null;
      await controlador.comprobarAlAbrir();
      expect(controlador.errorComprobacion, isNull);
      expect(controlador.avisoVisible, isFalse);
      expect(configuracion.ultimaComprobacionActualizacion, isNull);

      await controlador.comprobarAlAbrir();
      expect(servicioActualizaciones.consultas, 2);
    },
  );

  test('la comprobación manual sin red muestra el error', () async {
    final controlador = await crearControlador();
    servicioActualizaciones.release = null;
    await controlador.comprobarManual();
    expect(controlador.errorComprobacion, contains('conexión'));
    expect(controlador.comprobando, isFalse);
  });

  test('manual estando al día no ofrece actualización', () async {
    final controlador = await crearControlador();
    servicioActualizaciones.release = releaseDePrueba(version: '0.10.1');
    await controlador.comprobarManual();
    expect(controlador.hayActualizacion, isFalse);
    expect(controlador.estaAlDia, isTrue);
    expect(controlador.avisoVisible, isFalse);
  });

  test('«Ahora no» oculta el aviso solo en esta sesión', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    expect(controlador.avisoVisible, isTrue);
    controlador.descartarAhora();
    expect(controlador.avisoVisible, isFalse);
    expect(controlador.hayActualizacion, isTrue);
  });

  test('«No avisar de esta versión» solo suprime esa versión', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    await controlador.descartarVersion();
    expect(configuracion.versionActualizacionDescartada, 'v0.11.0');
    expect(controlador.avisoVisible, isFalse);

    servicioActualizaciones.release = releaseDePrueba(version: '0.12.0');
    await controlador.comprobarManual();
    expect(controlador.avisoVisible, isTrue);
    expect(controlador.actualizacionDisponible?.version, '0.12.0');
  });

  test('sin permiso de instalación deriva a Ajustes sin descargar', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    servicioInstalador.puede = false;
    await controlador.actualizar();
    expect(servicioInstalador.permisosPedidos, 1);
    expect(servicioActualizaciones.descargas, 0);
    expect(controlador.mensajePermiso, contains('Android'));
    expect(servicioInstalador.instaladoresAbiertos, isEmpty);
  });

  test('con digest no coincidente no abre el instalador', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    servicioActualizaciones.digestValido = false;
    await controlador.actualizar();
    expect(controlador.errorDescarga, contains('no es válida'));
    expect(servicioInstalador.instaladoresAbiertos, isEmpty);
  });

  test('actualizar descarga y abre el instalador', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    await controlador.actualizar();
    expect(servicioActualizaciones.descargas, 1);
    expect(servicioInstalador.instaladoresAbiertos, hasLength(1));
    expect(servicioInstalador.instaladoresAbiertos.single, contains('.apk'));
    expect(controlador.instaladorAbierto, isTrue);
    expect(controlador.errorDescarga, isNull);
  });

  test('cancelar la descarga no abre el instalador ni marca error', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    final espera = Completer<void>();
    servicioActualizaciones.esperaDescarga = espera;
    final enCurso = controlador.actualizar();
    for (var i = 0; i < 20 && !controlador.descargando; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(controlador.descargando, isTrue);
    controlador.cancelarDescarga();
    espera.complete();
    await enCurso;
    expect(servicioInstalador.instaladoresAbiertos, isEmpty);
    expect(controlador.errorDescarga, isNull);
    expect(controlador.descargando, isFalse);
  });

  test('una segunda pulsación mientras descarga no reentra', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    final espera = Completer<void>();
    servicioActualizaciones.esperaDescarga = espera;
    final enCurso = controlador.actualizar();
    for (var i = 0; i < 20 && servicioActualizaciones.descargas == 0; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    await controlador.actualizar();
    expect(servicioActualizaciones.descargas, 1);
    controlador.cancelarDescarga();
    espera.complete();
    await enCurso;
  });

  test('un fallo de red al descargar se traduce a mensaje', () async {
    final controlador = await crearControlador();
    await controlador.comprobarManual();
    servicioActualizaciones.fallarDescarga = true;
    await controlador.actualizar();
    expect(controlador.errorDescarga, contains('conexión'));
    expect(servicioInstalador.instaladoresAbiertos, isEmpty);
  });
}
