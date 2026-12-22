import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/resultado.dart';
import '../core/tasa.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../motores/rol_anual.dart';
import 'repositorio_base.dart';

/// Un rol anual con sus conceptos, en orden.
final class RolCompleto {
  const RolCompleto(this.rol, this.conceptos);

  final RolAnual rol;
  final List<RolConcepto> conceptos;

  /// Datos para el motor del rol.
  DatosRol get datos => DatosRol(
    anio: rol.anio,
    haber: rol.haber,
    sbu: rol.sbu,
    conceptos: [for (final c in conceptos) conceptoDeFila(c)],
  );
}

ConceptoRol conceptoDeFila(RolConcepto c) => ConceptoRol(
  nombre: c.nombre,
  tipo: c.tipo,
  base: c.baseCalculo,
  valor: c.valor,
  enRol: c.descontadoEnRol,
);

class _RepositorioConceptos extends RepositorioSync<$RolConceptosTable, RolConcepto> {
  _RepositorioConceptos(AppDatabase db, {super.reloj}) : super(db, db.rolConceptos);
}

/// Acceso a `roles_anuales` y `rol_conceptos` (Hito 8).
class RepositorioRol extends RepositorioSync<$RolesAnualesTable, RolAnual> {
  RepositorioRol(AppDatabase db, {super.reloj})
    : _conceptos = _RepositorioConceptos(db, reloj: reloj),
      super(db, db.rolesAnuales);

  final _RepositorioConceptos _conceptos;

  Future<RolCompleto?> delAnio(int anio) async {
    final rol = await (consultarVigentes()..where((r) => r.anio.equals(anio))).getSingleOrNull();
    if (rol == null) {
      return null;
    }
    final conceptos =
        await (_conceptos.consultarVigentes()
              ..where((c) => c.rolId.equals(rol.id))
              ..orderBy([(c) => OrderingTerm(expression: c.orden)]))
            .get();
    return RolCompleto(rol, conceptos);
  }

  /// Se vuelve a leer cuando cambia el rol o sus conceptos.
  Stream<RolCompleto?> observarAnio(int anio) =>
      db.cambiosEn({db.rolesAnuales, db.rolConceptos}).asyncMap((_) => delAnio(anio));

  /// Años que tienen rol, de menor a mayor.
  Future<List<int>> anios() async => [
    for (final r
        in await (consultarVigentes()..orderBy([(r) => OrderingTerm(expression: r.anio)])).get())
      r.anio,
  ];

  /// Crea el rol de [anio] con los conceptos indicados (por defecto, los de 5.3).
  Future<Resultado<String>> crear({
    required int anio,
    required Dinero haber,
    required Dinero sbu,
    List<ConceptoRol> conceptos = conceptosPredeterminados,
  }) async {
    final error = _validarRol(anio: anio, haber: haber, sbu: sbu) ?? _validarConceptos(conceptos);
    if (error != null) {
      return Fallo(error);
    }
    if (await delAnio(anio) != null) {
      return Fallo(ErrorValidacion('rol_repetido', 'Ya existe el rol de $anio.'));
    }
    final id = await db.transaction(() async {
      final id = await insertar(
        RolesAnualesCompanion(anio: Value(anio), haber: Value(haber), sbu: Value(sbu)),
      );
      for (final (orden, c) in conceptos.indexed) {
        await _conceptos.insertar(_companion(id, c, orden));
      }
      return id;
    });
    return Exito(id);
  }

  /// Crea el rol de [hacia] como copia del de [desde]: mismo haber, SBU y conceptos, para ajustar
  /// lo que cambie en el año nuevo.
  Future<Resultado<String>> copiar({required int desde, required int hacia}) async {
    final origen = await delAnio(desde);
    if (origen == null) {
      return Fallo(ErrorValidacion('rol_inexistente', 'No existe el rol de $desde.'));
    }
    return crear(
      anio: hacia,
      haber: origen.rol.haber,
      sbu: origen.rol.sbu,
      conceptos: origen.datos.conceptos,
    );
  }

  Future<Resultado<void>> fijarHaberYSbu(String rolId, {Dinero? haber, Dinero? sbu}) async {
    final rol = await porId(rolId);
    if (rol == null) {
      return const Fallo(ErrorValidacion('no_encontrado', 'El rol ya no existe.'));
    }
    final error = _validarRol(anio: rol.anio, haber: haber ?? rol.haber, sbu: sbu ?? rol.sbu);
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(
      rolId,
      RolesAnualesCompanion(
        haber: haber == null ? const Value.absent() : Value(haber),
        sbu: sbu == null ? const Value.absent() : Value(sbu),
      ),
    );
    return const Exito(null);
  }

  Future<Resultado<String>> agregarConcepto(String rolId, ConceptoRol concepto) async {
    final error = _validarConceptos([concepto]);
    if (error != null) {
      return Fallo(error);
    }
    final rol = await porId(rolId);
    if (rol == null) {
      return const Fallo(ErrorValidacion('no_encontrado', 'El rol ya no existe.'));
    }
    final orden = (await delAnio(rol.anio))!.conceptos.length;
    return Exito(await _conceptos.insertar(_companion(rolId, concepto, orden)));
  }

  Future<Resultado<void>> editarConcepto(String conceptoId, ConceptoRol concepto) async {
    final error = _validarConceptos([concepto]);
    if (error != null) {
      return Fallo(error);
    }
    final actual = await _conceptos.porId(conceptoId);
    if (actual == null) {
      return const Fallo(ErrorValidacion('no_encontrado', 'El concepto ya no existe.'));
    }
    await _conceptos.actualizar(conceptoId, _companion(actual.rolId, concepto, actual.orden));
    return const Exito(null);
  }

  /// Borrado suave de un concepto (se puede deshacer con [restaurarConcepto]).
  Future<bool> quitarConcepto(String conceptoId) => _conceptos.eliminar(conceptoId);

  Future<bool> restaurarConcepto(String conceptoId) => _conceptos.restaurar(conceptoId);

  Future<void> reordenarConceptos(List<String> ids) => db.transaction(() async {
    for (final (orden, id) in ids.indexed) {
      await _conceptos.actualizar(id, RolConceptosCompanion(orden: Value(orden)));
    }
  });

  RolConceptosCompanion _companion(String rolId, ConceptoRol c, int orden) => RolConceptosCompanion(
    rolId: Value(rolId),
    nombre: Value(c.nombre.trim()),
    tipo: Value(c.tipo),
    baseCalculo: Value(c.base),
    valor: Value(
      c.base == BaseCalculoRol.haberDiv12 || c.base == BaseCalculoRol.sbuDiv12 ? 0 : c.valor,
    ),
    descontadoEnRol: Value(c.enRol),
    orden: Value(orden),
  );

  ErrorValidacion? _validarRol({required int anio, required Dinero haber, required Dinero sbu}) {
    if (anio < 2000 || anio > 2100) {
      return const ErrorValidacion('anio_invalido', 'El año debe estar entre 2000 y 2100.');
    }
    if (!haber.esPositivo) {
      return const ErrorValidacion('haber_invalido', 'El haber mensual debe ser mayor que cero.');
    }
    if (!sbu.esPositivo) {
      return const ErrorValidacion('sbu_invalido', 'El SBU debe ser mayor que cero.');
    }
    return null;
  }

  ErrorValidacion? _validarConceptos(List<ConceptoRol> conceptos) {
    for (final c in conceptos) {
      final nombre = c.nombre.trim();
      if (nombre.isEmpty || nombre.length > 60) {
        return const ErrorValidacion(
          'nombre_invalido',
          'Cada concepto necesita un nombre de hasta 60 caracteres.',
        );
      }
      if (c.valor < 0) {
        return ErrorValidacion('valor_invalido', '«$nombre» no puede tener un valor negativo.');
      }
      if (c.base == BaseCalculoRol.porcentajeHaber && (c.valor == 0 || c.valor > Tasa.ppmPorCien)) {
        return ErrorValidacion(
          'porcentaje_invalido',
          'El porcentaje de «$nombre» debe estar entre 0,0001 % y 100 %.',
        );
      }
    }
    return null;
  }
}
