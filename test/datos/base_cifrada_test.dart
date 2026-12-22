import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/datos/base/base_cifrada.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Directory temporal;
  late String ruta;
  final llave = Uint8List.fromList(List<int>.generate(32, (i) => 255 - i));

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('jj_wallet_cifrado_');
    ruta = p.join(temporal.path, 'prueba.db');
  });

  tearDown(() => temporal.deleteSync(recursive: true));

  void crearConDato() {
    final db = abrirBaseCifrada(ruta, llave);
    db.execute("CREATE TABLE t (x TEXT); INSERT INTO t VALUES ('DATO_SECRETO_VISIBLE');");
    db.close();
  }

  test('la biblioteca cargada tiene cifrado y usa el esquema sqlcipher', () {
    final db = abrirBaseCifrada(ruta, llave);
    addTearDown(db.close);
    expect(cifradoActivo(db), esquemaCifrado);
  });

  test('el archivo no tiene cabecera SQLite ni texto en claro', () {
    crearConDato();
    final archivo = File(ruta);
    expect(tieneCabeceraSqliteEnClaro(archivo), isFalse);
    expect(String.fromCharCodes(archivo.readAsBytesSync()).contains('DATO_SECRETO'), isFalse);
  });

  test('SQLite normal (sin llave) no puede leer la base', () {
    crearConDato();
    expect(esLegibleSinLlave(ruta), isFalse);
  });

  test('una llave errónea es rechazada', () {
    crearConDato();
    final otra = Uint8List(32);
    expect(
      () => abrirBaseCifrada(ruta, otra),
      throwsA(isA<SqliteException>().having((e) => e.extendedResultCode, 'código', 26)),
    );
  });

  test('la llave correcta reabre la base y lee el dato', () {
    crearConDato();
    final db = abrirBaseCifrada(ruta, llave);
    addTearDown(db.close);
    expect(db.select('SELECT x FROM t').first['x'], 'DATO_SECRETO_VISIBLE');
  });

  test('una llave de longitud distinta a 32 bytes se rechaza', () {
    expect(() => abrirBaseCifrada(ruta, Uint8List(16)), throwsArgumentError);
  });

  test('una base SQLite sin cifrar sí es legible (control de la prueba)', () {
    final db = sqlite3.open(ruta)..execute('CREATE TABLE t (x);');
    db.close();
    expect(tieneCabeceraSqliteEnClaro(File(ruta)), isTrue);
    expect(esLegibleSinLlave(ruta), isTrue);
  });
}
