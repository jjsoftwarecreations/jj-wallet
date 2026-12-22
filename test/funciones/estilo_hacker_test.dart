import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/cinta_registro.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/app/tema.dart';
import 'package:jj_wallet/compartido/hacker.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

import 'ayudantes.dart';

/// Estilo hacker (Hito 20): letra de terminal, prompt de Kali, cifras que se descifran, gráficos
/// que se mueven y la cinta de registro; todo lo animado se apaga en Ajustes o con «reducir
/// movimiento».
void main() {
  // Reloj fijo a mitad de mes: los movimientos de prueba ya ocurrieron.
  final hoy = Fecha(2026, 9, 15);
  final mes = hoy.periodo;
  final reloj = relojProvider.overrideWithValue(() => DateTime(2026, 9, 15, 10));
  late AppDatabase db;
  late String boreal;

  setUp(() async {
    db = AppDatabase.enMemoria();
    boreal = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Boreal'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: const Value(Dinero.centavos(100000)),
        fechaSaldoInicial: Value(mes.sumarMeses(-6).primerDia),
      ),
    )).valorOLanzar;
    final repo = RepositorioMovimientos(db);
    // Un gasto de supermercado por mes, creciente, y el sueldo de este mes.
    for (var i = 0; i < 6; i++) {
      await repo.registrar(
        NuevoMovimiento(
          libroId: IdsSemilla.libroPersonal,
          tipo: TipoMovimiento.gasto,
          fecha: mes.sumarMeses(i - 5).dia(5),
          monto: Dinero.centavos(10000 + i * 1500),
          cuentaOrigenId: boreal,
          categoriaId: idSemilla(0x1004),
        ),
      );
    }
    await repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.ingreso,
        fecha: mes.dia(10),
        monto: const Dinero.centavos(135000),
        cuentaDestinoId: boreal,
        categoriaId: IdsSemilla.categoriaSueldo,
      ),
    );
  });

  /// Cierra la app con los efectos encendidos: `pumpAndSettle` no terminaría.
  Future<void> cerrarConEfectos(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    final cierre = db.close();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await cierre;
  }

  bool efectosEn(WidgetTester tester) => EfectosHacker.de(tester.element(find.text('Hola')));

  test('el prompt nombra la pantalla y la barra de bloques mide el avance', () {
    expect(rutaDePrompt('Rol de pagos'), 'rol_de_pagos');
    expect(rutaDePrompt('Préstamo'), 'prestamo');
    expect(rutaDePrompt('Categorías'), 'categorias');
    expect(barraDeBloques(0), '[░░░░░░░░░░] 0%');
    expect(barraDeBloques(88), '[▓▓▓▓▓▓▓▓▓░] 88%');
    expect(barraDeBloques(100), '[▓▓▓▓▓▓▓▓▓▓] 100%');
    expect(
      barraDeBloques(140),
      '[▓▓▓▓▓▓▓▓▓▓] 140%',
      reason: 'pasado del tope, la barra no crece más',
    );
  });

  test('la cinta lee cada movimiento con su signo, su categoría y sus cuentas', () async {
    final repo = RepositorioMovimientos(db);
    final ahorro = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Ahorro'),
        tipo: const Value(TipoCuenta.ahorro),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(mes.primerDia),
      ),
    )).valorOLanzar;
    await repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.transferencia,
        fecha: mes.dia(12),
        monto: const Dinero.centavos(10000),
        cuentaOrigenId: boreal,
        cuentaDestinoId: ahorro,
      ),
    );
    final recientes = await repo.observarRecientes(3).first;
    final cuentas = {for (final c in await db.select(db.cuentas).get()) c.id: c.nombre};
    final categorias = {for (final c in await db.select(db.categorias).get()) c.id: c.nombre};
    expect(
      [
        for (final m in recientes)
          lineaDeRegistro(m, categorias: categorias, cuentas: cuentas).texto,
      ],
      [
        r'[>] 12/09 $100.00 · Boreal → Ahorro',
        r'[+] 10/09 +$1,350.00 · Sueldo → Boreal',
        r'[-] 05/09 -$175.00 · Supermercado · Boreal',
      ],
    );
  });

  testWidgets('una cifra se descifra de izquierda a derecha y termina en su valor exacto', (
    tester,
  ) async {
    const clave = Key('cifra');
    Widget cifra({required bool activos}) => Directionality(
      textDirection: TextDirection.ltr,
      child: EfectosHacker(
        activos: activos,
        child: const CifraDescifrada(r'$38,415.06', claveTexto: clave),
      ),
    );
    String mostrado() => tester.widget<Text>(find.byKey(clave)).data!;

    await tester.pumpWidget(cifra(activos: true));
    await tester.pump(const Duration(milliseconds: 300));
    final aMedias = mostrado();
    expect(aMedias, hasLength(10));
    expect(aMedias, matches(RegExp(r'^\$\d\d,\d\d\d\.\d\d$')), reason: 'solo bailan los dígitos');
    expect(aMedias.substring(0, 3), r'$38', reason: 'lo ya descifrado no cambia');
    await tester.pumpAndSettle();
    expect(mostrado(), r'$38,415.06');

    // Apagados, el valor está desde el primer cuadro.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(cifra(activos: false));
    expect(mostrado(), r'$38,415.06');
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('la app usa la letra de terminal, el prompt de Kali y la cinta de registro', (
    tester,
  ) async {
    await abrirAppDePrueba(tester, db, reemplazos: [reloj]);
    final tema = Theme.of(tester.element(find.text('Hola')));
    expect(tema.textTheme.bodyMedium?.fontFamily, TemaKali.fuente);
    expect(tema.textTheme.bodyMedium?.fontFamilyFallback, contains('Consolas'));
    expect(tema.scaffoldBackgroundColor, TemaKali.fondo);
    expect(find.textContaining('jj㉿wallet', findRichText: true), findsOneWidget);
    expect(find.textContaining('~/inicio', findRichText: true), findsOneWidget);
    expect(find.byType(CursorTerminal), findsOneWidget);
    expect(find.byKey(const Key('cinta_registro')), findsOneWidget);
    expect(find.text(r'[+] 10/09 +$1,350.00 · Sueldo → Boreal'), findsOneWidget);
    expect(efectosEn(tester), isFalse, reason: 'las pruebas los apagan');

    // Cada pantalla lleva el prompt con su nombre.
    await irAlMenu(tester, 'Rol de pagos');
    expect(find.textContaining('~/rol_de_pagos', findRichText: true), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('el Inicio grafica los últimos seis meses con los montos de la base', (tester) async {
    await abrirAppDePrueba(tester, db, reemplazos: [reloj]);
    final graficos = find.byKey(const Key('inicio_graficos'));
    expect(graficos, findsOneWidget);
    final barras = tester.widget<BarChart>(
      find.descendant(of: graficos, matching: find.byType(BarChart)),
    );
    // Por mes: [ingresos, gastos], en centavos.
    expect(
      [
        for (final g in barras.data.barGroups) [for (final b in g.barRods) b.toY.round()],
      ],
      [
        [0, 10000],
        [0, 11500],
        [0, 13000],
        [0, 14500],
        [0, 16000],
        [135000, 17500],
      ],
    );
    final dona = tester.widget<PieChart>(
      find.descendant(of: graficos, matching: find.byType(PieChart)),
    );
    expect(dona.data.sections.map((s) => s.value.round()), [82500], reason: 'todo es supermercado');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('con los efectos encendidos todo se mueve; el interruptor de Ajustes los apaga', (
    tester,
  ) async {
    await abrirAppDePrueba(tester, db, efectos: true, reemplazos: [reloj]);
    expect(efectosEn(tester), isTrue);
    expect(tester.hasRunningAnimations, isTrue, reason: 'el cursor parpadea y la cinta corre');
    // Las cifras ya terminaron de descifrarse y dicen lo que deben.
    expect(tester.widget<Text>(find.byKey(const Key('inicio_tienes'))).data, r'$1,525.00');

    // La cinta va dos veces seguidas para dar la vuelta sin saltos.
    expect(find.text(r'[+] 10/09 +$1,350.00 · Sueldo → Boreal'), findsNWidgets(2));

    await irAlMenu(tester, 'Ajustes', esperar: false);
    await tester.pump(const Duration(seconds: 1));
    final interruptor = find.byKey(const Key('ajuste_efectos'));
    expect(tester.widget<SwitchListTile>(interruptor).value, isTrue);
    await tester.tap(interruptor);
    // Apagados, la app se queda quieta: ahora sí termina `pumpAndSettle`.
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(interruptor).value, isFalse);
    expect(await RepositorioAjustes(db).leer(ClavesAjuste.efectos), '0');
    expect(tester.hasRunningAnimations, isFalse);
    expect(find.text(r'[+] 10/09 +$1,350.00 · Sueldo → Boreal'), findsOneWidget);

    await tester.tap(interruptor);
    await tester.pump(const Duration(seconds: 1));
    expect(await RepositorioAjustes(db).leer(ClavesAjuste.efectos), '1');
    expect(tester.hasRunningAnimations, isTrue);
    await cerrarConEfectos(tester);
  });

  testWidgets(
    'con «reducir movimiento» de Windows no se anima nada, aunque el ajuste esté encendido',
    (tester) async {
      reducirMovimiento(tester);
      await abrirAppDePrueba(tester, db, efectos: true, reemplazos: [reloj]);
      // Lo que tarda la base en responder; después, nada se mueve.
      await tester.pumpAndSettle();
      expect(efectosEn(tester), isFalse);
      expect(tester.widget<Text>(find.byKey(const Key('inicio_tienes'))).data, r'$1,525.00');
      expect(find.byType(CursorTerminal), findsOneWidget, reason: 'el cursor sigue, quieto');
      await irAlMenu(tester, 'Análisis');
      expect(find.byType(BarridoEscaner), findsWidgets);
      expect(tester.hasRunningAnimations, isFalse);
      await cerrarAppDePrueba(tester, db);
    },
  );
}
