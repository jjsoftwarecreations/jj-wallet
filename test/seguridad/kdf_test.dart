import 'dart:convert';
import 'dart:typed_data';

import 'package:jj_wallet/seguridad/kdf.dart';
import 'package:test/test.dart';

String hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  test(
    'Argon2id coincide con el vector de referencia (password/somesalt, t=2, m=64 MiB, p=1)',
    () async {
      // Vector de la implementación de referencia de Argon2 (test.c, Argon2id v0x13).
      final llave = await derivarLlave(
        'password',
        Uint8List.fromList(utf8.encode('somesalt')),
        const ParametrosKdf(memoriaKiB: 65536, iteraciones: 2),
      );
      expect(hex(llave), '09316115d5cf24ed5a15a31a3ba326e5cf32edc24702987c02b6566f61913cf7');
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test('misma entrada, misma llave; otra sal u otra contraseña, otra llave', () async {
    final sal = Uint8List(16);
    final a = await derivarLlave('contraseña larga', sal, ParametrosKdf.prueba);
    final b = await derivarLlave('contraseña larga', sal, ParametrosKdf.prueba);
    final c = await derivarLlave('contraseña larga', Uint8List(16)..[0] = 1, ParametrosKdf.prueba);
    final d = await derivarLlave('contraseña largA', sal, ParametrosKdf.prueba);
    expect(a, hasLength(32));
    expect(a, b);
    expect(a, isNot(c));
    expect(a, isNot(d));
  });

  test('bytesAleatorios devuelve la cantidad pedida y no se repite', () {
    expect(bytesAleatorios(16), hasLength(16));
    expect(bytesAleatorios(32), isNot(bytesAleatorios(32)));
  });

  test('parámetros: JSON de ida y vuelta y rechazo de otro algoritmo', () {
    const p = ParametrosKdf(memoriaKiB: 65536, iteraciones: 5);
    expect(ParametrosKdf.desdeJson(p.aJson()), p);
    expect(p.toString(), contains('t=5'));
    expect(p.hashCode, ParametrosKdf.desdeJson(p.aJson()).hashCode);
    expect(
      () => ParametrosKdf.desdeJson({...p.aJson(), 'algoritmo': 'scrypt'}),
      throwsFormatException,
    );
    expect(() => ParametrosKdf.desdeJson({...p.aJson(), 'version': 16}), throwsFormatException);
  });

  group('calibrar', () {
    /// Simula un equipo donde una iteración con 64 MiB tarda [msPorIteracion].
    Future<int> Function(ParametrosKdf) equipo(int msPorIteracion) =>
        (p) async => msPorIteracion * p.iteraciones * p.memoriaKiB ~/ 65536;

    test('equipo rápido: sube las iteraciones hasta rondar 0,8 s', () async {
      final c = await calibrarKdf(medir: equipo(100));
      expect(c.parametros, const ParametrosKdf(memoriaKiB: 65536, iteraciones: 8));
      expect(c.milisegundos, inInclusiveRange(500, 1500));
    });

    test('equipo de gama media (≈160 ms por iteración): 5 iteraciones', () async {
      final c = await calibrarKdf(medir: equipo(160));
      expect(c.parametros.iteraciones, 5);
      expect(c.milisegundos, inInclusiveRange(500, 1500));
    });

    test('nunca baja de 3 iteraciones si el tiempo es aceptable', () async {
      final c = await calibrarKdf(medir: equipo(400));
      expect(c.parametros, ParametrosKdf.inicial);
      expect(c.milisegundos, 1200);
    });

    test('equipo lento: baja iteraciones y luego memoria, sin pasar del mínimo', () async {
      final lento = await calibrarKdf(medir: equipo(700));
      expect(lento.parametros, const ParametrosKdf(memoriaKiB: 65536, iteraciones: 2));

      final muyLento = await calibrarKdf(medir: equipo(2000));
      expect(muyLento.parametros, ParametrosKdf.minimo);
    });
  });
}
