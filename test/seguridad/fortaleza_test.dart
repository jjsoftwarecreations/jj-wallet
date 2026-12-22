import 'package:jj_wallet/seguridad/fortaleza.dart';
import 'package:test/test.dart';

void main() {
  test('menos de 12 caracteres no sirve e indica cuántos lleva', () {
    final f = evaluarFortaleza('corta123!');
    expect(f.nivel, NivelFortaleza.insuficiente);
    expect(f.aceptable, isFalse);
    expect(f.consejo, contains('llevas 9'));
  });

  test('cuenta caracteres, no unidades UTF-16 (ñ y tildes)', () {
    expect(evaluarFortaleza('ñandúpingüino').aceptable, isTrue); // 13 caracteres
  });

  test('repeticiones y secuencias largas no sirven', () {
    for (final mala in [
      'aaaaaaaaaaaa',
      'abababababab',
      'abcdefghijklmn',
      '123456789012',
      'zyxwvutsrqpo',
    ]) {
      expect(evaluarFortaleza(mala).nivel, NivelFortaleza.insuficiente, reason: mala);
    }
  });

  test('palabras comunes bajan el nivel y lo explican', () {
    final f = evaluarFortaleza('miPassword2026');
    expect(f.nivel, NivelFortaleza.debil);
    expect(f.consejo, contains('comunes'));
  });

  test('el largo y la variedad suben el nivel', () {
    expect(evaluarFortaleza('tortuga marina').nivel, NivelFortaleza.debil);
    expect(evaluarFortaleza('Tortuga marina 7').nivel, NivelFortaleza.buena);
    expect(evaluarFortaleza('la luna duerme junto al conejo').nivel, NivelFortaleza.buena);
    final muyBuena = evaluarFortaleza('La Luna duerme junto a Bolita 2026');
    expect(muyBuena.nivel, NivelFortaleza.muyBuena);
    expect(muyBuena.consejo, isNull);
  });

  test('las etiquetas están en español', () {
    expect(NivelFortaleza.values.map((n) => n.etiqueta), [
      'No sirve',
      'Débil',
      'Aceptable',
      'Buena',
      'Muy buena',
    ]);
  });
}
