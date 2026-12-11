enum ModoActuacionGrabacion {
  automatico(
    clave: 'automatico',
    etiqueta: 'Automático',
    descripcion:
        'Pausa sola si dejas de moverte o vas demasiado rápido para la '
        'actividad, y se reanuda al moverte de nuevo. En Bicicleta y Otras '
        'no se puede distinguir un coche por velocidad: en esas actividades '
        'solo se pausa al parar.',
  ),
  avisar(
    clave: 'avisar',
    etiqueta: 'Avisar',
    descripcion:
        'No pausa ni recorta nada: solo avisa en la notificación si sigues '
        'grabando sin moverte o a una velocidad imposible.',
  ),
  noHacerNada(
    clave: 'ninguno',
    etiqueta: 'No hacer nada',
    descripcion:
        'La grabación sigue hasta que la detengas tú, como siempre ha '
        'funcionado.',
  );

  const ModoActuacionGrabacion({
    required this.clave,
    required this.etiqueta,
    required this.descripcion,
  });

  final String clave;
  final String etiqueta;
  final String descripcion;

  static ModoActuacionGrabacion desdeClave(String? clave) {
    for (final modo in values) {
      if (modo.clave == clave) return modo;
    }
    return ModoActuacionGrabacion.automatico;
  }
}
