import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_checklist.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late RepositorioPagosRecurrentes pagos;
  late RepositorioChecklist checklist;
  late RepositorioMovimientos movimientos;
  late RepositorioMetas metas;
  late String banco;
  late String ahorro;
  var ahora = DateTime(2026, 9, 1, 9);

  final personal = IdsSemilla.libroPersonal;
  final internet = idSemilla(0x1007);
  final septiembre = Periodo(2026, 9);

  setUp(() async {
    ahora = DateTime(2026, 9, 1, 9);
    db = AppDatabase.enMemoria();
    pagos = RepositorioPagosRecurrentes(db, reloj: () => ahora);
    checklist = RepositorioChecklist(db, reloj: () => ahora);
    movimientos = RepositorioMovimientos(db, reloj: () => ahora);
    metas = RepositorioMetas(db, reloj: () => ahora);
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String nombre, TipoCuenta tipo, int saldo) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: Value(nombre),
        tipo: Value(tipo),
        saldoInicial: Value(d(saldo)),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
    banco = await cuenta('Prisma', TipoCuenta.banco, 200000);
    ahorro = await cuenta('Ahorro Minivan', TipoCuenta.ahorro, 30000);
  });
  tearDown(() => db.close());

  Future<String> pagoInternet() async => (await pagos.crear(
    PagosRecurrentesCompanion(
      libroId: Value(personal),
      nombre: const Value('Internet'),
      monto: const Value(Dinero.centavos(3500)),
      cuentaOrigenId: Value(banco),
      categoriaId: Value(internet),
      diaSugerido: const Value(5),
    ),
  )).valorOLanzar;

  Future<ItemChecklist> item(String nombre) async =>
      (await checklist.delMes(personal, septiembre)).firstWhere((i) => i.pago.nombre == nombre);

  test('las ocurrencias del mes no se duplican al reabrir', () async {
    await pagoInternet();
    expect(await checklist.generar(septiembre), 1);
    expect(await checklist.generar(septiembre), 0);
    expect(await checklist.generar(septiembre), 0);
    expect(await checklist.delMes(personal, septiembre), hasLength(1));
    expect(await checklist.generar(Periodo(2026, 10)), 1, reason: 'el mes siguiente tiene la suya');
  });

  test('un pago solo genera ocurrencias desde el mes en que se creó; los archivados no', () async {
    ahora = DateTime(2026, 10, 3);
    final id = await pagoInternet();
    expect(await checklist.generar(septiembre), 0);
    expect(await checklist.generar(Periodo(2026, 10)), 1);
    await pagos.fijarActivo(id, activo: false);
    expect(await checklist.generar(Periodo(2026, 11)), 0);
  });

  test(
    'pagar crea el movimiento prellenado y enlazado; desmarcar lo borra y vuelve a pendiente',
    () async {
      await pagoInternet();
      await checklist.generar(septiembre);
      var i = await item('Internet');
      expect(i.estado, EstadoOcurrencia.pendiente);

      final sugerido = checklist.movimientoSugerido(i, fecha: Fecha(2026, 9, 5));
      expect(
        (sugerido.tipo, sugerido.monto, sugerido.categoriaId, sugerido.nota),
        (TipoMovimiento.gasto, d(3500), internet, 'Internet'),
      );

      // Editable: la persona pagó $36.20 este mes.
      final editado = NuevoMovimiento(
        libroId: sugerido.libroId,
        tipo: sugerido.tipo,
        fecha: sugerido.fecha,
        monto: d(3620),
        cuentaOrigenId: sugerido.cuentaOrigenId,
        categoriaId: sugerido.categoriaId,
        nota: sugerido.nota,
      );
      final movId = (await checklist.pagar(i.ocurrencia.id, editado)).valorOLanzar;
      i = await item('Internet');
      expect((i.estado, i.ocurrencia.movimientoId), (EstadoOcurrencia.pagado, movId));
      final mov = (await movimientos.porId(movId))!;
      expect((mov.monto, mov.ocurrenciaChecklistId), (d(3620), i.ocurrencia.id));
      expect((await checklist.pagar(i.ocurrencia.id, editado)).errorONulo?.codigo, 'ya_pagado');

      await checklist.desmarcar(i.ocurrencia.id);
      i = await item('Internet');
      expect((i.estado, i.ocurrencia.movimientoId), (EstadoOcurrencia.pendiente, null));
      expect(await movimientos.porId(movId), isNull, reason: 'el movimiento se borró');
      expect((await movimientos.saldos())[banco], d(200000));
    },
  );

  test('borrar o restaurar el movimiento desde Movimientos mantiene el ítem coherente', () async {
    await pagoInternet();
    await checklist.generar(septiembre);
    var i = await item('Internet');
    final movId = (await checklist.pagar(
      i.ocurrencia.id,
      checklist.movimientoSugerido(i, fecha: Fecha(2026, 9, 5)),
    )).valorOLanzar;

    await movimientos.eliminar(movId);
    i = await item('Internet');
    expect(i.estado, EstadoOcurrencia.pendiente);

    await movimientos.restaurar(movId);
    i = await item('Internet');
    expect((i.estado, i.ocurrencia.movimientoId), (EstadoOcurrencia.pagado, movId));
  });

  test('restaurar un pago viejo no pisa un pago nuevo del mismo ítem', () async {
    await pagoInternet();
    await checklist.generar(septiembre);
    var i = await item('Internet');
    final viejo = (await checklist.pagar(
      i.ocurrencia.id,
      checklist.movimientoSugerido(i, fecha: Fecha(2026, 9, 5)),
    )).valorOLanzar;
    await checklist.desmarcar(i.ocurrencia.id);
    i = await item('Internet');
    final nuevo = (await checklist.pagar(
      i.ocurrencia.id,
      checklist.movimientoSugerido(i, fecha: Fecha(2026, 9, 6)),
    )).valorOLanzar;
    await movimientos.restaurar(viejo);
    i = await item('Internet');
    expect(i.ocurrencia.movimientoId, nuevo);
  });

  test('omitir un mes y reactivarlo', () async {
    await pagoInternet();
    await checklist.generar(septiembre);
    var i = await item('Internet');
    await checklist.omitir(i.ocurrencia.id);
    expect((await item('Internet')).estado, EstadoOcurrencia.omitido);
    await checklist.reactivar(i.ocurrencia.id);
    i = await item('Internet');
    expect(i.estado, EstadoOcurrencia.pendiente);
    expect(await movimientos.vigentes(), isEmpty);
  });

  test('la meta sube al pagar su ítem', () async {
    final meta = (await metas.crear(
      MetasAhorroCompanion(
        nombre: const Value('Llantas de la minivan'),
        cuentaId: Value(ahorro),
        objetivo: const Value(Dinero.centavos(100000)),
        aporteMensual: const Value(Dinero.centavos(10000)),
      ),
    )).valorOLanzar;
    // Aporte a la meta: la cuenta de destino sale de la meta.
    await pagos.crear(
      PagosRecurrentesCompanion(
        libroId: Value(personal),
        nombre: const Value('Ahorro llantas'),
        monto: const Value(Dinero.centavos(10000)),
        cuentaOrigenId: Value(banco),
        metaAhorroId: Value(meta),
        categoriaId: Value(internet), // se descarta: un ahorro es transferencia
      ),
    );
    await checklist.generar(septiembre);
    final i = await item('Ahorro llantas');
    expect(i.pago.cuentaDestinoId, ahorro);
    expect(i.pago.categoriaId, isNull);

    var saldo = (await movimientos.saldos())[ahorro]!;
    expect(avanceMeta(saldo, d(100000)), 3000); // 30 %

    await checklist.pagar(
      i.ocurrencia.id,
      checklist.movimientoSugerido(i, fecha: Fecha(2026, 9, 5)),
    );
    saldo = (await movimientos.saldos())[ahorro]!;
    expect(saldo, d(40000));
    expect(avanceMeta(saldo, d(100000)), 4000, reason: 'la meta subió al 40 %');
    expect((await movimientos.saldos())[banco], d(190000));
  });

  test('avance de una meta', () {
    expect(avanceMeta(d(50000), null), isNull, reason: 'sin objetivo');
    expect(avanceMeta(d(-100), d(1000)), 0);
    expect(avanceMeta(d(150000), d(100000)), 15000);
  });

  test('validaciones de pagos recurrentes y metas', () async {
    PagosRecurrentesCompanion base({
      String? categoria,
      String? destino,
      int monto = 100,
      int? dia,
    }) => PagosRecurrentesCompanion(
      libroId: Value(personal),
      nombre: const Value('X'),
      monto: Value(d(monto)),
      cuentaOrigenId: Value(banco),
      categoriaId: Value(categoria),
      cuentaDestinoId: Value(destino),
      diaSugerido: Value(dia),
    );
    expect((await pagos.crear(base())).errorONulo?.codigo, 'categoria_invalida');
    expect(
      (await pagos.crear(base(categoria: IdsSemilla.categoriaSueldo))).errorONulo?.codigo,
      'categoria_invalida',
    );
    expect((await pagos.crear(base(destino: banco))).errorONulo?.codigo, 'destino_invalido');
    expect(
      (await pagos.crear(base(categoria: internet, monto: 0))).errorONulo?.codigo,
      'monto_invalido',
    );
    expect(
      (await pagos.crear(base(categoria: internet, dia: 32))).errorONulo?.codigo,
      'dia_invalido',
    );
    expect((await pagos.crear(base(destino: ahorro))).esExito, isTrue);
    expect(
      (await metas.crear(
        MetasAhorroCompanion(nombre: const Value('M'), cuentaId: Value(IdsSemilla.cuentaEfectivo)),
      )).errorONulo?.codigo,
      'cuenta_invalida',
    );
  });

  test('quitar un pago ya pagado lo archiva; si nunca se pagó, se borra', () async {
    final id = await pagoInternet();
    await checklist.generar(septiembre);
    final i = await item('Internet');
    await checklist.pagar(
      i.ocurrencia.id,
      checklist.movimientoSugerido(i, fecha: Fecha(2026, 9, 5)),
    );
    expect(await pagos.quitar(id), Quitado.archivado);
    expect((await pagos.porId(id))!.activo, isFalse);
    final otro = (await pagos.crear(
      PagosRecurrentesCompanion(
        libroId: Value(personal),
        nombre: const Value('Netflix'),
        monto: const Value(Dinero.centavos(1099)),
        cuentaOrigenId: Value(banco),
        categoriaId: Value(idSemilla(0x100D)),
      ),
    )).valorOLanzar;
    expect(await pagos.quitar(otro), Quitado.eliminado);
  });

  test('pendientes a partir del día 5', () {
    expect(mostrarPagosPendientes(Fecha(2026, 9, 4)), isFalse);
    expect(mostrarPagosPendientes(Fecha(2026, 9, 5)), isTrue);
  });
}
