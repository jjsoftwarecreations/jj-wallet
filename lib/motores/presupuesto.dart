import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/tipos.dart';

/// Semáforo del presupuesto (5.6) sobre gastado ÷ presupuesto.
enum Semaforo {
  /// Menos del 80 %.
  verde,

  /// Del 80 % al 100 %, ambos incluidos.
  amarillo,

  /// Más del 100 %.
  rojo,
}

/// Tope mensual de una categoría, vigente desde [desde] hasta que otro lo reemplace.
final class TopePresupuesto {
  const TopePresupuesto({required this.categoriaId, required this.desde, required this.monto});

  final String categoriaId;
  final Periodo desde;

  /// Un tope de $0 significa «sin presupuesto desde este mes» (así se quita un presupuesto sin
  /// borrar la historia de los meses anteriores).
  final Dinero monto;
}

/// Lo que el motor necesita de un movimiento.
final class GastoPresupuesto {
  const GastoPresupuesto({
    required this.tipo,
    required this.fecha,
    required this.monto,
    this.categoriaId,
  });

  final TipoMovimiento tipo;
  final Fecha fecha;
  final Dinero monto;
  final String? categoriaId;
}

/// Estado del presupuesto de una categoría en un mes.
final class EstadoPresupuesto {
  const EstadoPresupuesto({
    required this.categoriaId,
    required this.presupuesto,
    required this.gastado,
  });

  final String categoriaId;
  final Dinero presupuesto;
  final Dinero gastado;

  /// Lo que queda; negativo si se pasó.
  Dinero get restante => presupuesto - gastado;

  Semaforo get semaforo => semaforoDe(gastado: gastado, presupuesto: presupuesto);

  /// Porcentaje gastado en puntos básicos (10000 = 100 %), para dibujar la barra.
  int get puntosBasicos => presupuesto.esCero
      ? (gastado.esPositivo ? 10000 : 0)
      : gastado.centavos * 10000 ~/ presupuesto.centavos;
}

/// Semáforo con aritmética entera: sin redondeos en los bordes (79,99 % es verde, 80 % y 100 %
/// son amarillos, 100,01 % es rojo).
Semaforo semaforoDe({required Dinero gastado, required Dinero presupuesto}) {
  if (gastado.centavos * 100 < presupuesto.centavos * 80) {
    return Semaforo.verde;
  }
  return gastado <= presupuesto ? Semaforo.amarillo : Semaforo.rojo;
}

/// Tope vigente en [periodo]: el de fecha de inicio más reciente que no sea posterior al mes.
/// `null` si no hay ninguno o si el vigente es de $0 («sin presupuesto»).
Dinero? topeVigente(Iterable<TopePresupuesto> topesDeLaCategoria, Periodo periodo) {
  TopePresupuesto? vigente;
  for (final t in topesDeLaCategoria) {
    if (t.desde.compareTo(periodo) <= 0 &&
        (vigente == null || t.desde.compareTo(vigente.desde) > 0)) {
      vigente = t;
    }
  }
  return vigente == null || vigente.monto.esCero ? null : vigente.monto;
}

/// Estado de cada categoría con presupuesto vigente en [periodo]. Solo cuentan los movimientos
/// de tipo gasto del mes: transferencias, aportes, retiros, ajustes, pagos de capital e ingresos
/// no suman (5.2).
List<EstadoPresupuesto> evaluarPresupuestos({
  required Iterable<TopePresupuesto> topes,
  required Iterable<GastoPresupuesto> movimientos,
  required Periodo periodo,
}) {
  final porCategoria = <String, List<TopePresupuesto>>{};
  for (final t in topes) {
    porCategoria.putIfAbsent(t.categoriaId, () => []).add(t);
  }
  final gastado = <String, Dinero>{};
  for (final m in movimientos) {
    if (m.tipo != TipoMovimiento.gasto || m.categoriaId == null || !periodo.contiene(m.fecha)) {
      continue;
    }
    gastado[m.categoriaId!] = (gastado[m.categoriaId!] ?? Dinero.cero) + m.monto;
  }
  return [
    for (final MapEntry(key: categoriaId, value: historial) in porCategoria.entries)
      if (topeVigente(historial, periodo) case final tope?)
        EstadoPresupuesto(
          categoriaId: categoriaId,
          presupuesto: tope,
          gastado: gastado[categoriaId] ?? Dinero.cero,
        ),
  ];
}

/// Aviso breve tras guardar un gasto (5.6): solo si la categoría quedó en amarillo o en rojo.
String? avisoPresupuesto(EstadoPresupuesto estado, String nombreCategoria) =>
    switch (estado.semaforo) {
      Semaforo.verde => null,
      Semaforo.amarillo => 'En $nombreCategoria te quedan ${estado.restante.formatear()}',
      Semaforo.rojo => '$nombreCategoria se pasó por ${(-estado.restante).formatear()}',
    };
