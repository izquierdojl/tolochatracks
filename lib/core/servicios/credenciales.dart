import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AlmacenSecreto {
  Future<String?> leer(String clave);
  Future<void> escribir(String clave, String valor);
  Future<void> borrar(String clave);
}

class AlmacenSecretoSeguro implements AlmacenSecreto {
  const AlmacenSecretoSeguro();

  static const _almacen = FlutterSecureStorage();

  @override
  Future<String?> leer(String clave) async {
    try {
      return await _almacen.read(key: clave);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> escribir(String clave, String valor) =>
      _almacen.write(key: clave, value: valor);

  @override
  Future<void> borrar(String clave) async {
    try {
      await _almacen.delete(key: clave);
    } on Object {
      return;
    }
  }
}
