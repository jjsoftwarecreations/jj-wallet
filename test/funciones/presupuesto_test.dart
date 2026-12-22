import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/app.dart';
import 'package:jj_wallet/app/controlador_sesion.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/presupuesto/pantalla_presupuesto.dart';
import 'package:jj_wallet/motores/presupuesto.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;
  late String banco;
  final gasolina = idSemilla(0x1001);
  final mes = Periodo.actual();

  setUp(() async {
    db = AppDatabase.enMemoria();
    banco = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        fechaSaldoInicial: Value(mes.primerDia),
      ),
    )).valorOLanzar;
    await RepositorioAjustes(db).recordarCuenta(IdsSemilla.libroPersonal, banco);
  });

  Future<void> gasto(int centavos) async => (await RepositorioMovimientos(db).registrar(
    NuevoMovimiento(
      libroId: IdsSemilla.libroPersonal,
      tipo: TipoMovimiento.gasto,
      fecha: mes.dia(2),
      monto: Dinero.centavos(centavos),
      cuentaOrigenId: banco,
      categoriaId: gasolina,
    ),
  )).valorOLanzar;

  Future<void> irA(WidgetTester tester, String seccion) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion)),
    );
    await tester.pumpAndSettle();
  }

  /// Color del semáforo con el tema que está usando la app (claro u oscuro).
  Color color(WidgetTester tester, Semaforo s) =>
      colorSemaforo(s, Theme.of(tester.element(find.byType(Scaffold).first)).colorScheme);

  Color colorBarra(WidgetTester tester) =>
      tester.widget<LinearProgressIndicator>(find.byKey(ValueKey('barra_$gasolina'))).color!;

  testWidgets('poner un tope y ver la barra pasar de verde a amarillo y rojo', (tester) async {
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Presupuesto');
    expect(find.text(mes.nombre), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.ancestor(of: find.text('Gasolina'), matching: find.byType(ListTile)),
        matching: find.text('Poner tope'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Rige desde ${mes.nombre} en adelante'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Tope mensual'), '100');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect(find.text(r'$0.00 de $100.00'), findsOneWidget);
    expect(find.text(r'Quedan $100.00'), findsOneWidget);
    expect(colorBarra(tester), color(tester, Semaforo.verde));

    await tester.runAsync(() => gasto(8000));
    await tester.pumpAndSettle();
    expect(find.text(r'$80.00 de $100.00'), findsOneWidget);
    expect(colorBarra(tester), color(tester, Semaforo.amarillo), reason: '80 % exacto es amarillo');

    await tester.runAsync(() => gasto(2001));
    await tester.pumpAndSettle();
    expect(find.text(r'Se pasó por $0.01'), findsOneWidget);
    expect(find.text(r'$0.01'), findsOneWidget, reason: 'resumen: pasado por un centavo');
    expect(colorBarra(tester), color(tester, Semaforo.rojo));
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('quitar el presupuesto desde este mes', (tester) async {
    await RepositorioPresupuestos(db).fijar(gasolina, mes, const Dinero.centavos(10000));
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Presupuesto');
    await tester.tap(find.text('Gasolina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quitar desde ${mes.nombre}'));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('barra_$gasolina')), findsNothing);
    expect(
      find.descendant(
        of: find.ancestor(of: find.text('Gasolina'), matching: find.byType(ListTile)),
        matching: find.text('Poner tope'),
      ),
      findsOneWidget,
    );
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('al registrar un gasto con Ctrl+N avisa cuánto queda o cuánto se pasó', (
    tester,
  ) async {
    await RepositorioPresupuestos(db).fijar(gasolina, mes, const Dinero.centavos(10000));
    await abrirAppDePrueba(tester, db);

    Future<void> registrar(String monto) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText(monto);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      tester.testTextInput.enterText('gas');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    await registrar('50');
    expect(find.byKey(const Key('aviso_presupuesto')), findsNothing, reason: 'sigue en verde');
    await registrar('35');
    expect(find.text(r'En Gasolina te quedan $15.00'), findsOneWidget);
    await registrar('40');
    expect(find.text(r'Gasolina se pasó por $25.00'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('el menú lateral cabe en la ventana por defecto (1280×720) sin desbordar', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      crearApp(
        reemplazos: [
          controladorSesionProvider.overrideWith(() => ControladorPrueba(db)),
          sinEfectos,
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.dragUntilVisible(
      find.text('Ajustes'),
      find.byType(NavigationRail),
      const Offset(0, -100),
    );
    expect(find.text('Ajustes'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });
}
