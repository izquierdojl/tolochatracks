import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochatracks/features/actualizaciones/ui/aviso_actualizacion.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';

import '../apoyo/falsos.dart';

typedef EntornoPrueba = ({
  ConfiguracionController configuracion,
  ActualizacionesController actualizaciones,
  ServicioActualizacionesFalso servicioActualizaciones,
  ServicioInstaladorFalso servicioInstalador,
});

Future<EntornoPrueba> crearEntorno() async {
  SharedPreferences.setMockInitialValues({});
  final configuracion = ConfiguracionController(
    repositorio: ConfiguracionRepositorio(),
    exportacion: ServicioExportacionFalso(),
  );
  await configuracion.cargar();
  final servicioActualizaciones = ServicioActualizacionesFalso(
    release: releaseDePrueba(),
  );
  final servicioInstalador = ServicioInstaladorFalso();
  final actualizaciones = ActualizacionesController(
    servicio: servicioActualizaciones,
    instalador: servicioInstalador,
    configuracion: configuracion,
    versionInstalada: '0.10.1',
  );
  await actualizaciones.comprobarManual();
  return (
    configuracion: configuracion,
    actualizaciones: actualizaciones,
    servicioActualizaciones: servicioActualizaciones,
    servicioInstalador: servicioInstalador,
  );
}

Widget montarAviso(EntornoPrueba entorno, {required bool sesionActiva}) {
  return MaterialApp(
    theme: AppTheme.claro,
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<ConfiguracionController>.value(
          value: entorno.configuracion,
        ),
        ChangeNotifierProvider<ActualizacionesController>.value(
          value: entorno.actualizaciones,
        ),
      ],
      child: Scaffold(body: AvisoActualizacion(sesionActiva: sesionActiva)),
    ),
  );
}

void main() {
  testWidgets('el aviso no se muestra durante una grabación', (tester) async {
    final entorno = await crearEntorno();
    addTearDown(entorno.configuracion.dispose);
    addTearDown(entorno.actualizaciones.dispose);

    await tester.pumpWidget(montarAviso(entorno, sesionActiva: true));
    await tester.pumpAndSettle();
    expect(find.text('Nueva versión disponible'), findsNothing);

    await tester.pumpWidget(montarAviso(entorno, sesionActiva: false));
    await tester.pumpAndSettle();
    expect(find.text('Nueva versión disponible'), findsOneWidget);
  });

  testWidgets('«Ahora no» oculta el aviso', (tester) async {
    final entorno = await crearEntorno();
    addTearDown(entorno.configuracion.dispose);
    addTearDown(entorno.actualizaciones.dispose);

    await tester.pumpWidget(montarAviso(entorno, sesionActiva: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva versión disponible'), findsNothing);
    expect(entorno.actualizaciones.hayActualizacion, isTrue);
  });

  testWidgets('«No avisar» persiste la versión descartada', (tester) async {
    final entorno = await crearEntorno();
    addTearDown(entorno.configuracion.dispose);
    addTearDown(entorno.actualizaciones.dispose);

    await tester.pumpWidget(montarAviso(entorno, sesionActiva: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('No avisar de esta versión'));
    await tester.pumpAndSettle();

    expect(find.text('Nueva versión disponible'), findsNothing);
    expect(entorno.configuracion.versionActualizacionDescartada, 'v0.11.0');
  });

  testWidgets('cancelar la descarga desde el diálogo no instala', (
    tester,
  ) async {
    final entorno = await crearEntorno();
    addTearDown(entorno.configuracion.dispose);
    addTearDown(entorno.actualizaciones.dispose);
    final espera = Completer<void>();
    entorno.servicioActualizaciones.esperaDescarga = espera;

    await tester.pumpWidget(montarAviso(entorno, sesionActiva: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Actualizar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Descargando actualización'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    espera.complete();
    await tester.pumpAndSettle();

    expect(entorno.servicioInstalador.instaladoresAbiertos, isEmpty);
    expect(entorno.actualizaciones.descargando, isFalse);
    expect(find.textContaining('Descargando actualización'), findsNothing);
  });
}
