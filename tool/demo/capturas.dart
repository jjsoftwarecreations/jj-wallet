// Ayudas de las herramientas que dibujan la app en PNG (el recorrido y el paso a paso del
// préstamo): las fuentes reales de Windows y la captura de la ventana.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

Future<void> _cargarFuente(String familia, List<String> archivos) async {
  // Una edición de Windows puede no traer alguna: se sigue con las que estén.
  final presentes = archivos.where((archivo) => File(archivo).existsSync());
  if (presentes.isEmpty) {
    return;
  }
  final cargador = FontLoader(familia);
  for (final archivo in presentes) {
    cargador.addFont(Future.value(ByteData.sublistView(File(archivo).readAsBytesSync())));
  }
  await cargador.load();
}

/// Las fuentes reales en lugar de la de las pruebas (que dibuja cuadros): la letra de terminal de
/// la app (Cascadia Mono, con sus respaldos), Segoe UI y los íconos de Material.
Future<void> cargarFuentesReales(WidgetTester tester) async {
  final fuentes = p.join(Platform.environment['WINDIR'] ?? r'C:\Windows', 'Fonts');
  final flutter = p.join(Platform.environment['FLUTTER_ROOT'] ?? r'C:\dev\flutter', 'bin', 'cache');
  await tester.runAsync(() async {
    await _cargarFuente('Roboto', [
      p.join(fuentes, 'segoeui.ttf'),
      p.join(fuentes, 'segoeuib.ttf'),
      p.join(fuentes, 'seguisb.ttf'),
    ]);
    // Las mismas familias que nombra `TemaKali`: en la app las pone Windows.
    await _cargarFuente('Cascadia Mono', [p.join(fuentes, 'CascadiaMono.ttf')]);
    await _cargarFuente('Consolas', [
      p.join(fuentes, 'consola.ttf'),
      p.join(fuentes, 'consolab.ttf'),
    ]);
    await _cargarFuente('Malgun Gothic', [p.join(fuentes, 'malgun.ttf')]);
    await _cargarFuente('Segoe UI Symbol', [p.join(fuentes, 'seguisym.ttf')]);
    await _cargarFuente('MaterialIcons', [
      p.join(flutter, 'artifacts', 'material_fonts', 'materialicons-regular.otf'),
    ]);
  });
}

/// La ventana de la app, tal como se ve ahora, en PNG. Con los efectos encendidos nunca se queda
/// quieta: entonces se captura [sinEsperar], en el cuadro en que esté.
Future<Uint8List> capturaPng(WidgetTester tester, {bool sinEsperar = false}) async {
  if (!sinEsperar) {
    await tester.pumpAndSettle();
  }
  final vista = tester.binding.renderViews.first;
  final capa = vista.debugLayer! as OffsetLayer;
  final bytes = await tester.runAsync(() async {
    final imagen = await capa.toImage(Offset.zero & vista.size);
    return imagen.toByteData(format: ui.ImageByteFormat.png);
  });
  return bytes!.buffer.asUint8List();
}
