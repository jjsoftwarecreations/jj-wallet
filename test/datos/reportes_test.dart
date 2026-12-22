import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_checklist.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

import 'movimientos_de_prueba.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// Los totales del resumen y del reporte de perfiles se comparan con consultas SQL escritas aparte,
/// sin pasar por los motores ni por los repositorios (definición de terminado del Hito 11).
void main() {
  late AppDatabase db;
  late CuentasDePrueba cuentas;
  late RepositorioReportes reportes;
  final septiembre = Periodo(2026, 9);
  final personal = IdsSemilla.libroPersonal;
  final ahora = DateTime(2026, 9, 15, 10);
  final bolita = perfilesSemilla[1];

  Future<Map<String, Dinero>> agrupado(String sql, [List<String> args = const []]) async => {
    for (final fila
        in await db
            .customSelect(sql, variables: [for (final a in args) Variable.withString(a)])
            .get())
      fila.read<String>('k'): d(fila.read<int>('v')),
  };

  Future<int> numero(String sql, [List<String> args = const []]) async =>
      (await db
              .customSelect(sql, variables: [for (final a in args) Variable.withString(a)])
              .getSingle())
          .read<int>('v');

  const gastosVigentes = "eliminado_en IS NULL AND tipo = 'gasto'";
  final desde = septiembre.primerDia.iso;
  final hasta = septiembre.ultimoDia.iso;

  setUpAll(() async {
    db = AppDatabase.enMemoria();
    reportes = RepositorioReportes(db, reloj: () => ahora);
    cuentas = await crearCuentasDePrueba(db, Fecha(2026, 6, 1));
    await sembrarMovimientos(db, cuentas, cantidad: 1500, desde: Periodo(2026, 6), meses: 6);

    final presupuestos = RepositorioPresupuestos(db);
    final gasolina = gastosPersonal[0];
    final restaurantes = gastosPersonal[2];
    final ropa = gastosPersonal[13];
    await presupuestos.fijar(gasolina, Periodo(2026, 6), d(20000));
    await presupuestos.fijar(gasolina, septiembre, d(30000));
    await presupuestos.fijar(restaurantes, Periodo(2026, 7), d(15000));
    await presupuestos.fijar(ropa, Periodo(2026, 8), d(10000));
    await presupuestos.fijar(ropa, septiembre, Dinero.cero); // sin tope desde septiembre
    await presupuestos.fijar(gastosNegocio[0], Periodo(2026, 6), d(99900)); // otro libro

    final metas = RepositorioMetas(db, reloj: () => ahora);
    final llantas = (await metas.crear(
      MetasAhorroCompanion(
        nombre: const Value('Llantas'),
        cuentaId: Value(cuentas.ahorro),
        objetivo: const Value(Dinero.centavos(900000)),
      ),
    )).valorOLanzar;
    await metas.crear(
      MetasAhorroCompanion(nombre: const Value('Colchón'), cuentaId: Value(cuentas.banco)),
    );
    final vieja = (await metas.crear(
      MetasAhorroCompanion(nombre: const Value('Vieja'), cuentaId: Value(cuentas.banco)),
    )).valorOLanzar;
    await metas.fijarActiva(vieja, activa: false);

    final pagos = RepositorioPagosRecurrentes(db, reloj: () => DateTime(2026, 6, 1));
    Future<void> pago(
      String nombre,
      String libro,
      String origen, {
      String? categoria,
      String? meta,
    }) => pagos.crear(
      PagosRecurrentesCompanion(
        libroId: Value(libro),
        nombre: Value(nombre),
        monto: const Value(Dinero.centavos(3500)),
        cuentaOrigenId: Value(origen),
        categoriaId: Value(categoria),
        metaAhorroId: Value(meta),
      ),
    );
    await pago('Internet', personal, cuentas.banco, categoria: gastosPersonal[6]);
    await pago('Netflix', personal, cuentas.banco, categoria: gastosPersonal[12]);
    await pago('Ahorro llantas', personal, cuentas.banco, meta: llantas);
    await pago(
      'Luz Mirador',
      IdsSemilla.libroNegocio,
      cuentas.cuentaCasa,
      categoria: gastosNegocio[0],
    );
    final checklist = RepositorioChecklist(db, reloj: () => ahora);
    await checklist.generar(septiembre);
    final items = await checklist.delMes(personal, septiembre);
    final internet = items.firstWhere((i) => i.pago.nombre == 'Internet');
    await checklist.pagar(
      internet.ocurrencia.id,
      checklist.movimientoSugerido(internet, fecha: Fecha(2026, 9, 5)),
    );
    await checklist.omitir(items.firstWhere((i) => i.pago.nombre == 'Netflix').ocurrencia.id);

    final perfiles = RepositorioPerfiles(db);
    await perfiles.fijarActivo(bolita, activo: false); // archivado, pero con gastos
    await perfiles.crear(
      const PerfilesCompanion(nombre: Value('Pelusa'), tipo: Value(TipoPerfil.mascota)),
    );
    await RepositorioAjustes(db).guardar(ClavesAjuste.mesArranque, '2026-07');
  });
  tearDownAll(() => db.close());

  test('el gasto del mes, por categoría y por medio de pago coincide con SQL', () async {
    final resumen = await reportes.resumenDelMes(septiembre);
    final porCategoria = await agrupado(
      'SELECT categoria_id AS k, SUM(monto) AS v FROM movimientos '
      'WHERE $gastosVigentes AND libro_id = ? AND fecha BETWEEN ? AND ? GROUP BY categoria_id',
      [personal, desde, hasta],
    );
    final porMedio = await agrupado(
      'SELECT cuenta_origen_id AS k, SUM(monto) AS v FROM movimientos '
      'WHERE $gastosVigentes AND libro_id = ? AND fecha BETWEEN ? AND ? GROUP BY cuenta_origen_id',
      [personal, desde, hasta],
    );
    final total = await numero(
      'SELECT COALESCE(SUM(monto), 0) AS v FROM movimientos '
      'WHERE $gastosVigentes AND libro_id = ? AND fecha BETWEEN ? AND ?',
      [personal, desde, hasta],
    );

    expect(porCategoria.length, greaterThan(10), reason: 'la prueba necesita datos variados');
    expect(resumen.gastoTotal, d(total));
    expect({for (final c in resumen.porCategoria) c.id: c.monto}, porCategoria);
    expect({for (final c in resumen.porMedio) c.id: c.monto}, porMedio);
    expect(porMedio.keys, containsAll([cuentas.banco, cuentas.ahorro, IdsSemilla.cuentaEfectivo]));
    final montos = [for (final c in resumen.porCategoria) c.monto.centavos];
    expect(montos, [...montos]..sort((a, b) => b - a), reason: 'de mayor a menor');
  });

  test('el disponible del presupuesto coincide con SQL', () async {
    final resumen = await reportes.resumenDelMes(septiembre);
    // Tope vigente: el de inicio más reciente no posterior al mes; uno de $0 quita el tope.
    const topesVigentes =
        'SELECT p.categoria_id AS categoria, p.monto AS monto FROM presupuestos p '
        'JOIN categorias c ON c.id = p.categoria_id '
        'WHERE p.eliminado_en IS NULL AND c.libro_id = ?1 AND p.monto > 0 AND p.desde_periodo = ('
        '  SELECT MAX(q.desde_periodo) FROM presupuestos q WHERE q.eliminado_en IS NULL '
        '  AND q.categoria_id = p.categoria_id AND q.desde_periodo <= ?2)';
    final presupuestado = await numero(
      'SELECT COALESCE(SUM(monto), 0) AS v FROM ($topesVigentes)',
      [personal, septiembre.iso],
    );
    final gastado = await numero(
      'SELECT COALESCE(SUM(m.monto), 0) AS v FROM movimientos m '
      'WHERE m.eliminado_en IS NULL AND m.tipo = \'gasto\' AND m.libro_id = ?1 '
      'AND m.fecha BETWEEN ?3 AND ?4 '
      'AND m.categoria_id IN (SELECT categoria FROM ($topesVigentes))',
      [personal, septiembre.iso, desde, hasta],
    );

    expect(presupuestado, 45000, reason: r'gasolina $300 + restaurantes $150; ropa quedó sin tope');
    expect(resumen.presupuestado, d(presupuestado));
    expect(resumen.gastadoConTope, d(gastado));
    expect(resumen.disponible, d(presupuestado - gastado));
    expect(resumen.gastoSinTope, resumen.gastoTotal - d(gastado));
  });

  test('el avance del checklist coincide con SQL', () async {
    final resumen = await reportes.resumenDelMes(septiembre);
    Future<int> contar(String condicion) => numero(
      'SELECT COUNT(*) AS v FROM ocurrencias_checklist o '
      'JOIN pagos_recurrentes p ON p.id = o.pago_recurrente_id '
      'WHERE o.eliminado_en IS NULL AND o.periodo = ? AND p.libro_id = ? AND $condicion',
      [septiembre.iso, personal],
    );
    expect(resumen.pagados, await contar("o.estado = 'pagado'"));
    expect(resumen.porPagarEnTotal, await contar("o.estado <> 'omitido'"));
    expect(
      (resumen.pagados, resumen.porPagarEnTotal),
      (1, 2),
      reason: 'Luz Mirador es del negocio',
    );
  });

  test('el saldo de cada meta coincide con SQL', () async {
    final resumen = await reportes.resumenDelMes(septiembre);
    Future<int> saldo(String cuentaId) => numero(
      'SELECT c.saldo_inicial '
      '+ COALESCE((SELECT SUM(m.monto) FROM movimientos m WHERE m.eliminado_en IS NULL '
      '  AND m.cuenta_destino_id = c.id AND m.fecha >= c.fecha_saldo_inicial), 0) '
      '- COALESCE((SELECT SUM(m.monto) FROM movimientos m WHERE m.eliminado_en IS NULL '
      '  AND m.cuenta_origen_id = c.id AND m.fecha >= c.fecha_saldo_inicial), 0) AS v '
      'FROM cuentas c WHERE c.id = ?',
      [cuentaId],
    );
    expect([for (final m in resumen.metas) m.meta.nombre], ['Colchón', 'Llantas']);
    for (final m in resumen.metas) {
      expect(m.saldo, d(await saldo(m.meta.cuentaId)), reason: m.meta.nombre);
    }
  });

  test('el costo del mes de cada perfil coincide con SQL (ambos libros)', () async {
    final resumen = await reportes.resumenDelMes(septiembre);
    final porPerfil = await agrupado(
      'SELECT perfil_id AS k, SUM(monto) AS v FROM movimientos '
      'WHERE $gastosVigentes AND perfil_id IS NOT NULL AND fecha BETWEEN ? AND ? GROUP BY perfil_id',
      [desde, hasta],
    );
    expect(porPerfil.keys, containsAll(perfilesSemilla));
    expect({
      for (final p in resumen.perfiles)
        if (p.costo.esPositivo) p.perfil.id: p.costo,
    }, porPerfil);
    expect(
      [for (final p in resumen.perfiles) p.perfil.nombre],
      ['Bolita', 'Luna', 'Minivan Familiar', 'Pelusa'],
      reason: 'Bolita sigue por tener gastos; Pelusa aparece en cero',
    );
  });

  test('los costos del año por perfil y por categoría coinciden con SQL', () async {
    final reporte = await reportes.costosDePerfiles(septiembre);
    final delAnio = await agrupado(
      'SELECT perfil_id AS k, SUM(monto) AS v FROM movimientos '
      "WHERE $gastosVigentes AND fecha BETWEEN '2026-01-01' AND '2026-12-31' "
      'AND perfil_id IS NOT NULL GROUP BY perfil_id',
    );
    final delMes = await agrupado(
      'SELECT perfil_id AS k, SUM(monto) AS v FROM movimientos '
      'WHERE $gastosVigentes AND fecha BETWEEN ? AND ? AND perfil_id IS NOT NULL '
      'GROUP BY perfil_id',
      [desde, hasta],
    );
    for (final (:perfil, :costo) in reporte.perfiles) {
      expect(costo.delAnio, delAnio[perfil.id] ?? Dinero.cero, reason: perfil.nombre);
      expect(costo.delMes, delMes[perfil.id] ?? Dinero.cero, reason: perfil.nombre);
      final porCategoria = await agrupado(
        'SELECT categoria_id AS k, SUM(monto) AS v FROM movimientos '
        "WHERE $gastosVigentes AND fecha BETWEEN '2026-01-01' AND '2026-12-31' "
        'AND perfil_id = ? GROUP BY categoria_id',
        [perfil.id],
      );
      expect(costo.anioPorCategoria, porCategoria, reason: perfil.nombre);
    }
    final luna = reporte.perfiles.firstWhere((p) => p.perfil.id == perfilesSemilla[0]).costo;
    expect(luna.meses, 4, reason: 'arranque en julio, pero hay gastos desde junio: jun–sep');
    expect(luna.promedioMensual, luna.delAnio.porFraccion(1, 4));
  });

  test('el resumen y el reporte se recalculan al registrar un gasto', () async {
    final resumenes = reportes.observarResumenDelMes(septiembre);
    final antes = await resumenes.first;
    await db
        .into(db.movimientos)
        .insert(
          MovimientosCompanion.insert(
            id: 'extra',
            creadoEn: 0,
            actualizadoEn: 0,
            dispositivoId: 'prueba',
            libroId: personal,
            tipo: TipoMovimiento.gasto,
            fecha: Fecha(2026, 9, 20),
            monto: d(1234),
            categoriaId: Value(gastosPersonal[0]),
            cuentaOrigenId: Value(cuentas.banco),
            perfilId: Value(perfilesSemilla[2]),
          ),
        );
    expect((await resumenes.first).gastoTotal, antes.gastoTotal + d(1234));
    final perfiles = await reportes.observarCostosDePerfiles(septiembre).first;
    expect(perfiles.categorias, contains(gastosNegocio[0]), reason: 'categorías de ambos libros');
  });
}
