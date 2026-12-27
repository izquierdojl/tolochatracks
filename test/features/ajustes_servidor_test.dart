import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tolochatracks/features/sincronizacion/data/ajustes_servidor_repositorio.dart';

import '../apoyo/falsos.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('normaliza la URL y rechaza las no seguras', () {
    expect(
      normalizarUrlServidor(' https://Rutas.Ejemplo.es/ '),
      'https://rutas.ejemplo.es',
    );
    expect(
      normalizarUrlServidor('https://ejemplo.es/tracks/api/v1/'),
      'https://ejemplo.es/tracks',
    );
    for (final mala in [
      'http://ejemplo.es',
      'ejemplo.es',
      'https://',
      'https://u:p@ejemplo.es',
      'https://ejemplo.es?a=1',
    ]) {
      expect(normalizarUrlServidor(mala), isNull, reason: mala);
    }
  });

  test('guarda la contraseña solo en el almacén secreto', () async {
    final secretos = AlmacenSecretoFalso();
    final repositorio = AjustesServidorRepositorio(secretos: secretos);
    await repositorio.guardar(
      const ConfiguracionServidor(url: 'https://a.es', correo: 'a@b.es'),
      'secreta',
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().map(prefs.get), isNot(contains('secreta')));
    expect((await repositorio.cargar())!.destino, 'https://a.es|a@b.es');
    expect(await repositorio.contrasena(), 'secreta');

    await repositorio.quitar();
    expect(await repositorio.cargar(), isNull);
    expect(secretos.valores, isEmpty);
  });

  test('una contraseña ilegible no rompe la carga', () async {
    final secretos = AlmacenSecretoFalso();
    final repositorio = AjustesServidorRepositorio(secretos: secretos);
    await repositorio.guardar(
      const ConfiguracionServidor(url: 'https://a.es', correo: 'a@b.es'),
      'secreta',
    );
    secretos.ilegible = true;
    expect(await repositorio.cargar(), isNotNull);
    expect(await repositorio.contrasena(), isNull);
  });

  test('la sesión guardada solo vale para su destino', () async {
    final repositorio = AjustesServidorRepositorio(
      secretos: AlmacenSecretoFalso(),
    );
    await repositorio.guardarSesion('uno', 'abc');
    expect(await repositorio.sesion('uno'), 'abc');
    expect(await repositorio.sesion('otro'), isNull);
  });
}
