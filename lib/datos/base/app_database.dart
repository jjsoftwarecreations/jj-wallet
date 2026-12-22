import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/tasa.dart';
import '../../core/tipos.dart';
import '../semillas.dart';
import 'base_cifrada.dart';
import 'convertidores.dart';
import 'tablas.dart';

export 'tablas.dart';

part 'app_database.g.dart';

/// Versión del esquema. Cada aumento necesita un paso en [pasosMigracion].
const versionEsquemaActual = 2;

/// Un paso de migración: lleva la base de la versión `n` a la `n + 1`.
typedef PasoMigracion = Future<void> Function(Migrator m, AppDatabase db);

/// Pasos de migración de la app, indexados por la versión de origen.
const Map<int, PasoMigracion> pasosMigracion = {1: migrarV1aV2};

/// v1 → v2 (Hito 19): el préstamo puede debitarse de una cuenta personal y tener fecha tope. Las
/// dos columnas son opcionales: los préstamos que ya existen siguen igual.
Future<void> migrarV1aV2(Migrator m, AppDatabase db) async {
  await m.addColumn(db.prestamos, db.prestamos.cuentaDebitoId);
  await m.addColumn(db.prestamos, db.prestamos.diaDebito);
}

@DriftDatabase(
  tables: [
    Libros,
    Personas,
    Cuentas,
    Categorias,
    Perfiles,
    Movimientos,
    Atajos,
    RolesAnuales,
    RolConceptos,
    PagosRecurrentes,
    OcurrenciasChecklist,
    Presupuestos,
    MetasAhorro,
    Prestamos,
    CuotasPrestamo,
    ComprasDiferidas,
    CuotasDiferidas,
    Ajustes,
    RegistroCambios,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// [versionEsquema] y [pasos] solo cambian en las pruebas de migración.
  AppDatabase(super.e, {this.versionEsquema = versionEsquemaActual, this.pasos = pasosMigracion});

  /// Base en memoria, sin cifrar, para pruebas.
  factory AppDatabase.enMemoria() => AppDatabase(NativeDatabase.memory());

  /// Abre (o crea) la base cifrada en un isolate aparte para no trabar la ventana.
  ///
  /// La llave se copia al isolate de la base; el llamador sigue siendo dueño de [llave] y puede
  /// borrarla al bloquear.
  factory AppDatabase.cifrada(
    File archivo,
    Uint8List llave, {
    int versionEsquema = versionEsquemaActual,
    Map<int, PasoMigracion> pasos = pasosMigracion,
  }) {
    final copia = Uint8List.fromList(llave);
    return AppDatabase(
      NativeDatabase.createInBackground(archivo, setup: (db) => aplicarCifrado(db, copia)),
      versionEsquema: versionEsquema,
      pasos: pasos,
    );
  }

  final int versionEsquema;
  final Map<int, PasoMigracion> pasos;

  @override
  int get schemaVersion => versionEsquema;

  /// Tablas de negocio (con columnas de sincronización), en el orden del esquema.
  Iterable<TableInfo<Table, Object?>> get tablasSincronizadas =>
      allTables.where((t) => t.asDslTable is ColumnasSync);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _crearTriggers();
      await sembrar(this);
    },
    onUpgrade: (m, desde, hasta) async {
      for (var version = desde; version < hasta; version++) {
        final paso = pasos[version];
        if (paso == null) {
          throw StateError('Falta la migración del esquema $version a ${version + 1}.');
        }
        await paso(m, this);
      }
      await _crearTriggers();
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Un trigger de insert y otro de update por tabla de negocio. El update que marca
  /// `eliminado_en` se registra como `delete` (borrado suave).
  /// Emite una vez al suscribirse y otra cada vez que cambia alguna de [tablas].
  ///
  /// Drift reutiliza las consultas en vivo con el mismo SQL sin mirar sus tablas; por eso el SQL
  /// lleva el nombre de las tablas vigiladas: así dos disparadores distintos nunca se mezclan (con
  /// un
  /// `SELECT 1` compartido, los saldos dejaron de enterarse de cambios en `cuentas`).
  Stream<void> cambiosEn(Set<TableInfo<Table, Object?>> tablas) {
    final nombres = (tablas.map((t) => t.actualTableName).toList()..sort()).join(',');
    return customSelect(
      "SELECT '$nombres' AS tablas_vigiladas",
      readsFrom: tablas,
    ).watch().map((_) {});
  }

  Future<void> _crearTriggers() async {
    for (final tabla in tablasSincronizadas) {
      for (final sentencia in sentenciasTriggers(tabla.actualTableName)) {
        await customStatement(sentencia);
      }
    }
  }
}

/// SQL de los triggers de `registro_cambios` para [tabla].
List<String> sentenciasTriggers(String tabla) => [
  'CREATE TRIGGER IF NOT EXISTS ${tabla}_cambios_insert AFTER INSERT ON $tabla BEGIN '
      'INSERT INTO registro_cambios (tabla, registro_id, operacion, momento) '
      "VALUES ('$tabla', NEW.id, 'insert', NEW.actualizado_en); END",
  'CREATE TRIGGER IF NOT EXISTS ${tabla}_cambios_update AFTER UPDATE ON $tabla BEGIN '
      'INSERT INTO registro_cambios (tabla, registro_id, operacion, momento) '
      "VALUES ('$tabla', NEW.id, CASE WHEN OLD.eliminado_en IS NULL AND NEW.eliminado_en IS NOT "
      "NULL THEN 'delete' ELSE 'update' END, NEW.actualizado_en); END",
];
