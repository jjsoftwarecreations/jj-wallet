import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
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

import 'ayudantes.dart';

Dinero d(int unidades) => Dinero.unidades(unidades);

void main() {
  late AppDatabase db;
  late String cuentaCasa;
  late String prisma;
  final negocio = IdsSemilla.libroNegocio;
  final titular = IdsSemilla.personaTitular;

  Future<void> crearCuentas({required int saldoNegocio}) async {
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
    cuentaCasa = await cuenta(negocio, 'Cuenta Mirador', saldoNegocio);
    prisma = await cuenta(IdsSemilla.libroPersonal, 'Prisma', 2000);
  }

  Future<void> movimiento(TipoMovimiento tipo, int monto, Fecha fecha, String categoria) async =>
      (await RepositorioMovimientos(db).registrar(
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

  Future<String> prestamo(List<Cuota> tabla) async => (await RepositorioPrestamos(db).crear(
    NuevoPrestamo(
      nombre: 'Préstamo Mirador',
      entidad: 'Banco',
      datos: DatosPrestamo(
        monto: Dinero.suma(tabla.map((c) => c.capital)),
        tasaAnual: const Tasa.ppm(120000),
        plazoMeses: tabla.length,
        fechaDesembolso: Fecha(2026, 8, 15),
        fechaPrimeraCuota: tabla.first.fechaVencimiento,
      ),
      cuentaPagoId: cuentaCasa,
    ),
    tabla: tabla,
    fuente: FuenteTabla.importada,
  )).valorOLanzar;

  Cuota cuota(int n, Fecha f, int capital, int interes, int saldo, {int seguros = 0}) => Cuota(
    numero: n,
    fechaVencimiento: f,
    capital: d(capital),
    interes: d(interes),
    seguros: d(seguros),
    saldoDespues: d(saldo),
  );

  Future<void> abrirResumenDelNegocio(WidgetTester tester) async {
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [relojProvider.overrideWithValue(() => DateTime(2026, 9, 29, 10))],
    );
    await tester.tap(find.text('Casa Mirador'));
    await tester.pumpAndSettle();
    final destino = find.descendant(
      of: find.byType(NavigationRail),
      matching: find.text('Resumen'),
    );
    await tester.tap(destino);
    await tester.pumpAndSettle();
  }

  String texto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(ValueKey(clave))).data!;

  setUp(() => db = AppDatabase.enMemoria());

  testWidgets(r'fixture 10.5 en pantalla: flujo $0, resultado $500, préstamo y aportes', (
    tester,
  ) async {
    await crearCuentas(saldoNegocio: 1000);
    await movimiento(TipoMovimiento.ingreso, 1200, Fecha(2026, 9, 5), idSemilla(0x1301));
    await movimiento(TipoMovimiento.gasto, 300, Fecha(2026, 9, 6), idSemilla(0x1202));
    final id = await prestamo([
      cuota(1, Fecha(2026, 9, 15), 500, 380, 500, seguros: 20),
      cuota(2, Fecha(2026, 10, 15), 500, 190, 0, seguros: 20),
    ]);
    final prestamos = RepositorioPrestamos(db);
    await prestamos.pagarCuota(
      (await prestamos.completo(id))!.proximaPorPagar!.id,
      fecha: Fecha(2026, 9, 15),
    );
    await RepositorioMovimientos(db).registrar(
      NuevoMovimiento(
        libroId: negocio,
        tipo: TipoMovimiento.aporte,
        fecha: Fecha(2026, 9, 20),
        monto: d(150),
        cuentaOrigenId: prisma,
        cuentaDestinoId: cuentaCasa,
        personaId: titular,
      ),
    );

    await abrirResumenDelNegocio(tester);
    expect(find.text('Resultado del mes'), findsOneWidget);
    expect(texto(tester, 'negocio_ingresos'), r'$1,200.00');
    expect(texto(tester, 'negocio_flujo'), r'$0.00');
    expect(texto(tester, 'negocio_resultado'), r'$500.00');
    expect(find.text(r'−$400.00'), findsOneWidget, reason: 'interés y seguros de la cuota');
    expect(find.text(r'−$500.00'), findsOneWidget, reason: 'pago de capital');

    final septiembre = find.byKey(const ValueKey('historial_2026-09'));
    expect(
      find.descendant(of: septiembre, matching: find.byTooltip('Mes con ganancia')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: septiembre, matching: find.byTooltip('Mes con aporte')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('historial_2025-10')), findsOneWidget, reason: '12 meses');

    expect(texto(tester, 'negocio_saldo_prestamo'), r'$500.00');
    expect(texto(tester, 'negocio_proxima_cuota'), r'$710.00');
    expect(find.byKey(const Key('negocio_cuota_cubierta')), findsOneWidget);
    expect(texto(tester, 'negocio_neto_$titular'), r'$150.00');

    // Con el libro Personal, vuelve el resumen personal.
    await tester.tap(find.text('Personal'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('resumen_gasto_total')), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('si la cuenta no alcanza para la cuota, ofrece el aporte prellenado', (tester) async {
    await crearCuentas(saldoNegocio: 100);
    await prestamo([
      cuota(1, Fecha(2026, 10, 15), 950, 0, 950),
      cuota(2, Fecha(2026, 11, 15), 950, 0, 0),
    ]);
    await abrirResumenDelNegocio(tester);
    expect(texto(tester, 'negocio_faltante'), r'$850.00');
    await tester.ensureVisible(find.text('Registrar aporte'));
    await tester.tap(find.text('Registrar aporte'));
    await tester.pumpAndSettle();
    expect(find.text('850.00'), findsOneWidget);
    expect(find.text('Para la cuota 1 de Préstamo Mirador'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('sin préstamo y con un mes en rojo: flujo negativo y aviso de aporte', (
    tester,
  ) async {
    await crearCuentas(saldoNegocio: 1000);
    await movimiento(TipoMovimiento.gasto, 300, Fecha(2026, 9, 6), idSemilla(0x1202));
    await abrirResumenDelNegocio(tester);
    expect(texto(tester, 'negocio_flujo'), r'−$300.00');
    expect(texto(tester, 'negocio_resultado'), r'−$300.00');
    expect(find.text(r'Hizo falta aportar $300.00 para cubrir el mes.'), findsOneWidget);
    expect(find.text('No hay un préstamo registrado.'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('historial_2026-09')),
        matching: find.byTooltip('Mes con ganancia'),
      ),
      findsNothing,
    );
    await cerrarAppDePrueba(tester, db);
  });
}
