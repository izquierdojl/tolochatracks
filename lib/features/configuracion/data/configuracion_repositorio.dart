import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/actividad.dart';
import '../../../core/models/configuracion_parciales.dart';
import '../../../core/models/modo_actuacion_grabacion.dart';
import '../../../core/models/perfil_gps.dart';
import '../../../core/models/proveedor_mapas.dart';

class Ajustes {
  const Ajustes({
    this.tema = ThemeMode.system,
    this.proveedorMapas = ProveedorMapas.osm,
    this.perfilGps = PerfilGps.equilibrada,
    this.parciales = ConfiguracionParciales.porDefecto,
    this.actividadPorDefecto = Actividad.correr,
    this.directorioExportacionUri,
    this.directorioExportacionNombre,
    this.comprobarActualizaciones = true,
    this.modoActuacion = ModoActuacionGrabacion.automatico,
    this.ultimaComprobacionActualizacion,
    this.versionActualizacionDescartada,
  });

  final ThemeMode tema;
  final ProveedorMapas proveedorMapas;
  final PerfilGps perfilGps;
  final ConfiguracionParciales parciales;
  final Actividad actividadPorDefecto;
  final String? directorioExportacionUri;
  final String? directorioExportacionNombre;
  final bool comprobarActualizaciones;
  final ModoActuacionGrabacion modoActuacion;
  final DateTime? ultimaComprobacionActualizacion;
  final String? versionActualizacionDescartada;

  Ajustes copyWith({
    ThemeMode? tema,
    ProveedorMapas? proveedorMapas,
    PerfilGps? perfilGps,
    ConfiguracionParciales? parciales,
    Actividad? actividadPorDefecto,
    String? directorioExportacionUri,
    String? directorioExportacionNombre,
    bool limpiarDirectorio = false,
    bool? comprobarActualizaciones,
    ModoActuacionGrabacion? modoActuacion,
    DateTime? ultimaComprobacionActualizacion,
    String? versionActualizacionDescartada,
  }) => Ajustes(
    tema: tema ?? this.tema,
    proveedorMapas: proveedorMapas ?? this.proveedorMapas,
    perfilGps: perfilGps ?? this.perfilGps,
    parciales: parciales ?? this.parciales,
    actividadPorDefecto: actividadPorDefecto ?? this.actividadPorDefecto,
    directorioExportacionUri: limpiarDirectorio
        ? null
        : directorioExportacionUri ?? this.directorioExportacionUri,
    directorioExportacionNombre: limpiarDirectorio
        ? null
        : directorioExportacionNombre ?? this.directorioExportacionNombre,
    comprobarActualizaciones:
        comprobarActualizaciones ?? this.comprobarActualizaciones,
    modoActuacion: modoActuacion ?? this.modoActuacion,
    ultimaComprobacionActualizacion:
        ultimaComprobacionActualizacion ?? this.ultimaComprobacionActualizacion,
    versionActualizacionDescartada:
        versionActualizacionDescartada ?? this.versionActualizacionDescartada,
  );
}

class ConfiguracionRepositorio {
  static const claveTema = 'config.tema';
  static const claveMapa = 'config.mapa';
  static const clavePerfilGps = 'config.gps.perfil';
  static const claveParcialesModo = 'config.parciales.modo';
  static const claveParcialesValor = 'config.parciales.valor';
  static const claveActividadPorDefecto = 'config.actividad.defecto';
  static const claveDirectorioUri = 'config.directorioExportacion.uri';
  static const claveDirectorioNombre = 'config.directorioExportacion.nombre';
  static const claveComprobarActualizaciones = 'config.actualizaciones.auto';
  static const claveModoActuacion = 'config.grabacion.modo';
  static const claveUltimaComprobacion = 'config.actualizaciones.ultima';
  static const claveVersionDescartada = 'config.actualizaciones.descartada';

  Future<Ajustes> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    return Ajustes(
      tema: _leerTema(prefs.get(claveTema)),
      proveedorMapas: ProveedorMapas.desdeClave(prefs.get(claveMapa)),
      perfilGps: PerfilGps.desdeClave(prefs.getString(clavePerfilGps)),
      parciales: ConfiguracionParciales.desdeClaves(
        prefs.getString(claveParcialesModo),
        prefs.get(claveParcialesValor),
      ),
      actividadPorDefecto: _leerActividad(prefs.get(claveActividadPorDefecto)),
      directorioExportacionUri: prefs.get(claveDirectorioUri) is String
          ? prefs.get(claveDirectorioUri) as String
          : null,
      directorioExportacionNombre: prefs.get(claveDirectorioNombre) is String
          ? prefs.get(claveDirectorioNombre) as String
          : null,
      comprobarActualizaciones: prefs.get(claveComprobarActualizaciones) is bool
          ? prefs.get(claveComprobarActualizaciones) as bool
          : true,
      modoActuacion: ModoActuacionGrabacion.desdeClave(
        prefs.getString(claveModoActuacion),
      ),
      ultimaComprobacionActualizacion: prefs.get(claveUltimaComprobacion) is int
          ? DateTime.fromMillisecondsSinceEpoch(
              prefs.get(claveUltimaComprobacion) as int,
            )
          : null,
      versionActualizacionDescartada:
          prefs.get(claveVersionDescartada) is String
          ? prefs.get(claveVersionDescartada) as String
          : null,
    );
  }

  Future<void> guardar(Ajustes ajustes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(claveTema, _claveTema(ajustes.tema));
    await prefs.setString(claveMapa, ajustes.proveedorMapas.clave);
    await prefs.setString(clavePerfilGps, ajustes.perfilGps.clave);
    await prefs.setString(claveParcialesModo, ajustes.parciales.modo.name);
    await prefs.setInt(claveParcialesValor, ajustes.parciales.valor);
    await prefs.setString(
      claveActividadPorDefecto,
      ajustes.actividadPorDefecto.clave,
    );
    await prefs.setBool(
      claveComprobarActualizaciones,
      ajustes.comprobarActualizaciones,
    );
    await prefs.setString(claveModoActuacion, ajustes.modoActuacion.clave);
    final ultima = ajustes.ultimaComprobacionActualizacion;
    if (ultima == null) {
      await prefs.remove(claveUltimaComprobacion);
    } else {
      await prefs.setInt(
        claveUltimaComprobacion,
        ultima.millisecondsSinceEpoch,
      );
    }
    final descartada = ajustes.versionActualizacionDescartada;
    if (descartada == null || descartada.isEmpty) {
      await prefs.remove(claveVersionDescartada);
    } else {
      await prefs.setString(claveVersionDescartada, descartada);
    }
    final uri = ajustes.directorioExportacionUri;
    final nombre = ajustes.directorioExportacionNombre;
    if (uri == null || uri.isEmpty) {
      await prefs.remove(claveDirectorioUri);
      await prefs.remove(claveDirectorioNombre);
    } else {
      await prefs.setString(claveDirectorioUri, uri);
      if (nombre != null) {
        await prefs.setString(claveDirectorioNombre, nombre);
      }
    }
  }

  static Actividad _leerActividad(Object? valor) {
    for (final actividad in Actividad.values) {
      if (actividad.clave == valor) return actividad;
    }
    return Actividad.correr;
  }

  static ThemeMode _leerTema(Object? valor) => switch (valor) {
    'claro' => ThemeMode.light,
    'oscuro' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static String _claveTema(ThemeMode tema) => switch (tema) {
    ThemeMode.system => 'sistema',
    ThemeMode.light => 'claro',
    ThemeMode.dark => 'oscuro',
  };
}
