import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/motores/analisis.dart';
import 'package:jj_wallet/motores/reportes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

MovimientoReporte mov(
  TipoMovimiento tipo,
  int centavos,
  Fecha fecha, {
  String? categoria,
  String? origen,
  String? destino,
  String? perfil,
  String id = '',
}) => MovimientoReporte(
  tipo: tipo,
  fecha: fecha,
  monto: d(centavos),
  categoriaId: categoria,
  cuentaOrigenId: origen,
  cuentaDestinoId: destino,
  perfilId: perfil,
  id: id,
);

void main() {
  final septiembre = Periodo(2026, 9);

  group('rango de fechas', () {
    test('mes, varios meses y año', () {
      final mes = RangoFechas.mes(septiembre);
      expect((mes.desde, mes.hasta, mes.dias), (Fecha(2026, 9, 1), Fecha(2026, 9, 30), 30));
      expect(RangoFechas.anio(2026).dias, 365);
      expect(RangoFechas.meses(Periodo(2026, 1), Periodo(2026, 3)).hasta, Fecha(2026, 3, 31));
      expect(mes.contiene(Fecha(2026, 9, 30)), isTrue);
      expect(mes.contiene(Fecha(2026, 10, 1)), isFalse);
      expect(mes.contiene(Fecha(2026, 8, 31)), isFalse);
      expect(() => RangoFechas(Fecha(2026, 9, 2), Fecha(2026, 9, 1)), throwsArgumentError);
      expect(mes, RangoFechas.mes(septiembre));
      expect(mes.hashCode, RangoFechas.mes(septiembre).hashCode);
      expect(mes.toString(), '2026-09-01 → 2026-09-30');
    });

    test('el periodo anterior tiene el mismo largo', () {
      expect(RangoFechas.mes(septiembre).anterior, RangoFechas.mes(Periodo(2026, 8)));
      expect(RangoFechas.anio(2026).anterior, RangoFechas.anio(2025));
      expect(
        RangoFechas.meses(Periodo(2025, 10), septiembre).anterior,
        RangoFechas.meses(Periodo(2024, 10), Periodo(2025, 9)),
        reason: 'últimos 12 meses → los 12 anteriores',
      );
      final dias = RangoFechas(Fecha(2026, 9, 10), Fecha(2026, 9, 19));
      expect(dias.esDeMesesCompletos, isFalse);
      expect(dias.anterior, RangoFechas(Fecha(2026, 8, 31), Fecha(2026, 9, 9)));
    });

    test('un periodo en curso se corta en hoy y se compara con el mismo tramo antes', () {
      final hoy = Fecha(2026, 9, 14);
      final mes = RangoFechas.mes(septiembre).hastaHoy(hoy);
      expect(mes, RangoFechas(Fecha(2026, 9, 1), hoy));
      expect(mes.mesesAntes(1), RangoFechas(Fecha(2026, 8, 1), Fecha(2026, 8, 14)));
      final anio = RangoFechas.anio(2026).hastaHoy(hoy);
      expect(
        anio.mesesAntes(12),
        RangoFechas(Fecha(2025, 1, 1), Fecha(2025, 9, 14)),
        reason: 'el mismo tramo del año anterior, no el año completo',
      );
      expect(RangoFechas.anio(2025).hastaHoy(hoy), RangoFechas.anio(2025), reason: 'ya pasó');
      expect(RangoFechas.anio(2027).hastaHoy(hoy), RangoFechas.anio(2027), reason: 'no empezó');
      expect(
        RangoFechas.mes(septiembre).mesesAntes(1),
        RangoFechas.mes(Periodo(2026, 8)),
        reason: 'fin de mes → fin de mes (30/09 → 31/08)',
      );
      expect(
        RangoFechas(Fecha(2026, 3, 1), Fecha(2026, 3, 30)).mesesAntes(1),
        RangoFechas(Fecha(2026, 2, 1), Fecha(2026, 2, 28)),
        reason: 'un día que no existe pasa al último del mes',
      );
      expect(
        RangoFechas(Fecha(2028, 1, 1), Fecha(2028, 2, 29)).mesesAntes(12),
        RangoFechas(Fecha(2027, 1, 1), Fecha(2027, 2, 28)),
      );
    });

    test('se agrupa por día hasta dos meses y por mes en rangos más largos', () {
      expect(agrupacionPara(RangoFechas.mes(septiembre)), Agrupacion.dia);
      expect(agrupacionPara(RangoFechas.meses(Periodo(2026, 7), septiembre)), Agrupacion.mes);
    });
  });

  group('análisis', () {
    final movimientos = [
      mov(TipoMovimiento.ingreso, 150000, Fecha(2026, 9, 1), categoria: 'sueldo', destino: 'banco'),
      mov(
        TipoMovimiento.gasto,
        8000,
        Fecha(2026, 9, 2),
        categoria: 'gasolina',
        origen: 'visa',
        perfil: 'minivan',
        id: 'g1',
      ),
      mov(
        TipoMovimiento.gasto,
        30000,
        Fecha(2026, 9, 2),
        categoria: 'super',
        origen: 'banco',
        id: 'g2',
      ),
      mov(
        TipoMovimiento.gasto,
        4500,
        Fecha(2026, 9, 15),
        categoria: 'gasolina',
        origen: 'banco',
        perfil: 'minivan',
        id: 'g3',
      ),
      mov(
        TipoMovimiento.gasto,
        30000,
        Fecha(2026, 9, 20),
        categoria: 'ropa',
        origen: 'visa',
        id: 'g4',
      ),
      mov(TipoMovimiento.pagoCapital, 50000, Fecha(2026, 9, 10), origen: 'cuentaCasa'),
      mov(
        TipoMovimiento.transferencia,
        99999,
        Fecha(2026, 9, 5),
        origen: 'banco',
        destino: 'ahorro',
      ),
      mov(TipoMovimiento.aporte, 99999, Fecha(2026, 9, 5), origen: 'banco', destino: 'cuentaCasa'),
      mov(TipoMovimiento.ajuste, -99999, Fecha(2026, 9, 5), destino: 'banco'),
      mov(TipoMovimiento.gasto, 77700, Fecha(2026, 8, 31), categoria: 'super', origen: 'banco'),
    ];

    test('totales, balance, flujo, tasa de ahorro y gasto diario', () {
      final a = analizar(movimientos, RangoFechas.mes(septiembre));
      expect((a.ingresos, a.gastos, a.capital), (d(150000), d(72500), d(50000)));
      expect((a.balance, a.flujoDeCaja), (d(77500), d(27500)));
      expect(a.tasaAhorro, 5166, reason: '775 / 1500 = 51,66 %');
      expect(a.gastoDiario, d(2417), reason: r'$725 / 30 días = $24.1666… → $24.17');
      expect(a.agrupacion, Agrupacion.dia);
    });

    test('rankings por categoría, medio de pago y perfil', () {
      final a = analizar(movimientos, RangoFechas.mes(septiembre));
      expect(a.porCategoria, [
        (id: 'ropa', monto: d(30000)),
        (id: 'super', monto: d(30000)),
        (id: 'gasolina', monto: d(12500)),
      ]);
      expect(a.porMedio, [(id: 'visa', monto: d(38000)), (id: 'banco', monto: d(34500))]);
      expect(a.porPerfil, [(id: 'minivan', monto: d(12500))]);
    });

    test('los gastos más grandes, de mayor a menor (a igual monto, el más reciente)', () {
      final a = analizar(movimientos, RangoFechas.mes(septiembre), mayores: 3);
      expect(a.mayoresGastos.map((m) => m.id), ['g4', 'g2', 'g1']);
    });

    test('serie por día con balance acumulado', () {
      final a = analizar(movimientos, RangoFechas.mes(septiembre));
      expect(a.serie, hasLength(30));
      expect(a.serie.first.desde, Fecha(2026, 9, 1));
      expect((a.serie[0].ingresos, a.serie[0].balanceAcumulado), (d(150000), d(150000)));
      expect((a.serie[1].gastos, a.serie[1].balance), (d(38000), d(-38000)));
      expect(a.serie[1].balanceAcumulado, d(112000));
      expect(a.serie.last.balanceAcumulado, a.balance);
    });

    test('serie por mes: el primer mes empieza en el inicio del rango', () {
      final a = analizar(movimientos, RangoFechas(Fecha(2026, 7, 15), Fecha(2026, 9, 30)));
      expect(a.agrupacion, Agrupacion.mes);
      expect(a.serie.map((p) => p.desde), [
        Fecha(2026, 7, 15),
        Fecha(2026, 8, 1),
        Fecha(2026, 9, 1),
      ]);
      expect(a.serie[1].gastos, d(77700));
      expect(a.serie.last.balanceAcumulado, d(150000 - 72500 - 77700));
    });

    test('filtro cruzado por categoría y por cuenta', () {
      final gasolina = analizar(movimientos, RangoFechas.mes(septiembre), categoriaId: 'gasolina');
      expect((gasolina.gastos, gasolina.ingresos), (d(12500), Dinero.cero));
      expect(gasolina.tasaAhorro, isNull, reason: 'sin ingresos');
      final banco = analizar(movimientos, RangoFechas.mes(septiembre), cuentaId: 'banco');
      expect((banco.ingresos, banco.gastos), (d(150000), d(34500)), reason: 'origen o destino');
    });

    test('un rango sin movimientos da ceros', () {
      final a = analizar(const [], RangoFechas.mes(septiembre));
      expect((a.ingresos, a.gastos, a.gastoDiario), (Dinero.cero, Dinero.cero, Dinero.cero));
      expect(a.porCategoria, isEmpty);
    });
  });

  test('variación frente al periodo anterior', () {
    expect(variacion(d(15000), d(10000)), 5000);
    expect(variacion(d(5000), d(10000)), -5000);
    expect(variacion(d(-5000), d(-10000)), 5000, reason: 'un balance negativo que mejora sube');
    expect(variacion(d(100), Dinero.cero), isNull);
  });

  test('colores estables por el ranking histórico y porciones de la dona', () {
    final historico = [
      for (final (i, id) in ['super', 'gasolina', 'ropa', 'luz', 'agua', 'salud', 'cine'].indexed)
        (id: id, monto: d(1000 - i)),
    ];
    final colores = coloresPorCategoria(historico);
    expect(colores, {'super': 0, 'gasolina': 1, 'ropa': 2, 'luz': 3, 'agua': 4, 'salud': 5});
    final dona = porcionesDona([
      (id: 'cine', monto: d(900)),
      (id: 'ropa', monto: d(500)),
      (id: 'super', monto: d(300)),
      (id: 'nueva', monto: d(50)),
    ], colores);
    expect(dona.conColor.map((c) => c.id), ['ropa', 'super']);
    expect(dona.otras, d(950), reason: 'cine (sin color) + nueva');
  });
}
