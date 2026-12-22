import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/resultado.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

void main() {
  late AppDatabase db;
  late RepositorioMovimientos movimientos;
  late String prisma;
  late String cuentaCasa;

  final gasolina = idSemilla(0x1001);
  final sueldo = idSemilla(0x1101);
  final hoy = Fecha(2026, 9, 28);

  setUp(() async {
    db = AppDatabase.enMemoria();
    movimientos = RepositorioMovimientos(db);
    final cuentas = RepositorioCuentas(db);
    CuentasCompanion banco(String nombre, String libro) => CuentasCompanion(
      libroId: Value(libro),
      nombre: Value(nombre),
      tipo: const Value(TipoCuenta.banco),
      fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
    );
    prisma = (await cuentas.crear(banco('Prisma', IdsSemilla.libroPersonal))).valorOLanzar;
    cuentaCasa = (await cuentas.crear(banco('Mirador', IdsSemilla.libroNegocio))).valorOLanzar;
  });
  tearDown(() => db.close());

  NuevoMovimiento gasto({
    String? cuenta,
    String? categoria,
    int centavos = 1250,
    String? perfil,
    String? nota,
  }) => NuevoMovimiento(
    libroId: IdsSemilla.libroPersonal,
    tipo: TipoMovimiento.gasto,
    fecha: hoy,
    monto: Dinero.centavos(centavos),
    cuentaOrigenId: cuenta ?? prisma,
    categoriaId: categoria ?? gasolina,
    perfilId: perfil,
    nota: nota,
  );

  String codigo(Resultado<String> r) => r.errorONulo!.codigo;

  test('registra un gasto con perfil y nota', () async {
    final id = (await movimientos.registrar(
      gasto(perfil: idSemilla(0x0303), nota: '  tanque lleno  '),
    )).valorOLanzar;
    final m = (await movimientos.porId(id))!;
    expect(m.tipo, TipoMovimiento.gasto);
    expect(m.monto, const Dinero.centavos(1250));
    expect(m.fecha, hoy);
    expect((m.cuentaOrigenId, m.cuentaDestinoId), (prisma, null));
    expect(m.perfilId, idSemilla(0x0303));
    expect(m.nota, 'tanque lleno');
  });

  test('un gasto exige categoría de gasto activa y cuenta del mismo libro', () async {
    expect(codigo(await movimientos.registrar(gasto(categoria: sueldo))), 'categoria_invalida');
    expect(
      codigo(await movimientos.registrar(gasto(categoria: idSemilla(0x1201)))),
      'categoria_invalida',
      reason: 'categoría de Casa Mirador',
    );
    expect(codigo(await movimientos.registrar(gasto(cuenta: cuentaCasa))), 'cuenta_invalida');
    expect(codigo(await movimientos.registrar(gasto(centavos: 0))), 'monto_invalido');
    await RepositorioCategorias(db).fijarActiva(gasolina, activa: false);
    expect(codigo(await movimientos.registrar(gasto())), 'categoria_invalida');
  });

  test('un ingreso entra a la cuenta destino y no guarda perfil', () async {
    final id = (await movimientos.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.ingreso,
        fecha: hoy,
        monto: const Dinero.centavos(135000),
        cuentaDestinoId: prisma,
        categoriaId: sueldo,
        perfilId: idSemilla(0x0301),
      ),
    )).valorOLanzar;
    final m = (await movimientos.porId(id))!;
    expect((m.cuentaOrigenId, m.cuentaDestinoId, m.perfilId), (null, prisma, null));
  });

  test('una transferencia necesita dos cuentas distintas y no lleva categoría', () async {
    NuevoMovimiento transferencia(String? origen, String? destino, {String? categoria}) =>
        NuevoMovimiento(
          libroId: IdsSemilla.libroPersonal,
          tipo: TipoMovimiento.transferencia,
          fecha: hoy,
          monto: const Dinero.centavos(4000),
          cuentaOrigenId: origen,
          cuentaDestinoId: destino,
          categoriaId: categoria,
        );
    expect(
      (await movimientos.registrar(transferencia(prisma, IdsSemilla.cuentaEfectivo))).esExito,
      isTrue,
    );
    expect(codigo(await movimientos.registrar(transferencia(prisma, prisma))), 'misma_cuenta');
    expect(codigo(await movimientos.registrar(transferencia(prisma, null))), 'cuenta_faltante');
    expect(
      codigo(
        await movimientos.registrar(
          transferencia(prisma, IdsSemilla.cuentaEfectivo, categoria: gasolina),
        ),
      ),
      'transferencia_con_categoria',
    );
  });

  test('el pago de capital y el ajuste no se registran a mano', () async {
    // El pago de capital lo crea el préstamo al pagar una cuota (Hito 13) y el ajuste, «Ajustar
    // al saldo real». Los aportes y retiros sí se registran (Hito 14, ver aportes_test.dart).
    for (final tipo in [TipoMovimiento.pagoCapital, TipoMovimiento.ajuste]) {
      final r = await movimientos.registrar(
        NuevoMovimiento(
          libroId: IdsSemilla.libroPersonal,
          tipo: tipo,
          fecha: hoy,
          monto: const Dinero.centavos(100),
          cuentaOrigenId: prisma,
        ),
      );
      expect(codigo(r), 'tipo_no_disponible', reason: tipo.codigo);
    }
  });

  test('recuerda la última cuenta usada por libro', () async {
    final ajustes = RepositorioAjustes(db);
    expect(await ajustes.ultimaCuenta(IdsSemilla.libroPersonal), isNull);
    await ajustes.recordarCuenta(IdsSemilla.libroPersonal, prisma);
    await ajustes.recordarCuenta(IdsSemilla.libroNegocio, cuentaCasa);
    expect(await ajustes.ultimaCuenta(IdsSemilla.libroPersonal), prisma);
    expect(await ajustes.ultimaCuenta(IdsSemilla.libroNegocio), cuentaCasa);
  });
}
