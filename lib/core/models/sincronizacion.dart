import 'package:flutter/foundation.dart';

enum EstadoSincronizacion { pendiente, sincronizada, rechazada }

@immutable
class Sincronizacion {
  const Sincronizacion({
    required this.estado,
    required this.destino,
    this.idRemoto,
    this.motivo,
  });

  final EstadoSincronizacion estado;
  final String destino;
  final int? idRemoto;
  final String? motivo;

  Sincronizacion comoPendiente() => Sincronizacion(
    estado: EstadoSincronizacion.pendiente,
    destino: destino,
    idRemoto: idRemoto,
  );

  Map<String, Object?> aJson() => {
    'estado': estado.name,
    'destino': destino,
    if (idRemoto != null) 'idRemoto': idRemoto,
    if (motivo != null) 'motivo': motivo,
  };

  static Sincronizacion? desdeJson(Object? json) {
    if (json is! Map) return null;
    final destino = json['destino'];
    final estado = EstadoSincronizacion.values.asNameMap()[json['estado']];
    if (destino is! String || destino.isEmpty || estado == null) return null;
    final idRemoto = json['idRemoto'];
    final motivo = json['motivo'];
    return Sincronizacion(
      estado: estado,
      destino: destino,
      idRemoto: idRemoto is int ? idRemoto : null,
      motivo: motivo is String ? motivo : null,
    );
  }
}
