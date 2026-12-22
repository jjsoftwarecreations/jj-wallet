import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/motores/presupuesto.dart';
import 'package:test/test.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

GastoPresupuesto mov(
  int centavos, {
  TipoMovimiento tipo = TipoMovimiento.gasto,
  String? categoria = 'gasolina',
  Fecha? fecha,
}) => GastoPresupuesto(
  tipo: tipo,
  fecha: fecha ?? Fecha(2026, 9, 10),
  monto: d(centavos),
  categoriaId: categoria,
);

void main() {
  group('umbrales exactos del semáforo (5.6)', () {
    Semaforo con(int gastado) => semaforoDe(gastado: d(gastado), presupuesto: d(10000));

    test('79,99 % verde', () => expect(con(7999), Semaforo.verde));
    test('80 % amarillo', () => expect(con(8000), Semaforo.amarillo));
    test('100 % amarillo', () => expect(con(10000), Semaforo.amarillo));
    test('100,01 % rojo', () => expect(con(10001), Semaforo.rojo));

    test('sin gasto es verde; con montos que no dan porcentajes redondos también funciona', () {
      expect(con(0), Semaforo.verde);
      // $333.33 de presupuesto: el 80 % exacto es 266,664 → 266,66 aún verde, 266,67 amarillo.
      expect(semaforoDe(gastado: d(26666), presupuesto: d(33333)), Semaforo.verde);
      expect(semaforoDe(gastado: d(26667), presupuesto: d(33333)), Semaforo.amarillo);
    });
  });

  group('vigencia por periodo', () {
    final historial = [
      TopePresupuesto(categoriaId: 'g', desde: Periodo(2026, 9), monto: d(10000)),
      TopePresupuesto(categoriaId: 'g', desde: Periodo(2026, 12), monto: d(15000)),
      TopePresupuesto(categoriaId: 'g', desde: Periodo(2027, 3), monto: Dinero.cero),
    ];

    test('antes del primer tope no hay presupuesto', () {
      expect(topeVigente(historial, Periodo(2026, 8)), isNull);
    });

    test('el tope sigue vigente hasta que otro lo reemplaza', () {
      expect(topeVigente(historial, Periodo(2026, 9)), d(10000));
      expect(topeVigente(historial, Periodo(2026, 11)), d(10000));
      expect(topeVigente(historial, Periodo(2026, 12)), d(15000));
      expect(topeVigente(historial, Periodo(2027, 2)), d(15000));
    });

    test(r'un tope de $0 quita el presupuesto desde ese mes, sin tocar los anteriores', () {
      expect(topeVigente(historial, Periodo(2027, 3)), isNull);
      expect(topeVigente(historial, Periodo(2027, 8)), isNull);
      expect(topeVigente(historial, Periodo(2027, 1)), d(15000));
    });

    test('el orden del historial no importa', () {
      expect(topeVigente(historial.reversed, Periodo(2026, 12)), d(15000));
    });
  });

  group('evaluar', () {
    final topes = [
      TopePresupuesto(categoriaId: 'gasolina', desde: Periodo(2026, 9), monto: d(10000)),
      TopePresupuesto(categoriaId: 'super', desde: Periodo(2026, 9), monto: d(40000)),
    ];

    test('suma solo los gastos del mes de cada categoría', () {
      final estados = evaluarPresupuestos(
        topes: topes,
        periodo: Periodo(2026, 9),
        movimientos: [
          mov(2000),
          mov(3000),
          mov(9999, fecha: Fecha(2026, 10, 1)),
          mov(12000, categoria: 'super'),
        ],
      );
      final porId = {for (final e in estados) e.categoriaId: e};
      expect(porId['gasolina']!.gastado, d(5000));
      expect(porId['gasolina']!.restante, d(5000));
      expect(porId['gasolina']!.semaforo, Semaforo.verde);
      expect(porId['super']!.gastado, d(12000));
    });

    test('transferencias, aportes y demás no cuentan como gasto', () {
      final estados = evaluarPresupuestos(
        topes: topes,
        periodo: Periodo(2026, 9),
        movimientos: [
          for (final tipo in TipoMovimiento.values.where((t) => t != TipoMovimiento.gasto))
            mov(50000, tipo: tipo),
          mov(1000),
        ],
      );
      expect(estados.firstWhere((e) => e.categoriaId == 'gasolina').gastado, d(1000));
    });

    test('categorías sin tope vigente no aparecen', () {
      final estados = evaluarPresupuestos(
        topes: topes,
        periodo: Periodo(2026, 8),
        movimientos: [mov(1000, fecha: Fecha(2026, 8, 5))],
      );
      expect(estados, isEmpty);
    });

    test('porcentaje para la barra en puntos básicos', () {
      EstadoPresupuesto e(int gastado, int presupuesto) =>
          EstadoPresupuesto(categoriaId: 'x', presupuesto: d(presupuesto), gastado: d(gastado));
      expect(e(7999, 10000).puntosBasicos, 7999);
      expect(e(15000, 10000).puntosBasicos, 15000);
      expect(e(0, 0).puntosBasicos, 0);
    });
  });

  group('aviso al guardar un gasto', () {
    EstadoPresupuesto e(int gastado) =>
        EstadoPresupuesto(categoriaId: 'g', presupuesto: d(10000), gastado: d(gastado));

    test('en verde no avisa', () => expect(avisoPresupuesto(e(5000), 'Gasolina'), isNull));

    test('en amarillo dice cuánto queda', () {
      expect(avisoPresupuesto(e(8500), 'Gasolina'), r'En Gasolina te quedan $15.00');
      expect(avisoPresupuesto(e(10000), 'Gasolina'), r'En Gasolina te quedan $0.00');
    });

    test('en rojo dice por cuánto se pasó', () {
      expect(avisoPresupuesto(e(12345), 'Gasolina'), r'Gasolina se pasó por $23.45');
    });
  });
}
