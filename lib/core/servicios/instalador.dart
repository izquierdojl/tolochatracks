import 'package:flutter/services.dart';

abstract interface class ServicioInstalador {
  Future<bool> puedeInstalar();

  Future<void> pedirPermisoInstalacion();

  Future<bool> abrirInstalador(String rutaArchivo);
}

class ServicioInstaladorCanal implements ServicioInstalador {
  const ServicioInstaladorCanal();

  static const _canal = MethodChannel(
    'com.izquierdojl.tolochatracks/actualizacion',
  );

  @override
  Future<bool> puedeInstalar() async {
    try {
      return await _canal.invokeMethod<bool>('puedeInstalar') ?? false;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> pedirPermisoInstalacion() async {
    try {
      await _canal.invokeMethod<bool>('pedirPermisoInstalacion');
    } on Object {
      // En tests o plataformas sin canal no hay nada que abrir.
    }
  }

  @override
  Future<bool> abrirInstalador(String rutaArchivo) async {
    try {
      return await _canal.invokeMethod<bool>('abrirInstalador', {
            'ruta': rutaArchivo,
          }) ??
          false;
    } on Object {
      return false;
    }
  }
}
