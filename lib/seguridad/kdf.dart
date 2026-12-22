import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Parámetros de Argon2id. Se guardan en `llaves.json` junto a cada sal, así que un cambio futuro
/// de parámetros no impide abrir llaves antiguas.
final class ParametrosKdf {
  const ParametrosKdf({required this.memoriaKiB, required this.iteraciones, this.paralelismo = 1});

  /// Punto de partida de la sección 7: 64 MiB, 3 iteraciones, paralelismo 1.
  static const inicial = ParametrosKdf(memoriaKiB: 64 * 1024, iteraciones: 3);

  /// Mínimo aceptable (recomendación OWASP para Argon2id): 19 MiB y 2 iteraciones.
  static const minimo = ParametrosKdf(memoriaKiB: 19 * 1024, iteraciones: 2);

  /// Solo para pruebas automáticas: rápido e inseguro.
  static const prueba = ParametrosKdf(memoriaKiB: 64, iteraciones: 1);

  /// Versión de Argon2 (0x13 = 19), como la registra la especificación RFC 9106.
  static const versionArgon2 = 19;

  final int memoriaKiB;
  final int iteraciones;
  final int paralelismo;

  ParametrosKdf copiarCon({int? memoriaKiB, int? iteraciones}) => ParametrosKdf(
    memoriaKiB: memoriaKiB ?? this.memoriaKiB,
    iteraciones: iteraciones ?? this.iteraciones,
    paralelismo: paralelismo,
  );

  Map<String, Object> aJson() => {
    'algoritmo': 'argon2id',
    'version': versionArgon2,
    'memoria_kib': memoriaKiB,
    'iteraciones': iteraciones,
    'paralelismo': paralelismo,
  };

  static ParametrosKdf desdeJson(Map<String, Object?> json) {
    if (json['algoritmo'] != 'argon2id' || json['version'] != versionArgon2) {
      throw const FormatException('Algoritmo de derivación no soportado.');
    }
    return ParametrosKdf(
      memoriaKiB: json['memoria_kib']! as int,
      iteraciones: json['iteraciones']! as int,
      paralelismo: json['paralelismo']! as int,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ParametrosKdf &&
      other.memoriaKiB == memoriaKiB &&
      other.iteraciones == iteraciones &&
      other.paralelismo == paralelismo;

  @override
  int get hashCode => Object.hash(memoriaKiB, iteraciones, paralelismo);

  @override
  String toString() => 'Argon2id(m=${memoriaKiB}KiB, t=$iteraciones, p=$paralelismo)';
}

/// Longitud de la sal en bytes.
const longitudSal = 16;

/// Bytes aleatorios de un generador criptográficamente seguro.
Uint8List bytesAleatorios(int cantidad) {
  final aleatorio = Random.secure();
  return Uint8List.fromList(List<int>.generate(cantidad, (_) => aleatorio.nextInt(256)));
}

/// Deriva una llave de 32 bytes con Argon2id en un isolate aparte, para no congelar la ventana.
///
/// [secreto] es el texto tal como lo escribió la persona (contraseña) o la clave de recuperación
/// normalizada; se codifica en UTF-8.
Future<Uint8List> derivarLlave(String secreto, Uint8List sal, ParametrosKdf parametros) {
  final bytesSecreto = utf8.encode(secreto);
  return Isolate.run(() => _derivar(bytesSecreto, sal, parametros));
}

Future<Uint8List> _derivar(List<int> secreto, Uint8List sal, ParametrosKdf parametros) async {
  final algoritmo = Argon2id(
    memory: parametros.memoriaKiB,
    iterations: parametros.iteraciones,
    parallelism: parametros.paralelismo,
    hashLength: 32,
  );
  final llave = await algoritmo.deriveKey(secretKey: SecretKey(secreto), nonce: sal);
  return Uint8List.fromList(await llave.extractBytes());
}

/// Resultado de calibrar Argon2id en este equipo.
final class Calibracion {
  const Calibracion(this.parametros, this.milisegundos);

  final ParametrosKdf parametros;
  final int milisegundos;
}

/// Busca los parámetros para que derivar tarde entre 0,5 y 1,5 s (objetivo 0,8 s) en este equipo.
///
/// Mide una iteración con 64 MiB y escala las iteraciones (nunca menos de 3). Si el equipo es tan
/// lento que 3 iteraciones pasan de 1,5 s, reduce memoria e iteraciones sin bajar del mínimo.
/// [medir] permite simular el tiempo en las pruebas.
Future<Calibracion> calibrarKdf({
  Future<int> Function(ParametrosKdf parametros)? medir,
  int objetivoMs = 800,
  int maximoMs = 1500,
}) async {
  final medirTiempo = medir ?? _medirDerivacion;
  // Mediana de 3 mediciones: una sola se distorsiona si la PC está ocupada en ese instante.
  final unaIteracion = ParametrosKdf.inicial.copiarCon(iteraciones: 1);
  final muestras = [for (var i = 0; i < 3; i++) await medirTiempo(unaIteracion)]..sort();
  final porIteracion = max(1, muestras[1]);
  final iteraciones = ((objetivoMs + porIteracion ~/ 2) ~/ porIteracion).clamp(
    ParametrosKdf.inicial.iteraciones,
    20,
  );
  var parametros = ParametrosKdf.inicial.copiarCon(iteraciones: iteraciones);
  var tiempo = await medirTiempo(parametros);

  // Equipo lento: bajar iteraciones y luego memoria, sin pasar del mínimo.
  while (tiempo > maximoMs && parametros != ParametrosKdf.minimo) {
    if (parametros.iteraciones > ParametrosKdf.minimo.iteraciones) {
      parametros = parametros.copiarCon(iteraciones: parametros.iteraciones - 1);
    } else {
      parametros = parametros.copiarCon(
        memoriaKiB: max(ParametrosKdf.minimo.memoriaKiB, parametros.memoriaKiB ~/ 2),
      );
    }
    tiempo = await medirTiempo(parametros);
  }
  return Calibracion(parametros, tiempo);
}

Future<int> _medirDerivacion(ParametrosKdf parametros) async {
  final sal = bytesAleatorios(longitudSal);
  final cronometro = Stopwatch()..start();
  await derivarLlave('calibracion', sal, parametros);
  return cronometro.elapsedMilliseconds;
}
