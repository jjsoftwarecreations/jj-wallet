import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

DatosPrestamo prestamo({
  int monto = 1200000,
  int tasaPpm = 120000,
  int plazo = 12,
  Fecha? desembolso,
  Fecha? primera,
  ConvencionInteres convencion = ConvencionInteres.mensual30360,
  int seguros = 0,
}) => DatosPrestamo(
  monto: d(monto),
  tasaAnual: Tasa.ppm(tasaPpm),
  plazoMeses: plazo,
  fechaDesembolso: desembolso ?? Fecha(2026, 1, 15),
  fechaPrimeraCuota: primera ?? Fecha(2026, 2, 15),
  convencion: convencion,
  segurosPorCuota: d(seguros),
);

List<Cuota> tabla(DatosPrestamo datos) => calcularTablaAlemana(datos).valorOLanzar;

void main() {
  group('fixture 10.1 A: \$12.000 al 12 % anual a 12 meses (30/360)', () {
    final t = tabla(prestamo());

    test('capital constante de \$1.000', () {
      expect(t, hasLength(12));
      expect(t.map((c) => c.capital), everyElement(d(100000)));
    });

    test('interés de \$120, \$110 … \$10 y totales de la primera y la última cuota', () {
      expect([for (final c in t) c.interes.centavos], [for (var k = 12; k >= 1; k--) k * 1000]);
      expect(t.first.total, d(112000));
      expect(t.last.total, d(101000));
    });

    test('interés total \$780 y saldo final \$0', () {
      final resumen = ResumenTabla.de(t);
      expect(resumen.interes, d(78000));
      expect(resumen.capital, d(1200000));
      expect(resumen.total, d(1278000));
      expect((resumen.cuotas, resumen.seguros), (12, Dinero.cero));
      expect(t.last.saldoDespues, Dinero.cero);
      expect(t.first.saldoDespues, d(1100000));
      expect(revisarTabla(t, monto: d(1200000)), isEmpty);
    });

    test('vencimientos mensuales desde la primera cuota', () {
      expect(t.first.fechaVencimiento, Fecha(2026, 2, 15));
      expect(t[1].fechaVencimiento, Fecha(2026, 3, 15));
      expect(t.last.fechaVencimiento, Fecha(2027, 1, 15));
      expect([for (final c in t) c.numero], [for (var n = 1; n <= 12; n++) n]);
    });
  });

  test(r'fixture 10.1 B: $10.000 a 3 meses al 0 % reparte sin perder centavos', () {
    final t = tabla(prestamo(monto: 1000000, tasaPpm: 0, plazo: 3));
    expect(t.map((c) => c.capital), [d(333333), d(333333), d(333334)]);
    expect(t.map((c) => c.interes), everyElement(Dinero.cero));
    expect(t.map((c) => c.saldoDespues), [d(666667), d(333334), Dinero.cero]);
  });

  test(
    r'fixture 10.1 C: con seguro de $5 la cuota 1 es $1.125 y no cambian capital ni interés',
    () {
      final sin = tabla(prestamo());
      final con = tabla(prestamo(seguros: 500));
      expect(con.first.total, d(112500));
      expect(con.first.seguros, d(500));
      for (final (i, c) in con.indexed) {
        expect(
          (c.capital, c.interes, c.saldoDespues),
          (sin[i].capital, sin[i].interes, sin[i].saldoDespues),
        );
      }
      expect(ResumenTabla.de(con).seguros, d(6000));
    },
  );

  group('fixture 10.1 D: días reales con periodos de 30, 31 y 28 días', () {
    // Desembolso el 16/12/2026 y cuotas el 15 de cada mes: del 16/12 al 15/01 hay 30 días, del
    // 15/01 al 15/02 hay 31 y del 15/02 al 15/03 hay 28 (2027 no es bisiesto).
    // $3.000 al 12 % anual a 3 meses: capital $1.000 por cuota.
    DatosPrestamo datos(ConvencionInteres convencion) => prestamo(
      monto: 300000,
      plazo: 3,
      desembolso: Fecha(2026, 12, 16),
      primera: Fecha(2027, 1, 15),
      convencion: convencion,
    );

    test('días reales / 360', () {
      // 3.000 × 12 % × 30/360 = 30,00
      // 2.000 × 12 % × 31/360 = 20,666… → 20,67
      // 1.000 × 12 % × 28/360 = 9,333… → 9,33
      final t = tabla(datos(ConvencionInteres.diasReales360));
      expect(t.map((c) => c.interes), [d(3000), d(2067), d(933)]);
    });

    test('días reales / 365', () {
      // 3.000 × 12 % × 30/365 = 29,589… → 29,59
      // 2.000 × 12 % × 31/365 = 20,383… → 20,38
      // 1.000 × 12 % × 28/365 = 9,205… → 9,21
      final t = tabla(datos(ConvencionInteres.diasReales365));
      expect(t.map((c) => c.interes), [d(2959), d(2038), d(921)]);
    });

    test('en 30/360 el interés no depende de los días', () {
      final t = tabla(datos(ConvencionInteres.mensual30360));
      expect(t.map((c) => c.interes), [d(3000), d(2000), d(1000)]);
    });
  });

  test('una primera cuota el día 31 vence el último día de los meses cortos', () {
    final t = tabla(
      prestamo(plazo: 3, desembolso: Fecha(2026, 12, 31), primera: Fecha(2027, 1, 31)),
    );
    expect(t.map((c) => c.fechaVencimiento), [
      Fecha(2027, 1, 31),
      Fecha(2027, 2, 28),
      Fecha(2027, 3, 31),
    ]);
  });

  test('datos inválidos', () {
    String? codigo(DatosPrestamo datos) => calcularTablaAlemana(datos).errorONulo?.codigo;
    expect(codigo(prestamo(monto: 0)), 'monto_invalido');
    expect(codigo(prestamo(plazo: 0)), 'plazo_invalido');
    expect(codigo(prestamo(plazo: plazoMaximoMeses + 1)), 'plazo_invalido');
    expect(codigo(prestamo(primera: Fecha(2026, 1, 15))), 'fechas_invalidas');
    expect(codigo(prestamo(seguros: -1)), 'seguros_invalidos');
    expect(codigo(prestamo(plazo: plazoMaximoMeses)), isNull);
  });

  group('revisar una tabla', () {
    Cuota c(int n, Fecha f, int capital, int saldo, {int interes = 100, int seguros = 0}) => Cuota(
      numero: n,
      fechaVencimiento: f,
      capital: d(capital),
      interes: d(interes),
      seguros: d(seguros),
      saldoDespues: d(saldo),
    );

    test('vacía', () {
      expect(revisarTabla(const []), ['La tabla no tiene cuotas.']);
    });

    test('sin monto, deduce la deuda inicial de la primera cuota', () {
      expect(
        revisarTabla([c(1, Fecha(2026, 2, 1), 500, 500), c(2, Fecha(2026, 3, 1), 500, 0)]),
        isEmpty,
      );
    });

    test('detecta saltos, fechas, negativos, saldos, saldo final y capital', () {
      // Deuda $11: la cuota 1 paga $5 de capital y debería dejar $6, pero dice $6.50; desde ahí
      // se sigue el saldo del banco: la cuota 3 debería dejar $1.50 y dice $1.
      final problemas = revisarTabla([
        c(1, Fecha(2026, 2, 1), 500, 650),
        c(3, Fecha(2026, 2, 1), 500, 100, interes: -1),
      ], monto: d(1100));
      expect(problemas, [
        r'En la cuota 1 el saldo es $6.50; con el capital pagado debería ser $6.00.',
        'Falta la cuota 2: después de la 1 viene la 3.',
        'La cuota 3 no vence después de la anterior.',
        'La cuota 3 tiene un monto negativo.',
        r'En la cuota 3 el saldo es $1.00; con el capital pagado debería ser $1.50.',
        r'La última cuota deja un saldo de $1.00.',
        r'El capital suma $10.00 y el préstamo es de $11.00.',
      ]);
    });
  });

  group('numeración de las cuotas', () {
    Cuota c(int n, int mes) => Cuota(
      numero: n,
      fechaVencimiento: Fecha(2026, mes, 2),
      capital: Dinero.cero,
      interes: Dinero.cero,
      saldoDespues: Dinero.cero,
    );
    List<String> numeracion(List<int> numeros) => [
      for (final p in revisarTabla([for (final (i, n) in numeros.indexed) c(n, i + 1)]))
        if (!p.contains('saldo')) p,
    ];

    test('una cuota que falta se avisa una sola vez, no en todas las siguientes', () {
      expect(numeracion([1, 2, 4, 5, 6, 7]), ['Falta la cuota 3: después de la 2 viene la 4.']);
    });

    test('varias que faltan, el comienzo y las repetidas', () {
      expect(numeracion([1, 5, 6]), [
        'Faltan 3 cuotas (de la 2 a la 4): después de la 1 viene la 5.',
      ]);
      expect(numeracion([2, 3]), ['La tabla empieza en la cuota 2; debería empezar en la 1.']);
      expect(numeracion([1, 2, 2, 3]), [
        'La cuota 2 está repetida o fuera de orden: después de la 2 debería venir la 3.',
      ]);
    });
  });

  group('comparar con la tabla del banco', () {
    final calculada = tabla(prestamo(plazo: 3, monto: 300000));

    test('iguales al centavo: sin diferencias', () {
      expect(compararTablas(calculada, [...calculada]), isEmpty);
    });

    test('marca los campos distintos, las cuotas que faltan y la diferencia del total', () {
      final banco = [
        Cuota(
          numero: 1,
          fechaVencimiento: calculada[0].fechaVencimiento,
          capital: calculada[0].capital,
          interes: calculada[0].interes + d(1),
          seguros: d(250),
          saldoDespues: calculada[0].saldoDespues,
        ),
        calculada[1],
        Cuota(
          numero: 4,
          fechaVencimiento: Fecha(2026, 6, 15),
          capital: d(1),
          interes: d(0),
          saldoDespues: d(0),
        ),
      ];
      final diferencias = compararTablas(calculada, banco);
      expect([for (final x in diferencias) x.numero], [1, 3, 4]);
      expect(diferencias[0].campos, ['interés', 'seguros']);
      expect(diferencias[0].diferenciaTotal, d(251));
      expect(diferencias[1].campos, ['cuota']);
      expect(diferencias[1].banco, isNull);
      expect(diferencias[1].diferenciaTotal, Dinero.cero);
      expect(diferencias[2].calculada, isNull);

      final otra = Cuota(
        numero: 2,
        fechaVencimiento: Fecha(2026, 4, 16),
        capital: calculada[1].capital + d(1),
        interes: calculada[1].interes,
        saldoDespues: calculada[1].saldoDespues - d(1),
      );
      expect(compararTablas([calculada[1]], [otra]).single.campos, ['fecha', 'capital', 'saldo']);
    });
  });

  test('estado del préstamo según las cuotas pagadas', () {
    final t = tabla(prestamo(seguros: 500));
    final inicio = EstadoPrestamo.de(t, const {});
    expect(
      (inicio.saldoPendiente, inicio.interesPorPagar, inicio.cuotasPagadas),
      (d(1200000), d(78000), 0),
    );
    expect((inicio.proxima, inicio.pagado), (t.first, false));

    final tres = EstadoPrestamo.de(t, {1, 2, 3});
    expect(tres.saldoPendiente, d(900000));
    expect(tres.capitalPagado, d(300000));
    expect(tres.interesPagado, d(33000), reason: r'$120 + $110 + $100');
    expect(tres.interesPorPagar, d(45000));
    expect((tres.segurosPagados, tres.segurosPorPagar), (d(1500), d(4500)));
    expect((tres.cuotasPagadas, tres.cuotasTotales, tres.proxima?.numero), (3, 12, 4));

    final todo = EstadoPrestamo.de(t, {for (final c in t) c.numero});
    expect((todo.saldoPendiente, todo.pagado, todo.proxima), (Dinero.cero, true, null));
  });

  test('igualdad, hash y texto de una cuota', () {
    final t = tabla(prestamo(plazo: 2));
    final copia = Cuota(
      numero: t[0].numero,
      fechaVencimiento: t[0].fechaVencimiento,
      capital: t[0].capital,
      interes: t[0].interes,
      saldoDespues: t[0].saldoDespues,
    );
    expect(copia, t[0]);
    expect(copia.hashCode, t[0].hashCode);
    expect(copia == t[1], isFalse);
    expect(t[0].toString(), contains('Cuota 1'));
  });
}
