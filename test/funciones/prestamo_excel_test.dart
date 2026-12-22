import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/plantilla_prestamo.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/datos/xlsx.dart';
import 'package:jj_wallet/funciones/prestamo/archivo_prestamo_ui.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_prestamos.dart';

import 'ayudantes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// La plantilla llena, como la dejaría la persona: datos del préstamo y tres cuotas (una de
/// gracia).
Uint8List plantillaLlena() => crearXlsx([
  HojaNueva('Préstamo', [
    ['Dato', 'Valor'],
    ['Nombre del préstamo', 'Préstamo de la casa'],
    ['Banco o cooperativa', 'Banco Boreal'],
    ['Monto del préstamo', 300],
    ['Tasa de interés anual (%)', '6,5'],
    ['Número de cuotas', 3],
    ['Fecha de desembolso', Fecha(2026, 7, 28)],
    ['Fecha tope de pago (día del mes)', 2],
    ['Cuenta de la que se debita', 'boreal'],
    ['Cuotas ya pagadas antes de usar la app', 1],
  ]),
  HojaNueva('Tabla', [
    columnasPlantilla,
    [1, Fecha(2026, 8, 3), 0, 0, 0, 0, null, 0, 300],
    [2, Fecha(2026, 9, 2), 150, 1.22, 0.51, 0.19, null, 151.92, 150],
    [3, Fecha(2026, 10, 2), 150, 0.61, 0.46, 0.17, null, 151.24, 0],
  ]),
]);

void main() {
  late AppDatabase db;
  late String cuentaCasa;
  late String boreal;
  ArchivoElegido? elegido;
  Uint8List? guardada;

  setUp(() async {
    db = AppDatabase.enMemoria();
    elegido = null;
    guardada = null;
    Future<String> cuenta(String libro, String nombre, int saldo) async =>
        (await RepositorioCuentas(db).crear(
          CuentasCompanion(
            libroId: Value(libro),
            nombre: Value(nombre),
            tipo: const Value(TipoCuenta.banco),
            saldoInicial: Value(d(saldo)),
            fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
          ),
        )).valorOLanzar;
    cuentaCasa = await cuenta(IdsSemilla.libroNegocio, 'Cuenta Mirador', 10000);
    boreal = await cuenta(IdsSemilla.libroPersonal, 'Boreal', 100000);
  });

  Future<void> abrir(WidgetTester tester, {bool aPrestamo = true}) async {
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [
        lectorArchivoPrestamoProvider.overrideWithValue(() async => elegido),
        guardarPlantillaProvider.overrideWithValue((bytes) async {
          guardada = bytes;
          return r'C:\Usuarios\Ana\plantilla_prestamo_jj_wallet.xlsx';
        }),
        relojProvider.overrideWithValue(() => DateTime(2026, 9, 3, 10)),
      ],
    );
    if (aPrestamo) {
      await irAlMenu(tester, 'Préstamo');
    }
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    final destino = find.text(texto).last;
    await tester.ensureVisible(destino);
    await tester.tap(destino);
    await tester.pumpAndSettle();
  }

  String campo(WidgetTester tester, String etiqueta) =>
      tester.widget<TextFormField>(find.widgetWithText(TextFormField, etiqueta)).controller!.text;

  testWidgets('la plantilla llena crea el préstamo con sus datos, su tabla y el débito', (
    tester,
  ) async {
    await abrir(tester);
    await tocar(tester, 'Descargar plantilla');
    expect(leerXlsx(guardada!)!.hojas.map((h) => h.nombre), ['Préstamo', 'Tabla', 'Instrucciones']);
    expect(find.textContaining('Plantilla guardada en'), findsOneWidget);

    elegido = (nombre: 'prestamo.xlsx', bytes: plantillaLlena());
    await tocar(tester, 'Importar desde Excel o CSV');
    expect(find.text('Importar la tabla del banco'), findsNothing, reason: 'sin preguntar');
    expect(campo(tester, 'Nombre'), 'Préstamo de la casa');
    expect(campo(tester, 'Banco o cooperativa'), 'Banco Boreal');
    expect(campo(tester, 'Monto'), '300.00');
    expect(campo(tester, 'Tasa anual'), '6,5');
    expect(campo(tester, 'Plazo'), '3');
    expect(campo(tester, 'Desembolso'), '28/07/2026');
    expect(campo(tester, 'Primera cuota'), '03/08/2026');
    expect(campo(tester, 'Fecha tope'), '2');
    expect(campo(tester, 'Cuotas ya pagadas'), '1');
    expect(find.text('Boreal'), findsWidgets, reason: 'la cuenta de débito, por su nombre');
    expect(find.text('Revisar columnas'), findsOneWidget);

    await tocar(tester, 'Guardar con la tabla del banco');
    final p = (await RepositorioPrestamos(db).todos()).single;
    expect(
      (p.nombre, p.cuentaPagoId, p.cuentaDebitoId, p.diaDebito),
      ('Préstamo de la casa', cuentaCasa, boreal, 2),
    );
    final completo = (await RepositorioPrestamos(db).completo(p.id))!;
    expect(completo.cuotas.map((c) => c.total), [d(0), d(15192), d(15124)]);
    expect(completo.proximaPorPagar!.numero, 2);
    expect(
      find.text(
        'El banco lo debita de Boreal (cada cuota cuenta como tu aporte) · Fecha tope: día 2 de '
        'cada mes',
      ),
      findsOneWidget,
    );
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('con una tabla larga, bajar hasta la última cuota y volver no borra el formulario', (
    tester,
  ) async {
    final tabla = calcularTablaAlemana(
      DatosPrestamo(
        monto: d(3600000),
        tasaAnual: const Tasa.ppm(61500),
        plazoMeses: 180,
        fechaDesembolso: Fecha(2026, 1, 20),
        fechaPrimeraCuota: Fecha(2026, 2, 20),
      ),
    ).valorOLanzar;
    elegido = (
      nombre: 'larga.xlsx',
      bytes: crearXlsx([
        const HojaNueva('Préstamo', [
          ['Dato', 'Valor'],
          ['Nombre del préstamo', 'Préstamo largo'],
        ]),
        HojaNueva('Tabla', [
          columnasPlantilla,
          for (final c in tabla)
            [
              c.numero,
              c.fechaVencimiento,
              c.capital.centavos / 100,
              c.interes.centavos / 100,
              null,
              null,
              null,
              c.total.centavos / 100,
              c.saldoDespues.centavos / 100,
            ],
        ]),
      ]),
    );
    await abrir(tester);
    await tocar(tester, 'Importar desde Excel o CSV');
    expect(campo(tester, 'Nombre'), 'Préstamo largo');
    // La barra de desplazamiento o Ctrl+Fin saltan al final de una vez.
    final lista = tester
        .state<ScrollableState>(
          find.ancestor(of: find.text('Nuevo préstamo'), matching: find.byType(Scrollable)).first,
        )
        .position;
    lista.jumpTo(lista.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(
      find.text(tabla.last.fechaVencimiento.corta).hitTestable(),
      findsOneWidget,
      reason: 'se ve la última cuota',
    );
    lista.jumpTo(0);
    await tester.pumpAndSettle();
    expect(campo(tester, 'Nombre'), 'Préstamo largo');
    expect(find.text('Guardar con la tabla del banco'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('soltar el archivo sobre la pantalla lo importa; en un préstamo, reemplaza la '
      'tabla', (tester) async {
    await abrir(tester);
    final contenedor = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    contenedor.read(archivoSoltadoProvider.notifier).soltar((
      nombre: 'prestamo.xlsx',
      bytes: plantillaLlena(),
    ));
    await tester.pumpAndSettle();
    expect(campo(tester, 'Nombre'), 'Préstamo de la casa');
    await tocar(tester, 'Guardar con la tabla del banco');
    expect(await RepositorioPrestamos(db).todos(), hasLength(1));

    // Con el préstamo ya creado, soltar otra tabla ofrece reemplazar las cuotas pendientes.
    final otra = crearXlsx([
      HojaNueva('Tabla', [
        columnasPlantilla,
        [1, Fecha(2026, 8, 3), 0, 0, 0, 0, null, 0, 300],
        [2, Fecha(2026, 9, 2), 150, 1.23, 0.51, 0.19, null, 151.93, 150],
        [3, Fecha(2026, 10, 2), 150, 0.61, 0.46, 0.17, null, 151.24, 0],
      ]),
    ]);
    contenedor.read(archivoSoltadoProvider.notifier).soltar((nombre: 'nueva.xlsx', bytes: otra));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 cuota pendiente cambia.'), findsOneWidget);
    await tocar(tester, 'Reemplazar la tabla');
    expect(find.text('Listo: el préstamo usa la tabla de nueva.xlsx.'), findsOneWidget);
    final p = (await RepositorioPrestamos(db).todos()).single;
    expect((await RepositorioPrestamos(db).completo(p.id))!.proximaPorPagar!.total, d(15193));

    // Un archivo que no sirve da un mensaje claro y no cambia nada.
    contenedor.read(archivoSoltadoProvider.notifier).soltar((
      nombre: 'viejo.xls',
      bytes: Uint8List.fromList([0xD0, 0xCF, 0x11, 0, 0, 0, 0, 0, 0]),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('viejo.xls: Es un archivo de Excel antiguo (.xls)'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  Future<String> prestamoConCuotaVencida({String? debito, int? dia}) async {
    final datos = DatosPrestamo(
      monto: d(30000),
      tasaAnual: const Tasa.ppm(65000),
      plazoMeses: 3,
      fechaDesembolso: Fecha(2026, 7, 28),
      fechaPrimeraCuota: Fecha(2026, 8, 3),
    );
    return (await RepositorioPrestamos(db).crear(
      NuevoPrestamo(
        nombre: 'Préstamo de la casa',
        entidad: 'Boreal',
        datos: datos,
        cuentaPagoId: cuentaCasa,
        cuentaDebitoId: debito,
        diaDebito: dia,
      ),
      tabla: [
        Cuota(
          numero: 1,
          fechaVencimiento: Fecha(2026, 8, 3),
          capital: d(10000),
          interes: d(100),
          seguros: d(50),
          saldoDespues: d(20000),
        ),
        Cuota(
          numero: 2,
          fechaVencimiento: Fecha(2026, 9, 2),
          capital: d(10000),
          interes: d(80),
          seguros: d(50),
          saldoDespues: d(10000),
        ),
        Cuota(
          numero: 3,
          fechaVencimiento: Fecha(2026, 10, 2),
          capital: d(10000),
          interes: d(40),
          seguros: d(50),
          saldoDespues: d(0),
        ),
      ],
      fuente: FuenteTabla.importada,
      cuotasYaPagadas: 1,
    )).valorOLanzar;
  }

  testWidgets('en el Inicio: «¿Ya te debitaron la cuota?» y «Sí, ya se pagó»', (tester) async {
    await prestamoConCuotaVencida(debito: boreal, dia: 2);
    await abrir(tester, aPrestamo: false);
    final tarjeta = find.textContaining('¿Ya te debitaron la cuota 2 de Préstamo de la casa?');
    expect(tarjeta, findsOneWidget);
    expect(
      find.text(r'Fecha tope: 02/09/2026 · $101.30 desde Boreal (interés, seguros y capital).'),
      findsOneWidget,
    );
    await tocar(tester, 'Sí, ya se pagó');
    expect(find.text(r'Se registró la cuota 2: $101.30.'), findsOneWidget);
    expect(tarjeta, findsNothing, reason: 'resuelto, desaparece');
    final saldos = await RepositorioMovimientos(db).saldos();
    expect(saldos[boreal], d(100000 - 10130));
    expect(saldos[cuentaCasa], d(10000));
    // El aviso con «Deshacer» se cierra solo (Flutter lo dejaría fijo por tener una acción).
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(r'Se registró la cuota 2: $101.30.'), findsNothing);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('en el detalle se cambian el débito y la fecha tope', (tester) async {
    await prestamoConCuotaVencida();
    await abrir(tester);
    expect(find.text('Fecha tope: el vencimiento de cada cuota'), findsOneWidget);
    await tocar(tester, 'Cambiar');
    await tester.tap(find.text('De la cuenta de pago').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Boreal').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Fecha tope'), '40');
    await tocar(tester, 'Guardar');
    expect(find.text('Un día del 1 al 31.'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, 'Fecha tope'), '2');
    await tocar(tester, 'Guardar');
    expect(find.byType(AlertDialog), findsNothing);
    final p = (await RepositorioPrestamos(db).todos()).single;
    expect((p.cuentaDebitoId, p.diaDebito), (boreal, 2));
    expect(find.textContaining('El banco lo debita de Boreal'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });

  testWidgets('con el débito ya puesto, el diálogo lo muestra y permite quitarlo', (tester) async {
    await prestamoConCuotaVencida(debito: boreal, dia: 2);
    await abrir(tester);
    // Abre antes de que carguen las cuentas personales: no debe fallar por el valor elegido.
    await tocar(tester, 'Cambiar');
    expect(find.widgetWithText(DropdownButtonFormField<String?>, 'Boreal'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, '2'), findsOneWidget);
    await tester.tap(find.text('Boreal').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('De la cuenta de pago').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Fecha tope'), '');
    await tocar(tester, 'Guardar');
    final p = (await RepositorioPrestamos(db).todos()).single;
    expect((p.cuentaDebitoId, p.diaDebito), (null, null));
    expect(find.text('Fecha tope: el vencimiento de cada cuota'), findsOneWidget);
    await cerrarAppDePrueba(tester, db);
  });
}
