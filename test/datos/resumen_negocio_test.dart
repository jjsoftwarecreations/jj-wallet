import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_prestamos.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

Dinero d(int unidades) => Dinero.unidades(unidades);

/// El fixture 10.5 con movimientos reales: ingresos $1.200, gastos operativos $300, cuota con
/// $400 de interés + seguros y $500 de capital.
void main() {
  late AppDatabase db;
  late RepositorioMovimientos movimientos;
  late RepositorioReportes reportes;
  late String cuentaCasa;
  late String prisma;
  final negocio = IdsSemilla.libroNegocio;
  final septiembre = Periodo(2026, 9);
  final reservasPlataforma = idSemilla(0x1301);
  final limpieza = idSemilla(0x1202);

  setUp(() async {
    db = AppDatabase.enMemoria();
    movimientos = RepositorioMovimientos(db);
    reportes = RepositorioReportes(db, reloj: () => DateTime(2026, 9, 29, 10));
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String libro, String nombre, int saldo) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(libro),
        nombre: Value(nombre),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(d(saldo)),
        fechaSaldoInicial: Value(Fecha(2026, 1, 1)),
      ),
    )).valorOLanzar;
    cuentaCasa = await cuenta(negocio, 'Cuenta Mirador', 1000);
    prisma = await cuenta(IdsSemilla.libroPersonal, 'Prisma', 2000);

    Future<void> registrar(TipoMovimiento tipo, int monto, Fecha fecha, String? categoria) async =>
        (await movimientos.registrar(
          NuevoMovimiento(
            libroId: negocio,
            tipo: tipo,
            fecha: fecha,
            monto: d(monto),
            cuentaOrigenId: tipo == TipoMovimiento.gasto ? cuentaCasa : null,
            cuentaDestinoId: tipo == TipoMovimiento.ingreso ? cuentaCasa : null,
            categoriaId: categoria,
          ),
        )).valorOLanzar;
    await registrar(TipoMovimiento.ingreso, 1200, Fecha(2026, 9, 5), reservasPlataforma);
    await registrar(TipoMovimiento.gasto, 300, Fecha(2026, 9, 6), limpieza);
    await registrar(TipoMovimiento.ingreso, 1000, Fecha(2026, 8, 5), reservasPlataforma);
    await registrar(TipoMovimiento.gasto, 1200, Fecha(2026, 7, 5), limpieza);

    // Un gasto personal no es del negocio.
    await movimientos.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 9, 7),
        monto: d(999),
        cuentaOrigenId: prisma,
        categoriaId: idSemilla(0x1001),
      ),
    );

    // Préstamo con la tabla del banco: cuota 1 = $500 de capital + $380 de interés + $20 de
    // seguros.
    final prestamos = RepositorioPrestamos(db);
    final id = (await prestamos.crear(
      NuevoPrestamo(
        nombre: 'Préstamo Mirador',
        entidad: 'Banco',
        datos: DatosPrestamo(
          monto: d(1000),
          tasaAnual: const Tasa.ppm(120000),
          plazoMeses: 2,
          fechaDesembolso: Fecha(2026, 8, 15),
          fechaPrimeraCuota: Fecha(2026, 9, 15),
        ),
        cuentaPagoId: cuentaCasa,
      ),
      tabla: [
        Cuota(
          numero: 1,
          fechaVencimiento: Fecha(2026, 9, 15),
          capital: d(500),
          interes: d(380),
          seguros: d(20),
          saldoDespues: d(500),
        ),
        Cuota(
          numero: 2,
          fechaVencimiento: Fecha(2026, 10, 15),
          capital: d(500),
          interes: d(190),
          seguros: d(20),
          saldoDespues: Dinero.cero,
        ),
      ],
      fuente: FuenteTabla.importada,
    )).valorOLanzar;
    final cuota = (await prestamos.completo(id))!.proximaPorPagar!;
    await prestamos.pagarCuota(cuota.id, fecha: Fecha(2026, 9, 15));

    await movimientos.registrar(
      NuevoMovimiento(
        libroId: negocio,
        tipo: TipoMovimiento.aporte,
        fecha: Fecha(2026, 9, 20),
        monto: d(150),
        cuentaOrigenId: prisma,
        cuentaDestinoId: cuentaCasa,
        personaId: IdsSemilla.personaTitular,
      ),
    );
  });
  tearDown(() => db.close());

  test(r'fixture 10.5: flujo de caja $0 y resultado real $500 en septiembre', () async {
    final r = await reportes.resumenNegocio(septiembre);
    final mes = r.mes;
    expect(mes.periodo, septiembre);
    expect(
      (mes.ingresos, mes.gastosOperativos, mes.interesYSeguros, mes.pagosCapital),
      (d(1200), d(300), d(400), d(500)),
    );
    expect(mes.flujoDeCaja, Dinero.cero);
    expect(mes.resultadoReal, d(500));
    expect((mes.conGanancia, mes.conAporte, mes.aportes), (true, true, d(150)));
  });

  test('historial de 12 meses con ganancia y pérdida', () async {
    final r = await reportes.resumenNegocio(septiembre);
    expect(r.historial, hasLength(12));
    expect((r.historial.first.periodo, r.historial.last.periodo), (Periodo(2025, 10), septiembre));
    final agosto = r.historial[10];
    final julio = r.historial[9];
    expect(
      (agosto.periodo, agosto.resultadoReal, agosto.conGanancia),
      (Periodo(2026, 8), d(1000), true),
    );
    expect((julio.resultadoReal, julio.conGanancia), (d(-1200), false));
    expect(r.historial.take(9).every((m) => m.resultadoReal.esCero), isTrue);
  });

  test('préstamo: próxima cuota y si la cuenta alcanza', () async {
    final r = await reportes.resumenNegocio(septiembre);
    final p = r.prestamos.single;
    // 1.000 + 1.000 (agosto) − 1.200 (julio) + 1.200 − 300 − 400 − 500 + 150 = 950
    expect(p.saldoCuenta, d(950));
    expect(p.datos.estado.saldoPendiente, d(500));
    final c = p.cobertura!;
    expect((c.totalCuota, c.diasFaltan, c.faltante), (d(710), 16, Dinero.cero));
  });

  test('aportes acumulados en el resumen y actualización en vivo', () async {
    final flujo = reportes.observarResumenNegocio(septiembre);
    final antes = await flujo.first;
    expect(antes.aportes.porPersona[IdsSemilla.personaTitular]!.aportes, d(150));
    await movimientos.registrar(
      NuevoMovimiento(
        libroId: negocio,
        tipo: TipoMovimiento.ingreso,
        fecha: Fecha(2026, 9, 25),
        monto: d(100),
        cuentaDestinoId: cuentaCasa,
        categoriaId: reservasPlataforma,
      ),
    );
    expect((await flujo.first).mes.resultadoReal, d(600));
  });

  test('un préstamo pagado no tiene cobertura', () async {
    final prestamos = RepositorioPrestamos(db);
    final datos = (await prestamos.completo((await prestamos.todos()).single.id))!;
    await prestamos.pagarCuota(datos.proximaPorPagar!.id, fecha: Fecha(2026, 9, 28));
    expect((await reportes.resumenNegocio(septiembre)).prestamos.single.cobertura, isNull);
  });
}
