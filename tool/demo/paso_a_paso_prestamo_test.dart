// Paso a paso del préstamo con la plantilla de Excel (Hito 19), con datos de ejemplo: descargar la
// plantilla, soltarla llena en la pantalla Préstamo, revisar lo que la app limpió, guardar con el
// débito de Boreal, confirmar en el Inicio que el banco debitó la cuota y ver dónde queda
// registrada. Termina con una tabla mal copiada, para ver los avisos por fila. Deja las capturas,
// las cifras comparadas con la base (resultados.json) y las plantillas usadas (.xlsx).
//
// Uso (desde la raíz del proyecto):
//   flutter test tool/demo/paso_a_paso_prestamo_test.dart --dart-define=SALIDA=C:\ruta\paso_a_paso
//
// No toca datos reales: todo pasa en una base en memoria. No es parte de la suite.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/funciones/prestamo/archivo_prestamo_ui.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:path/path.dart' as p;

import '../../test/funciones/ayudantes.dart';
import 'capturas.dart';
import 'crear_demo_test.dart' show sembrarDemo;
import 'prestamo_ejemplo.dart';

const salida = String.fromEnvironment('SALIDA');

void main() {
  testWidgets('paso a paso del préstamo con la plantilla', (tester) async {
    if (salida.isEmpty) {
      fail('Indica la carpeta con --dart-define=SALIDA=...');
    }
    Directory(salida).createSync(recursive: true);
    await cargarFuentesReales(tester);

    final db = AppDatabase.enMemoria();
    await sembrarDemo(db, conPrestamo: false);
    final hoy = Fecha.hoy();
    final filas = filasDelEjemplo(hoy);
    final datos = datosDelEjemplo(hoy);
    // La tabla pegada desde el PDF del banco (montos y fechas como texto, cuota 0 y totales).
    final llena = plantillaDeEjemplo(filas: filas, datos: datos, comoDelBanco: true);
    final conErrores = plantillaDeEjemplo(
      filas: filas,
      datos: datos,
      comoDelBanco: true,
      conErrores: true,
    );
    void guardar(String nombre, Uint8List bytes) =>
        File(p.join(salida, nombre)).writeAsBytesSync(bytes);
    guardar('plantilla_llena.xlsx', llena);
    guardar('plantilla_con_errores.xlsx', conErrores);

    final capturas = <Map<String, String>>[];
    final chequeos = <Map<String, Object>>[];
    Future<void> capturar(String titulo, String nota) async {
      final nombre = 'p${(capturas.length + 1).toString().padLeft(2, '0')}.png';
      File(p.join(salida, nombre)).writeAsBytesSync(await capturaPng(tester));
      capturas.add({'archivo': nombre, 'titulo': titulo, 'nota': nota});
    }

    void chequear(String que, Object mostrado, Object esperado) => chequeos.add({
      'grupo': 'Préstamo con la plantilla',
      'que': que,
      'mostrado': '$mostrado',
      'esperado': '$esperado',
      'ok': '$mostrado' == '$esperado',
    });

    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<void> dejarPasar() async {
      // Que se cierre el aviso de abajo antes de la siguiente captura.
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
    }

    /// El desplazamiento del contenido: el vertical más alto, sin contar el del menú.
    ScrollPosition contenido() {
      final verticales = [
        for (final e in find.byType(Scrollable).evaluate())
          if ((e as StatefulElement).state case final ScrollableState s
              when s.widget.axisDirection == AxisDirection.down &&
                  find
                      .descendant(
                        of: find.byElementPredicate((x) => x == e),
                        matching: find.byType(NavigationRail),
                      )
                      .evaluate()
                      .isEmpty)
            s,
      ];
      verticales.sort(
        (a, b) => (b.context.size?.height ?? 0).compareTo(a.context.size?.height ?? 0),
      );
      return verticales.first.position;
    }

    Future<void> irA(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      final posicion = contenido();
      final caja = tester.getRect(f);
      posicion.jumpTo((posicion.pixels + caja.top - 70).clamp(0, posicion.maxScrollExtent));
      await tester.pumpAndSettle();
    }

    String campo(String etiqueta) =>
        tester.widget<TextFormField>(find.widgetWithText(TextFormField, etiqueta)).controller!.text;

    ArchivoElegido? elegido;
    Uint8List? descargada;
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [
        lectorArchivoPrestamoProvider.overrideWithValue(() async => elegido),
        guardarPlantillaProvider.overrideWithValue((bytes) async {
          descargada = bytes;
          return r'C:\Users\Ana\Documents\plantilla_prestamo_jj_wallet.xlsx';
        }),
      ],
    );
    final contenedor = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

    // 1. Sin préstamos, la pantalla Préstamo abre el formulario con la plantilla a la mano.
    await irAlMenu(tester, 'Préstamo');
    await capturar(
      'La pantalla Préstamo',
      'Sin préstamos, abre el formulario. El consejo de arriba y los botones «Importar desde Excel '
          'o CSV» y «Descargar plantilla» son lo nuevo.',
    );

    // 2. Descargar la plantilla vacía.
    await tocar(find.text('Descargar plantilla'));
    await capturar(
      'Descargar plantilla',
      'Se guarda donde elijas un Excel con tres hojas: Préstamo, Tabla e Instrucciones.',
    );
    guardar('plantilla_vacia.xlsx', descargada!);
    await dejarPasar();

    // 3. Soltar la plantilla llena sobre la ventana (como arrastrarla desde el escritorio).
    contenedor.read(archivoSoltadoProvider.notifier).soltar((
      nombre: 'Préstamo de ejemplo - plantilla llena.xlsx',
      bytes: llena,
    ));
    await tester.pumpAndSettle();
    await capturar(
      'Al soltar la plantilla llena',
      'La app llena sola el nombre, el banco, el monto, la tasa, el plazo, el desembolso, de qué '
          'cuenta se debita y la fecha tope.',
    );
    chequear('Nombre', campo('Nombre'), 'Préstamo de ejemplo');
    chequear('Banco', campo('Banco o cooperativa'), 'Boreal');
    chequear('Fecha tope', campo('Fecha tope'), '2');
    chequear(
      'Se debita de Boreal',
      find.widgetWithText(DropdownButtonFormField<String?>, 'Boreal').evaluate().length,
      1,
    );

    // 4. Lo que limpió y revisó.
    final tarjetaAvisos = find.textContaining('sobre la tabla del banco');
    await irA(tarjetaAvisos);
    await tocar(tarjetaAvisos);
    await capturar(
      'Lo que la app limpió',
      'Quitó la fila del desembolso (cuota 0) y la de totales, y leyó montos y fechas escritos como '
          'texto. Debajo, el resumen de la tabla: la primera cuota es de gracia (\$0).',
    );
    contenido().jumpTo(contenido().maxScrollExtent);
    await tester.pumpAndSettle();
    await capturar(
      'El final de la tabla',
      'Las 180 cuotas, hasta la última, que deja el saldo en \$0. Arriba empieza con la cuota de '
          'gracia.',
    );

    // 5. Las cuotas que ya se pagaron antes de usar la app: hasta el mes anterior.
    final antesDeEsteMes = filas
        .where((f) => f.vencimiento.periodo.compareTo(hoy.periodo) < 0)
        .length;
    final pagadasCampo = find.widgetWithText(TextFormField, 'Cuotas ya pagadas');
    await irA(pagadasCampo);
    await tester.enterText(pagadasCampo, '$antesDeEsteMes');
    await tester.pumpAndSettle();
    await capturar(
      'Cuotas ya pagadas',
      'La app cuenta las cuotas que ya vencieron y el botón «Usar…» las pone. Aquí marco las de los '
          'meses anteriores; la de este mes la confirmo en el Inicio.',
    );

    // 6. Guardar.
    await tocar(find.text('Guardar con la tabla del banco'));
    contenido().jumpTo(0);
    await tester.pumpAndSettle();
    await capturar(
      'El préstamo guardado',
      'Arriba dice de qué cuenta lo debita el banco y la fecha tope; «Cambiar» los corrige.',
    );
    final prestamo = await db.select(db.prestamos).getSingle();
    final cuotas = await db.select(db.cuotasPrestamo).get();
    final boreal = (await (db.select(
      db.cuentas,
    )..where((c) => c.nombre.equals('Boreal'))).getSingle()).id;
    chequear('Cuotas guardadas', cuotas.length, filas.length);
    chequear(
      'Cuotas marcadas como ya pagadas',
      cuotas.where((c) => c.estado == EstadoCuota.pagada).length,
      antesDeEsteMes,
    );
    chequear(
      'Capital total = monto',
      Dinero.suma(cuotas.map((c) => c.capital)).formatear(),
      const Dinero.centavos(3600000).formatear(),
    );
    chequear('Débito desde Boreal', prestamo.cuentaDebitoId == boreal, true);
    chequear('Fecha tope guardada', prestamo.diaDebito ?? '', 2);

    // 7. En el Inicio, desde la fecha tope: «¿Ya te debitaron la cuota?».
    final estaCuota = filas.firstWhere((f) => f.vencimiento.periodo == hoy.periodo);
    final saldoAntes = (await RepositorioMovimientos(db).saldos())[boreal]!;
    await irAlMenu(tester, 'Inicio');
    final confirmar = find.byKey(const Key('confirmar_debito'));
    chequear(
      'Aparece «¿Ya te debitaron la cuota?»',
      confirmar.evaluate().isNotEmpty,
      !hoy.esAntesDe(hoy.periodo.dia(2)),
    );
    if (confirmar.evaluate().isNotEmpty) {
      await irA(confirmar);
      await capturar(
        '¿Ya te debitaron la cuota?',
        'Desde el día 2 (la fecha tope), el Inicio pregunta por la cuota del mes, con el monto y la '
            'cuenta.',
      );
      await tocar(confirmar);
      await capturar(
        'Sí, ya se pagó',
        'Un toque registra tu aporte desde Boreal, el interés y los seguros como gasto del negocio y '
            'el capital. «Deshacer» lo quita.',
      );
      await dejarPasar();
      final saldoDespues = (await RepositorioMovimientos(db).saldos())[boreal]!;
      chequear(
        'Boreal baja exactamente la cuota',
        (saldoAntes - saldoDespues).formatear(),
        estaCuota.total.formatear(),
      );
      Future<Dinero> delaCuota(TipoMovimiento tipo) async => Dinero.centavos(
        (await db
                .customSelect(
                  'SELECT COALESCE(SUM(m.monto), 0) AS v FROM movimientos m '
                  'JOIN cuotas_prestamo c ON c.id = m.cuota_prestamo_id '
                  'WHERE m.eliminado_en IS NULL AND c.numero = ? AND m.tipo = ?',
                  variables: [Variable(estaCuota.numero), Variable(tipo.codigo)],
                )
                .getSingle())
            .read<int>('v'),
      );
      chequear(
        'Aporte de Titular = cuota',
        (await delaCuota(TipoMovimiento.aporte)).formatear(),
        estaCuota.total.formatear(),
      );
      chequear(
        'Gasto del negocio = interés + seguros',
        (await delaCuota(TipoMovimiento.gasto)).formatear(),
        (estaCuota.interes + estaCuota.desgravamen + estaCuota.incendio).formatear(),
      );
      chequear(
        'Pago de capital = capital',
        (await delaCuota(TipoMovimiento.pagoCapital)).formatear(),
        estaCuota.capital.formatear(),
      );

      // 8. Dónde queda registrado.
      await irAlMenu(tester, 'Cuentas');
      await capturar('Cuentas', 'Boreal ya tiene descontada la cuota.');
      await tocar(find.descendant(of: find.byType(AppBar), matching: find.text('Casa Mirador')));
      await irAlMenu(tester, 'Movimientos');
      await irA(find.text('Pago de capital').first);
      await capturar(
        'Movimientos de Casa Mirador',
        'La cuota queda en tres movimientos enlazados: tu aporte, el gasto por interés y seguros, y '
            'el pago de capital.',
      );
      await irAlMenu(tester, 'Aportes');
      await capturar('Aportes', 'La cuota debitada de Boreal cuenta como tu aporte al negocio.');
    }

    // 9. Una tabla mal copiada: la app dice qué revisar, fila por fila.
    await irAlMenu(tester, 'Préstamo');
    await tocar(find.widgetWithText(FilledButton, 'Nuevo préstamo'));
    elegido = (nombre: 'Préstamo de ejemplo - con errores.xlsx', bytes: conErrores);
    await tocar(find.text('Importar desde Excel o CSV'));
    await irA(tarjetaAvisos);
    await tocar(tarjetaAvisos);
    await capturar(
      'Una tabla mal copiada',
      'Falta una cuota a la mitad y otra está mal sumada: la app lo dice con el número de fila y de '
          'cuota, antes de guardar.',
    );
    final avisos = find.textContaining('• ').evaluate().map((e) => (e.widget as Text).data!);
    chequear(
      'Aviso de la cuota que falta (una sola vez)',
      avisos.where((a) => a.contains('Falta la cuota')).length,
      1,
    );
    chequear(
      'Aviso de la cuota mal sumada',
      avisos.where((a) => a.contains('no es capital + interés + seguros')).length,
      1,
    );
    await tocar(find.text('Guardar con la tabla del banco'));
    final error = find.textContaining('numeradas');
    if (error.evaluate().isNotEmpty) {
      await irA(error);
    }
    await capturar(
      'No se guarda una tabla incompleta',
      'Con una cuota faltante, la app no la guarda: hay que corregir el Excel y soltarlo de nuevo.',
    );
    chequear(
      'No guarda la tabla incompleta',
      await db.select(db.prestamos).get().then((l) => l.length),
      1,
    );

    expect(tester.takeException(), isNull);
    await cerrarAppDePrueba(tester, db);
    File(p.join(salida, 'resultados.json')).writeAsStringSync(
      const JsonEncoder.withIndent('  ')
          .convert({'fecha': hoy.iso, 'capturas': capturas, 'chequeos': chequeos}),
    );
    final fallidos = chequeos.where((c) => c['ok'] != true).toList();
    // ignore: avoid_print
    print(
      'Paso a paso: ${capturas.length} capturas, ${chequeos.length} cifras comparadas, '
      '${fallidos.length} diferencias.',
    );
    for (final f in fallidos) {
      // ignore: avoid_print
      print('  DIFERENCIA ${f['que']}: pantalla ${f['mostrado']} / base ${f['esperado']}');
    }
    expect(fallidos, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 5)));
}
