import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/data/repositorio_sesiones.dart';
import '../../../core/models/actividad.dart';
import '../../../core/models/sesion.dart';
import '../../../core/models/sincronizacion.dart';
import '../../../core/servicios/servidor.dart';
import '../data/ajustes_servidor_repositorio.dart';

class ResultadoPrueba {
  const ResultadoPrueba({required this.correcto, required this.mensaje});

  final bool correcto;
  final String mensaje;
}

class ResumenSincronizacion {
  const ResumenSincronizacion({
    required this.correctas,
    required this.fallidas,
    this.error,
  });

  final int correctas;
  final int fallidas;
  final String? error;
}

class _Datos {
  const _Datos(this.configuracion, this.contrasena);

  final ConfiguracionServidor configuracion;
  final String contrasena;
}

class SincronizacionController extends ChangeNotifier {
  SincronizacionController({
    required this.repositorio,
    required this.ajustes,
    required this.servicio,
    this.alActualizar,
  });

  static const sinContrasena = 'Vuelve a escribir la contraseña del servidor.';

  final RepositorioSesiones repositorio;
  final AjustesServidorRepositorio ajustes;
  final ServicioServidor servicio;
  final void Function(Sesion sesion)? alActualizar;

  ConfiguracionServidor? _configuracion;
  String? _bloqueo;
  bool _tieneContrasena = false;
  Future<void> _cola = Future.value();
  int _trabajos = 0;
  int _hechas = 0;
  int _total = 0;
  bool _disposed = false;

  ConfiguracionServidor? get configuracion => _configuracion;
  bool get configurado => _configuracion != null;
  bool get sincronizando => _trabajos > 0;
  int get hechas => _hechas;
  int get total => _total;

  String? get aviso {
    if (!configurado) return null;
    if (!_tieneContrasena) return sinContrasena;
    return _bloqueo;
  }

  bool get _puedeEnviar => configurado && _tieneContrasena && _bloqueo == null;

  EstadoSincronizacion? estadoDe(Sesion sesion) {
    final estado = sesion.sincronizacion;
    if (estado == null || estado.destino != _configuracion?.destino) {
      return null;
    }
    return estado.estado;
  }

  String? motivoDe(Sesion sesion) =>
      estadoDe(sesion) == null ? null : sesion.sincronizacion?.motivo;

  bool sinSincronizar(Sesion sesion) =>
      configurado &&
      !sesion.abierta &&
      estadoDe(sesion) != EstadoSincronizacion.sincronizada;

  Future<void> cargar() async {
    try {
      _configuracion = await ajustes.cargar();
      _bloqueo = await ajustes.bloqueo();
      _tieneContrasena =
          configurado && (await ajustes.contrasena())?.isNotEmpty == true;
    } on Object {
      _configuracion = null;
    }
    _avisar();
  }

  Future<(_Datos?, String?)> _validar(
    String url,
    String correo,
    String contrasena,
  ) async {
    final direccion = normalizarUrlServidor(url);
    if (direccion == null) {
      return (
        null,
        'La URL tiene que empezar por https:// y ser una dirección válida.',
      );
    }
    final cuenta = normalizarCorreo(correo);
    if (cuenta.isEmpty) return (null, 'Escribe el correo.');
    final nueva = ConfiguracionServidor(url: direccion, correo: cuenta);
    var clave = contrasena;
    if (clave.isEmpty && nueva.destino == _configuracion?.destino) {
      clave = await ajustes.contrasena() ?? '';
    }
    if (clave.isEmpty) return (null, 'Escribe la contraseña.');
    return (_Datos(nueva, clave), null);
  }

  Future<String?> guardar(String url, String correo, String contrasena) async {
    final (datos, error) = await _validar(url, correo, contrasena);
    if (datos == null) return error;
    try {
      await ajustes.guardar(datos.configuracion, datos.contrasena);
    } on Object {
      return 'No se pudo guardar la configuración del servidor.';
    }
    await cargar();
    unawaited(procesarPendientes());
    return null;
  }

  Future<void> quitar() async {
    _configuracion = null;
    _bloqueo = null;
    _tieneContrasena = false;
    await ajustes.quitar();
    _avisar();
  }

  Future<ResultadoPrueba> probar(
    String url,
    String correo,
    String contrasena,
  ) async {
    final (datos, error) = await _validar(url, correo, contrasena);
    if (datos == null) {
      return ResultadoPrueba(correcto: false, mensaje: error!);
    }
    final direccion = datos.configuracion.url;
    try {
      final acceso = await servicio.entrar(
        direccion,
        datos.configuracion.correo,
        datos.contrasena,
      );
      try {
        await servicio.salir(direccion, acceso.cookie);
      } on ErrorServidor {
        debugPrint('No se pudo cerrar la sesión de prueba.');
      }
      if (acceso.cambioPendiente) {
        return ResultadoPrueba(
          correcto: false,
          mensaje: FalloServidor.cambioClavePendiente.mensaje,
        );
      }
      if (datos.configuracion.destino == _configuracion?.destino &&
          datos.contrasena == await ajustes.contrasena()) {
        await ajustes.guardarBloqueo(null);
        _bloqueo = null;
        _avisar();
        unawaited(procesarPendientes());
      }
      return ResultadoPrueba(
        correcto: true,
        mensaje:
            'Servicio configurado correctamente. Cuenta: ${acceso.correo}.',
      );
    } on ErrorServidor catch (fallo) {
      return ResultadoPrueba(correcto: false, mensaje: fallo.mensaje);
    } on Object {
      return const ResultadoPrueba(
        correcto: false,
        mensaje: 'No se pudo probar el servicio.',
      );
    }
  }

  Future<void> alGuardarSesion(Sesion sesion) async {
    final actual = _configuracion;
    if (actual == null) return;
    try {
      await _marcarPendiente(sesion.id, actual.destino);
    } on Object {
      return;
    }
    await _encolar([sesion.id]);
  }

  Future<void> procesarPendientes() async {
    if (!_puedeEnviar) return;
    final List<Sesion> sesiones;
    try {
      sesiones = await repositorio.listar();
    } on Object {
      return;
    }
    final ids = [
      for (final sesion in sesiones)
        if (estadoDe(sesion) == EstadoSincronizacion.pendiente) sesion.id,
    ];
    if (ids.isNotEmpty) await _encolar(ids);
  }

  Future<ResumenSincronizacion> sincronizar(List<Sesion> sesiones) async {
    final actual = _configuracion;
    final ids = [
      for (final sesion in sesiones)
        if (sinSincronizar(sesion)) sesion.id,
    ];
    if (actual == null || ids.isEmpty) {
      return const ResumenSincronizacion(correctas: 0, fallidas: 0);
    }
    try {
      for (final id in ids) {
        await _marcarPendiente(id, actual.destino);
      }
    } on Object {
      return ResumenSincronizacion(
        correctas: 0,
        fallidas: ids.length,
        error: 'No se pudo guardar el estado de las rutas.',
      );
    }
    return _encolar(ids);
  }

  Future<ResumenSincronizacion> _encolar(List<String> ids) {
    if (_trabajos == 0) {
      _hechas = 0;
      _total = 0;
    }
    _trabajos += 1;
    _total += ids.length;
    _avisar();
    final resultado = _cola
        .then((_) => _procesar(ids))
        .catchError(
          (Object _) => ResumenSincronizacion(
            correctas: 0,
            fallidas: ids.length,
            error: 'No se pudo sincronizar.',
          ),
        );
    _cola = resultado.then((_) {
      _trabajos -= 1;
      _avisar();
    });
    return resultado;
  }

  Future<ResumenSincronizacion> _procesar(List<String> ids) async {
    var correctas = 0;
    String? error;
    for (final id in ids) {
      final actual = _configuracion;
      if (actual == null || !_puedeEnviar) {
        error = aviso;
        break;
      }
      try {
        if (await _subir(actual, id)) correctas += 1;
      } on ErrorServidor catch (fallo) {
        error = fallo.mensaje;
        if (fallo.fallo.propioDeLaRuta) {
          await _anotar(
            id,
            Sincronizacion(
              estado: EstadoSincronizacion.rechazada,
              destino: actual.destino,
              motivo: fallo.mensaje,
            ),
          );
        } else {
          if (fallo.fallo.bloquea && identical(actual, _configuracion)) {
            _bloqueo = fallo.mensaje;
            await ajustes.guardarBloqueo(fallo.mensaje);
          }
          break;
        }
      } on Object {
        error = 'No se pudo sincronizar.';
        break;
      }
      _hechas += 1;
      _avisar();
    }
    return ResumenSincronizacion(
      correctas: correctas,
      fallidas: ids.length - correctas,
      error: error,
    );
  }

  Future<bool> _subir(ConfiguracionServidor destino, String id) async {
    for (var intento = 0; intento < 2; intento++) {
      final sesion = await repositorio.cargar(id);
      if (sesion == null || sesion.abierta) return false;
      if (destino.destino != _configuracion?.destino) return false;
      if (estadoDe(sesion) == EstadoSincronizacion.sincronizada) return true;
      final previo = sesion.sincronizacion;
      final idRemoto = previo?.destino == destino.destino
          ? previo?.idRemoto
          : null;
      final json = jsonEncode(sesion.aJson(incluirSincronizacion: false));
      var respuesta = await _importar(destino, json, reemplazar: idRemoto);
      if (respuesta.estado == 'repetida' &&
          respuesta.reemplazable &&
          respuesta.idRemoto != null &&
          respuesta.actividad != null &&
          respuesta.actividad != sesion.actividad.clave) {
        respuesta = await _importar(
          destino,
          json,
          reemplazar: respuesta.idRemoto,
        );
      }
      final guardada = await _anotar(
        id,
        _estadoTras(respuesta, destino.destino),
        enviada: sesion.actividad,
      );
      final estado = guardada?.sincronizacion?.estado;
      if (estado != EstadoSincronizacion.pendiente) {
        return estado == EstadoSincronizacion.sincronizada;
      }
    }
    return false;
  }

  Sincronizacion _estadoTras(ResultadoImportacion respuesta, String destino) {
    Sincronizacion rechazada(String motivo) => Sincronizacion(
      estado: EstadoSincronizacion.rechazada,
      destino: destino,
      motivo: motivo,
    );
    switch (respuesta.estado) {
      case 'importada' || 'reemplazada' || 'repetida' || 'restaurada':
        return Sincronizacion(
          estado: EstadoSincronizacion.sincronizada,
          destino: destino,
          idRemoto: respuesta.idRemoto,
        );
      case 'papelera':
        return rechazada(
          'Está en la papelera del servidor. Restáurala desde la web.',
        );
      case 'rechazada':
        return rechazada(
          respuesta.motivo ?? FalloServidor.archivoNoAceptado.mensaje,
        );
      default:
        throw const ErrorServidor(FalloServidor.noEsServidor);
    }
  }

  Future<ResultadoImportacion> _importar(
    ConfiguracionServidor destino,
    String json, {
    int? reemplazar,
  }) async {
    var cookie =
        await ajustes.sesion(destino.destino) ?? await _entrar(destino);
    Future<ResultadoImportacion> enviar() =>
        servicio.importar(destino.url, cookie, json, reemplazar: reemplazar);
    try {
      try {
        return await enviar();
      } on ErrorServidor catch (error) {
        if (error.fallo != FalloServidor.sesionCaducada) rethrow;
        cookie = await _entrar(destino);
        return await enviar();
      }
    } on ErrorServidor catch (error) {
      final sustituida =
          error.fallo == FalloServidor.rutaNoEncontrada ||
          error.fallo == FalloServidor.noCorresponde;
      if (reemplazar == null || !sustituida) rethrow;
      return _importar(destino, json);
    }
  }

  Future<String> _entrar(ConfiguracionServidor destino) async {
    final contrasena = await ajustes.contrasena();
    if (contrasena == null || contrasena.isEmpty) {
      throw const ErrorServidor(FalloServidor.credenciales, sinContrasena);
    }
    final acceso = await servicio.entrar(
      destino.url,
      destino.correo,
      contrasena,
    );
    if (acceso.cambioPendiente) {
      throw const ErrorServidor(FalloServidor.cambioClavePendiente);
    }
    if (destino.destino == _configuracion?.destino) {
      await ajustes.guardarSesion(destino.destino, acceso.cookie);
    }
    return acceso.cookie;
  }

  Future<void> _marcarPendiente(String id, String destino) async {
    final nueva = await repositorio.actualizar(id, (actual) {
      final previo = actual.sincronizacion;
      final mismo = previo?.destino == destino;
      if (mismo && previo!.estado == EstadoSincronizacion.sincronizada) {
        return actual;
      }
      return actual.copiaCon(
        sincronizacion: Sincronizacion(
          estado: EstadoSincronizacion.pendiente,
          destino: destino,
          idRemoto: mismo ? previo!.idRemoto : null,
        ),
      );
    });
    _publicar(nueva);
  }

  Future<Sesion?> _anotar(
    String id,
    Sincronizacion estado, {
    Actividad? enviada,
  }) async {
    final nueva = await repositorio.actualizar(id, (actual) {
      final cambiada = enviada != null && actual.actividad != enviada;
      return actual.copiaCon(
        sincronizacion: cambiada ? estado.comoPendiente() : estado,
      );
    });
    _publicar(nueva);
    return nueva;
  }

  void _publicar(Sesion? sesion) {
    if (sesion == null) return;
    alActualizar?.call(sesion);
    _avisar();
  }

  void _avisar() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
