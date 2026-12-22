import '../core/dinero.dart';
import '../core/fechas.dart';

/// Con cuántos días de anticipación se revisa si alcanza para la cuota (5.5).
const diasAvisoCobertura = 3;

/// Si el saldo de la cuenta de pago alcanza para la próxima cuota del préstamo (5.5).
final class CoberturaCuota {
  const CoberturaCuota({
    required this.vencimiento,
    required this.diasFaltan,
    required this.totalCuota,
    required this.saldoCuenta,
  });

  final Fecha vencimiento;

  /// Días hasta el vencimiento: 0 si vence hoy, negativo si ya venció.
  final int diasFaltan;
  final Dinero totalCuota;
  final Dinero saldoCuenta;

  /// `max(0, cuota − saldo)`: lo que hay que aportar para cubrir la cuota.
  Dinero get faltante => Dinero.max(Dinero.cero, totalCuota - saldoCuenta);

  bool get necesitaAporte => faltante.esPositivo;
}

/// Cobertura de una cuota pendiente que vence el [vencimiento], o `null` si faltan más de
/// [diasAvisoCobertura] días. Una cuota vencida y sin pagar también se revisa.
CoberturaCuota? coberturaCuota({
  required Fecha hoy,
  required Fecha vencimiento,
  required Dinero totalCuota,
  required Dinero saldoCuenta,
}) {
  final dias = hoy.diasHasta(vencimiento);
  if (dias > diasAvisoCobertura) {
    return null;
  }
  return CoberturaCuota(
    vencimiento: vencimiento,
    diasFaltan: dias,
    totalCuota: totalCuota,
    saldoCuenta: saldoCuenta,
  );
}
