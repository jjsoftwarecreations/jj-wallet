import 'dart:convert';
import 'dart:io';

import 'package:jj_wallet/seguridad/archivo_en_uso.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory temporal;
  late File archivo;
  var ahora = DateTime.utc(2026, 9, 28, 12);

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('jj_wallet_en_uso_');
    archivo = File(p.join(temporal.path, '.en_uso'));
    ahora = DateTime.utc(2026, 9, 28, 12);
  });
  tearDown(() => temporal.deleteSync(recursive: true));

  ArchivoEnUso instancia(String equipo, int proceso) =>
      ArchivoEnUso(archivo, equipo: equipo, proceso: proceso, reloj: () => ahora);

  test('sin archivo está libre; al tomarlo lo escribe con equipo, proceso y horas', () {
    final a = instancia('PC-CASA', 100);
    expect(a.revisar(), isA<Libre>());
    expect(a.tomar(), isA<Libre>());
    expect(a.tomado, isTrue);
    final json = jsonDecode(archivo.readAsStringSync()) as Map<String, Object?>;
    expect(json['equipo'], 'PC-CASA');
    expect(json['proceso'], 100);
    expect(json.keys, containsAll(['inicio', 'latido']));
    a.soltar();
  });

  test('abrir la misma carpeta dos veces: la segunda ventana ve el aviso', () {
    final primera = instancia('PC-CASA', 100)..tomar();
    final segunda = instancia('PC-CASA', 200);
    final estado = segunda.revisar();
    expect(estado, isA<OcupadoPorOtro>());
    expect((estado as OcupadoPorOtro).info.proceso, 100);
    expect(segunda.tomar(), isA<OcupadoPorOtro>());
    expect(segunda.tomado, isFalse);
    primera.soltar();
  });

  test('otro equipo con la carpeta abierta también bloquea', () {
    final laptop = instancia('LAPTOP', 100)..tomar();
    expect(instancia('PC-CASA', 100).revisar(), isA<OcupadoPorOtro>());
    laptop.soltar();
  });

  test('el propio proceso no se bloquea a sí mismo', () {
    final a = instancia('PC-CASA', 100)..tomar();
    expect(a.revisar(), isA<Libre>());
    expect(a.tomar(), isA<Libre>());
    a.soltar();
  });

  test('el latido mantiene vivo el bloqueo; sin latido por más de 2 minutos queda abandonado', () {
    final primera = instancia('PC-CASA', 100)..tomar();
    final segunda = instancia('PC-CASA', 200);
    ahora = ahora.add(const Duration(minutes: 1, seconds: 50));
    primera.latir();
    ahora = ahora.add(const Duration(minutes: 1, seconds: 50));
    expect(segunda.revisar(), isA<OcupadoPorOtro>());

    ahora = ahora.add(const Duration(minutes: 2, seconds: 1)); // la primera dejó de latir
    expect(segunda.revisar(), isA<Abandonado>());
    expect(segunda.tomar(), isA<Abandonado>(), reason: 'sin permiso no lo toma');
    expect(segunda.tomar(forzar: true), isA<Libre>());
    expect(instancia('PC-CASA', 100).revisar(), isA<OcupadoPorOtro>());
    segunda.soltar();
    primera.soltar();
  });

  test('soltar borra el archivo solo si sigue siendo propio', () {
    final primera = instancia('PC-CASA', 100)..tomar();
    ahora = ahora.add(const Duration(minutes: 3));
    final segunda = instancia('PC-CASA', 200)..tomar(forzar: true);
    primera.soltar(); // ya no es suyo: no lo borra
    expect(archivo.existsSync(), isTrue);
    segunda.soltar();
    expect(archivo.existsSync(), isFalse);
  });

  test('un archivo dañado se trata como abandonado', () {
    archivo.writeAsStringSync('basura');
    final estado = instancia('PC-CASA', 100).revisar();
    expect(estado, isA<Abandonado>());
    expect((estado as Abandonado).info, isNull);
  });
}
