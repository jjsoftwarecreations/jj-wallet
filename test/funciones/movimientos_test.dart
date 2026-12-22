import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;
  late String prisma;
  final mes = Periodo.actual();

  setUp(() async {
    db = AppDatabase.enMemoria();
    prisma = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: const Value(Dinero.centavos(100000)),
        fechaSaldoInicial: Value(mes.primerDia),
      ),
    )).valorOLanzar;
    final repo = RepositorioMovimientos(db);
    Future<void> gasto(int centavos, int categoria, String nota) async => repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.gasto,
        fecha: mes.dia(2),
        monto: Dinero.centavos(centavos),
        cuentaOrigenId: prisma,
        categoriaId: idSemilla(categoria),
        nota: nota,
      ),
    );
    await gasto(1250, 0x1001, 'tanque');
    await gasto(4500, 0x1004, 'compras de la semana');
    await repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.ingreso,
        fecha: mes.dia(3),
        monto: const Dinero.centavos(135000),
        cuentaDestinoId: prisma,
        categoriaId: idSemilla(0x1101),
      ),
    );
  });

  // Con el reloj a mitad de mes: los movimientos de prueba (días 2 y 3) ya ocurrieron, sea cual sea
  // el día en que se corran las pruebas.
  Future<void> abrir(WidgetTester tester) async {
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [relojProvider.overrideWithValue(() => DateTime(mes.anio, mes.mes, 15, 10))],
    );
    await irAlMenu(tester, 'Movimientos');
  }

  Future<void> elegir(WidgetTester tester, String etiqueta, String opcion) async {
    await tester.tap(
      find
          .ancestor(
            of: find.text(etiqueta),
            matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
          )
          .last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcion).last);
    await tester.pumpAndSettle();
  }

  String texto(Key clave) => (find.byKey(clave).evaluate().single.widget as Text).data!;

  testWidgets('lista del mes con totales, filtros y búsqueda sin tildes', (tester) async {
    await abrir(tester);
    expect(find.text(mes.nombre), findsOneWidget);
    expect(find.text('Gasolina'), findsOneWidget);
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.text('Sueldo'), findsOneWidget);
    expect(find.text(r'+$1,350.00'), findsOneWidget);
    expect(texto(const Key('total_gastos')), r'Gastos: $57.50');
    expect(texto(const Key('total_ingresos')), r'Ingresos: $1,350.00');

    await elegir(tester, 'Categoría', 'Gasolina');
    expect(find.text('Supermercado'), findsNothing);
    expect(texto(const Key('total_gastos')), r'Gastos: $12.50');

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Buscar'), 'SEMANA');
    await tester.pumpAndSettle();
    expect(find.text('Supermercado'), findsOneWidget);
    expect(find.text('Gasolina'), findsNothing);

    await tester.enterText(find.widgetWithText(TextFormField, 'Buscar'), '');
    await tester.tap(find.byTooltip('Mes anterior'));
    await tester.pumpAndSettle();
    expect(find.text('No hay movimientos con estos filtros.'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('editar un monto actualiza el saldo y los totales', (tester) async {
    await abrir(tester);
    await elegir(tester, 'Cuenta', 'Prisma');
    expect(texto(const Key('saldo_cuenta_filtrada')), r'Saldo de Prisma: $2,292.50');

    await tester.tap(find.text('Gasolina'));
    await tester.pumpAndSettle();
    expect(find.text('Editar gasto'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '20');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text(r'−$20.00'), findsOneWidget);
    expect(texto(const Key('saldo_cuenta_filtrada')), r'Saldo de Prisma: $2,285.00');
    expect(texto(const Key('total_gastos')), r'Gastos: $65.00');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('un gasto borrado desaparece de los totales y del saldo, y se puede deshacer', (
    tester,
  ) async {
    await abrir(tester);
    await elegir(tester, 'Cuenta', 'Prisma');
    // Por su nombre y no por su lugar: los dos gastos son del mismo día y, creados en el mismo
    // milisegundo, su orden en la lista no está garantizado.
    await tester.tap(
      find.descendant(
        of: find.ancestor(of: find.text('Supermercado'), matching: find.byType(ListTile)),
        matching: find.byTooltip('Opciones del movimiento'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eliminar').last);
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar este movimiento?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.text('Supermercado'), findsNothing);
    expect(texto(const Key('total_gastos')), r'Gastos: $12.50');
    expect(texto(const Key('saldo_cuenta_filtrada')), r'Saldo de Prisma: $2,337.50');

    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.text('Supermercado'), findsOneWidget);
    expect(texto(const Key('total_gastos')), r'Gastos: $57.50');
    expect(texto(const Key('saldo_cuenta_filtrada')), r'Saldo de Prisma: $2,292.50');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('ajustar al saldo real crea un ajuste que no cuenta como gasto', (tester) async {
    await abrir(tester);
    await elegir(tester, 'Cuenta', 'Prisma');
    await tester.tap(find.text('Ajustar al saldo real'));
    await tester.pumpAndSettle();
    expect(find.textContaining(r'Según JJ Wallet: $2,292.50'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Saldo real según el banco'), '2302');
    await tester.pumpAndSettle();
    expect(find.textContaining(r'Se registrará un ajuste de +$9.50'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Ajustar'));
    await tester.pumpAndSettle();

    expect(find.textContaining(r'Se registró un ajuste de +$9.50'), findsOneWidget);
    expect(texto(const Key('saldo_cuenta_filtrada')), r'Saldo de Prisma: $2,302.00');
    expect(find.text('Ajuste de saldo'), findsOneWidget);
    expect(texto(const Key('total_gastos')), r'Gastos: $57.50', reason: 'el ajuste no es gasto');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('Cuentas muestra el saldo actual y permite ajustarlo desde el menú', (tester) async {
    await abrirAppDePrueba(tester, db);
    await irAlMenu(tester, 'Cuentas');
    expect(find.textContaining(r'saldo $2,292.50'), findsOneWidget);
    await tester.tap(find.byTooltip('Opciones de «Prisma»'));
    await tester.pumpAndSettle();
    expect(find.text('Ajustar al saldo real'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });
}
