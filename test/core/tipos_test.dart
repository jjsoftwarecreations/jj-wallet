import 'package:jj_wallet/core/tipos.dart';
import 'package:test/test.dart';

void main() {
  test('los códigos son los de la sección 6 y se recuperan por código', () {
    expect(TipoMovimiento.pagoCapital.codigo, 'pago_capital');
    expect(TipoCuenta.tarjetaCredito.codigo, 'tarjeta_credito');
    expect(BaseCalculoRol.haberDiv12.codigo, 'haber_div_12');
    expect(ConvencionInteres.mensual30360.codigo, 'mensual_30_360');
    expect(porCodigo(TipoMovimiento.values, 'transferencia'), TipoMovimiento.transferencia);
  });

  test('un código desconocido es un error de programación', () {
    expect(() => porCodigo(TipoMovimiento.values, 'regalo'), throwsArgumentError);
  });

  test('solo gasto e ingreso cuentan en el resultado (5.2)', () {
    expect(TipoMovimiento.values.where((t) => t.cuentaEnResultado), [
      TipoMovimiento.gasto,
      TipoMovimiento.ingreso,
    ]);
  });
}
