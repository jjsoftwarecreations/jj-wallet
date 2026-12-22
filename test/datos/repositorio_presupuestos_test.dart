import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/motores/presupuesto.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late RepositorioPresupuestos presupuestos;
  late RepositorioMovimientos movimientos;
  late String banco;

  final gasolina = idSemilla(0x1001);
  final supermercado = idSemilla(0x1004);
  final septiembre = Periodo(2026, 9);
  final personal = IdsSemilla.libroPersonal;

  setUp(() async {
    db = AppDatabase.enMemoria();
    presupuestos = RepositorioPresupuestos(db);
    movimientos = RepositorioMovimientos(db);
    banco = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
  });
  tearDown(() => db.close());

  Future<void> gasto(int centavos, {String? categoria, Fecha? fecha}) async =>
      (await movimientos.registrar(
        NuevoMovimiento(
          libroId: personal,
          tipo: TipoMovimiento.gasto,
          fecha: fecha ?? Fecha(2026, 9, 10),
          monto: d(centavos),
          cuentaOrigenId: banco,
          categoriaId: categoria ?? gasolina,
        ),
      )).valorOLanzar;

  Future<EstadoPresupuesto?> estadoDe(String categoria, Periodo periodo) async =>
      (await presupuestos.estado(
        personal,
        periodo,
      )).where((e) => e.categoriaId == categoria).firstOrNull;

  test('fijar un tope y verlo vigente en los meses siguientes', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    expect((await estadoDe(gasolina, septiembre))!.presupuesto, d(10000));
    expect((await estadoDe(gasolina, Periodo(2026, 12)))!.presupuesto, d(10000));
    expect(await estadoDe(gasolina, Periodo(2026, 8)), isNull);
  });

  test('cambiar el tope desde un mes no toca los anteriores; fijarlo otra vez en el mismo mes lo reemplaza', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    await presupuestos.fijar(gasolina, Periodo(2026, 11), d(12000));
    await presupuestos.fijar(gasolina, Periodo(2026, 11), d(13000));
    expect((await estadoDe(gasolina, Periodo(2026, 10)))!.presupuesto, d(10000));
    expect((await estadoDe(gasolina, Periodo(2026, 11)))!.presupuesto, d(13000));
    expect(await db.select(db.presupuestos).get(), hasLength(2));
  });

  test(r'quitar el presupuesto (tope de $0) desde un mes', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    await presupuestos.fijar(gasolina, Periodo(2026, 10), Dinero.cero);
    expect(await estadoDe(gasolina, Periodo(2026, 10)), isNull);
    expect((await estadoDe(gasolina, septiembre))!.presupuesto, d(10000));
  });

  test('solo cuentan los gastos: transferencias excluidas', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    await gasto(3000);
    await movimientos.registrar(
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.transferencia,
        fecha: Fecha(2026, 9, 12),
        monto: d(50000),
        cuentaOrigenId: banco,
        cuentaDestinoId: IdsSemilla.cuentaEfectivo,
      ),
    );
    await movimientos.ajustarAlSaldoReal(banco, d(1), fecha: Fecha(2026, 9, 20));
    final e = (await estadoDe(gasolina, septiembre))!;
    expect(e.gastado, d(3000));
    expect(e.semaforo, Semaforo.verde);
  });

  test('un gasto borrado deja de contar', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    await gasto(9000);
    final ultimo = (await movimientos.vigentes()).single;
    expect((await estadoDe(gasolina, septiembre))!.semaforo, Semaforo.amarillo);
    await movimientos.eliminar(ultimo.id);
    expect((await estadoDe(gasolina, septiembre))!.gastado, Dinero.cero);
  });

  test('aviso tras guardar un gasto: amarillo, rojo o nada', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    await gasto(5000);
    expect(await presupuestos.avisoParaGasto(gasolina, Fecha(2026, 9, 10)), isNull);
    await gasto(3500);
    expect(
      (await presupuestos.avisoParaGasto(gasolina, Fecha(2026, 9, 10)))?.mensaje,
      r'En Gasolina te quedan $15.00',
    );
    await gasto(4000);
    expect(
      (await presupuestos.avisoParaGasto(gasolina, Fecha(2026, 9, 10)))?.semaforo,
      Semaforo.rojo,
    );
    expect(
      (await presupuestos.avisoParaGasto(gasolina, Fecha(2026, 9, 10)))?.mensaje,
      r'Gasolina se pasó por $25.00',
    );
    expect(
      await presupuestos.avisoParaGasto(supermercado, Fecha(2026, 9, 10)),
      isNull,
      reason: 'sin presupuesto no hay aviso',
    );
  });

  test('solo categorías de gasto; cada libro ve sus topes', () async {
    expect(
      (await presupuestos.fijar(IdsSemilla.categoriaSueldo, septiembre, d(100))).errorONulo?.codigo,
      'categoria_invalida',
    );
    expect(
      (await presupuestos.fijar(gasolina, septiembre, d(-1))).errorONulo?.codigo,
      'monto_invalido',
    );
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    await presupuestos.fijar(idSemilla(0x1202), septiembre, d(20000)); // limpieza del negocio
    expect(await presupuestos.topesDelLibro(personal), hasLength(1));
    expect(await presupuestos.topesDelLibro(IdsSemilla.libroNegocio), hasLength(1));
  });

  test('observar el estado se actualiza al registrar un gasto', () async {
    await presupuestos.fijar(gasolina, septiembre, d(10000));
    final gastados = presupuestos
        .observarEstado(personal, septiembre)
        .map((l) => l.single.gastado.centavos);
    final esperado = expectLater(gastados, emitsInOrder([0, 2500]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await gasto(2500);
    await esperado;
  });
}
