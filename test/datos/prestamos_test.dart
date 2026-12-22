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

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late RepositorioPrestamos prestamos;
  late RepositorioMovimientos movimientos;
  late String cuentaCasa;
  const saldoInicial = 500000; // $5.000 en la cuenta del negocio

  // Caso A de 10.1 con $5 de seguros: cuota 1 = $1.000 + $120 + $5.
  final datosA = DatosPrestamo(
    monto: d(1200000),
    tasaAnual: const Tasa.ppm(120000),
    plazoMeses: 12,
    fechaDesembolso: Fecha(2026, 1, 15),
    fechaPrimeraCuota: Fecha(2026, 2, 15),
    segurosPorCuota: d(500),
  );
  final tablaA = calcularTablaAlemana(datosA).valorOLanzar;

  setUp(() async {
    db = AppDatabase.enMemoria();
    prestamos = RepositorioPrestamos(db);
    movimientos = RepositorioMovimientos(db);
    cuentaCasa = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroNegocio),
        nombre: const Value('Cuenta Mirador'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: const Value(Dinero.centavos(saldoInicial)),
        fechaSaldoInicial: Value(Fecha(2026, 4, 1)),
      ),
    )).valorOLanzar;
  });
  tearDown(() => db.close());

  NuevoPrestamo nuevo({String? cuenta, String nombre = 'Préstamo Mirador'}) => NuevoPrestamo(
    nombre: nombre,
    entidad: 'Banco Prisma',
    datos: datosA,
    cuentaPagoId: cuenta ?? cuentaCasa,
  );

  Future<PrestamoCompleto> crear({int yaPagadas = 0, List<Cuota>? tabla}) async {
    final id = (await prestamos.crear(
      nuevo(),
      tabla: tabla ?? tablaA,
      cuotasYaPagadas: yaPagadas,
    )).valorOLanzar;
    return (await prestamos.completo(id))!;
  }

  Future<PrestamoCompleto> recargar(PrestamoCompleto p) async =>
      (await prestamos.completo(p.prestamo.id))!;

  CuotaPrestamo cuota(PrestamoCompleto p, int numero) =>
      p.cuotas.firstWhere((c) => c.numero == numero);

  Future<List<Movimiento>> deCuota(String cuotaId) =>
      (movimientos.consultarVigentes()..where((m) => m.cuotaPrestamoId.equals(cuotaId))).get();

  /// Definición de terminado del Hito 13: cuotas, movimientos y saldo de la cuenta del negocio
  /// siempre coherentes.
  Future<void> coherente(PrestamoCompleto p) async {
    var pagadoEnLaApp = Dinero.cero;
    for (final c in p.cuotas) {
      final movs = await deCuota(c.id);
      if (c.estado == EstadoCuota.pendiente) {
        expect(movs, isEmpty, reason: 'la cuota ${c.numero} está pendiente');
        continue;
      }
      if (movs.isEmpty) {
        continue; // pagada antes de usar JJ Wallet
      }
      final gasto = movs.where((m) => m.tipo == TipoMovimiento.gasto).single;
      final capital = movs.where((m) => m.tipo == TipoMovimiento.pagoCapital).single;
      expect((gasto.monto, capital.monto), (c.interes + c.seguros, c.capital));
      expect(gasto.categoriaId, IdsSemilla.categoriaInteresesPrestamo);
      expect({gasto.libroId, capital.libroId}, {IdsSemilla.libroNegocio});
      expect({gasto.cuentaOrigenId, capital.cuentaOrigenId}, {cuentaCasa});
      pagadoEnLaApp += c.total;
    }
    final saldo = (await movimientos.saldos())[cuentaCasa];
    expect(saldo, d(saldoInicial) - pagadoEnLaApp, reason: 'saldo de la cuenta del negocio');
  }

  test('crear con la tabla calculada y cuotas pagadas antes de JJ Wallet', () async {
    final p = await crear(yaPagadas: 2);
    expect(p.prestamo.plazoMeses, 12);
    expect(p.prestamo.fuenteTabla, FuenteTabla.calculada);
    expect(p.prestamo.libroId, IdsSemilla.libroNegocio);
    expect(p.tabla, tablaA);
    expect(
      [for (final c in p.cuotas) c.estado],
      [EstadoCuota.pagada, EstadoCuota.pagada, for (var i = 0; i < 10; i++) EstadoCuota.pendiente],
    );
    expect(p.conMovimientos, isEmpty, reason: 'las anteriores no generan movimientos');
    expect((p.proximaPorPagar?.numero, p.ultimaPagada?.numero), (3, 2));
    expect(p.estado.saldoPendiente, d(1000000));
    await coherente(p);
    expect(await prestamos.todos(), hasLength(1));
  });

  test('validaciones al crear', () async {
    Future<String?> codigo(NuevoPrestamo n, {List<Cuota>? tabla, int pagadas = 0}) async =>
        (await prestamos.crear(
          n,
          tabla: tabla ?? tablaA,
          cuotasYaPagadas: pagadas,
        )).errorONulo?.codigo;
    expect(await codigo(nuevo(nombre: ' ')), 'nombre_vacio');
    expect(
      await codigo(
        NuevoPrestamo(nombre: 'x', entidad: '', datos: datosA, cuentaPagoId: cuentaCasa),
      ),
      'entidad_vacia',
    );
    expect(
      await codigo(
        NuevoPrestamo(
          nombre: 'x',
          entidad: 'y',
          datos: DatosPrestamo(
            monto: Dinero.cero,
            tasaAnual: Tasa.cero,
            plazoMeses: 1,
            fechaDesembolso: Fecha(2026, 1, 1),
            fechaPrimeraCuota: Fecha(2026, 2, 1),
          ),
          cuentaPagoId: cuentaCasa,
        ),
      ),
      'monto_invalido',
    );
    expect(await codigo(nuevo(cuenta: IdsSemilla.cuentaEfectivo)), 'cuenta_invalida');
    expect(await codigo(nuevo(), tabla: const []), 'tabla_vacia');
    expect(await codigo(nuevo(), tabla: tablaA.skip(1).toList()), 'numeracion_invalida');
    expect(
      await codigo(
        nuevo(),
        tabla: [
          Cuota(
            numero: 1,
            fechaVencimiento: Fecha(2026, 2, 1),
            capital: d(-1),
            interes: Dinero.cero,
            saldoDespues: Dinero.cero,
          ),
        ],
      ),
      'monto_negativo',
    );
    expect(await codigo(nuevo(), pagadas: 13), 'pagadas_invalidas');
    expect(await codigo(nuevo(), pagadas: -1), 'pagadas_invalidas');
    expect(await prestamos.todos(), isEmpty);
  });

  test(
    'pagar crea los dos movimientos enlazados y baja el saldo de la cuenta del negocio',
    () async {
      var p = await crear(yaPagadas: 2);
      final tres = cuota(p, 3);

      final fueraDeOrden = await prestamos.pagarCuota(cuota(p, 4).id, fecha: Fecha(2026, 4, 15));
      expect(fueraDeOrden.errorONulo?.mensaje, 'Las cuotas se pagan en orden: paga primero la 3.');

      expect((await prestamos.pagarCuota(tres.id, fecha: Fecha(2026, 4, 15))).esExito, isTrue);
      p = await recargar(p);
      expect(cuota(p, 3).estado, EstadoCuota.pagada);
      expect(p.conMovimientos, {tres.id});
      final movs = await deCuota(tres.id);
      expect(movs.map((m) => (m.tipo, m.monto, m.fecha, m.nota)).toSet(), {
        (
          TipoMovimiento.gasto,
          d(10500),
          Fecha(2026, 4, 15),
          'Cuota 3 de Préstamo Mirador: interés y seguros',
        ),
        (
          TipoMovimiento.pagoCapital,
          d(100000),
          Fecha(2026, 4, 15),
          'Cuota 3 de Préstamo Mirador: capital',
        ),
      });
      expect((await movimientos.saldos())[cuentaCasa], d(saldoInicial - 110500));
      await coherente(p);

      expect(
        (await prestamos.pagarCuota(tres.id, fecha: Fecha(2026, 4, 15))).errorONulo?.codigo,
        'ya_pagada',
      );
      expect(p.estado.interesPagado, d(33000));
    },
  );

  test('deshacer borra ambos movimientos, deja la cuota pendiente y devuelve el saldo', () async {
    var p = await crear();
    for (final n in [1, 2, 3]) {
      await prestamos.pagarCuota(cuota(p, n).id, fecha: Fecha(2026, 4, n));
      p = await recargar(p);
      await coherente(p);
    }
    expect(
      (await prestamos.deshacerPago(cuota(p, 2).id)).errorONulo?.mensaje,
      'Los pagos se deshacen del último al primero: deshaz primero la cuota 3.',
    );
    expect((await prestamos.deshacerPago(cuota(p, 4).id)).errorONulo?.codigo, 'no_pagada');

    await prestamos.deshacerPago(cuota(p, 3).id);
    p = await recargar(p);
    expect(cuota(p, 3).estado, EstadoCuota.pendiente);
    expect(await deCuota(cuota(p, 3).id), isEmpty);
    await coherente(p);

    // Se puede volver a pagar.
    await prestamos.pagarCuota(cuota(p, 3).id, fecha: Fecha(2026, 4, 20));
    p = await recargar(p);
    await coherente(p);
    expect(p.estado.cuotasPagadas, 3);
  });

  test('una cuota pagada antes de JJ Wallet se deshace sin movimientos', () async {
    var p = await crear(yaPagadas: 1);
    await prestamos.deshacerPago(cuota(p, 1).id);
    p = await recargar(p);
    expect(cuota(p, 1).estado, EstadoCuota.pendiente);
    await coherente(p);
  });

  test('borrar un movimiento de la cuota desde Movimientos deshace el pago completo', () async {
    var p = await crear();
    await prestamos.pagarCuota(cuota(p, 1).id, fecha: Fecha(2026, 4, 2));
    await prestamos.pagarCuota(cuota(await recargar(p), 2).id, fecha: Fecha(2026, 4, 3));
    p = await recargar(p);
    final capital = (await deCuota(cuota(p, 1).id))
        .firstWhere((m) => m.tipo == TipoMovimiento.pagoCapital);

    await movimientos.eliminar(capital.id);
    p = await recargar(p);
    expect(cuota(p, 1).estado, EstadoCuota.pendiente);
    expect(await deCuota(cuota(p, 1).id), isEmpty, reason: 'el gasto de interés también se fue');
    await coherente(p);

    // «Deshacer» en Movimientos: vuelven los dos y la cuota queda pagada.
    expect(await movimientos.restaurar(capital.id), isTrue);
    p = await recargar(p);
    expect(cuota(p, 1).estado, EstadoCuota.pagada);
    expect(await deCuota(cuota(p, 1).id), hasLength(2));
    await coherente(p);

    // Si la cuota se volvió a pagar, restaurar el movimiento viejo no duplica el pago.
    await movimientos.eliminar(capital.id);
    await prestamos.pagarCuota(cuota(p, 1).id, fecha: Fecha(2026, 4, 9));
    expect(await movimientos.restaurar(capital.id), isFalse);
    p = await recargar(p);
    expect(await deCuota(cuota(p, 1).id), hasLength(2));
    await coherente(p);
  });

  test('los movimientos de una cuota no se editan', () async {
    final p = await crear();
    await prestamos.pagarCuota(cuota(p, 1).id, fecha: Fecha(2026, 4, 2));
    final gasto = (await deCuota(cuota(p, 1).id)).firstWhere((m) => m.tipo == TipoMovimiento.gasto);
    final r = await movimientos.editar(
      gasto.id,
      NuevoMovimiento(
        libroId: gasto.libroId,
        tipo: gasto.tipo,
        fecha: gasto.fecha,
        monto: d(1),
        cuentaOrigenId: gasto.cuentaOrigenId,
        categoriaId: gasto.categoriaId,
      ),
    );
    expect(r.errorONulo?.codigo, 'movimiento_de_prestamo');
  });

  test('un préstamo al 0 % solo registra el pago de capital', () async {
    final tabla = calcularTablaAlemana(
      DatosPrestamo(
        monto: d(300000),
        tasaAnual: Tasa.cero,
        plazoMeses: 3,
        fechaDesembolso: Fecha(2026, 1, 1),
        fechaPrimeraCuota: Fecha(2026, 2, 1),
      ),
    ).valorOLanzar;
    var p = await crear(tabla: tabla);
    await prestamos.pagarCuota(cuota(p, 1).id, fecha: Fecha(2026, 4, 2));
    p = await recargar(p);
    final movs = await deCuota(cuota(p, 1).id);
    expect(movs.single.tipo, TipoMovimiento.pagoCapital);
    expect((await movimientos.saldos())[cuentaCasa], d(saldoInicial - 100000));
  });

  test('reemplazar la tabla por la del banco conserva las cuotas pagadas', () async {
    var p = await crear(yaPagadas: 1);
    await prestamos.pagarCuota(cuota(p, 2).id, fecha: Fecha(2026, 4, 2));
    p = await recargar(p);
    // El banco cobra un centavo más de interés desde la cuota 3.
    final banco = [
      for (final c in tablaA)
        Cuota(
          numero: c.numero,
          fechaVencimiento: c.fechaVencimiento,
          capital: c.capital,
          interes: c.numero >= 3 ? c.interes + d(1) : c.interes,
          seguros: c.seguros,
          saldoDespues: c.saldoDespues,
        ),
    ];
    expect((await prestamos.reemplazarTabla(p.prestamo.id, banco)).esExito, isTrue);
    p = await recargar(p);
    expect(p.prestamo.fuenteTabla, FuenteTabla.importada);
    expect(p.cuotas, hasLength(12));
    expect([for (final c in p.cuotas) c.estado].take(3), [
      EstadoCuota.pagada,
      EstadoCuota.pagada,
      EstadoCuota.pendiente,
    ]);
    expect(p.tabla, banco);
    expect(p.conMovimientos, {cuota(p, 2).id}, reason: 'la cuota pagada sigue enlazada');
    await coherente(p);

    expect(
      (await prestamos.reemplazarTabla(p.prestamo.id, banco.take(2).toList())).errorONulo?.codigo,
      'sin_pendientes',
    );
    expect(
      (await prestamos.reemplazarTabla(p.prestamo.id, const [])).errorONulo?.codigo,
      'tabla_vacia',
    );
    expect((await prestamos.reemplazarTabla('no', banco)).errorONulo?.codigo, 'no_encontrado');
  });

  test('eliminar un préstamo solo si no tiene pagos en JJ Wallet', () async {
    var p = await crear(yaPagadas: 1);
    await prestamos.pagarCuota(cuota(p, 2).id, fecha: Fecha(2026, 4, 2));
    expect((await prestamos.eliminarPrestamo(p.prestamo.id)).errorONulo?.codigo, 'con_pagos');
    await prestamos.deshacerPago(cuota(p, 2).id);
    expect((await prestamos.eliminarPrestamo(p.prestamo.id)).esExito, isTrue);
    expect(await prestamos.todos(), isEmpty);
    expect(await RepositorioCuotas(db).vigentes(), isEmpty);
    expect(await prestamos.completo(p.prestamo.id), isNull);
    expect((await prestamos.eliminarPrestamo(p.prestamo.id)).errorONulo?.codigo, 'no_encontrado');
    p = await crear();
    expect(
      (await prestamos.pagarCuota('no', fecha: Fecha(2026, 4, 2))).errorONulo?.codigo,
      'no_encontrado',
    );
    expect((await prestamos.deshacerPago('no')).errorONulo?.codigo, 'no_encontrado');
  });

  test('si la cuenta de pago se archivó, no se puede pagar', () async {
    final p = await crear();
    await RepositorioCuentas(db).fijarActiva(cuentaCasa, activa: false);
    expect(
      (await prestamos.pagarCuota(cuota(p, 1).id, fecha: Fecha(2026, 4, 2))).errorONulo?.codigo,
      'cuenta_invalida',
    );
  });

  test('el préstamo se observa en vivo', () async {
    final p = await crear();
    final flujo = prestamos.observarCompleto(p.prestamo.id);
    expect((await flujo.first)!.estado.cuotasPagadas, 0);
    await prestamos.pagarCuota(cuota(p, 1).id, fecha: Fecha(2026, 4, 2));
    expect((await flujo.first)!.estado.cuotasPagadas, 1);
    expect(await prestamos.observarTodos().first, hasLength(1));
  });
}
