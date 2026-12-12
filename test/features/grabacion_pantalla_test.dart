import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/core/models/modo_actuacion_grabacion.dart';
import 'package:tolochatracks/core/models/proveedor_mapas.dart';
import 'package:tolochatracks/core/servicios/ubicacion.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochatracks/features/grabacion/ui/grabacion_controller.dart';
import 'package:tolochatracks/features/grabacion/ui/grabacion_pantalla.dart';

import '../apoyo/falsos.dart';

const _metroPorGrado = 111195.0;
final _t0 = DateTime(2026, 11, 20, 18);

void main() {
  Future<ConfiguracionController> configuracionSinMapas() async {
    final configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: ServicioExportacionFalso(),
    );
    addTearDown(configuracion.dispose);
    await configuracion.cargar();
    await configuracion.cambiarProveedorMapas(ProveedorMapas.ninguno);
    return configuracion;
  }

  Future<void> montar(
    WidgetTester tester,
    GrabacionController grabacion,
    ConfiguracionController configuracion,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.claro,
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<GrabacionController>.value(value: grabacion),
            ChangeNotifierProvider<ConfiguracionController>.value(
              value: configuracion,
            ),
          ],
          child: const Scaffold(body: GrabacionPantalla()),
        ),
      ),
    );
    await tester.pump();
  }

  PuntoGps punto(int segundo, double metros, double velocidad) => PuntoGps(
    latitud: 37.3891 + metros / _metroPorGrado,
    longitud: -5.9845,
    tiempo: _t0.add(Duration(seconds: segundo)),
    precision: 5,
    velocidad: velocidad,
  );

  testWidgets('la pausa automática se muestra en la pantalla de grabación', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final ubicacion = ServicioUbicacionFalso();
    final grabacion = GrabacionController(
      ubicacion: ubicacion,
      repositorio: RepositorioSesionesFalso(),
    );
    addTearDown(() async {
      grabacion.dispose();
      await ubicacion.cerrar();
    });
    final configuracion = await configuracionSinMapas();

    await tester.runAsync(() async {
      await grabacion.iniciar();
      await ubicacion.emitir(punto(0, 0, 0));
      await ubicacion.emitir(punto(0, 0, 0));
      for (var s = 1; s <= 10; s++) {
        await ubicacion.emitir(punto(s, s * 1.4, 1.4));
      }
      for (var s = 12; s <= 82; s += 2) {
        await ubicacion.emitir(punto(s, 14, 0.1));
      }
      await Future<void>.delayed(Duration.zero);
    });
    expect(grabacion.estado, EstadoGrabacion.pausadoAutomatico);

    await montar(tester, grabacion, configuracion);
    expect(
      find.textContaining('Pausa automática: sin movimiento'),
      findsOneWidget,
    );
    expect(find.textContaining('Reanudar'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el modo Avisar muestra la banda sin pausar la grabación', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final ubicacion = ServicioUbicacionFalso();
    final grabacion = GrabacionController(
      ubicacion: ubicacion,
      repositorio: RepositorioSesionesFalso(),
      modoActuacion: () => ModoActuacionGrabacion.avisar,
    );
    addTearDown(() async {
      grabacion.dispose();
      await ubicacion.cerrar();
    });
    final configuracion = await configuracionSinMapas();

    await tester.runAsync(() async {
      await grabacion.iniciar();
      await ubicacion.emitir(punto(0, 0, 0));
      await ubicacion.emitir(punto(0, 0, 0));
      for (var s = 1; s <= 10; s++) {
        await ubicacion.emitir(punto(s, s * 1.4, 1.4));
      }
      for (var s = 12; s <= 82; s += 2) {
        await ubicacion.emitir(punto(s, 14, 0.1));
      }
      await Future<void>.delayed(Duration.zero);
    });
    expect(grabacion.estado, EstadoGrabacion.grabando);
    expect(grabacion.avisoInmovilidad, isTrue);

    await montar(tester, grabacion, configuracion);
    expect(
      find.textContaining('Sin movimiento y la grabación sigue activa'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'los controles principales quedan visibles en pantalla baja sin scroll',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final ubicacion = ServicioUbicacionFalso();
      final grabacion = GrabacionController(
        ubicacion: ubicacion,
        repositorio: RepositorioSesionesFalso(),
      );
      addTearDown(() async {
        grabacion.dispose();
        await ubicacion.cerrar();
      });
      final configuracion = await configuracionSinMapas();

      await tester.runAsync(() async {
        await grabacion.iniciar();
        await ubicacion.emitir(punto(0, 0, 0));
        await ubicacion.emitir(punto(0, 0, 0));
        for (var s = 1; s <= 10; s++) {
          await ubicacion.emitir(punto(s, s * 1.4, 1.4));
        }
        await Future<void>.delayed(Duration.zero);
      });
      expect(grabacion.estado, EstadoGrabacion.grabando);

      await montar(tester, grabacion, configuracion);
      tester.view.physicalSize = const Size(360, 640);
      await tester.pump();

      expect(find.text('Pausar'), findsOneWidget);
      expect(find.text('Finalizar'), findsOneWidget);
      final rect = tester.getRect(find.text('Finalizar'));
      expect(rect.bottom, lessThanOrEqualTo(640));
      expect(tester.takeException(), isNull);
    },
  );
}
