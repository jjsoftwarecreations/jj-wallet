import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/app.dart';
import 'package:jj_wallet/app/controlador_sesion.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/ids.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/configuracion_inicial/pantalla_asistente.dart';
import 'package:jj_wallet/funciones/desbloqueo/pantalla_desbloqueo.dart';
import 'package:jj_wallet/funciones/inicio/pantalla_inicio.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.enMemoria());

  Future<void> cerrar(WidgetTester tester) => cerrarAppDePrueba(tester, db);

  Future<void> abrir(WidgetTester tester, {bool asistentePendiente = false}) =>
      abrirAppDePrueba(tester, db, asistentePendiente: asistentePendiente);

  Future<void> irA(WidgetTester tester, String seccion) async {
    await tester.tap(
      find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion)),
    );
    await tester.pumpAndSettle();
  }

  Finder campo(String etiqueta) => find.widgetWithText(TextFormField, etiqueta);

  Future<void> elegir(WidgetTester tester, String etiquetaCampo, String opcion) async {
    // El centro del campo que lleva esa etiqueta, sea cual sea el tipo de sus valores.
    await tester.tap(
      find
          .ancestor(
            of: find.text(etiquetaCampo),
            matching: find.byWidgetPredicate((w) => w is DropdownButtonFormField),
          )
          .last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcion).last);
    await tester.pumpAndSettle();
  }

  Future<void> menu(WidgetTester tester, String nombre, String opcion) async {
    // Si la fila quedó bajo la cinta de registro, se trae a la vista antes de tocarla.
    final opciones = find.byTooltip('Opciones de «$nombre»');
    if (opciones.hitTestable().evaluate().isEmpty) {
      await tester.ensureVisible(opciones);
      await tester.pumpAndSettle();
    }
    await tester.tap(opciones);
    await tester.pumpAndSettle();
    await tester.tap(find.text(opcion).last);
    await tester.pumpAndSettle();
  }

  Future<Cuenta> cuentaPorNombre(String nombre) =>
      (db.select(db.cuentas)..where((c) => c.nombre.equals(nombre))).getSingle();

  testWidgets('La persona crea su cuenta bancaria y su tarjeta de crédito reales', (tester) async {
    await abrir(tester);
    expect(find.byType(PantallaInicio), findsOneWidget);
    await irA(tester, 'Cuentas');
    expect(find.text('Efectivo'), findsOneWidget);

    await tester.tap(find.text('Nueva cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nombre'), 'Prisma ahorros');
    await tester.enterText(campo('Institución (opcional)'), 'Banco Prisma');
    await tester.enterText(campo('Saldo inicial'), '1.234,56');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Prisma ahorros'), findsOneWidget);
    expect((await cuentaPorNombre('Prisma ahorros')).saldoInicial, const Dinero.centavos(123456));

    await tester.tap(find.text('Nueva cuenta'));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nombre'), 'Visa');
    await elegir(tester, 'Tipo', 'Tarjeta de crédito');
    await tester.enterText(campo('Deuda en esa fecha'), '350');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(
      find.text('Escribe un día del 1 al 31.'),
      findsNWidgets(2),
      reason: 'la tarjeta exige corte y pago',
    );

    await tester.enterText(campo('Día de corte'), '20');
    await tester.enterText(campo('Día de pago'), '5');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    final visa = await cuentaPorNombre('Visa');
    expect((visa.tipo, visa.diaCorte, visa.diaPago), (TipoCuenta.tarjetaCredito, 20, 5));
    expect(
      visa.saldoInicial,
      const Dinero.centavos(-35000),
      reason: 'la deuda se guarda en negativo',
    );
    expect(find.textContaining(r'corte 20 · pago 5 · deuda actual $350.00'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('La persona edita categorías de ambos libros', (tester) async {
    await abrir(tester);
    await irA(tester, 'Categorías');
    await tester.tap(find.text('Gasolina'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nombre'), 'Combustible');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Combustible'), findsOneWidget);

    await tester.tap(find.text('Casa Mirador'));
    await tester.pumpAndSettle();
    expect(
      find.text('Reservas en plataformas'),
      findsNothing,
      reason: 'la pestaña Gastos sigue activa',
    );
    await tester.tap(find.text('Marketing'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Nombre'), 'Publicidad');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ingresos'));
    await tester.pumpAndSettle();
    expect(find.text('Reservas en plataformas'), findsOneWidget);

    final nombres = [for (final c in await db.select(db.categorias).get()) c.nombre];
    expect(nombres, containsAll(['Combustible', 'Publicidad']));
    expect(nombres, isNot(contains('Gasolina')));
    await cerrar(tester);
  });

  testWidgets('La persona crea atajos y los reordena con el teclado (menú Subir)', (tester) async {
    await abrir(tester);
    await irA(tester, 'Atajos');

    Future<void> nuevo(String nombre, String categoria, String monto) async {
      await tester.tap(find.text('Nuevo atajo'));
      await tester.pumpAndSettle();
      await tester.enterText(campo('Nombre'), nombre);
      await elegir(tester, 'Categoría', categoria);
      await tester.enterText(campo('Monto (opcional)'), monto);
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();
    }

    await nuevo('Gasolina Minivan', 'Gasolina', '20');
    await nuevo('Almuerzo', 'Restaurantes', '');
    expect(find.text('1. Gasolina Minivan'), findsOneWidget);
    expect(find.text('2. Almuerzo'), findsOneWidget);

    await menu(tester, 'Almuerzo', 'Subir');
    expect(find.text('1. Almuerzo'), findsOneWidget);
    expect(find.text('2. Gasolina Minivan'), findsOneWidget);

    final guardados = await (db.select(
      db.atajos,
    )..orderBy([(a) => OrderingTerm(expression: a.orden)])).get();
    expect(guardados.map((a) => (a.nombre, a.monto)), [
      ('Almuerzo', null),
      ('Gasolina Minivan', const Dinero.centavos(2000)),
    ]);
    await cerrar(tester);
  });

  testWidgets('archivar una categoría con movimientos no pierde datos', (tester) async {
    final supermercado = idSemilla(0x1004);
    final movimiento = nuevoId();
    await db
        .into(db.movimientos)
        .insert(
          MovimientosCompanion.insert(
            id: movimiento,
            creadoEn: 0,
            actualizadoEn: 0,
            dispositivoId: 'prueba',
            libroId: IdsSemilla.libroPersonal,
            tipo: TipoMovimiento.gasto,
            fecha: Fecha(2026, 9, 28),
            monto: const Dinero.centavos(4250),
            categoriaId: Value(supermercado),
          ),
        );

    await abrir(tester);
    await irA(tester, 'Categorías');
    await menu(tester, 'Supermercado', 'Eliminar');
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('se archivó y sus datos se conservan'), findsOneWidget);
    expect(find.text('Archivados (1)'), findsOneWidget);
    final categoria = await (db.select(
      db.categorias,
    )..where((c) => c.id.equals(supermercado))).getSingle();
    expect((categoria.activa, categoria.eliminadoEn), (false, null));
    final guardado = await (db.select(
      db.movimientos,
    )..where((m) => m.id.equals(movimiento))).getSingle();
    expect((guardado.categoriaId, guardado.monto), (supermercado, const Dinero.centavos(4250)));

    // El aviso inferior se oculta solo tras unos segundos; mientras, tapa el final de la lista.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    // La fila de archivados queda al final de una lista larga: se arrastra la lista hacia arriba.
    await tester.drag(find.byType(TabBar), const Offset(0, -600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archivados (1)'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Archivados (1)'), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reactivar'));
    await tester.pumpAndSettle();
    expect(find.text('Archivados (1)'), findsNothing);
    await cerrar(tester);
  });

  testWidgets('una categoría sin uso se elimina y se puede deshacer', (tester) async {
    await abrir(tester);
    await irA(tester, 'Categorías');
    await menu(tester, 'Ropa', 'Eliminar');
    await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
    await tester.pumpAndSettle();
    expect(find.text('Se eliminó «Ropa».'), findsOneWidget);
    expect(find.text('Ropa'), findsNothing);
    await tester.tap(find.text('Deshacer'));
    await tester.pumpAndSettle();
    expect(find.text('Ropa'), findsOneWidget);
    await cerrar(tester);
  });

  testWidgets('asistente inicial: mes de arranque y cuentas', (tester) async {
    await abrir(tester, asistentePendiente: true);
    expect(find.byType(PantallaAsistente), findsOneWidget);
    final anterior = Periodo.actual().anterior;
    await elegir(tester, 'Mes de arranque', anterior.nombre);
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Agregar cuenta a Casa Mirador'));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nombre'), 'Cuenta del negocio');
    await tester.enterText(campo('Saldo inicial'), '800');
    expect(find.text('Fecha del saldo: ${anterior.primerDia.corta}'), findsOneWidget);
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(find.text('Cuenta del negocio'), findsOneWidget);

    await tester.tap(find.text('Terminar'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaInicio), findsOneWidget);
    expect(await RepositorioAjustes(db).leer(ClavesAjuste.mesArranque), anterior.iso);
    final cuentaCasa = await cuentaPorNombre('Cuenta del negocio');
    expect(
      (cuentaCasa.libroId, cuentaCasa.fechaSaldoInicial),
      (IdsSemilla.libroNegocio, anterior.primerDia),
    );
    await cerrar(tester);
  });

  testWidgets('al bloquearse con un formulario abierto, el formulario desaparece', (tester) async {
    await abrir(tester);
    await irA(tester, 'Cuentas');
    await tester.tap(find.text('Nueva cuenta'));
    await tester.pumpAndSettle();
    expect(find.text('Guardar'), findsOneWidget);

    // El diálogo tapa la barra; el bloqueo llega como lo haría por inactividad.
    final contenedor = ProviderScope.containerOf(tester.element(find.byType(JJWalletApp)));
    await contenedor.read(controladorSesionProvider.notifier).bloquear(porInactividad: true);
    await tester.pumpAndSettle();
    expect(find.byType(PantallaDesbloqueo), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    await cerrar(tester);
  });
}
