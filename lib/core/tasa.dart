import 'resultado.dart';

/// Tasa o porcentaje guardado en partes por millón (ppm): 23 % → 230000; 8,33 % → 83300.
///
/// Un ppm equivale a 0,0001 %, así que cualquier porcentaje con hasta cuatro decimales es exacto.
final class Tasa implements Comparable<Tasa> {
  const Tasa.ppm(this.ppm) : assert(ppm >= 0, 'Una tasa no puede ser negativa.');

  static const cero = Tasa.ppm(0);

  /// Partes por millón en un 100 %.
  static const ppmPorCien = 1000000;

  /// Tope razonable para validar entradas: 1000 %.
  static const ppmMaximo = 10 * ppmPorCien;

  static const _decimalesMaximos = 4;

  final int ppm;

  bool get esCero => ppm == 0;

  /// Interpreta un porcentaje escrito por el usuario: `23`, `8,33`, `10.75 %`, `0`.
  ///
  /// Acepta punto o coma decimal y hasta cuatro decimales. Rechaza negativos, separadores de
  /// miles y valores mayores que 1000 %.
  static Resultado<Tasa> parsear(String texto) {
    var limpio = texto.replaceAll(RegExp(r'\s'), '');
    if (limpio.endsWith('%')) {
      limpio = limpio.substring(0, limpio.length - 1);
    }
    if (limpio.isEmpty) {
      return const Fallo(ErrorEntrada('tasa_vacia', 'Escribe un porcentaje.'));
    }
    final coincidencia = RegExp(r'^(\d+)(?:[.,](\d+))?$').firstMatch(limpio);
    if (coincidencia == null) {
      return Fallo(
        ErrorEntrada('tasa_invalida', '«$texto» no es un porcentaje válido. Ejemplo: 8,33'),
      );
    }
    final entero = coincidencia.group(1)!;
    final decimales = coincidencia.group(2) ?? '';
    if (decimales.length > _decimalesMaximos) {
      return const Fallo(
        ErrorEntrada('tasa_demasiados_decimales', 'El porcentaje admite hasta 4 decimales.'),
      );
    }
    if (entero.length > 5) {
      return const Fallo(
        ErrorEntrada('tasa_demasiado_alta', 'El porcentaje no puede pasar de 1000 %.'),
      );
    }
    final ppm = int.parse(entero) * 10000 + int.parse(decimales.padRight(_decimalesMaximos, '0'));
    if (ppm > ppmMaximo) {
      return const Fallo(
        ErrorEntrada('tasa_demasiado_alta', 'El porcentaje no puede pasar de 1000 %.'),
      );
    }
    return Exito(Tasa.ppm(ppm));
  }

  /// Porcentaje legible sin ceros sobrantes: `23 %`, `8.33 %`, `10.75 %`.
  String formatear({String separadorDecimal = '.'}) {
    final entero = ppm ~/ 10000;
    final decimales = (ppm % 10000).toString().padLeft(_decimalesMaximos, '0');
    final recortados = decimales.replaceFirst(RegExp(r'0+$'), '');
    final numero = recortados.isEmpty ? '$entero' : '$entero$separadorDecimal$recortados';
    return '$numero %';
  }

  @override
  int compareTo(Tasa other) => ppm.compareTo(other.ppm);

  @override
  bool operator ==(Object other) => other is Tasa && other.ppm == ppm;

  @override
  int get hashCode => ppm.hashCode;

  @override
  String toString() => formatear();
}
