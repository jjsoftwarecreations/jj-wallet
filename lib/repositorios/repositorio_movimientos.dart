import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import '../motores/saldos.dart';
import 'repositorio_base.dart';
import 'repositorio_catalogos.dart';

/// Datos de un movimiento nuevo, tal como los arma el formulario de registro.
final class NuevoMovimiento {
  const NuevoMovimiento({
    required this.libroId,
    required this.tipo,
    required this.fecha,
    required this.monto,
    this.cuentaOrigenId,
    this.cuentaDestinoId,
    this.categoriaId,
    this.perfilId,
    this.nota,
    this.ocurrenciaChecklistId,
    this.personaId,
  });

  final String libroId;
  final TipoMovimiento tipo;
  final Fecha fecha;
  final Dinero monto;

  /// De dónde sale el dinero (gasto y transferencia).
  final String? cuentaOrigenId;

  /// A dónde entra el dinero (ingreso y transferencia).
  final String? cuentaDestinoId;
  final String? categoriaId;
  final String? perfilId;
  final String? nota;

  /// Ítem del checklist del mes que este movimiento paga (Hito 10).
  final String? ocurrenciaChecklistId;

  /// En un aporte o retiro, quién pone o saca el dinero (el titular o la pareja, Hito 14).
  final String? personaId;
}

/// Filtros de la lista de movimientos (Hito 6). `null` significa «todos».
final class FiltroMovimientos {
  const FiltroMovimientos({
    required this.libroId,
    this.periodo,
    this.cuentaId,
    this.categoriaId,
    this.perfilId,
  });

  final String libroId;
  final Periodo? periodo;

  /// Movimientos que salen de esta cuenta o entran a ella.
  final String? cuentaId;
  final String? categoriaId;
  final String? perfilId;

  @override
  bool operator ==(Object other) =>
      other is FiltroMovimientos &&
      other.libroId == libroId &&
      other.periodo == periodo &&
      other.cuentaId == cuentaId &&
      other.categoriaId == categoriaId &&
      other.perfilId == perfilId;

  @override
  int get hashCode => Object.hash(libroId, periodo, cuentaId, categoriaId, perfilId);
}

class RepositorioMovimientos extends RepositorioSync<$MovimientosTable, Movimiento> {
  RepositorioMovimientos(AppDatabase db, {super.reloj}) : super(db, db.movimientos);

  /// Borrado suave. Si el movimiento pagaba un ítem del checklist, el ítem vuelve a pendiente:
  /// estado y movimiento siempre coinciden, se borre desde donde se borre. Si era parte del pago
  /// de una cuota del préstamo, se deshace el pago completo: se borra también el otro movimiento
  /// de la cuota y la cuota vuelve a pendiente.
  @override
  Future<bool> eliminar(String id) => db.transaction(() async {
    final movimiento = await porId(id);
    final borrado = await super.eliminar(id);
    final ocurrencia = movimiento?.ocurrenciaChecklistId;
    if (borrado && ocurrencia != null) {
      await _marcarOcurrencia(ocurrencia, EstadoOcurrencia.pendiente, null, soloSiPagaCon: id);
    }
    final cuota = movimiento?.cuotaPrestamoId;
    if (borrado && cuota != null) {
      final momento = (await porId(id, incluirEliminados: true))!.eliminadoEn!;
      await borrarMovimientosDeCuota(db, cuota, momento);
      await _marcarCuota(cuota, EstadoCuota.pendiente);
    }
    final compra = movimiento == null ? null : await _compraDe(movimiento);
    if (borrado && compra != null) {
      // Sin la compra no hay diferido: se van su calendario y los intereses ya cobrados.
      final momento = (await porId(id, incluirEliminados: true))!.eliminadoEn!;
      await _marcarCompra(compra.id, eliminadoEn: momento, soloVigentes: true);
    }
    return borrado;
  });

  /// La compra diferida de la que [m] es el gasto completo; `null` si no lo es (un gasto normal o
  /// el interés de una cuota).
  Future<CompraDiferida?> _compraDe(Movimiento m) async {
    final id = m.compraDiferidaId;
    if (id == null) {
      return null;
    }
    final compra = await (db.select(
      db.comprasDiferidas,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    return compra?.movimientoId == m.id ? compra : null;
  }

  /// Borra (con [eliminadoEn]) o restaura (con `null`) la compra diferida, sus cuotas y los
  /// intereses que generó. Al restaurar solo vuelve lo que se borró junto con la compra.
  Future<void> _marcarCompra(
    String compraId, {
    required int? eliminadoEn,
    bool soloVigentes = false,
    int? borradoEn,
  }) async {
    final ahora = ahoraMs;
    Expression<bool> filtro(GeneratedColumn<int> columna) =>
        soloVigentes ? columna.isNull() : columna.equals(borradoEn!);
    await (db.update(
      db.comprasDiferidas,
    )..where((c) => c.id.equals(compraId) & filtro(c.eliminadoEn))).write(
      ComprasDiferidasCompanion(eliminadoEn: Value(eliminadoEn), actualizadoEn: Value(ahora)),
    );
    await (db.update(
      db.cuotasDiferidas,
    )..where((c) => c.compraDiferidaId.equals(compraId) & filtro(c.eliminadoEn))).write(
      CuotasDiferidasCompanion(eliminadoEn: Value(eliminadoEn), actualizadoEn: Value(ahora)),
    );
    await (db.update(db.movimientos)
          ..where((m) => m.compraDiferidaId.equals(compraId) & filtro(m.eliminadoEn)))
        .write(MovimientosCompanion(eliminadoEn: Value(eliminadoEn), actualizadoEn: Value(ahora)));
  }

  /// Deshace un borrado; si pagaba un ítem que sigue pendiente, lo vuelve a marcar pagado. Si era
  /// parte del pago de una cuota que sigue pendiente, vuelven los movimientos que se borraron con
  /// él y la cuota queda pagada; si la cuota ya se volvió a pagar, no se restaura (duplicaría el
  /// pago) y devuelve `false`.
  @override
  Future<bool> restaurar(String id) => db.transaction(() async {
    final antes = await porId(id, incluirEliminados: true);
    final cuota = antes?.cuotaPrestamoId;
    if (antes != null && cuota != null) {
      return _restaurarPagoDeCuota(antes, cuota);
    }
    final compra = antes == null ? null : await _compraDe(antes);
    final momento = antes?.eliminadoEn;
    if (compra != null && momento != null) {
      // Vuelve la compra con su calendario y los intereses que se borraron con ella.
      await _marcarCompra(compra.id, eliminadoEn: null, borradoEn: momento);
      return true;
    }
    final restaurado = await super.restaurar(id);
    final ocurrencia = (await porId(id))?.ocurrenciaChecklistId;
    if (restaurado && ocurrencia != null) {
      await _marcarOcurrencia(ocurrencia, EstadoOcurrencia.pagado, id, soloSiPendiente: true);
    }
    return restaurado;
  });

  Future<bool> _restaurarPagoDeCuota(Movimiento movimiento, String cuotaId) async {
    final cuota = await (db.select(
      db.cuotasPrestamo,
    )..where((c) => c.id.equals(cuotaId) & c.eliminadoEn.isNull())).getSingleOrNull();
    final momento = movimiento.eliminadoEn;
    if (cuota == null || cuota.estado != EstadoCuota.pendiente || momento == null) {
      return false;
    }
    await (db.update(db.movimientos)
          ..where((m) => m.cuotaPrestamoId.equals(cuotaId) & m.eliminadoEn.equals(momento)))
        .write(MovimientosCompanion(eliminadoEn: const Value(null), actualizadoEn: Value(ahoraMs)));
    await _marcarCuota(cuotaId, EstadoCuota.pagada);
    return true;
  }

  Future<void> _marcarCuota(String cuotaId, EstadoCuota estado) =>
      (db.update(db.cuotasPrestamo)..where((c) => c.id.equals(cuotaId) & c.eliminadoEn.isNull()))
          .write(CuotasPrestamoCompanion(estado: Value(estado), actualizadoEn: Value(ahoraMs)));

  Future<void> _marcarOcurrencia(
    String ocurrenciaId,
    EstadoOcurrencia estado,
    String? movimientoId, {
    String? soloSiPagaCon,
    bool soloSiPendiente = false,
  }) async {
    final consulta = db.update(db.ocurrenciasChecklist)
      ..where((o) => o.id.equals(ocurrenciaId) & o.eliminadoEn.isNull());
    if (soloSiPagaCon != null) {
      consulta.where((o) => o.movimientoId.equals(soloSiPagaCon));
    }
    if (soloSiPendiente) {
      consulta.where((o) => o.estado.equals(EstadoOcurrencia.pendiente.codigo));
    }
    await consulta.write(
      OcurrenciasChecklistCompanion(
        estado: Value(estado),
        movimientoId: Value(movimientoId),
        actualizadoEn: Value(ahoraMs),
      ),
    );
  }

  /// Tipos que se registran a mano. El pago de capital lo crea el préstamo al pagar una cuota y el
  /// ajuste, [ajustarAlSaldoReal].
  static const tiposRegistrables = {
    TipoMovimiento.gasto,
    TipoMovimiento.ingreso,
    TipoMovimiento.transferencia,
    TipoMovimiento.aporte,
    TipoMovimiento.retiro,
  };

  /// Los únicos que cruzan libros (5.2).
  static const tiposEntreLibros = {TipoMovimiento.aporte, TipoMovimiento.retiro};

  /// Valida según el tipo (5.2) y guarda. Devuelve el id del movimiento.
  Future<Resultado<String>> registrar(NuevoMovimiento m) async {
    final error = await _validar(m);
    if (error != null) {
      return Fallo(error);
    }
    return Exito(await insertar(_companion(m)));
  }

  MovimientosCompanion _companion(NuevoMovimiento m) {
    final nota = m.nota?.trim();
    return MovimientosCompanion(
      libroId: Value(m.libroId),
      tipo: Value(m.tipo),
      fecha: Value(m.fecha),
      monto: Value(m.monto),
      cuentaOrigenId: Value(m.cuentaOrigenId),
      cuentaDestinoId: Value(m.cuentaDestinoId),
      categoriaId: Value(m.categoriaId),
      perfilId: Value(m.tipo == TipoMovimiento.gasto ? m.perfilId : null),
      personaId: Value(tiposEntreLibros.contains(m.tipo) ? m.personaId : null),
      nota: Value(nota == null || nota.isEmpty ? null : nota),
      ocurrenciaChecklistId: Value(m.ocurrenciaChecklistId),
    );
  }

  /// Corrige un movimiento. No cambia su tipo; los ajustes no se editan (se borran y se vuelve a
  /// ajustar). La cuenta, categoría o perfil que ya tenía se aceptan aunque hoy estén archivados.
  Future<Resultado<void>> editar(String id, NuevoMovimiento m) async {
    final actual = await porId(id);
    if (actual == null) {
      return const Fallo(ErrorValidacion('no_encontrado', 'El movimiento ya no existe.'));
    }
    if (await _compraDe(actual) != null) {
      return const Fallo(
        ErrorValidacion(
          'compra_diferida',
          'Es una compra diferida: para cambiarla, elimínala y regístrala de nuevo.',
        ),
      );
    }
    if (actual.cuotaPrestamoId != null) {
      return const Fallo(
        ErrorValidacion(
          'movimiento_de_prestamo',
          'Este movimiento es parte del pago de una cuota del préstamo. Para corregirlo, deshaz el '
              'pago en «Préstamo» y vuelve a pagarlo.',
        ),
      );
    }
    if (actual.tipo == TipoMovimiento.ajuste) {
      return const Fallo(
        ErrorValidacion(
          'ajuste_no_editable',
          'Un ajuste no se edita: elimínalo y vuelve a ajustar al saldo real.',
        ),
      );
    }
    if (m.tipo != actual.tipo || m.libroId != actual.libroId) {
      return const Fallo(
        ErrorValidacion(
          'tipo_no_editable',
          'No se puede cambiar el tipo ni el libro de un movimiento: elimínalo y regístralo de nuevo.',
        ),
      );
    }
    final error = await _validar(
      m,
      yaUsados: {
        ?actual.cuentaOrigenId,
        ?actual.cuentaDestinoId,
        ?actual.categoriaId,
        ?actual.perfilId,
      },
    );
    if (error != null) {
      return Fallo(error);
    }
    await actualizar(id, _companion(m));
    return const Exito(null);
  }

  /// [yaUsados]: ids que el movimiento ya tenía; se aceptan aunque estén archivados.
  Future<ErrorValidacion?> _validar(NuevoMovimiento m, {Set<String> yaUsados = const {}}) async {
    if (!tiposRegistrables.contains(m.tipo)) {
      return const ErrorValidacion(
        'tipo_no_disponible',
        'Ese tipo de movimiento todavía no se puede registrar aquí.',
      );
    }
    if (!m.monto.esPositivo) {
      return const ErrorValidacion('monto_invalido', 'El monto debe ser mayor que cero.');
    }

    final cuentas = RepositorioCuentas(db);
    Future<ErrorValidacion?> cuentaValida(String? id, String falta, {String? libroId}) async {
      if (id == null) {
        return ErrorValidacion('cuenta_faltante', falta);
      }
      final cuenta = await cuentas.porId(id);
      final libro = libroId ?? m.libroId;
      if (cuenta == null || (!cuenta.activa && !yaUsados.contains(id)) || cuenta.libroId != libro) {
        return ErrorValidacion(
          'cuenta_invalida',
          libro == m.libroId
              ? 'Elige una cuenta activa de este libro.'
              : 'Elige una cuenta activa del libro Personal.',
        );
      }
      return null;
    }

    Future<ErrorValidacion?> categoriaValida(TipoCategoria tipo) async {
      final id = m.categoriaId;
      if (id == null) {
        return const ErrorValidacion('categoria_faltante', 'Elige una categoría.');
      }
      final categoria = await RepositorioCategorias(db).porId(id);
      if (categoria == null ||
          (!categoria.activa && !yaUsados.contains(id)) ||
          categoria.libroId != m.libroId ||
          categoria.tipo != tipo) {
        return ErrorValidacion(
          'categoria_invalida',
          'Elige una categoría de ${tipo == TipoCategoria.gasto ? 'gasto' : 'ingreso'} activa de '
              'este libro.',
        );
      }
      return null;
    }

    switch (m.tipo) {
      case TipoMovimiento.gasto:
        final error =
            await categoriaValida(TipoCategoria.gasto) ??
            await cuentaValida(m.cuentaOrigenId, 'Elige con qué cuenta o medio pagaste.');
        if (error != null) {
          return error;
        }
        if (m.perfilId != null) {
          final perfil = await RepositorioPerfiles(db).porId(m.perfilId!);
          if (perfil == null || (!perfil.activo && !yaUsados.contains(m.perfilId))) {
            return const ErrorValidacion('perfil_invalido', 'Elige un perfil activo.');
          }
        }
        return null;
      case TipoMovimiento.ingreso:
        return await categoriaValida(TipoCategoria.ingreso) ??
            await cuentaValida(m.cuentaDestinoId, 'Elige la cuenta donde entra el dinero.');
      case TipoMovimiento.transferencia:
        final error =
            await cuentaValida(m.cuentaOrigenId, 'Elige la cuenta de donde sale el dinero.') ??
            await cuentaValida(m.cuentaDestinoId, 'Elige la cuenta a donde va el dinero.');
        if (error != null) {
          return error;
        }
        if (m.cuentaOrigenId == m.cuentaDestinoId) {
          return const ErrorValidacion(
            'misma_cuenta',
            'Una transferencia necesita dos cuentas distintas.',
          );
        }
        if (m.categoriaId != null) {
          return const ErrorValidacion(
            'transferencia_con_categoria',
            'Una transferencia no lleva categoría: no es gasto ni ingreso.',
          );
        }
        return null;
      case TipoMovimiento.aporte || TipoMovimiento.retiro:
        final esAporte = m.tipo == TipoMovimiento.aporte;
        if (m.libroId != IdsSemilla.libroNegocio) {
          return const ErrorValidacion(
            'libro_invalido',
            'Los aportes y retiros son del libro Casa Mirador.',
          );
        }
        if (m.categoriaId != null) {
          return const ErrorValidacion(
            'aporte_con_categoria',
            'Un aporte o retiro no lleva categoría: no es gasto ni ingreso.',
          );
        }
        final persona = m.personaId == null
            ? null
            : await RepositorioPersonas(db).porId(m.personaId!);
        if (persona == null) {
          return ErrorValidacion(
            'persona_faltante',
            esAporte ? 'Elige quién aporta.' : 'Elige quién retira.',
          );
        }
        // Del lado del negocio, la cuenta del negocio; del lado personal, una cuenta del titular.
        // La pareja no usa cuentas del titular: su dinero viene de fuera o sale hacia fuera.
        final negocio = esAporte ? m.cuentaDestinoId : m.cuentaOrigenId;
        final personal = esAporte ? m.cuentaOrigenId : m.cuentaDestinoId;
        final errorNegocio = await cuentaValida(
          negocio,
          esAporte
              ? 'Elige la cuenta del negocio que recibe el aporte.'
              : 'Elige la cuenta del negocio de donde sale el retiro.',
        );
        if (errorNegocio != null) {
          return errorNegocio;
        }
        if (!persona.esTitular) {
          return personal == null
              ? null
              : ErrorValidacion(
                  'cuenta_de_otra_persona',
                  esAporte
                      ? 'El aporte de ${persona.nombre} no sale de tus cuentas: deja vacía la '
                            'cuenta de origen.'
                      : 'El retiro de ${persona.nombre} no entra a tus cuentas: deja vacía la '
                            'cuenta de destino.',
                );
        }
        return cuentaValida(
          personal,
          esAporte
              ? 'Elige de qué cuenta tuya sale el aporte.'
              : 'Elige a qué cuenta tuya entra el retiro.',
          libroId: IdsSemilla.libroPersonal,
        );
      case TipoMovimiento.pagoCapital || TipoMovimiento.ajuste:
        return null; // No llega aquí: se filtró arriba.
    }
  }

  /// Movimientos del libro, más los aportes y retiros que tocan una de sus cuentas: un aporte es
  /// del negocio, pero sale de una cuenta personal y debe verse también en el libro Personal.
  Expression<bool> _delLibro($MovimientosTable m, String libroId) {
    final cuentasDelLibro = db.selectOnly(db.cuentas)
      ..addColumns([db.cuentas.id])
      ..where(db.cuentas.libroId.equals(libroId));
    return m.libroId.equals(libroId) |
        (m.tipo.isIn([for (final t in tiposEntreLibros) t.codigo]) &
            (m.cuentaOrigenId.isInQuery(cuentasDelLibro) |
                m.cuentaDestinoId.isInQuery(cuentasDelLibro)));
  }

  SimpleSelectStatement<$MovimientosTable, Movimiento> _filtrados(FiltroMovimientos f) {
    final consulta = consultarVigentes()..where((m) => _delLibro(m, f.libroId));
    final periodo = f.periodo;
    if (periodo != null) {
      consulta.where((m) => m.fecha.isBetweenValues(periodo.primerDia.iso, periodo.ultimoDia.iso));
    }
    final cuenta = f.cuentaId;
    if (cuenta != null) {
      consulta.where((m) => m.cuentaOrigenId.equals(cuenta) | m.cuentaDestinoId.equals(cuenta));
    }
    if (f.categoriaId != null) {
      consulta.where((m) => m.categoriaId.equals(f.categoriaId!));
    }
    if (f.perfilId != null) {
      consulta.where((m) => m.perfilId.equals(f.perfilId!));
    }
    return consulta
      ..orderBy([(m) => OrderingTerm.desc(m.fecha), (m) => OrderingTerm.desc(m.creadoEn)]);
  }

  /// Movimientos vigentes del libro entre dos fechas (inclusive), del más antiguo al más reciente,
  /// con los aportes y retiros que tocan sus cuentas. Es lo que se exporta a CSV.
  Future<List<Movimiento>> entreFechas(String libroId, Fecha desde, Fecha hasta) =>
      (consultarVigentes()
            ..where((m) => _delLibro(m, libroId) & m.fecha.isBetweenValues(desde.iso, hasta.iso))
            ..orderBy([
              (m) => OrderingTerm(expression: m.fecha),
              (m) => OrderingTerm(expression: m.creadoEn),
            ]))
          .get();

  /// `true` si hay algún ingreso vigente de la categoría en el mes (por ejemplo, el sueldo).
  Future<bool> hayIngresoEn(String categoriaId, Periodo periodo) async {
    final fila =
        await (consultarVigentes()
              ..where(
                (m) =>
                    m.tipo.equals(TipoMovimiento.ingreso.codigo) &
                    m.categoriaId.equals(categoriaId) &
                    m.fecha.isBetweenValues(periodo.primerDia.iso, periodo.ultimoDia.iso),
              )
              ..limit(1))
            .getSingleOrNull();
    return fila != null;
  }

  /// Movimientos vigentes que cumplen el filtro, del más reciente al más antiguo.
  Future<List<Movimiento>> filtrados(FiltroMovimientos f) => _filtrados(f).get();

  Stream<List<Movimiento>> observarFiltrados(FiltroMovimientos f) => _filtrados(f).watch();

  /// Los últimos [cuantos] movimientos vigentes de ambos libros, del más reciente al más antiguo
  /// (la cinta de registro, Hito 20).
  Stream<List<Movimiento>> observarRecientes(int cuantos) =>
      (consultarVigentes()
            ..orderBy([(m) => OrderingTerm.desc(m.fecha), (m) => OrderingTerm.desc(m.creadoEn)])
            ..limit(cuantos))
          .watch();

  /// Saldo de cada cuenta que controla saldo, con todos los movimientos vigentes de ambos libros
  /// (un aporte sale de una cuenta personal y entra a una del negocio). Ver `motores/saldos.dart`.
  Future<Map<String, Dinero>> saldos({Fecha? hasta}) async {
    final cuentas = await (db.select(db.cuentas)..where((c) => c.eliminadoEn.isNull())).get();
    final movimientos = await vigentes();
    return calcularSaldos(
      [
        for (final c in cuentas)
          CuentaSaldo(
            id: c.id,
            saldoInicial: c.saldoInicial,
            fechaSaldoInicial: c.fechaSaldoInicial,
            controlaSaldo: c.controlaSaldo,
          ),
      ],
      [
        for (final m in movimientos)
          MovimientoSaldo(
            monto: m.monto,
            fecha: m.fecha,
            cuentaOrigenId: m.cuentaOrigenId,
            cuentaDestinoId: m.cuentaDestinoId,
          ),
      ],
      hasta: hasta,
    );
  }

  /// Se recalcula cada vez que cambian movimientos o cuentas.
  Stream<Map<String, Dinero>> observarSaldos() =>
      db.cambiosEn({db.movimientos, db.cuentas}).asyncMap((_) => saldos());

  /// «Ajustar al saldo real»: registra un `ajuste` con la diferencia entre el saldo real y el
  /// calculado a la fecha [fecha]. Devuelve el id del ajuste, o `null` si no hacía falta.
  Future<Resultado<String?>> ajustarAlSaldoReal(
    String cuentaId,
    Dinero saldoReal, {
    required Fecha fecha,
    String? nota,
  }) async {
    final cuenta = await RepositorioCuentas(db).porId(cuentaId);
    if (cuenta == null) {
      return const Fallo(ErrorValidacion('no_encontrado', 'La cuenta ya no existe.'));
    }
    if (!cuenta.controlaSaldo) {
      return Fallo(
        ErrorValidacion(
          'sin_saldo',
          '«${cuenta.nombre}» no controla saldo, así que no se puede ajustar.',
        ),
      );
    }
    final calculado = (await saldos(hasta: fecha))[cuentaId]!;
    final diferencia = montoDeAjuste(calculado: calculado, real: saldoReal);
    if (diferencia.esCero) {
      return const Exito(null);
    }
    final texto = nota?.trim();
    return Exito(
      await insertar(
        MovimientosCompanion(
          libroId: Value(cuenta.libroId),
          tipo: const Value(TipoMovimiento.ajuste),
          fecha: Value(fecha),
          monto: Value(diferencia),
          cuentaDestinoId: Value(cuentaId),
          nota: Value(texto == null || texto.isEmpty ? 'Ajuste al saldo real' : texto),
        ),
      ),
    );
  }
}

/// Borra (en suave, con el mismo momento [ms]) los movimientos vigentes de una cuota del
/// préstamo. Con el mismo momento se pueden restaurar juntos.
Future<void> borrarMovimientosDeCuota(AppDatabase db, String cuotaId, int ms) =>
    (db.update(db.movimientos)
          ..where((m) => m.cuotaPrestamoId.equals(cuotaId) & m.eliminadoEn.isNull()))
        .write(MovimientosCompanion(eliminadoEn: Value(ms), actualizadoEn: Value(ms)));
