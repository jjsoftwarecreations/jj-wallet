import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import 'repositorio_base.dart';
import 'repositorio_catalogos.dart';
import 'repositorio_movimientos.dart';

const _noEncontrado = ErrorValidacion('no_encontrado', 'El registro ya no existe.');

ErrorValidacion? _validarNombre(String nombre) {
  final limpio = nombre.trim();
  if (limpio.isEmpty || limpio.length > 60) {
    return const ErrorValidacion('nombre_invalido', 'Escribe un nombre de hasta 60 caracteres.');
  }
  return null;
}

/// Metas de ahorro (Hito 10): cuánto hay en su cuenta frente a un objetivo.
class RepositorioMetas extends RepositorioSync<$MetasAhorroTable, MetaAhorro> {
  RepositorioMetas(AppDatabase db, {super.reloj}) : super(db, db.metasAhorro);

  SimpleSelectStatement<$MetasAhorroTable, MetaAhorro> _todas() =>
      consultarVigentes()..orderBy([(m) => OrderingTerm(expression: m.nombre)]);

  Future<List<MetaAhorro>> todas() => _todas().get();

  Stream<List<MetaAhorro>> observarTodas() => _todas().watch();

  /// [datos] debe traer nombre y cuenta.
  Future<Resultado<String>> crear(MetasAhorroCompanion datos) async {
    final error = await _validar(datos.nombre.value, datos.cuentaId.value, datos);
    if (error != null) {
      return Fallo(error);
    }
    return Exito(await insertar(datos.copyWith(nombre: Value(datos.nombre.value.trim()))));
  }

  Future<Resultado<void>> editar(String id, MetasAhorroCompanion cambios) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(_noEncontrado);
    }
    final nueva = actual.copyWithCompanion(cambios);
    final error = await _validar(nueva.nombre, nueva.cuentaId, nueva.toCompanion(false));
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, nueva.copyWith(nombre: nueva.nombre.trim()).toCompanion(false));
    return const Exito(null);
  }

  /// Si algún pago recurrente aporta a la meta, se archiva; si no, se borra.
  Future<Quitado> quitar(String id) async {
    final usada =
        await (db.select(db.pagosRecurrentes)
              ..where((p) => p.metaAhorroId.equals(id) & p.eliminadoEn.isNull())
              ..limit(1))
            .getSingleOrNull();
    if (usada != null) {
      await actualizar(id, const MetasAhorroCompanion(activa: Value(false)));
      return Quitado.archivado;
    }
    await eliminar(id);
    return Quitado.eliminado;
  }

  Future<void> fijarActiva(String id, {required bool activa}) =>
      actualizar(id, MetasAhorroCompanion(activa: Value(activa)));

  Future<ErrorValidacion?> _validar(
    String nombre,
    String cuentaId,
    MetasAhorroCompanion datos,
  ) async {
    final errorNombre = _validarNombre(nombre);
    if (errorNombre != null) {
      return errorNombre;
    }
    final cuenta = await RepositorioCuentas(db).porId(cuentaId);
    if (cuenta == null || !cuenta.controlaSaldo) {
      return const ErrorValidacion(
        'cuenta_invalida',
        'La meta necesita una cuenta que controle saldo (no el efectivo).',
      );
    }
    final objetivo = datos.objetivo.present ? datos.objetivo.value : null;
    if (objetivo != null && !objetivo.esPositivo) {
      return const ErrorValidacion('objetivo_invalido', 'El objetivo debe ser mayor que cero.');
    }
    final aporte = datos.aporteMensual.present ? datos.aporteMensual.value : Dinero.cero;
    if (aporte.esNegativo) {
      return const ErrorValidacion('aporte_invalido', 'El aporte mensual no puede ser negativo.');
    }
    return null;
  }
}

/// Avance de una meta en puntos básicos (10000 = 100 %); `null` si no tiene objetivo.
int? avanceMeta(Dinero saldo, Dinero? objetivo) {
  if (objetivo == null || !objetivo.esPositivo) {
    return null;
  }
  if (!saldo.esPositivo) {
    return 0;
  }
  return saldo.centavos * 10000 ~/ objetivo.centavos;
}

/// Pagos que se repiten cada mes y forman el checklist de inicio de mes (Hito 10).
///
/// Un pago con cuenta de destino es una transferencia (por ejemplo, el aporte a una cuenta de
/// ahorro o a una meta); sin destino, es un gasto con categoría.
class RepositorioPagosRecurrentes extends RepositorioSync<$PagosRecurrentesTable, PagoRecurrente> {
  RepositorioPagosRecurrentes(AppDatabase db, {super.reloj}) : super(db, db.pagosRecurrentes);

  SimpleSelectStatement<$PagosRecurrentesTable, PagoRecurrente> _delLibro(String libroId) =>
      consultarVigentes()
        ..where((p) => p.libroId.equals(libroId))
        ..orderBy([
          (p) => OrderingTerm(expression: p.diaSugerido, nulls: NullsOrder.last),
          (p) => OrderingTerm(expression: p.nombre),
        ]);

  Future<List<PagoRecurrente>> delLibro(String libroId) => _delLibro(libroId).get();

  Stream<List<PagoRecurrente>> observarDelLibro(String libroId) => _delLibro(libroId).watch();

  /// [datos] debe traer libro, nombre, monto y cuenta de origen; y categoría (gasto) o cuenta de
  /// destino / meta (transferencia).
  Future<Resultado<String>> crear(PagosRecurrentesCompanion datos) async {
    final normalizado = await _normalizar(datos);
    final error = await _validar(normalizado);
    if (error != null) {
      return Fallo(error);
    }
    return Exito(await insertar(normalizado));
  }

  Future<Resultado<void>> editar(String id, PagosRecurrentesCompanion cambios) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(_noEncontrado);
    }
    final normalizado = await _normalizar(actual.copyWithCompanion(cambios).toCompanion(false));
    final error = await _validar(normalizado);
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, normalizado);
    return const Exito(null);
  }

  /// Si ya se pagó algún mes, se archiva (para no perder el enlace); si no, se borra.
  Future<Quitado> quitar(String id) async {
    final pagados =
        await (db.select(db.ocurrenciasChecklist)..where(
              (o) =>
                  o.pagoRecurrenteId.equals(id) &
                  o.eliminadoEn.isNull() &
                  o.estado.equals(EstadoOcurrencia.pagado.codigo),
            ))
            .get();
    if (pagados.isNotEmpty) {
      await actualizar(id, const PagosRecurrentesCompanion(activo: Value(false)));
      return Quitado.archivado;
    }
    await eliminar(id);
    return Quitado.eliminado;
  }

  Future<void> fijarActivo(String id, {required bool activo}) =>
      actualizar(id, PagosRecurrentesCompanion(activo: Value(activo)));

  /// Una meta define la cuenta de destino; un gasto no lleva destino ni meta.
  Future<PagosRecurrentesCompanion> _normalizar(PagosRecurrentesCompanion d) async {
    final metaId = d.metaAhorroId.present ? d.metaAhorroId.value : null;
    var destino = d.cuentaDestinoId.present ? d.cuentaDestinoId.value : null;
    if (metaId != null) {
      destino = (await RepositorioMetas(db).porId(metaId))?.cuentaId ?? destino;
    }
    return d.copyWith(
      nombre: Value(d.nombre.value.trim()),
      cuentaDestinoId: Value(destino),
      categoriaId: destino == null ? d.categoriaId : const Value(null),
    );
  }

  Future<ErrorValidacion?> _validar(PagosRecurrentesCompanion d) async {
    final errorNombre = _validarNombre(d.nombre.value);
    if (errorNombre != null) {
      return errorNombre;
    }
    if (!d.monto.value.esPositivo) {
      return const ErrorValidacion('monto_invalido', 'El monto debe ser mayor que cero.');
    }
    final dia = d.diaSugerido.present ? d.diaSugerido.value : null;
    if (dia != null && (dia < 1 || dia > 31)) {
      return const ErrorValidacion('dia_invalido', 'El día sugerido va del 1 al 31.');
    }
    final libroId = d.libroId.value;
    final cuentas = RepositorioCuentas(db);
    final origenId = d.cuentaOrigenId.present ? d.cuentaOrigenId.value : null;
    final origen = origenId == null ? null : await cuentas.porId(origenId);
    if (origen == null || !origen.activa || origen.libroId != libroId) {
      return const ErrorValidacion('cuenta_invalida', 'Elige la cuenta de donde sale el pago.');
    }
    final destinoId = d.cuentaDestinoId.value;
    if (destinoId != null) {
      final destino = await cuentas.porId(destinoId);
      if (destino == null || !destino.activa || destino.id == origen.id) {
        return const ErrorValidacion(
          'destino_invalido',
          'La cuenta de destino debe ser otra cuenta activa.',
        );
      }
      return null;
    }
    final categoriaId = d.categoriaId.present ? d.categoriaId.value : null;
    final categoria = categoriaId == null
        ? null
        : await RepositorioCategorias(db).porId(categoriaId);
    if (categoria == null ||
        !categoria.activa ||
        categoria.libroId != libroId ||
        categoria.tipo != TipoCategoria.gasto) {
      return const ErrorValidacion(
        'categoria_invalida',
        'Elige una categoría de gasto (o una cuenta de destino si es un ahorro).',
      );
    }
    return null;
  }
}

/// Un ítem del checklist del mes con su pago recurrente.
final class ItemChecklist {
  const ItemChecklist(this.ocurrencia, this.pago);

  final OcurrenciaChecklist ocurrencia;
  final PagoRecurrente pago;

  EstadoOcurrencia get estado => ocurrencia.estado;
}

class _RepositorioOcurrencias
    extends RepositorioSync<$OcurrenciasChecklistTable, OcurrenciaChecklist> {
  _RepositorioOcurrencias(AppDatabase db, {super.reloj}) : super(db, db.ocurrenciasChecklist);
}

/// El checklist de inicio de mes: ocurrencias de los pagos recurrentes por periodo.
class RepositorioChecklist {
  RepositorioChecklist(this.db, {DateTime Function()? reloj})
    : _ocurrencias = _RepositorioOcurrencias(db, reloj: reloj),
      _movimientos = RepositorioMovimientos(db, reloj: reloj);

  final AppDatabase db;
  final _RepositorioOcurrencias _ocurrencias;
  final RepositorioMovimientos _movimientos;

  /// Crea las ocurrencias que falten en [periodo] para los pagos activos. Es idempotente:
  /// reabrir la app no duplica nada. Un pago solo genera ocurrencias desde el mes en que se creó.
  /// Devuelve cuántas creó.
  Future<int> generar(Periodo periodo) => db.transaction(() async {
    final pagos = await (db.select(
      db.pagosRecurrentes,
    )..where((p) => p.eliminadoEn.isNull() & p.activo.equals(true))).get();
    final existentes = {
      for (final o in await (db.select(
        db.ocurrenciasChecklist,
      )..where((o) => o.eliminadoEn.isNull() & o.periodo.equals(periodo.iso))).get())
        o.pagoRecurrenteId,
    };
    var creadas = 0;
    for (final pago in pagos) {
      final creadoEn = Fecha.desdeDateTime(
        DateTime.fromMillisecondsSinceEpoch(pago.creadoEn, isUtc: true).toLocal(),
      ).periodo;
      if (existentes.contains(pago.id) || periodo.compareTo(creadoEn) < 0) {
        continue;
      }
      await _ocurrencias.insertar(
        OcurrenciasChecklistCompanion(
          pagoRecurrenteId: Value(pago.id),
          periodo: Value(periodo),
          estado: const Value(EstadoOcurrencia.pendiente),
        ),
      );
      creadas++;
    }
    return creadas;
  });

  /// Ítems del mes que cumplen [filtro], por día sugerido y nombre.
  Future<List<ItemChecklist>> _items(Periodo periodo, Expression<bool> filtro) async {
    final consulta =
        db.select(db.ocurrenciasChecklist).join([
          innerJoin(
            db.pagosRecurrentes,
            db.pagosRecurrentes.id.equalsExp(db.ocurrenciasChecklist.pagoRecurrenteId),
          ),
        ])..where(
          db.ocurrenciasChecklist.eliminadoEn.isNull() &
              db.ocurrenciasChecklist.periodo.equals(periodo.iso) &
              filtro,
        );
    final items = [
      for (final fila in await consulta.get())
        ItemChecklist(fila.readTable(db.ocurrenciasChecklist), fila.readTable(db.pagosRecurrentes)),
    ];
    items.sort((a, b) {
      final dia = (a.pago.diaSugerido ?? 99).compareTo(b.pago.diaSugerido ?? 99);
      return dia != 0 ? dia : a.pago.nombre.compareTo(b.pago.nombre);
    });
    return items;
  }

  /// Ítems del mes de un libro, por día sugerido.
  Future<List<ItemChecklist>> delMes(String libroId, Periodo periodo) =>
      _items(periodo, db.pagosRecurrentes.libroId.equals(libroId));

  /// Ítems del mes todavía pendientes, de ambos libros (para el panel Pendientes).
  Future<List<ItemChecklist>> pendientes(Periodo periodo) =>
      _items(periodo, db.ocurrenciasChecklist.estado.equals(EstadoOcurrencia.pendiente.codigo));

  Stream<List<ItemChecklist>> observarPendientes(Periodo periodo) => db
      .cambiosEn({db.ocurrenciasChecklist, db.pagosRecurrentes})
      .asyncMap((_) => pendientes(periodo));

  Stream<List<ItemChecklist>> observarDelMes(String libroId, Periodo periodo) => db
      .cambiosEn({db.ocurrenciasChecklist, db.pagosRecurrentes, db.movimientos})
      .asyncMap((_) => delMes(libroId, periodo));

  /// Movimiento sugerido para pagar el ítem (prellenado y editable antes de guardar).
  NuevoMovimiento movimientoSugerido(ItemChecklist item, {required Fecha fecha}) {
    final pago = item.pago;
    final esTransferencia = pago.cuentaDestinoId != null;
    return NuevoMovimiento(
      libroId: pago.libroId,
      tipo: esTransferencia ? TipoMovimiento.transferencia : TipoMovimiento.gasto,
      fecha: fecha,
      monto: pago.monto,
      cuentaOrigenId: pago.cuentaOrigenId,
      cuentaDestinoId: pago.cuentaDestinoId,
      categoriaId: esTransferencia ? null : pago.categoriaId,
      nota: pago.nombre,
      ocurrenciaChecklistId: item.ocurrencia.id,
    );
  }

  /// Marca el ítem como pagado creando su movimiento (enlazado al ítem).
  Future<Resultado<String>> pagar(String ocurrenciaId, NuevoMovimiento movimiento) =>
      db.transaction(() async {
        final ocurrencia = await _ocurrencias.porId(ocurrenciaId);
        if (ocurrencia == null) {
          return const Fallo<String>(_noEncontrado);
        }
        if (ocurrencia.estado == EstadoOcurrencia.pagado) {
          return const Fallo<String>(
            ErrorValidacion('ya_pagado', 'Este pago ya está marcado como pagado.'),
          );
        }
        final enlazado = NuevoMovimiento(
          libroId: movimiento.libroId,
          tipo: movimiento.tipo,
          fecha: movimiento.fecha,
          monto: movimiento.monto,
          cuentaOrigenId: movimiento.cuentaOrigenId,
          cuentaDestinoId: movimiento.cuentaDestinoId,
          categoriaId: movimiento.categoriaId,
          perfilId: movimiento.perfilId,
          nota: movimiento.nota,
          ocurrenciaChecklistId: ocurrenciaId,
        );
        final resultado = await _movimientos.registrar(enlazado);
        if (resultado case Exito(valor: final id)) {
          await _ocurrencias.actualizar(
            ocurrenciaId,
            OcurrenciasChecklistCompanion(
              estado: const Value(EstadoOcurrencia.pagado),
              movimientoId: Value(id),
            ),
          );
        }
        return resultado;
      });

  /// Desmarca un ítem pagado: su movimiento se borra (borrado suave) y el ítem vuelve a pendiente.
  Future<void> desmarcar(String ocurrenciaId) async {
    final ocurrencia = await _ocurrencias.porId(ocurrenciaId);
    final movimientoId = ocurrencia?.movimientoId;
    if (ocurrencia == null || movimientoId == null) {
      return;
    }
    // El repositorio de movimientos deja el ítem en pendiente al borrar su movimiento.
    await _movimientos.eliminar(movimientoId);
  }

  /// Este mes no se paga (por ejemplo, una suscripción suspendida).
  Future<void> omitir(String ocurrenciaId) =>
      _cambiarEstado(ocurrenciaId, EstadoOcurrencia.omitido, desde: EstadoOcurrencia.pendiente);

  Future<void> reactivar(String ocurrenciaId) =>
      _cambiarEstado(ocurrenciaId, EstadoOcurrencia.pendiente, desde: EstadoOcurrencia.omitido);

  Future<void> _cambiarEstado(
    String ocurrenciaId,
    EstadoOcurrencia estado, {
    required EstadoOcurrencia desde,
  }) async {
    final ocurrencia = await _ocurrencias.porId(ocurrenciaId);
    if (ocurrencia?.estado == desde) {
      await _ocurrencias.actualizar(
        ocurrenciaId,
        OcurrenciasChecklistCompanion(estado: Value(estado)),
      );
    }
  }
}

/// El panel de pendientes muestra lo no pagado a partir del día 5 del mes (Hito 10).
bool mostrarPagosPendientes(Fecha hoy) => hoy.dia >= 5;
