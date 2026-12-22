import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/tipos.dart';

/// Un movimiento guardado durante el lote, con lo necesario para mostrarlo y resumirlo.
final class MovimientoDelLote {
  const MovimientoDelLote({
    required this.id,
    required this.tipo,
    required this.fecha,
    required this.monto,
    required this.descripcion,
  });

  final String id;
  final TipoMovimiento tipo;
  final Fecha fecha;
  final Dinero monto;

  /// Categoría (gasto o ingreso) o «Origen → Destino» (transferencia).
  final String descripcion;
}

/// Una fila del resumen: total de una categoría (o de las transferencias).
final class FilaResumen {
  const FilaResumen(this.tipo, this.descripcion, this.cantidad, this.total);

  final TipoMovimiento tipo;
  final String descripcion;
  final int cantidad;
  final Dinero total;
}

/// Resumen que se muestra al cerrar el registro en lote con Esc.
final class ResumenLote {
  const ResumenLote._(this.filas, this.cantidad, this.totalGastos, this.totalIngresos);

  factory ResumenLote.de(List<MovimientoDelLote> lote) {
    final grupos = <(TipoMovimiento, String), List<MovimientoDelLote>>{};
    for (final m in lote) {
      final clave = m.tipo == TipoMovimiento.transferencia
          ? (m.tipo, 'Transferencias')
          : (m.tipo, m.descripcion);
      grupos.putIfAbsent(clave, () => []).add(m);
    }
    final filas =
        [
          for (final MapEntry(key: (tipo, descripcion), value: movimientos) in grupos.entries)
            FilaResumen(
              tipo,
              descripcion,
              movimientos.length,
              Dinero.suma(movimientos.map((m) => m.monto)),
            ),
        ]..sort((a, b) {
          final porTipo = a.tipo.index.compareTo(b.tipo.index);
          return porTipo != 0 ? porTipo : b.total.compareTo(a.total);
        });
    Dinero totalDe(TipoMovimiento tipo) =>
        Dinero.suma(lote.where((m) => m.tipo == tipo).map((m) => m.monto));
    return ResumenLote._(
      filas,
      lote.length,
      totalDe(TipoMovimiento.gasto),
      totalDe(TipoMovimiento.ingreso),
    );
  }

  /// Por tipo (gastos, ingresos, transferencias) y, dentro de cada uno, de mayor a menor total.
  final List<FilaResumen> filas;
  final int cantidad;
  final Dinero totalGastos;
  final Dinero totalIngresos;
}
