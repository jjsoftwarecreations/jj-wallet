import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/datos/ubicacion.dart';
import 'package:path/path.dart' as p;

void main() {
  group('resolverRutaCarpetaDatos', () {
    test('en release usa datos/ junto al exe', () {
      final ruta = resolverRutaCarpetaDatos(
        esDebug: false,
        rutaEjecutable: p.join('E:', 'JJ_Wallet', 'jj_wallet.exe'),
        directorioActual: p.join('C:', 'otro'),
      );
      expect(ruta, p.join('E:', 'JJ_Wallet', 'datos'));
    });

    test('en debug usa .datos_dev/ en el directorio del proyecto', () {
      final ruta = resolverRutaCarpetaDatos(
        esDebug: true,
        rutaEjecutable: p.join('C:', 'flutter', 'jj_wallet.exe'),
        directorioActual: p.join('C:', 'proyecto'),
      );
      expect(ruta, p.join('C:', 'proyecto', '.datos_dev'));
    });
  });

  group('prepararCarpetaDatos', () {
    late Directory temporal;

    setUp(() => temporal = Directory.systemTemp.createTempSync('jj_wallet_ubicacion_'));
    tearDown(() => temporal.deleteSync(recursive: true));

    test('crea la carpeta y no deja el archivo de prueba de escritura', () {
      final carpeta = prepararCarpetaDatos(p.join(temporal.path, 'datos'));
      expect(carpeta.existsSync(), isTrue);
      expect(carpeta.listSync(), isEmpty);
    });

    test('si no se puede crear, lanza un error con mensaje en español', () {
      // Un archivo ocupa el lugar donde tendría que ir la carpeta.
      final bloqueo = File(p.join(temporal.path, 'datos'))..writeAsStringSync('x');
      expect(
        () => prepararCarpetaDatos(p.join(bloqueo.path, 'sub')),
        throwsA(
          isA<CarpetaDatosNoDisponible>().having(
            (e) => e.mensaje,
            'mensaje',
            contains('no puede guardar datos'),
          ),
        ),
      );
    });
  });
}
