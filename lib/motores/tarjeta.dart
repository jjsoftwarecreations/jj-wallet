import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/tasa.dart';

/// Días antes de la fecha de pago en que se avisa (Hito 16).
const diasAvisoPagoTarjeta = 5;

/// Fecha de corte del ciclo (el ciclo se nombra por el mes en que corta). Si el mes no tiene ese
/// día (corte 31 en febrero), corta el último día del mes (5.7).
Fecha fechaCorte(Periodo ciclo, int diaCorte) => ciclo.dia(diaCorte);

/// Fecha límite de pago del ciclo: el día de pago del mes siguiente al corte (5.7).
Fecha fechaPago(Periodo ciclo, int diaPago) => ciclo.siguiente.dia(diaPago);

/// Ciclo al que entra una compra: el que corta ese mes si la compra es hasta el día de corte; si
/// es posterior, el del mes siguiente (5.7).
Periodo cicloDeCompra(Fecha fecha, int diaCorte) =>
    fecha.esDespuesDe(fechaCorte(fecha.periodo, diaCorte))
    ? fecha.periodo.siguiente
    : fecha.periodo;

/// Ciclo al que se abona un pago: el último que ya cortó en esa fecha. Un pago el día del corte
/// abona al ciclo anterior (el que vence), no al que recién cierra.
Periodo cicloDePago(Fecha fecha, int diaCorte) =>
    fecha.esDespuesDe(fechaCorte(fecha.periodo, diaCorte)) ? fecha.periodo : fecha.periodo.anterior;

/// Una cuota de una compra diferida.
final class CuotaCalendario {
  const CuotaCalendario({
    required this.numero,
    required this.ciclo,
    required this.capital,
    required this.interes,
  });

  final int numero;
  final Periodo ciclo;
  final Dinero capital;
  final Dinero interes;

  Dinero get total => capital + interes;
}

/// Calendario de una compra diferida (5.7): capital repartido sin perder centavos (el residuo va a
/// la última cuota) desde [primerCiclo]. Con tasa, interés alemán mensual sobre el saldo (tasa ÷
/// 12).
List<CuotaCalendario> calendarioDiferido({
  required Dinero monto,
  required int cuotas,
  required Tasa tasaAnual,
  required Periodo primerCiclo,
}) {
  final capitales = monto.repartir(cuotas);
  final calendario = <CuotaCalendario>[];
  var saldo = monto;
  for (var i = 0; i < cuotas; i++) {
    calendario.add(
      CuotaCalendario(
        numero: i + 1,
        ciclo: primerCiclo.sumarMeses(i),
        capital: capitales[i],
        interes: saldo.porTasa(tasaAnual, 1, 12),
      ),
    );
    saldo -= capitales[i];
  }
  return calendario;
}

/// Un movimiento de la tarjeta para el estado de cuenta: una compra corriente (no diferida) o un
/// pago o abono.
final class MovimientoTarjeta {
  const MovimientoTarjeta(this.fecha, this.monto);

  final Fecha fecha;
  final Dinero monto;
}

/// Estado de cuenta de un ciclo (5.7).
final class EstadoCuenta {
  const EstadoCuenta({
    required this.ciclo,
    required this.corte,
    required this.pago,
    required this.consumos,
    required this.cuotasDiferidas,
    required this.intereses,
    required this.pagos,
  });

  final Periodo ciclo;
  final Fecha corte;

  /// Fecha límite de pago.
  final Fecha pago;

  /// Compras corrientes del ciclo (sin las diferidas).
  final Dinero consumos;

  /// Capital de las cuotas diferidas que caen en el ciclo.
  final Dinero cuotasDiferidas;

  /// Intereses de esas cuotas.
  final Dinero intereses;

  /// Pagos y abonos hechos después del corte y hasta el corte siguiente.
  final Dinero pagos;

  /// Lo que factura el ciclo.
  Dinero get totalDelCiclo => consumos + cuotasDiferidas + intereses;

  /// Total del ciclo − pagos ya hechos. Negativo = saldo a favor.
  Dinero get porPagar => totalDelCiclo - pagos;
}

/// Estado de cuenta del [ciclo]: consumos corrientes del ciclo + cuotas diferidas que caen en él +
/// sus intereses − pagos ya hechos (5.7).
EstadoCuenta estadoDeCuenta({
  required Periodo ciclo,
  required int diaCorte,
  required int diaPago,
  required Iterable<MovimientoTarjeta> consumos,
  required Iterable<CuotaCalendario> cuotas,
  required Iterable<MovimientoTarjeta> pagos,
}) {
  final delCiclo = cuotas.where((c) => c.ciclo == ciclo).toList();
  return EstadoCuenta(
    ciclo: ciclo,
    corte: fechaCorte(ciclo, diaCorte),
    pago: fechaPago(ciclo, diaPago),
    consumos: Dinero.suma(
      consumos.where((c) => cicloDeCompra(c.fecha, diaCorte) == ciclo).map((c) => c.monto),
    ),
    cuotasDiferidas: Dinero.suma(delCiclo.map((c) => c.capital)),
    intereses: Dinero.suma(delCiclo.map((c) => c.interes)),
    pagos: Dinero.suma(
      pagos.where((p) => cicloDePago(p.fecha, diaCorte) == ciclo).map((p) => p.monto),
    ),
  );
}
