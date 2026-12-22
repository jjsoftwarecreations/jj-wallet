import 'dart:typed_data';

import 'package:cryptography/dart.dart';

import '../core/resultado.dart';
import 'kdf.dart';

/// Base32 de Crockford: sin I, L, O ni U para evitar confusiones al copiar a mano.
const _alfabeto = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

/// Caracteres de datos (128 bits → 26 símbolos de 5 bits) y de verificación.
const _simbolosDatos = 26;
const _simbolosVerificacion = 2;
const _simbolosPorGrupo = 4;

/// Número de grupos de 4 caracteres de la clave (7).
const gruposClaveRecuperacion = (_simbolosDatos + _simbolosVerificacion) ~/ _simbolosPorGrupo;

/// Clave de recuperación de 128 bits, mostrada como `XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX`.
///
/// Los dos últimos caracteres son una suma de verificación (SHA-256), así que un error al
/// copiarla se detecta antes de gastar tiempo en Argon2id.
final class ClaveRecuperacion {
  ClaveRecuperacion._(this._texto);

  /// Genera una clave nueva con 128 bits aleatorios seguros.
  factory ClaveRecuperacion.generar() => ClaveRecuperacion.desdeBytes(bytesAleatorios(16));

  factory ClaveRecuperacion.desdeBytes(Uint8List bytes) {
    if (bytes.length != 16) {
      throw ArgumentError('La clave de recuperación tiene 16 bytes.');
    }
    final datos = _aBase32(bytes, _simbolosDatos);
    return ClaveRecuperacion._('$datos${_verificacion(datos)}');
  }

  /// Texto continuo, sin guiones. Es el secreto que entra a Argon2id.
  final String _texto;

  String get secreto => _texto;

  /// Los 7 grupos de 4 caracteres.
  List<String> get grupos => [
    for (var i = 0; i < _texto.length; i += _simbolosPorGrupo)
      _texto.substring(i, i + _simbolosPorGrupo),
  ];

  /// `XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX`.
  String get formateada => grupos.join('-');

  /// Interpreta lo que escribe la persona: ignora espacios y guiones, acepta minúsculas y corrige
  /// las confusiones típicas (O → 0, I y L → 1).
  static Resultado<ClaveRecuperacion> parsear(String texto) {
    final normalizado = normalizar(texto);
    if (normalizado.length != _simbolosDatos + _simbolosVerificacion ||
        normalizado.split('').any((c) => !_alfabeto.contains(c))) {
      return const Fallo(
        ErrorEntrada(
          'clave_recuperacion_formato',
          'La clave de recuperación tiene 7 grupos de 4 letras o números. Revisa que esté completa.',
        ),
      );
    }
    final datos = normalizado.substring(0, _simbolosDatos);
    if (_verificacion(datos) != normalizado.substring(_simbolosDatos)) {
      return const Fallo(
        ErrorEntrada(
          'clave_recuperacion_verificacion',
          'Parece que hay un error al copiar la clave de recuperación. Revísala letra por letra.',
        ),
      );
    }
    return Exito(ClaveRecuperacion._(normalizado));
  }

  static String normalizar(String texto) => texto
      .toUpperCase()
      .replaceAll(RegExp(r'[\s\-]'), '')
      .replaceAll('O', '0')
      .replaceAll(RegExp('[IL]'), '1');

  @override
  bool operator ==(Object other) => other is ClaveRecuperacion && other._texto == _texto;

  @override
  int get hashCode => _texto.hashCode;

  /// Nunca muestra la clave por accidente (por ejemplo, en un log).
  @override
  String toString() => 'ClaveRecuperacion(****)';
}

String _aBase32(List<int> bytes, int simbolos) {
  var acumulado = BigInt.zero;
  for (final b in bytes) {
    acumulado = (acumulado << 8) | BigInt.from(b);
  }
  // Ajusta a exactamente `simbolos` × 5 bits: rellena con ceros o descarta los bits sobrantes.
  final desplazamiento = simbolos * 5 - bytes.length * 8;
  acumulado = desplazamiento >= 0 ? acumulado << desplazamiento : acumulado >> -desplazamiento;
  final texto = StringBuffer();
  for (var i = simbolos - 1; i >= 0; i--) {
    texto.write(_alfabeto[((acumulado >> (i * 5)) & BigInt.from(31)).toInt()]);
  }
  return texto.toString();
}

String _verificacion(String datos) {
  final resumen = const DartSha256().hashSync(datos.codeUnits).bytes;
  return _aBase32(resumen.sublist(0, 2), _simbolosVerificacion);
}
