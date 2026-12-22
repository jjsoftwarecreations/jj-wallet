import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/resultado.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:test/test.dart';

Dinero c(int centavos) => Dinero.centavos(centavos);

Dinero parsearOk(String texto) => Dinero.parsear(texto).valorOLanzar;

String codigoError(String texto) => Dinero.parsear(texto).errorONulo!.codigo;

void main() {
  group('aritmética', () {
    test('suma, resta, negación y multiplicación por entero', () {
      expect(c(1250) + c(750), c(2000));
      expect(c(1000) - c(1250), c(-250));
      expect(-c(300), c(-300));
      expect(c(1250) * 3, c(3750));
      expect(const Dinero.unidades(12), c(1200));
    });

    test('suma de una lista, incluida la vacía', () {
      expect(Dinero.suma([c(1), c(2), c(3)]), c(6));
      expect(Dinero.suma(const []), Dinero.cero);
    });

    test('comparaciones, máximo, mínimo y valor absoluto', () {
      expect(c(1) < c(2), isTrue);
      expect(c(2) <= c(2), isTrue);
      expect(c(3) > c(2), isTrue);
      expect(c(2) >= c(3), isFalse);
      expect(Dinero.max(Dinero.cero, c(-15000)), Dinero.cero);
      expect(Dinero.min(c(5), c(7)), c(5));
      expect(c(-5).abs, c(5));
      expect([c(3), c(1), c(2)]..sort(), [c(1), c(2), c(3)]);
    });

    test('estado del signo', () {
      expect(Dinero.cero.esCero, isTrue);
      expect(c(1).esPositivo, isTrue);
      expect(c(-1).esNegativo, isTrue);
    });

    test('igualdad por valor', () {
      expect(c(100), c(100));
      expect(c(100).hashCode, c(100).hashCode);
      expect(c(100) == c(101), isFalse);
    });
  });

  group('repartir sin pérdida', () {
    test(r'$10,000.00 en 3 → 3,333.33 / 3,333.33 / 3,333.34', () {
      expect(c(1000000).repartir(3), [c(333333), c(333333), c(333334)]);
    });

    test('la suma de las partes siempre es el total', () {
      for (final total in [0, 1, 7, 99, 100000, 1234567, -1000]) {
        for (final partes in [1, 2, 3, 7, 12, 360]) {
          final reparto = c(total).repartir(partes);
          expect(reparto, hasLength(partes));
          expect(Dinero.suma(reparto), c(total), reason: '$total en $partes');
        }
      }
    });

    test('rechaza cero o menos partes', () {
      expect(() => c(100).repartir(0), throwsArgumentError);
      expect(() => c(100).repartir(-2), throwsArgumentError);
    });
  });

  group('redondeo medio hacia arriba', () {
    test('fixture 10.2: rol con haber de \$1,350.00 y SBU de \$460.00', () {
      final haber = c(135000);
      expect(
        haber.porTasa(const Tasa.ppm(94500)),
        c(12758),
      ); // seguridad social 9,45 %: 127,575 → 127,58
      expect(haber.porFraccion(1, 12), c(11250)); // décimo tercero
      expect(haber.porTasa(const Tasa.ppm(83300)), c(11246)); // 112,455 → 112,46
      expect(c(46000).porFraccion(1, 12), c(3833)); // décimo cuarto 38,333 → 38,33
    });

    test('fixture 10.2: haber de \$1,600.00 recalcula todo', () {
      final haber = c(160000);
      expect(haber.porTasa(const Tasa.ppm(94500)), c(15120));
      expect(haber.porFraccion(1, 12), c(13333));
      expect(haber.porTasa(const Tasa.ppm(83300)), c(13328));
    });

    test('exactamente medio centavo sube; menos de medio baja', () {
      expect(c(1).porFraccion(1, 2), c(1)); // 0,5 → 1
      expect(c(3).porFraccion(1, 2), c(2)); // 1,5 → 2
      expect(c(1).porFraccion(49, 100), Dinero.cero); // 0,49 → 0
      expect(c(1).porFraccion(51, 100), c(1)); // 0,51 → 1
    });

    test('en negativos se aleja de cero, simétrico a los positivos', () {
      expect(c(-1).porFraccion(1, 2), c(-1));
      expect(c(-3).porFraccion(1, 2), c(-2));
      expect(c(-1).porFraccion(49, 100), Dinero.cero);
      expect(c(3).porFraccion(-1, 2), c(-2));
      expect(c(3).porFraccion(1, -2), c(-2));
    });

    test('interés mensual 30/360 y por días: fixture 10.1 A', () {
      final tasa = const Tasa.ppm(120000); // 12 % anual
      expect(c(1200000).porTasa(tasa, 1, 12), c(12000)); // $120.00
      expect(c(1100000).porTasa(tasa, 1, 12), c(11000)); // $110.00
      expect(c(100000).porTasa(tasa, 1, 12), c(1000)); // $10.00
      // Días reales/360: 31 días de $12,000 al 12 % = 124,00 exactos.
      expect(c(1200000).porTasa(tasa, 31, 360), c(12400));
    });

    test('montos grandes no se desbordan', () {
      final grande = c(99999999999);
      expect(grande.porTasa(const Tasa.ppm(10000000), 365, 360), c(1013888888879));
    });

    test('denominador cero es un error de programación', () {
      expect(() => c(100).porFraccion(1, 0), throwsArgumentError);
    });
  });

  group('parsear formatos aceptados (5.1)', () {
    final casos = <String, int>{
      '12.50': 1250,
      '12,50': 1250,
      '1,234.56': 123456,
      r'$ 12': 1200,
      r'$12': 1200,
      '12': 1200,
      '0': 0,
      '12,5': 1250,
      '12.5': 1250,
      '1.234,56': 123456,
      '1,234': 123400,
      '1.234': 123400,
      '1,234,567.89': 123456789,
      '1.234.567,89': 123456789,
      '1,234,567': 123456700,
      '.50': 50,
      ',5': 50,
      '0,12': 12,
      '12.505': 1250500, // un separador + 3 dígitos = miles
      '12,345': 1234500,
      '  12.50  ': 1250,
      r'-$5': -500,
      r'$-5.25': -525,
      '-1,234.56': -123456,
      '999,999,999.99': 99999999999,
      '000012.30': 1230,
    };
    for (final caso in casos.entries) {
      test('«${caso.key}» → ${caso.value} centavos', () {
        expect(parsearOk(caso.key), c(caso.value));
      });
    }
  });

  group('parsear rechaza entradas inválidas', () {
    final casos = <String, String>{
      '': 'monto_vacio',
      '   ': 'monto_vacio',
      'abc': 'monto_invalido',
      '12a': 'monto_invalido',
      r'$': 'monto_invalido',
      '-': 'monto_invalido',
      r'--5': 'monto_invalido',
      r'-$-5': 'monto_invalido',
      '12.': 'monto_invalido',
      '.': 'monto_invalido',
      '1.2.3,4,5': 'monto_invalido',
      '12.345.6': 'monto_miles_invalidos',
      '0,125': 'monto_demasiados_decimales',
      '12.5.0': 'monto_miles_invalidos',
      '1,23,456': 'monto_miles_invalidos',
      '1,234,': 'monto_miles_invalidos',
      '1234,567.00': 'monto_miles_invalidos',
      '0.125': 'monto_demasiados_decimales',
      '1,234.567': 'monto_demasiados_decimales',
      '1e5': 'monto_invalido',
      '1_000': 'monto_invalido',
      '1 000 000 000': 'monto_demasiado_grande',
      '1,000,000,000.00': 'monto_demasiado_grande',
    };
    for (final caso in casos.entries) {
      test('«${caso.key}» → ${caso.value}', () {
        expect(codigoError(caso.key), caso.value);
      });
    }

    test('el mensaje de error es humano y en español', () {
      final error = Dinero.parsear('12a').errorONulo!;
      expect(error, isA<ErrorEntrada>());
      expect(error.mensaje, contains('no es un monto válido'));
    });
  });

  group('formatear', () {
    test('el formato por defecto', () {
      expect(c(123456).formatear(), r'$1,234.56');
      expect(c(0).formatear(), r'$0.00');
      expect(c(5).formatear(), r'$0.05');
      expect(c(100).formatear(), r'$1.00');
      expect(c(123456789).formatear(), r'$1,234,567.89');
      expect(c(100000).formatear(), r'$1,000.00');
      expect(c(-500).formatear(), r'-$5.00');
      expect(c(-123456).toString(), r'-$1,234.56');
    });

    test('sin símbolo y con formato configurable', () {
      expect(c(123456).formatear(conSimbolo: false), '1,234.56');
      const europeo = FormatoDinero(simbolo: 'USD ', separadorMiles: '.', separadorDecimal: ',');
      expect(c(123456789).formatear(formato: europeo), 'USD 1.234.567,89');
    });

    test('formatear y volver a parsear devuelve el mismo monto', () {
      for (final centavos in [0, 1, 99, 100, 123456, 99999999999, -250]) {
        expect(parsearOk(c(centavos).formatear()), c(centavos));
      }
    });
  });
}
