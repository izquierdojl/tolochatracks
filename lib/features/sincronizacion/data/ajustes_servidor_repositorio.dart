import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/servicios/credenciales.dart';

class ConfiguracionServidor {
  const ConfiguracionServidor({required this.url, required this.correo});

  final String url;
  final String correo;

  String get destino => '$url|$correo';
}

String? normalizarUrlServidor(String texto) {
  final uri = Uri.tryParse(texto.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  var ruta = uri.path.replaceAll(RegExp(r'/+$'), '');
  if (ruta.endsWith('/api/v1')) {
    ruta = ruta.substring(0, ruta.length - '/api/v1'.length);
  }
  return uri.replace(path: ruta).toString();
}

String normalizarCorreo(String texto) => texto.trim().toLowerCase();

class AjustesServidorRepositorio {
  AjustesServidorRepositorio({required this.secretos});

  static const claveUrl = 'config.servidor.url';
  static const claveCorreo = 'config.servidor.correo';
  static const claveBloqueo = 'config.servidor.bloqueo';
  static const claveSecretaContrasena = 'servidor.contrasena';
  static const claveSecretaSesion = 'servidor.sesion';

  final AlmacenSecreto secretos;

  Future<ConfiguracionServidor?> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.get(claveUrl);
    final correo = prefs.get(claveCorreo);
    if (url is! String || correo is! String) return null;
    if (url.isEmpty || correo.isEmpty) return null;
    return ConfiguracionServidor(url: url, correo: correo);
  }

  Future<void> guardar(
    ConfiguracionServidor configuracion,
    String contrasena,
  ) async {
    await secretos.escribir(claveSecretaContrasena, contrasena);
    await secretos.borrar(claveSecretaSesion);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(claveUrl, configuracion.url);
    await prefs.setString(claveCorreo, configuracion.correo);
    await prefs.remove(claveBloqueo);
  }

  Future<void> quitar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(claveUrl);
    await prefs.remove(claveCorreo);
    await prefs.remove(claveBloqueo);
    await secretos.borrar(claveSecretaContrasena);
    await secretos.borrar(claveSecretaSesion);
  }

  Future<String?> contrasena() => secretos.leer(claveSecretaContrasena);

  Future<String?> sesion(String destino) async {
    final guardada = await secretos.leer(claveSecretaSesion);
    final partes = guardada?.split('\n');
    if (partes == null || partes.length != 2 || partes[0] != destino) {
      return null;
    }
    return partes[1];
  }

  Future<void> guardarSesion(String destino, String cookie) =>
      secretos.escribir(claveSecretaSesion, '$destino\n$cookie');

  Future<String?> bloqueo() async {
    final prefs = await SharedPreferences.getInstance();
    final motivo = prefs.get(claveBloqueo);
    return motivo is String ? motivo : null;
  }

  Future<void> guardarBloqueo(String? motivo) async {
    final prefs = await SharedPreferences.getInstance();
    if (motivo == null) {
      await prefs.remove(claveBloqueo);
    } else {
      await prefs.setString(claveBloqueo, motivo);
    }
  }
}
