import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/motores/cobertura_cuota.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  final hoy = Fecha(2026, 10, 12);

  CoberturaCuota? cobertura({required int dias, required int saldo, int cuota = 95000}) =>
      coberturaCuota(
        hoy: hoy,
        vencimiento: hoy.sumarDias(dias),
        totalCuota: d(cuota),
        saldoCuenta: d(saldo),
      );

  group('fixture 10.4', () {
    test(r'saldo $800 y cuota $950: faltan $150', () {
      final c = cobertura(dias: 3, saldo: 80000)!;
      expect(c.faltante, d(15000));
      expect(c.necesitaAporte, isTrue);
      expect(
        (c.diasFaltan, c.vencimiento, c.totalCuota, c.saldoCuenta),
        (3, Fecha(2026, 10, 15), d(95000), d(80000)),
      );
    });

    test(r'saldo $1.000: no falta nada', () {
      final c = cobertura(dias: 3, saldo: 100000)!;
      expect(c.faltante, Dinero.cero);
      expect(c.necesitaAporte, isFalse);
    });

    test('cuota a 4 días: no se muestra aviso', () {
      expect(cobertura(dias: 4, saldo: 80000), isNull);
    });
  });

  test('vence hoy o ya venció sin pagar: se revisa igual', () {
    expect(cobertura(dias: 0, saldo: 0)!.faltante, d(95000));
    expect(cobertura(dias: -2, saldo: 90000)!.diasFaltan, -2);
    expect(cobertura(dias: -2, saldo: 90000)!.faltante, d(5000));
  });

  test('un saldo negativo suma al faltante', () {
    expect(cobertura(dias: 1, saldo: -1000)!.faltante, d(96000));
  });
}
