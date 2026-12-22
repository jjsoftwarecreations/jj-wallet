import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:cryptography/dart.dart';
import 'package:path/path.dart' as p;

import '../core/resultado.dart';
import 'base/app_database.dart';
import 'base/base_cifrada.dart';
import 'ubicacion.dart';

/// Extensión del respaldo manual (sección 7, punto 9).
const extensionRespaldo = 'jjwallet';

const _formato = 'jj_wallet.respaldo';
const _versionFormato = 1;
const nombreBaseEnRespaldo = 'jj_wallet.db';
const nombreLlavesEnRespaldo = 'llaves.json';
const _nombreManifiesto = 'manifiesto.json';

/// Respaldos automáticos antes de migrar que se conservan (sección 7, punto 8).
const respaldosAutomaticosConservados = 5;

/// El archivo elegido no es un respaldo válido, está dañado o es de una versión más nueva.
final class RespaldoInvalido extends ErrorDominio {
  const RespaldoInvalido(String mensaje) : super('respaldo_invalido', mensaje);
}

/// No se pudo crear el respaldo (por ejemplo, la copia no quedó cifrada).
final class RespaldoFallido extends ErrorDominio {
  const RespaldoFallido(String mensaje) : super('respaldo_fallido', mensaje);
}

/// Datos del manifiesto de un `.jjwallet`.
final class ManifiestoRespaldo {
  const ManifiestoRespaldo({
    required this.versionApp,
    required this.versionEsquema,
    required this.creadoEn,
    required this.huellas,
  });

  final String versionApp;
  final int versionEsquema;
  final DateTime creadoEn;

  /// SHA-256 (hex) de cada archivo del respaldo, para detectar daños.
  final Map<String, String> huellas;

  Map<String, Object> aJson() => {
    'formato': _formato,
    'version': _versionFormato,
    'version_app': versionApp,
    'version_esquema': versionEsquema,
    'creado_en': creadoEn.toUtc().toIso8601String(),
    'huellas_sha256': huellas,
  };

  static ManifiestoRespaldo desdeJson(Map<String, Object?> json) {
    if (json['formato'] != _formato || json['version'] != _versionFormato) {
      throw const FormatException('Formato de respaldo desconocido.');
    }
    return ManifiestoRespaldo(
      versionApp: json['version_app']! as String,
      versionEsquema: json['version_esquema']! as int,
      creadoEn: DateTime.parse(json['creado_en']! as String),
      huellas: (json['huellas_sha256']! as Map<String, Object?>).cast<String, String>(),
    );
  }
}

/// Contenido verificado de un respaldo, listo para restaurar.
final class RespaldoLeido {
  const RespaldoLeido(this.manifiesto, this.base, this.llavesTexto);

  final ManifiestoRespaldo manifiesto;

  /// La base, todavía cifrada.
  final Uint8List base;
  final String llavesTexto;
}

String _sha256(List<int> bytes) =>
    const DartSha256().hashSync(bytes).bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

String _sello(DateTime ahora, int largo) =>
    ahora.toUtc().toIso8601String().replaceAll(RegExp('[^0-9]'), '').substring(0, largo);

/// Crea el respaldo manual en [destino]: un zip con una copia consistente de la base **aún
/// cifrada** (`VACUUM INTO`), `llaves.json` y un manifiesto. Verifica que la copia siga cifrada
/// antes de escribir nada, y escribe primero a un temporal que luego renombra.
Future<ManifiestoRespaldo> crearRespaldo({
  required AppDatabase db,
  required RutasDatos rutas,
  required File destino,
  required String versionApp,
  DateTime? ahora,
}) async {
  final temporal = await Directory.systemTemp.createTemp('jj_wallet_respaldo_');
  try {
    final copia = File(p.join(temporal.path, nombreBaseEnRespaldo));
    // SQLite3MultipleCiphers cifra la copia con la misma llave (comprobado en el Hito 7).
    await db.customStatement('VACUUM INTO ?', [copia.path]);
    if (tieneCabeceraSqliteEnClaro(copia) || esLegibleSinLlave(copia.path)) {
      throw const RespaldoFallido(
        'La copia de la base no quedó cifrada, así que no se creó el respaldo.',
      );
    }
    final base = await copia.readAsBytes();
    final llaves = await rutas.llaves.readAsBytes();
    final manifiesto = ManifiestoRespaldo(
      versionApp: versionApp,
      versionEsquema: db.schemaVersion,
      creadoEn: (ahora ?? DateTime.now()).toUtc(),
      huellas: {nombreBaseEnRespaldo: _sha256(base), nombreLlavesEnRespaldo: _sha256(llaves)},
    );
    final zip = Archive()
      ..addFile(ArchiveFile.bytes(nombreBaseEnRespaldo, base))
      ..addFile(ArchiveFile.bytes(nombreLlavesEnRespaldo, llaves))
      ..addFile(
        ArchiveFile.bytes(
          _nombreManifiesto,
          utf8.encode(const JsonEncoder.withIndent('  ').convert(manifiesto.aJson())),
        ),
      );
    final parcial = File('${destino.path}.tmp');
    await parcial.writeAsBytes(ZipEncoder().encodeBytes(zip), flush: true);
    await parcial.rename(destino.path);
    return manifiesto;
  } finally {
    await temporal.delete(recursive: true);
  }
}

/// Lee y verifica un `.jjwallet`: formato, huellas y versión del esquema. No escribe nada.
RespaldoLeido leerRespaldo(File archivo, {required int versionEsquemaActual}) {
  const danado = RespaldoInvalido(
    'Ese archivo no es un respaldo de JJ Wallet o está dañado. Elige otro archivo .jjwallet.',
  );
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(archivo.readAsBytesSync());
  } on Object {
    throw danado;
  }
  final base = zip.findFile(nombreBaseEnRespaldo)?.readBytes();
  final llaves = zip.findFile(nombreLlavesEnRespaldo)?.readBytes();
  final textoManifiesto = zip.findFile(_nombreManifiesto)?.readBytes();
  if (base == null || llaves == null || textoManifiesto == null) {
    throw danado;
  }
  final ManifiestoRespaldo manifiesto;
  try {
    manifiesto = ManifiestoRespaldo.desdeJson(
      jsonDecode(utf8.decode(textoManifiesto)) as Map<String, Object?>,
    );
  } on Object {
    throw danado;
  }
  if (manifiesto.huellas[nombreBaseEnRespaldo] != _sha256(base) ||
      manifiesto.huellas[nombreLlavesEnRespaldo] != _sha256(llaves)) {
    throw danado;
  }
  if (manifiesto.versionEsquema > versionEsquemaActual) {
    throw RespaldoInvalido(
      'Este respaldo se creó con una versión más nueva de JJ Wallet '
      '(${manifiesto.versionApp}). Actualiza la app antes de restaurarlo.',
    );
  }
  return RespaldoLeido(manifiesto, base, utf8.decode(llaves));
}

/// Versión del esquema de una base cifrada (`PRAGMA user_version`), sin abrirla con Drift.
int versionEsquemaDe(File base, Uint8List llave) {
  final db = abrirBaseCifrada(base.path, llave);
  try {
    return db.select('PRAGMA user_version').first.values.first! as int;
  } finally {
    db.close();
  }
}

/// Sección 7, punto 8: antes de migrar el esquema, copia la base y `llaves.json` a
/// `datos/respaldos_auto/` y conserva solo los [respaldosAutomaticosConservados] más recientes.
/// Devuelve la copia creada, o `null` si no hay migración pendiente.
File? respaldoAntesDeMigrar({
  required RutasDatos rutas,
  required int versionActualDeLaBase,
  required int versionObjetivo,
  DateTime? ahora,
}) {
  if (versionActualDeLaBase == 0 || versionActualDeLaBase >= versionObjetivo) {
    return null;
  }
  final carpeta = Directory(p.join(rutas.carpeta.path, 'respaldos_auto'))
    ..createSync(recursive: true);
  final nombre = 'jj_wallet_esquema${versionActualDeLaBase}_${_sello(ahora ?? DateTime.now(), 17)}';
  final copia = rutas.base.copySync(p.join(carpeta.path, '$nombre.db'));
  rutas.llaves.copySync(p.join(carpeta.path, '$nombre.llaves.json'));

  // Los nombres llevan la fecha: ordenar por nombre es ordenar por antigüedad.
  final bases = carpeta.listSync().whereType<File>().where((f) => f.path.endsWith('.db')).toList()
    ..sort((a, b) => p.basename(a.path).compareTo(p.basename(b.path)));
  final sobrantes = bases.length - respaldosAutomaticosConservados;
  for (final vieja in bases.take(sobrantes < 0 ? 0 : sobrantes)) {
    final llavesVieja = File(vieja.path.replaceFirst(RegExp(r'\.db$'), '.llaves.json'));
    vieja.deleteSync();
    if (llavesVieja.existsSync()) {
      llavesVieja.deleteSync();
    }
  }
  return copia;
}

/// Mueve la base y las llaves actuales a `datos/antes_de_restaurar_<fecha>/` (nunca se borran).
/// Devuelve la carpeta, o `null` si no había nada que apartar.
Directory? apartarDatosActuales(RutasDatos rutas, {DateTime? ahora}) {
  final existentes = [rutas.base, rutas.llaves].where((f) => f.existsSync()).toList();
  if (existentes.isEmpty) {
    return null;
  }
  final carpeta = Directory(
    p.join(rutas.carpeta.path, 'antes_de_restaurar_${_sello(ahora ?? DateTime.now(), 14)}'),
  )..createSync(recursive: true);
  for (final archivo in existentes) {
    archivo.renameSync(p.join(carpeta.path, p.basename(archivo.path)));
  }
  return carpeta;
}

/// Días que se tolera sin respaldo antes de recordarlo (Hito 7).
const diasSinRespaldoTolerados = 7;

/// `true` si nunca hubo respaldo o el último tiene más de [diasSinRespaldoTolerados] días.
bool necesitaRespaldo(DateTime? ultimo, DateTime ahora) =>
    ultimo == null || ahora.difference(ultimo) > const Duration(days: diasSinRespaldoTolerados);
