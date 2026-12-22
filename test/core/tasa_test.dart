import 'package:jj_wallet/core/tasa.dart';
import 'package:test/test.dart';

void main() {
  group('parsear', () {
    final aceptados = <String, int>{
      '23': 230000,
      '8,33': 83300,
      '8.33': 83300,
      '10.75 %': 107500,
      '10,75%': 107500,
      '0': 0,
      '0,0001': 1,
      '12.3456': 123456,
      '100': 1000000,
      '1000': 10000000,
      ' 5 ': 50000,
      '1,000': 10000, // en tasas no hay miles: siempre es decimal
    };
    for (final caso in aceptados.entries) {
      test('«${caso.key}» → ${caso.value} ppm', () {
        expect(Tasa.parsear(caso.key).valorOLanzar, Tasa.ppm(caso.value));
      });
    }

    final rechazados = <String, String>{
      '': 'tasa_vacia',
      '%': 'tasa_vacia',
      '-5': 'tasa_invalida',
      'abc': 'tasa_invalida',
      '8,33,1': 'tasa_invalida',
      '8,': 'tasa_invalida',
      '0,00001': 'tasa_demasiados_decimales',
      '1000,01': 'tasa_demasiado_alta',
      '123456': 'tasa_demasiado_alta',
    };
    for (final caso in rechazados.entries) {
      test('«${caso.key}» → ${caso.value}', () {
        expect(Tasa.parsear(caso.key).errorONulo?.codigo, caso.value);
      });
    }
  });

  test('formatear sin ceros sobrantes', () {
    expect(const Tasa.ppm(230000).formatear(), '23 %');
    expect(const Tasa.ppm(83300).formatear(), '8.33 %');
    expect(const Tasa.ppm(107500).formatear(), '10.75 %');
    expect(const Tasa.ppm(1).formatear(separadorDecimal: ','), '0,0001 %');
    expect(Tasa.cero.toString(), '0 %');
  });

  test('igualdad, orden y cero', () {
    expect(const Tasa.ppm(5), const Tasa.ppm(5));
    expect(const Tasa.ppm(5).hashCode, const Tasa.ppm(5).hashCode);
    expect(const Tasa.ppm(4).compareTo(const Tasa.ppm(5)), lessThan(0));
    expect(Tasa.cero.esCero, isTrue);
  });
}
