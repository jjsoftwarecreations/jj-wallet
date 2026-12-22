import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_rol.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;
  late String prisma;
  final hoy = Fecha.hoy();

  setUp(() async {
    db = AppDatabase.enMemoria();
    prisma = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Prisma'),
        tipo: const Value(TipoCuenta.banco),
        fechaSaldoInicial: Value(hoy.periodo.primerDia),
      ),
    )).valorOLanzar;
  });

  Future<void> irA(WidgetTester tester, String seccion) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion)),
    );
    await tester.pumpAndSettle();
  }

  String texto(Key clave) => (find.byKey(clave).evaluate().single.widget as Text).data!;

  testWidgets('crear el rol del año, ver el sueldo sugerido y recalcular al cambiar el haber', (
    tester,
  ) async {
    await abrirAppDePrueba(tester, db);
    expect(find.text('Carga tu rol ${hoy.anio}'), findsOneWidget, reason: 'aviso en Inicio');
    await irA(tester, 'Rol de pagos');
    expect(find.text('Todavía no hay rol de ${hoy.anio}.'), findsOneWidget);

    await tester.tap(find.text('Crear rol ${hoy.anio} desde cero'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Haber mensual'), '1350');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Salario básico unificado (SBU)'),
      '460',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Crear'));
    await tester.pumpAndSettle();

    // Fixture 10.2 en pantalla.
    expect(find.text(r'−$127.58'), findsOneWidget); // Seguridad social
    expect(find.text(r'+$112.50'), findsOneWidget); // décimo tercero
    expect(find.text(r'+$38.33'), findsOneWidget); // décimo cuarto
    expect(find.text(r'+$112.46'), findsOneWidget); // fondos de reserva
    // 1350 + 112,50 + 38,33 + 112,46 − 127,58 = 1485,71 (descuentos fijos aún en $0).
    expect(texto(const Key('sueldo_sugerido')), r'$1,485.71');

    // Vista previa al escribir un haber nuevo, antes de guardar.
    await tester.enterText(find.widgetWithText(TextFormField, 'Haber mensual').first, '1600');
    await tester.pumpAndSettle();
    expect(find.text(r'−$151.20'), findsOneWidget);
    expect(find.text(r'+$133.33'), findsOneWidget);
    expect(find.text(r'+$133.28'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();
    expect((await RepositorioRol(db).delAnio(hoy.anio))!.rol.haber, const Dinero.centavos(160000));
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('cargar un descuento fijo y sacar un concepto del rol', (tester) async {
    await RepositorioRol(db).crear(
      anio: hoy.anio,
      haber: const Dinero.centavos(135000),
      sbu: const Dinero.centavos(46000),
    );
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Rol de pagos');

    await tester.tap(find.text('Cooperativa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto mensual'), '15');
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar').last);
    await tester.pumpAndSettle();
    expect(find.text(r'−$15.00'), findsOneWidget);
    expect(texto(const Key('sueldo_sugerido')), r'$1,470.71');

    // El décimo tercero pasa a cobrarse aparte: baja el sueldo sugerido.
    await tester.tap(find.text('Décimo tercero'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se aplica en el rol mensual'));
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar').last);
    await tester.pumpAndSettle();
    expect(texto(const Key('sueldo_sugerido')), r'$1,358.21');
    expect(find.textContaining(r'Aparte del rol: ingresos $112.50'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('copiar el rol del año anterior', (tester) async {
    await RepositorioRol(db).crear(
      anio: hoy.anio - 1,
      haber: const Dinero.centavos(150000),
      sbu: const Dinero.centavos(45000),
    );
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Rol de pagos');
    await tester.tap(find.text('Copiar el rol de ${hoy.anio - 1}'));
    await tester.pumpAndSettle();
    final copia = (await RepositorioRol(db).delAnio(hoy.anio))!;
    expect((copia.rol.haber, copia.conceptos.length), (const Dinero.centavos(150000), 9));
    expect(find.text('Seguridad social'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('Inicio propone registrar el sueldo del mes y guarda la diferencia', (tester) async {
    await RepositorioRol(db).crear(
      anio: hoy.anio,
      haber: const Dinero.centavos(135000),
      sbu: const Dinero.centavos(46000),
    );
    await RepositorioAjustes(db).recordarCuenta(IdsSemilla.libroPersonal, prisma);
    await abrirAppDePrueba(tester, db);
    expect(find.text('Registrar sueldo de ${hoy.periodo.nombre}'), findsOneWidget);
    expect(find.text(r'El rol sugiere $1,485.71.'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Registrar sueldo'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto que recibiste'), '1500');
    await tester.pumpAndSettle();
    expect(find.textContaining(r'Diferencia con el rol: +$14.29'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Registrar sueldo').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('Se registró el sueldo de ${hoy.periodo.nombre}'), findsOneWidget);
    expect(find.byKey(const Key('tarjeta_sueldo')), findsNothing, reason: 'ya no hay pendiente');
    final sueldo = await db.select(db.movimientos).getSingle();
    expect(
      (sueldo.tipo, sueldo.monto, sueldo.categoriaId, sueldo.cuentaDestinoId),
      (TipoMovimiento.ingreso, const Dinero.centavos(150000), IdsSemilla.categoriaSueldo, prisma),
    );
    expect(
      sueldo.nota,
      'Sueldo de ${hoy.periodo.nombre} · el rol sugería \$1,485.71 (diferencia +\$14.29)',
    );
    await cerrarAppDePrueba(tester, db);
  });
}
