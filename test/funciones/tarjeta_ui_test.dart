import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_tarjetas.dart';

import 'ayudantes.dart';

Dinero d(int unidades) => Dinero.unidades(unidades);

void main() {
  late AppDatabase db;
  late String visa;
  final personal = IdsSemilla.libroPersonal;
  final ropa = idSemilla(0x100E);

  setUp(() async {
    db = AppDatabase.enMemoria();
    final cuentas = RepositorioCuentas(db);
    await cuentas.crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(d(2000)),
        fechaSaldoInicial: Value(Fecha(2026, 1, 1)),
      ),
    );
    visa = (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: const Value('Visa'),
        tipo: const Value(TipoCuenta.tarjetaCredito),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(Fecha(2026, 1, 1)),
        diaCorte: const Value(20),
        diaPago: const Value(5),
      ),
    )).valorOLanzar;
  });

  /// Una compra diferida de $600 a 3 meses al 12 % y una compra normal de $50 (ciclo de octubre).
  Future<String> sembrarCompras() async {
    final id = (await RepositorioTarjetas(db).registrarCompraDiferida(
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 10, 10),
        monto: d(600),
        cuentaOrigenId: visa,
        categoriaId: ropa,
        nota: 'Chompa',
      ),
      cuotas: 3,
      tasaAnual: const Tasa.ppm(120000),
    )).valorOLanzar;
    await RepositorioMovimientos(db).registrar(
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 9, 25),
        monto: d(50),
        cuentaOrigenId: visa,
        categoriaId: ropa,
      ),
    );
    return id;
  }

  Future<void> abrir(WidgetTester tester, DateTime ahora) =>
      abrirAppDePrueba(tester, db, reemplazos: [relojProvider.overrideWithValue(() => ahora)]);

  Future<void> irA(WidgetTester tester, String seccion) async {
    final destino = find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion));
    await tester.ensureVisible(destino);
    await tester.tap(destino);
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, Finder boton) async {
    await tester.ensureVisible(boton);
    await tester.tap(boton);
    await tester.pumpAndSettle();
  }

  String texto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(ValueKey(clave))).data!;

  testWidgets('en el registro, «Diferir» aparece solo con tarjeta y arma el calendario', (
    tester,
  ) async {
    await abrir(tester, DateTime.now());
    Future<void> tecla(LogicalKeyboardKey k, {bool control = false}) async {
      if (control) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      }
      await tester.sendKeyEvent(k);
      if (control) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      }
      await tester.pumpAndSettle();
    }

    Future<void> escribir(String t) async {
      tester.testTextInput.enterText(t);
      await tester.pumpAndSettle();
    }

    Future<void> enter() async {
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await tecla(LogicalKeyboardKey.keyN, control: true);
    await tecla(LogicalKeyboardKey.tab);
    await escribir('600');
    await tecla(LogicalKeyboardKey.tab);
    await escribir('ropa');
    await enter(); // elige Ropa y pasa a la cuenta
    await escribir('pris');
    await enter();
    expect(find.byKey(const Key('diferir')), findsNothing, reason: 'Prisma no es tarjeta');

    // Vuelve a la cuenta y elige la Visa.
    await tester.enterText(find.widgetWithText(TextField, 'Cuenta o medio de pago'), 'visa');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Visa').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('diferir')), findsOneWidget);
    await tocar(tester, find.byKey(const Key('diferir')));
    await tester.enterText(find.widgetWithText(TextField, 'Cuotas'), '6');
    await tocar(tester, find.text('Guardar (Enter)'));
    expect(find.textContaining('Ropa (diferido en 6 cuotas)'), findsOneWidget);
    expect(find.byKey(const Key('diferir')), findsOneWidget);
    expect(
      tester.widget<Checkbox>(find.byKey(const Key('diferir'))).value,
      isFalse,
      reason: 'se desmarca para el siguiente registro',
    );

    final compra = (await RepositorioTarjetas(db).comprasDiferidas(visa)).single;
    expect((compra.movimiento.monto, compra.cuotas.length), (d(600), 6));
    expect(compra.cuotas.map((c) => c.capital), everyElement(d(100)));
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('estado de cuenta del ciclo y registrar el pago', (tester) async {
    await sembrarCompras();
    await abrir(tester, DateTime(2026, 10, 25, 10));
    await irA(tester, 'Tarjeta');
    expect(texto(tester, 'tarjeta_fechas'), 'Cortó el 20/10/2026 · se paga hasta el 05/11/2026');
    expect(texto(tester, 'tarjeta_consumos'), r'$50.00');
    expect(texto(tester, 'tarjeta_cuotas'), r'$200.00');
    expect(texto(tester, 'tarjeta_intereses'), r'$6.00');
    expect(texto(tester, 'tarjeta_total'), r'$256.00');
    expect(texto(tester, 'tarjeta_por_pagar'), r'$256.00');
    expect(find.textContaining('en 3 cuotas con interés · cobradas 0 de 3'), findsOneWidget);

    await tocar(tester, find.text('Registrar pago de tarjeta'));
    expect(find.text('256.00'), findsOneWidget, reason: 'prellenado con lo que falta');
    await tocar(tester, find.widgetWithText(FilledButton, 'Registrar pago'));
    expect(texto(tester, 'tarjeta_pagos'), r'$256.00');
    expect(texto(tester, 'tarjeta_por_pagar'), r'$0.00');

    // El ciclo siguiente sigue abierto.
    await tocar(tester, find.byTooltip('Mes siguiente'));
    expect(texto(tester, 'tarjeta_fechas'), 'Corta el 20/11/2026 · se paga hasta el 05/12/2026');
    expect(texto(tester, 'tarjeta_cuotas'), r'$200.00');
    expect(texto(tester, 'tarjeta_intereses'), r'$4.00');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('Pendientes avisa 5 días antes del pago y el aviso se va al pagar', (tester) async {
    await sembrarCompras();
    await abrir(tester, DateTime(2026, 10, 31, 10));
    final aviso = find.byKey(ValueKey('tarjeta_pago_$visa'));
    expect(aviso, findsOneWidget);
    expect(find.text(r'Paga $256.00 de Visa'), findsOneWidget);
    expect(
      find.text('El ciclo que cortó el 20/10/2026 vence en 5 días (05/11/2026).'),
      findsOneWidget,
    );
    await tocar(tester, find.descendant(of: aviso, matching: find.text('Registrar pago')));
    await tocar(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Registrar pago'),
      ),
    );
    expect(aviso, findsNothing);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('en Movimientos, la compra diferida no se edita', (tester) async {
    await RepositorioTarjetas(db).registrarCompraDiferida(
      NuevoMovimiento(
        libroId: personal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha.hoy(),
        monto: d(600),
        cuentaOrigenId: visa,
        categoriaId: ropa,
      ),
      cuotas: 3,
      tasaAnual: Tasa.cero,
    );
    await abrir(tester, DateTime.now());
    await irA(tester, 'Movimientos');
    await tocar(tester, find.text('Ropa'));
    expect(find.textContaining('Es una compra diferida'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });
}
