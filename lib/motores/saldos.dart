import '../core/dinero.dart';
import '../core/fechas.dart';

/// Lo que el motor necesita de una cuenta.
final class CuentaSaldo {
  const CuentaSaldo({
    required this.id,
    required this.saldoInicial,
    required this.fechaSaldoInicial,
    this.controlaSaldo = true,
  });

  final String id;

  /// Saldo al inicio del día [fechaSaldoInicial]. En tarjetas es negativo (deuda).
  final Dinero saldoInicial;
  final Fecha fechaSaldoInicial;

  /// `false` en «Efectivo»: sus movimientos se registran, pero no tiene saldo (5.2).
  final bool controlaSaldo;
}

/// Lo que el motor necesita de un movimiento vigente (no borrado).
final class MovimientoSaldo {
  const MovimientoSaldo({
    required this.monto,
    required this.fecha,
    this.cuentaOrigenId,
    this.cuentaDestinoId,
  });

  /// Positivo en todos los tipos, salvo el ajuste, que lleva signo.
  final Dinero monto;
  final Fecha fecha;
  final String? cuentaOrigenId;
  final String? cuentaDestinoId;
}

/// Saldo de cada cuenta que controla saldo: inicial + entradas − salidas (Hito 6).
///
/// La regla es la misma para todos los tipos de movimiento: la cuenta de origen pierde el monto y
/// la de destino lo gana. Así un gasto resta de su cuenta, un ingreso suma a la suya, una
/// transferencia mueve el dinero entre ambas, un aporte de la pareja (sin origen) solo suma al
/// negocio, un pago de capital resta de la cuenta que paga, y un ajuste (con signo, en la cuenta de
/// destino) corrige el saldo hacia arriba o hacia abajo.
///
/// Un movimiento solo cuenta si su fecha es igual o posterior a la fecha del saldo inicial de esa
/// cuenta (lo anterior ya está incluido en el saldo inicial) y, si se indica [hasta], si no es
/// posterior a ese día. Las cuentas sin control de saldo no aparecen en el resultado.
Map<String, Dinero> calcularSaldos(
  Iterable<CuentaSaldo> cuentas,
  Iterable<MovimientoSaldo> movimientos, {
  Fecha? hasta,
}) {
  final controladas = {
    for (final c in cuentas)
      if (c.controlaSaldo) c.id: c,
  };
  final saldos = {for (final c in controladas.values) c.id: c.saldoInicial};

  void aplicar(String? cuentaId, Dinero cambio, Fecha fecha) {
    final cuenta = controladas[cuentaId];
    if (cuenta == null || fecha.esAntesDe(cuenta.fechaSaldoInicial)) {
      return;
    }
    saldos[cuenta.id] = saldos[cuenta.id]! + cambio;
  }

  for (final m in movimientos) {
    if (hasta != null && m.fecha.esDespuesDe(hasta)) {
      continue;
    }
    aplicar(m.cuentaOrigenId, -m.monto, m.fecha);
    aplicar(m.cuentaDestinoId, m.monto, m.fecha);
  }
  return saldos;
}

/// Monto (con signo) del ajuste que lleva el saldo [calculado] al saldo [real].
/// Cero significa que no hace falta ajustar.
Dinero montoDeAjuste({required Dinero calculado, required Dinero real}) => real - calculado;
