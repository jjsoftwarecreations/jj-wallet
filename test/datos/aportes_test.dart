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
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late RepositorioMovimientos movimientos;
  late String prisma;
  late String cuentaCasa;
  final titular = IdsSemilla.personaTitular;
  final pareja = IdsSemilla.personaPareja;
  final negocio = IdsSemilla.libroNegocio;
  final septiembre = Periodo(2026, 9);

  setUp(() async {
    db = AppDatabase.enMemoria();
    movimientos = RepositorioMovimientos(db);
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String libro, String nombre, int saldo) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(libro),
        nombre: Value(nombre),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(d(saldo)),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
    prisma = await cuenta(IdsSemilla.libroPersonal, 'Prisma', 200000);
    cuentaCasa = await cuenta(negocio, 'Cuenta Mirador', 80000);
  });
  tearDown(() => db.close());

  NuevoMovimiento aporte(
    int centavos, {
    String? persona,
    String? origen,
    String? destino,
    String? libro,
    String? categoria,
    TipoMovimiento tipo = TipoMovimiento.aporte,
  }) => NuevoMovimiento(
    libroId: libro ?? negocio,
    tipo: tipo,
    fecha: Fecha(2026, 9, 10),
    monto: d(centavos),
    cuentaOrigenId: origen,
    cuentaDestinoId: destino,
    categoriaId: categoria,
    personaId: persona,
  );

  Future<Map<String, Dinero>> saldos() => movimientos.saldos();

  test(
    'un aporte del titular baja su cuenta personal, sube la del negocio y no es gasto personal',
    () async {
      await RepositorioPresupuestos(db).fijar(idSemilla(0x1001), septiembre, d(10000));
      final id = (await movimientos.registrar(
        aporte(15000, persona: titular, origen: prisma, destino: cuentaCasa),
      )).valorOLanzar;

      final s = await saldos();
      expect((s[prisma], s[cuentaCasa]), (d(185000), d(95000)));
      final aporteGuardado = (await movimientos.porId(id))!;
      expect((aporteGuardado.libroId, aporteGuardado.personaId), (negocio, titular));

      final resumen = await RepositorioReportes(db).resumenDelMes(septiembre);
      expect(resumen.gastoTotal, Dinero.cero, reason: 'no aparece como gasto en Personal');
      expect(resumen.porCategoria, isEmpty);
      expect(resumen.porMedio, isEmpty);
      expect(resumen.gastadoConTope, Dinero.cero);

      // Pero sí se ve en los movimientos del libro Personal (sale de una cuenta personal).
      final personales = await movimientos.filtrados(
        FiltroMovimientos(libroId: IdsSemilla.libroPersonal, periodo: septiembre),
      );
      expect(personales.map((m) => m.id), [id]);
      final delNegocio = await movimientos.filtrados(FiltroMovimientos(libroId: negocio));
      expect(delNegocio.map((m) => m.id), [id]);
      final dePrisma = await movimientos.filtrados(
        FiltroMovimientos(libroId: IdsSemilla.libroPersonal, cuentaId: prisma),
      );
      expect(dePrisma, hasLength(1));
      expect(
        await movimientos.entreFechas(
          IdsSemilla.libroPersonal,
          Fecha(2026, 9, 1),
          Fecha(2026, 9, 30),
        ),
        hasLength(1),
        reason: 'el CSV del libro Personal también lo lleva',
      );
    },
  );

  test('el aporte de la pareja no sale de ninguna cuenta del titular', () async {
    await movimientos.registrar(aporte(30000, persona: pareja, destino: cuentaCasa));
    final s = await saldos();
    expect((s[prisma], s[cuentaCasa]), (d(200000), d(110000)));
    expect(
      await movimientos.filtrados(FiltroMovimientos(libroId: IdsSemilla.libroPersonal)),
      isEmpty,
    );
  });

  test('retiros de utilidades: del titular a su cuenta; de la pareja, hacia fuera', () async {
    await movimientos.registrar(
      aporte(
        20000,
        persona: titular,
        origen: cuentaCasa,
        destino: prisma,
        tipo: TipoMovimiento.retiro,
      ),
    );
    await movimientos.registrar(
      aporte(5000, persona: pareja, origen: cuentaCasa, tipo: TipoMovimiento.retiro),
    );
    final s = await saldos();
    expect((s[prisma], s[cuentaCasa]), (d(220000), d(55000)));
  });

  test('validaciones de aportes y retiros', () async {
    Future<String?> codigo(NuevoMovimiento m) async =>
        (await movimientos.registrar(m)).errorONulo?.codigo;
    expect(await codigo(aporte(100, origen: prisma, destino: cuentaCasa)), 'persona_faltante');
    expect(
      await codigo(aporte(100, persona: 'nadie', origen: prisma, destino: cuentaCasa)),
      'persona_faltante',
    );
    expect(await codigo(aporte(100, persona: titular, destino: cuentaCasa)), 'cuenta_faltante');
    expect(await codigo(aporte(100, persona: titular, origen: prisma)), 'cuenta_faltante');
    expect(
      await codigo(aporte(100, persona: pareja, origen: prisma, destino: cuentaCasa)),
      'cuenta_de_otra_persona',
    );
    expect(
      await codigo(aporte(100, persona: titular, origen: cuentaCasa, destino: cuentaCasa)),
      'cuenta_invalida',
      reason: 'el origen del titular es una cuenta personal',
    );
    expect(
      await codigo(aporte(100, persona: titular, origen: prisma, destino: prisma)),
      'cuenta_invalida',
      reason: 'el destino es una cuenta del negocio',
    );
    expect(
      await codigo(
        aporte(
          100,
          persona: titular,
          origen: prisma,
          destino: cuentaCasa,
          libro: IdsSemilla.libroPersonal,
        ),
      ),
      'libro_invalido',
    );
    expect(
      await codigo(
        aporte(
          100,
          persona: titular,
          origen: prisma,
          destino: cuentaCasa,
          categoria: idSemilla(0x1001),
        ),
      ),
      'aporte_con_categoria',
    );
    expect(
      await codigo(
        aporte(
          100,
          persona: pareja,
          origen: cuentaCasa,
          destino: prisma,
          tipo: TipoMovimiento.retiro,
        ),
      ),
      'cuenta_de_otra_persona',
    );
    expect(
      await codigo(aporte(0, persona: titular, origen: prisma, destino: cuentaCasa)),
      'monto_invalido',
    );
    expect(await movimientos.vigentes(), isEmpty);
  });

  test('editar un aporte valida igual', () async {
    final id = (await movimientos.registrar(
      aporte(15000, persona: titular, origen: prisma, destino: cuentaCasa),
    )).valorOLanzar;
    expect(
      (await movimientos.editar(
        id,
        aporte(17000, persona: titular, origen: prisma, destino: cuentaCasa),
      )).esExito,
      isTrue,
    );
    expect((await movimientos.porId(id))!.monto, d(17000));
    expect(
      (await movimientos.editar(
        id,
        aporte(17000, persona: pareja, origen: prisma, destino: cuentaCasa),
      )).errorONulo?.codigo,
      'cuenta_de_otra_persona',
    );
  });

  test('aportes acumulados por persona y neto (aportes − retiros)', () async {
    await movimientos.registrar(
      aporte(15000, persona: titular, origen: prisma, destino: cuentaCasa),
    );
    await movimientos.registrar(
      aporte(50000, persona: titular, origen: prisma, destino: cuentaCasa),
    );
    await movimientos.registrar(aporte(30000, persona: pareja, destino: cuentaCasa));
    await movimientos.registrar(
      aporte(
        20000,
        persona: titular,
        origen: cuentaCasa,
        destino: prisma,
        tipo: TipoMovimiento.retiro,
      ),
    );
    final borrado = (await movimientos.registrar(
      aporte(99900, persona: pareja, destino: cuentaCasa),
    )).valorOLanzar;
    await movimientos.eliminar(borrado);

    final resumen = await RepositorioReportes(db).aportes();
    final delTitular = resumen.porPersona[titular]!;
    expect(
      (delTitular.aportes, delTitular.retiros, delTitular.neto),
      (d(65000), d(20000), d(45000)),
    );
    expect(resumen.porPersona[pareja]!.neto, d(30000));
    expect((resumen.aportes, resumen.retiros, resumen.neto), (d(95000), d(20000), d(75000)));
    expect(resumen.historial, hasLength(4));
    expect((await RepositorioReportes(db).observarAportes().first).historial, hasLength(4));
    expect(
      [for (final p in await RepositorioPersonas(db).todas()) p.nombre],
      ['Titular', 'Pareja'],
      reason: 'el titular primero',
    );
  });

  group('cobertura de la cuota (5.5)', () {
    late RepositorioPrestamos prestamos;
    late String prestamoId;

    setUp(() async {
      prestamos = RepositorioPrestamos(db);
      // $2.850 a 3 meses al 0 %: cuotas de $950 los días 15.
      final datos = DatosPrestamo(
        monto: d(285000),
        tasaAnual: Tasa.cero,
        plazoMeses: 3,
        fechaDesembolso: Fecha(2026, 9, 1),
        fechaPrimeraCuota: Fecha(2026, 9, 15),
      );
      prestamoId = (await prestamos.crear(
        NuevoPrestamo(nombre: 'Préstamo', entidad: 'Banco', datos: datos, cuentaPagoId: cuentaCasa),
        tabla: calcularTablaAlemana(datos).valorOLanzar,
      )).valorOLanzar;
    });

    test(r'saldo $800 y cuota $950 a 3 días: aporta $150; con el aporte, desaparece', () async {
      var avisos = await prestamos.coberturas(Fecha(2026, 9, 12));
      expect(avisos.single.cobertura.faltante, d(15000));
      expect((avisos.single.cuota.numero, avisos.single.prestamo.id), (1, prestamoId));

      await movimientos.registrar(
        aporte(15000, persona: titular, origen: prisma, destino: cuentaCasa),
      );
      avisos = await prestamos.coberturas(Fecha(2026, 9, 12));
      expect(avisos, isEmpty, reason: r'saldo $950: alcanza');
    });

    test('a 4 días no hay aviso; vencida sin pagar, sí', () async {
      expect(await prestamos.coberturas(Fecha(2026, 9, 11)), isEmpty);
      expect(await prestamos.coberturas(Fecha(2026, 9, 20)), hasLength(1));
    });

    test('al pagar la cuota, el aviso pasa a la siguiente solo cuando le toque', () async {
      await movimientos.registrar(aporte(15000, persona: pareja, destino: cuentaCasa));
      final cuota = (await prestamos.completo(prestamoId))!.proximaPorPagar!;
      await prestamos.pagarCuota(cuota.id, fecha: Fecha(2026, 9, 14));
      expect(await prestamos.coberturas(Fecha(2026, 9, 14)), isEmpty);
      final octubre = await prestamos.observarCoberturas(() => Fecha(2026, 10, 13)).first;
      expect(octubre.single.cobertura.faltante, d(95000), reason: 'la cuenta quedó en cero');
    });
  });
}
