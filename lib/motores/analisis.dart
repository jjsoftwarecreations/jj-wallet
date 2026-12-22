import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/tipos.dart';
import 'reportes.dart';

/// Rango de fechas del tablero de análisis, con ambos extremos incluidos (Hito 18).
final class RangoFechas {
  RangoFechas(this.desde, this.hasta) {
    if (hasta.esAntesDe(desde)) {
      throw ArgumentError('El rango termina antes de empezar: $desde → $hasta.');
    }
  }

  factory RangoFechas.mes(Periodo p) => RangoFechas(p.primerDia, p.ultimoDia);

  /// De [desde] a [hasta], meses completos.
  factory RangoFechas.meses(Periodo desde, Periodo hasta) =>
      RangoFechas(desde.primerDia, hasta.ultimoDia);

  factory RangoFechas.anio(int anio) => RangoFechas.meses(Periodo(anio, 1), Periodo(anio, 12));

  final Fecha desde;
  final Fecha hasta;

  int get dias => desde.diasHasta(hasta) + 1;

  bool contiene(Fecha f) => !f.esAntesDe(desde) && !f.esDespuesDe(hasta);

  /// Empieza el día 1 y termina el último día de un mes.
  bool get esDeMesesCompletos => desde.dia == 1 && hasta.esUltimoDelMes;

  /// El periodo anterior del mismo largo, para comparar: los mismos meses completos justo antes
  /// (septiembre → agosto; 2026 → 2025) o, si no son meses completos, los mismos días justo antes.
  RangoFechas get anterior {
    if (esDeMesesCompletos) {
      final meses = desde.periodo.mesesHasta(hasta.periodo) + 1;
      return RangoFechas.meses(desde.periodo.sumarMeses(-meses), desde.periodo.anterior);
    }
    return RangoFechas(desde.sumarDias(-dias), desde.sumarDias(-1));
  }

  /// El rango cortado en [hoy] si está en curso (ya empezó y termina después de hoy): lo que aún
  /// no pasó no cuenta para promedios ni comparaciones.
  RangoFechas hastaHoy(Fecha hoy) =>
      hasta.esDespuesDe(hoy) && !desde.esDespuesDe(hoy) ? RangoFechas(desde, hoy) : this;

  /// El mismo tramo [meses] meses antes: 01/09–14/09 → 01/08–14/08; 01/01–30/09 con 12 → el
  /// mismo tramo del año anterior. Un fin de mes sigue siendo fin de mes (30/09 → 31/08) y un día
  /// que no existe pasa al último del mes (31/03 → 28/02).
  RangoFechas mesesAntes(int meses) => RangoFechas(
    desde.sumarMeses(-meses),
    hasta.esUltimoDelMes ? hasta.periodo.sumarMeses(-meses).ultimoDia : hasta.sumarMeses(-meses),
  );

  @override
  bool operator ==(Object other) =>
      other is RangoFechas && other.desde == desde && other.hasta == hasta;

  @override
  int get hashCode => Object.hash(desde, hasta);

  @override
  String toString() => '$desde → $hasta';
}

/// Cómo se agrupa la serie en el tiempo: por día en rangos de hasta dos meses; si no, por mes.
enum Agrupacion { dia, mes }

Agrupacion agrupacionPara(RangoFechas r) => r.dias <= 62 ? Agrupacion.dia : Agrupacion.mes;

/// Un punto de la serie de ingresos y gastos (un día o un mes).
final class PuntoSerie {
  const PuntoSerie({
    required this.desde,
    required this.ingresos,
    required this.gastos,
    required this.balanceAcumulado,
  });

  /// Primer día del día o del mes que representa.
  final Fecha desde;
  final Dinero ingresos;
  final Dinero gastos;

  /// Ingresos − gastos desde el inicio del rango hasta este punto, inclusive.
  final Dinero balanceAcumulado;

  Dinero get balance => ingresos - gastos;
}

/// Todo lo que muestra el tablero para un rango (y un filtro cruzado, si lo hay).
final class Analisis {
  const Analisis({
    required this.rango,
    required this.agrupacion,
    required this.ingresos,
    required this.gastos,
    required this.capital,
    required this.porCategoria,
    required this.porMedio,
    required this.porPerfil,
    required this.serie,
    required this.mayoresGastos,
  });

  final RangoFechas rango;
  final Agrupacion agrupacion;
  final Dinero ingresos;
  final Dinero gastos;

  /// Pagos de capital del préstamo (no son gasto, 5.4).
  final Dinero capital;

  /// Gastos del rango por categoría, por medio de pago y por perfil, de mayor a menor.
  final List<MontoPor> porCategoria;
  final List<MontoPor> porMedio;
  final List<MontoPor> porPerfil;
  final List<PuntoSerie> serie;

  /// Los gastos más grandes del rango, de mayor a menor.
  final List<MovimientoReporte> mayoresGastos;

  /// Ingresos − gastos (en el negocio, el resultado real).
  Dinero get balance => ingresos - gastos;

  /// Ingresos − gastos − capital (5.4).
  Dinero get flujoDeCaja => balance - capital;

  /// Parte de los ingresos que no se gastó, en puntos básicos; `null` sin ingresos.
  int? get tasaAhorro => ingresos.esPositivo ? balance.centavos * 10000 ~/ ingresos.centavos : null;

  /// Gasto promedio por día del rango (medio hacia arriba).
  Dinero get gastoDiario => gastos.porFraccion(1, rango.dias);
}

/// Analiza los movimientos del [rango]. Solo cuentan ingresos y gastos (5.2): transferencias,
/// aportes, retiros y ajustes no; el pago de capital va aparte. Con [categoriaId] o [cuentaId]
/// (el filtro cruzado de tocar un gráfico) se analizan solo esos movimientos; la cuenta filtra por
/// origen (gastos) o destino (ingresos).
Analisis analizar(
  Iterable<MovimientoReporte> movimientos,
  RangoFechas rango, {
  String? categoriaId,
  String? cuentaId,
  int mayores = 10,
}) {
  final delRango = [
    for (final m in movimientos)
      if (rango.contiene(m.fecha) &&
          (categoriaId == null || m.categoriaId == categoriaId) &&
          (cuentaId == null || m.cuentaOrigenId == cuentaId || m.cuentaDestinoId == cuentaId))
        m,
  ];
  Dinero suma(TipoMovimiento tipo) =>
      Dinero.suma(delRango.where((m) => m.tipo == tipo).map((m) => m.monto));
  final gastos = delRango.where((m) => m.tipo == TipoMovimiento.gasto).toList();
  Map<String, Dinero> gastoPor(String? Function(MovimientoReporte m) clave) {
    final total = <String, Dinero>{};
    for (final m in gastos) {
      if (clave(m) case final id?) {
        total[id] = (total[id] ?? Dinero.cero) + m.monto;
      }
    }
    return total;
  }

  final agrupacion = agrupacionPara(rango);
  final mayoresGastos = [...gastos]
    ..sort((a, b) {
      final porMonto = b.monto.compareTo(a.monto);
      return porMonto != 0 ? porMonto : b.fecha.compareTo(a.fecha);
    });
  return Analisis(
    rango: rango,
    agrupacion: agrupacion,
    ingresos: suma(TipoMovimiento.ingreso),
    gastos: suma(TipoMovimiento.gasto),
    capital: suma(TipoMovimiento.pagoCapital),
    porCategoria: ordenadoPorMonto(gastoPor((m) => m.categoriaId)),
    porMedio: ordenadoPorMonto(gastoPor((m) => m.cuentaOrigenId)),
    porPerfil: ordenadoPorMonto(gastoPor((m) => m.perfilId)),
    serie: _serie(delRango, rango, agrupacion),
    mayoresGastos: mayoresGastos.take(mayores).toList(),
  );
}

List<PuntoSerie> _serie(
  List<MovimientoReporte> movimientos,
  RangoFechas rango,
  Agrupacion agrupacion,
) {
  final inicios = <Fecha>[];
  if (agrupacion == Agrupacion.dia) {
    for (var f = rango.desde; !f.esDespuesDe(rango.hasta); f = f.sumarDias(1)) {
      inicios.add(f);
    }
  } else {
    for (var p = rango.desde.periodo; p.compareTo(rango.hasta.periodo) <= 0; p = p.siguiente) {
      inicios.add(p.primerDia.esAntesDe(rango.desde) ? rango.desde : p.primerDia);
    }
  }
  Fecha clave(Fecha f) => agrupacion == Agrupacion.dia
      ? f
      : (f.periodo == rango.desde.periodo ? rango.desde : f.periodo.primerDia);
  final ingresos = <Fecha, Dinero>{};
  final gastos = <Fecha, Dinero>{};
  for (final m in movimientos) {
    final destino = switch (m.tipo) {
      TipoMovimiento.ingreso => ingresos,
      TipoMovimiento.gasto => gastos,
      _ => null,
    };
    if (destino != null) {
      final k = clave(m.fecha);
      destino[k] = (destino[k] ?? Dinero.cero) + m.monto;
    }
  }
  final serie = <PuntoSerie>[];
  var acumulado = Dinero.cero;
  for (final inicio in inicios) {
    final i = ingresos[inicio] ?? Dinero.cero;
    final g = gastos[inicio] ?? Dinero.cero;
    acumulado += i - g;
    serie.add(PuntoSerie(desde: inicio, ingresos: i, gastos: g, balanceAcumulado: acumulado));
  }
  return serie;
}

/// Variación de [actual] frente a [anterior], en puntos básicos (10000 = +100 %); `null` si el
/// anterior es cero (no hay contra qué comparar).
int? variacion(Dinero actual, Dinero anterior) =>
    anterior.esCero ? null : (actual - anterior).centavos * 10000 ~/ anterior.centavos.abs();

/// Cuántas categorías llevan color propio en la dona; el resto va a «Otras».
const categoriasConColor = 6;

/// Color estable de cada categoría: su lugar en el ranking **histórico** de gasto (no en el del
/// periodo filtrado), para que al cambiar de fechas una categoría no cambie de color.
Map<String, int> coloresPorCategoria(List<MontoPor> rankingHistorico) => {
  for (final (i, c) in rankingHistorico.take(categoriasConColor).indexed) c.id: i,
};

/// Porciones de la dona: las categorías con color (de mayor a menor) y el resto sumado en «Otras».
({List<MontoPor> conColor, Dinero otras}) porcionesDona(
  List<MontoPor> porCategoria,
  Map<String, int> colores,
) => (
  conColor: [
    for (final c in porCategoria)
      if (colores.containsKey(c.id)) c,
  ],
  otras: Dinero.suma([
    for (final c in porCategoria)
      if (!colores.containsKey(c.id)) c.monto,
  ]),
);
