import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

/// Esquema de cifrado de SQLite3MultipleCiphers que usa JJ Wallet (formato SQLCipher 4).
const esquemaCifrado = 'sqlcipher';

/// Longitud de la llave de datos en bytes.
const longitudLlave = 32;

/// La biblioteca de SQLite cargada no trae cifrado, o no aceptó el esquema pedido.
class CifradoNoDisponible implements Exception {
  const CifradoNoDisponible(this.detalle);

  final String detalle;

  @override
  String toString() => 'CifradoNoDisponible($detalle)';
}

/// Abre (o crea) la base en [ruta] cifrada con [llave] y comprueba que la llave es la correcta.
///
/// Lanza [CifradoNoDisponible] si SQLite no tiene cifrado y [SqliteException] (código 26,
/// «file is not a database») si la llave no corresponde a la base.
Database abrirBaseCifrada(String ruta, Uint8List llave) {
  final db = sqlite3.open(ruta);
  try {
    aplicarCifrado(db, llave);
    return db;
  } on Object {
    db.close();
    rethrow;
  }
}

/// Configura el cifrado en una conexión recién abierta, antes de cualquier otra consulta.
void aplicarCifrado(Database db, Uint8List llave) {
  if (llave.length != longitudLlave) {
    throw ArgumentError('La llave debe tener $longitudLlave bytes.');
  }
  db.execute("PRAGMA cipher = '$esquemaCifrado';");
  db.execute('PRAGMA legacy = 4;');
  // `x'…'` es una llave cruda: sqlite3mc no le aplica PBKDF2 (la derivación la hace Argon2id).
  db.execute('PRAGMA key = "x\'${_hex(llave)}\'";');

  final cifrado = cifradoActivo(db);
  if (cifrado != esquemaCifrado) {
    throw CifradoNoDisponible('PRAGMA cipher devolvió «${cifrado ?? 'nada'}».');
  }
  // Primera lectura real: falla aquí si la llave no es la de esta base.
  db.select('SELECT count(*) FROM sqlite_master;');
}

/// Nombre del cifrado activo en la conexión, o `null` si SQLite no tiene cifrado.
String? cifradoActivo(Database db) {
  final filas = db.select('PRAGMA cipher;');
  if (filas.isEmpty) {
    return null;
  }
  return filas.first.values.first?.toString();
}

/// `true` si el archivo empieza con la cabecera de SQLite sin cifrar.
bool tieneCabeceraSqliteEnClaro(File archivo) {
  const cabecera = 'SQLite format 3\u0000';
  final acceso = archivo.openSync();
  try {
    final bytes = acceso.readSync(cabecera.length);
    return String.fromCharCodes(bytes) == cabecera;
  } finally {
    acceso.closeSync();
  }
}

/// `true` si la base en [ruta] se puede leer sin llave, como lo haría SQLite normal.
bool esLegibleSinLlave(String ruta) {
  final db = sqlite3.open(ruta, mode: OpenMode.readOnly);
  try {
    db.select('SELECT count(*) FROM sqlite_master;');
    return true;
  } on SqliteException {
    return false;
  } finally {
    db.close();
  }
}

String _hex(Uint8List bytes) {
  final texto = StringBuffer();
  for (final b in bytes) {
    texto.write(b.toRadixString(16).padLeft(2, '0'));
  }
  return texto.toString();
}
