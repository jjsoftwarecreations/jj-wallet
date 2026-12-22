import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/motores/tarjeta.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  const corte = 20;
  const pago = 5;

  group('fixture 10.3: ciclos con corte el 20 y pago el 5', () {
    test('la compra del 20/09 entra al ciclo que cierra el 20/09 y se paga el 05/10', () {
      final ciclo = cicloDeCompra(Fecha(2026, 9, 20), corte);
      expect(ciclo, Periodo(2026, 9));
      expect(fechaCorte(ciclo, corte), Fecha(2026, 9, 20));
      expect(fechaPago(ciclo, pago), Fecha(2026, 10, 5));
    });

    test('la compra del 21/09 entra al ciclo del 20/10 y se paga el 05/11', () {
      final ciclo = cicloDeCompra(Fecha(2026, 9, 21), corte);
      expect(ciclo, Periodo(2026, 10));
      expect(fechaCorte(ciclo, corte), Fecha(2026, 10, 20));
      expect(fechaPago(ciclo, pago), Fecha(2026, 11, 5));
    });

    test('un ciclo de diciembre se paga en enero del año siguiente', () {
      expect(fechaPago(Periodo(2026, 12), pago), Fecha(2027, 1, 5));
      expect(cicloDeCompra(Fecha(2026, 12, 25), corte), Periodo(2027, 1));
    });
  });

  test('fixture 10.3: corte el 31 en febrero corta el último día de febrero', () {
    expect(fechaCorte(Periodo(2027, 2), 31), Fecha(2027, 2, 28));
    expect(fechaCorte(Periodo(2028, 2), 31), Fecha(2028, 2, 29), reason: '2028 es bisiesto');
    expect(cicloDeCompra(Fecha(2027, 2, 28), 31), Periodo(2027, 2));
    expect(cicloDeCompra(Fecha(2027, 3, 1), 31), Periodo(2027, 3));
    expect(
      fechaPago(Periodo(2027, 1), 31),
      Fecha(2027, 2, 28),
      reason: 'pago el 31 → fin de febrero',
    );
  });

  test('un pago abona al último ciclo que ya cortó', () {
    expect(cicloDePago(Fecha(2026, 10, 3), corte), Periodo(2026, 9));
    expect(cicloDePago(Fecha(2026, 10, 15), corte), Periodo(2026, 9), reason: 'pago tardío');
    expect(cicloDePago(Fecha(2026, 10, 20), corte), Periodo(2026, 9), reason: 'el día del corte');
    expect(cicloDePago(Fecha(2026, 10, 21), corte), Periodo(2026, 10));
  });

  test(
    r'fixture 10.3: diferido de $600 a 6 meses al 0 % → 6 cuotas de $100 desde el ciclo del 20/10',
    () {
      final primerCiclo = cicloDeCompra(Fecha(2026, 10, 10), corte);
      expect(primerCiclo, Periodo(2026, 10));
      final cuotas = calendarioDiferido(
        monto: d(60000),
        cuotas: 6,
        tasaAnual: Tasa.cero,
        primerCiclo: primerCiclo,
      );
      expect(cuotas.map((c) => c.capital), everyElement(d(10000)));
      expect(cuotas.map((c) => c.interes), everyElement(Dinero.cero));
      expect(cuotas.map((c) => c.ciclo), [
        for (var i = 0; i < 6; i++) Periodo(2026, 10).sumarMeses(i),
      ]);
      expect([for (final c in cuotas) c.numero], [1, 2, 3, 4, 5, 6]);
    },
  );

  test(
    r'fixture 10.3: diferido de $600 a 3 meses al 12 % → capital $200 e intereses $6, $4, $2',
    () {
      final cuotas = calendarioDiferido(
        monto: d(60000),
        cuotas: 3,
        tasaAnual: const Tasa.ppm(120000),
        primerCiclo: Periodo(2026, 10),
      );
      expect(cuotas.map((c) => c.capital), everyElement(d(20000)));
      expect(cuotas.map((c) => c.interes), [d(600), d(400), d(200)]);
      expect(cuotas.first.total, d(20600));
    },
  );

  test('el residuo del reparto va a la última cuota', () {
    final cuotas = calendarioDiferido(
      monto: d(10000),
      cuotas: 3,
      tasaAnual: Tasa.cero,
      primerCiclo: Periodo(2026, 1),
    );
    expect(cuotas.map((c) => c.capital), [d(3333), d(3333), d(3334)]);
  });

  test('estado de cuenta: consumos del ciclo + cuotas + intereses − pagos', () {
    final cuotas = calendarioDiferido(
      monto: d(60000),
      cuotas: 3,
      tasaAnual: const Tasa.ppm(120000),
      primerCiclo: Periodo(2026, 10),
    );
    final estado = estadoDeCuenta(
      ciclo: Periodo(2026, 10),
      diaCorte: corte,
      diaPago: pago,
      consumos: [
        MovimientoTarjeta(Fecha(2026, 9, 21), d(5000)), // entra al ciclo de octubre
        MovimientoTarjeta(Fecha(2026, 10, 20), d(2500)), // el día del corte, también
        MovimientoTarjeta(Fecha(2026, 10, 21), d(9999)), // ciclo de noviembre
        MovimientoTarjeta(Fecha(2026, 9, 20), d(9999)), // ciclo de septiembre
      ],
      cuotas: cuotas,
      pagos: [
        MovimientoTarjeta(Fecha(2026, 10, 25), d(10000)), // abona al ciclo de octubre
        MovimientoTarjeta(Fecha(2026, 10, 3), d(9999)), // abona al de septiembre
      ],
    );
    expect((estado.corte, estado.pago), (Fecha(2026, 10, 20), Fecha(2026, 11, 5)));
    expect(
      (estado.consumos, estado.cuotasDiferidas, estado.intereses, estado.pagos),
      (d(7500), d(20000), d(600), d(10000)),
    );
    expect(estado.totalDelCiclo, d(28100));
    expect(estado.porPagar, d(18100));

    final aFavor = estadoDeCuenta(
      ciclo: Periodo(2026, 10),
      diaCorte: corte,
      diaPago: pago,
      consumos: const [],
      cuotas: const [],
      pagos: [MovimientoTarjeta(Fecha(2026, 10, 25), d(500))],
    );
    expect(aFavor.porPagar, d(-500), reason: 'saldo a favor');
  });
}
