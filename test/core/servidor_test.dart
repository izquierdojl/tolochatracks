import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tolochatracks/core/servicios/servidor.dart';

void main() {
  late HttpServer servidor;
  late String url;
  late List<HttpRequest> peticiones;
  late List<String> cuerpos;
  var estado = 200;
  Object? respuesta;
  var conCookie = true;
  const cliente = ServicioServidorHttp(exigirHttps: false);

  setUp(() async {
    estado = 200;
    respuesta = null;
    conCookie = true;
    peticiones = [];
    cuerpos = [];
    servidor = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    url = 'http://127.0.0.1:${servidor.port}';
    servidor.listen((peticion) async {
      peticiones.add(peticion);
      cuerpos.add(await utf8.decoder.bind(peticion).join());
      peticion.response.statusCode = estado;
      if (conCookie) {
        peticion.response.cookies.add(Cookie('tolochatracks_sesion', 'abc'));
      }
      final valor = respuesta;
      peticion.response.write(valor is String ? valor : jsonEncode(valor));
      await peticion.response.close();
    });
  });

  tearDown(() => servidor.close(force: true));

  Future<FalloServidor> fallo(Future<Object?> operacion) async {
    try {
      await operacion;
    } on ErrorServidor catch (error) {
      return error.fallo;
    }
    throw StateError('No falló');
  }

  test('entra y devuelve la cookie y la cuenta', () async {
    respuesta = {
      'cuenta': {'correo': 'a@b.es', 'cambioPendiente': true},
    };
    final acceso = await cliente.entrar(url, 'a@b.es', 'secreta');
    expect(acceso.cookie, 'abc');
    expect(acceso.cambioPendiente, isTrue);
    expect(peticiones.single.uri.path, '/api/v1/sesion');
    expect(peticiones.single.headers.value('origin'), isNull);
    expect(jsonDecode(cuerpos.single), {
      'correo': 'a@b.es',
      'clave': 'secreta',
      'mantener': true,
    });
  });

  test('importa con la cookie y el reemplazo', () async {
    respuesta = {
      'resultados': [
        {
          'estado': 'reemplazada',
          'ruta': {'id': 7, 'actividad': 'correr'},
          'motivo': null,
          'reemplazable': false,
        },
      ],
    };
    final resultado = await cliente.importar(url, 'abc', '{}', reemplazar: 7);
    expect(resultado.estado, 'reemplazada');
    expect(resultado.idRemoto, 7);
    expect(peticiones.single.uri.query, 'reemplazar=7');
    expect(
      peticiones.single.headers.value('cookie'),
      'tolochatracks_sesion=abc',
    );
  });

  test('traduce los errores del servidor', () async {
    const casos = {
      (401, 'INVALID_CREDENTIALS'): FalloServidor.credenciales,
      (401, 'UNAUTHENTICATED'): FalloServidor.sesionCaducada,
      (403, 'ACCOUNT_DISABLED'): FalloServidor.cuentaDesactivada,
      (403, 'PASSWORD_CHANGE_REQUIRED'): FalloServidor.cambioClavePendiente,
      (403, 'HTTPS_REQUIRED'): FalloServidor.requiereHttps,
      (429, 'TOO_MANY_ATTEMPTS'): FalloServidor.demasiadosIntentos,
      (404, 'NOT_FOUND'): FalloServidor.rutaNoEncontrada,
      (409, 'ROUTE_MISMATCH'): FalloServidor.noCorresponde,
      (413, 'PAYLOAD_TOO_LARGE'): FalloServidor.demasiadoGrande,
      (422, 'UNSUPPORTED_FILE'): FalloServidor.archivoNoAceptado,
      (500, 'INTERNAL_ERROR'): FalloServidor.errorServidor,
    };
    for (final MapEntry(:key, :value) in casos.entries) {
      estado = key.$1;
      respuesta = {
        'error': {'code': key.$2, 'message': 'm'},
      };
      expect(await fallo(cliente.importar(url, 'abc', '{}')), value);
    }
  });

  test('una página cualquiera no es un servidor', () async {
    respuesta = '<html></html>';
    expect(
      await fallo(cliente.entrar(url, 'a@b.es', 'x')),
      FalloServidor.noEsServidor,
    );
    estado = 404;
    expect(
      await fallo(cliente.entrar(url, 'a@b.es', 'x')),
      FalloServidor.noEsServidor,
    );
  });

  test('sin servidor escuchando no hay conexión', () async {
    await servidor.close(force: true);
    expect(
      await fallo(cliente.entrar(url, 'a@b.es', 'x')),
      FalloServidor.sinConexion,
    );
  });

  test('por defecto exige HTTPS sin enviar nada', () async {
    expect(
      await fallo(const ServicioServidorHttp().entrar(url, 'a@b.es', 'x')),
      FalloServidor.requiereHttps,
    );
    expect(peticiones, isEmpty);
  });
}
