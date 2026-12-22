import 'dart:io';

import 'package:test/test.dart';

/// Quita comentarios y literales de texto para revisar solo el código.
String soloCodigo(String fuente) => fuente
    .replaceAll(RegExp(r"r?'''[\s\S]*?'''"), "''")
    .replaceAll(RegExp(r'r?"""[\s\S]*?"""'), "''")
    .replaceAll(RegExp(r"r?'(?:\\.|[^'\\\n])*'"), "''")
    .replaceAll(RegExp(r'r?"(?:\\.|[^"\\\n])*"'), "''")
    .replaceAll(RegExp(r'//.*'), '');

List<File> archivosDart(String carpeta) =>
    Directory(carpeta)
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();

void main() {
  test('core/ no usa double, num ni división con decimales (5.1)', () {
    final prohibido = RegExp(r'\bdouble\b|\bnum\b|toDouble|toStringAsFixed| / ');
    final archivos = archivosDart('lib/core');
    expect(archivos, isNotEmpty);
    for (final archivo in archivos) {
      final codigo = soloCodigo(archivo.readAsStringSync());
      expect(prohibido.firstMatch(codigo)?.group(0), isNull, reason: archivo.path);
    }
  });

  test('core/ y motores/ no dependen de Flutter ni de Drift (sección 4)', () {
    final prohibido = RegExp(r'''import\s+['"]package:(flutter|drift|sqlite3)[/_]''');
    for (final archivo in [...archivosDart('lib/core'), ...archivosDart('lib/motores')]) {
      expect(prohibido.hasMatch(archivo.readAsStringSync()), isFalse, reason: archivo.path);
    }
  });

  test('el filtro de la prueba sí detecta double y la división', () {
    expect(soloCodigo('final x = 1.0 as double; // double'), contains('double'));
    expect(soloCodigo("final t = 'double';"), isNot(contains('double')));
    expect(soloCodigo('final y = a / b;'), contains(' / '));
  });
}
