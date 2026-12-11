class VersionRelease {
  const VersionRelease({
    required this.etiqueta,
    required this.version,
    required this.urlApk,
    required this.tamanoBytes,
    this.digest,
  });

  final String etiqueta;
  final String version;
  final String urlApk;
  final int tamanoBytes;
  final String? digest;

  static VersionRelease? desdeJson(Object? json) {
    if (json is! Map) return null;
    final etiqueta = json['tag_name'];
    if (etiqueta is! String) return null;
    final version = normalizarVersion(etiqueta);
    if (version == null) return null;
    final assets = json['assets'];
    if (assets is! List) return null;
    for (final asset in assets) {
      if (asset is! Map || asset['name'] != 'tolochatracks.apk') continue;
      final url = asset['browser_download_url'];
      if (url is! String || url.isEmpty) return null;
      final tamano = asset['size'];
      final digest = asset['digest'];
      return VersionRelease(
        etiqueta: etiqueta,
        version: version,
        urlApk: url,
        tamanoBytes: tamano is int ? tamano : 0,
        digest: digest is String && digest.isNotEmpty ? digest : null,
      );
    }
    return null;
  }
}

String? normalizarVersion(String texto) {
  var limpio = texto.trim();
  if (limpio.startsWith('v') || limpio.startsWith('V')) {
    limpio = limpio.substring(1);
  }
  final mas = limpio.indexOf('+');
  if (mas >= 0) limpio = limpio.substring(0, mas);
  final guion = limpio.indexOf('-');
  if (guion >= 0) limpio = limpio.substring(0, guion);
  final partes = limpio.split('.');
  if (partes.length != 3) return null;
  final valores = <int>[];
  for (final parte in partes) {
    if (!RegExp(r'^\d+$').hasMatch(parte)) return null;
    valores.add(int.parse(parte));
  }
  return valores.join('.');
}

int? compararVersiones(String a, String b) {
  final partesA = normalizarVersion(a)?.split('.');
  final partesB = normalizarVersion(b)?.split('.');
  if (partesA == null || partesB == null) return null;
  for (var i = 0; i < 3; i++) {
    final diferencia = int.parse(partesA[i]) - int.parse(partesB[i]);
    if (diferencia != 0) return diferencia;
  }
  return 0;
}

bool esVersionMayor(String candidata, String instalada) {
  final comparacion = compararVersiones(candidata, instalada);
  return comparacion != null && comparacion > 0;
}
