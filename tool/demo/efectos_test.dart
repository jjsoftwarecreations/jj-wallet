// Cuadros de la app con los efectos del estilo hacker encendidos (Hito 20), a mitad de animación:
// las cifras descifrándose, los gráficos creciendo, el escáner sobre las columnas y la cinta de
// registro corriendo. Las capturas del recorrido van con los efectos apagados (la app quieta);
// estas muestran el movimiento. Deja e01.png… y resultados.json con sus títulos.
//
// Uso (desde la raíz del proyecto):
//   flutter test tool/demo/efectos_test.dart --dart-define=SALIDA=C:\ruta\efectos
//
// No toca datos reales: todo pasa en una base en memoria. No es parte de la suite.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/compartido/hacker.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:path/path.dart' as p;

import '../../test/funciones/ayudantes.dart';
import 'capturas.dart';
import 'crear_demo_test.dart' show sembrarDemo;

const salida = String.fromEnvironment('SALIDA');

void main() {
  testWidgets('cuadros con los efectos encendidos', (tester) async {
    if (salida.isEmpty) {
      fail('Indica la carpeta con --dart-define=SALIDA=...');
    }
    Directory(salida).createSync(recursive: true);
    await cargarFuentesReales(tester);
    final db = AppDatabase.enMemoria();
    await sembrarDemo(db);

    final capturas = <Map<String, String>>[];
    Future<void> capturar(String titulo, String nota) async {
      final nombre = 'e${(capturas.length + 1).toString().padLeft(2, '0')}.png';
      File(p.join(salida, nombre)).writeAsBytesSync(await capturaPng(tester, sinEsperar: true));
      capturas.add({'archivo': nombre, 'titulo': titulo, 'nota': nota});
    }

    Future<void> avanzar(int milisegundos) => tester.pump(Duration(milliseconds: milisegundos));

    await abrirAppDePrueba(tester, db, efectos: true);
    expect(EfectosHacker.de(tester.element(find.text('Hola'))), isTrue);

    // Al entrar a una pantalla, las cifras se descifran y los gráficos crecen.
    await irAlMenu(tester, 'Análisis', esperar: false);
    await avanzar(50);
    await avanzar(280);
    await capturar(
      'Análisis: entrando',
      'Las cifras clave a medio descifrar (los dígitos bailan y se fijan de izquierda a derecha) y '
          'las columnas y la dona creciendo desde cero.',
    );
    await avanzar(2400);
    await capturar(
      'Análisis: el escáner',
      'La línea cian recorre las columnas de izquierda a derecha, una y otra vez. Las cifras ya '
          'están fijas y con brillo.',
    );

    await irAlMenu(tester, 'Inicio', esperar: false);
    await avanzar(50);
    await avanzar(260);
    await capturar(
      'Inicio: entrando',
      'Tus tres cifras descifrándose. Abajo, la cinta de registro ya corre con los últimos '
          'movimientos.',
    );
    await avanzar(1600);
    final lista = tester
        .state<ScrollableState>(
          find.ancestor(of: find.text('Hola'), matching: find.byType(Scrollable)).first,
        )
        .position;
    lista.jumpTo(lista.maxScrollExtent);
    await avanzar(1500);
    await capturar(
      'Inicio: los gráficos',
      'Los últimos seis meses con el escáner sobre las columnas y el anillo girando alrededor de la '
          'dona. La cinta avanzó respecto de la captura anterior.',
    );

    expect(tester.takeException(), isNull);
    // Con los efectos encendidos la app no se queda quieta: se cierra avanzando a mano.
    await tester.pumpWidget(const SizedBox());
    final cierre = db.close();
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    await cierre;
    File(p.join(salida, 'resultados.json'))
        .writeAsStringSync(const JsonEncoder.withIndent('  ').convert({'capturas': capturas}));
    // ignore: avoid_print
    print('Efectos: ${capturas.length} cuadros.');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
