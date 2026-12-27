import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/app/shell/shell_controller.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/sesion.dart';
import 'package:tolochatracks/core/models/sincronizacion.dart';
import 'package:tolochatracks/core/servicios/servidor.dart';
import 'package:tolochatracks/features/compartir/ui/compartir_controller.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_pantalla.dart';
import 'package:tolochatracks/features/exportacion/ui/exportacion_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/historial_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/historial_pantalla.dart';
import 'package:tolochatracks/features/sincronizacion/data/ajustes_servidor_repositorio.dart';
import 'package:tolochatracks/features/sincronizacion/ui/sincronizacion_controller.dart';

import '../apoyo/falsos.dart';

const _destino = 'https://a.es|a@b.es';

Sesion _sesion(
  String id, {
  EstadoSincronizacion? estado,
  String? motivo,
  bool exportada = false,
}) => Sesion(
  id: id,
  actividad: Actividad.correr,
  inicio: DateTime(2026, 11, 20, 18),
  fin: DateTime(2026, 11, 20, 19),
  duracionActiva: const Duration(minutes: 30),
  puntos: const [],
  exportada: exportada,
  sincronizacion: estado == null
      ? null
      : Sincronizacion(
          estado: estado,
          destino: _destino,
          motivo: motivo,
          idRemoto: estado == EstadoSincronizacion.sincronizada ? 1 : null,
        ),
);

class _Montaje {
  late ServicioServidorFalso servidor;
  late SincronizacionController sincronizacion;
  late AlmacenSecretoFalso secretos;
}

Future<_Montaje> _montar(
  WidgetTester tester, {
  required Widget pantalla,
  List<Sesion> sesiones = const [],
  bool configurado = true,
  Size tamano = const Size(600, 2400),
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = tamano;
  addTearDown(tester.view.reset);
  final montaje = _Montaje()
    ..servidor = ServicioServidorFalso()
    ..secretos = AlmacenSecretoFalso();
  final repositorio = RepositorioSesionesFalso(sesiones: sesiones);
  final historial = HistorialController(repositorio: repositorio);
  await historial.cargar();
  final ajustes = AjustesServidorRepositorio(secretos: montaje.secretos);
  if (configurado) {
    await ajustes.guardar(
      const ConfiguracionServidor(url: 'https://a.es', correo: 'a@b.es'),
      'secreta',
    );
  }
  montaje.sincronizacion = SincronizacionController(
    repositorio: repositorio,
    ajustes: ajustes,
    servicio: montaje.servidor,
    alActualizar: historial.sustituir,
  );
  await montaje.sincronizacion.cargar();
  final exportacion = ServicioExportacionFalso();
  final configuracion = ConfiguracionController(
    repositorio: ConfiguracionRepositorio(),
    exportacion: exportacion,
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: historial),
        ChangeNotifierProvider.value(value: configuracion),
        ChangeNotifierProvider<SincronizacionController?>.value(
          value: montaje.sincronizacion,
        ),
        ChangeNotifierProvider(create: (_) => ShellController()),
        ChangeNotifierProvider(
          create: (_) => ExportacionController(
            servicio: exportacion,
            configuracion: configuracion,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              CompartirController(servicio: ServicioCompartirFalso()),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.oscuro,
        home: Scaffold(body: pantalla),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return montaje;
}

Future<void> _rellenar(
  WidgetTester tester, {
  String url = 'https://a.es',
  String correo = 'a@b.es',
  String contrasena = 'secreta',
}) async {
  await tester.enterText(find.byKey(const Key('servidor-url')), url);
  await tester.enterText(find.byKey(const Key('servidor-correo')), correo);
  await tester.enterText(
    find.byKey(const Key('servidor-contrasena')),
    contrasena,
  );
}

Future<void> _pulsar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.pumpAndSettle();
  await tester.tap(find.text(texto));
  await tester.pumpAndSettle();
}

void main() {
  group('Ajustes', () {
    testWidgets('valida, guarda y quita el servidor', (tester) async {
      final montaje = await _montar(
        tester,
        pantalla: const ConfiguracionPantalla(),
        configurado: false,
      );
      expect(find.text('Quitar servidor'), findsNothing);
      expect(find.textContaining('se enviará sola'), findsOneWidget);

      await _rellenar(tester, url: 'http://a.es');
      await _pulsar(tester, 'Guardar');
      expect(find.textContaining('tiene que empezar por'), findsOneWidget);
      expect(montaje.sincronizacion.configurado, isFalse);

      await _rellenar(tester);
      await _pulsar(tester, 'Guardar');
      expect(find.text('Servidor guardado.'), findsOneWidget);
      expect(montaje.sincronizacion.configurado, isTrue);

      await _pulsar(tester, 'Quitar servidor');
      await _pulsar(tester, 'Quitar');
      expect(montaje.sincronizacion.configurado, isFalse);
      expect(montaje.secretos.valores, isEmpty);
    });

    testWidgets('pide reescribir una contraseña ilegible', (tester) async {
      final montaje = await _montar(
        tester,
        pantalla: const ConfiguracionPantalla(),
      );
      montaje.secretos.ilegible = true;
      await montaje.sincronizacion.cargar();
      await tester.pumpAndSettle();
      expect(find.text(SincronizacionController.sinContrasena), findsOneWidget);
      expect(find.text('secreta'), findsNothing);
    });

    testWidgets('probar muestra progreso y el resultado', (tester) async {
      final montaje = await _montar(
        tester,
        pantalla: const ConfiguracionPantalla(),
        configurado: false,
      );
      await _rellenar(tester);
      montaje.servidor.esperaAcceso = Completer<void>();
      await tester.ensureVisible(find.text('Probar servicio…'));
      await tester.tap(find.text('Probar servicio…'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.text('Probar servicio…'), warnIfMissed: false);
      montaje.servidor.esperaAcceso!.complete();
      await tester.pumpAndSettle();
      expect(montaje.servidor.accesos, 1);
      expect(
        find.textContaining('Servicio configurado correctamente'),
        findsOneWidget,
      );
      expect(montaje.sincronizacion.configurado, isFalse);

      montaje.servidor.esperaAcceso = null;
      for (final fallo in [
        FalloServidor.sinConexion,
        FalloServidor.certificado,
        FalloServidor.noEsServidor,
        FalloServidor.credenciales,
        FalloServidor.cuentaDesactivada,
        FalloServidor.demasiadosIntentos,
        FalloServidor.requiereHttps,
      ]) {
        montaje.servidor.falloAcceso = ErrorServidor(fallo);
        await _pulsar(tester, 'Probar servicio…');
        expect(find.text(fallo.mensaje), findsOneWidget);
      }
      montaje.servidor.falloAcceso = null;
      montaje.servidor.cambioPendiente = true;
      await _pulsar(tester, 'Probar servicio…');
      expect(
        find.text(FalloServidor.cambioClavePendiente.mensaje),
        findsOneWidget,
      );
    });
  });

  group('Historial', () {
    testWidgets('sin servidor no hay nada de sincronización', (tester) async {
      await _montar(
        tester,
        pantalla: const HistorialPantalla(),
        sesiones: [_sesion('a', estado: EstadoSincronizacion.sincronizada)],
        configurado: false,
      );
      expect(find.textContaining('incroniz'), findsNothing);
      expect(find.byIcon(Icons.cloud_done_outlined), findsNothing);
    });

    testWidgets('distintivos y sincronizar pendientes en 320 px', (
      tester,
    ) async {
      final montaje = await _montar(
        tester,
        pantalla: const HistorialPantalla(),
        tamano: const Size(320, 900),
        sesiones: [
          _sesion(
            'a',
            estado: EstadoSincronizacion.sincronizada,
            exportada: true,
          ),
          _sesion('b', estado: EstadoSincronizacion.pendiente),
          _sesion('c'),
        ],
      );
      expect(find.byTooltip('Sincronizada con el servidor'), findsOneWidget);
      expect(find.byTooltip('Exportada a disco'), findsOneWidget);
      expect(find.byTooltip('Pendiente de sincronizar'), findsOneWidget);
      expect(tester.takeException(), isNull);

      montaje.servidor.esperaImportacion = Completer<void>();
      await tester.tap(find.text('Sincronizar pendientes (2)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.text('Sincronizando 0/2'), findsOneWidget);
      montaje.servidor.esperaImportacion!.complete();
      await tester.pumpAndSettle();
      expect(find.text('2 rutas sincronizadas.'), findsOneWidget);
      expect(find.text('Todo sincronizado'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('el detalle muestra el motivo y permite sincronizar', (
      tester,
    ) async {
      await _montar(
        tester,
        pantalla: const HistorialPantalla(),
        sesiones: [
          _sesion(
            'a',
            estado: EstadoSincronizacion.rechazada,
            motivo: 'Pocos puntos',
          ),
        ],
      );
      await tester.tap(find.textContaining('20 nov 2026'));
      await tester.pumpAndSettle();
      expect(find.text('No aceptada por el servidor'), findsOneWidget);
      expect(find.text('Pocos puntos'), findsOneWidget);

      await _pulsar(tester, 'Sincronizar');
      expect(find.text('Sincronizada con el servidor'), findsOneWidget);
      expect(find.text('1 ruta sincronizada.'), findsOneWidget);
      expect(find.text('Sincronizar'), findsNothing);

      await tester.tap(find.byTooltip('Más acciones'));
      await tester.pumpAndSettle();
      await _pulsar(tester, 'Eliminar ruta');
      expect(find.text('La copia del servidor no se borra.'), findsOneWidget);
    });
  });
}
