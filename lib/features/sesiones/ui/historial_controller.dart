import 'package:flutter/foundation.dart';

import '../../../core/calculos/calculos_ruta.dart';
import '../../../core/data/repositorio_sesiones.dart';
import '../../../core/models/actividad.dart';
import '../../../core/models/estadisticas_ruta.dart';
import '../../../core/models/sesion.dart';

enum EstadoHistorial { cargando, datos, vacio, error }

class HistorialController extends ChangeNotifier {
  HistorialController({required this.repositorio});

  final RepositorioSesiones repositorio;
  void Function()? alCambiarActividad;
  EstadoHistorial _estado = EstadoHistorial.cargando;
  List<Sesion> _sesiones = [];
  Actividad? _filtro;
  String? _error;
  final Map<String, EstadisticasRuta> _cacheEstadisticas = {};
  final Map<String, Sesion> _sustituidasAlLeer = {};
  bool _leyendo = false;

  EstadoHistorial get estado => _estado;
  List<Sesion> get sesiones => List.unmodifiable(_sesiones);
  Actividad? get filtro => _filtro;
  String? get error => _error;

  List<Sesion> get sesionesFiltradas => _filtro == null
      ? List.unmodifiable(_sesiones)
      : List.unmodifiable(
          _sesiones.where((sesion) => sesion.actividad == _filtro),
        );

  List<Sesion> get sesionesPendientes =>
      List.unmodifiable(sesionesFiltradas.where((sesion) => !sesion.exportada));

  bool get filtroSinResultados =>
      _filtro != null && sesionesFiltradas.isEmpty && _sesiones.isNotEmpty;

  void cambiarFiltro(Actividad? actividad) {
    if (_filtro == actividad) return;
    _filtro = actividad;
    notifyListeners();
  }

  Future<void> cargar() async {
    _estado = EstadoHistorial.cargando;
    _error = null;
    notifyListeners();
    _sustituidasAlLeer.clear();
    _leyendo = true;
    try {
      final leidas = await repositorio.listar();
      final sesiones = [
        for (final sesion in leidas) _sustituidasAlLeer[sesion.id] ?? sesion,
      ];
      _sesiones = sesiones;
      _cacheEstadisticas.clear();
      _estado = sesiones.isEmpty
          ? EstadoHistorial.vacio
          : EstadoHistorial.datos;
    } on Object {
      _sesiones = [];
      _estado = EstadoHistorial.error;
      _error = 'No se pudo leer el historial de rutas.';
    }
    _leyendo = false;
    notifyListeners();
  }

  EstadisticasRuta estadisticas(Sesion sesion) {
    return _cacheEstadisticas.putIfAbsent(
      sesion.id,
      () => calcularEstadisticas(
        sesion.puntos,
        duracionActiva: sesion.duracionActiva,
        inicio: sesion.inicio,
        fin: sesion.fin,
        actividad: sesion.actividad,
      ),
    );
  }

  Sesion? sesionPorId(String id) {
    for (final sesion in _sesiones) {
      if (sesion.id == id) return sesion;
    }
    return null;
  }

  void sustituir(Sesion sesion) {
    if (_leyendo) _sustituidasAlLeer[sesion.id] = sesion;
    final anterior = sesionPorId(sesion.id);
    if (anterior == null) return;
    if (anterior.actividad != sesion.actividad) {
      _cacheEstadisticas.remove(sesion.id);
    }
    _sesiones = [
      for (final otra in _sesiones) otra.id == sesion.id ? sesion : otra,
    ];
    notifyListeners();
  }

  Future<bool> actualizarExportadas({
    required Set<String> intentadas,
    required Set<String> correctas,
  }) async {
    var guardado = true;
    for (final sesion in [..._sesiones]) {
      if (!intentadas.contains(sesion.id)) continue;
      final exportada = correctas.contains(sesion.id);
      if (exportada == sesion.exportada) continue;
      Sesion? marcada;
      try {
        marcada = await repositorio.actualizar(
          sesion.id,
          (actual) => actual.copiaCon(exportada: exportada),
        );
      } on Object {
        guardado = false;
      }
      sustituir(marcada ?? sesion.copiaCon(exportada: exportada));
    }
    notifyListeners();
    return guardado;
  }

  Future<bool> cambiarActividad(Sesion sesion, Actividad actividad) async {
    final actual = sesionPorId(sesion.id);
    if (actual == null || actual.actividad == actividad) return false;
    Sesion? cambiada;
    try {
      cambiada = await repositorio.actualizar(
        actual.id,
        (guardada) => guardada.copiaCon(
          actividad: actividad,
          exportada: false,
          sincronizacion: guardada.sincronizacion?.comoPendiente(),
        ),
      );
    } on Object {
      cambiada = null;
    }
    if (cambiada == null) {
      _error = 'No se pudo cambiar la actividad de la ruta.';
      notifyListeners();
      return false;
    }
    _error = null;
    sustituir(cambiada);
    alCambiarActividad?.call();
    return true;
  }

  double get distanciaTotalMetros => sesionesFiltradas.fold(
    0,
    (total, sesion) => total + estadisticas(sesion).distanciaMetros,
  );

  Duration get duracionTotal => sesionesFiltradas.fold(
    Duration.zero,
    (total, sesion) => total + sesion.duracionActiva,
  );

  Future<bool> eliminar(Sesion sesion) async {
    try {
      await repositorio.eliminar(sesion.id);
      _sesiones = _sesiones.where((otra) => otra.id != sesion.id).toList();
      _cacheEstadisticas.remove(sesion.id);
      _estado = _sesiones.isEmpty
          ? EstadoHistorial.vacio
          : EstadoHistorial.datos;
      notifyListeners();
      return true;
    } on Object {
      _error = 'No se pudo eliminar la sesión.';
      notifyListeners();
      return false;
    }
  }
}
