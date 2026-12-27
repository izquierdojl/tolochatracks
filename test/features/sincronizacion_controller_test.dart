import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/punto_ruta.dart';
import 'package:tolochatracks/core/models/sesion.dart';
import 'package:tolochatracks/core/models/sincronizacion.dart';
import 'package:tolochatracks/core/servicios/servidor.dart';
import 'package:tolochatracks/core/servicios/ubicacion.dart';
import 'package:tolochatracks/features/grabacion/ui/grabacion_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/historial_controller.dart';
import 'package:tolochatracks/features/sincronizacion/data/ajustes_servidor_repositorio.dart';
import 'package:tolochatracks/features/sincronizacion/ui/sincronizacion_controller.dart';

import '../apoyo/falsos.dart';

const _destino = 'https://a.es|a@b.es';

Sesion _sesion(String id, {Sincronizacion? sincronizacion}) => Sesion(
  id: id,
  actividad: Actividad.correr,
  inicio: DateTime(2026, 11, 20),
  fin: DateTime(2026, 11, 20, 1),
  duracionActiva: const Duration(minutes: 30),
  puntos: const [],
  sincronizacion: sincronizacion,
);

void main() {
  late RepositorioSesionesFalso repositorio;
  late ServicioServidorFalso servidor;
  late AlmacenSecretoFalso secretos;
  late HistorialController historial;
  late SincronizacionController controlador;

  Future<void> montar(List<Sesion> sesiones, {bool configurar = true}) async {
    SharedPreferences.setMockInitialValues({});
    repositorio = RepositorioSesionesFalso(sesiones: sesiones);
    servidor = ServicioServidorFalso();
    secretos = AlmacenSecretoFalso();
    historial = HistorialController(repositorio: repositorio);
    await historial.cargar();
    controlador = SincronizacionController(
      repositorio: repositorio,
      ajustes: AjustesServidorRepositorio(secretos: secretos),
      servicio: servidor,
      alActualizar: historial.sustituir,
    );
    await controlador.cargar();
    if (configurar) {
      expect(await controlador.guardar('https://a.es', 'A@b.es', 'x'), isNull);
    }
  }

  EstadoSincronizacion? estado(String id) =>
      controlador.estadoDe(historial.sesionPorId(id)!);

  test('sin configurar no envía ni marca nada', () async {
    await montar([_sesion('a')], configurar: false);
    await controlador.alGuardarSesion(_sesion('a'));
    await controlador.procesarPendientes();
    expect(servidor.accesos, 0);
    expect(repositorio.sesiones.single.sincronizacion, isNull);
    expect(controlador.sinSincronizar(_sesion('a')), isFalse);
  });

  test('al guardar sube la ruta y la marca', () async {
    await montar([_sesion('a')]);
    await controlador.alGuardarSesion(_sesion('a'));
    expect(estado('a'), EstadoSincronizacion.sincronizada);
    expect(servidor.envios.single['id'], 'a');
    expect(servidor.envios.single, isNot(contains('sincronizacion')));
  });

  test('las rutas anteriores no se suben solas', () async {
    await montar([_sesion('vieja')]);
    await controlador.procesarPendientes();
    expect(servidor.envios, isEmpty);
    final resumen = await controlador.sincronizar(historial.sesiones);
    expect(resumen.correctas, 1);
    expect(estado('vieja'), EstadoSincronizacion.sincronizada);
  });

  test('sin red queda pendiente, se detiene y luego se reintenta', () async {
    await montar([_sesion('a'), _sesion('b')]);
    servidor.falloAcceso = const ErrorServidor(FalloServidor.sinConexion);
    final resumen = await controlador.sincronizar(historial.sesiones);
    expect(resumen.fallidas, 2);
    expect(servidor.accesos, 1);
    expect(estado('a'), EstadoSincronizacion.pendiente);
    expect(estado('b'), EstadoSincronizacion.pendiente);

    servidor.falloAcceso = null;
    await controlador.procesarPendientes();
    expect(estado('a'), EstadoSincronizacion.sincronizada);
    expect(estado('b'), EstadoSincronizacion.sincronizada);
    expect(servidor.accesos, 2);
  });

  test('con la contraseña mala hace un solo intento', () async {
    await montar([_sesion('a')]);
    servidor.falloAcceso = const ErrorServidor(FalloServidor.credenciales);
    await controlador.alGuardarSesion(_sesion('a'));
    await controlador.procesarPendientes();
    await controlador.sincronizar(historial.sesiones);
    expect(servidor.accesos, 1);
    expect(controlador.aviso, FalloServidor.credenciales.mensaje);
    expect(estado('a'), EstadoSincronizacion.pendiente);

    servidor.falloAcceso = null;
    expect(
      (await controlador.probar('https://a.es', 'a@b.es', '')).correcto,
      isTrue,
    );
    await controlador.procesarPendientes();
    expect(controlador.aviso, isNull);
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('una sesión caducada vuelve a entrar', () async {
    await montar([_sesion('a')]);
    await secretos.escribir(
      AjustesServidorRepositorio.claveSecretaSesion,
      '$_destino\nvieja',
    );
    servidor.fallosImportacion.add(
      const ErrorServidor(FalloServidor.sesionCaducada),
    );
    await controlador.alGuardarSesion(_sesion('a'));
    expect(servidor.accesos, 1);
    expect(servidor.envios, hasLength(2));
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('rechazada y papelera guardan el motivo y no se reintentan', () async {
    await montar([_sesion('a'), _sesion('b')]);
    servidor.resultados.addAll(const [
      ResultadoImportacion(estado: 'rechazada', motivo: 'Pocos puntos'),
      ResultadoImportacion(estado: 'papelera', idRemoto: 3),
    ]);
    final resumen = await controlador.sincronizar(historial.sesiones);
    expect(resumen.fallidas, 2);
    await controlador.procesarPendientes();
    expect(servidor.envios, hasLength(2));
    final motivos = historial.sesiones.map(controlador.motivoDe).join(' ');
    expect(motivos, contains('Pocos puntos'));
    expect(motivos, contains('papelera'));
  });

  test('cambiar la actividad reemplaza la ruta remota', () async {
    await montar([
      _sesion(
        'a',
        sincronizacion: const Sincronizacion(
          estado: EstadoSincronizacion.sincronizada,
          destino: _destino,
          idRemoto: 9,
        ),
      ),
    ]);
    await historial.cambiarActividad(
      historial.sesionPorId('a')!,
      Actividad.caminar,
    );
    expect(estado('a'), EstadoSincronizacion.pendiente);
    await controlador.procesarPendientes();
    expect(servidor.reemplazos, [9]);
    expect(servidor.envios.single['actividad'], 'caminar');
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('si el reemplazo ya no existe envía sin reemplazar', () async {
    await montar([
      _sesion(
        'a',
        sincronizacion: const Sincronizacion(
          estado: EstadoSincronizacion.pendiente,
          destino: _destino,
          idRemoto: 9,
        ),
      ),
    ]);
    servidor.fallosImportacion.add(
      const ErrorServidor(FalloServidor.rutaNoEncontrada),
    );
    await controlador.procesarPendientes();
    expect(servidor.reemplazos, [9, null]);
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('repetida con otra actividad se actualiza una vez', () async {
    await montar([_sesion('a')]);
    servidor.resultados.add(
      const ResultadoImportacion(
        estado: 'repetida',
        idRemoto: 5,
        actividad: 'caminar',
        reemplazable: true,
      ),
    );
    await controlador.alGuardarSesion(_sesion('a'));
    expect(servidor.reemplazos, [null, 5]);
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('borrar durante la subida no resucita la ruta', () async {
    await montar([_sesion('a')]);
    servidor.esperaImportacion = Completer<void>();
    final envio = controlador.alGuardarSesion(_sesion('a'));
    await pumpEventQueue();
    await historial.eliminar(historial.sesionPorId('a')!);
    servidor.esperaImportacion!.complete();
    await envio;
    expect(repositorio.sesiones, isEmpty);
    expect(historial.sesiones, isEmpty);
  });

  test('cambiar la actividad durante la subida vuelve a enviar', () async {
    await montar([_sesion('a')]);
    servidor.esperaImportacion = Completer<void>();
    final envio = controlador.alGuardarSesion(_sesion('a'));
    await pumpEventQueue();
    await historial.cambiarActividad(
      historial.sesionPorId('a')!,
      Actividad.caminar,
    );
    servidor.esperaImportacion!.complete();
    await envio;
    expect(servidor.envios.last['actividad'], 'caminar');
    expect(servidor.reemplazos, [null, 1]);
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('un cambio durante la lectura del historial no se pierde', () async {
    await montar([_sesion('a')]);
    final lectura = historial.cargar();
    historial.sustituir(_sesion('a').copiaCon(exportada: true));
    await lectura;
    expect(historial.sesionPorId('a')!.exportada, isTrue);
  });

  test('un fallo de disco no bloquea la cola', () async {
    await montar([_sesion('a')]);
    servidor.esperaImportacion = Completer<void>();
    servidor.fallosImportacion.add(
      const ErrorServidor(FalloServidor.demasiadoGrande),
    );
    final envio = controlador.sincronizar(historial.sesiones);
    await pumpEventQueue();
    repositorio.fallarGuardado = true;
    servidor.esperaImportacion!.complete();
    expect((await envio).fallidas, 1);
    expect(controlador.sincronizando, isFalse);

    repositorio.fallarGuardado = false;
    await controlador.procesarPendientes();
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('exportar después no pierde el estado', () async {
    await montar([_sesion('a')]);
    await controlador.alGuardarSesion(_sesion('a'));
    await historial.actualizarExportadas(intentadas: {'a'}, correctas: {'a'});
    expect(repositorio.sesiones.single.exportada, isTrue);
    expect(estado('a'), EstadoSincronizacion.sincronizada);
  });

  test('otro servidor no hereda el distintivo ni el identificador', () async {
    await montar([_sesion('a')]);
    await controlador.alGuardarSesion(_sesion('a'));
    await controlador.guardar('https://otro.es', 'a@b.es', 'x');
    expect(estado('a'), isNull);
    await controlador.sincronizar(historial.sesiones);
    expect(servidor.reemplazos.last, isNull);
  });

  test('guardar valida y probar no guarda ni envía', () async {
    await montar([], configurar: false);
    expect(await controlador.guardar('http://a.es', 'a@b.es', 'x'), isNotNull);
    expect(await controlador.guardar('https://a.es', '', 'x'), isNotNull);
    expect(await controlador.guardar('https://a.es', 'a@b.es', ''), isNotNull);
    final prueba = await controlador.probar('https://a.es', 'a@b.es', 'x');
    expect(prueba.correcto, isTrue);
    expect(controlador.configurado, isFalse);
    expect(servidor.salidas, 1);
    expect(servidor.envios, isEmpty);
    servidor.cambioPendiente = true;
    expect(
      (await controlador.probar('https://a.es', 'a@b.es', 'x')).mensaje,
      FalloServidor.cambioClavePendiente.mensaje,
    );
  });

  test('sin contraseña legible avisa y no envía', () async {
    await montar([_sesion('a')]);
    secretos.ilegible = true;
    await controlador.cargar();
    await controlador.alGuardarSesion(_sesion('a'));
    expect(controlador.aviso, SincronizacionController.sinContrasena);
    expect(servidor.accesos, 0);
    expect(estado('a'), EstadoSincronizacion.pendiente);
  });

  group('grabación', () {
    Future<Sesion?> grabar(
      ServicioUbicacionFalso ubicacion,
      GrabacionController grabacion,
    ) async {
      await grabacion.iniciar();
      for (var s = 0; s < 3; s++) {
        await ubicacion.emitir(
          PuntoGps(
            latitud: 37.3891 + s / 10000,
            longitud: -5.9845,
            tiempo: DateTime(2026, 11, 20, 10, 0, s),
            precision: 5,
          ),
        );
      }
      return grabacion.finalizar();
    }

    for (final conRed in [true, false]) {
      test('finalizar ${conRed ? 'con' : 'sin'} red', () async {
        await montar([]);
        if (!conRed) {
          servidor.falloAcceso = const ErrorServidor(FalloServidor.sinConexion);
        }
        final ubicacion = ServicioUbicacionFalso();
        Future<void>? envio;
        final grabacion = GrabacionController(
          ubicacion: ubicacion,
          repositorio: repositorio,
          alGuardar: (sesion) => envio = controlador.alGuardarSesion(sesion),
        );
        addTearDown(grabacion.dispose);
        final sesion = await grabar(ubicacion, grabacion);
        await envio;
        expect(sesion, isNotNull);
        expect(
          repositorio.sesiones.single.sincronizacion!.estado,
          conRed
              ? EstadoSincronizacion.sincronizada
              : EstadoSincronizacion.pendiente,
        );
      });
    }

    test('un borrador recuperado también se envía', () async {
      await montar([]);
      repositorio.borrador = Sesion(
        id: 'b',
        actividad: Actividad.correr,
        inicio: DateTime(2026, 11, 20),
        duracionActiva: const Duration(minutes: 5),
        puntos: [
          PuntoRuta(latitud: 37, longitud: -5, tiempo: DateTime(2026, 11, 20)),
        ],
      );
      Future<void>? envio;
      final grabacion = GrabacionController(
        ubicacion: ServicioUbicacionFalso(),
        repositorio: repositorio,
        alGuardar: (sesion) => envio = controlador.alGuardarSesion(sesion),
      );
      addTearDown(grabacion.dispose);
      await grabacion.inicializar();
      await grabacion.recuperarBorrador();
      await grabacion.finalizar();
      await envio;
      expect(servidor.envios, hasLength(1));
    });
  });
}
