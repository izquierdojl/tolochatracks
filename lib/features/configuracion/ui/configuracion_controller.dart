import 'package:material_ui/material_ui.dart';

import '../../../core/models/actividad.dart';
import '../../../core/models/configuracion_parciales.dart';
import '../../../core/models/modo_actuacion_grabacion.dart';
import '../../../core/models/perfil_gps.dart';
import '../../../core/models/proveedor_mapas.dart';
import '../../../core/servicios/exportacion.dart';
import '../data/configuracion_repositorio.dart';

class ConfiguracionController extends ChangeNotifier {
  ConfiguracionController({
    required this.repositorio,
    required this.exportacion,
  });

  final ConfiguracionRepositorio repositorio;
  final ServicioExportacion exportacion;
  Ajustes _ajustes = const Ajustes();
  String? _ultimoError;

  ThemeMode get tema => _ajustes.tema;
  ProveedorMapas get proveedorMapas => _ajustes.proveedorMapas;
  PerfilGps get perfilGps => _ajustes.perfilGps;
  ConfiguracionParciales get parciales => _ajustes.parciales;
  Actividad get actividadPorDefecto => _ajustes.actividadPorDefecto;
  String? get directorioExportacionUri => _ajustes.directorioExportacionUri;
  String? get directorioExportacionNombre =>
      _ajustes.directorioExportacionNombre;
  bool get tieneDirectorio => _ajustes.directorioExportacionUri != null;
  String? get ultimoError => _ultimoError;
  bool get comprobarActualizaciones => _ajustes.comprobarActualizaciones;
  ModoActuacionGrabacion get modoActuacion => _ajustes.modoActuacion;
  DateTime? get ultimaComprobacionActualizacion =>
      _ajustes.ultimaComprobacionActualizacion;
  String? get versionActualizacionDescartada =>
      _ajustes.versionActualizacionDescartada;

  Future<void> cargar() async {
    try {
      _ajustes = await repositorio.cargar();
    } on Object {
      _ajustes = const Ajustes();
    }
    notifyListeners();
  }

  Future<void> cambiarTema(ThemeMode tema) async {
    if (_ajustes.tema == tema) return;
    _ajustes = _ajustes.copyWith(tema: tema);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> cambiarProveedorMapas(ProveedorMapas proveedor) async {
    if (_ajustes.proveedorMapas == proveedor) return;
    _ajustes = _ajustes.copyWith(proveedorMapas: proveedor);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> cambiarPerfilGps(PerfilGps perfil) async {
    if (_ajustes.perfilGps == perfil) return;
    _ajustes = _ajustes.copyWith(perfilGps: perfil);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> cambiarActividadPorDefecto(Actividad actividad) async {
    if (_ajustes.actividadPorDefecto == actividad) return;
    _ajustes = _ajustes.copyWith(actividadPorDefecto: actividad);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> cambiarParciales(ConfiguracionParciales parciales) async {
    if (_ajustes.parciales == parciales) return;
    _ajustes = _ajustes.copyWith(parciales: parciales);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<DirectorioExportacion?> elegirDirectorioExportacion() async {
    _ultimoError = null;
    try {
      final directorio = await exportacion.elegirDirectorio();
      if (directorio == null) {
        notifyListeners();
        return null;
      }
      _ajustes = _ajustes.copyWith(
        directorioExportacionUri: directorio.uri,
        directorioExportacionNombre: directorio.nombre,
      );
      notifyListeners();
      await repositorio.guardar(_ajustes);
      return directorio;
    } on Object {
      _ultimoError =
          'No se pudo guardar la carpeta. Vuelve a intentarlo o elige otra.';
      notifyListeners();
      return null;
    }
  }

  Future<void> quitarDirectorioExportacion() async {
    _ajustes = _ajustes.copyWith(limpiarDirectorio: true);
    _ultimoError = null;
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> cambiarModoActuacion(ModoActuacionGrabacion modo) async {
    if (_ajustes.modoActuacion == modo) return;
    _ajustes = _ajustes.copyWith(modoActuacion: modo);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> cambiarComprobacionActualizaciones(bool activa) async {
    if (_ajustes.comprobarActualizaciones == activa) return;
    _ajustes = _ajustes.copyWith(comprobarActualizaciones: activa);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }

  Future<void> registrarComprobacionActualizacion(DateTime instante) async {
    _ajustes = _ajustes.copyWith(ultimaComprobacionActualizacion: instante);
    await repositorio.guardar(_ajustes);
  }

  Future<void> descartarVersionActualizacion(String etiqueta) async {
    _ajustes = _ajustes.copyWith(versionActualizacionDescartada: etiqueta);
    notifyListeners();
    await repositorio.guardar(_ajustes);
  }
}
