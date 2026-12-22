// Mide en este equipo cuánto tarda Argon2id con los parámetros que elige la calibración.
//
// Uso (compilado AOT, como en la app de release):
//   dart build cli -t tool/medir_kdf.dart -o build/medir_kdf
//   build\medir_kdf\bundle\bin\medir_kdf.exe
import 'dart:io';

import 'package:jj_wallet/seguridad/kdf.dart';

Future<void> main() async {
  final calibracion = await calibrarKdf();
  stdout.writeln('Calibración: ${calibracion.parametros} → ${calibracion.milisegundos} ms');
  final sal = bytesAleatorios(longitudSal);
  final tiempos = <int>[];
  for (var i = 0; i < 5; i++) {
    final cronometro = Stopwatch()..start();
    await derivarLlave('medición de prueba', sal, calibracion.parametros);
    tiempos.add(cronometro.elapsedMilliseconds);
  }
  tiempos.sort();
  stdout.writeln('5 derivaciones: $tiempos ms (mediana ${tiempos[2]} ms)');
}
