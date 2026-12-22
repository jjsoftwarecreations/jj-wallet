import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:sqlite3/sqlite3.dart';

/// Migración de ejemplo v1 → v2: agrega `notas` a `libros` y rellena un valor. Demuestra el
/// mecanismo; no forma parte del esquema real.
Future<void> _pasoEjemplo(Migrator m, AppDatabase db) async {
  await db.customStatement('ALTER TABLE libros ADD COLUMN notas TEXT');
  await db.customStatement("UPDATE libros SET notas = 'migrado a v2'");
}

void main() {
  late Database cruda;

  // Una sola base SQLite en memoria que sobrevive a cerrar y reabrir AppDatabase.
  AppDatabase abrir({int version = 1, Map<int, PasoMigracion> pasos = const {}}) => AppDatabase(
    NativeDatabase.opened(cruda, closeUnderlyingOnClose: false),
    versionEsquema: version,
    pasos: pasos,
  );

  /// Crea la base en v1. Drift abre de forma perezosa: sin una consulta no se crearía nada.
  Future<void> crearV1() async {
    final v1 = abrir();
    await v1.customSelect('SELECT 1').get();
    await v1.close();
    expect(cruda.userVersion, 1);
  }

  setUp(() => cruda = sqlite3.openInMemory());
  tearDown(() => cruda.close());

  test('v1 → v2 conserva los datos, aplica el paso y deja la versión en 2', () async {
    final v1 = abrir();
    await v1.customStatement(
      "UPDATE libros SET nombre = 'Personal editado' WHERE id = '${IdsSemilla.libroPersonal}'",
    );
    final conteoV1 = await v1.customSelect('SELECT count(*) AS n FROM categorias').getSingle();
    await v1.close();
    expect(cruda.userVersion, 1);

    final v2 = abrir(version: 2, pasos: {1: _pasoEjemplo});
    final libro = await v2
        .customSelect(
          'SELECT nombre, notas FROM libros WHERE id = ?',
          variables: [Variable(IdsSemilla.libroPersonal)],
        )
        .getSingle();
    expect(libro.read<String>('nombre'), 'Personal editado');
    expect(libro.read<String>('notas'), 'migrado a v2');
    final conteoV2 = await v2.customSelect('SELECT count(*) AS n FROM categorias').getSingle();
    expect(conteoV2.read<int>('n'), conteoV1.read<int>('n'));
    await v2.close();
    expect(cruda.userVersion, 2);
  });

  test('tras migrar, los triggers y las claves foráneas siguen activos', () async {
    await crearV1();
    final v2 = abrir(version: 2, pasos: {1: _pasoEjemplo});
    await v2.customStatement(
      "UPDATE libros SET actualizado_en = 5 WHERE id = '${IdsSemilla.libroNegocio}'",
    );
    final ultimo =
        await (v2.select(v2.registroCambios)
              ..orderBy([(r) => OrderingTerm.desc(r.id)])
              ..limit(1))
            .getSingle();
    expect(
      (ultimo.registroId, ultimo.operacion, ultimo.momento),
      (IdsSemilla.libroNegocio, 'update', 5),
    );
    final fk = await v2.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fk.read<int>('foreign_keys'), 1);
    await v2.close();
  });

  test('si falta un paso, la apertura falla y la versión no cambia', () async {
    await crearV1();
    final v3 = abrir(version: 3, pasos: {1: _pasoEjemplo});
    await expectLater(v3.customSelect('SELECT 1').get(), throwsA(isA<StateError>()));
    await v3.close();
    expect(cruda.userVersion, 1, reason: 'drift aplica la migración en una transacción');
  });

  test('la base real está en la versión 2, con su paso desde la 1', () {
    expect(versionEsquemaActual, 2);
    expect(pasosMigracion.keys, [1]);
  });

  test('migración real v1 → v2: el préstamo que ya existía sigue igual y gana débito y fecha '
      'tope', () async {
    // Una base con la forma exacta de la v1: la tabla de préstamos sin las dos columnas nuevas.
    final v1 = abrir();
    await v1.customSelect('SELECT 1').get();
    final crear =
        (await v1
                .customSelect(
                  "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = 'prestamos'",
                )
                .getSingle())
            .read<String>('sql');
    final crearV1 = crear
        .replaceFirst(RegExp(r',\s*"cuenta_debito_id"[^,]*'), '')
        .replaceFirst(RegExp(r',\s*"dia_debito"[^,]*\)'), '');
    expect(crearV1, isNot(contains('debito')));
    await v1.customStatement('PRAGMA foreign_keys = OFF');
    await v1.customStatement('DROP TABLE prestamos');
    await v1.customStatement(crearV1);
    // Una cuenta del negocio, una personal y un préstamo creado en la v1.
    Future<String> cuenta(String libro, String nombre) async {
      final id = 'cuenta-$nombre';
      await v1.customStatement(
        'INSERT INTO cuentas (id, creado_en, actualizado_en, dispositivo_id, libro_id, nombre, '
        "tipo, saldo_inicial, fecha_saldo_inicial) VALUES ('$id', 1, 1, 'prueba', '$libro', "
        "'$nombre', 'banco', 0, '2026-01-01')",
      );
      return id;
    }

    final cuentaCasa = await cuenta(IdsSemilla.libroNegocio, 'Mirador');
    final boreal = await cuenta(IdsSemilla.libroPersonal, 'Boreal');
    await v1.customStatement(
      'INSERT INTO prestamos (id, creado_en, actualizado_en, dispositivo_id, libro_id, nombre, '
      'entidad, monto, tasa_anual_ppm, plazo_meses, fecha_desembolso, fecha_primera_cuota, '
      "convencion, fuente_tabla, cuenta_pago_id) VALUES ('p1', 1, 1, 'prueba', "
      "'${IdsSemilla.libroNegocio}', 'Préstamo de la casa', 'Boreal', 4800000, 65000, 240, "
      "'2026-02-20', '2026-03-02', 'dias_reales_360', 'importada', '$cuentaCasa')",
    );
    await v1.close();
    expect(cruda.userVersion, 1);

    final v2 = abrir(version: 2, pasos: pasosMigracion);
    final prestamo = await (v2.select(v2.prestamos)..where((p) => p.id.equals('p1'))).getSingle();
    expect(prestamo.nombre, 'Préstamo de la casa');
    expect(prestamo.monto.centavos, 4800000);
    expect(prestamo.cuentaPagoId, cuentaCasa);
    expect(prestamo.cuentaDebitoId, isNull, reason: 'los préstamos que ya existían siguen igual');
    expect(prestamo.diaDebito, isNull);
    await (v2.update(v2.prestamos)..where((p) => p.id.equals('p1'))).write(
      PrestamosCompanion(cuentaDebitoId: Value(boreal), diaDebito: const Value(2)),
    );
    final migrado = await (v2.select(v2.prestamos)..where((p) => p.id.equals('p1'))).getSingle();
    expect((migrado.cuentaDebitoId, migrado.diaDebito), (boreal, 2));
    // Las restricciones de las columnas nuevas funcionan.
    await expectLater(
      v2.customStatement("UPDATE prestamos SET dia_debito = 32 WHERE id = 'p1'"),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      v2.customStatement("UPDATE prestamos SET cuenta_debito_id = 'no-existe' WHERE id = 'p1'"),
      throwsA(isA<Exception>()),
    );
    // Los triggers de cambios se recrearon para la tabla.
    await v2.customStatement("UPDATE prestamos SET actualizado_en = 9 WHERE id = 'p1'");
    final ultimo =
        await (v2.select(v2.registroCambios)
              ..orderBy([(r) => OrderingTerm.desc(r.id)])
              ..limit(1))
            .getSingle();
    expect((ultimo.tabla, ultimo.registroId, ultimo.operacion), ('prestamos', 'p1', 'update'));
    await v2.close();
    expect(cruda.userVersion, 2);
  });
}
