import 'resultado.dart';
import 'tasa.dart';

/// Cómo se muestra un monto. Por defecto, como en la hoja de cálculo que reemplaza: `$1,234.56`.
final class FormatoDinero {
  const FormatoDinero({this.simbolo = r'$', this.separadorMiles = ',', this.separadorDecimal = '.'})
    : assert(separadorMiles != separadorDecimal, 'Los separadores deben ser distintos.');

  static const predeterminado = FormatoDinero();

  final String simbolo;
  final String separadorMiles;
  final String separadorDecimal;
}

/// Monto en centavos enteros. Inmutable. Nunca usa `double`.
///
/// `$12,50` → `Dinero.centavos(1250)`. Toda multiplicación por una tasa o fracción redondea
/// medio hacia arriba al centavo en un solo lugar ([_escalar]).
final class Dinero implements Comparable<Dinero> {
  const Dinero.centavos(this.centavos);

  /// Monto en dólares enteros: `Dinero.unidades(12)` → `$12.00`.
  const Dinero.unidades(int unidades) : centavos = unidades * 100;

  static const cero = Dinero.centavos(0);

  /// Mayor monto que acepta [parsear]: `$999,999,999.99`.
  static const maximoEntrada = Dinero.centavos(99999999999);

  final int centavos;

  bool get esCero => centavos == 0;
  bool get esPositivo => centavos > 0;
  bool get esNegativo => centavos < 0;

  Dinero get abs => Dinero.centavos(centavos.abs());

  Dinero operator +(Dinero otro) => Dinero.centavos(centavos + otro.centavos);
  Dinero operator -(Dinero otro) => Dinero.centavos(centavos - otro.centavos);
  Dinero operator -() => Dinero.centavos(-centavos);

  /// Multiplica por un entero (cantidad de unidades, número de cuotas…).
  Dinero operator *(int factor) => Dinero.centavos(centavos * factor);

  bool operator <(Dinero otro) => centavos < otro.centavos;
  bool operator <=(Dinero otro) => centavos <= otro.centavos;
  bool operator >(Dinero otro) => centavos > otro.centavos;
  bool operator >=(Dinero otro) => centavos >= otro.centavos;

  static Dinero max(Dinero a, Dinero b) => a >= b ? a : b;
  static Dinero min(Dinero a, Dinero b) => a <= b ? a : b;

  /// Suma de todos los montos (cero si no hay ninguno).
  static Dinero suma(Iterable<Dinero> montos) => montos.fold(cero, (total, monto) => total + monto);

  /// Aplica una tasa, opcionalmente por una fracción del periodo: `saldo.porTasa(t, 1, 12)` es el
  /// interés mensual en 30/360; `saldo.porTasa(t, dias, 360)` en días reales/360.
  Dinero porTasa(Tasa tasa, [int numerador = 1, int denominador = 1]) => _escalar(
    BigInt.from(tasa.ppm) * BigInt.from(numerador),
    BigInt.from(Tasa.ppmPorCien) * BigInt.from(denominador),
  );

  /// Multiplica por `numerador / denominador` redondeando al centavo: `haber.porFraccion(1, 12)`.
  Dinero porFraccion(int numerador, int denominador) =>
      _escalar(BigInt.from(numerador), BigInt.from(denominador));

  /// Único punto de redondeo: medio hacia arriba, alejándose de cero en montos negativos
  /// (−0,005 → −0,01), para que el signo no cambie el resultado.
  Dinero _escalar(BigInt numerador, BigInt denominador) {
    if (denominador == BigInt.zero) {
      throw ArgumentError('El denominador no puede ser cero.');
    }
    if (denominador.isNegative) {
      numerador = -numerador;
      denominador = -denominador;
    }
    final producto = BigInt.from(centavos) * numerador;
    final absoluto = producto.abs();
    var cociente = absoluto ~/ denominador;
    if (absoluto.remainder(denominador) * BigInt.two >= denominador) {
      cociente += BigInt.one;
    }
    return Dinero.centavos((producto.isNegative ? -cociente : cociente).toInt());
  }

  /// Divide en [partes] iguales sin perder centavos; el residuo va a la última parte.
  /// `$10,000.00` en 3 → `$3,333.33`, `$3,333.33`, `$3,333.34`.
  List<Dinero> repartir(int partes) {
    if (partes <= 0) {
      throw ArgumentError.value(partes, 'partes', 'Debe ser mayor que cero.');
    }
    final base = centavos ~/ partes;
    final ultima = centavos - base * (partes - 1);
    return [for (var i = 0; i < partes - 1; i++) Dinero.centavos(base), Dinero.centavos(ultima)];
  }

  /// Interpreta un monto escrito por el usuario.
  ///
  /// Acepta `12.50`, `12,50`, `1,234.56`, `1.234,56`, `$ 12`, `-$5` y `.50`. Reglas:
  /// - Si aparecen punto y coma, el último es el decimal y el otro separa miles.
  /// - Si aparece un solo separador, una sola vez, seguido de exactamente 3 dígitos y con 1 a 3
  ///   dígitos antes (sin empezar en 0), separa miles: `1,234` → `$1,234.00`.
  /// - En cualquier otro caso, un separador único es el decimal: `12,5` → `$12.50`.
  /// - Máximo dos decimales y `$999,999,999.99`.
  static Resultado<Dinero> parsear(String texto) {
    final limpio = texto.replaceAll(RegExp(r'\s'), '');
    if (limpio.isEmpty) {
      return const Fallo(ErrorEntrada('monto_vacio', 'Escribe un monto.'));
    }
    final signo = RegExp(r'^(-?)\$?(-?)(.*)$').firstMatch(limpio)!;
    final negativo = signo.group(1)!.isNotEmpty || signo.group(2)!.isNotEmpty;
    final cuerpo = signo.group(3)!;
    Fallo<Dinero> invalido() => Fallo(
      ErrorEntrada('monto_invalido', '«${texto.trim()}» no es un monto válido. Ejemplo: 12,50'),
    );
    if ((signo.group(1)!.isNotEmpty && signo.group(2)!.isNotEmpty) ||
        cuerpo.isEmpty ||
        !RegExp(r'^[\d.,]+$').hasMatch(cuerpo)) {
      return invalido();
    }

    final puntos = '.'.allMatches(cuerpo).length;
    final comas = ','.allMatches(cuerpo).length;
    String? decimal;
    String? miles;
    if (puntos > 0 && comas > 0) {
      decimal = cuerpo.lastIndexOf('.') > cuerpo.lastIndexOf(',') ? '.' : ',';
      miles = decimal == '.' ? ',' : '.';
      if ((decimal == '.' ? puntos : comas) > 1) {
        return invalido();
      }
    } else if (puntos + comas > 0) {
      final separador = puntos > 0 ? '.' : ',';
      final partes = cuerpo.split(separador);
      final esMiles =
          partes.length > 2 ||
          (partes[1].length == 3 &&
              partes[0].isNotEmpty &&
              partes[0].length <= 3 &&
              !partes[0].startsWith('0'));
      if (esMiles) {
        miles = separador;
      } else {
        decimal = separador;
      }
    }

    var parteEntera = cuerpo;
    var parteDecimal = '';
    if (decimal != null) {
      final corte = cuerpo.lastIndexOf(decimal);
      parteEntera = cuerpo.substring(0, corte);
      parteDecimal = cuerpo.substring(corte + 1);
      if (parteDecimal.isEmpty) {
        return invalido();
      }
      if (parteDecimal.length > 2) {
        return const Fallo(
          ErrorEntrada('monto_demasiados_decimales', 'Un monto admite hasta 2 decimales.'),
        );
      }
    }
    if (miles != null) {
      final grupos = parteEntera.split(miles);
      final gruposValidos =
          grupos.first.isNotEmpty &&
          grupos.first.length <= 3 &&
          grupos.skip(1).every((g) => g.length == 3);
      if (!gruposValidos) {
        return Fallo(
          ErrorEntrada(
            'monto_miles_invalidos',
            '«${texto.trim()}» tiene los separadores de miles mal puestos. Ejemplo: 1,234.56',
          ),
        );
      }
      parteEntera = grupos.join();
    }

    final enteroSinCeros = parteEntera.replaceFirst(RegExp('^0+'), '');
    if (enteroSinCeros.length > 9) {
      return const Fallo(
        ErrorEntrada('monto_demasiado_grande', r'El monto no puede pasar de $999,999,999.99.'),
      );
    }
    final centavos =
        int.parse(enteroSinCeros.isEmpty ? '0' : enteroSinCeros) * 100 +
        int.parse(parteDecimal.padRight(2, '0'));
    return Exito(Dinero.centavos(negativo ? -centavos : centavos));
  }

  /// Texto para mostrar: `$1,234.56`, `-$5.00`.
  String formatear({FormatoDinero formato = FormatoDinero.predeterminado, bool conSimbolo = true}) {
    final absoluto = centavos.abs();
    final entero = (absoluto ~/ 100).toString();
    final decimales = (absoluto % 100).toString().padLeft(2, '0');
    final grupos = <String>[];
    for (var fin = entero.length; fin > 0; fin -= 3) {
      grupos.insert(0, entero.substring(fin - 3 < 0 ? 0 : fin - 3, fin));
    }
    final numero = '${grupos.join(formato.separadorMiles)}${formato.separadorDecimal}$decimales';
    return '${centavos < 0 ? '-' : ''}${conSimbolo ? formato.simbolo : ''}$numero';
  }

  @override
  int compareTo(Dinero other) => centavos.compareTo(other.centavos);

  @override
  bool operator ==(Object other) => other is Dinero && other.centavos == centavos;

  @override
  int get hashCode => centavos.hashCode;

  @override
  String toString() => formatear();
}
