import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';
import 'package:jj_wallet/repositorios/repositorio_tarjetas.dart';

Dinero d(int unidades) => Dinero.unidades(unidades);

void main() {
  late AppDatabase db;
  late RepositorioTarjetas tarjetas;
  late RepositorioMovimientos movimientos;
  late String visa;
  late String prisma;
  final personal = IdsSemilla.libroPersonal;
  final ropa = idSemilla(0x100E);
  final interesesTarjeta = IdsSemilla.categoriaInteresesTarjeta;
  final octubre = Periodo(2026, 10);

  setUp(() async {
    db = AppDatabase.enMemoria();
    tarjetas = RepositorioTarjetas(db);
    movimientos = RepositorioMovimientos(db);
    final cuentas = RepositorioCuentas(db);
    visa = (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: const Value('Visa'),
        tipo: const Value(TipoCuenta.tarjetaCredito),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
        diaCorte: const Value(20),
        diaPago: const Value(5),
      ),
    )).valorOLanzar;
    prisma = (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(d(2000)),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
  });
  tearDown(() => db.close());

  NuevoMovimiento compra(int monto, Fecha fecha, {String? cuenta, String? categoria}) =>
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.gasto,
        fecha: fecha,
        monto: d(monto),
        cuentaOrigenId: cuenta ?? visa,
        categoriaId: categoria ?? ropa,
      );

  Future<String> diferir(int monto, int cuotas, int tasaPpm, {Fecha? fecha}) async =>
      (await tarjetas.registrarCompraDiferida(
        compra(monto, fecha ?? Fecha(2026, 10, 10)),
        cuotas: cuotas,
        tasaAnual: Tasa.ppm(tasaPpm),
      )).valorOLanzar;

  Future<List<Movimiento>> intereses() =>
      (movimientos.consultarVigentes()
            ..where((m) => m.categoriaId.equals(interesesTarjeta))
            ..orderBy([(m) => OrderingTerm(expression: m.fecha)]))
          .get();

  test(
    r'fixture 10.3: $600 a 6 meses al 0 %: 6 cuotas de $100 desde octubre y el gasto completo en '
    'el presupuesto de octubre',
    () async {
      await RepositorioPresupuestos(db).fijar(ropa, octubre, d(1000));
      final id = await diferir(600, 6, 0);

      final gasto = (await movimientos.porId(id))!;
      expect((gasto.monto, gasto.fecha), (d(600), Fecha(2026, 10, 10)));
      expect(gasto.compraDiferidaId, isNotNull);
      final estado = await RepositorioPresupuestos(db).estado(personal, octubre);
      expect(estado.single.gastado, d(600), reason: 'cuenta completo en octubre');
      expect((await movimientos.saldos())[visa], d(-600), reason: 'la deuda es la compra completa');

      final diferida = (await tarjetas.comprasDiferidas(visa)).single;
      expect(diferida.compra.primerCiclo, octubre);
      expect(diferida.cuotas.map((c) => (c.ciclo, c.capital, c.interes)), [
        for (var i = 0; i < 6; i++) (octubre.sumarMeses(i), d(100), Dinero.cero),
      ]);
      expect((diferida.cobradas, diferida.capitalPendiente), (0, d(600)));
    },
  );

  test(r'fixture 10.3: $600 a 3 meses al 12 %: capital $200 e intereses $6, $4 y $2 como gasto '
      '«Intereses de tarjeta» al cortar cada ciclo', () async {
    await diferir(600, 3, 120000);
    final cuotas = (await tarjetas.comprasDiferidas(visa)).single.cuotas;
    expect(cuotas.map((c) => (c.capital, c.interes)), [
      (d(200), d(6)),
      (d(200), d(4)),
      (d(200), d(2)),
    ]);

    expect(await tarjetas.cobrarCuotasVencidas(Fecha(2026, 10, 19)), 0, reason: 'aún no corta');
    expect(await tarjetas.cobrarCuotasVencidas(Fecha(2026, 10, 20)), 1);
    expect(await tarjetas.cobrarCuotasVencidas(Fecha(2026, 10, 20)), 0, reason: 'idempotente');
    expect(await tarjetas.cobrarCuotasVencidas(Fecha(2027, 1, 1)), 2);

    final cargos = await intereses();
    expect(cargos.map((m) => (m.fecha, m.monto, m.cuentaOrigenId, m.tipo)), [
      (Fecha(2026, 10, 20), d(6), visa, TipoMovimiento.gasto),
      (Fecha(2026, 11, 20), d(4), visa, TipoMovimiento.gasto),
      (Fecha(2026, 12, 20), d(2), visa, TipoMovimiento.gasto),
    ]);
    expect(cargos.first.nota, 'Intereses de la cuota 1 de 3');
    final diferida = (await tarjetas.comprasDiferidas(visa)).single;
    expect((diferida.cobradas, diferida.capitalPendiente), (3, Dinero.cero));
    expect((await movimientos.saldos())[visa], d(-612), reason: 'compra + intereses cobrados');
  });

  test('estado de cuenta: compras corrientes + cuotas + intereses − pagos', () async {
    await diferir(600, 6, 0);
    await diferir(600, 3, 120000);
    await movimientos.registrar(compra(50, Fecha(2026, 9, 25))); // ciclo de octubre
    await movimientos.registrar(compra(30, Fecha(2026, 10, 20))); // el día del corte
    await movimientos.registrar(compra(99, Fecha(2026, 10, 21))); // ciclo de noviembre
    await tarjetas.cobrarCuotasVencidas(Fecha(2026, 10, 25)); // interés de $6 al 20/10
    Future<void> pagar(int monto, Fecha fecha) => movimientos.registrar(
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.transferencia,
        fecha: fecha,
        monto: d(monto),
        cuentaOrigenId: prisma,
        cuentaDestinoId: visa,
      ),
    );
    await pagar(100, Fecha(2026, 10, 25));

    final detalle = (await tarjetas.estadoDelCiclo(visa, octubre))!;
    final e = detalle.estado;
    expect((e.corte, e.pago), (Fecha(2026, 10, 20), Fecha(2026, 11, 5)));
    expect((e.consumos, e.cuotasDiferidas, e.intereses, e.pagos), (d(80), d(300), d(6), d(100)));
    expect(e.porPagar, d(286));
    expect(detalle.consumos.map((m) => m.monto), [d(50), d(30)]);
    expect(detalle.cuotas, hasLength(2));
    expect(detalle.pagos.single.monto, d(100));

    final noviembre = (await tarjetas.estadoDelCiclo(visa, octubre.siguiente))!.estado;
    expect(
      (noviembre.consumos, noviembre.cuotasDiferidas, noviembre.intereses),
      (d(99), d(300), d(4)),
    );
    expect(await tarjetas.estadoDelCiclo(prisma, octubre), isNull, reason: 'no es tarjeta');
  });

  test('avisos de pago: 5 días antes, vencido y ya pagado', () async {
    await diferir(600, 6, 0);
    expect(await tarjetas.avisosDePago(Fecha(2026, 10, 30)), isEmpty, reason: '6 días antes');
    final aviso = (await tarjetas.avisosDePago(Fecha(2026, 10, 31))).single;
    expect((aviso.tarjeta.id, aviso.diasFaltan, aviso.estado.porPagar), (visa, 5, d(100)));
    expect((await tarjetas.avisosDePago(Fecha(2026, 11, 10))).single.diasFaltan, -5);

    await movimientos.registrar(
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.transferencia,
        fecha: Fecha(2026, 11, 1),
        monto: d(100),
        cuentaOrigenId: prisma,
        cuentaDestinoId: visa,
      ),
    );
    expect(await tarjetas.avisosDePago(Fecha(2026, 11, 2)), isEmpty, reason: 'ya se pagó');
    expect(await tarjetas.observarAvisosDePago(() => Fecha(2026, 11, 2)).first, isEmpty);
  });

  test(
    'borrar la compra desde Movimientos se lleva su calendario e intereses; deshacer los trae',
    () async {
      final id = await diferir(600, 3, 120000);
      await tarjetas.cobrarCuotasVencidas(Fecha(2026, 11, 25)); // cobra 2 cuotas: $6 y $4
      final interesSuelto = (await intereses()).last;
      await movimientos.eliminar(interesSuelto.id); // la persona borra un interés a mano
      expect(await intereses(), hasLength(1));

      await movimientos.eliminar(id);
      expect(await tarjetas.comprasDiferidas(visa), isEmpty);
      expect(await intereses(), isEmpty);
      expect((await movimientos.saldos())[visa], Dinero.cero);

      expect(await movimientos.restaurar(id), isTrue);
      final diferida = (await tarjetas.comprasDiferidas(visa)).single;
      expect(diferida.cuotas, hasLength(3));
      expect((await intereses()).map((m) => m.monto), [
        d(6),
      ], reason: 'el interés borrado a mano antes no vuelve');
      expect(await tarjetas.cobrarCuotasVencidas(Fecha(2026, 11, 25)), 0, reason: 'no se regenera');
    },
  );

  test('la compra diferida no se edita; su interés sí, como cualquier gasto', () async {
    final id = await diferir(600, 3, 120000);
    final r = await movimientos.editar(id, compra(700, Fecha(2026, 10, 10)));
    expect(r.errorONulo?.codigo, 'compra_diferida');
    await tarjetas.cobrarCuotasVencidas(Fecha(2026, 10, 20));
    final interes = (await intereses()).single;
    final editado = await movimientos.editar(
      interes.id,
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.gasto,
        fecha: interes.fecha,
        monto: d(7),
        cuentaOrigenId: visa,
        categoriaId: interesesTarjeta,
      ),
    );
    expect(editado.esExito, isTrue);
  });

  test('validaciones de la compra diferida', () async {
    Future<String?> codigo(NuevoMovimiento m, {int cuotas = 3, int tasa = 0}) async =>
        (await tarjetas.registrarCompraDiferida(
          m,
          cuotas: cuotas,
          tasaAnual: Tasa.ppm(tasa),
        )).errorONulo?.codigo;
    expect(await codigo(compra(100, Fecha(2026, 10, 1), cuenta: prisma)), 'no_es_tarjeta');
    expect(await codigo(compra(100, Fecha(2026, 10, 1)), cuotas: 1), 'cuotas_invalidas');
    expect(await codigo(compra(100, Fecha(2026, 10, 1)), cuotas: 61), 'cuotas_invalidas');
    expect(
      await codigo(
        NuevoMovimiento(
          libroId: personal,
          tipo: TipoMovimiento.ingreso,
          fecha: Fecha(2026, 10, 1),
          monto: d(100),
          cuentaDestinoId: visa,
          categoriaId: idSemilla(0x1101),
        ),
      ),
      'tipo_invalido',
    );
    expect(
      await codigo(compra(100, Fecha(2026, 10, 1), categoria: idSemilla(0x1101))),
      'categoria_invalida',
      reason: 'lo demás lo valida el registro normal',
    );

    final visaNegocio = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroNegocio),
        nombre: const Value('Visa negocio'),
        tipo: const Value(TipoCuenta.tarjetaCredito),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
        diaCorte: const Value(15),
        diaPago: const Value(1),
      ),
    )).valorOLanzar;
    final delNegocio = NuevoMovimiento(
      libroId: IdsSemilla.libroNegocio,
      tipo: TipoMovimiento.gasto,
      fecha: Fecha(2026, 10, 1),
      monto: d(300),
      cuentaOrigenId: visaNegocio,
      categoriaId: idSemilla(0x1204),
    );
    expect(await codigo(delNegocio, tasa: 120000), 'interes_fuera_de_personal');
    expect(await codigo(delNegocio), isNull, reason: 'al 0 % sí se puede');
    await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: const Value('Mastercard'),
        tipo: const Value(TipoCuenta.tarjetaCredito),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
        diaCorte: const Value(31),
        diaPago: const Value(15),
      ),
    );
    expect((await tarjetas.tarjetas()).map((t) => t.nombre), [
      'Visa',
      'Mastercard',
      'Visa negocio',
    ], reason: 'primero las del libro Personal, en su orden');
    expect(await tarjetas.observarTarjetas().first, hasLength(3));
    expect(await tarjetas.comprasDiferidas(visa), isEmpty, reason: 'los fallidos no dejan nada');
  });

  test('el calendario y el estado de cuenta se observan en vivo', () async {
    final compras = tarjetas.observarComprasDiferidas(visa);
    expect(await compras.first, isEmpty);
    await diferir(600, 6, 0);
    expect(await compras.first, hasLength(1));
    final estado = await tarjetas.observarEstadoDelCiclo(visa, octubre).first;
    expect(estado!.estado.cuotasDiferidas, d(100));
  });
}
