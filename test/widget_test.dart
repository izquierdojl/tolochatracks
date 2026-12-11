import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tolochatracks/core/models/actividad.dart';
import 'package:tolochatracks/core/models/configuracion_parciales.dart';
import 'package:tolochatracks/core/models/perfil_gps.dart';
import 'package:tolochatracks/core/models/punto_ruta.dart';
import 'package:tolochatracks/core/models/sesion.dart';
import 'package:tolochatracks/core/servicios/ubicacion.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/core/models/proveedor_mapas.dart';
import 'package:tolochatracks/features/actualizaciones/ui/actualizaciones_controller.dart';
import 'package:tolochatracks/features/compartir/ui/compartir_controller.dart';
import 'package:tolochatracks/features/configuracion/data/configuracion_repositorio.dart';
import 'package:tolochatracks/features/configuracion/ui/configuracion_controller.dart';
import 'package:tolochatracks/features/exportacion/ui/exportacion_controller.dart';
import 'package:tolochatracks/features/grabacion/ui/grabacion_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/historial_controller.dart';
import 'package:tolochatracks/features/sesiones/ui/widgets/mapa_ruta.dart';
import 'package:tolochatracks/main.dart';

import 'apoyo/falsos.dart';

class ControllersApp {
  ControllersApp({
    required this.historial,
    required this.grabacion,
    required this.repositorio,
    required this.ubicacion,
    required this.configuracion,
    required this.exportacion,
    required this.servicioExportacion,
    required this.compartir,
    required this.servicioCompartir,
  });

  final HistorialController historial;
  final GrabacionController grabacion;
  final RepositorioSesionesFalso repositorio;
  final ServicioUbicacionFalso ubicacion;
  final ConfiguracionController configuracion;
  final ExportacionController exportacion;
  final ServicioExportacionFalso servicioExportacion;
  final CompartirController compartir;
  final ServicioCompartirFalso servicioCompartir;
  bool _disposed = false;

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    grabacion.dispose();
    historial.dispose();
    configuracion.dispose();
    exportacion.dispose();
    compartir.dispose();
    await ubicacion.cerrar();
  }
}

Sesion sesionDePrueba({
  String id = 'compartir',
  bool conPuntos = true,
  bool exportada = false,
}) {
  final inicio = DateTime(2026, 11, 20, 18);
  return Sesion(
    id: id,
    actividad: Actividad.correr,
    inicio: inicio,
    fin: inicio.add(const Duration(minutes: 20)),
    duracionActiva: const Duration(minutes: 19),
    exportada: exportada,
    puntos: conPuntos
        ? [
            PuntoRuta(
              latitud: 37.3891,
              longitud: -5.9845,
              tiempo: inicio,
              precision: 5,
            ),
          ]
        : const [],
  );
}

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'TolochaTracks',
      packageName: 'com.izquierdojl.tolochatracks',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<ControllersApp> bombearApp(
    WidgetTester tester, {
    RepositorioSesionesFalso? repositorio,
    ServicioUbicacionFalso? ubicacion,
    ServicioExportacionFalso? servicioExportacion,
    ServicioCompartirFalso? servicioCompartir,
  }) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = repositorio ?? RepositorioSesionesFalso();
    final servicio = ubicacion ?? ServicioUbicacionFalso();
    final exportacionServicio =
        servicioExportacion ?? ServicioExportacionFalso();
    final compartirServicio = servicioCompartir ?? ServicioCompartirFalso();
    final configuracion = ConfiguracionController(
      repositorio: ConfiguracionRepositorio(),
      exportacion: exportacionServicio,
    );
    final exportacion = ExportacionController(
      servicio: exportacionServicio,
      configuracion: configuracion,
    );
    final compartir = CompartirController(servicio: compartirServicio);
    final actualizaciones = ActualizacionesController(
      servicio: ServicioActualizacionesFalso(),
      instalador: ServicioInstaladorFalso(),
      configuracion: configuracion,
      versionInstalada: '0.10.1',
    );
    addTearDown(actualizaciones.dispose);
    final historial = HistorialController(repositorio: repo);
    final grabacion = GrabacionController(
      ubicacion: servicio,
      repositorio: repo,
      ahora: () => DateTime(2026, 11, 20, 21, 30),
    );
    await historial.cargar();
    await grabacion.inicializar();
    await configuracion.cargar();
    grabacion.aplicarActividadPorDefecto(configuracion.actividadPorDefecto);
    configuracion.addListener(
      () => grabacion.aplicarActividadPorDefecto(
        configuracion.actividadPorDefecto,
      ),
    );
    final app = ControllersApp(
      historial: historial,
      grabacion: grabacion,
      repositorio: repo,
      ubicacion: servicio,
      configuracion: configuracion,
      exportacion: exportacion,
      servicioExportacion: exportacionServicio,
      compartir: compartir,
      servicioCompartir: compartirServicio,
    );
    addTearDown(app.dispose);
    await tester.pumpWidget(
      TolochaTracksApp(
        historial: historial,
        grabacion: grabacion,
        configuracion: configuracion,
        exportacion: exportacion,
        compartir: compartir,
        actualizaciones: actualizaciones,
      ),
    );
    await tester.pumpAndSettle();
    return app;
  }

  Future<void> irAGraficos(WidgetTester tester) async {
    for (var intento = 0; intento < 6; intento++) {
      if (find.text('Gráficos').evaluate().isNotEmpty) return;
      await tester.drag(find.byType(ListView).first, const Offset(0, -420));
      await tester.pump(const Duration(milliseconds: 350));
    }
  }

  testWidgets('el shell arranca en Grabar y permite abrir Historial', (
    tester,
  ) async {
    await bombearApp(tester);

    expect(find.text('Nueva ruta'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('Todavía no hay rutas'), findsOneWidget);
  });

  testWidgets('la cabecera muestra la marca TolochaTracks', (tester) async {
    await bombearApp(tester);

    expect(find.text('TolochaTracks'), findsOneWidget);
  });

  testWidgets('el selector de actividad está disponible al empezar', (
    tester,
  ) async {
    await bombearApp(tester);

    expect(find.text('Correr'), findsWidgets);
    expect(find.text('Senderismo'), findsOneWidget);
    expect(find.text('Bicicleta'), findsOneWidget);
    expect(find.text('Empezar'), findsOneWidget);
  });

  testWidgets('la pantalla pasa a grabando con un punto', (tester) async {
    final app = await bombearApp(tester);

    await tester.ensureVisible(find.text('Empezar'));
    await tester.tap(find.text('Empezar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(app.grabacion.estado, EstadoGrabacion.grabando);
    await tester.pump();
    expect(find.text('Buscando señal GPS'), findsOneWidget);
    expect(find.textContaining('Aún no hay señal suficiente'), findsOneWidget);
    await app.ubicacion.emitir(
      PuntoGps(
        latitud: 37.3891,
        longitud: -5.9845,
        tiempo: DateTime(2026, 11, 20, 21, 30),
        altitud: 12,
        precision: 5,
      ),
    );
    await app.ubicacion.emitir(
      PuntoGps(
        latitud: 37.3891,
        longitud: -5.9845,
        tiempo: DateTime(2026, 11, 20, 21, 30),
        altitud: 12,
        precision: 5,
      ),
    );
    await tester.pump();
    expect(find.textContaining('Grabando'), findsOneWidget);
    expect(find.textContaining('±5 m'), findsOneWidget);
    expect(find.text('Pausar'), findsOneWidget);
    expect(find.byType(MapaRuta), findsOneWidget);
    expect(app.grabacion.estado, EstadoGrabacion.grabando);

    expect(find.text('Pausar'), findsOneWidget);
    await tester.ensureVisible(find.text('Pausar'));
    expect(find.text('Finalizar'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await app.dispose();
  });

  testWidgets('muestra el borrador pendiente y permite recuperarlo', (
    tester,
  ) async {
    final repositorio = RepositorioSesionesFalso(
      borrador: Sesion(
        id: 'borrador',
        actividad: Actividad.senderismo,
        inicio: DateTime(2026, 11, 20, 18),
        duracionActiva: const Duration(minutes: 25),
        puntos: const [],
      ),
    );
    final app = await bombearApp(tester, repositorio: repositorio);

    expect(find.text('Sesión sin terminar'), findsOneWidget);
    expect(find.text('Recuperar'), findsOneWidget);

    await tester.tap(find.text('Recuperar'));
    await tester.pumpAndSettle();
    expect(app.grabacion.estado, EstadoGrabacion.pausado);
    expect(find.text('En pausa'), findsOneWidget);
  });

  testWidgets('el historial muestra una sesión guardada', (tester) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'sesion',
      actividad: Actividad.correr,
      inicio: inicio,
      fin: inicio.add(const Duration(minutes: 30)),
      duracionActiva: const Duration(minutes: 29),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          precision: 5,
        ),
        PuntoRuta(
          latitud: 37.3981,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 29)),
          precision: 5,
        ),
      ],
    );
    final repositorio = RepositorioSesionesFalso(sesiones: [sesion]);
    await bombearApp(tester, repositorio: repositorio);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.text('Correr'), findsWidgets);
    expect(find.text('1,0 km'), findsWidgets);
  });

  testWidgets('abre el detalle con las estadísticas de la sesión', (
    tester,
  ) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'detalle',
      actividad: Actividad.senderismo,
      inicio: inicio,
      fin: inicio.add(const Duration(minutes: 40)),
      duracionActiva: const Duration(minutes: 38),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          altitud: 100,
          precision: 5,
        ),
        PuntoRuta(
          latitud: 37.3936,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 19)),
          altitud: 130,
          precision: 5,
        ),
        PuntoRuta(
          latitud: 37.3981,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 38)),
          altitud: 160,
          precision: 5,
        ),
      ],
    );
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    expect(find.text('Distancia'), findsWidgets);
    expect(find.text('Tiempo activo'), findsOneWidget);
    expect(find.text('Desnivel positivo'), findsOneWidget);
    expect(find.text('Altitud mínima'), findsOneWidget);
    expect(find.byType(MapaRuta), findsOneWidget);
    expect(find.byTooltip('Eliminar ruta'), findsOneWidget);
    expect(find.text('Exportada a disco'), findsNothing);

    await irAGraficos(tester);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('Parciales'), findsOneWidget);

    await tester.tap(find.byKey(const Key('grafico-metrica')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Velocidad').last);
    await tester.pumpAndSettle();
    expect(find.byType(LineChart), findsOneWidget);

    await tester.tap(find.byKey(const Key('grafico-metrica')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Altitud').last);
    await tester.pumpAndSettle();
    expect(find.byType(LineChart), findsOneWidget);

    await tester.tap(find.byKey(const Key('grafico-metrica')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Por minuto').last);
    await tester.pumpAndSettle();
    expect(find.byType(BarChart), findsOneWidget);
  });

  testWidgets('cambia los parciales desde el detalle y los persiste', (
    tester,
  ) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'detalle-parciales',
      actividad: Actividad.senderismo,
      inicio: inicio,
      fin: inicio.add(const Duration(minutes: 40)),
      duracionActiva: const Duration(minutes: 38),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          altitud: 100,
          precision: 5,
        ),
        PuntoRuta(
          latitud: 37.3936,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 19)),
          altitud: 130,
          precision: 5,
        ),
        PuntoRuta(
          latitud: 37.3981,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 38)),
          altitud: 160,
          precision: 5,
        ),
      ],
    );
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await irAGraficos(tester);

    final boton = find.byKey(const Key('parciales-configurar'));
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Por tiempo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('5 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('selector-parciales-listo')));
    await tester.pumpAndSettle();

    expect(find.textContaining('Cada 5 min'), findsOneWidget);
    expect(
      app.configuracion.parciales,
      ConfiguracionParciales.tiempo(const Duration(minutes: 5)),
    );
  });

  testWidgets('el detalle separa la pausa y usa tiempo activo', (tester) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'detalle-pausa',
      actividad: Actividad.correr,
      inicio: inicio,
      fin: inicio.add(const Duration(minutes: 25)),
      duracionActiva: const Duration(minutes: 10),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          precision: 5,
          segmento: 0,
        ),
        PuntoRuta(
          latitud: 37.3936,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 2)),
          precision: 54.7,
          segmento: 0,
        ),
        PuntoRuta(
          latitud: 37.3981,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 5)),
          precision: 5,
          segmento: 0,
        ),
        PuntoRuta(
          latitud: 37.4061,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 20)),
          precision: 5,
          segmento: 1,
        ),
        PuntoRuta(
          latitud: 37.4151,
          longitud: -5.9845,
          tiempo: inicio.add(const Duration(minutes: 25)),
          precision: 5,
          segmento: 1,
        ),
      ],
    );
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    final capa = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
    expect(capa.polylines, hasLength(2));
    final mapa = tester.widget<MapaRuta>(find.byType(MapaRuta));
    expect(mapa.puntos, hasLength(4));

    await irAGraficos(tester);
    final grafico = tester.widget<LineChart>(find.byType(LineChart));
    expect(grafico.data.lineBarsData.first.spots.last.x, closeTo(10, 0.2));
  });

  testWidgets('muestra — cuando la sesión no tiene altitudes', (tester) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'sin-altitud',
      actividad: Actividad.correr,
      inicio: inicio,
      duracionActiva: const Duration(minutes: 20),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          precision: 5,
        ),
      ],
    );
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    expect(find.text('—'), findsWidgets);

    await irAGraficos(tester);
    await tester.tap(find.byKey(const Key('grafico-metrica')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Altitud').last);
    await tester.pumpAndSettle();
    expect(find.text('Esta ruta no tiene datos de altitud.'), findsOneWidget);
  });

  testWidgets('elimina una ruta desde el detalle', (tester) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'eliminar',
      actividad: Actividad.correr,
      inicio: inicio,
      duracionActiva: const Duration(minutes: 20),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          precision: 5,
        ),
      ],
    );
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar ruta'));
    await tester.pumpAndSettle();
    expect(
      find.text('Borrar también los archivos exportados (GPX y JSON)'),
      findsNothing,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Todavía no hay rutas'), findsOneWidget);
  });

  testWidgets('Ajustes cambia el tema y gestiona la carpeta', (tester) async {
    final app = await bombearApp(tester);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    expect(find.text('Carpeta de exportación'), findsOneWidget);
    expect(find.textContaining('Sin configurar'), findsOneWidget);

    await tester.tap(find.text('Oscuro'));
    await tester.pumpAndSettle();
    expect(app.configuracion.tema, ThemeMode.dark);

    await tester.tap(find.text('Elegir carpeta'));
    await tester.pumpAndSettle();
    expect(find.text('Rutas'), findsOneWidget);
    expect(app.configuracion.tieneDirectorio, isTrue);

    await tester.tap(find.byTooltip('Quitar carpeta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Quitar'));
    await tester.pumpAndSettle();
    expect(app.configuracion.tieneDirectorio, isFalse);
  });

  testWidgets('exporta una ruta desde el detalle pidiendo carpeta', (
    tester,
  ) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'exportar-detalle',
      actividad: Actividad.correr,
      inicio: inicio,
      duracionActiva: const Duration(minutes: 20),
      puntos: [
        PuntoRuta(
          latitud: 37.3891,
          longitud: -5.9845,
          tiempo: inicio,
          precision: 5,
        ),
      ],
    );
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Exportar ruta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Elegir carpeta'));
    await tester.pumpAndSettle();

    expect(app.servicioExportacion.archivos, hasLength(2));
    expect(app.servicioExportacion.archivos.first.nombre, endsWith('.gpx'));
    expect(app.configuracion.tieneDirectorio, isTrue);
    expect(app.historial.sesionPorId('exportar-detalle')!.exportada, isTrue);
    expect(find.text('Exportada a disco'), findsOneWidget);
  });

  Future<void> abrirHistorial(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
  }

  testWidgets('exporta las rutas pendientes pidiendo carpeta', (tester) async {
    final sesion = sesionDePrueba(id: 'exportar-todo');
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await abrirHistorial(tester);

    await tester.tap(find.text('Exportar pendientes (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Elegir carpeta'));
    await tester.pumpAndSettle();

    expect(app.servicioExportacion.archivos, hasLength(2));
    expect(app.historial.sesionPorId('exportar-todo')!.exportada, isTrue);
    expect(find.byTooltip('Exportada a disco'), findsOneWidget);
    expect(find.text('Todo exportado'), findsOneWidget);
  });

  testWidgets('exportar pendientes no reescribe las ya exportadas', (
    tester,
  ) async {
    final marcada = sesionDePrueba(id: 'marcada', exportada: true);
    final pendiente = Sesion(
      id: 'pendiente',
      actividad: Actividad.caminar,
      inicio: DateTime(2026, 11, 21, 18),
      fin: DateTime(2026, 11, 21, 18, 20),
      duracionActiva: const Duration(minutes: 19),
      puntos: const [],
    );
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [marcada, pendiente]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();
    await abrirHistorial(tester);

    expect(find.text('Exportar pendientes (1)'), findsOneWidget);
    await tester.tap(find.text('Exportar pendientes (1)'));
    await tester.pumpAndSettle();

    final nombres = app.servicioExportacion.archivos.map((a) => a.nombre);
    expect(nombres, hasLength(2));
    expect(nombres.every((nombre) => nombre.contains('pendiente')), isTrue);
    expect(app.historial.sesionPorId('marcada')!.exportada, isTrue);
    expect(app.historial.sesionPorId('pendiente')!.exportada, isTrue);
  });

  testWidgets('el contador de pendientes sigue el filtro', (tester) async {
    final correr = sesionDePrueba(id: 'correr-pend');
    final caminar = Sesion(
      id: 'caminar-marcada',
      actividad: Actividad.caminar,
      inicio: DateTime(2026, 11, 21, 18),
      fin: DateTime(2026, 11, 21, 18, 20),
      duracionActiva: const Duration(minutes: 19),
      exportada: true,
      puntos: const [],
    );
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [correr, caminar]),
    );
    await abrirHistorial(tester);

    expect(find.text('Exportar pendientes (1)'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Caminar'));
    await tester.pumpAndSettle();
    expect(find.text('Todo exportado'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Correr'));
    await tester.pumpAndSettle();
    expect(find.text('Exportar pendientes (1)'), findsOneWidget);
  });

  testWidgets(
    'sin pendientes el botón está desactivado y no abre el selector',
    (tester) async {
      final sesion = sesionDePrueba(id: 'todo-marcado', exportada: true);
      final app = await bombearApp(
        tester,
        repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
      );
      await abrirHistorial(tester);

      final boton = find.widgetWithText(TextButton, 'Todo exportado');
      expect(boton, findsOneWidget);
      expect(tester.widget<TextButton>(boton).onPressed, isNull);
      await tester.tap(boton, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('Elige una carpeta'), findsNothing);
      expect(app.servicioExportacion.archivos, isEmpty);
      expect(app.configuracion.tieneDirectorio, isFalse);
    },
  );

  Future<void> abrirDetalle(WidgetTester tester) async {
    await abrirHistorial(tester);
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
  }

  testWidgets('el selector de actividad marca la actual y permite cancelar', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'cambiar-cancelar');
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await abrirDetalle(tester);

    await tester.tap(find.byTooltip('Cambiar actividad'));
    await tester.pumpAndSettle();
    expect(find.text('Cambiar actividad'), findsOneWidget);
    expect(find.byType(RadioListTile<Actividad>), findsNWidgets(5));
    expect(
      tester
          .widget<RadioGroup<Actividad>>(find.byType(RadioGroup<Actividad>))
          .groupValue,
      Actividad.correr,
    );
    expect(find.textContaining('pasará a pendiente'), findsNothing);
    final cambiar = find.widgetWithText(FilledButton, 'Cambiar');
    expect(tester.widget<FilledButton>(cambiar).onPressed, isNull);

    await tester.tap(find.text('Caminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();

    expect(
      app.historial.sesionPorId('cambiar-cancelar')!.actividad,
      Actividad.correr,
    );
    expect(find.text('Correr · 20 nov 2026'), findsOneWidget);
  });

  Finder datoDetalle(String etiqueta, String valor) => find.descendant(
    of: find
        .ancestor(of: find.text(etiqueta), matching: find.byType(Column))
        .first,
    matching: find.text(valor),
  );

  testWidgets('el detalle muestra las medias en km/h sobre los desniveles', (
    tester,
  ) async {
    final inicio = DateTime(2026, 11, 20, 18);
    final sesion = Sesion(
      id: 'medias',
      actividad: Actividad.correr,
      inicio: inicio,
      fin: inicio.add(const Duration(seconds: 200)),
      duracionActiva: const Duration(seconds: 100),
      puntos: [
        for (var s = 0; s <= 100; s++)
          PuntoRuta(
            latitud: 37.3891 + s * 2 / 111195,
            longitud: -5.9845,
            tiempo: inicio.add(Duration(seconds: s)),
            precision: 5,
            velocidad: 2,
          ),
      ],
    );
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await abrirDetalle(tester);
    tester.view.physicalSize = const Size(400, 1800);
    await tester.pump();

    expect(datoDetalle('Media total', '3,6 km/h'), findsOneWidget);
    expect(datoDetalle('En movimiento', '7,2 km/h'), findsOneWidget);
    expect(find.text('Ritmo medio'), findsOneWidget);
    final medias = tester.getTopLeft(find.text('Media total')).dy;
    expect(
      medias,
      greaterThan(tester.getTopLeft(find.text('Velocidad máxima')).dy),
    );
    expect(
      medias,
      lessThan(tester.getTopLeft(find.text('Desnivel positivo')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('el detalle sin distancia muestra guiones en las medias', (
    tester,
  ) async {
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesionDePrueba()]),
    );
    await abrirDetalle(tester);

    expect(datoDetalle('Media total', '—'), findsOneWidget);
    expect(datoDetalle('En movimiento', '—'), findsOneWidget);
  });

  testWidgets('cambia la actividad desde el detalle y la persiste', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'cambiar-ok');
    final repo = RepositorioSesionesFalso(sesiones: [sesion]);
    final app = await bombearApp(tester, repositorio: repo);
    await abrirDetalle(tester);

    await tester.tap(find.byTooltip('Cambiar actividad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bicicleta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cambiar'));
    await tester.pumpAndSettle();

    expect(find.text('Bicicleta · 20 nov 2026'), findsOneWidget);
    expect(find.text('Velocidad media'), findsOneWidget);
    expect(find.text('Ritmo medio'), findsNothing);
    expect(
      app.historial.sesionPorId('cambiar-ok')!.actividad,
      Actividad.bicicleta,
    );
    expect(repo.sesiones.single.actividad, Actividad.bicicleta);
  });

  testWidgets('una ruta exportada avisa y pasa a pendiente al cambiar', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'cambiar-exportada', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();
    await abrirDetalle(tester);
    expect(find.text('Exportada a disco'), findsOneWidget);

    await tester.tap(find.byTooltip('Cambiar actividad'));
    await tester.pumpAndSettle();
    expect(find.textContaining('pasará a pendiente'), findsOneWidget);
    await tester.tap(find.text('Caminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cambiar'));
    await tester.pumpAndSettle();

    expect(find.text('Exportada a disco'), findsNothing);
    expect(app.historial.sesionPorId('cambiar-exportada')!.exportada, isFalse);
    expect(app.servicioExportacion.nombresBorrados, isEmpty);

    await tester.tap(find.byTooltip('Exportar ruta'));
    await tester.pumpAndSettle();

    final nombres = app.servicioExportacion.archivos.map((a) => a.nombre);
    expect(nombres, hasLength(2));
    expect(nombres.every((nombre) => nombre.contains('_caminar_')), isTrue);
    expect(app.historial.sesionPorId('cambiar-exportada')!.exportada, isTrue);
    expect(app.servicioExportacion.nombresBorrados, isEmpty);
  });

  testWidgets('con filtro activo la ruta cambiada sale de la lista', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'cambiar-filtro');
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await abrirHistorial(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Correr'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cambiar actividad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cambiar'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(app.historial.sesionesFiltradas, isEmpty);
    expect(app.historial.filtroSinResultados, isTrue);
    expect(find.textContaining('20 nov 2026'), findsNothing);
  });

  testWidgets('informa si no se puede guardar el cambio de actividad', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'cambiar-error');
    final repo = RepositorioSesionesFalso(sesiones: [sesion]);
    final app = await bombearApp(tester, repositorio: repo);
    await abrirDetalle(tester);
    repo.fallarGuardado = true;

    await tester.tap(find.byTooltip('Cambiar actividad'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caminar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cambiar'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('No se pudo cambiar la actividad'),
      findsOneWidget,
    );
    expect(
      app.historial.sesionPorId('cambiar-error')!.actividad,
      Actividad.correr,
    );
    expect(find.text('Correr · 20 nov 2026'), findsOneWidget);
  });

  testWidgets('la actividad por defecto de Ajustes llega a Grabar', (
    tester,
  ) async {
    final app = await bombearApp(tester);
    expect(app.grabacion.actividad, Actividad.correr);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Bicicleta'));
    await tester.pumpAndSettle();
    expect(app.configuracion.actividadPorDefecto, Actividad.bicicleta);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grabar'));
    await tester.pumpAndSettle();

    expect(app.grabacion.actividad, Actividad.bicicleta);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Bicicleta'))
          .selected,
      isTrue,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Caminar'));
    await tester.pumpAndSettle();
    expect(app.grabacion.actividad, Actividad.caminar);
    expect(app.configuracion.actividadPorDefecto, Actividad.bicicleta);
  });

  testWidgets('comparte una ruta desde el detalle sin carpeta', (tester) async {
    final sesion = sesionDePrueba(id: 'compartir-detalle');
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    expect(app.configuracion.tieneDirectorio, isFalse);
    await tester.tap(find.byTooltip('Compartir ruta'));
    await tester.pumpAndSettle();

    expect(app.servicioCompartir.compartidas, hasLength(1));
    expect(app.servicioCompartir.compartidas.single.id, sesion.id);
    expect(app.configuracion.tieneDirectorio, isFalse);
  });

  testWidgets('comparte desde la tarjeta sin abrir el detalle', (tester) async {
    final sesion = sesionDePrueba(id: 'compartir-historial');
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Compartir ruta'));
    await tester.pumpAndSettle();

    expect(app.servicioCompartir.compartidas, hasLength(1));
    expect(app.servicioCompartir.compartidas.single.id, sesion.id);
    expect(find.byTooltip('Eliminar ruta'), findsNothing);
  });

  testWidgets('avisa si la ruta no tiene puntos para compartir', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'compartir-sin-puntos', conPuntos: false);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Compartir ruta'));
    await tester.pumpAndSettle();

    expect(app.servicioCompartir.compartidas, isEmpty);
    expect(
      find.text('Esta ruta no tiene puntos para compartir.'),
      findsOneWidget,
    );
  });

  testWidgets('mantiene la ruta si falla el compartir', (tester) async {
    final sesion = sesionDePrueba(id: 'compartir-error');
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    app.servicioCompartir.fallar = true;

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Compartir ruta'));
    await tester.pumpAndSettle();

    expect(app.servicioCompartir.compartidas, isEmpty);
    expect(find.text('No se pudo compartir la ruta.'), findsOneWidget);
    expect(find.byTooltip('Eliminar ruta'), findsOneWidget);
  });

  testWidgets('una reexportación fallida quita el check', (tester) async {
    final sesion = sesionDePrueba(id: 'exportar-fallido', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();
    app.servicioExportacion.fallar = true;

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Exportada a disco'), findsOneWidget);
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Exportada a disco'), findsOneWidget);

    await tester.tap(find.byTooltip('Exportar ruta'));
    await tester.pumpAndSettle();

    expect(app.historial.sesionPorId('exportar-fallido')!.exportada, isFalse);
    expect(find.text('Exportada a disco'), findsNothing);
    expect(find.textContaining('No se pudo exportar'), findsOneWidget);
  });

  testWidgets('marca con un check las rutas exportadas en el historial', (
    tester,
  ) async {
    final exportada = sesionDePrueba(id: 'exportada', exportada: true);
    final pendiente = sesionDePrueba(id: 'pendiente');
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [exportada, pendiente]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Exportada a disco'), findsOneWidget);
  });

  testWidgets('muestra Exportada a disco en el detalle', (tester) async {
    final sesion = sesionDePrueba(id: 'detalle-exportada', exportada: true);
    await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();

    expect(find.text('Exportada a disco'), findsOneWidget);
  });

  testWidgets('elimina la ruta y sus archivos exportados', (tester) async {
    final sesion = sesionDePrueba(id: 'borrar-con-archivos', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar ruta'));
    await tester.pumpAndSettle();

    expect(
      find.text('Borrar también los archivos exportados (GPX y JSON)'),
      findsOneWidget,
    );
    await tester.tap(
      find.text('Borrar también los archivos exportados (GPX y JSON)'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(app.servicioExportacion.nombresBorrados, hasLength(2));
    expect(find.text('Todavía no hay rutas'), findsOneWidget);
    expect(find.text('Ruta y archivos exportados eliminados.'), findsOneWidget);
  });

  testWidgets('conserva los archivos si no se marca la casilla', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'borrar-sin-archivos', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar ruta'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(app.servicioExportacion.nombresBorrados, isEmpty);
    expect(find.text('Todavía no hay rutas'), findsOneWidget);
    expect(find.text('Ruta eliminada.'), findsOneWidget);
  });

  testWidgets('explica que no hay carpeta al borrar una ruta exportada', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'borrar-sin-carpeta', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar ruta'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('no hay carpeta de exportación configurada'),
      findsOneWidget,
    );
    expect(
      find.text('Borrar también los archivos exportados (GPX y JSON)'),
      findsNothing,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(app.servicioExportacion.nombresBorrados, isEmpty);
    expect(find.text('Todavía no hay rutas'), findsOneWidget);
    expect(find.text('Ruta eliminada.'), findsOneWidget);
  });

  testWidgets('informa si falla el borrado de los archivos', (tester) async {
    final sesion = sesionDePrueba(id: 'borrar-fallo', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();
    app.servicioExportacion.errorBorrado = PlatformException(
      code: 'sin_permiso',
      message: 'La carpeta ya no es accesible.',
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar ruta'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Borrar también los archivos exportados (GPX y JSON)'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Ruta eliminada; no se pudieron borrar los archivos exportados.',
      ),
      findsOneWidget,
    );
    expect(find.text('Todavía no hay rutas'), findsOneWidget);
  });

  testWidgets('informa si los archivos ya no están en la carpeta', (
    tester,
  ) async {
    final sesion = sesionDePrueba(id: 'borrar-ausentes', exportada: true);
    final app = await bombearApp(
      tester,
      repositorio: RepositorioSesionesFalso(sesiones: [sesion]),
    );
    await app.configuracion.elegirDirectorioExportacion();
    await tester.pumpAndSettle();
    app.servicioExportacion.noEncontrados = 1;

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Historial'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('20 nov 2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Eliminar ruta'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text('Borrar también los archivos exportados (GPX y JSON)'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Ruta eliminada; no se encontraron los archivos exportados en la '
        'carpeta actual.',
      ),
      findsOneWidget,
    );
    expect(find.text('Todavía no hay rutas'), findsOneWidget);
  });

  testWidgets('Acerca de muestra versión, privacidad y licencias', (
    tester,
  ) async {
    await bombearApp(tester);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Acerca de TolochaTracks'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Acerca de TolochaTracks'));
    await tester.pumpAndSettle();

    expect(find.text('Versión 0.1.0 (1)'), findsOneWidget);
    expect(find.text('Privacidad'), findsOneWidget);
    expect(find.text('OpenStreetMap'), findsOneWidget);
    expect(find.text('Repositorio del proyecto'), findsOneWidget);
    expect(find.text('Tipografía Inter'), findsOneWidget);
  });

  testWidgets('Ajustes cambia el proveedor de mapas', (tester) async {
    final app = await bombearApp(tester);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<ProveedorMapas>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OpenTopoMap').last);
    await tester.pumpAndSettle();

    expect(app.configuracion.proveedorMapas, ProveedorMapas.openTopoMap);
  });

  testWidgets('Ajustes cambia el perfil GPS', (tester) async {
    final app = await bombearApp(tester);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Calidad GPS'));
    await tester.pumpAndSettle();
    expect(find.text('Equilibrada'), findsOneWidget);

    await tester.tap(find.text('Máxima'));
    await tester.pumpAndSettle();
    expect(app.configuracion.perfilGps, PerfilGps.maxima);
    expect(find.textContaining('Más detalle'), findsOneWidget);

    await tester.tap(find.text('Ahorro'));
    await tester.pumpAndSettle();
    expect(app.configuracion.perfilGps, PerfilGps.ahorro);
  });

  testWidgets('muestra la precisión y el aviso de señal débil', (tester) async {
    final app = await bombearApp(tester);

    await tester.ensureVisible(find.text('Empezar'));
    await tester.tap(find.text('Empezar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Buscando señal GPS'), findsOneWidget);

    PuntoGps punto(double precision) => PuntoGps(
      latitud: 37.3891,
      longitud: -5.9845,
      tiempo: DateTime(2026, 11, 20, 21, 30),
      precision: precision,
    );

    await app.ubicacion.emitir(punto(8));
    await app.ubicacion.emitir(punto(8));
    await tester.pump();
    expect(find.textContaining('±8 m'), findsOneWidget);
    expect(find.textContaining('Señal débil'), findsNothing);

    await app.ubicacion.emitir(punto(35));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Señal débil'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await app.dispose();
  });
}
