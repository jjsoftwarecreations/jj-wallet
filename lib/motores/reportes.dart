import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/tipos.dart';

/// Lo que los reportes necesitan de un movimiento vigente (no borrado).
final class MovimientoReporte {
  const MovimientoReporte({
    required this.tipo,
    required this.fecha,
    required this.monto,
    this.categoriaId,
    this.cuentaOrigenId,
    this.cuentaDestinoId,
    this.perfilId,
    this.personaId,
    this.id = '',
    this.nota,
  });

  final TipoMovimiento tipo;
  final Fecha fecha;
  final Dinero monto;
  final String? categoriaId;

  /// En un gasto, el medio de pago (5.2).
  final String? cuentaOrigenId;

  /// En un ingreso, la cuenta donde entra.
  final String? cuentaDestinoId;
  final String? perfilId;

  /// En un aporte o retiro, quién pone o saca el dinero (el titular o la pareja).
  final String? personaId;

  /// Para mostrar el detalle (por ejemplo, los gastos más grandes del tablero).
  final String id;
  final String? nota;
}

/// Un monto con su clave (categoría, cuenta o perfil), para listas ordenadas.
typedef MontoPor = ({String id, Dinero monto});

/// Gastos del [periodo] sumados por la clave que devuelve [clave]. Solo cuentan los movimientos
/// de tipo gasto: transferencias, aportes, retiros, ajustes, pagos de capital e ingresos no
/// suman (5.2). Los gastos sin clave quedan fuera.
Map<String, Dinero> gastoAgrupado(
  Iterable<MovimientoReporte> movimientos,
  Periodo periodo,
  String? Function(MovimientoReporte m) clave,
) {
  final total = <String, Dinero>{};
  for (final m in movimientos) {
    final id = clave(m);
    if (m.tipo != TipoMovimiento.gasto || id == null || !periodo.contiene(m.fecha)) {
      continue;
    }
    total[id] = (total[id] ?? Dinero.cero) + m.monto;
  }
  return total;
}

/// Total gastado en el [periodo] (solo movimientos de tipo gasto).
Dinero gastoTotal(Iterable<MovimientoReporte> movimientos, Periodo periodo) => Dinero.suma(
  movimientos
      .where((m) => m.tipo == TipoMovimiento.gasto && periodo.contiene(m.fecha))
      .map((m) => m.monto),
);

/// Gasto del [periodo] por categoría.
Map<String, Dinero> gastoPorCategoria(Iterable<MovimientoReporte> movimientos, Periodo periodo) =>
    gastoAgrupado(movimientos, periodo, (m) => m.categoriaId);

/// Gasto del [periodo] por medio de pago (la cuenta de origen del gasto).
Map<String, Dinero> gastoPorMedio(Iterable<MovimientoReporte> movimientos, Periodo periodo) =>
    gastoAgrupado(movimientos, periodo, (m) => m.cuentaOrigenId);

/// De mayor a menor monto; a igual monto, por clave (el orden no cambia entre cálculos).
List<MontoPor> ordenadoPorMonto(Map<String, Dinero> montos) {
  final lista = [for (final MapEntry(:key, :value) in montos.entries) (id: key, monto: value)];
  lista.sort((a, b) {
    final porMonto = b.monto.compareTo(a.monto);
    return porMonto != 0 ? porMonto : a.id.compareTo(b.id);
  });
  return lista;
}

/// Parte de [total] que representa [parte], en puntos básicos (10000 = 100 %). Cero si el total
/// no es positivo.
int participacion(Dinero parte, Dinero total) =>
    total.esPositivo ? parte.centavos * 10000 ~/ total.centavos : 0;

/// Costo de un perfil (5.8) en un mes y en el año de ese mes.
final class CostoPerfil {
  const CostoPerfil({
    required this.perfilId,
    required this.delMes,
    required this.delAnio,
    required this.meses,
    required this.mesPorCategoria,
    required this.anioPorCategoria,
  });

  final String perfilId;
  final Dinero delMes;
  final Dinero delAnio;

  /// Meses que cuenta el promedio (ver [mesesDelPromedio]).
  final int meses;
  final Map<String, Dinero> mesPorCategoria;
  final Map<String, Dinero> anioPorCategoria;

  /// Costo del año ÷ meses, con redondeo medio hacia arriba. Cero si no hay meses que contar.
  Dinero get promedioMensual => meses == 0 ? Dinero.cero : delAnio.porFraccion(1, meses);
}

/// Meses que cuenta el promedio mensual de [anio].
///
/// Va desde enero (o desde el mes de arranque, si la persona empezó a usar la app ese año) hasta el
/// mes actual (o hasta diciembre, en años pasados). Si el perfil tiene gastos anteriores al
/// arranque, cuenta desde el primero de ellos. Un año futuro, o uno anterior al arranque, cuenta al
/// menos un mes si tiene gastos y ninguno si no los tiene.
int mesesDelPromedio({
  required int anio,
  required Periodo actual,
  Periodo? arranque,
  Periodo? primerGasto,
}) {
  var inicio = Periodo(anio, 1);
  if (arranque != null && arranque.compareTo(inicio) > 0) {
    inicio = arranque;
  }
  if (primerGasto != null && primerGasto.compareTo(inicio) < 0) {
    inicio = primerGasto;
  }
  final fin = anio < actual.anio ? Periodo(anio, 12) : actual;
  final meses = inicio.mesesHasta(fin) + 1;
  if (meses >= 1) {
    return meses;
  }
  return primerGasto == null ? 0 : 1;
}

/// Costo de cada perfil de [perfiles] en [periodo] y en su año (5.8): total del mes, del año,
/// promedio mensual y desglose por categoría. Solo cuentan los gastos, de cualquier libro.
Map<String, CostoPerfil> costosPorPerfil({
  required Iterable<MovimientoReporte> movimientos,
  required Iterable<String> perfiles,
  required Periodo periodo,
  required Periodo actual,
  Periodo? arranque,
}) {
  final anio = periodo.anio;
  final delAnio = {for (final p in perfiles) p: <MovimientoReporte>[]};
  for (final m in movimientos) {
    if (m.tipo == TipoMovimiento.gasto && m.fecha.anio == anio) {
      delAnio[m.perfilId]?.add(m);
    }
  }
  return {
    for (final MapEntry(key: perfilId, value: gastos) in delAnio.entries)
      perfilId: _costo(perfilId, gastos, periodo, actual, arranque),
  };
}

CostoPerfil _costo(
  String perfilId,
  List<MovimientoReporte> gastosDelAnio,
  Periodo periodo,
  Periodo actual,
  Periodo? arranque,
) {
  final anioPorCategoria = <String, Dinero>{};
  Periodo? primerGasto;
  for (final m in gastosDelAnio) {
    if (m.categoriaId case final categoria?) {
      anioPorCategoria[categoria] = (anioPorCategoria[categoria] ?? Dinero.cero) + m.monto;
    }
    if (primerGasto == null || m.fecha.periodo.compareTo(primerGasto) < 0) {
      primerGasto = m.fecha.periodo;
    }
  }
  return CostoPerfil(
    perfilId: perfilId,
    delMes: gastoTotal(gastosDelAnio, periodo),
    delAnio: Dinero.suma(gastosDelAnio.map((m) => m.monto)),
    meses: mesesDelPromedio(
      anio: periodo.anio,
      actual: actual,
      arranque: arranque,
      primerGasto: primerGasto,
    ),
    mesPorCategoria: gastoPorCategoria(gastosDelAnio, periodo),
    anioPorCategoria: anioPorCategoria,
  );
}

/// Aportes y retiros acumulados de una persona (Hito 14).
final class AportesPersona {
  const AportesPersona({required this.personaId, required this.aportes, required this.retiros});

  final String personaId;
  final Dinero aportes;
  final Dinero retiros;

  /// Aportes − retiros: lo que la persona tiene puesto en el negocio.
  Dinero get neto => aportes - retiros;
}

/// Aportes y retiros acumulados por persona. Los demás tipos y los movimientos sin persona no
/// cuentan.
Map<String, AportesPersona> aportesPorPersona(Iterable<MovimientoReporte> movimientos) {
  final aportes = <String, Dinero>{};
  final retiros = <String, Dinero>{};
  for (final m in movimientos) {
    final persona = m.personaId;
    if (persona == null) {
      continue;
    }
    switch (m.tipo) {
      case TipoMovimiento.aporte:
        aportes[persona] = (aportes[persona] ?? Dinero.cero) + m.monto;
      case TipoMovimiento.retiro:
        retiros[persona] = (retiros[persona] ?? Dinero.cero) + m.monto;
      case _:
        break;
    }
  }
  return {
    for (final persona in {...aportes.keys, ...retiros.keys})
      persona: AportesPersona(
        personaId: persona,
        aportes: aportes[persona] ?? Dinero.cero,
        retiros: retiros[persona] ?? Dinero.cero,
      ),
  };
}

/// Resultado del negocio en un mes (5.4, Hito 15).
final class ResultadoMes {
  const ResultadoMes({
    required this.periodo,
    required this.ingresos,
    required this.gastosOperativos,
    required this.interesYSeguros,
    required this.pagosCapital,
    required this.aportes,
    required this.retiros,
  });

  final Periodo periodo;
  final Dinero ingresos;

  /// Gastos sin los intereses y seguros del préstamo.
  final Dinero gastosOperativos;

  /// Gastos en la categoría de intereses y seguros del préstamo.
  final Dinero interesYSeguros;
  final Dinero pagosCapital;
  final Dinero aportes;
  final Dinero retiros;

  /// Todos los gastos: operativos + interés y seguros.
  Dinero get gastos => gastosOperativos + interesYSeguros;

  /// Flujo de caja = ingresos − gastos − pagos de capital: lo que el negocio generó o necesitó en
  /// efectivo. Negativo = hizo falta aportar.
  Dinero get flujoDeCaja => ingresos - gastos - pagosCapital;

  /// Resultado real = ingresos − gastos: el capital del préstamo no es costo.
  Dinero get resultadoReal => ingresos - gastos;

  /// Mes con ganancia: resultado real positivo.
  bool get conGanancia => resultadoReal.esPositivo;

  /// Mes en que se registró algún aporte.
  bool get conAporte => aportes.esPositivo;
}

/// Resultado de [periodo] con los movimientos del negocio. Los gastos de [categoriaIntereses] se
/// separan como interés y seguros del préstamo. Transferencias y ajustes no cuentan (5.2).
ResultadoMes resultadoDelMes(
  Iterable<MovimientoReporte> movimientos,
  Periodo periodo, {
  required String categoriaIntereses,
}) {
  var ingresos = Dinero.cero;
  var operativos = Dinero.cero;
  var intereses = Dinero.cero;
  var capital = Dinero.cero;
  var aportes = Dinero.cero;
  var retiros = Dinero.cero;
  for (final m in movimientos) {
    if (!periodo.contiene(m.fecha)) {
      continue;
    }
    switch (m.tipo) {
      case TipoMovimiento.ingreso:
        ingresos += m.monto;
      case TipoMovimiento.gasto when m.categoriaId == categoriaIntereses:
        intereses += m.monto;
      case TipoMovimiento.gasto:
        operativos += m.monto;
      case TipoMovimiento.pagoCapital:
        capital += m.monto;
      case TipoMovimiento.aporte:
        aportes += m.monto;
      case TipoMovimiento.retiro:
        retiros += m.monto;
      case TipoMovimiento.transferencia || TipoMovimiento.ajuste:
        break;
    }
  }
  return ResultadoMes(
    periodo: periodo,
    ingresos: ingresos,
    gastosOperativos: operativos,
    interesYSeguros: intereses,
    pagosCapital: capital,
    aportes: aportes,
    retiros: retiros,
  );
}

/// Los [meses] que terminan en [hasta] (incluido), del más antiguo al más reciente.
List<ResultadoMes> historialNegocio(
  Iterable<MovimientoReporte> movimientos, {
  required Periodo hasta,
  required String categoriaIntereses,
  int meses = 12,
}) {
  final lista = movimientos.toList();
  return [
    for (var i = meses - 1; i >= 0; i--)
      resultadoDelMes(lista, hasta.sumarMeses(-i), categoriaIntereses: categoriaIntereses),
  ];
}
