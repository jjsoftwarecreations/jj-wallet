import 'dart:io';

import 'package:path/path.dart' as p;

/// Registro técnico (sección 7, punto 12): eventos de la app y errores, en `datos/logs/`, con
/// rotación y **sin datos sensibles**.
///
/// Solo recibe códigos de evento y detalles fijos (nunca la contraseña, la clave de recuperación,
/// la llave ni montos). De los errores guarda el tipo, el mensaje con todos los dígitos
/// enmascarados (así no puede quedar un monto) y la pila, que solo tiene archivos y líneas del
/// código.
class RegistroTecnico {
  RegistroTecnico(
    this.carpeta, {
    this.tamanoMaximo = 256 * 1024,
    this.anteriores = 3,
    DateTime Function()? reloj,
  }) : _reloj = reloj ?? DateTime.now;

  /// Carpeta `logs` dentro de la carpeta de datos.
  final Directory carpeta;

  /// Al pasar de este tamaño, el archivo actual pasa a ser `jj_wallet.1.log`.
  final int tamanoMaximo;

  /// Cuántos archivos anteriores se conservan (`.1` es el más reciente).
  final int anteriores;
  final DateTime Function() _reloj;

  File get actual => File(p.join(carpeta.path, 'jj_wallet.log'));

  File _anterior(int n) => File(p.join(carpeta.path, 'jj_wallet.$n.log'));

  /// Primera línea de cada ejecución, con la versión de la app (un dato fijo, no sensible).
  void inicio(String version) => _escribir('INFO  inicio · JJ Wallet $version');

  /// Anota un evento, por ejemplo `desbloqueo` o `respaldo_creado`.
  void evento(String codigo, [String? detalle]) =>
      _escribir('INFO  $codigo${detalle == null ? '' : ' · ${sinDigitos(detalle)}'}');

  /// Anota un error no controlado.
  void error(Object error, StackTrace? pila) {
    final mensaje = sinDigitos('$error'.split('\n').first);
    _escribir('ERROR ${error.runtimeType}: $mensaje${pila == null ? '' : '\n$pila'}');
  }

  /// Reemplaza cada dígito por `#`: ningún número (monto, fecha, id) llega al registro.
  static String sinDigitos(String texto) => texto.replaceAll(RegExp(r'\d'), '#');

  void _escribir(String linea) {
    try {
      carpeta.createSync(recursive: true);
      if (actual.existsSync() && actual.lengthSync() >= tamanoMaximo) {
        _rotar();
      }
      actual.writeAsStringSync(
        '${_reloj().toUtc().toIso8601String()} $linea\n',
        mode: FileMode.append,
        flush: true,
      );
    } on FileSystemException {
      // El registro es una ayuda para diagnosticar: si no se puede escribir (carpeta de solo
      // lectura, disco lleno), la app sigue funcionando igual.
    }
  }

  void _rotar() {
    final ultimo = _anterior(anteriores);
    if (ultimo.existsSync()) {
      ultimo.deleteSync();
    }
    for (var n = anteriores - 1; n >= 1; n--) {
      final archivo = _anterior(n);
      if (archivo.existsSync()) {
        archivo.renameSync(_anterior(n + 1).path);
      }
    }
    actual.renameSync(_anterior(1).path);
  }
}
