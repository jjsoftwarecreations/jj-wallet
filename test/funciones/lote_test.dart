import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/funciones/registro/lote.dart';

MovimientoDelLote m(TipoMovimiento tipo, String descripcion, int centavos) => MovimientoDelLote(
  id: '$descripcion$centavos',
  tipo: tipo,
  fecha: Fecha(2026, 9, 28),
  monto: Dinero.centavos(centavos),
  descripcion: descripcion,
);

void main() {
  test('total por categoría, gastos antes que ingresos y de mayor a menor', () {
    final resumen = ResumenLote.de([
      m(TipoMovimiento.gasto, 'Gasolina', 2000),
      m(TipoMovimiento.gasto, 'Restaurantes', 850),
      m(TipoMovimiento.ingreso, 'Sueldo', 135000),
      m(TipoMovimiento.gasto, 'Gasolina', 1500),
      m(TipoMovimiento.transferencia, 'Prisma → Efectivo', 4000),
      m(TipoMovimiento.transferencia, 'Efectivo → Prisma', 1000),
    ]);
    expect(resumen.cantidad, 6);
    expect(resumen.filas.map((f) => (f.tipo, f.descripcion, f.cantidad, f.total.centavos)), [
      (TipoMovimiento.gasto, 'Gasolina', 2, 3500),
      (TipoMovimiento.gasto, 'Restaurantes', 1, 850),
      (TipoMovimiento.ingreso, 'Sueldo', 1, 135000),
      (TipoMovimiento.transferencia, 'Transferencias', 2, 5000),
    ]);
    expect(resumen.totalGastos, const Dinero.centavos(4350));
    expect(resumen.totalIngresos, const Dinero.centavos(135000));
  });

  test('lote vacío', () {
    final resumen = ResumenLote.de(const []);
    expect(resumen.cantidad, 0);
    expect(resumen.filas, isEmpty);
    expect(resumen.totalGastos, Dinero.cero);
  });
}
