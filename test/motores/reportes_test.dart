import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/motores/reportes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

MovimientoReporte gasto(
  int centavos,
  Fecha fecha, {
  String categoria = 'comida',
  String cuenta = 'banco',
  String? perfil,
  TipoMovimiento tipo = TipoMovimiento.gasto,
}) => MovimientoReporte(
  tipo: tipo,
  fecha: fecha,
  monto: d(centavos),
  categoriaId: categoria,
  cuentaOrigenId: cuenta,
  perfilId: perfil,
);

void main() {
  final septiembre = Periodo(2026, 9);
  final movimientos = [
    gasto(1000, Fecha(2026, 9, 1)),
    gasto(2550, Fecha(2026, 9, 30), categoria: 'gasolina', cuenta: 'tarjeta'),
    gasto(450, Fecha(2026, 9, 15), cuenta: 'efectivo'),
    gasto(9999, Fecha(2026, 8, 31)), // otro mes
    gasto(7000, Fecha(2026, 10, 1)), // otro mes
    gasto(50000, Fecha(2026, 9, 5), categoria: 'sueldo', tipo: TipoMovimiento.ingreso),
    gasto(30000, Fecha(2026, 9, 5), tipo: TipoMovimiento.transferencia),
    gasto(20000, Fecha(2026, 9, 5), tipo: TipoMovimiento.aporte),
    gasto(-500, Fecha(2026, 9, 5), tipo: TipoMovimiento.ajuste),
    gasto(8000, Fecha(2026, 9, 5), tipo: TipoMovimiento.pagoCapital),
    gasto(100, Fecha(2026, 9, 5), tipo: TipoMovimiento.retiro),
  ];

  test('solo suman los gastos del mes', () {
    expect(gastoTotal(movimientos, septiembre), d(4000));
    expect(gastoPorCategoria(movimientos, septiembre), {'comida': d(1450), 'gasolina': d(2550)});
    expect(gastoPorMedio(movimientos, septiembre), {
      'banco': d(1000),
      'tarjeta': d(2550),
      'efectivo': d(450),
    });
    expect(gastoTotal(const [], septiembre), Dinero.cero);
  });

  test('un gasto sin la clave pedida queda fuera del agrupado', () {
    final sinPerfil = gastoAgrupado(movimientos, septiembre, (m) => m.perfilId);
    expect(sinPerfil, isEmpty);
  });

  test('orden de mayor a menor, con desempate estable por clave', () {
    expect(ordenadoPorMonto({'b': d(100), 'a': d(100), 'c': d(300)}), [
      (id: 'c', monto: d(300)),
      (id: 'a', monto: d(100)),
      (id: 'b', monto: d(100)),
    ]);
  });

  test('participación en puntos básicos', () {
    expect(participacion(d(2550), d(4000)), 6375);
    expect(participacion(d(4000), d(4000)), 10000);
    expect(participacion(d(100), Dinero.cero), 0);
  });

  group('meses del promedio', () {
    final actual = Periodo(2026, 9);

    test('año en curso: de enero al mes actual', () {
      expect(mesesDelPromedio(anio: 2026, actual: actual), 9);
    });

    test('año en curso con arranque: desde el arranque', () {
      expect(mesesDelPromedio(anio: 2026, actual: actual, arranque: Periodo(2026, 7)), 3);
      expect(
        mesesDelPromedio(anio: 2026, actual: actual, arranque: Periodo(2025, 3)),
        9,
        reason: 'un arranque de otro año no recorta este',
      );
    });

    test('gastos anteriores al arranque amplían el conteo', () {
      expect(
        mesesDelPromedio(
          anio: 2026,
          actual: actual,
          arranque: Periodo(2026, 7),
          primerGasto: Periodo(2026, 5),
        ),
        5,
      );
      expect(
        mesesDelPromedio(
          anio: 2026,
          actual: actual,
          arranque: Periodo(2026, 7),
          primerGasto: Periodo(2026, 8),
        ),
        3,
      );
    });

    test('año pasado: hasta diciembre', () {
      expect(mesesDelPromedio(anio: 2025, actual: actual), 12);
      expect(mesesDelPromedio(anio: 2025, actual: actual, arranque: Periodo(2025, 10)), 3);
    });

    test('año futuro o anterior al arranque: uno si hay gastos, cero si no', () {
      expect(mesesDelPromedio(anio: 2027, actual: actual), 0);
      expect(mesesDelPromedio(anio: 2027, actual: actual, primerGasto: Periodo(2027, 2)), 1);
      expect(mesesDelPromedio(anio: 2024, actual: actual, arranque: Periodo(2026, 7)), 0);
    });
  });

  group('costos por perfil', () {
    final gastos = [
      gasto(3000, Fecha(2026, 9, 2), categoria: 'veterinario', perfil: 'luna'),
      gasto(1500, Fecha(2026, 9, 20), categoria: 'comida_mascotas', perfil: 'luna'),
      gasto(2000, Fecha(2026, 3, 10), categoria: 'comida_mascotas', perfil: 'luna'),
      gasto(4000, Fecha(2025, 12, 10), categoria: 'comida_mascotas', perfil: 'luna'), // otro año
      gasto(9000, Fecha(2026, 9, 3), categoria: 'gasolina', perfil: 'minivan'),
      gasto(700, Fecha(2026, 9, 3), categoria: 'comida', perfil: 'otro_perfil'), // no pedido
      gasto(800, Fecha(2026, 9, 3), categoria: 'comida'), // sin perfil
      gasto(
        5000,
        Fecha(2026, 9, 4),
        categoria: 'gasolina',
        perfil: 'minivan',
        tipo: TipoMovimiento.transferencia,
      ),
      MovimientoReporte(
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 9, 6),
        monto: d(100),
        perfilId: 'minivan',
      ), // sin categoría: cuenta en el total, no en el desglose
    ];

    test('mes, año, promedio y desglose por categoría', () {
      final costos = costosPorPerfil(
        movimientos: gastos,
        perfiles: ['luna', 'minivan', 'bolita'],
        periodo: septiembre,
        actual: septiembre,
      );
      expect(costos.keys, ['luna', 'minivan', 'bolita']);

      final luna = costos['luna']!;
      expect((luna.delMes, luna.delAnio, luna.meses), (d(4500), d(6500), 9));
      expect(luna.promedioMensual, d(722), reason: r'$65.00 ÷ 9 = $7.2222… → $7.22');
      expect(luna.mesPorCategoria, {'veterinario': d(3000), 'comida_mascotas': d(1500)});
      expect(luna.anioPorCategoria, {'veterinario': d(3000), 'comida_mascotas': d(3500)});

      final minivan = costos['minivan']!;
      expect((minivan.delMes, minivan.delAnio), (d(9100), d(9100)));
      expect(minivan.anioPorCategoria, {'gasolina': d(9000)});

      final bolita = costos['bolita']!;
      expect(
        (bolita.delMes, bolita.delAnio, bolita.promedioMensual),
        (Dinero.cero, Dinero.cero, Dinero.cero),
      );
    });

    test('otro mes del mismo año y promedio redondeado hacia arriba en la mitad', () {
      final costos = costosPorPerfil(
        movimientos: [
          gasto(1000, Fecha(2026, 7, 1), perfil: 'luna'),
          gasto(1001, Fecha(2026, 8, 1), perfil: 'luna'),
        ],
        perfiles: ['luna'],
        periodo: Periodo(2026, 7),
        actual: septiembre,
        arranque: Periodo(2026, 8),
      );
      final luna = costos['luna']!;
      expect((luna.delMes, luna.delAnio, luna.meses), (d(1000), d(2001), 3));
      expect(luna.promedioMensual, d(667), reason: r'$20.01 ÷ 3 = $6.67');
      expect(
        costosPorPerfil(
          movimientos: [gasto(3, Fecha(2026, 9, 1), perfil: 'x')],
          perfiles: ['x'],
          periodo: septiembre,
          actual: Periodo(2026, 2),
        )['x']!.promedioMensual,
        d(2),
        reason: r'$0.03 ÷ 2 = $0.015 → $0.02 (medio hacia arriba)',
      );
    });

    test('un año futuro sin gastos no divide entre cero', () {
      final costos = costosPorPerfil(
        movimientos: gastos,
        perfiles: ['luna'],
        periodo: Periodo(2027, 1),
        actual: septiembre,
      );
      expect((costos['luna']!.meses, costos['luna']!.promedioMensual), (0, Dinero.cero));
    });
  });

  test('aportes y retiros acumulados por persona y su neto', () {
    MovimientoReporte mov(TipoMovimiento tipo, int centavos, String? persona) => MovimientoReporte(
      tipo: tipo,
      fecha: Fecha(2026, 9, 1),
      monto: d(centavos),
      personaId: persona,
    );
    final resumen = aportesPorPersona([
      mov(TipoMovimiento.aporte, 15000, 'titular'),
      mov(TipoMovimiento.aporte, 50000, 'titular'),
      mov(TipoMovimiento.retiro, 20000, 'titular'),
      mov(TipoMovimiento.aporte, 30000, 'pareja'),
      mov(TipoMovimiento.retiro, 5000, 'otra'),
      mov(TipoMovimiento.gasto, 99999, 'titular'), // no es aporte ni retiro
      mov(TipoMovimiento.aporte, 99999, null), // sin persona
    ]);
    expect(resumen.keys.toSet(), {'titular', 'pareja', 'otra'});
    expect(
      (resumen['titular']!.aportes, resumen['titular']!.retiros, resumen['titular']!.neto),
      (d(65000), d(20000), d(45000)),
    );
    expect((resumen['pareja']!.retiros, resumen['pareja']!.neto), (Dinero.cero, d(30000)));
    expect(resumen['otra']!.neto, d(-5000));
  });

  group('negocio (5.4)', () {
    const intereses = 'intereses_prestamo';
    MovimientoReporte mov(TipoMovimiento tipo, int centavos, Fecha f, {String? categoria}) =>
        MovimientoReporte(tipo: tipo, fecha: f, monto: d(centavos), categoriaId: categoria);
    final dia = Fecha(2026, 9, 10);

    List<MovimientoReporte> mes(int ingresos) => [
      mov(TipoMovimiento.ingreso, ingresos, dia),
      mov(TipoMovimiento.gasto, 30000, dia, categoria: 'limpieza'),
      mov(TipoMovimiento.gasto, 40000, dia, categoria: intereses),
      mov(TipoMovimiento.pagoCapital, 50000, dia),
    ];

    test(r'fixture 10.5: ingresos $1.200 → flujo $0 y resultado real $500', () {
      final r = resultadoDelMes(mes(120000), septiembre, categoriaIntereses: intereses);
      expect(
        (r.ingresos, r.gastosOperativos, r.interesYSeguros, r.pagosCapital),
        (d(120000), d(30000), d(40000), d(50000)),
      );
      expect(r.gastos, d(70000));
      expect(r.flujoDeCaja, Dinero.cero);
      expect(r.resultadoReal, d(50000));
      expect((r.conGanancia, r.conAporte), (true, false));
    });

    test(r'fixture 10.5: ingresos $1.000 → flujo −$200 y resultado real $300', () {
      final r = resultadoDelMes(mes(100000), septiembre, categoriaIntereses: intereses);
      expect(r.flujoDeCaja, d(-20000));
      expect(r.resultadoReal, d(30000));
    });

    test('aportes y retiros se registran aparte; transferencias y ajustes no cuentan', () {
      final r = resultadoDelMes(
        [
          mov(TipoMovimiento.aporte, 15000, dia),
          mov(TipoMovimiento.retiro, 5000, dia),
          mov(TipoMovimiento.transferencia, 99999, dia),
          mov(TipoMovimiento.ajuste, -99999, dia),
          mov(TipoMovimiento.ingreso, 99999, Fecha(2026, 8, 31)), // otro mes
        ],
        septiembre,
        categoriaIntereses: intereses,
      );
      expect((r.aportes, r.retiros, r.conAporte), (d(15000), d(5000), true));
      expect(
        (r.ingresos, r.gastos, r.flujoDeCaja, r.resultadoReal, r.conGanancia),
        (Dinero.cero, Dinero.cero, Dinero.cero, Dinero.cero, false),
      );
    });

    test('historial de 12 meses, del más antiguo al actual', () {
      final h = historialNegocio(
        [
          mov(TipoMovimiento.ingreso, 10000, Fecha(2025, 10, 5)),
          mov(TipoMovimiento.ingreso, 20000, Fecha(2025, 9, 30)), // fuera de los 12 meses
          mov(TipoMovimiento.gasto, 5000, Fecha(2026, 9, 1), categoria: 'x'),
        ],
        hasta: septiembre,
        categoriaIntereses: intereses,
      );
      expect(h, hasLength(12));
      expect((h.first.periodo, h.last.periodo), (Periodo(2025, 10), septiembre));
      expect((h.first.ingresos, h.first.conGanancia), (d(10000), true));
      expect((h.last.resultadoReal, h.last.conGanancia), (d(-5000), false));
      expect(
        historialNegocio(
          const [],
          hasta: septiembre,
          categoriaIntereses: intereses,
          meses: 3,
        ).map((r) => r.periodo),
        [Periodo(2026, 7), Periodo(2026, 8), septiembre],
      );
    });
  });
}
