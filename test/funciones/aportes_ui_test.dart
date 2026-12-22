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

void main() {
  late AppDatabase db;
  late String prisma;
  late String cuentaCasa;
  final titular = IdsSemilla.personaTitular;
  final pareja = IdsSemilla.personaPareja;

  setUp(() async {
    db = AppDatabase.enMemoria();
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String libro, String nombre, int unidades) async => (await cuentas.crear(
      CuentasCompanion(
        libroId: Value(libro),
        nombre: Value(nombre),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: Value(Dinero.unidades(unidades)),
        fechaSaldoInicial: Value(Fecha(2020, 1, 1)),
      ),
    )).valorOLanzar;
    prisma = await cuenta(IdsSemilla.libroPersonal, 'Prisma', 2000);
    cuentaCasa = await cuenta(IdsSemilla.libroNegocio, 'Cuenta Mirador', 800);
  });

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

  Future<void> elegirCuenta(WidgetTester tester, String etiqueta, String cuenta) async {
    await tocar(tester, find.text(etiqueta));
    await tester.tap(find.text(cuenta).last);
    await tester.pumpAndSettle();
  }

  /// Botón principal del diálogo abierto (la pantalla puede tener otro con el mismo texto).
  Finder enDialogo(String boton) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(FilledButton, boton),
  );

  String texto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(ValueKey(clave))).data!;

  testWidgets('registrar aportes y retiros del titular y de su pareja; acumulados y neto', (
    tester,
  ) async {
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Aportes');
    expect(find.text('Todavía no hay aportes ni retiros.'), findsOneWidget);

    // Aporte de Titular: sin cuenta personal no se guarda.
    await tocar(tester, find.text('Registrar aporte'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '150');
    await tocar(tester, enDialogo('Registrar aporte'));
    expect(find.text('Elige la cuenta.'), findsOneWidget);
    await elegirCuenta(tester, 'Sale de (tu cuenta)', 'Prisma');
    await tocar(tester, enDialogo('Registrar aporte'));
    expect(texto(tester, 'aportes_$titular'), r'$150.00');

    // Aporte de la pareja: no pide cuenta del titular.
    await tocar(tester, find.text('Registrar aporte'));
    await tocar(tester, find.text('Pareja').last);
    expect(find.text('Sale de (tu cuenta)'), findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '300');
    await tocar(tester, enDialogo('Registrar aporte'));
    expect(texto(tester, 'aportes_$pareja'), r'$300.00');

    // Retiro de utilidades del titular.
    await tocar(tester, find.text('Registrar retiro'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '50');
    await elegirCuenta(tester, 'Entra a (tu cuenta)', 'Prisma');
    await tocar(tester, enDialogo('Registrar retiro'));
    expect(texto(tester, 'retiros_$titular'), r'$50.00');
    expect(texto(tester, 'neto_$titular'), r'$100.00');
    expect(texto(tester, 'neto_total'), r'$400.00');
    expect(find.text('Aporte de Titular'), findsOneWidget);
    expect(find.text('Aporte de Pareja'), findsOneWidget);
    expect(find.text('Retiro de Titular'), findsOneWidget);

    final saldos = await RepositorioMovimientos(db).saldos();
    expect(
      (saldos[prisma], saldos[cuentaCasa]),
      (const Dinero.unidades(1900), const Dinero.unidades(1200)),
    );
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('Pendientes: «Aporta \$150 al negocio» abre el aporte prellenado y desaparece', (
    tester,
  ) async {
    // Cuotas de $950 los días 15; el reloj está el 12 de septiembre de 2026.
    final datos = DatosPrestamo(
      monto: const Dinero.unidades(2850),
      tasaAnual: Tasa.cero,
      plazoMeses: 3,
      fechaDesembolso: Fecha(2026, 9, 1),
      fechaPrimeraCuota: Fecha(2026, 9, 15),
    );
    await RepositorioPrestamos(db).crear(
      NuevoPrestamo(
        nombre: 'Préstamo Mirador',
        entidad: 'Banco',
        datos: datos,
        cuentaPagoId: cuentaCasa,
      ),
      tabla: calcularTablaAlemana(datos).valorOLanzar,
    );
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [relojProvider.overrideWithValue(() => DateTime(2026, 9, 12, 10))],
    );
    final tarjeta = find.byKey(const Key('tarjeta_aporte_cuota'));
    expect(tarjeta, findsOneWidget);
    expect(find.text(r'Aporta $150.00 al negocio'), findsOneWidget);
    expect(
      find.text(
        r'La cuota 1 de Préstamo Mirador ($950.00) vence en 3 días y Cuenta Mirador tiene $800.00.',
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(tarjeta).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('tarjeta_sueldo'))).dy),
      reason: 'lo más urgente, primero',
    );

    await tocar(tester, find.descendant(of: tarjeta, matching: find.text('Registrar aporte')));
    expect(find.text('150.00'), findsOneWidget, reason: 'monto prellenado con el faltante');
    expect(find.text('Para la cuota 1 de Préstamo Mirador'), findsOneWidget);
    await elegirCuenta(tester, 'Sale de (tu cuenta)', 'Prisma');
    await tocar(tester, enDialogo('Registrar aporte'));
    expect(tarjeta, findsNothing);
    final aporte = (await RepositorioMovimientos(db).vigentes()).single;
    expect(
      (aporte.tipo, aporte.personaId, aporte.fecha),
      (TipoMovimiento.aporte, titular, Fecha(2026, 9, 12)),
    );
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('en Movimientos del libro Personal se ve el aporte y se corrige con su diálogo', (
    tester,
  ) async {
    await RepositorioMovimientos(db).registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroNegocio,
        tipo: TipoMovimiento.aporte,
        fecha: Fecha.hoy(),
        monto: const Dinero.unidades(150),
        cuentaOrigenId: prisma,
        cuentaDestinoId: cuentaCasa,
        personaId: titular,
      ),
    );
    await abrirAppDePrueba(tester, db);
    await irA(tester, 'Movimientos');
    expect(find.text('Aporte de Titular'), findsOneWidget);
    // En la fila del movimiento (la cinta de registro de abajo también lo nombra).
    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.textContaining('Prisma → Cuenta Mirador'),
      ),
      findsOneWidget,
    );
    await tocar(tester, find.text('Aporte de Titular'));
    expect(find.text('Corregir aporte'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Monto'), '175');
    await tocar(tester, enDialogo('Guardar'));
    expect((await RepositorioMovimientos(db).vigentes()).single.monto, const Dinero.unidades(175));
    await cerrarAppDePrueba(tester, db);
  });
}
