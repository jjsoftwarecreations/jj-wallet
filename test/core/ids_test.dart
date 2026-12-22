import 'dart:math';

import 'package:jj_wallet/core/ids.dart';
import 'package:test/test.dart';

void main() {
  test('nuevoId genera UUID v7 válidos y únicos', () {
    final ids = List.generate(5000, (_) => nuevoId());
    expect(ids.every(esUuidV7), isTrue);
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('el orden de los ids es el orden de creación, aun en el mismo milisegundo', () {
    final ids = List.generate(10000, (_) => nuevoId());
    final ordenados = [...ids]..sort();
    expect(ordenados, ids);
  });

  test('codifica el milisegundo del reloj', () {
    final generador = GeneradorIds(reloj: () => 1790000000000, aleatorio: Random(1));
    expect(milisegundosDeUuidV7(generador.nuevo()), 1790000000000);
  });

  test('si se agota el contador del milisegundo, pasa al siguiente sin perder el orden', () {
    final generador = GeneradorIds(reloj: () => 1000, aleatorio: Random(7));
    final ids = List.generate(5000, (_) => generador.nuevo());
    expect(([...ids]..sort()), ids);
    expect(ids.toSet(), hasLength(5000));
    expect(milisegundosDeUuidV7(ids.first), 1000);
    expect(milisegundosDeUuidV7(ids.last), greaterThan(1000));
  });

  test('si el reloj retrocede, los ids siguen creciendo', () {
    var ahora = 5000;
    final generador = GeneradorIds(reloj: () => ahora, aleatorio: Random(3));
    final antes = generador.nuevo();
    ahora = 4000;
    final despues = generador.nuevo();
    expect(despues.compareTo(antes), greaterThan(0));
  });

  test('esUuidV7 rechaza otros formatos', () {
    expect(esUuidV7('00000000-0000-4000-8000-000000000000'), isFalse); // v4
    expect(esUuidV7('0192a0b0-0000-7000-c000-000000000000'), isFalse); // variante incorrecta
    expect(esUuidV7('0192A0B0-0000-7000-8000-000000000000'), isFalse); // mayúsculas
    expect(esUuidV7('no-es-un-id'), isFalse);
  });
}
