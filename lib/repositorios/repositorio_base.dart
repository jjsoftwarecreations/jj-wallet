import 'package:drift/drift.dart';

import '../core/ids.dart';
import '../datos/base/app_database.dart';
import 'repositorio_ajustes.dart';

/// Acceso a una tabla de negocio con las reglas comunes de la sección 6:
/// - las consultas normales ocultan lo borrado (`eliminado_en IS NULL`);
/// - al insertar se asignan `id` (UUID v7), `creado_en`, `actualizado_en` y `dispositivo_id`;
/// - al actualizar se renueva `actualizado_en`;
/// - borrar es marcar `eliminado_en` (borrado suave), y se puede deshacer.
///
/// Las filas se pasan como *companions* sin las columnas comunes; si vienen, se ignoran.
class RepositorioSync<T extends ColumnasSync, D> {
  RepositorioSync(this.db, this.tabla, {DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now;

  final AppDatabase db;
  final TableInfo<T, D> tabla;
  final DateTime Function() _reloj;
  String? _dispositivo;

  static const _columnasComunes = {
    'id',
    'creado_en',
    'actualizado_en',
    'eliminado_en',
    'dispositivo_id',
  };

  int get _ahora => _reloj().toUtc().millisecondsSinceEpoch;

  /// Momento actual en ms UTC según el reloj del repositorio (inyectable en las pruebas).
  int get ahoraMs => _ahora;

  /// Filas vigentes (no borradas). Se puede seguir filtrando y ordenando.
  SimpleSelectStatement<T, D> consultarVigentes() =>
      db.select(tabla)..where((t) => t.eliminadoEn.isNull());

  Future<List<D>> vigentes() => consultarVigentes().get();

  Stream<List<D>> observarVigentes() => consultarVigentes().watch();

  Future<D?> porId(String id, {bool incluirEliminados = false}) {
    final consulta = db.select(tabla)..where((t) => t.id.equals(id));
    if (!incluirEliminados) {
      consulta.where((t) => t.eliminadoEn.isNull());
    }
    return consulta.getSingleOrNull();
  }

  /// Inserta una fila nueva y devuelve su id.
  Future<String> insertar(Insertable<D> fila) async {
    final id = nuevoId();
    final ahora = _ahora;
    await db
        .into(tabla)
        .insert(
          RawValuesInsertable({
            ..._sinComunes(fila),
            'id': Variable(id),
            'creado_en': Variable(ahora),
            'actualizado_en': Variable(ahora),
            'dispositivo_id': Variable(await _dispositivoId()),
          }),
        );
    return id;
  }

  /// Aplica [cambios] a una fila vigente. Devuelve `false` si no existe o está borrada.
  Future<bool> actualizar(String id, Insertable<D> cambios) =>
      _escribir(id, {..._sinComunes(cambios), 'actualizado_en': Variable(_ahora)}, vigente: true);

  /// Borrado suave: la fila deja de aparecer en las consultas normales.
  Future<bool> eliminar(String id) {
    final ahora = _ahora;
    return _escribir(id, {
      'eliminado_en': Variable(ahora),
      'actualizado_en': Variable(ahora),
    }, vigente: true);
  }

  /// Deshace un borrado suave.
  Future<bool> restaurar(String id) => _escribir(id, {
    'eliminado_en': const Variable<int>(null),
    'actualizado_en': Variable(_ahora),
  }, vigente: false);

  Future<bool> _escribir(
    String id,
    Map<String, Expression<Object>> valores, {
    required bool vigente,
  }) async {
    final filas =
        await (db.update(tabla)..where(
              (t) =>
                  t.id.equals(id) & (vigente ? t.eliminadoEn.isNull() : t.eliminadoEn.isNotNull()),
            ))
            .write(RawValuesInsertable(valores));
    return filas == 1;
  }

  Map<String, Expression<Object>> _sinComunes(Insertable<D> fila) =>
      Map.of(fila.toColumns(true))..removeWhere((clave, _) => _columnasComunes.contains(clave));

  /// Id de este equipo (tabla `ajustes`). Si falta, se crea una vez.
  Future<String> _dispositivoId() async {
    if (_dispositivo != null) {
      return _dispositivo!;
    }
    final ajustes = RepositorioAjustes(db);
    var id = await ajustes.leer(ClavesAjuste.dispositivoId);
    if (id == null) {
      id = nuevoId();
      await ajustes.guardar(ClavesAjuste.dispositivoId, id);
    }
    return _dispositivo = id;
  }
}
