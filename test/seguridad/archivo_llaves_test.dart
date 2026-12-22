import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:jj_wallet/seguridad/archivo_llaves.dart';
import 'package:jj_wallet/seguridad/errores_seguridad.dart';
import 'package:jj_wallet/seguridad/kdf.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  final llaveDatos = Uint8List.fromList(List<int>.generate(32, (i) => i * 7 % 256));

  Future<Sobre> sobre(String secreto, UsoSobre uso) => envolver(
    llaveDatos: llaveDatos,
    secreto: secreto,
    parametros: ParametrosKdf.prueba,
    uso: uso,
  );

  test('el secreto correcto recupera la llave de datos', () async {
    final s = await sobre('frase correcta de prueba', UsoSobre.contrasena);
    final llave = await desenvolver(
      sobre: s,
      secreto: 'frase correcta de prueba',
      uso: UsoSobre.contrasena,
    );
    expect(llave, llaveDatos);
  });

  test('un secreto incorrecto no revela nada: devuelve null', () async {
    final s = await sobre('frase correcta de prueba', UsoSobre.contrasena);
    final llave = await desenvolver(
      sobre: s,
      secreto: 'frase incorrecta',
      uso: UsoSobre.contrasena,
    );
    expect(llave, isNull);
  });

  test('el sobre no contiene la llave en claro y cada envoltura es distinta', () async {
    final a = await sobre('frase correcta de prueba', UsoSobre.contrasena);
    final b = await sobre('frase correcta de prueba', UsoSobre.contrasena);
    expect(a.cifrado, isNot(llaveDatos));
    expect(a.sal, isNot(b.sal));
    expect(a.nonce, isNot(b.nonce));
    expect(a.cifrado, isNot(b.cifrado));
  });

  test('un sobre usado en el lugar del otro no abre (datos autenticados)', () async {
    final s = await sobre('mismo secreto para ambos', UsoSobre.recuperacion);
    final llave = await desenvolver(
      sobre: s,
      secreto: 'mismo secreto para ambos',
      uso: UsoSobre.contrasena,
    );
    expect(llave, isNull);
  });

  test('un sobre alterado no abre', () async {
    final s = await sobre('frase correcta de prueba', UsoSobre.contrasena);
    final alterado = Sobre(
      parametros: s.parametros,
      sal: s.sal,
      nonce: s.nonce,
      cifrado: Uint8List.fromList(s.cifrado)..[0] ^= 1,
      mac: s.mac,
    );
    final llave = await desenvolver(
      sobre: alterado,
      secreto: 'frase correcta de prueba',
      uso: UsoSobre.contrasena,
    );
    expect(llave, isNull);
  });

  group('archivo llaves.json', () {
    late Directory temporal;
    late File archivo;

    setUp(() {
      temporal = Directory.systemTemp.createTempSync('jj_wallet_llaves_');
      archivo = File(p.join(temporal.path, 'llaves.json'));
    });
    tearDown(() => temporal.deleteSync(recursive: true));

    Future<ArchivoLlaves> crear() async => ArchivoLlaves(
      contrasena: await sobre('contraseña de prueba', UsoSobre.contrasena),
      recuperacion: await sobre('CLAVEDERECUPERACION', UsoSobre.recuperacion),
      creadoEn: DateTime.utc(2026, 9, 28, 12),
      actualizadoEn: DateTime.utc(2026, 9, 28, 12),
    );

    test('se escribe, se lee y los sobres siguen abriendo', () async {
      (await crear()).escribir(archivo);
      expect(File('${archivo.path}.tmp').existsSync(), isFalse);
      final leido = ArchivoLlaves.leer(archivo);
      expect(leido.creadoEn, DateTime.utc(2026, 9, 28, 12));
      expect(leido.contrasena.milisegundosMedidos, isNotNull);
      expect(
        await desenvolver(
          sobre: leido.sobre(UsoSobre.recuperacion),
          secreto: 'CLAVEDERECUPERACION',
          uso: UsoSobre.recuperacion,
        ),
        llaveDatos,
      );
    });

    test('el archivo está versionado y guarda los parámetros de Argon2id', () async {
      (await crear()).escribir(archivo);
      final json = jsonDecode(archivo.readAsStringSync()) as Map<String, Object?>;
      expect(json['formato'], 'jj_wallet.llaves');
      expect(json['version'], 1);
      final sobres = json['sobres']! as Map<String, Object?>;
      final kdf = (sobres['contrasena']! as Map<String, Object?>)['kdf']! as Map<String, Object?>;
      expect(kdf['algoritmo'], 'argon2id');
      expect(kdf['version'], 19);
      expect(base64.decode(kdf['sal']! as String), hasLength(16));
    });

    test('no guarda la contraseña, la clave ni la llave de datos en claro', () async {
      (await crear()).escribir(archivo);
      final texto = archivo.readAsStringSync();
      expect(texto, isNot(contains('contraseña de prueba')));
      expect(texto, isNot(contains('CLAVEDERECUPERACION')));
      expect(texto, isNot(contains(base64.encode(llaveDatos))));
    });

    test('cambiar la contraseña conserva el sobre de recuperación', () async {
      final original = await crear();
      final nuevo = original.conContrasena(
        await sobre('otra contraseña nueva', UsoSobre.contrasena),
      );
      expect(nuevo.recuperacion, same(original.recuperacion));
      expect(nuevo.creadoEn, original.creadoEn);
      expect(nuevo.actualizadoEn.isAfter(original.actualizadoEn), isTrue);
    });

    test('un archivo dañado o de otra versión lanza LlavesDanadas', () async {
      (await crear()).escribir(archivo);
      final bueno = jsonDecode(archivo.readAsStringSync()) as Map<String, Object?>;
      for (final malo in [
        '',
        '{no es json',
        '[]',
        jsonEncode({...bueno, 'version': 2}),
        jsonEncode({...bueno, 'formato': 'otro'}),
        jsonEncode({...bueno, 'sobres': <String, Object>{}}),
      ]) {
        expect(() => ArchivoLlaves.desdeTexto(malo), throwsA(isA<LlavesDanadas>()), reason: malo);
      }
    });
  });
}
