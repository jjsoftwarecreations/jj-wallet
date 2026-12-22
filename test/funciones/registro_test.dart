import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/registro/formulario_registro.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';

import 'ayudantes.dart';

/// Teclado de la prueba. Cuenta cada acción: una tecla o combinación (Tab, Enter, Ctrl+N…)
/// cuenta 1, y escribir un dato completo («12.50», «gas») también cuenta 1.
class _Teclado {
  _Teclado(this.tester);

  final WidgetTester tester;
  int acciones = 0;

  Future<void> tecla(LogicalKeyboardKey tecla, {bool control = false}) async {
    acciones++;
    if (control) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    }
    await tester.sendKeyEvent(tecla);
    if (control) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    }
    await tester.pumpAndSettle();
  }

  Future<void> tab() => tecla(LogicalKeyboardKey.tab);

  Future<void> ctrlN() => tecla(LogicalKeyboardKey.keyN, control: true);

  /// Enter dentro de un campo de texto (llega como acción de la entrada de texto).
  Future<void> enter() async {
    acciones++;
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  /// Escribe un dato en el campo con el foco (reemplaza lo que haya, como al escribir sobre un
  /// texto seleccionado).
  Future<void> escribir(String texto) async {
    acciones++;
    tester.testTextInput.enterText(texto);
    await tester.pumpAndSettle();
  }

  /// Acciones usadas desde la última llamada.
  int tomar() {
    final n = acciones;
    acciones = 0;
    return n;
  }
}

void main() {
  late AppDatabase db;
  late String prisma;

  final gasolina = idSemilla(0x1001);
  final restaurantes = idSemilla(0x1003);
  final minivan = idSemilla(0x0303);
  final luna = idSemilla(0x0301);

  setUp(() async {
    db = AppDatabase.enMemoria();
    prisma = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
    final atajos = RepositorioAtajos(db);
    await atajos.crear(
      AtajosCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Gasolina Minivan'),
        categoriaId: Value(gasolina),
        monto: const Value(Dinero.centavos(2000)),
        cuentaId: Value(prisma),
        perfilId: Value(minivan),
      ),
    );
    await atajos.crear(
      AtajosCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Almuerzo'),
        categoriaId: Value(restaurantes),
      ),
    );
  });

  Future<List<Movimiento>> guardados() =>
      (db.select(db.movimientos)..orderBy([(m) => OrderingTerm(expression: m.id)])).get();

  testWidgets('5 gastos seguidos solo con el teclado y resumen por categoría', (tester) async {
    await abrirAppDePrueba(tester, db);
    final t = _Teclado(tester);
    final hoy = Fecha.hoy();

    await t.ctrlN();
    expect(find.byType(FormularioRegistro), findsOneWidget);

    // 1. Gasto normal, la primera vez: todavía no hay cuenta recordada, así que se elige.
    await t.tab();
    await t.escribir('12.50');
    await t.tab();
    await t.escribir('gas');
    expect(find.text('Gasolina'), findsWidgets, reason: 'sugerencia sin tildes por prefijo');
    await t.enter(); // elige Gasolina y pasa a la cuenta
    await t.escribir('pris');
    await t.enter(); // elige Prisma y pasa al perfil
    await t.enter(); // guarda
    expect(t.tomar(), 9);
    expect(find.text('En este lote: 1'), findsOneWidget);

    // 2. Atajo por número, con monto: 3 acciones dentro del lote.
    await t.escribir('1');
    await t.enter(); // llena todo
    await t.enter(); // guarda
    expect(t.tomar(), 3);

    // 3. Atajo por nombre, sin monto: se escribe el monto.
    await t.escribir('alm');
    await t.enter();
    await t.escribir('8,75');
    await t.enter();
    expect(t.tomar(), 4);

    // 4. El día anterior (↓) y cuenta recordada: 7 acciones.
    await t.tecla(LogicalKeyboardKey.arrowDown);
    expect(find.text(hoy.sumarDias(-1).larga), findsOneWidget);
    await t.tab();
    await t.escribir('45');
    await t.tab();
    await t.escribir('super');
    await t.enter(); // elige Supermercado y pasa a la cuenta (ya recordada)
    await t.enter(); // guarda
    expect(t.tomar(), 7);

    // 5. Con perfil: Tab desde la cuenta hasta el perfil.
    await t.tab();
    await t.escribir('15');
    await t.tab();
    await t.escribir('masc');
    await t.enter();
    await t.tab();
    await t.escribir('lu');
    await t.enter(); // elige Luna y pasa a la nota
    await t.enter(); // guarda
    expect(t.tomar(), 9);
    expect(find.text('En este lote: 5'), findsOneWidget);

    // Esc cierra y muestra el resumen del lote.
    await t.tecla(LogicalKeyboardKey.escape);
    expect(find.text('Resumen del lote'), findsOneWidget);
    expect(find.text('Registraste 5 movimientos.'), findsOneWidget);
    // El Inicio de atrás también nombra las categorías (la dona, Hito 20): solo en el resumen.
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Supermercado')),
      findsOneWidget,
    );
    expect(find.text('Gasolina (2)'), findsOneWidget);
    expect(find.text(r'$32.50'), findsOneWidget);
    expect(find.text(r'$45.00'), findsOneWidget);
    expect(find.text(r'$8.75'), findsOneWidget);
    expect(find.text(r'$15.00'), findsOneWidget);
    // El Inicio de atrás también muestra lo gastado en el mes: se busca solo en el resumen.
    expect(
      find.descendant(of: find.byType(AlertDialog), matching: find.text(r'$101.25')),
      findsOneWidget,
      reason: 'total de gastos',
    );
    await t.tecla(LogicalKeyboardKey.enter); // «Listo»
    expect(find.text('Resumen del lote'), findsNothing);

    final movimientos = await guardados();
    expect(
      movimientos.map((m) => (m.tipo, m.monto.centavos, m.fecha, m.cuentaOrigenId, m.perfilId)),
      [
        (TipoMovimiento.gasto, 1250, hoy, prisma, null),
        (TipoMovimiento.gasto, 2000, hoy, prisma, minivan),
        (TipoMovimiento.gasto, 875, hoy, prisma, null),
        (TipoMovimiento.gasto, 4500, hoy.sumarDias(-1), prisma, null),
        (TipoMovimiento.gasto, 1500, hoy.sumarDias(-1), prisma, luna),
      ],
    );
    expect(await RepositorioAjustes(db).ultimaCuenta(IdsSemilla.libroPersonal), prisma);
    await cerrarAppDePrueba(tester, db);
  });

  group('conteo de teclas desde cero (Ctrl+N incluido), con la cuenta ya recordada', () {
    setUp(() => RepositorioAjustes(db).recordarCuenta(IdsSemilla.libroPersonal, prisma));

    testWidgets('gasto con atajo: 4 acciones', (tester) async {
      await abrirAppDePrueba(tester, db);
      final t = _Teclado(tester);
      await t.ctrlN();
      await t.escribir('1');
      await t.enter();
      await t.enter();
      expect(t.tomar(), 4);
      expect((await guardados()).single.monto, const Dinero.centavos(2000));
      await t.tecla(LogicalKeyboardKey.escape);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('gasto normal: 7 acciones', (tester) async {
      await abrirAppDePrueba(tester, db);
      final t = _Teclado(tester);
      await t.ctrlN();
      await t.tab();
      await t.escribir('12,50');
      await t.tab();
      await t.escribir('gas');
      await t.enter();
      await t.enter();
      expect(t.tomar(), 7);
      final m = (await guardados()).single;
      expect((m.monto.centavos, m.categoriaId, m.cuentaOrigenId), (1250, gasolina, prisma));
      await t.tecla(LogicalKeyboardKey.escape);
      await cerrarAppDePrueba(tester, db);
    });
  });

  testWidgets('transferencia e ingreso con Ctrl+T y Ctrl+I; Ctrl+↑ adelanta una semana', (
    tester,
  ) async {
    await RepositorioAjustes(db).recordarCuenta(IdsSemilla.libroPersonal, prisma);
    await abrirAppDePrueba(tester, db);
    final t = _Teclado(tester);
    await t.ctrlN();

    await t.tecla(LogicalKeyboardKey.keyT, control: true);
    expect(find.text('Hacia la cuenta'), findsOneWidget);
    await t.tab();
    await t.escribir('40');
    await t.tab(); // «Desde»: Prisma ya recordada
    await t.tab();
    await t.escribir('efec');
    await t.enter(); // elige Efectivo y pasa a la nota
    await t.enter(); // guarda

    await t.tecla(LogicalKeyboardKey.keyI, control: true);
    await t.tecla(LogicalKeyboardKey.arrowUp, control: true);
    expect(find.text(Fecha.hoy().sumarDias(7).larga), findsOneWidget);
    await t.tab();
    await t.escribir('1350');
    await t.tab();
    await t.escribir('suel');
    await t.enter();
    await t.enter();

    final movimientos = await guardados();
    expect(
      movimientos.map((m) => (m.tipo, m.monto.centavos, m.cuentaOrigenId, m.cuentaDestinoId)),
      [
        (TipoMovimiento.transferencia, 4000, prisma, IdsSemilla.cuentaEfectivo),
        (TipoMovimiento.ingreso, 135000, null, prisma),
      ],
    );
    expect(movimientos.last.fecha, Fecha.hoy().sumarDias(7));
    await t.tecla(LogicalKeyboardKey.escape);
    expect(find.text('Transferencias'), findsOneWidget);
    expect(find.text('Ingreso · Sueldo'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('los errores se explican y llevan el foco al campo que falta', (tester) async {
    await abrirAppDePrueba(tester, db);
    final t = _Teclado(tester);
    await t.ctrlN();
    await t.tab();
    await t.enter();
    expect(find.text('Escribe un monto.'), findsOneWidget);
    await t.escribir('10');
    await t.enter();
    expect(find.text('Elige una categoría.'), findsOneWidget);
    await t.escribir('rest');
    await t.enter();
    await t.enter();
    expect(find.text('Elige con qué cuenta o medio pagaste.'), findsOneWidget);
    expect(await guardados(), isEmpty);

    // Esc sin nada guardado cierra sin resumen.
    await t.tecla(LogicalKeyboardKey.escape);
    expect(find.byType(FormularioRegistro), findsNothing);
    expect(find.text('Resumen del lote'), findsNothing);
    await cerrarAppDePrueba(tester, db);
  });
}
