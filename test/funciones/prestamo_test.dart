import 'dart:convert';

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
import 'package:jj_wallet/funciones/prestamo/archivo_prestamo_ui.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_prestamos.dart';

import 'ayudantes.dart';

/// $3.000 al 12 % a 3 meses (30/360): cuotas de $1.030, $1.020 y $1.010, como las daría el banco.
const csvBanco = '''
Nº;Fecha de vencimiento;Capital;Interés;Valor cuota;Saldo
0;15/01/2026;;;;3.000,00
1;15/02/2026;1.000,00;30,00;1.030,00;2.000,00
2;15/03/2026;1.000,00;20,00;1.020,00;1.000,00
3;15/04/2026;1.000,00;10,00;1.010,00;0,00
''';

final datos = DatosPrestamo(
  monto: const Dinero.unidades(3000),
  tasaAnual: const Tasa.ppm(120000),
  plazoMeses: 3,
  fechaDesembolso: Fecha(2026, 1, 15),
  fechaPrimeraCuota: Fecha(2026, 2, 15),
);

void main() {
  late AppDatabase db;
  late String cuentaCasa;
  String? archivo;

  setUp(() async {
    db = AppDatabase.enMemoria();
    cuentaCasa = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroNegocio),
        nombre: const Value('Cuenta Mirador'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: const Value(Dinero.unidades(5000)),
        fechaSaldoInicial: Value(Fecha(2026, 1, 1)),
      ),
    )).valorOLanzar;
  });

  Future<void> abrir(WidgetTester tester, {DateTime? hoy}) async {
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [
        lectorArchivoPrestamoProvider.overrideWithValue(
          () async => switch (archivo) {
            final texto? => (nombre: 'tabla.csv', bytes: Uint8List.fromList(utf8.encode(texto))),
            null => null,
          },
        ),
        relojProvider.overrideWithValue(() => hoy ?? DateTime(2026, 2, 1, 10)),
      ],
    );
    final menu = find.text('Préstamo');
    await tester.ensureVisible(menu);
    await tester.tap(menu);
    await tester.pumpAndSettle();
  }

  Future<String> guardarPrestamo({int yaPagadas = 0}) async =>
      (await RepositorioPrestamos(db).crear(
        NuevoPrestamo(
          nombre: 'Préstamo Mirador',
          entidad: 'Prisma',
          datos: datos,
          cuentaPagoId: cuentaCasa,
        ),
        tabla: calcularTablaAlemana(datos).valorOLanzar,
        cuotasYaPagadas: yaPagadas,
      )).valorOLanzar;

  Future<void> escribir(WidgetTester tester, String etiqueta, String texto) =>
      tester.enterText(find.widgetWithText(TextFormField, etiqueta), texto);

  Future<void> llenar(WidgetTester tester) async {
    await escribir(tester, 'Banco o cooperativa', 'Banco Prisma');
    await escribir(tester, 'Monto', '3000');
    await escribir(tester, 'Tasa anual', '12');
    await escribir(tester, 'Plazo', '3');
    await escribir(tester, 'Desembolso', '15/01/2026');
    await escribir(tester, 'Primera cuota', '15-feb-2026');
  }

  String texto(WidgetTester tester, String clave) =>
      tester.widget<Text>(find.byKey(ValueKey(clave))).data!;

  Future<void> tocar(WidgetTester tester, String boton) async {
    final destino = find.text(boton).last;
    await tester.ensureVisible(destino);
    await tester.tap(destino);
    await tester.pumpAndSettle();
  }

  Future<List<Movimiento>> movimientosDeCuotas() => (RepositorioMovimientos(
    db,
  ).consultarVigentes()..where((m) => m.cuotaPrestamoId.isNotNull())).get();

  testWidgets('crear: calcula, compara con el banco y guarda con la tabla del banco', (
    tester,
  ) async {
    await abrir(tester, hoy: DateTime(2026, 3, 1));
    expect(find.text('Nuevo préstamo'), findsOneWidget, reason: 'sin préstamos, el formulario');
    await llenar(tester);
    await tocar(tester, 'Calcular tabla');
    expect(texto(tester, 'tabla_primera'), r'$1,030.00');
    expect(texto(tester, 'tabla_intereses'), r'$60.00');
    expect(texto(tester, 'tabla_total'), r'$3,060.00');

    // El 1 de marzo ya venció la cuota del 15 de febrero.
    expect(find.textContaining('ya venció 1 cuota'), findsOneWidget);
    await tocar(tester, 'Usar 1');

    // El banco cobra un centavo más de interés en la cuota 3.
    archivo = csvBanco.replaceFirst('10,00;1.010,00', '10,01;1.010,01');
    // Con encabezados que la app reconoce, se importa sin preguntar por las columnas.
    await tocar(tester, 'Importar desde Excel o CSV');
    expect(find.text('Importar la tabla del banco'), findsNothing);
    expect(
      find.text('1 cuota no coincide con la calculada. Manda la tabla del banco.'),
      findsOneWidget,
    );
    expect(find.text(r'Cuota 3: interés (total +$0.01)'), findsOneWidget);
    expect(texto(tester, 'tabla_intereses'), r'$60.01', reason: 'se ve la del banco');
    await tocar(tester, 'Tabla calculada');
    expect(texto(tester, 'tabla_intereses'), r'$60.00');

    await tocar(tester, 'Guardar con la tabla del banco');
    expect(find.text('Préstamo del negocio · Banco Prisma'), findsOneWidget);
    expect(find.textContaining('tabla del banco'), findsOneWidget);
    expect(texto(tester, 'prestamo_cuotas'), '1 de 3');
    expect(texto(tester, 'prestamo_saldo'), r'$2,000.00');
    expect(texto(tester, 'prestamo_interes_por_pagar'), r'$30.01');
    expect(texto(tester, 'estado_cuota_1'), 'Pagada antes');
    expect(await movimientosDeCuotas(), isEmpty, reason: 'la cuota anterior no genera movimientos');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('pagar la próxima cuota y deshacer el pago', (tester) async {
    await guardarPrestamo();
    await abrir(tester);
    expect(find.text('Próxima: cuota 1, vence el 15/02/2026'), findsOneWidget);

    await tocar(tester, r'Pagar $1,030.00');
    expect(find.text('Pagar la cuota 1'), findsOneWidget);
    expect(texto(tester, 'saldo_cuenta_pago'), r'Saldo de la cuenta: $5,000.00.');
    await escribir(tester, 'Fecha del pago', '16/02/2026');
    await tocar(tester, r'Pagar $1,030.00');
    expect(find.text(r'Se pagó la cuota 1: $1,030.00.'), findsOneWidget);
    expect(texto(tester, 'estado_cuota_1'), 'Pagada');
    expect(texto(tester, 'prestamo_cuotas'), '1 de 3');
    expect(texto(tester, 'prestamo_saldo'), r'$2,000.00');
    expect(texto(tester, 'prestamo_interes_pagado'), r'$30.00');
    final pagos = await movimientosDeCuotas();
    expect(pagos.map((m) => (m.tipo, m.monto, m.fecha)).toSet(), {
      (TipoMovimiento.gasto, const Dinero.unidades(30), Fecha(2026, 2, 16)),
      (TipoMovimiento.pagoCapital, const Dinero.unidades(1000), Fecha(2026, 2, 16)),
    });
    expect((await RepositorioMovimientos(db).saldos())[cuentaCasa], const Dinero.unidades(3970));

    await tocar(tester, 'Deshacer');
    expect(find.text('¿Deshacer el pago de la cuota 1?'), findsOneWidget);
    await tocar(tester, 'Deshacer');
    expect(find.text('La cuota 1 volvió a pendiente.'), findsOneWidget);
    expect(texto(tester, 'estado_cuota_1'), 'Pendiente');
    expect(await movimientosDeCuotas(), isEmpty);
    expect((await RepositorioMovimientos(db).saldos())[cuentaCasa], const Dinero.unidades(5000));
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('reemplazar la tabla desde el menú y eliminar el préstamo', (tester) async {
    await guardarPrestamo();
    await abrir(tester);
    await tester.tap(find.byTooltip('Opciones del préstamo'));
    await tester.pumpAndSettle();
    archivo = csvBanco.replaceFirst('10,00;1.010,00', '10,01;1.010,01');
    await tocar(tester, 'Reemplazar la tabla (Excel o CSV)');
    expect(find.textContaining('1 cuota pendiente cambia.'), findsOneWidget);
    await tocar(tester, 'Reemplazar la tabla');
    expect(find.text('Listo: el préstamo usa la tabla de tabla.csv.'), findsOneWidget);
    expect(texto(tester, 'prestamo_interes_por_pagar'), r'$60.01');

    await tester.tap(find.byTooltip('Opciones del préstamo'));
    await tester.pumpAndSettle();
    await tocar(tester, 'Eliminar préstamo');
    await tocar(tester, 'Eliminar');
    expect(find.text('Nuevo préstamo'), findsOneWidget, reason: 'vuelve el formulario');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('el asistente sin encabezado: la persona indica qué es cada columna', (tester) async {
    await abrir(tester);
    archivo = '1;15/02/2026;1000;30\n2;15/03/2026;1000;20\n3;15/04/2026;1000;10';
    await tocar(tester, 'Importar desde Excel o CSV');
    expect(find.text('Indica qué columna es «Capital».'), findsOneWidget);
    final importar = find.widgetWithText(FilledButton, 'Importar');
    expect(tester.widget<FilledButton>(importar).onPressed, isNull);

    Future<void> elegir(int columna, String campo) async {
      await tester.tap(find.byKey(ValueKey('columna_$columna')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(campo).last);
      await tester.pumpAndSettle();
    }

    await elegir(2, 'Capital');
    expect(find.text('Indica qué columna es «Interés».'), findsOneWidget);
    await elegir(3, 'Interés');
    expect(find.text('Se leerán 3 cuotas.'), findsOneWidget);
    await tester.tap(importar);
    await tester.pumpAndSettle();
    expect(texto(tester, 'tabla_total'), r'$3,060.00');
    expect(find.byKey(const Key('comparacion_tablas')), findsNothing, reason: 'no hay calculada');
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('valida el formulario y las fechas; cancelar el archivo no abre nada', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'Calcular tabla');
    expect(find.text('Escribe un monto.'), findsOneWidget);
    expect(find.text('Escribe una fecha como 15/01/2027.'), findsNWidgets(2));

    await llenar(tester);
    await escribir(tester, 'Primera cuota', '10/01/2026');
    await tocar(tester, 'Guardar préstamo');
    expect(find.text('La primera cuota debe vencer después del desembolso.'), findsOneWidget);
    expect(await RepositorioPrestamos(db).todos(), isEmpty);

    archivo = null;
    await tocar(tester, 'Importar desde Excel o CSV');
    expect(find.text('Importar la tabla del banco'), findsNothing);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('en Movimientos, un pago de cuota no se edita: se corrige desde Préstamo', (
    tester,
  ) async {
    final id = await guardarPrestamo();
    final cuota = (await RepositorioPrestamos(db).completo(id))!.cuotas.first;
    // Pagada hoy, para que aparezca en el mes que Movimientos muestra al abrir.
    await RepositorioPrestamos(db).pagarCuota(cuota.id, fecha: Fecha.hoy());
    await abrirAppDePrueba(tester, db);
    await tester.tap(find.text('Casa Mirador'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: find.byType(NavigationRail), matching: find.text('Movimientos')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pago de capital').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('deshaz el pago en «Préstamo»'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });
}
