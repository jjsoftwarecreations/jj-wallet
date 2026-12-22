import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/verificar_sin_red.dart';

Map<String, Object?> arbol({
  List<String> directas = const [],
  List<String> dev = const [],
  Map<String, List<String>> otros = const {},
}) => {
  'root': 'jj_wallet',
  'packages': [
    {'name': 'jj_wallet', 'directDependencies': directas, 'devDependencies': dev},
    for (final e in otros.entries) {'name': e.key, 'dependencies': e.value},
  ],
};

List<String> problemas(Map<String, Object?> deps, {Importa? importa}) =>
    revisarDependencias(deps, importa ?? (_, _) => true).problemas;

void main() {
  test('un árbol limpio no tiene problemas', () {
    expect(
      problemas(
        arbol(
          directas: ['drift'],
          otros: {
            'drift': ['sqlite3'],
          },
        ),
      ),
      isEmpty,
    );
  });

  test('detecta un paquete de red declarado en pubspec.yaml', () {
    expect(problemas(arbol(directas: ['dio'])), ['pubspec.yaml declara «dio».']);
  });

  test('detecta SDKs por prefijo, también en dev_dependencies', () {
    expect(problemas(arbol(dev: ['firebase_analytics'])), hasLength(1));
  });

  test('detecta un paquete de red arrastrado por una dependencia de ejecución', () {
    final encontrados = problemas(
      arbol(
        directas: ['graficos'],
        otros: {
          'graficos': ['http'],
        },
      ),
    );
    expect(encontrados, ['La app usa «http» a través de: graficos.']);
  });

  test('un paquete de red declarado pero nunca importado es solo un aviso', () {
    final revision = revisarDependencias(
      arbol(
        directas: ['file_selector'],
        otros: {
          'file_selector': ['http'],
        },
      ),
      (_, _) => false,
    );
    expect(revision.problemas, isEmpty);
    expect(revision.avisos, hasLength(1));
  });

  test('permite red en dependencias transitivas de herramientas de desarrollo', () {
    expect(
      problemas(
        arbol(
          dev: ['build_runner'],
          otros: {
            'build_runner': ['http'],
          },
        ),
      ),
      isEmpty,
    );
  });

  test('el código propio no puede usar clases de red de dart:io', () {
    final temporal = Directory.systemTemp.createTempSync('jj_wallet_red_');
    addTearDown(() => temporal.deleteSync(recursive: true));
    File('${temporal.path}/limpio.dart').writeAsStringSync('''
import 'dart:io';
// Un comentario que menciona HttpClient no cuenta.
void f() => File('x');
''');
    expect(redEnCodigoPropio(temporal), isEmpty);

    File('${temporal.path}/red.dart').writeAsStringSync('''
import 'dart:io';
Future<void> g() async => Socket.connect('ejemplo.com', 80);
''');
    final usos = redEnCodigoPropio(temporal);
    expect(
      usos.single,
      endsWith("red.dart:2: Future<void> g() async => Socket.connect('ejemplo.com', 80);"),
    );
    expect(redEnCodigoPropio(Directory('lib')), isEmpty, reason: 'la app real no usa red');
  });
}
