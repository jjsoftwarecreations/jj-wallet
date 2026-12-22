import 'package:drift/drift.dart';

import '../core/resultado.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import 'repositorio_base.dart';

/// Qué pasó al pedir quitar un registro.
enum Quitado {
  /// No tenía uso: se borró (borrado suave, recuperable).
  eliminado,

  /// Tenía movimientos u otros registros asociados: se archivó para no perder datos.
  archivado,
}

const _largoMaximoNombre = 60;

ErrorValidacion? _validarNombre(String nombre) {
  final limpio = nombre.trim();
  if (limpio.isEmpty) {
    return const ErrorValidacion('nombre_vacio', 'Escribe un nombre.');
  }
  if (limpio.length > _largoMaximoNombre) {
    return const ErrorValidacion(
      'nombre_largo',
      'El nombre puede tener hasta $_largoMaximoNombre caracteres.',
    );
  }
  return null;
}

ErrorValidacion _repetido(String nombre, String donde) =>
    ErrorValidacion('nombre_repetido', 'Ya existe «${nombre.trim()}» $donde.');

ErrorValidacion _protegido(String nombre) => ErrorValidacion(
  'protegido',
  'JJ Wallet usa «$nombre» internamente: puedes cambiarle el nombre, pero no borrarla ni '
      'archivarla.',
);

const _noEncontrado = ErrorValidacion('no_encontrado', 'El registro ya no existe.');

/// Cuenta filas vigentes que cumplen alguna de las condiciones `columna = ?` en cada tabla.
Future<int> _contarUsos(
  AppDatabase db,
  String id,
  Map<String, List<String>> columnasPorTabla,
) async {
  var total = 0;
  for (final MapEntry(key: tabla, value: columnas) in columnasPorTabla.entries) {
    final condicion = columnas.map((c) => '$c = ?1').join(' OR ');
    final fila = await db
        .customSelect(
          'SELECT count(*) AS n FROM $tabla WHERE eliminado_en IS NULL AND ($condicion)',
          variables: [Variable(id)],
        )
        .getSingle();
    total += fila.read<int>('n');
  }
  return total;
}

/// Da a cada id el orden de su posición en la lista (0, 1, 2…).
Future<void> _reordenar<T extends ColumnasSync, D>(
  RepositorioSync<T, D> repo,
  List<String> ids,
  Insertable<D> Function(int orden) conOrden,
) => repo.db.transaction(() async {
  for (final (orden, id) in ids.indexed) {
    await repo.actualizar(id, conOrden(orden));
  }
});

class RepositorioLibros extends RepositorioSync<$LibrosTable, Libro> {
  RepositorioLibros(AppDatabase db, {super.reloj}) : super(db, db.libros);

  SimpleSelectStatement<$LibrosTable, Libro> _ordenados() =>
      consultarVigentes()..orderBy([(l) => OrderingTerm(expression: l.orden)]);

  Future<List<Libro>> ordenados() => _ordenados().get();

  Stream<List<Libro>> observarOrdenados() => _ordenados().watch();
}

/// Personas que aportan o retiran del negocio (el titular y su pareja, sección 6). No se
/// administran desde la app: son las de la semilla.
class RepositorioPersonas extends RepositorioSync<$PersonasTable, Persona> {
  RepositorioPersonas(AppDatabase db, {super.reloj}) : super(db, db.personas);

  SimpleSelectStatement<$PersonasTable, Persona> _todas() => consultarVigentes()
    ..orderBy([(p) => OrderingTerm.desc(p.esTitular), (p) => OrderingTerm(expression: p.nombre)]);

  /// El titular primero.
  Future<List<Persona>> todas() => _todas().get();

  Stream<List<Persona>> observarTodas() => _todas().watch();
}

class RepositorioCuentas extends RepositorioSync<$CuentasTable, Cuenta> {
  RepositorioCuentas(AppDatabase db, {super.reloj}) : super(db, db.cuentas);

  SimpleSelectStatement<$CuentasTable, Cuenta> _delLibro(String libroId, bool archivadas) =>
      consultarVigentes()
        ..where((c) => c.libroId.equals(libroId) & (archivadas ? const Constant(true) : c.activa))
        ..orderBy([(c) => OrderingTerm(expression: c.orden)]);

  Future<List<Cuenta>> delLibro(String libroId, {bool incluirArchivadas = false}) =>
      _delLibro(libroId, incluirArchivadas).get();

  /// Activas y archivadas, en orden; la interfaz las separa.
  Stream<List<Cuenta>> observarDelLibro(String libroId) => _delLibro(libroId, true).watch();

  /// Movimientos, atajos, pagos, metas, préstamos y diferidos que usan la cuenta.
  Future<int> usos(String id) => _contarUsos(db, id, {
    'movimientos': ['cuenta_origen_id', 'cuenta_destino_id'],
    'atajos': ['cuenta_id'],
    'pagos_recurrentes': ['cuenta_origen_id', 'cuenta_destino_id'],
    'metas_ahorro': ['cuenta_id'],
    'prestamos': ['cuenta_pago_id'],
    'compras_diferidas': ['cuenta_tarjeta_id'],
  });

  /// [datos] debe traer libro, nombre, tipo y fecha del saldo inicial.
  Future<Resultado<String>> crear(CuentasCompanion datos) async {
    final error = await _validar(
      libroId: datos.libroId.value,
      nombre: datos.nombre.value,
      tipo: datos.tipo.value,
      diaCorte: datos.diaCorte.present ? datos.diaCorte.value : null,
      diaPago: datos.diaPago.present ? datos.diaPago.value : null,
    );
    if (error != null) {
      return Fallo(error);
    }
    final siguiente = (await delLibro(datos.libroId.value, incluirArchivadas: true)).length;
    return Exito(await insertar(_normalizar(datos).copyWith(orden: Value(siguiente))));
  }

  Future<Resultado<void>> editar(String id, CuentasCompanion cambios) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(_noEncontrado);
    }
    final nueva = actual.copyWithCompanion(cambios);
    if ((nueva.tipo != actual.tipo || nueva.libroId != actual.libroId) && await usos(id) > 0) {
      return const Fallo(
        ErrorValidacion(
          'tipo_en_uso',
          'Esta cuenta ya tiene movimientos: no se puede cambiar su tipo ni su libro. Crea una '
              'cuenta nueva y archiva esta.',
        ),
      );
    }
    final error = await _validar(
      libroId: nueva.libroId,
      nombre: nueva.nombre,
      tipo: nueva.tipo,
      diaCorte: nueva.diaCorte,
      diaPago: nueva.diaPago,
      excluirId: id,
    );
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, _normalizar(nueva.toCompanion(false)));
    return const Exito(null);
  }

  /// Borra si no tiene uso; si lo tiene, la archiva.
  Future<Resultado<Quitado>> quitar(String id) async {
    final cuenta = await porId(id);
    if (cuenta == null) {
      return const Fallo(_noEncontrado);
    }
    if (IdsSemilla.protegidos.contains(id)) {
      return Fallo(_protegido(cuenta.nombre));
    }
    if (await usos(id) > 0) {
      await actualizar(id, const CuentasCompanion(activa: Value(false)));
      return const Exito(Quitado.archivado);
    }
    await eliminar(id);
    return const Exito(Quitado.eliminado);
  }

  Future<Resultado<void>> fijarActiva(String id, {required bool activa}) async {
    final cuenta = await porId(id);
    if (cuenta == null) {
      return const Fallo(_noEncontrado);
    }
    if (!activa && IdsSemilla.protegidos.contains(id)) {
      return Fallo(_protegido(cuenta.nombre));
    }
    await actualizar(id, CuentasCompanion(activa: Value(activa)));
    return const Exito(null);
  }

  Future<void> reordenar(List<String> ids) =>
      _reordenar(this, ids, (orden) => CuentasCompanion(orden: Value(orden)));

  /// Efectivo no controla saldo; los días de corte y pago solo existen en tarjetas.
  CuentasCompanion _normalizar(CuentasCompanion datos) {
    final tipo = datos.tipo.value;
    final esTarjeta = tipo == TipoCuenta.tarjetaCredito;
    return datos.copyWith(
      nombre: Value(datos.nombre.value.trim()),
      controlaSaldo: Value(tipo != TipoCuenta.efectivo),
      diaCorte: esTarjeta ? datos.diaCorte : const Value(null),
      diaPago: esTarjeta ? datos.diaPago : const Value(null),
    );
  }

  Future<ErrorValidacion?> _validar({
    required String libroId,
    required String nombre,
    required TipoCuenta tipo,
    required int? diaCorte,
    required int? diaPago,
    String? excluirId,
  }) async {
    final errorNombre = _validarNombre(nombre);
    if (errorNombre != null) {
      return errorNombre;
    }
    if (tipo == TipoCuenta.tarjetaCredito && (diaCorte == null || diaPago == null)) {
      return const ErrorValidacion(
        'tarjeta_sin_dias',
        'Una tarjeta de crédito necesita día de corte y día de pago.',
      );
    }
    final repetida = (await delLibro(
      libroId,
      incluirArchivadas: true,
    )).any((c) => c.id != excluirId && c.nombre.toLowerCase() == nombre.trim().toLowerCase());
    return repetida ? _repetido(nombre, 'en este libro') : null;
  }
}

class RepositorioCategorias extends RepositorioSync<$CategoriasTable, Categoria> {
  RepositorioCategorias(AppDatabase db, {super.reloj}) : super(db, db.categorias);

  SimpleSelectStatement<$CategoriasTable, Categoria> _delLibro(String libroId, bool archivadas) =>
      consultarVigentes()
        ..where((c) => c.libroId.equals(libroId) & (archivadas ? const Constant(true) : c.activa))
        ..orderBy([
          (c) => OrderingTerm(expression: c.tipo),
          (c) => OrderingTerm(expression: c.orden),
        ]);

  Future<List<Categoria>> delLibro(String libroId, {bool incluirArchivadas = false}) =>
      _delLibro(libroId, incluirArchivadas).get();

  Stream<List<Categoria>> observarDelLibro(String libroId) => _delLibro(libroId, true).watch();

  Future<int> usos(String id) => _contarUsos(db, id, {
    'movimientos': ['categoria_id'],
    'atajos': ['categoria_id'],
    'presupuestos': ['categoria_id'],
    'pagos_recurrentes': ['categoria_id'],
  });

  /// [datos] debe traer libro, nombre y tipo.
  Future<Resultado<String>> crear(CategoriasCompanion datos) async {
    final error = await _validar(
      libroId: datos.libroId.value,
      nombre: datos.nombre.value,
      tipo: datos.tipo.value,
    );
    if (error != null) {
      return Fallo(error);
    }
    final hermanas = (await delLibro(
      datos.libroId.value,
      incluirArchivadas: true,
    )).where((c) => c.tipo == datos.tipo.value).length;
    return Exito(
      await insertar(
        datos.copyWith(nombre: Value(datos.nombre.value.trim()), orden: Value(hermanas)),
      ),
    );
  }

  Future<Resultado<void>> editar(String id, CategoriasCompanion cambios) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(_noEncontrado);
    }
    final nueva = actual.copyWithCompanion(cambios);
    if ((nueva.tipo != actual.tipo || nueva.libroId != actual.libroId) && await usos(id) > 0) {
      return const Fallo(
        ErrorValidacion(
          'tipo_en_uso',
          'Esta categoría ya se usa: no se puede cambiar de gasto a ingreso ni de libro.',
        ),
      );
    }
    final error = await _validar(
      libroId: nueva.libroId,
      nombre: nueva.nombre,
      tipo: nueva.tipo,
      excluirId: id,
    );
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, nueva.copyWith(nombre: nueva.nombre.trim()).toCompanion(false));
    return const Exito(null);
  }

  Future<Resultado<Quitado>> quitar(String id) async {
    final categoria = await porId(id);
    if (categoria == null) {
      return const Fallo(_noEncontrado);
    }
    if (IdsSemilla.protegidos.contains(id)) {
      return Fallo(_protegido(categoria.nombre));
    }
    if (await usos(id) > 0) {
      await actualizar(id, const CategoriasCompanion(activa: Value(false)));
      return const Exito(Quitado.archivado);
    }
    await eliminar(id);
    return const Exito(Quitado.eliminado);
  }

  Future<Resultado<void>> fijarActiva(String id, {required bool activa}) async {
    final categoria = await porId(id);
    if (categoria == null) {
      return const Fallo(_noEncontrado);
    }
    if (!activa && IdsSemilla.protegidos.contains(id)) {
      return Fallo(_protegido(categoria.nombre));
    }
    await actualizar(id, CategoriasCompanion(activa: Value(activa)));
    return const Exito(null);
  }

  /// [ids] son las categorías de un mismo libro y tipo, en el orden deseado.
  Future<void> reordenar(List<String> ids) =>
      _reordenar(this, ids, (orden) => CategoriasCompanion(orden: Value(orden)));

  Future<ErrorValidacion?> _validar({
    required String libroId,
    required String nombre,
    required TipoCategoria tipo,
    String? excluirId,
  }) async {
    final errorNombre = _validarNombre(nombre);
    if (errorNombre != null) {
      return errorNombre;
    }
    final repetida = (await delLibro(libroId, incluirArchivadas: true)).any(
      (c) =>
          c.id != excluirId &&
          c.tipo == tipo &&
          c.nombre.toLowerCase() == nombre.trim().toLowerCase(),
    );
    return repetida
        ? _repetido(nombre, tipo == TipoCategoria.gasto ? 'en los gastos' : 'en los ingresos')
        : null;
  }
}

class RepositorioPerfiles extends RepositorioSync<$PerfilesTable, Perfil> {
  RepositorioPerfiles(AppDatabase db, {super.reloj}) : super(db, db.perfiles);

  SimpleSelectStatement<$PerfilesTable, Perfil> _todos() =>
      consultarVigentes()..orderBy([(p) => OrderingTerm(expression: p.nombre)]);

  Future<List<Perfil>> todos() => _todos().get();

  Stream<List<Perfil>> observarTodos() => _todos().watch();

  Future<int> usos(String id) => _contarUsos(db, id, {
    'movimientos': ['perfil_id'],
    'atajos': ['perfil_id'],
  });

  /// [datos] debe traer nombre y tipo.
  Future<Resultado<String>> crear(PerfilesCompanion datos) async {
    final error = await _validar(datos.nombre.value);
    if (error != null) {
      return Fallo(error);
    }
    return Exito(await insertar(datos.copyWith(nombre: Value(datos.nombre.value.trim()))));
  }

  Future<Resultado<void>> editar(String id, PerfilesCompanion cambios) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(_noEncontrado);
    }
    final nuevo = actual.copyWithCompanion(cambios);
    final error = await _validar(nuevo.nombre, excluirId: id);
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, nuevo.copyWith(nombre: nuevo.nombre.trim()).toCompanion(false));
    return const Exito(null);
  }

  Future<Resultado<Quitado>> quitar(String id) async {
    if (await porId(id) == null) {
      return const Fallo(_noEncontrado);
    }
    if (await usos(id) > 0) {
      await actualizar(id, const PerfilesCompanion(activo: Value(false)));
      return const Exito(Quitado.archivado);
    }
    await eliminar(id);
    return const Exito(Quitado.eliminado);
  }

  Future<Resultado<void>> fijarActivo(String id, {required bool activo}) async {
    if (await porId(id) == null) {
      return const Fallo(_noEncontrado);
    }
    await actualizar(id, PerfilesCompanion(activo: Value(activo)));
    return const Exito(null);
  }

  Future<ErrorValidacion?> _validar(String nombre, {String? excluirId}) async {
    final errorNombre = _validarNombre(nombre);
    if (errorNombre != null) {
      return errorNombre;
    }
    final repetido = (await todos()).any(
      (p) => p.id != excluirId && p.nombre.toLowerCase() == nombre.trim().toLowerCase(),
    );
    return repetido ? _repetido(nombre, 'entre los perfiles') : null;
  }
}

class RepositorioAtajos extends RepositorioSync<$AtajosTable, Atajo> {
  RepositorioAtajos(AppDatabase db, {super.reloj}) : super(db, db.atajos);

  SimpleSelectStatement<$AtajosTable, Atajo> _delLibro(String libroId) => consultarVigentes()
    ..where((a) => a.libroId.equals(libroId))
    ..orderBy([(a) => OrderingTerm(expression: a.orden)]);

  Future<List<Atajo>> delLibro(String libroId) => _delLibro(libroId).get();

  Stream<List<Atajo>> observarDelLibro(String libroId) => _delLibro(libroId).watch();

  /// [datos] debe traer libro, nombre y categoría.
  Future<Resultado<String>> crear(AtajosCompanion datos) async {
    final error = await _validar(datos.libroId.value, datos, null);
    if (error != null) {
      return Fallo(error);
    }
    final siguiente = (await delLibro(datos.libroId.value)).length;
    return Exito(
      await insertar(
        datos.copyWith(nombre: Value(datos.nombre.value.trim()), orden: Value(siguiente)),
      ),
    );
  }

  Future<Resultado<void>> editar(String id, AtajosCompanion cambios) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(_noEncontrado);
    }
    final nuevo = actual.copyWithCompanion(cambios);
    final error = await _validar(nuevo.libroId, nuevo.toCompanion(false), id);
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, nuevo.copyWith(nombre: nuevo.nombre.trim()).toCompanion(false));
    return const Exito(null);
  }

  /// Los atajos no tienen movimientos propios: siempre se borran (de forma recuperable).
  Future<void> quitar(String id) => eliminar(id);

  Future<void> reordenar(List<String> ids) =>
      _reordenar(this, ids, (orden) => AtajosCompanion(orden: Value(orden)));

  Future<ErrorValidacion?> _validar(
    String libroId,
    AtajosCompanion datos,
    String? excluirId,
  ) async {
    final nombre = datos.nombre.value;
    final errorNombre = _validarNombre(nombre);
    if (errorNombre != null) {
      return errorNombre;
    }
    final monto = datos.monto.present ? datos.monto.value : null;
    if (monto != null && !monto.esPositivo) {
      return const ErrorValidacion('monto_invalido', 'El monto del atajo debe ser mayor que cero.');
    }
    final categoria = await RepositorioCategorias(db).porId(datos.categoriaId.value);
    if (categoria == null || !categoria.activa || categoria.libroId != libroId) {
      return const ErrorValidacion(
        'categoria_invalida',
        'Elige una categoría activa de este libro.',
      );
    }
    final cuentaId = datos.cuentaId.present ? datos.cuentaId.value : null;
    if (cuentaId != null) {
      final cuenta = await RepositorioCuentas(db).porId(cuentaId);
      if (cuenta == null || !cuenta.activa || cuenta.libroId != libroId) {
        return const ErrorValidacion('cuenta_invalida', 'Elige una cuenta activa de este libro.');
      }
    }
    final repetido = (await delLibro(libroId))
        .any((a) => a.id != excluirId && a.nombre.toLowerCase() == nombre.trim().toLowerCase());
    return repetido ? _repetido(nombre, 'entre los atajos de este libro') : null;
  }
}
