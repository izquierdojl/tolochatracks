import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/version_release.dart';

class DescargaCanceladaException implements Exception {
  const DescargaCanceladaException();
}

class DescargaInvalidaException implements Exception {
  const DescargaInvalidaException();
}

class DescargaFallidaException implements Exception {
  const DescargaFallidaException();
}

typedef ProgresoDescarga = void Function(int recibidos, int total);

class _DigestCapturer implements Sink<Digest> {
  Digest? _valor;

  Digest get valor => _valor!;

  @override
  void add(Digest data) {
    _valor = data;
  }

  @override
  void close() {}
}

abstract interface class ServicioActualizaciones {
  Future<VersionRelease?> obtenerUltimaRelease();

  Future<File> descargarApk(
    VersionRelease release, {
    ProgresoDescarga? progreso,
    bool Function()? cancelado,
  });
}

class ServicioActualizacionesGitHub implements ServicioActualizaciones {
  const ServicioActualizacionesGitHub();

  static const _urlApi =
      'https://api.github.com/repos/izquierdojl/tolochatracks/releases/latest';
  static const _userAgent = 'TolochaTracks';

  @override
  Future<VersionRelease?> obtenerUltimaRelease() async {
    final cliente = HttpClient()..userAgent = _userAgent;
    try {
      final peticion = await cliente
          .getUrl(Uri.parse(_urlApi))
          .timeout(const Duration(seconds: 15));
      peticion.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      final respuesta = await peticion.close().timeout(
        const Duration(seconds: 15),
      );
      if (respuesta.statusCode != HttpStatus.ok) return null;
      final cuerpo = await respuesta
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 15));
      return VersionRelease.desdeJson(jsonDecode(cuerpo));
    } on Object {
      return null;
    } finally {
      cliente.close(force: true);
    }
  }

  @override
  Future<File> descargarApk(
    VersionRelease release, {
    ProgresoDescarga? progreso,
    bool Function()? cancelado,
  }) async {
    final temporal = await getTemporaryDirectory();
    final carpeta = Directory(p.join(temporal.path, 'actualizacion'));
    if (!await carpeta.exists()) {
      await carpeta.create(recursive: true);
    }
    final archivo = File(p.join(carpeta.path, 'tolochatracks.apk'));
    if (await archivo.exists()) await archivo.delete();

    final cliente = HttpClient()..userAgent = _userAgent;
    try {
      final peticion = await cliente.getUrl(Uri.parse(release.urlApk));
      final respuesta = await peticion.close();
      if (respuesta.statusCode != HttpStatus.ok) {
        throw const DescargaFallidaException();
      }
      final total = respuesta.contentLength > 0
          ? respuesta.contentLength
          : release.tamanoBytes;
      final digestSink = _DigestCapturer();
      final hashSink = sha256.startChunkedConversion(digestSink);
      final salida = archivo.openWrite();
      var recibidos = 0;
      try {
        await for (final chunk in respuesta) {
          if (cancelado?.call() ?? false) {
            throw const DescargaCanceladaException();
          }
          salida.add(chunk);
          hashSink.add(chunk);
          recibidos += chunk.length;
          progreso?.call(recibidos, total);
        }
      } finally {
        await salida.close();
        hashSink.close();
      }
      if (!_digestCoincide(digestSink.valor.toString(), release.digest)) {
        throw const DescargaInvalidaException();
      }
      return archivo;
    } on DescargaCanceladaException {
      await _borrarSiExiste(archivo);
      rethrow;
    } on DescargaInvalidaException {
      await _borrarSiExiste(archivo);
      rethrow;
    } on DescargaFallidaException {
      await _borrarSiExiste(archivo);
      rethrow;
    } on Object {
      await _borrarSiExiste(archivo);
      rethrow;
    } finally {
      cliente.close(force: true);
    }
  }

  static bool _digestCoincide(String calculado, String? esperado) {
    if (esperado == null) return false;
    final limpio = esperado.trim().toLowerCase();
    final hexEsperado = limpio.startsWith('sha256:')
        ? limpio.substring('sha256:'.length)
        : limpio;
    return calculado.toLowerCase() == hexEsperado;
  }

  static Future<void> _borrarSiExiste(File archivo) async {
    try {
      if (await archivo.exists()) await archivo.delete();
    } on Object {
      // El temporal se limpia solo; no hay nada que avisar.
    }
  }
}
