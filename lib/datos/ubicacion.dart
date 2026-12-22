import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

/// La carpeta de datos no existe y no se pudo crear, o no admite escritura.
class CarpetaDatosNoDisponible implements Exception {
  const CarpetaDatosNoDisponible(this.ruta, this.causa);

  final String ruta;
  final Object causa;

  String get mensaje =>
      'JJ Wallet no puede guardar datos en esta carpeta:\n$ruta\n\n'
      'Mueve la carpeta de JJ Wallet a un lugar donde tengas permiso de escritura '
      '(por ejemplo, Documentos o una memoria USB) y vuelve a abrirla.';

  @override
  String toString() => 'CarpetaDatosNoDisponible($ruta)';
}

/// Decide dónde vive la carpeta de datos.
///
/// En release, `datos/` junto al `.exe` (la app es portable). En debug, `.datos_dev/` en la raíz
/// del proyecto, para no mezclar pruebas con datos reales.
String resolverRutaCarpetaDatos({
  required bool esDebug,
  required String rutaEjecutable,
  required String directorioActual,
}) {
  if (esDebug) {
    return p.join(directorioActual, '.datos_dev');
  }
  return p.join(p.dirname(rutaEjecutable), 'datos');
}

/// Crea la carpeta si hace falta y comprueba que se puede escribir en ella.
Directory prepararCarpetaDatos(String ruta) {
  try {
    final carpeta = Directory(ruta)..createSync(recursive: true);
    final prueba = File(p.join(ruta, '.prueba_escritura'));
    prueba.writeAsStringSync('ok', flush: true);
    prueba.deleteSync();
    return carpeta;
  } on FileSystemException catch (e) {
    throw CarpetaDatosNoDisponible(ruta, e);
  }
}

/// Archivos dentro de la carpeta de datos.
final class RutasDatos {
  const RutasDatos(this.carpeta);

  final Directory carpeta;

  File get base => File(p.join(carpeta.path, 'jj_wallet.db'));
  File get llaves => File(p.join(carpeta.path, 'llaves.json'));
  File get enUso => File(p.join(carpeta.path, '.en_uso'));

  /// Registro técnico (sección 7, punto 12).
  Directory get logs => Directory(p.join(carpeta.path, 'logs'));
}

/// Carpeta de datos de esta ejecución, lista para escribir.
Directory obtenerCarpetaDatos() => prepararCarpetaDatos(
  resolverRutaCarpetaDatos(
    esDebug: kDebugMode,
    rutaEjecutable: Platform.resolvedExecutable,
    directorioActual: Directory.current.path,
  ),
);
