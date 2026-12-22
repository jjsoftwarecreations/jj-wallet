import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late RepositorioMovimientos movimientos;
  late String banco;
  late String ahorro;

  final gasolina = idSemilla(0x1001);
  final supermercado = idSemilla(0x1004);
  final luna = idSemilla(0x0301);

  setUp(() async {
    db = AppDatabase.enMemoria();
    movimientos = RepositorioMovimientos(db);
    final cuentas = RepositorioCuentas(db);
    Future<String> crear(String nombre, int saldo) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: Value(nombre),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(d(saldo)),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
    banco = await crear('Prisma', 100000);
    ahorro = await crear('Ahorro', 50000);
  });
  tearDown(() => db.close());

  NuevoMovimiento gasto(
    int centavos, {
    String? categoria,
    Fecha? fecha,
    String? perfil,
    String? nota,
  }) => NuevoMovimiento(
    libroId: IdsSemilla.libroPersonal,
    tipo: TipoMovimiento.gasto,
    fecha: fecha ?? Fecha(2026, 9, 10),
    monto: d(centavos),
    cuentaOrigenId: banco,
    categoriaId: categoria ?? gasolina,
    perfilId: perfil,
    nota: nota,
  );

  Future<String> registrar(NuevoMovimiento m) async =>
      (await movimientos.registrar(m)).valorOLanzar;

  test('saldos: gastos, ingresos, transferencias y efectivo sin saldo', () async {
    await registrar(gasto(1250));
    await registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.transferencia,
        fecha: Fecha(2026, 9, 12),
        monto: d(20000),
        cuentaOrigenId: banco,
        cuentaDestinoId: ahorro,
      ),
    );
    await registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.transferencia,
        fecha: Fecha(2026, 9, 12),
        monto: d(4000),
        cuentaOrigenId: banco,
        cuentaDestinoId: IdsSemilla.cuentaEfectivo,
      ),
    );
    final saldos = await movimientos.saldos();
    expect(saldos[banco], d(100000 - 1250 - 20000 - 4000));
    expect(saldos[ahorro], d(70000));
    expect(saldos.containsKey(IdsSemilla.cuentaEfectivo), isFalse);
  });

  test('editar un monto actualiza el saldo', () async {
    final id = await registrar(gasto(1250));
    expect((await movimientos.saldos())[banco], d(98750));
    expect((await movimientos.editar(id, gasto(2000))).esExito, isTrue);
    expect((await movimientos.porId(id))!.monto, d(2000));
    expect((await movimientos.saldos())[banco], d(98000));
  });

  test('editar no cambia el tipo; la categoría ya usada se acepta aunque esté archivada', () async {
    final id = await registrar(gasto(1250));
    await RepositorioCategorias(db).quitar(gasolina); // tiene un movimiento: se archiva
    expect(
      (await movimientos.editar(id, gasto(1300, nota: 'corregido'))).esExito,
      isTrue,
      reason: 'la categoría que ya tenía sigue valiendo',
    );
    expect(
      (await movimientos.registrar(gasto(500))).errorONulo?.codigo,
      'categoria_invalida',
      reason: 'pero no para un movimiento nuevo',
    );
    final comoIngreso = NuevoMovimiento(
      libroId: IdsSemilla.libroPersonal,
      tipo: TipoMovimiento.ingreso,
      fecha: Fecha(2026, 9, 10),
      monto: d(100),
      cuentaDestinoId: banco,
      categoriaId: idSemilla(0x1101),
    );
    expect((await movimientos.editar(id, comoIngreso)).errorONulo?.codigo, 'tipo_no_editable');
  });

  test('un gasto borrado desaparece de los saldos y de la lista, y se puede deshacer', () async {
    final id = await registrar(gasto(1250));
    final filtro = FiltroMovimientos(libroId: IdsSemilla.libroPersonal, periodo: Periodo(2026, 9));
    expect(await movimientos.filtrados(filtro), hasLength(1));

    await movimientos.eliminar(id);
    expect((await movimientos.saldos())[banco], d(100000));
    expect(await movimientos.filtrados(filtro), isEmpty);

    await movimientos.restaurar(id);
    expect((await movimientos.saldos())[banco], d(98750));
    expect(await movimientos.filtrados(filtro), hasLength(1));
  });

  test('observar saldos emite de nuevo al cambiar un movimiento', () async {
    final emisiones = movimientos.observarSaldos().map((s) => s[banco]!.centavos);
    final esperado = expectLater(emisiones, emitsInOrder([100000, 98750]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await registrar(gasto(1250));
    await esperado;
  });

  group('ajustar al saldo real', () {
    test('crea un ajuste con la diferencia y el saldo queda igual al real', () async {
      await registrar(gasto(1250));
      final id = (await movimientos.ajustarAlSaldoReal(
        banco,
        d(97000),
        fecha: Fecha(2026, 9, 30),
      )).valorOLanzar;
      final ajuste = (await movimientos.porId(id!))!;
      expect(ajuste.tipo, TipoMovimiento.ajuste);
      expect(ajuste.monto, d(-1750));
      expect(ajuste.cuentaDestinoId, banco);
      expect(ajuste.nota, 'Ajuste al saldo real');
      expect((await movimientos.saldos())[banco], d(97000));
    });

    test('hacia arriba también, y si el saldo ya coincide no crea nada', () async {
      final id = (await movimientos.ajustarAlSaldoReal(
        ahorro,
        d(50550),
        fecha: Fecha(2026, 9, 30),
        nota: 'intereses del mes',
      )).valorOLanzar;
      expect((await movimientos.porId(id!))!.nota, 'intereses del mes');
      expect((await movimientos.saldos())[ahorro], d(50550));
      expect(
        (await movimientos.ajustarAlSaldoReal(
          ahorro,
          d(50550),
          fecha: Fecha(2026, 9, 30),
        )).valorOLanzar,
        isNull,
      );
    });

    test('usa el saldo a la fecha del ajuste, sin movimientos posteriores', () async {
      await registrar(gasto(9000, fecha: Fecha(2026, 10, 5)));
      await movimientos.ajustarAlSaldoReal(banco, d(99000), fecha: Fecha(2026, 9, 30));
      expect((await movimientos.saldos(hasta: Fecha(2026, 9, 30)))[banco], d(99000));
      expect((await movimientos.saldos())[banco], d(90000));
    });

    test('el efectivo no se ajusta y un ajuste no se edita', () async {
      expect(
        (await movimientos.ajustarAlSaldoReal(
          IdsSemilla.cuentaEfectivo,
          d(100),
          fecha: Fecha(2026, 9, 30),
        )).errorONulo?.codigo,
        'sin_saldo',
      );
      final id = (await movimientos.ajustarAlSaldoReal(
        banco,
        d(1),
        fecha: Fecha(2026, 9, 30),
      )).valorOLanzar!;
      expect((await movimientos.editar(id, gasto(100))).errorONulo?.codigo, 'ajuste_no_editable');
    });

    test('el ajuste no cuenta como gasto ni ingreso', () {
      expect(TipoMovimiento.ajuste.cuentaEnResultado, isFalse);
      expect(TipoMovimiento.transferencia.cuentaEnResultado, isFalse);
      expect(TipoMovimiento.gasto.cuentaEnResultado, isTrue);
    });
  });

  test(
    'filtros por periodo, cuenta, categoría y perfil, del más reciente al más antiguo',
    () async {
      await registrar(gasto(100, fecha: Fecha(2026, 9, 3)));
      await registrar(gasto(200, fecha: Fecha(2026, 9, 20), categoria: supermercado));
      await registrar(gasto(300, fecha: Fecha(2026, 10, 1), perfil: luna));
      await registrar(
        NuevoMovimiento(
          libroId: IdsSemilla.libroPersonal,
          tipo: TipoMovimiento.transferencia,
          fecha: Fecha(2026, 9, 25),
          monto: d(400),
          cuentaOrigenId: ahorro,
          cuentaDestinoId: IdsSemilla.cuentaEfectivo,
        ),
      );
      Future<List<int>> montos(FiltroMovimientos f) async => [
        for (final m in await movimientos.filtrados(f)) m.monto.centavos,
      ];
      final personal = IdsSemilla.libroPersonal;

      expect(await montos(FiltroMovimientos(libroId: personal, periodo: Periodo(2026, 9))), [
        400,
        200,
        100,
      ]);
      expect(await montos(FiltroMovimientos(libroId: personal)), [300, 400, 200, 100]);
      expect(await montos(FiltroMovimientos(libroId: personal, cuentaId: ahorro)), [400]);
      expect(
        await montos(FiltroMovimientos(libroId: personal, cuentaId: IdsSemilla.cuentaEfectivo)),
        [400],
        reason: 'también encuentra la cuenta como destino',
      );
      expect(await montos(FiltroMovimientos(libroId: personal, categoriaId: supermercado)), [200]);
      expect(await montos(FiltroMovimientos(libroId: personal, perfilId: luna)), [300]);
      expect(await montos(FiltroMovimientos(libroId: IdsSemilla.libroNegocio)), isEmpty);
      expect(
        FiltroMovimientos(libroId: personal, periodo: Periodo(2026, 9)),
        FiltroMovimientos(libroId: personal, periodo: Periodo(2026, 9)),
      );
    },
  );
}
