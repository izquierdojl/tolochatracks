import 'package:flutter_test/flutter_test.dart';
import 'package:tolochatracks/core/models/version_release.dart';

Map<String, Object?> respuestaGitHub({
  Object? tag = 'v0.11.0',
  Object? assets = const [
    {
      'name': 'tolochatracks.apk',
      'browser_download_url': 'https://github.com/izquierdojl/tolochatracks/releases/download/v0.11.0/tolochatracks.apk',
      'size': 55882184,
      'digest': 'sha256:abc123',
    },
    {
      'name': 'tolochatracks.apk.sha256',
      'browser_download_url': 'https://example.com/tolochatracks.apk.sha256',
      'size': 84,
    },
  ],
}) => {'tag_name': tag, 'assets': assets};

void main() {
  group('VersionRelease.desdeJson', () {
    test('extrae la etiqueta, versión, url, tamaño y digest del APK', () {
      final release = VersionRelease.desdeJson(respuestaGitHub());
      expect(release, isNotNull);
      expect(release!.etiqueta, 'v0.11.0');
      expect(release.version, '0.11.0');
      expect(release.urlApk, contains('tolochatracks.apk'));
      expect(release.tamanoBytes, 55882184);
      expect(release.digest, 'sha256:abc123');
    });

    test('acepta una etiqueta sin la v inicial', () {
      final release = VersionRelease.desdeJson(respuestaGitHub(tag: '0.11.0'));
      expect(release!.version, '0.11.0');
    });

    test('ignora una respuesta que no es un mapa', () {
      expect(VersionRelease.desdeJson('no-soy-json'), isNull);
      expect(VersionRelease.desdeJson(null), isNull);
    });

    test('ignora etiquetas que no son una tripleta', () {
      expect(VersionRelease.desdeJson(respuestaGitHub(tag: 'abc')), isNull);
      expect(VersionRelease.desdeJson(respuestaGitHub(tag: 'v1.2')), isNull);
      expect(VersionRelease.desdeJson(respuestaGitHub(tag: 11)), isNull);
    });

    test('ignora la respuesta si falta el APK o su url', () {
      expect(
        VersionRelease.desdeJson(respuestaGitHub(assets: const <Object?>[])),
        isNull,
      );
      expect(
        VersionRelease.desdeJson(
          respuestaGitHub(
            assets: const [
              {'name': 'tolochatracks.apk', 'browser_download_url': ''},
            ],
          ),
        ),
        isNull,
      );
    });
  });

  group('compararVersiones', () {
    test('detecta una versión mayor', () {
      expect(esVersionMayor('v0.11.0', '0.10.1'), isTrue);
      expect(esVersionMayor('1.0.0', '0.99.9'), isTrue);
      expect(compararVersiones('0.11.0', '0.10.1'), greaterThan(0));
    });

    test('ignora el número de build', () {
      expect(esVersionMayor('v0.10.1', '0.10.1+21'), isFalse);
      expect(compararVersiones('0.10.1+21', 'v0.10.1'), 0);
    });

    test('no ofrece downgrade', () {
      expect(esVersionMayor('v0.9.0', '0.10.1'), isFalse);
      expect(compararVersiones('0.9.0', '0.10.1'), lessThan(0));
    });

    test('una versión mal formada nunca es mayor', () {
      expect(esVersionMayor('abc', '0.10.1'), isFalse);
      expect(esVersionMayor('v0.11.0', 'abc'), isFalse);
      expect(compararVersiones('abc', '0.10.1'), isNull);
    });
  });
}
