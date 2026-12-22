import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/base/base_cifrada.dart';
import 'package:jj_wallet/datos/respaldo.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/datos/ubicacion.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/seguridad/archivo_en_uso.dart';
import 'package:jj_wallet/seguridad/errores_seguridad.dart';
import 'package:jj_wallet/seguridad/kdf.dart';
import 'package:jj_wallet/seguridad/sesion.dart';
import 'package:path/path.dart' as p;

const contrasena = 'La Luna y Bolita 2026';
const nuevaContrasena = 'Minivan azul en la costa 99';

void main() {
  late Directory raiz;

  setUp(() => raiz = Directory.systemTemp.createTempSync('jj_wallet_respaldo_prueba_'));
  tearDown(() => raiz.deleteSync(recursive: true));

  ServicioSesion servicioEn(
    String carpeta, {
    int versionEsquema = versionEsquemaActual,
    Map<int, PasoMigracion> pasos = pasosMigracion,
    DateTime Function()? reloj,
  }) {
    final directorio = Directory(p.join(raiz.path, carpeta))..createSync(recursive: true);
    final rutas = RutasDatos(directorio);
    return ServicioSesion(
      rutas,
      enUso: ArchivoEnUso(rutas.enUso, equipo: 'PC-PRUEBA', proceso: 100),
      calibrar: () async => const Calibracion(ParametrosKdf.prueba, 1),
      versionEsquema: versionEsquema,
      pasos: pasos,
      reloj: reloj,
    );
  }

  /// Carpeta con datos reales de prueba: una cuenta, dos gastos y un ajuste.
  /// Devuelve la clave de recuperación.
  Future<String> llenar(ServicioSesion servicio) async {
    final pendiente = await servicio.prepararConfiguracion(contrasena);
    final clave = pendiente.claveRecuperacion.formateada;
    final sesion = await servicio.completarConfiguracion(pendiente);
    final db = sesion.db;
    final banco = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Prisma ahorros'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: const Value(Dinero.centavos(100000)),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
    final movimientos = RepositorioMovimientos(db);
    for (final (centavos, nota) in [(1250, 'tanque lleno'), (4500, 'compras, semana 1')]) {
      await movimientos.registrar(
        NuevoMovimiento(
          libroId: IdsSemilla.libroPersonal,
          tipo: TipoMovimiento.gasto,
          fecha: Fecha(2026, 9, 10),
          monto: Dinero.centavos(centavos),
          cuentaOrigenId: banco,
          categoriaId: idSemilla(0x1001),
          nota: nota,
        ),
      );
    }
    await movimientos.ajustarAlSaldoReal(
      banco,
      const Dinero.centavos(94000),
      fecha: Fecha(2026, 9, 30),
    );
    await RepositorioAjustes(db).guardar(ClavesAjuste.asistenteCompletado, '1');
    await servicio.bloquear(sesion);
    return clave;
  }

  Future<File> respaldar(ServicioSesion servicio, {String nombre = 'mi.jjwallet'}) async {
    final sesion = await servicio.desbloquear(contrasena);
    final destino = File(p.join(raiz.path, nombre));
    await crearRespaldo(
      db: sesion.db,
      rutas: servicio.rutas,
      destino: destino,
      versionApp: '0.7.0',
      ahora: DateTime.utc(2026, 9, 30, 20),
    );
    await servicio.bloquear(sesion);
    return destino;
  }

  /// Lo esencial de los datos para comparar antes y después de restaurar.
  Future<(List<String>, Map<String, Dinero>)> resumen(SesionAbierta sesion) async {
    final repo = RepositorioMovimientos(sesion.db);
    final movimientos = [
      for (final m in await repo.vigentes()) '${m.tipo.codigo}|${m.monto.centavos}|${m.nota}',
    ]..sort();
    return (movimientos, await repo.saldos());
  }

  test('el .jjwallet contiene la base cifrada, las llaves envueltas y el manifiesto', () async {
    final origen = servicioEn('origen');
    final clave = await llenar(origen);
    final archivo = await respaldar(origen);

    final zip = ZipDecoder().decodeBytes(archivo.readAsBytesSync());
    expect(zip.map((f) => f.name).toSet(), {'jj_wallet.db', 'llaves.json', 'manifiesto.json'});

    final base = zip.findFile('jj_wallet.db')!.readBytes()!;
    final extraida = File(p.join(raiz.path, 'extraida.db'))..writeAsBytesSync(base);
    expect(tieneCabeceraSqliteEnClaro(extraida), isFalse);
    expect(esLegibleSinLlave(extraida.path), isFalse, reason: 'SQLite normal no la abre');

    final todo =
        latin1.decode(archivo.readAsBytesSync(), allowInvalid: true) +
        utf8.decode(zip.findFile('llaves.json')!.readBytes()!);
    for (final secreto in [contrasena, clave.replaceAll('-', ''), 'Prisma', 'tanque lleno']) {
      expect(todo, isNot(contains(secreto)), reason: secreto);
    }

    final manifiesto = jsonDecode(
      utf8.decode(zip.findFile('manifiesto.json')!.readBytes()!),
    ) as Map<String, Object?>;
    expect(manifiesto['formato'], 'jj_wallet.respaldo');
    expect(manifiesto['version_app'], '0.7.0');
    expect(manifiesto['version_esquema'], versionEsquemaActual);
    expect(manifiesto['creado_en'], '2026-09-30T20:00:00.000Z');
  });

  test('restaurar en una carpeta limpia con la contraseña devuelve todos los datos', () async {
    final origen = servicioEn('origen');
    await llenar(origen);
    final archivo = await respaldar(origen);
    final abierta = await origen.desbloquear(contrasena);
    final original = await resumen(abierta);
    await origen.bloquear(abierta);

    final limpia = servicioEn('limpia');
    expect(limpia.revisar(), isA<CarpetaSinConfigurar>());
    final restaurada = await limpia.restaurar(archivo, contrasena: contrasena);
    final (movimientos, saldos) = await resumen(restaurada);
    expect(movimientos, original.$1);
    expect(movimientos, hasLength(3));
    expect(saldos.values, contains(const Dinero.centavos(94000)));
    await limpia.bloquear(restaurada);
    expect(limpia.revisar(), isA<CarpetaConfigurada>());
    await limpia.bloquear(await limpia.desbloquear(contrasena));
  });

  test('restaurar con la clave de recuperación fija una contraseña nueva', () async {
    final origen = servicioEn('origen');
    final clave = await llenar(origen);
    final archivo = await respaldar(origen);

    final limpia = servicioEn('limpia');
    final restaurada = await limpia.restaurar(
      archivo,
      claveRecuperacion: clave.toLowerCase(),
      nuevaContrasena: nuevaContrasena,
    );
    expect((await resumen(restaurada)).$1, hasLength(3));
    await limpia.bloquear(restaurada);

    await expectLater(limpia.desbloquear(contrasena), throwsA(isA<ContrasenaIncorrecta>()));
    await limpia.bloquear(await limpia.desbloquear(nuevaContrasena));
    await limpia.bloquear(await limpia.recuperar(clave, contrasena));
  });

  test('sin la contraseña ni la clave no se restaura y la carpeta queda intacta', () async {
    final origen = servicioEn('origen');
    await llenar(origen);
    final archivo = await respaldar(origen);
    final limpia = servicioEn('limpia');

    await expectLater(
      limpia.restaurar(archivo, contrasena: 'no es la contraseña'),
      throwsA(isA<ContrasenaIncorrecta>()),
    );
    final ajena = (await servicioEn('otra').prepararConfiguracion(contrasena)).claveRecuperacion;
    await expectLater(
      limpia.restaurar(
        archivo,
        claveRecuperacion: ajena.formateada,
        nuevaContrasena: nuevaContrasena,
      ),
      throwsA(isA<ClaveRecuperacionIncorrecta>()),
    );
    expect(limpia.rutas.carpeta.listSync(), isEmpty);
  });

  test('restaurar sobre datos existentes los aparta, no los borra', () async {
    final origen = servicioEn('origen');
    await llenar(origen);
    final archivo = await respaldar(origen);

    final ocupada = servicioEn('ocupada', reloj: () => DateTime.utc(2026, 10, 1, 8));
    await llenar(ocupada);
    final llavesPrevias = ocupada.rutas.llaves.readAsStringSync();
    await ocupada.bloquear(await ocupada.restaurar(archivo, contrasena: contrasena));

    final apartada = Directory(
      p.join(ocupada.rutas.carpeta.path, 'antes_de_restaurar_20261001080000'),
    );
    expect(File(p.join(apartada.path, 'jj_wallet.db')).existsSync(), isTrue);
    expect(File(p.join(apartada.path, 'llaves.json')).readAsStringSync(), llavesPrevias);
  });

  test('un respaldo dañado o de una versión más nueva se rechaza con un mensaje claro', () async {
    final origen = servicioEn('origen');
    await llenar(origen);
    final archivo = await respaldar(origen);
    final limpia = servicioEn('limpia');

    final basura = File(p.join(raiz.path, 'basura.jjwallet'))..writeAsStringSync('no es un zip');
    await expectLater(
      limpia.restaurar(basura, contrasena: contrasena),
      throwsA(isA<RespaldoInvalido>().having((e) => e.mensaje, 'mensaje', contains('dañado'))),
    );

    // Un byte alterado en la base: la huella no coincide.
    final zip = ZipDecoder().decodeBytes(archivo.readAsBytesSync());
    final base = zip.findFile('jj_wallet.db')!.readBytes()!..[5000] ^= 0xFF;
    final alterado = Archive()
      ..addFile(ArchiveFile.bytes('jj_wallet.db', base))
      ..addFile(ArchiveFile.bytes('llaves.json', zip.findFile('llaves.json')!.readBytes()!))
      ..addFile(
        ArchiveFile.bytes('manifiesto.json', zip.findFile('manifiesto.json')!.readBytes()!),
      );
    final archivoAlterado = File(p.join(raiz.path, 'alterado.jjwallet'))
      ..writeAsBytesSync(ZipEncoder().encodeBytes(alterado));
    await expectLater(
      limpia.restaurar(archivoAlterado, contrasena: contrasena),
      throwsA(isA<RespaldoInvalido>()),
    );

    expect(
      () => leerRespaldo(archivo, versionEsquemaActual: versionEsquemaActual - 1),
      throwsA(isA<RespaldoInvalido>().having((e) => e.mensaje, 'mensaje', contains('más nueva'))),
    );
    expect(limpia.rutas.carpeta.listSync(), isEmpty);
  });

  group('respaldo automático antes de migrar (sección 7, punto 8)', () {
    test('se crea al migrar y se conservan los 5 más recientes', () async {
      var ahora = DateTime.utc(2026, 9, 28, 12);
      final base = servicioEn('migra', reloj: () => ahora);
      await llenar(base);
      final carpeta = Directory(p.join(base.rutas.carpeta.path, 'respaldos_auto'));
      expect(carpeta.existsSync(), isFalse, reason: 'sin migración no hay copia');

      Future<void> paso(Migrator m, AppDatabase db) async {}
      for (var version = 2; version <= 7; version++) {
        ahora = ahora.add(const Duration(minutes: 1));
        final servicio = servicioEn(
          'migra',
          versionEsquema: version,
          pasos: {for (var v = 1; v < version; v++) v: paso},
          reloj: () => ahora,
        );
        final sesion = await servicio.desbloquear(contrasena);
        expect((await resumen(sesion)).$1, hasLength(3), reason: 'la migración conserva datos');
        await servicio.bloquear(sesion);
      }
      final bases =
          carpeta.listSync().map((f) => p.basename(f.path)).where((n) => n.endsWith('.db')).toList()
            ..sort();
      expect(bases, hasLength(respaldosAutomaticosConservados));
      expect(
        bases.first,
        startsWith('jj_wallet_esquema2_'),
        reason: 'la copia del esquema 1 se descartó',
      );
      expect(bases.last, startsWith('jj_wallet_esquema6_'));
      expect(
        carpeta.listSync().where((f) => f.path.endsWith('.llaves.json')),
        hasLength(respaldosAutomaticosConservados),
      );
    });

    test('solo copia si la base es más vieja que la app', () {
      final rutas = RutasDatos(raiz);
      expect(
        respaldoAntesDeMigrar(rutas: rutas, versionActualDeLaBase: 0, versionObjetivo: 2),
        isNull,
      );
      expect(
        respaldoAntesDeMigrar(rutas: rutas, versionActualDeLaBase: 2, versionObjetivo: 2),
        isNull,
      );
    });
  });

  test('recordatorio: sin respaldo o con más de 7 días', () {
    final ahora = DateTime.utc(2026, 9, 28, 12);
    expect(necesitaRespaldo(null, ahora), isTrue);
    expect(necesitaRespaldo(ahora.subtract(const Duration(days: 7)), ahora), isFalse);
    expect(necesitaRespaldo(ahora.subtract(const Duration(days: 7, minutes: 1)), ahora), isTrue);
  });
}
