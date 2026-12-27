import 'dart:async';
import 'dart:convert';
import 'dart:io';

enum FalloServidor {
  sinConexion('No se pudo conectar con el servidor. Revisa la URL y la red.'),
  certificado('El certificado del servidor no es válido.'),
  noEsServidor('La dirección no responde como un servidor TolochaTracks-web.'),
  errorServidor('El servidor ha fallado. Inténtalo más tarde.'),
  credenciales('Correo o contraseña incorrectos.'),
  cuentaDesactivada('La cuenta está desactivada.'),
  claveTemporalCaducada(
    'La contraseña temporal ha caducado. Pide otra a quien administra.',
  ),
  cambioClavePendiente(
    'La cuenta tiene que cambiar su contraseña. Hazlo desde la web antes de '
    'sincronizar.',
  ),
  demasiadosIntentos(
    'Demasiados intentos fallidos. Vuelve a intentarlo en unos minutos.',
  ),
  requiereHttps(
    'El servidor no reconoce la conexión como HTTPS. Revisa TRUSTED_PROXIES en '
    'su configuración.',
  ),
  origenNoPermitido(
    'El servidor rechaza el origen de la petición. Revisa su proxy.',
  ),
  sesionCaducada('La sesión del servidor ha caducado.'),
  demasiadoGrande('La ruta es demasiado grande para el servidor.'),
  archivoNoAceptado('El servidor no acepta la ruta.'),
  rutaNoEncontrada('La ruta ya no está en el servidor.'),
  noCorresponde('El servidor tiene otra ruta en su lugar.');

  const FalloServidor(this.mensaje);

  final String mensaje;

  bool get bloquea =>
      this == credenciales ||
      this == cuentaDesactivada ||
      this == claveTemporalCaducada ||
      this == cambioClavePendiente;

  bool get propioDeLaRuta =>
      this == demasiadoGrande || this == archivoNoAceptado;
}

class ErrorServidor implements Exception {
  const ErrorServidor(this.fallo, [this.detalle]);

  final FalloServidor fallo;
  final String? detalle;

  String get mensaje => detalle ?? fallo.mensaje;

  @override
  String toString() => 'ErrorServidor(${fallo.name})';
}

class AccesoServidor {
  const AccesoServidor({
    required this.cookie,
    required this.correo,
    required this.cambioPendiente,
  });

  final String cookie;
  final String correo;
  final bool cambioPendiente;
}

class ResultadoImportacion {
  const ResultadoImportacion({
    required this.estado,
    this.idRemoto,
    this.actividad,
    this.motivo,
    this.reemplazable = false,
  });

  final String estado;
  final int? idRemoto;
  final String? actividad;
  final String? motivo;
  final bool reemplazable;
}

abstract interface class ServicioServidor {
  Future<AccesoServidor> entrar(String url, String correo, String contrasena);
  Future<void> salir(String url, String cookie);
  Future<ResultadoImportacion> importar(
    String url,
    String cookie,
    String json, {
    int? reemplazar,
  });
}

class _Respuesta {
  const _Respuesta(this.estado, this.cuerpo, this.cookies);

  final int estado;
  final Object? cuerpo;
  final List<Cookie> cookies;
}

class ServicioServidorHttp implements ServicioServidor {
  const ServicioServidorHttp({
    this.exigirHttps = true,
    this.plazo = const Duration(seconds: 15),
    this.plazoSubida = const Duration(seconds: 60),
  });

  static const _cookie = 'tolochatracks_sesion';

  final bool exigirHttps;
  final Duration plazo;
  final Duration plazoSubida;

  @override
  Future<AccesoServidor> entrar(
    String url,
    String correo,
    String contrasena,
  ) async {
    final respuesta = await _pedir(
      'POST',
      '$url/api/v1/sesion',
      cuerpo: jsonEncode({
        'correo': correo,
        'clave': contrasena,
        'mantener': true,
      }),
      limite: plazo,
    );
    if (respuesta.estado != HttpStatus.ok) throw _error(respuesta);
    final cuerpo = respuesta.cuerpo;
    final cuenta = cuerpo is Map ? cuerpo['cuenta'] : null;
    final cookie = respuesta.cookies.where((c) => c.name == _cookie);
    if (cuenta is! Map || cookie.isEmpty) {
      throw const ErrorServidor(FalloServidor.noEsServidor);
    }
    return AccesoServidor(
      cookie: cookie.first.value,
      correo: '${cuenta['correo']}',
      cambioPendiente: cuenta['cambioPendiente'] == true,
    );
  }

  @override
  Future<void> salir(String url, String cookie) async {
    await _pedir('DELETE', '$url/api/v1/sesion', sesion: cookie, limite: plazo);
  }

  @override
  Future<ResultadoImportacion> importar(
    String url,
    String cookie,
    String json, {
    int? reemplazar,
  }) async {
    final consulta = reemplazar == null ? '' : '?reemplazar=$reemplazar';
    final respuesta = await _pedir(
      'POST',
      '$url/api/v1/importaciones$consulta',
      cuerpo: json,
      sesion: cookie,
      limite: plazoSubida,
    );
    if (respuesta.estado != HttpStatus.ok) throw _error(respuesta);
    final cuerpo = respuesta.cuerpo;
    final resultados = cuerpo is Map ? cuerpo['resultados'] : null;
    final primero = resultados is List && resultados.isNotEmpty
        ? resultados.first
        : null;
    if (primero is! Map || primero['estado'] is! String) {
      throw const ErrorServidor(FalloServidor.noEsServidor);
    }
    final ruta = primero['ruta'];
    final motivo = primero['motivo'];
    final id = ruta is Map ? ruta['id'] : null;
    return ResultadoImportacion(
      estado: primero['estado'] as String,
      idRemoto: id is int ? id : null,
      actividad: ruta is Map ? ruta['actividad']?.toString() : null,
      motivo: motivo is Map ? motivo['mensaje']?.toString() : null,
      reemplazable: primero['reemplazable'] == true,
    );
  }

  Future<_Respuesta> _pedir(
    String metodo,
    String direccion, {
    String? cuerpo,
    String? sesion,
    required Duration limite,
  }) async {
    final uri = Uri.parse(direccion);
    if (exigirHttps && uri.scheme != 'https') {
      throw const ErrorServidor(FalloServidor.requiereHttps);
    }
    final cliente = HttpClient()
      ..userAgent = 'TolochaTracks'
      ..connectionTimeout = plazo;
    try {
      return await () async {
        final peticion = await cliente.openUrl(metodo, uri);
        peticion.followRedirects = false;
        if (sesion != null) {
          peticion.headers.set(HttpHeaders.cookieHeader, '$_cookie=$sesion');
        }
        if (cuerpo != null) {
          final bytes = utf8.encode(cuerpo);
          peticion.headers.contentType = ContentType.json;
          peticion.contentLength = bytes.length;
          peticion.add(bytes);
        }
        final respuesta = await peticion.close();
        final texto = await respuesta.transform(utf8.decoder).join();
        Object? json;
        try {
          json = texto.isEmpty ? null : jsonDecode(texto);
        } on FormatException {
          json = null;
        }
        return _Respuesta(respuesta.statusCode, json, respuesta.cookies);
      }().timeout(limite);
    } on TlsException {
      throw const ErrorServidor(FalloServidor.certificado);
    } on SocketException {
      throw const ErrorServidor(FalloServidor.sinConexion);
    } on TimeoutException {
      throw const ErrorServidor(FalloServidor.sinConexion);
    } on HttpException {
      throw const ErrorServidor(FalloServidor.sinConexion);
    } on FormatException {
      throw const ErrorServidor(FalloServidor.noEsServidor);
    } finally {
      cliente.close(force: true);
    }
  }

  ErrorServidor _error(_Respuesta respuesta) {
    final cuerpo = respuesta.cuerpo;
    final error = cuerpo is Map ? cuerpo['error'] : null;
    final codigo = error is Map ? error['code'] : null;
    final mensaje = error is Map ? error['message']?.toString() : null;
    final fallo = switch (codigo) {
      'INVALID_CREDENTIALS' => FalloServidor.credenciales,
      'ACCOUNT_DISABLED' => FalloServidor.cuentaDesactivada,
      'TEMPORARY_PASSWORD_EXPIRED' => FalloServidor.claveTemporalCaducada,
      'PASSWORD_CHANGE_REQUIRED' => FalloServidor.cambioClavePendiente,
      'TOO_MANY_ATTEMPTS' => FalloServidor.demasiadosIntentos,
      'HTTPS_REQUIRED' => FalloServidor.requiereHttps,
      'ORIGIN_NOT_ALLOWED' => FalloServidor.origenNoPermitido,
      'UNAUTHENTICATED' => FalloServidor.sesionCaducada,
      _ => null,
    };
    if (fallo != null) return ErrorServidor(fallo);
    if (respuesta.estado == HttpStatus.requestEntityTooLarge) {
      return const ErrorServidor(FalloServidor.demasiadoGrande);
    }
    if (respuesta.estado >= 500) {
      return const ErrorServidor(FalloServidor.errorServidor);
    }
    if (codigo == null) return const ErrorServidor(FalloServidor.noEsServidor);
    return switch (respuesta.estado) {
      HttpStatus.notFound => const ErrorServidor(
        FalloServidor.rutaNoEncontrada,
      ),
      HttpStatus.conflict => const ErrorServidor(FalloServidor.noCorresponde),
      HttpStatus.unprocessableEntity => ErrorServidor(
        FalloServidor.archivoNoAceptado,
        mensaje,
      ),
      _ => const ErrorServidor(FalloServidor.errorServidor),
    };
  }
}
