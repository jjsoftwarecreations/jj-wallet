import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import 'errores_seguridad.dart';
import 'kdf.dart';

/// Versión del formato de `llaves.json`.
const versionArchivoLlaves = 1;

const _formato = 'jj_wallet.llaves';
const _longitudNonce = 12;

/// Uso de cada sobre; forma parte de los datos autenticados de AES-GCM, así que un sobre no se
/// puede copiar al lugar del otro sin que falle.
enum UsoSobre {
  contrasena('contrasena'),
  recuperacion('recuperacion');

  const UsoSobre(this.clave);

  final String clave;

  List<int> get datosAutenticados => utf8.encode('$_formato/v$versionArchivoLlaves/$clave');
}

/// La llave de datos cifrada con AES-256-GCM usando una llave derivada con Argon2id.
final class Sobre {
  const Sobre({
    required this.parametros,
    required this.sal,
    required this.nonce,
    required this.cifrado,
    required this.mac,
    this.milisegundosMedidos,
  });

  final ParametrosKdf parametros;
  final Uint8List sal;
  final Uint8List nonce;
  final Uint8List cifrado;
  final Uint8List mac;

  /// Cuánto tardó la derivación al crear el sobre (dato técnico, no sensible).
  final int? milisegundosMedidos;

  Map<String, Object> aJson() => {
    'kdf': {
      ...parametros.aJson(),
      'sal': base64.encode(sal),
      'milisegundos_medidos': ?milisegundosMedidos,
    },
    'cifrado': {
      'algoritmo': 'aes-256-gcm',
      'nonce': base64.encode(nonce),
      'datos': base64.encode(cifrado),
      'mac': base64.encode(mac),
    },
  };

  static Sobre desdeJson(Map<String, Object?> json) {
    final kdf = json['kdf']! as Map<String, Object?>;
    final cifrado = json['cifrado']! as Map<String, Object?>;
    if (cifrado['algoritmo'] != 'aes-256-gcm') {
      throw const FormatException('Cifrado no soportado.');
    }
    return Sobre(
      parametros: ParametrosKdf.desdeJson(kdf),
      sal: base64.decode(kdf['sal']! as String),
      milisegundosMedidos: kdf['milisegundos_medidos'] as int?,
      nonce: base64.decode(cifrado['nonce']! as String),
      cifrado: base64.decode(cifrado['datos']! as String),
      mac: base64.decode(cifrado['mac']! as String),
    );
  }
}

final _aes = AesGcm.with256bits();

/// Cifra [llaveDatos] con una llave derivada de [secreto].
Future<Sobre> envolver({
  required Uint8List llaveDatos,
  required String secreto,
  required ParametrosKdf parametros,
  required UsoSobre uso,
}) async {
  final sal = bytesAleatorios(longitudSal);
  final cronometro = Stopwatch()..start();
  final llaveEnvoltura = await derivarLlave(secreto, sal, parametros);
  final milisegundos = cronometro.elapsedMilliseconds;
  try {
    final caja = await _aes.encrypt(
      llaveDatos,
      secretKey: SecretKey(llaveEnvoltura),
      nonce: bytesAleatorios(_longitudNonce),
      aad: uso.datosAutenticados,
    );
    return Sobre(
      parametros: parametros,
      sal: sal,
      nonce: Uint8List.fromList(caja.nonce),
      cifrado: Uint8List.fromList(caja.cipherText),
      mac: Uint8List.fromList(caja.mac.bytes),
      milisegundosMedidos: milisegundos,
    );
  } finally {
    llaveEnvoltura.fillRange(0, llaveEnvoltura.length, 0);
  }
}

/// Recupera la llave de datos. Devuelve `null` si [secreto] no es el correcto (o si el sobre fue
/// alterado): AES-GCM no distingue entre ambos casos, y así no se revela nada.
Future<Uint8List?> desenvolver({
  required Sobre sobre,
  required String secreto,
  required UsoSobre uso,
}) async {
  final llaveEnvoltura = await derivarLlave(secreto, sobre.sal, sobre.parametros);
  try {
    final claro = await _aes.decrypt(
      SecretBox(sobre.cifrado, nonce: sobre.nonce, mac: Mac(sobre.mac)),
      secretKey: SecretKey(llaveEnvoltura),
      aad: uso.datosAutenticados,
    );
    return Uint8List.fromList(claro);
  } on SecretBoxAuthenticationError {
    return null;
  } finally {
    llaveEnvoltura.fillRange(0, llaveEnvoltura.length, 0);
  }
}

/// Contenido de `datos/llaves.json`: dos sobres con la misma llave de datos.
final class ArchivoLlaves {
  const ArchivoLlaves({
    required this.contrasena,
    required this.recuperacion,
    required this.creadoEn,
    required this.actualizadoEn,
  });

  final Sobre contrasena;
  final Sobre recuperacion;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  Sobre sobre(UsoSobre uso) => switch (uso) {
    UsoSobre.contrasena => contrasena,
    UsoSobre.recuperacion => recuperacion,
  };

  ArchivoLlaves conContrasena(Sobre nuevo) => ArchivoLlaves(
    contrasena: nuevo,
    recuperacion: recuperacion,
    creadoEn: creadoEn,
    actualizadoEn: DateTime.now().toUtc(),
  );

  String aTexto() => const JsonEncoder.withIndent('  ').convert({
    'formato': _formato,
    'version': versionArchivoLlaves,
    'creado_en': creadoEn.toUtc().toIso8601String(),
    'actualizado_en': actualizadoEn.toUtc().toIso8601String(),
    'sobres': {
      UsoSobre.contrasena.clave: contrasena.aJson(),
      UsoSobre.recuperacion.clave: recuperacion.aJson(),
    },
  });

  /// Lanza [LlavesDanadas] si el texto no es un archivo de llaves válido de esta versión.
  static ArchivoLlaves desdeTexto(String texto) {
    try {
      final json = jsonDecode(texto) as Map<String, Object?>;
      if (json['formato'] != _formato || json['version'] != versionArchivoLlaves) {
        throw const LlavesDanadas();
      }
      final sobres = json['sobres']! as Map<String, Object?>;
      return ArchivoLlaves(
        contrasena: Sobre.desdeJson(sobres[UsoSobre.contrasena.clave]! as Map<String, Object?>),
        recuperacion: Sobre.desdeJson(sobres[UsoSobre.recuperacion.clave]! as Map<String, Object?>),
        creadoEn: DateTime.parse(json['creado_en']! as String),
        actualizadoEn: DateTime.parse(json['actualizado_en']! as String),
      );
    } on LlavesDanadas {
      rethrow;
    } on Object {
      // JSON roto, campos faltantes o de otro tipo: para la persona es el mismo problema.
      throw const LlavesDanadas();
    }
  }

  static ArchivoLlaves leer(File archivo) => desdeTexto(archivo.readAsStringSync());

  /// Escribe de forma atómica: primero un archivo temporal completo y luego lo renombra, para que
  /// un corte de luz nunca deje un `llaves.json` a medias.
  void escribir(File archivo) {
    final temporal = File('${archivo.path}.tmp');
    temporal.writeAsStringSync(aTexto(), flush: true);
    temporal.renameSync(archivo.path);
  }
}
