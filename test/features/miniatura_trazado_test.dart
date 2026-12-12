import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tolochatracks/app/theme/app_theme.dart';
import 'package:tolochatracks/core/models/punto_ruta.dart';
import 'package:tolochatracks/core/widgets/miniatura_trazado.dart';

PuntoRuta _punto(int segundo, double lat, double lng) => PuntoRuta(
  latitud: lat,
  longitud: lng,
  tiempo: DateTime(2026, 11, 20, 18).add(Duration(seconds: segundo)),
);

Future<void> _montar(WidgetTester tester, List<PuntoRuta> puntos) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.claro,
      home: Scaffold(
        body: Center(
          child: MiniaturaTrazado(
            puntos: puntos,
            iconoFallback: Icons.route,
            colorFallback: const Color(0xFF2C4F38),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('dibuja el trazado con varios puntos', (tester) async {
    await _montar(tester, [
      _punto(0, 37.3891, -5.9845),
      _punto(1, 37.3901, -5.9840),
      _punto(2, 37.3911, -5.9835),
    ]);

    expect(find.bySemanticsLabel('Trazado de la ruta'), findsOneWidget);
    expect(find.byIcon(Icons.route), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('degrada al icono con un solo punto', (tester) async {
    await _montar(tester, [_punto(0, 37.3891, -5.9845)]);

    expect(find.byIcon(Icons.route), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('una sesion larga se diezma y se pinta sin errores', (
    tester,
  ) async {
    await _montar(tester, [
      for (var s = 0; s < 10000; s++)
        _punto(s, 37.3891 + s * 0.00001, -5.9845 + s * 0.000005),
    ]);

    expect(find.bySemanticsLabel('Trazado de la ruta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
