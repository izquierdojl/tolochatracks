import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/core/models/version_release.dart';
import 'package:tolochatracks/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/acerca_de_pantalla.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';

import '../apoyo/falsos.dart';

Widget montarAcercaDe(
  ConfiguracionController configuracion,
  ActualizacionesController actualizaciones,
) {
  return MaterialApp(
    theme: AppTheme.claro,
    home: MultiProvider(
      providers: [
        ChangeNotifierProvider<ConfiguracionController>.value(
          value: configuracion,
        ),
        ChangeNotifierProvider<ActualizacionesController>.value(
          value: actualizaciones,
        ),
      ],
      child: const AcercaDePantalla(),
    ),
  );
}

Future<(ConfiguracionController, ActualizacionesController)>
crearControladores({VersionRelease? release}) async {
  PackageInfo.setMockInitialValues(
    appName: 'TolochaTracks',
    packageName: 'com.izquierdojl.tolochatracks',
    version: '0.1.0',
    buildNumber: '1',
    buildSignature: '',
  );
  SharedPreferences.setMockInitialValues({});
  final configuracion = ConfiguracionController(
    repositorio: ConfiguracionRepositorio(),
    exportacion: ServicioExportacionFalso(),
  );
  await configuracion.cargar();
  final actualizaciones = ActualizacionesController(
    servicio: ServicioActualizacionesFalso(release: release),
    instalador: ServicioInstaladorFalso(),
    configuracion: configuracion,
    versionInstalada: '0.1.0',
  );
  return (configuracion, actualizaciones);
}

void prepararPantalla(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 2400);
}

void main() {
  testWidgets('Acerca de muestra la licencia MIT y la de Inter', (
    tester,
  ) async {
    final (controlador, actualizaciones) = await crearControladores();
    addTearDown(controlador.dispose);
    addTearDown(actualizaciones.dispose);

    prepararPantalla(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(montarAcercaDe(controlador, actualizaciones));
    await tester.pumpAndSettle();

    final tituloMit = find.text('Código con licencia MIT');
    await tester.scrollUntilVisible(tituloMit, 200);
    expect(tituloMit, findsOneWidget);
    expect(find.textContaining('archivo LICENSE'), findsOneWidget);

    final licenciaInter = find.textContaining('SIL Open Font License 1.1');
    await tester.scrollUntilVisible(licenciaInter, 200);
    expect(licenciaInter, findsOneWidget);
  });

  testWidgets('el resumen de privacidad menciona la consulta a GitHub', (
    tester,
  ) async {
    final (controlador, actualizaciones) = await crearControladores();
    addTearDown(controlador.dispose);
    addTearDown(actualizaciones.dispose);

    prepararPantalla(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(montarAcercaDe(controlador, actualizaciones));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('consultar en GitHub cuál es la última versión'),
      findsOneWidget,
    );
    expect(
      find.textContaining('sin enviar rutas ni datos personales'),
      findsOneWidget,
    );
  });

  testWidgets('comprobar estando al día lo dice en pantalla', (tester) async {
    final (controlador, actualizaciones) = await crearControladores(
      release: releaseDePrueba(version: '0.1.0'),
    );
    addTearDown(controlador.dispose);
    addTearDown(actualizaciones.dispose);

    prepararPantalla(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(montarAcercaDe(controlador, actualizaciones));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Comprobar ahora'));
    await tester.tap(find.text('Comprobar ahora'));
    await tester.pumpAndSettle();

    expect(find.text('Ya estás en la última versión.'), findsOneWidget);
  });

  testWidgets('comprobar con versión nueva ofrece actualizar', (tester) async {
    final (controlador, actualizaciones) = await crearControladores(
      release: releaseDePrueba(version: '0.2.0'),
    );
    addTearDown(controlador.dispose);
    addTearDown(actualizaciones.dispose);

    prepararPantalla(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(montarAcercaDe(controlador, actualizaciones));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Comprobar ahora'));
    await tester.tap(find.text('Comprobar ahora'));
    await tester.pumpAndSettle();

    expect(find.textContaining('v0.2.0 está disponible'), findsOneWidget);
    expect(find.text('Actualizar'), findsOneWidget);
  });

  testWidgets('comprobar sin red muestra el aviso de conexión', (tester) async {
    final (controlador, actualizaciones) = await crearControladores();
    addTearDown(controlador.dispose);
    addTearDown(actualizaciones.dispose);

    prepararPantalla(tester);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(montarAcercaDe(controlador, actualizaciones));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Comprobar ahora'));
    await tester.tap(find.text('Comprobar ahora'));
    await tester.pumpAndSettle();

    expect(find.textContaining('conexión'), findsWidgets);
    expect(find.text('Comprobar ahora'), findsOneWidget);
  });
}
