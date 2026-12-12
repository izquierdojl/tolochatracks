import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/configuracion_parciales.dart';
import 'package:tolochatracks/core/models/modo_actuacion_grabacion.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_pantalla.dart';

import '../apoyo/falsos.dart';

void main() {
  testWidgets('cambia los parciales desde Ajustes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: ServicioExportacionFalso(),
    );
    addTearDown(controlador.dispose);
    await controlador.cargar();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro,
        home: ChangeNotifierProvider<ConfiguracionController>.value(
          value: controlador,
          child: const Scaffold(body: ConfiguracionPantalla()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final tile = find.text('Parciales por defecto');
    await tester.ensureVisible(tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.text('Por tiempo'), findsOneWidget);
    await tester.tap(find.text('Por tiempo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('selector-parciales-listo')));
    await tester.pumpAndSettle();

    expect(
      controlador.parciales,
      ConfiguracionParciales.tiempo(const Duration(minutes: 15)),
    );
    expect(find.text('Cada 15 min'), findsOneWidget);
  });

  testWidgets('el interruptor de actualizaciones persiste y se explica', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: ServicioExportacionFalso(),
    );
    addTearDown(controlador.dispose);
    await controlador.cargar();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro,
        home: ChangeNotifierProvider<ConfiguracionController>.value(
          value: controlador,
          child: const Scaffold(body: ConfiguracionPantalla()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final interruptor = find.text('Comprobar actualizaciones al abrir la app');
    await tester.ensureVisible(interruptor);
    expect(find.textContaining('Puedes desactivarlo'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(controlador.comprobarActualizaciones, isFalse);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isFalse);
  });

  testWidgets('elige la actividad por defecto desde Ajustes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: ServicioExportacionFalso(),
    );
    addTearDown(controlador.dispose);
    await controlador.cargar();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro,
        home: ChangeNotifierProvider<ConfiguracionController>.value(
          value: controlador,
          child: const Scaffold(body: ConfiguracionPantalla()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Actividad por defecto'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.selected == true &&
            w.properties.label == 'Correr',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Bicicleta'));
    await tester.pumpAndSettle();

    expect(controlador.actividadPorDefecto, Actividad.bicicleta);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.selected == true &&
            w.properties.label == 'Bicicleta',
      ),
      findsOneWidget,
    );
  });

  testWidgets('el modo de actuación por defecto es Automático y persiste', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final controlador = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: ServicioExportacionFalso(),
    );
    addTearDown(controlador.dispose);
    await controlador.cargar();

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 2400);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.oscuro,
        home: ChangeNotifierProvider<ConfiguracionController>.value(
          value: controlador,
          child: const Scaffold(body: ConfiguracionPantalla()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final avisar = find.text('Avisar');
    await tester.ensureVisible(avisar);
    expect(
      find.textContaining('no se puede distinguir un coche'),
      findsWidgets,
    );
    expect(
      tester
          .widget<SegmentedButton<ModoActuacionGrabacion>>(
            find.byType(SegmentedButton<ModoActuacionGrabacion>),
          )
          .selected,
      {ModoActuacionGrabacion.automatico},
    );

    await tester.tap(avisar);
    await tester.pumpAndSettle();
    expect(controlador.modoActuacion, ModoActuacionGrabacion.avisar);

    final recargado = await ConfiguracionRepositorio().cargar();
    expect(recargado.modoActuacion, ModoActuacionGrabacion.avisar);
  });
}
