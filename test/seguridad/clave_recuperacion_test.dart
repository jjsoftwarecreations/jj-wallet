import 'dart:typed_data';

import 'package:jj_wallet/seguridad/clave_recuperacion.dart';
import 'package:test/test.dart';

void main() {
  test('formato: 7 grupos de 4 caracteres sin letras ambiguas', () {
    for (var i = 0; i < 200; i++) {
      final clave = ClaveRecuperacion.generar();
      expect(
        clave.formateada,
        matches(RegExp(r'^([0-9A-HJKMNP-TV-Z]{4}-){6}[0-9A-HJKMNP-TV-Z]{4}$')),
      );
      expect(clave.grupos, hasLength(gruposClaveRecuperacion));
      expect(clave.secreto, hasLength(28));
    }
  });

  test('cada clave es distinta', () {
    final claves = {for (var i = 0; i < 500; i++) ClaveRecuperacion.generar().secreto};
    expect(claves, hasLength(500));
  });

  test('codifica los 128 bits: bytes distintos dan claves distintas y es determinista', () {
    final ceros = ClaveRecuperacion.desdeBytes(Uint8List(16));
    final uno = ClaveRecuperacion.desdeBytes(Uint8List(16)..[15] = 1);
    expect(ceros.secreto.substring(0, 26), '0' * 26);
    expect(uno.secreto.substring(0, 26), '${'0' * 25}4'); // 1 << 2 bits de relleno = 4
    expect(ClaveRecuperacion.desdeBytes(Uint8List(16)), ceros);
    expect(() => ClaveRecuperacion.desdeBytes(Uint8List(15)), throwsArgumentError);
  });

  test('se lee tal como se imprimió, sin guiones, en minúsculas o con espacios', () {
    final clave = ClaveRecuperacion.generar();
    for (final variante in [
      clave.formateada,
      clave.secreto,
      clave.formateada.toLowerCase(),
      clave.grupos.join(' '),
      '  ${clave.formateada}  ',
    ]) {
      expect(ClaveRecuperacion.parsear(variante).valorOLanzar, clave, reason: variante);
    }
  });

  test('corrige O por 0 e I o L por 1 al copiar a mano', () {
    final clave = ClaveRecuperacion.desdeBytes(Uint8List(16));
    final conLetras = clave.secreto.replaceFirst('0', 'O').replaceFirst('0', 'o');
    expect(ClaveRecuperacion.parsear(conLetras).valorOLanzar, clave);
    expect(ClaveRecuperacion.normalizar('il-O'), '110');
  });

  test('detecta claves incompletas y errores de copia', () {
    final clave = ClaveRecuperacion.generar();
    expect(
      ClaveRecuperacion.parsear(clave.secreto.substring(1)).errorONulo?.codigo,
      'clave_recuperacion_formato',
    );
    expect(ClaveRecuperacion.parsear('').errorONulo?.codigo, 'clave_recuperacion_formato');
    expect(
      ClaveRecuperacion.parsear('${clave.secreto.substring(0, 27)}U').errorONulo?.codigo,
      'clave_recuperacion_formato',
    );
    // Cambiar un solo carácter de datos lo detecta la suma de verificación (casi siempre: 10 bits).
    var detectados = 0;
    for (final c in '0123456789ABCDEFGHJKMNPQRSTVWXYZ'.split('')) {
      if (c == clave.secreto[5]) {
        continue;
      }
      final alterada = clave.secreto.replaceRange(5, 6, c);
      if (ClaveRecuperacion.parsear(alterada).errorONulo?.codigo ==
          'clave_recuperacion_verificacion') {
        detectados++;
      }
    }
    expect(detectados, greaterThanOrEqualTo(29));
  });

  test('toString no muestra la clave', () {
    final clave = ClaveRecuperacion.generar();
    expect(clave.toString(), isNot(contains(clave.grupos.first)));
    expect(clave.hashCode, ClaveRecuperacion.parsear(clave.formateada).valorOLanzar.hashCode);
  });
}
