import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/inicio/pantalla_inicio.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_checklist.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';

import 'ayudantes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late String banco;
  late String ahorro;
  final personal = IdsSemilla.libroPersonal;
  final gasolina = idSemilla(0x1001);
  final restaurantes = idSemilla(0x1003);
  final internet = idSemilla(0x1007);
  final mascotas = idSemilla(0x1008);
  final ropa = idSemilla(0x100E);
  final luna = idSemilla(0x0301);
  final bolita = idSemilla(0x0302);
  final minivan = idSemilla(0x0303);
  final hoy = DateTime.now();
  final mes = Periodo(hoy.year, hoy.month);

  /// Fija el reloj de la app en un día del mes actual.
  Override dia(int dia, {Periodo? periodo}) {
    final p = periodo ?? mes;
    return relojProvider.overrideWithValue(() => DateTime(p.anio, p.mes, dia, 10));
  }

  setUp(() async {
    db = AppDatabase.enMemoria();
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String nombre, TipoCuenta tipo, int saldo) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(personal),
        nombre: Value(nombre),
        tipo: Value(tipo),
        saldoInicial: Value(d(saldo)),
        fechaSaldoInicial: Value(Fecha(2020, 1, 1)),
      ),
    )).valorOLanzar;
    banco = await cuenta('Prisma', TipoCuenta.banco, 200000);
    ahorro = await cuenta('Ahorro Minivan', TipoCuenta.ahorro, 30000);
  });

  Future<String> gasto(
    int centavos,
    String categoria, {
    Fecha? fecha,
    String? cuenta,
    String? perfil,
  }) async => (await RepositorioMovimientos(db).registrar(
    NuevoMovimiento(
      libroId: personal,
      tipo: TipoMovimiento.gasto,
      fecha: fecha ?? mes.dia(2),
      monto: d(centavos),
      cuentaOrigenId: cuenta ?? banco,
      categoriaId: categoria,
      perfilId: perfil,
    ),
  )).valorOLanzar;

  Future<void> pagoInternet() async {
    await RepositorioPagosRecurrentes(db).crear(
      PagosRecurrentesCompanion(
        libroId: Value(personal),
        nombre: const Value('Internet'),
        monto: const Value(Dinero.centavos(3500)),
        cuentaOrigenId: Value(banco),
        categoriaId: Value(internet),
        diaSugerido: const Value(5),
      ),
    );
    await RepositorioChecklist(db).generar(mes);
  }

  /// Sin sueldo ni respaldo pendientes: el panel solo depende de los pagos.
  Future<void> sinOtrosPendientes() async {
    final ajustes = RepositorioAjustes(db);
    await ajustes.guardar(ClavesAjuste.mesArranque, mes.siguiente.iso);
    // Reciente para el reloj de cualquier prueba del mes (no el «ahora» real: los primeros días
    // del mes quedaría a más de 7 días del día 10 fijado y contaría como pendiente).
    await ajustes.registrarRespaldo(DateTime(mes.anio, mes.mes, mes.diasEnMes, 12));
  }

  Future<void> irA(WidgetTester tester, String seccion) async {
    final destino = find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion));
    await tester.ensureVisible(destino);
    await tester.tap(destino);
    await tester.pumpAndSettle();
  }

  String texto(WidgetTester tester, Key clave) => tester.widget<Text>(find.byKey(clave)).data!;

  group('panel Pendientes', () {
    testWidgets('antes del día 5 no muestra los pagos: todo al día', (tester) async {
      await pagoInternet();
      await sinOtrosPendientes();
      await abrirAppDePrueba(tester, db, reemplazos: [dia(3)]);
      expect(find.byType(PantallaInicio), findsOneWidget, reason: 'primera pantalla');
      expect(find.byKey(const Key('todo_al_dia')), findsOneWidget);
      expect(find.byKey(const Key('tarjeta_pagos_pendientes')), findsNothing);
      expect(find.byKey(const Key('numero_pendientes')), findsNothing);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('desde el día 5 muestra el pago, se paga desde el panel y desaparece', (
      tester,
    ) async {
      await pagoInternet();
      await sinOtrosPendientes();
      await abrirAppDePrueba(tester, db, reemplazos: [dia(10)]);
      expect(find.byKey(const Key('tarjeta_pagos_pendientes')), findsOneWidget);
      expect(find.text('Tienes 1 pago pendiente de ${mes.nombre}'), findsOneWidget);
      expect(find.text(r'$35.00 · Día 5'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const Key('numero_pendientes')), matching: find.text('1')),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Pagar'));
      await tester.pumpAndSettle();
      expect(find.text('Pagar «Internet»'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Marcar como pagado'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('tarjeta_pagos_pendientes')), findsNothing);
      expect(find.byKey(const Key('todo_al_dia')), findsOneWidget);
      expect(find.byKey(const Key('numero_pendientes')), findsNothing);
      expect(await RepositorioMovimientos(db).vigentes(), hasLength(1));
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('reúne sueldo, pagos y respaldo en orden; el menú los cuenta', (tester) async {
      await pagoInternet();
      await abrirAppDePrueba(tester, db, reemplazos: [dia(10)]);
      final sueldo = find.byKey(const Key('tarjeta_sueldo'));
      final pagos = find.byKey(const Key('tarjeta_pagos_pendientes'));
      final respaldo = find.byKey(const Key('recordatorio_respaldo'));
      expect(find.text('Carga tu rol ${Periodo.actual().anio}'), findsOneWidget);
      expect(find.text('Aún no has creado un respaldo'), findsOneWidget);
      expect(tester.getTopLeft(sueldo).dy, lessThan(tester.getTopLeft(pagos).dy));
      expect(tester.getTopLeft(pagos).dy, lessThan(tester.getTopLeft(respaldo).dy));
      expect(
        find.descendant(of: find.byKey(const Key('numero_pendientes')), matching: find.text('3')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('todo_al_dia')), findsNothing);
      await cerrarAppDePrueba(tester, db);
    });
  });

  testWidgets(
    'el resumen del mes muestra disponible, categorías, medios, pagos, metas y perfiles',
    (tester) async {
      await RepositorioPresupuestos(db).fijar(gasolina, mes, d(10000));
      await gasto(8500, gasolina, perfil: minivan);
      await gasto(4000, restaurantes, cuenta: IdsSemilla.cuentaEfectivo);
      await gasto(2550, mascotas, perfil: luna);
      await gasto(99900, ropa, fecha: mes.anterior.dia(10)); // otro mes
      await RepositorioMovimientos(db).registrar(
        NuevoMovimiento(
          libroId: personal,
          tipo: TipoMovimiento.transferencia,
          fecha: mes.dia(3),
          monto: d(20000),
          cuentaOrigenId: banco,
          cuentaDestinoId: ahorro,
        ),
      ); // no es gasto, pero sube la meta
      final llantas = (await RepositorioMetas(db).crear(
        MetasAhorroCompanion(
          nombre: const Value('Llantas'),
          cuentaId: Value(ahorro),
          objetivo: const Value(Dinero.centavos(100000)),
        ),
      )).valorOLanzar;
      await pagoInternet();

      await abrirAppDePrueba(tester, db, reemplazos: [dia(15)]);
      await irA(tester, 'Resumen');
      expect(find.text(mes.nombre), findsOneWidget);

      expect(find.text('Te quedan'), findsOneWidget);
      expect(texto(tester, const Key('resumen_disponible')), r'$15.00');
      expect(texto(tester, const Key('resumen_gasto_total')), r'$150.50');
      expect(find.text(r'Incluye $65.50 en categorías sin presupuesto.'), findsOneWidget);

      expect(texto(tester, ValueKey('resumen_categoria_$gasolina')), r'$85.00 de $100.00');
      expect(texto(tester, ValueKey('resumen_categoria_$restaurantes')), r'$40.00');
      expect(texto(tester, ValueKey('resumen_categoria_$mascotas')), r'$25.50');
      expect(find.byKey(ValueKey('resumen_categoria_$ropa')), findsNothing);

      expect(texto(tester, ValueKey('resumen_medio_$banco')), r'$110.50');
      expect(texto(tester, ValueKey('resumen_medio_${IdsSemilla.cuentaEfectivo}')), r'$40.00');
      expect(find.text('Prisma · 73 %'), findsOneWidget);

      expect(texto(tester, const Key('resumen_checklist')), '0 de 1 pagados');
      expect(find.text('Por pagar: Internet'), findsOneWidget);
      expect(texto(tester, ValueKey('resumen_meta_$llantas')), r'$500.00 de $1,000.00');
      expect(texto(tester, ValueKey('resumen_perfil_$minivan')), r'$85.00');
      expect(texto(tester, ValueKey('resumen_perfil_$luna')), r'$25.50');
      expect(texto(tester, ValueKey('resumen_perfil_$bolita')), r'$0.00');

      // En vivo: otro gasto en gasolina pasa el presupuesto.
      await gasto(2000, gasolina);
      await tester.pumpAndSettle();
      expect(find.text('Te pasaste por'), findsOneWidget);
      expect(texto(tester, const Key('resumen_disponible')), r'$5.00');
      expect(texto(tester, const Key('resumen_gasto_total')), r'$170.50');

      await tester.tap(find.byTooltip('Mes anterior'));
      await tester.pumpAndSettle();
      expect(texto(tester, const Key('resumen_gasto_total')), r'$999.00');
      expect(find.text('No hay presupuesto para este mes.'), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    },
  );

  testWidgets('perfiles: costo del mes, del año, promedio y desglose; administrar en su pestaña', (
    tester,
  ) async {
    final septiembre = Periodo(2026, 9);
    await gasto(3000, mascotas, perfil: luna, fecha: Fecha(2026, 9, 4));
    await gasto(2000, mascotas, perfil: luna, fecha: Fecha(2026, 3, 8));
    await gasto(1000, idSemilla(0x100A), perfil: luna, fecha: Fecha(2026, 9, 6)); // Salud
    await gasto(4000, gasolina, perfil: minivan, fecha: Fecha(2026, 9, 1));
    await RepositorioAjustes(db).guardar(ClavesAjuste.mesArranque, '2026-07');

    await abrirAppDePrueba(tester, db, reemplazos: [dia(15, periodo: septiembre)]);
    await irA(tester, 'Perfiles');
    expect(find.text(septiembre.nombre), findsWidgets);
    expect(texto(tester, ValueKey('costo_mes_$luna')), r'$40.00');
    expect(texto(tester, ValueKey('costo_anio_$luna')), r'$60.00');
    expect(
      texto(tester, ValueKey('costo_promedio_$luna')),
      r'$8.57',
      reason: r'$60 ÷ 7 meses (de marzo, su primer gasto, a septiembre)',
    );
    expect(find.text('Promedio mensual (7 meses)'), findsOneWidget);
    expect(texto(tester, ValueKey('costo_mes_$minivan')), r'$40.00');
    expect(texto(tester, ValueKey('costo_mes_$bolita')), r'$0.00');
    expect(find.text('Promedio mensual (3 meses)'), findsNWidgets(2), reason: 'desde el arranque');

    await tester.tap(find.text('Luna'));
    await tester.pumpAndSettle();
    expect(texto(tester, ValueKey('desglose_${luna}_$mascotas')), r'$50.00');
    expect(texto(tester, ValueKey('desglose_${luna}_${idSemilla(0x100A)}')), r'$10.00');

    await tester.tap(find.byTooltip('Mes anterior'));
    await tester.pumpAndSettle();
    expect(texto(tester, ValueKey('costo_mes_$luna')), r'$0.00');
    expect(texto(tester, ValueKey('costo_anio_$luna')), r'$60.00');

    await tester.tap(find.text('Administrar'));
    await tester.pumpAndSettle();
    expect(find.text('Mascota · Gato'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });
}
