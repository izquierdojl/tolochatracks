import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochatracks/core/servicios/ubicacion.dart';
import 'package:tolochatracks/features/grabacion/ui/grabacion_controller.dart';
import 'package:tolochatracks/features/grabacion/ui/widgets/estadisticas_grabacion.dart';

import '../apoyo/falsos.dart';

void main() {
  late ServicioUbicacionFalso ubicacion;
  late GrabacionController controlador;

  setUp(() {
    ubicacion = ServicioUbicacionFalso();
    controlador = GrabacionController(
      ubicacion: ubicacion,
      repositorio: RepositorioSesionesFalso(),
    );
  });

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              ListenableBuilder(
                listenable: controlador,
                builder: (_, _) =>
                    EstadisticasGrabacion(controlador: controlador),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> grabar(WidgetTester tester, {double? altitud}) async {
    await controlador.iniciar();
    for (var i = 0; i < 2; i++) {
      await ubicacion.emitir(
        PuntoGps(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: DateTime.now().add(Duration(seconds: i)),
          altitud: altitud,
          precision: 5,
        ),
      );
    }
    await tester.pump();
  }

  Future<void> cerrar(WidgetTester tester) async {
    await tester.runAsync(() async {
      controlador.dispose();
      await ubicacion.cerrar();
    });
  }

  testWidgets('grabando muestra la altitud actual', (tester) async {
    await montar(tester);
    await grabar(tester, altitud: 452.6);

    expect(controlador.estado, EstadoGrabacion.grabando);
    expect(find.text('Altitud'), findsOneWidget);
    expect(find.text('453 m'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cerrar(tester);
  });

  testWidgets('en pausa conserva la última altitud', (tester) async {
    await montar(tester);
    await grabar(tester, altitud: 452.6);
    await tester.runAsync(controlador.pausar);
    await tester.pump();

    expect(controlador.estado, EstadoGrabacion.pausado);
    expect(find.text('453 m'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('sin medida de altitud muestra un guion', (tester) async {
    await montar(tester);
    await grabar(tester);

    expect(controlador.puntos, isNotEmpty);
    final celda = find.ancestor(
      of: find.text('Altitud'),
      matching: find.byType(Column),
    );
    expect(
      find.descendant(of: celda.first, matching: find.text('—')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await cerrar(tester);
  });
}
