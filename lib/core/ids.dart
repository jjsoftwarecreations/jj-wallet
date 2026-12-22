import 'dart:math';

import 'package:uuid/data.dart';
import 'package:uuid/uuid.dart';

/// Genera UUID v7 (RFC 9562) en orden estrictamente creciente dentro del proceso.
///
/// Los 48 bits altos son los milisegundos Unix; `rand_a` (12 bits) es un contador que arranca en
/// un valor aleatorio cada milisegundo (método 1 del RFC). Si se agotan los 4096 valores o el reloj
/// retrocede, se usa el milisegundo siguiente al último emitido. Así, ordenar por id equivale a
/// ordenar por momento de creación, lo que ayuda a sincronizar en la Fase 5.
final class GeneradorIds {
  GeneradorIds({int Function()? reloj, Random? aleatorio})
    : _reloj = reloj ?? (() => DateTime.timestamp().millisecondsSinceEpoch),
      _aleatorio = aleatorio ?? Random.secure();

  final int Function() _reloj;
  final Random _aleatorio;
  int _ultimoMs = -1;
  int _contador = 0;

  static const _maximoContador = 0xFFF;

  String nuevo() {
    var ms = _reloj();
    if (ms > _ultimoMs) {
      // Deja margen para que el contador no se agote enseguida.
      _contador = _aleatorio.nextInt(0x800);
    } else {
      ms = _ultimoMs;
      _contador++;
      if (_contador > _maximoContador) {
        ms++;
        _contador = _aleatorio.nextInt(0x800);
      }
    }
    _ultimoMs = ms;

    final aleatorios = List<int>.generate(10, (_) => _aleatorio.nextInt(256));
    aleatorios[0] = (_contador >> 8) & 0x0F;
    aleatorios[1] = _contador & 0xFF;
    return const Uuid().v7(config: V7Options(ms, aleatorios));
  }
}

final _generador = GeneradorIds();

/// Nuevo identificador UUID v7 para una fila de negocio.
String nuevoId() => _generador.nuevo();

/// `true` si [texto] es un UUID v7 en minúsculas con el formato estándar.
bool esUuidV7(String texto) =>
    RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')
        .hasMatch(texto);

/// Milisegundos Unix codificados en un UUID v7.
int milisegundosDeUuidV7(String id) =>
    int.parse(id.replaceAll('-', '').substring(0, 12), radix: 16);
