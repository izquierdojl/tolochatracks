import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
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
  Future<void> montar(WidgetTester tester, List<Sesion> sesiones) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final servicio = ServicioExportacionFalso();
    final historial = HistorialController(
      repositorio: RepositorioSesionesFalso(sesiones: sesiones),
    );
    await historial.cargar();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: historial),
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
  }

  testWidgets('muestra las medias en km/h en bicicleta', (tester) async {
    await montar(tester, [_sesion(Actividad.bicicleta)]);

    expect(find.text('Media total 3,6 km/h'), findsOneWidget);
    expect(find.text('En movimiento 7,2 km/h'), findsOneWidget);
    expect(find.text('7,2 km/h'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('muestra las medias como ritmo al correr', (tester) async {
    await montar(tester, [_sesion(Actividad.correr)]);

    expect(find.text('Media total 16:40 /km'), findsOneWidget);
    expect(find.text('En movimiento 8:20 /km'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin distancia muestra guiones', (tester) async {
    await montar(tester, [_sesion(Actividad.caminar, puntos: 1)]);

    expect(find.text('Media total —'), findsOneWidget);
    expect(find.text('En movimiento —'), findsOneWidget);
  });

  testWidgets('el historial vacío no muestra medias', (tester) async {
    await montar(tester, []);

    expect(find.text('Todavía no hay rutas'), findsOneWidget);
    expect(find.textContaining('Media total'), findsNothing);
  });
}
