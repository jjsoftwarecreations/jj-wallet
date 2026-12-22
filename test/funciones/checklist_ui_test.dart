import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_checklist.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;
  late String banco;
  late String ahorro;
  final mes = Periodo.actual();

  setUp(() async {
    db = AppDatabase.enMemoria();
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String nombre, int saldo) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: Value(nombre),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(Dinero.centavos(saldo)),
        fechaSaldoInicial: Value(mes.primerDia),
      ),
    )).valorOLanzar;
    banco = await cuenta('Prisma', 200000);
    ahorro = await cuenta('Ahorro Minivan', 30000);
  });

  Future<void> irA(WidgetTester tester, String seccion) async {
    await tester.ensureVisible(
      find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion)),
    );
    await tester.tap(
      find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion)),
    );
    await tester.pumpAndSettle();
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

  testWidgets('crear un pago recurrente, pagarlo con el monto corregido, desmarcarlo y omitirlo', (
    tester,
  ) async {
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Pagos del mes');
    expect(find.textContaining('No hay pagos para este mes'), findsOneWidget);

    await tester.tap(find.text('Pagos recurrentes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuevo pago recurrente'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Nombre'), 'Internet');
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '35');
    await tester.enterText(find.widgetWithText(TextFormField, 'Día (opcional)'), '5');
    await elegir(tester, 'Desde la cuenta', 'Prisma');
    await elegir(tester, 'Categoría', 'Internet y teléfono');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Internet'), findsOneWidget);

    await tester.tap(find.text('Este mes'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 1 pagados'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Pagar'));
    await tester.pumpAndSettle();
    expect(find.text('Pagar «Internet»'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Monto'), findsOneWidget);
    expect(find.text('35.00'), findsOneWidget, reason: 'prellenado');
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '36.20');
    await tester.tap(find.widgetWithText(FilledButton, 'Marcar como pagado'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 1 pagados'), findsOneWidget);
    expect(find.textContaining('Pagado · Día 5'), findsOneWidget);
    final pagado = await db.select(db.movimientos).getSingle();
    expect((pagado.monto, pagado.nota), (const Dinero.centavos(3620), 'Internet'));

    await tester.tap(find.text('Desmarcar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Desmarcar'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 1 pagados'), findsOneWidget);
    expect(await RepositorioMovimientos(db).vigentes(), isEmpty, reason: 'se borró el pago');

    await tester.tap(find.text('Omitir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Omitido este mes'), findsOneWidget);
    expect(find.text('0 de 0 pagados'), findsOneWidget, reason: 'lo omitido no cuenta');
    await tester.tap(find.text('Reactivar'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 1 pagados'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('la meta sube al pagar su ítem', (tester) async {
    final meta = (await RepositorioMetas(db).crear(
      MetasAhorroCompanion(
        nombre: const Value('Llantas'),
        cuentaId: Value(ahorro),
        objetivo: const Value(Dinero.centavos(100000)),
        aporteMensual: const Value(Dinero.centavos(10000)),
      ),
    )).valorOLanzar;
    await RepositorioPagosRecurrentes(db).crear(
      PagosRecurrentesCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Ahorro llantas'),
        monto: const Value(Dinero.centavos(10000)),
        cuentaOrigenId: Value(banco),
        metaAhorroId: Value(meta),
      ),
    );
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Metas');
    expect(find.text(r'$300.00 de $1,000.00 en Ahorro Minivan'), findsOneWidget);
    expect(find.textContaining('30 % · faltan'), findsOneWidget);

    await irA(tester, 'Pagos del mes');
    await tester.tap(find.widgetWithText(FilledButton, 'Pagar'));
    await tester.pumpAndSettle();
    expect(find.text('Hacia la cuenta'), findsOneWidget, reason: 'un ahorro es transferencia');
    await tester.tap(find.widgetWithText(FilledButton, 'Marcar como pagado'));
    await tester.pumpAndSettle();

    await irA(tester, 'Metas');
    expect(find.text(r'$400.00 de $1,000.00 en Ahorro Minivan'), findsOneWidget);
    expect(find.textContaining(r'40 % · faltan $600.00'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('Pendientes muestra los pagos del mes a partir del día 5', (tester) async {
    await RepositorioPagosRecurrentes(db).crear(
      PagosRecurrentesCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Arriendo'),
        monto: const Value(Dinero.centavos(40000)),
        cuentaOrigenId: Value(banco),
        categoriaId: Value(idSemilla(0x1005)),
      ),
    );
    await RepositorioChecklist(db).generar(mes);
    await abrirAppDePrueba(tester, db);
    final esperado = mostrarPagosPendientes(Fecha.hoy()) ? findsOneWidget : findsNothing;
    expect(find.byKey(const Key('tarjeta_pagos_pendientes')), esperado);
    if (mostrarPagosPendientes(Fecha.hoy())) {
      expect(find.text('Tienes 1 pago pendiente de ${mes.nombre}'), findsOneWidget);
      expect(find.text('Arriendo'), findsOneWidget);
    }
    await cerrarAppDePrueba(tester, db);
  });
}
