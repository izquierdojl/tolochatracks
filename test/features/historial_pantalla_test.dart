import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tolochatracks/app/shell/seccion_app.dart';
import 'package:tolochatracks/app/shell/shell_controller.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/punto_ruta.dart';
import 'package:tolochatracks/core/models/sesion.dart';
import 'package:tolochatracks/features/compartir/ui/compartir_controller.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochatracks/features/exportacion/ui/exportacion_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/historial_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/historial_pantalla.dart';

import '../apoyo/falsos.dart';

Sesion _sesion(Actividad actividad, {int puntos = 101}) {
  final inicio = DateTime(2026, 11, 20, 18);
  return Sesion(
    id: 'medias',
    actividad: actividad,
    inicio: inicio,
    fin: inicio.add(const Duration(seconds: 200)),
    duracionActiva: const Duration(seconds: 100),
    exportada: true,
    puntos: [
      for (var s = 0; s < puntos; s++)
        PuntoRuta(
          latitud: 37.3891 + s * 2 / 111195,
          longitud: -5.9845,
          tiempo: inicio.add(Duration(seconds: s)),
          precision: 5,
          velocidad: 2,
        ),
    ],
  );
}

void main() {
  Future<ShellController> montar(
    WidgetTester tester,
    List<Sesion> sesiones,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final servicio = ServicioExportacionFalso();
    final historial = HistorialController(
      repositorio: RepositorioSesionesFalso(sesiones: sesiones),
    );
    await historial.cargar();
    final shell = ShellController();
    addTearDown(shell.dispose);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: historial),
          ChangeNotifierProvider.value(value: shell),
          ChangeNotifierProvider(
            create: (_) => ExportacionController(
              servicio: servicio,
              configuracion: ConfiguracionController(
                repositorio: ConfiguracionRepositorio(),
                exportacion: servicio,
              ),
            ),
          ),
          ChangeNotifierProvider(
            create: (_) =>
                CompartirController(servicio: ServicioCompartirFalso()),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.claro,
          home: const Scaffold(body: HistorialPantalla()),
        ),
      ),
    );
    return shell;
  }

  for (final actividad in [Actividad.bicicleta, Actividad.correr]) {
    testWidgets('la tarjeta de ${actividad.name} muestra solo la media total', (
      tester,
    ) async {
      await montar(tester, [_sesion(actividad)]);

      expect(find.text('3,6 km/h'), findsOneWidget);
      expect(find.text('7,2 km/h'), findsNothing);
      expect(find.textContaining('/km'), findsNothing);
      expect(find.textContaining('movimiento'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('sin distancia muestra un guion', (tester) async {
    await montar(tester, [_sesion(Actividad.caminar, puntos: 1)]);

    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('el historial vacío no muestra medias', (tester) async {
    await montar(tester, []);

    expect(find.text('Todavía no hay rutas'), findsOneWidget);
    expect(find.textContaining('km/h'), findsNothing);
  });

  testWidgets('el estado vacío ofrece empezar la primera ruta', (tester) async {
    final shell = await montar(tester, []);

    expect(find.text('Empezar mi primera ruta'), findsOneWidget);
    await tester.tap(find.text('Empezar mi primera ruta'));
    await tester.pump();

    expect(shell.seccion, SeccionApp.grabar);
    expect(tester.takeException(), isNull);
  });
}
