import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/datos/registro_tecnico.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temporal;
  late Directory logs;

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('jj_wallet_logs_');
    logs = Directory(p.join(temporal.path, 'logs'));
  });
  tearDown(() => temporal.deleteSync(recursive: true));

  RegistroTecnico registro({int tamano = 256 * 1024}) =>
      RegistroTecnico(logs, tamanoMaximo: tamano, reloj: () => DateTime.utc(2026, 9, 29, 10, 30));

  test('anota eventos con fecha y crea la carpeta', () {
    registro()
      ..inicio('1.0.0')
      ..evento('desbloqueo')
      ..evento('bloqueo', 'por inactividad');
    expect(registro().actual.readAsLinesSync(), [
      '2026-09-29T10:30:00.000Z INFO  inicio · JJ Wallet 1.0.0',
      '2026-09-29T10:30:00.000Z INFO  desbloqueo',
      '2026-09-29T10:30:00.000Z INFO  bloqueo · por inactividad',
    ]);
  });

  test('ningún número llega al registro: ni en los detalles ni en los errores', () {
    final r = registro()..evento('prueba', r'gasto de $1,234.56 el 29/09');
    r.error(StateError(r'El monto 4321.87 no cuadra'), StackTrace.current);
    final texto = r.actual.readAsStringSync();
    expect(texto, contains(r'prueba · gasto de $#,###.## el ##/##'));
    expect(texto, contains('ERROR StateError: Bad state: El monto ####.## no cuadra'));
    expect(texto, isNot(contains('1,234.56')));
    expect(texto, isNot(contains('4321')));
    expect(texto, contains('registro_tecnico_test.dart'), reason: 'la pila sí se guarda');
    expect(RegistroTecnico.sinDigitos('abc 123'), 'abc ###');
    r.error(ArgumentError('sin pila'), null);
    expect(
      r.actual.readAsStringSync(),
      contains('ERROR ArgumentError: Invalid argument(s): sin pila'),
    );
  });

  test('rota al pasar el tamaño máximo y conserva solo los 3 anteriores', () {
    final r = registro(tamano: 200);
    for (var i = 0; i < 40; i++) {
      r.evento('evento_de_prueba_con_un_nombre_largo');
    }
    final archivos = logs.listSync().map((f) => p.basename(f.path)).toSet();
    expect(archivos, {'jj_wallet.log', 'jj_wallet.1.log', 'jj_wallet.2.log', 'jj_wallet.3.log'});
    for (final nombre in archivos) {
      expect(File(p.join(logs.path, nombre)).lengthSync(), lessThanOrEqualTo(200 + 100));
    }
  });

  test('si no se puede escribir, la app sigue sin errores', () {
    // Un archivo en el lugar de la carpeta: no se puede crear `logs`.
    File(logs.path).writeAsStringSync('ocupado');
    expect(() => registro().evento('desbloqueo'), returnsNormally);
  });
}
