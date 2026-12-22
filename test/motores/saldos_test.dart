import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/motores/saldos.dart';
import 'package:test/test.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

final inicio = Fecha(2026, 9, 1);

CuentaSaldo cuenta(String id, int inicial, {bool controla = true, Fecha? desde}) => CuentaSaldo(
  id: id,
  saldoInicial: d(inicial),
  fechaSaldoInicial: desde ?? inicio,
  controlaSaldo: controla,
);

MovimientoSaldo mov(int centavos, {String? de, String? a, Fecha? fecha}) => MovimientoSaldo(
  monto: d(centavos),
  fecha: fecha ?? Fecha(2026, 9, 10),
  cuentaOrigenId: de,
  cuentaDestinoId: a,
);

void main() {
  final banco = cuenta('banco', 100000);
  final ahorro = cuenta('ahorro', 50000);
  final efectivo = cuenta('efectivo', 0, controla: false);
  final visa = cuenta('visa', -35000); // deuda inicial de $350

  test('sin movimientos, el saldo es el inicial; efectivo no aparece', () {
    expect(calcularSaldos([banco, efectivo], []), {'banco': d(100000)});
  });

  test('gasto resta de su cuenta e ingreso suma a la suya', () {
    final saldos = calcularSaldos([banco], [mov(1250, de: 'banco'), mov(135000, a: 'banco')]);
    expect(saldos['banco'], d(100000 - 1250 + 135000));
  });

  test('una transferencia resta en el origen y suma en el destino, sin cambiar el total', () {
    final saldos = calcularSaldos([banco, ahorro], [mov(20000, de: 'banco', a: 'ahorro')]);
    expect(saldos, {'banco': d(80000), 'ahorro': d(70000)});
    expect(Dinero.suma(saldos.values), d(150000));
  });

  test('retirar efectivo solo baja el banco (el efectivo no controla saldo)', () {
    final saldos = calcularSaldos([banco, efectivo], [mov(4000, de: 'banco', a: 'efectivo')]);
    expect(saldos, {'banco': d(96000)});
  });

  test('tarjeta: las compras aumentan la deuda y el pago desde el banco la baja', () {
    final saldos = calcularSaldos(
      [banco, visa],
      [mov(60000, de: 'visa'), mov(35000, de: 'banco', a: 'visa')],
    );
    expect(saldos['visa'], d(-35000 - 60000 + 35000));
    expect(saldos['banco'], d(65000));
  });

  test('un ajuste con signo corrige el saldo hacia arriba o hacia abajo', () {
    final saldos = calcularSaldos(
      [banco, ahorro],
      [mov(-2550, a: 'banco'), mov(1000, a: 'ahorro')],
    );
    expect(saldos, {'banco': d(97450), 'ahorro': d(51000)});
  });

  test('ajustar al saldo real: el monto del ajuste lleva el saldo exactamente al real', () {
    final movimientos = [mov(1250, de: 'banco'), mov(20000, de: 'banco', a: 'ahorro')];
    final calculado = calcularSaldos([banco, ahorro], movimientos)['banco']!;
    final ajuste = montoDeAjuste(calculado: calculado, real: d(80000));
    expect(ajuste, d(1250));
    final corregido = calcularSaldos(
      [banco, ahorro],
      [...movimientos, mov(ajuste.centavos, a: 'banco')],
    );
    expect(corregido['banco'], d(80000));
    expect(montoDeAjuste(calculado: d(500), real: d(500)), Dinero.cero);
    expect(montoDeAjuste(calculado: d(500), real: d(200)), d(-300));
  });

  test('un aporte de la pareja (sin cuenta de origen) solo suma al negocio', () {
    final negocio = cuenta('negocio', 0);
    expect(calcularSaldos([banco, negocio], [mov(15000, a: 'negocio')]), {
      'banco': d(100000),
      'negocio': d(15000),
    });
  });

  test('un aporte del titular resta de su cuenta personal y suma a la del negocio', () {
    final negocio = cuenta('negocio', 0);
    final saldos = calcularSaldos([banco, negocio], [mov(15000, de: 'banco', a: 'negocio')]);
    expect(saldos, {'banco': d(85000), 'negocio': d(15000)});
  });

  test('los movimientos anteriores a la fecha del saldo inicial no cuentan', () {
    final saldos = calcularSaldos(
      [banco],
      [mov(500, de: 'banco', fecha: Fecha(2026, 8, 31)), mov(700, de: 'banco', fecha: inicio)],
    );
    expect(saldos['banco'], d(100000 - 700), reason: 'el mismo día sí cuenta');
  });

  test('saldo a una fecha: ignora lo posterior', () {
    final movimientos = [
      mov(1000, de: 'banco', fecha: Fecha(2026, 9, 10)),
      mov(2000, de: 'banco', fecha: Fecha(2026, 9, 20)),
    ];
    expect(calcularSaldos([banco], movimientos, hasta: Fecha(2026, 9, 10))['banco'], d(99000));
    expect(calcularSaldos([banco], movimientos, hasta: Fecha(2026, 9, 19))['banco'], d(99000));
    expect(calcularSaldos([banco], movimientos)['banco'], d(97000));
  });

  test('movimientos de cuentas desconocidas o sin cuenta se ignoran', () {
    expect(calcularSaldos([banco], [mov(999, de: 'otra'), mov(5)])['banco'], d(100000));
  });
}
