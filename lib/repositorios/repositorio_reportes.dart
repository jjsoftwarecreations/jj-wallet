import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import '../motores/analisis.dart';
import '../motores/cobertura_cuota.dart';
import '../motores/presupuesto.dart';
import '../motores/reportes.dart';
import 'repositorio_ajustes.dart';
import 'repositorio_catalogos.dart';
import 'repositorio_checklist.dart';
import 'repositorio_movimientos.dart';
import 'repositorio_prestamos.dart';
import 'repositorio_presupuestos.dart';

/// Una meta activa con el saldo actual de su cuenta.
typedef MetaConSaldo = ({MetaAhorro meta, Dinero saldo});

/// Un perfil con lo que costó en el mes.
typedef PerfilConCosto = ({Perfil perfil, Dinero costo});

/// Todo lo que muestra el resumen personal de un mes (Hito 11), calculado de una sola vez.
final class ResumenMes {
  const ResumenMes({
    required this.periodo,
    required this.presupuestos,
    required this.gastoTotal,
    required this.porCategoria,
    required this.porMedio,
    required this.checklist,
    required this.metas,
    required this.perfiles,
    required this.categorias,
    required this.cuentas,
  });

  final Periodo periodo;

  /// Categorías con tope vigente en el mes (el mismo cálculo de la pantalla Presupuesto).
  final List<EstadoPresupuesto> presupuestos;

  /// Todos los gastos del mes del libro Personal, tengan tope o no.
  final Dinero gastoTotal;

  /// Gasto del mes por categoría y por medio de pago, de mayor a menor.
  final List<MontoPor> porCategoria;
  final List<MontoPor> porMedio;

  /// Pagos del mes del libro Personal.
  final List<ItemChecklist> checklist;
  final List<MetaConSaldo> metas;

  /// Perfiles activos (y los archivados que tuvieron gastos en el mes), de ambos libros.
  final List<PerfilConCosto> perfiles;

  /// Para mostrar nombres e iconos, por id.
  final Map<String, Categoria> categorias;
  final Map<String, Cuenta> cuentas;

  Dinero get presupuestado => Dinero.suma(presupuestos.map((e) => e.presupuesto));

  /// Lo gastado en las categorías que tienen tope.
  Dinero get gastadoConTope => Dinero.suma(presupuestos.map((e) => e.gastado));

  /// Presupuesto − gastado; negativo si el mes se pasó.
  Dinero get disponible => presupuestado - gastadoConTope;

  /// Gastos del mes en categorías sin tope.
  Dinero get gastoSinTope => gastoTotal - gastadoConTope;

  int get pagados => checklist.where((i) => i.estado == EstadoOcurrencia.pagado).length;

  /// Ítems que cuentan en el avance: lo omitido no se paga este mes.
  int get porPagarEnTotal => checklist.where((i) => i.estado != EstadoOcurrencia.omitido).length;
}

/// Costos de los perfiles en un mes y en su año (5.8).
final class ReportePerfiles {
  const ReportePerfiles({required this.periodo, required this.perfiles, required this.categorias});

  final Periodo periodo;
  final List<({Perfil perfil, CostoPerfil costo})> perfiles;

  /// Categorías de ambos libros, por id, para el desglose.
  final Map<String, Categoria> categorias;
}

/// Consultas de los paneles (Hito 11). Solo lee: nunca escribe en la base.
class RepositorioReportes {
  RepositorioReportes(this.db, {DateTime Function()? reloj}) : reloj = reloj ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() reloj;

  Periodo get _actual => Fecha.desdeDateTime(reloj()).periodo;

  static MovimientoReporte _paraReporte(Movimiento m) => MovimientoReporte(
    tipo: m.tipo,
    fecha: m.fecha,
    monto: m.monto,
    categoriaId: m.categoriaId,
    cuentaOrigenId: m.cuentaOrigenId,
    cuentaDestinoId: m.cuentaDestinoId,
    perfilId: m.perfilId,
    personaId: m.personaId,
    id: m.id,
    nota: m.nota,
  );

  Future<List<Movimiento>> _entre(Fecha desde, Fecha hasta, {bool soloGastosConPerfil = false}) {
    final consulta = db.select(db.movimientos)
      ..where((m) => m.eliminadoEn.isNull() & m.fecha.isBetweenValues(desde.iso, hasta.iso));
    if (soloGastosConPerfil) {
      consulta.where((m) => m.tipo.equals(TipoMovimiento.gasto.codigo) & m.perfilId.isNotNull());
    }
    return consulta.get();
  }

  /// Resumen personal de [periodo]: disponible del presupuesto, gasto por categoría y por medio
  /// de pago, avance del checklist, metas y costo de cada perfil.
  Future<ResumenMes> resumenDelMes(Periodo periodo) async {
    final personal = IdsSemilla.libroPersonal;
    final delMes = await _entre(periodo.primerDia, periodo.ultimoDia);
    final todos = [for (final m in delMes) _paraReporte(m)];
    final personales = [
      for (final m in delMes)
        if (m.libroId == personal) _paraReporte(m),
    ];

    final presupuestos = evaluarPresupuestos(
      topes: await RepositorioPresupuestos(db).topesDelLibro(personal),
      periodo: periodo,
      movimientos: [
        for (final m in personales)
          GastoPresupuesto(
            tipo: m.tipo,
            fecha: m.fecha,
            monto: m.monto,
            categoriaId: m.categoriaId,
          ),
      ],
    );

    final metas = (await RepositorioMetas(db).todas()).where((m) => m.activa).toList();
    final saldos = metas.isEmpty
        ? const <String, Dinero>{}
        : await RepositorioMovimientos(db).saldos();

    final costoPorPerfil = gastoAgrupado(todos, periodo, (m) => m.perfilId);
    final perfiles = [
      for (final p in await RepositorioPerfiles(db).todos())
        if (p.activo || costoPorPerfil.containsKey(p.id))
          (perfil: p, costo: costoPorPerfil[p.id] ?? Dinero.cero),
    ];

    return ResumenMes(
      periodo: periodo,
      presupuestos: presupuestos,
      gastoTotal: gastoTotal(personales, periodo),
      porCategoria: ordenadoPorMonto(gastoPorCategoria(personales, periodo)),
      porMedio: ordenadoPorMonto(gastoPorMedio(personales, periodo)),
      checklist: await RepositorioChecklist(db).delMes(personal, periodo),
      metas: [for (final m in metas) (meta: m, saldo: saldos[m.cuentaId] ?? Dinero.cero)],
      perfiles: perfiles,
      categorias: {
        for (final c in await RepositorioCategorias(db).delLibro(personal, incluirArchivadas: true))
          c.id: c,
      },
      cuentas: {
        for (final c in await (db.select(db.cuentas)..where((c) => c.eliminadoEn.isNull())).get())
          c.id: c,
      },
    );
  }

  /// Se recalcula cada vez que cambia algo de lo que muestra.
  Stream<ResumenMes> observarResumenDelMes(Periodo periodo) => db
      .cambiosEn({
        db.movimientos,
        db.cuentas,
        db.categorias,
        db.presupuestos,
        db.pagosRecurrentes,
        db.ocurrenciasChecklist,
        db.metasAhorro,
        db.perfiles,
      })
      .asyncMap((_) => resumenDelMes(periodo));

  /// Costo de cada perfil en [periodo] y en su año, con promedio mensual y desglose por
  /// categoría. Cuentan los gastos de ambos libros. Aparecen los perfiles activos y los archivados
  /// que tuvieron gastos ese año.
  Future<ReportePerfiles> costosDePerfiles(Periodo periodo) async {
    final gastos = await _entre(
      Periodo(periodo.anio, 1).primerDia,
      Periodo(periodo.anio, 12).ultimoDia,
      soloGastosConPerfil: true,
    );
    final arranque = Periodo.parsear(
      await RepositorioAjustes(db).leer(ClavesAjuste.mesArranque) ?? '',
    ).valorONulo;
    final perfiles = await RepositorioPerfiles(db).todos();
    final costos = costosPorPerfil(
      movimientos: [for (final m in gastos) _paraReporte(m)],
      perfiles: [for (final p in perfiles) p.id],
      periodo: periodo,
      actual: _actual,
      arranque: arranque,
    );
    return ReportePerfiles(
      periodo: periodo,
      perfiles: [
        for (final p in perfiles)
          if (p.activo || costos[p.id]!.delAnio.esPositivo) (perfil: p, costo: costos[p.id]!),
      ],
      categorias: {
        for (final c in await (db.select(
          db.categorias,
        )..where((c) => c.eliminadoEn.isNull())).get())
          c.id: c,
      },
    );
  }

  Stream<ReportePerfiles> observarCostosDePerfiles(Periodo periodo) => db
      .cambiosEn({db.movimientos, db.perfiles, db.categorias, db.ajustes})
      .asyncMap((_) => costosDePerfiles(periodo));

  /// Resumen del negocio en [periodo] (Hito 15): resultado del mes, historial de 12 meses,
  /// préstamos con su próxima cuota y cobertura, y aportes acumulados.
  Future<ResumenNegocio> resumenNegocio(Periodo periodo) async {
    final negocio = IdsSemilla.libroNegocio;
    final desde = periodo.sumarMeses(-11).primerDia;
    final movimientos =
        await (db.select(db.movimientos)..where(
              (m) =>
                  m.eliminadoEn.isNull() &
                  m.libroId.equals(negocio) &
                  m.fecha.isBetweenValues(desde.iso, periodo.ultimoDia.iso),
            ))
            .get();
    final historial = historialNegocio(
      [for (final m in movimientos) _paraReporte(m)],
      hasta: periodo,
      categoriaIntereses: IdsSemilla.categoriaInteresesPrestamo,
    );

    final repoPrestamos = RepositorioPrestamos(db);
    final lista = await repoPrestamos.todos();
    final saldos = lista.isEmpty
        ? const <String, Dinero>{}
        : await RepositorioMovimientos(db).saldos();
    final hoy = Fecha.desdeDateTime(reloj());
    final prestamos = <PrestamoEnResumen>[];
    for (final p in lista) {
      final datos = await repoPrestamos.completo(p.id);
      if (datos == null) {
        continue;
      }
      final proxima = datos.proximaPorPagar;
      final saldo = saldos[p.cuentaPagoId] ?? Dinero.cero;
      prestamos.add(
        PrestamoEnResumen(
          datos: datos,
          saldoCuenta: saldo,
          cobertura: proxima == null
              ? null
              : CoberturaCuota(
                  vencimiento: proxima.fechaVencimiento,
                  diasFaltan: hoy.diasHasta(proxima.fechaVencimiento),
                  totalCuota: proxima.total,
                  saldoCuenta: saldo,
                ),
        ),
      );
    }
    return ResumenNegocio(
      mes: historial.last,
      historial: historial,
      prestamos: prestamos,
      aportes: await aportes(),
    );
  }

  Stream<ResumenNegocio> observarResumenNegocio(Periodo periodo) => db
      .cambiosEn({db.movimientos, db.cuentas, db.prestamos, db.cuotasPrestamo, db.personas})
      .asyncMap((_) => resumenNegocio(periodo));

  /// Tablero de análisis (Hito 18): el rango del filtro y su periodo de comparación, con los
  /// colores de las categorías según su gasto histórico en los libros elegidos.
  Future<TableroAnalisis> tablero(FiltroAnalisis f) async {
    final libros = f.libros.ids;
    final anterior = f.comparacion;
    final desde = anterior.desde.esAntesDe(f.rango.desde) ? anterior.desde : f.rango.desde;
    final hasta = anterior.hasta.esDespuesDe(f.rango.hasta) ? anterior.hasta : f.rango.hasta;
    final movimientos =
        await (db.select(db.movimientos)..where(
              (m) =>
                  m.eliminadoEn.isNull() &
                  m.libroId.isIn(libros) &
                  m.fecha.isBetweenValues(desde.iso, hasta.iso),
            ))
            .get();
    final reporte = [for (final m in movimientos) _paraReporte(m)];
    Analisis analisisDe(RangoFechas rango) =>
        analizar(reporte, rango, categoriaId: f.categoriaId, cuentaId: f.cuentaId);

    final gasto = db.movimientos.monto.sum();
    final historico =
        await (db.selectOnly(db.movimientos)
              ..addColumns([db.movimientos.categoriaId, gasto])
              ..where(
                db.movimientos.eliminadoEn.isNull() &
                    db.movimientos.tipo.equals(TipoMovimiento.gasto.codigo) &
                    db.movimientos.libroId.isIn(libros) &
                    db.movimientos.categoriaId.isNotNull(),
              )
              ..groupBy([db.movimientos.categoriaId]))
            .get();
    final ranking = ordenadoPorMonto({
      for (final fila in historico)
        fila.read(db.movimientos.categoriaId)!: Dinero.centavos(fila.read(gasto) ?? 0),
    });

    return TableroAnalisis(
      filtro: f,
      actual: analisisDe(f.rango),
      anterior: analisisDe(anterior),
      colores: coloresPorCategoria(ranking),
      categorias: {
        for (final c in await (db.select(
          db.categorias,
        )..where((c) => c.eliminadoEn.isNull())).get())
          c.id: c,
      },
      cuentas: {
        for (final c in await (db.select(db.cuentas)..where((c) => c.eliminadoEn.isNull())).get())
          c.id: c,
      },
      perfiles: {for (final p in await RepositorioPerfiles(db).todos()) p.id: p},
    );
  }

  Stream<TableroAnalisis> observarTablero(FiltroAnalisis f) => db
      .cambiosEn({db.movimientos, db.categorias, db.cuentas, db.perfiles})
      .asyncMap((_) => tablero(f));

  Future<ResumenAportes> aportes() async {
    final historial =
        await (db.select(db.movimientos)
              ..where(
                (m) =>
                    m.eliminadoEn.isNull() &
                    m.tipo.isIn([TipoMovimiento.aporte.codigo, TipoMovimiento.retiro.codigo]),
              )
              ..orderBy([(m) => OrderingTerm.desc(m.fecha), (m) => OrderingTerm.desc(m.creadoEn)]))
            .get();
    return ResumenAportes(
      porPersona: aportesPorPersona([for (final m in historial) _paraReporte(m)]),
      historial: historial,
    );
  }

  Stream<ResumenAportes> observarAportes() =>
      db.cambiosEn({db.movimientos, db.personas}).asyncMap((_) => aportes());
}

/// Aportes y retiros del negocio (Hito 14): acumulados por persona y el historial.
final class ResumenAportes {
  const ResumenAportes({required this.porPersona, required this.historial});

  final Map<String, AportesPersona> porPersona;

  /// Del más reciente al más antiguo.
  final List<Movimiento> historial;

  Dinero get aportes => Dinero.suma(porPersona.values.map((p) => p.aportes));
  Dinero get retiros => Dinero.suma(porPersona.values.map((p) => p.retiros));

  /// Aportes − retiros de todos.
  Dinero get neto => aportes - retiros;
}

/// Un préstamo en el resumen del negocio: su estado, el saldo de la cuenta de pago y si alcanza
/// para la próxima cuota (`null` si ya está pagado).
final class PrestamoEnResumen {
  const PrestamoEnResumen({required this.datos, required this.saldoCuenta, this.cobertura});

  final PrestamoCompleto datos;
  final Dinero saldoCuenta;
  final CoberturaCuota? cobertura;
}

/// Todo lo que muestra el resumen del negocio (Hito 15).
final class ResumenNegocio {
  const ResumenNegocio({
    required this.mes,
    required this.historial,
    required this.prestamos,
    required this.aportes,
  });

  /// El mes elegido (también es el último del historial).
  final ResultadoMes mes;

  /// Los 12 meses que terminan en el elegido, del más antiguo al más reciente.
  final List<ResultadoMes> historial;
  final List<PrestamoEnResumen> prestamos;
  final ResumenAportes aportes;
}

/// Qué libros mira el tablero de análisis.
enum LibrosAnalisis {
  personal('Personal'),
  negocio('Casa Mirador'),
  ambos('Ambos');

  const LibrosAnalisis(this.etiqueta);

  final String etiqueta;

  List<String> get ids => switch (this) {
    personal => [IdsSemilla.libroPersonal],
    negocio => [IdsSemilla.libroNegocio],
    ambos => [IdsSemilla.libroPersonal, IdsSemilla.libroNegocio],
  };

  /// Con el negocio aparecen el capital del préstamo y el flujo de caja.
  bool get incluyeNegocio => this != personal;
}

/// Filtro del tablero: libros, fechas, el periodo con el que se compara y, si se tocó un gráfico,
/// una categoría o una cuenta.
final class FiltroAnalisis {
  /// Sin [comparacion], se compara con el periodo anterior del mismo largo.
  FiltroAnalisis({
    required this.libros,
    required this.rango,
    RangoFechas? comparacion,
    this.categoriaId,
    this.cuentaId,
  }) : comparacion = comparacion ?? rango.anterior;

  final LibrosAnalisis libros;
  final RangoFechas rango;
  final RangoFechas comparacion;
  final String? categoriaId;
  final String? cuentaId;

  FiltroAnalisis copiar({
    LibrosAnalisis? libros,
    String? Function()? categoriaId,
    String? Function()? cuentaId,
  }) => FiltroAnalisis(
    libros: libros ?? this.libros,
    rango: rango,
    comparacion: comparacion,
    categoriaId: categoriaId == null ? this.categoriaId : categoriaId(),
    cuentaId: cuentaId == null ? this.cuentaId : cuentaId(),
  );

  @override
  bool operator ==(Object other) =>
      other is FiltroAnalisis &&
      other.libros == libros &&
      other.rango == rango &&
      other.comparacion == comparacion &&
      other.categoriaId == categoriaId &&
      other.cuentaId == cuentaId;

  @override
  int get hashCode => Object.hash(libros, rango, comparacion, categoriaId, cuentaId);
}

/// Lo que muestra el tablero: el análisis del rango, el del periodo anterior (para las
/// variaciones), el color de cada categoría y los nombres.
final class TableroAnalisis {
  const TableroAnalisis({
    required this.filtro,
    required this.actual,
    required this.anterior,
    required this.colores,
    required this.categorias,
    required this.cuentas,
    required this.perfiles,
  });

  final FiltroAnalisis filtro;
  final Analisis actual;
  final Analisis anterior;

  /// Categoría → lugar en la paleta (solo las de más gasto histórico; el resto va a «Otras»).
  final Map<String, int> colores;
  final Map<String, Categoria> categorias;
  final Map<String, Cuenta> cuentas;
  final Map<String, Perfil> perfiles;
}
