import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import '../motores/amortizacion_alemana.dart';
import '../motores/cobertura_cuota.dart';
import 'repositorio_base.dart';
import 'repositorio_catalogos.dart';
import 'repositorio_movimientos.dart';

/// Datos de un préstamo nuevo.
final class NuevoPrestamo {
  const NuevoPrestamo({
    required this.nombre,
    required this.entidad,
    required this.datos,
    required this.cuentaPagoId,
    this.cuentaDebitoId,
    this.diaDebito,
  });

  final String nombre;

  /// El banco o cooperativa.
  final String entidad;
  final DatosPrestamo datos;

  /// Cuenta del negocio desde la que se pagan las cuotas.
  final String cuentaPagoId;

  /// Cuenta personal de la que el banco debita la cuota (Hito 19); `null` si sale de
  /// [cuentaPagoId].
  final String? cuentaDebitoId;

  /// Fecha tope: día del mes en que se debita (1 a 31); `null` = el vencimiento de la tabla.
  final int? diaDebito;
}

/// Fecha tope de una cuota (Hito 19): el día de débito del préstamo en el mes de su vencimiento
/// (si ese mes es más corto, su último día). Sin día de débito, el vencimiento de la tabla.
Fecha fechaTope(Prestamo p, CuotaPrestamo c) =>
    p.diaDebito == null ? c.fechaVencimiento : c.fechaVencimiento.periodo.dia(p.diaDebito!);

/// Un préstamo con su tabla, en orden, y las cuotas pagadas con movimientos en JJ Wallet.
final class PrestamoCompleto {
  const PrestamoCompleto(this.prestamo, this.cuotas, {required this.conMovimientos});

  final Prestamo prestamo;
  final List<CuotaPrestamo> cuotas;

  /// Ids de las cuotas pagadas en la app. Una cuota pagada que no está aquí se pagó antes de
  /// usar JJ Wallet (ya está en el saldo inicial de la cuenta).
  final Set<String> conMovimientos;

  List<Cuota> get tabla => [for (final c in cuotas) cuotaDeTabla(c)];

  EstadoPrestamo get estado => EstadoPrestamo.de(tabla, {
    for (final c in cuotas)
      if (c.estado == EstadoCuota.pagada) c.numero,
  });

  /// La que se puede pagar ahora (la primera pendiente).
  CuotaPrestamo? get proximaPorPagar =>
      cuotas.where((c) => c.estado == EstadoCuota.pendiente).firstOrNull;

  /// La que se puede deshacer (la última pagada).
  CuotaPrestamo? get ultimaPagada => cuotas.where((c) => c.estado == EstadoCuota.pagada).lastOrNull;
}

/// La fila de la base como cuota del motor.
Cuota cuotaDeTabla(CuotaPrestamo c) => Cuota(
  numero: c.numero,
  fechaVencimiento: c.fechaVencimiento,
  capital: c.capital,
  interes: c.interes,
  seguros: c.seguros,
  saldoDespues: c.saldoDespues,
);

/// Cuotas del préstamo (Hito 13). Solo las usa [RepositorioPrestamos].
class RepositorioCuotas extends RepositorioSync<$CuotasPrestamoTable, CuotaPrestamo> {
  RepositorioCuotas(AppDatabase db, {super.reloj}) : super(db, db.cuotasPrestamo);

  Future<List<CuotaPrestamo>> delPrestamo(String prestamoId) =>
      (consultarVigentes()
            ..where((c) => c.prestamoId.equals(prestamoId))
            ..orderBy([(c) => OrderingTerm(expression: c.numero)]))
          .get();

  Future<void> insertarTabla(String prestamoId, Iterable<Cuota> tabla, {int pagadas = 0}) async {
    for (final c in tabla) {
      await insertar(
        CuotasPrestamoCompanion(
          prestamoId: Value(prestamoId),
          numero: Value(c.numero),
          fechaVencimiento: Value(c.fechaVencimiento),
          capital: Value(c.capital),
          interes: Value(c.interes),
          seguros: Value(c.seguros),
          total: Value(c.total),
          saldoDespues: Value(c.saldoDespues),
          estado: Value(c.numero <= pagadas ? EstadoCuota.pagada : EstadoCuota.pendiente),
        ),
      );
    }
  }
}

const _noEncontrado = ErrorValidacion('no_encontrado', 'El préstamo o la cuota ya no existe.');

/// Préstamos del negocio (5.4, Hito 13): se crean con su tabla (calculada o del banco) y cada
/// cuota se paga con dos movimientos enlazados a ella.
class RepositorioPrestamos extends RepositorioSync<$PrestamosTable, Prestamo> {
  RepositorioPrestamos(AppDatabase db, {super.reloj}) : super(db, db.prestamos);

  RepositorioCuotas get _cuotas =>
      RepositorioCuotas(db, reloj: () => DateTime.fromMillisecondsSinceEpoch(ahoraMs, isUtc: true));

  SimpleSelectStatement<$PrestamosTable, Prestamo> _todos() =>
      consultarVigentes()..orderBy([(p) => OrderingTerm(expression: p.creadoEn)]);

  Future<List<Prestamo>> todos() => _todos().get();

  Stream<List<Prestamo>> observarTodos() => _todos().watch();

  /// Crea el préstamo y guarda su [tabla]. Las primeras [cuotasYaPagadas] quedan pagadas sin
  /// movimientos: se pagaron antes de usar JJ Wallet y ya están en el saldo de la cuenta.
  Future<Resultado<String>> crear(
    NuevoPrestamo p, {
    required List<Cuota> tabla,
    FuenteTabla fuente = FuenteTabla.calculada,
    int cuotasYaPagadas = 0,
  }) async {
    final error =
        _validarTabla(tabla) ??
        await _validarDatos(p) ??
        (cuotasYaPagadas < 0 || cuotasYaPagadas > tabla.length
            ? ErrorValidacion(
                'pagadas_invalidas',
                'Las cuotas ya pagadas deben estar entre 0 y ${tabla.length}.',
              )
            : null);
    if (error != null) {
      return Fallo(error);
    }
    final cuenta = await RepositorioCuentas(db).porId(p.cuentaPagoId);
    return Exito(
      await db.transaction(() async {
        final id = await insertar(
          PrestamosCompanion(
            libroId: Value(cuenta!.libroId),
            nombre: Value(p.nombre.trim()),
            entidad: Value(p.entidad.trim()),
            monto: Value(p.datos.monto),
            tasaAnualPpm: Value(p.datos.tasaAnual),
            plazoMeses: Value(tabla.length),
            fechaDesembolso: Value(p.datos.fechaDesembolso),
            fechaPrimeraCuota: Value(tabla.first.fechaVencimiento),
            convencion: Value(p.datos.convencion),
            fuenteTabla: Value(fuente),
            cuentaPagoId: Value(p.cuentaPagoId),
            cuentaDebitoId: Value(p.cuentaDebitoId),
            diaDebito: Value(p.diaDebito),
          ),
        );
        await _cuotas.insertarTabla(id, tabla, pagadas: cuotasYaPagadas);
        return id;
      }),
    );
  }

  Future<ErrorValidacion?> _validarDatos(NuevoPrestamo p) async {
    if (p.nombre.trim().isEmpty) {
      return const ErrorValidacion('nombre_vacio', 'Ponle un nombre al préstamo.');
    }
    if (p.entidad.trim().isEmpty) {
      return const ErrorValidacion('entidad_vacia', 'Escribe el banco o la cooperativa.');
    }
    if (!p.datos.monto.esPositivo) {
      return const ErrorValidacion('monto_invalido', 'El monto debe ser mayor que cero.');
    }
    final cuenta = await RepositorioCuentas(db).porId(p.cuentaPagoId);
    if (cuenta == null ||
        !cuenta.activa ||
        !cuenta.controlaSaldo ||
        cuenta.libroId != IdsSemilla.libroNegocio) {
      return const ErrorValidacion(
        'cuenta_invalida',
        'Elige una cuenta activa de Casa Mirador para pagar las cuotas.',
      );
    }
    return _validarDebito(p.cuentaDebitoId, p.diaDebito);
  }

  /// La cuenta de débito es una cuenta personal que lleva saldo (banco o ahorro) y la fecha tope,
  /// un día del mes.
  Future<ErrorValidacion?> _validarDebito(String? cuentaDebitoId, int? diaDebito) async {
    if (diaDebito != null && (diaDebito < 1 || diaDebito > 31)) {
      return const ErrorValidacion('dia_invalido', 'La fecha tope es un día del mes, del 1 al 31.');
    }
    if (cuentaDebitoId == null) {
      return null;
    }
    final cuenta = await RepositorioCuentas(db).porId(cuentaDebitoId);
    if (cuenta == null ||
        !cuenta.activa ||
        !cuenta.controlaSaldo ||
        cuenta.libroId != IdsSemilla.libroPersonal ||
        cuenta.tipo == TipoCuenta.tarjetaCredito) {
      return const ErrorValidacion(
        'cuenta_debito_invalida',
        'La cuenta de la que se debita debe ser una cuenta bancaria o de ahorro activa del libro '
            'Personal.',
      );
    }
    return null;
  }

  /// Cambia de qué cuenta personal se debita la cuota y la fecha tope (Hito 19). `null` en ambos:
  /// se paga desde la cuenta del negocio, el día de vencimiento de la tabla.
  Future<Resultado<void>> fijarDebito(
    String prestamoId, {
    String? cuentaDebitoId,
    int? diaDebito,
  }) async {
    if (await porId(prestamoId) == null) {
      return const Fallo(_noEncontrado);
    }
    if (await _validarDebito(cuentaDebitoId, diaDebito) case final error?) {
      return Fallo(error);
    }
    await actualizar(
      prestamoId,
      PrestamosCompanion(cuentaDebitoId: Value(cuentaDebitoId), diaDebito: Value(diaDebito)),
    );
    return const Exito(null);
  }

  /// La tabla debe tener cuotas numeradas 1, 2, 3… con montos no negativos.
  static ErrorValidacion? _validarTabla(List<Cuota> tabla) {
    if (tabla.isEmpty) {
      return const ErrorValidacion('tabla_vacia', 'La tabla no tiene cuotas.');
    }
    for (final (i, c) in tabla.indexed) {
      if (c.numero != i + 1) {
        return ErrorValidacion(
          'numeracion_invalida',
          'Las cuotas deben ir numeradas 1, 2, 3…: la ${i + 1} llegó como ${c.numero}.',
        );
      }
      if (c.capital.esNegativo || c.interes.esNegativo || c.seguros.esNegativo) {
        return ErrorValidacion('monto_negativo', 'La cuota ${c.numero} tiene un monto negativo.');
      }
    }
    return null;
  }

  Future<PrestamoCompleto?> completo(String id) async {
    final prestamo = await porId(id);
    if (prestamo == null) {
      return null;
    }
    final cuotas = await _cuotas.delPrestamo(id);
    final conMovimientos =
        await (db.selectOnly(db.movimientos, distinct: true)
              ..addColumns([db.movimientos.cuotaPrestamoId])
              ..where(
                db.movimientos.eliminadoEn.isNull() &
                    db.movimientos.cuotaPrestamoId.isIn([for (final c in cuotas) c.id]),
              ))
            .map((f) => f.read(db.movimientos.cuotaPrestamoId)!)
            .get();
    return PrestamoCompleto(prestamo, cuotas, conMovimientos: conMovimientos.toSet());
  }

  Stream<PrestamoCompleto?> observarCompleto(String id) =>
      db.cambiosEn({db.prestamos, db.cuotasPrestamo, db.movimientos}).asyncMap((_) => completo(id));

  /// Paga la cuota con dos movimientos del libro del préstamo, enlazados a ella (5.4): un gasto por
  /// interés + seguros en «Intereses y seguros del préstamo» y un pago de capital. Los dos salen de
  /// la cuenta de pago. Si interés + seguros es cero, solo se registra el capital. Las cuotas se
  /// pagan en orden. Si el banco la debita de una cuenta personal (Hito 19), antes se registra el
  /// aporte del titular por la cuota completa, de esa cuenta a la cuenta de pago: así el dinero
  /// sale de la cuenta personal y el negocio muestra el aporte, el gasto y el capital.
  Future<Resultado<void>> pagarCuota(
    String cuotaId, {
    required Fecha fecha,
  }) => db.transaction(() async {
    final cuota = await _cuotas.porId(cuotaId);
    final datos = cuota == null ? null : await completo(cuota.prestamoId);
    if (cuota == null || datos == null) {
      return const Fallo(_noEncontrado);
    }
    if (cuota.estado == EstadoCuota.pagada) {
      return Fallo(ErrorValidacion('ya_pagada', 'La cuota ${cuota.numero} ya está pagada.'));
    }
    final siguiente = datos.proximaPorPagar!;
    if (siguiente.id != cuota.id) {
      return Fallo(
        ErrorValidacion(
          'orden',
          'Las cuotas se pagan en orden: paga primero la ${siguiente.numero}.',
        ),
      );
    }
    final prestamo = datos.prestamo;
    final cuenta = await RepositorioCuentas(db).porId(prestamo.cuentaPagoId);
    if (cuenta == null || !cuenta.activa) {
      return const Fallo(
        ErrorValidacion('cuenta_invalida', 'La cuenta de pago del préstamo ya no está activa.'),
      );
    }
    final movimientos = RepositorioMovimientos(db);
    if (prestamo.cuentaDebitoId case final debito?) {
      final cuentaDebito = await RepositorioCuentas(db).porId(debito);
      if (cuentaDebito == null || !cuentaDebito.activa) {
        return const Fallo(
          ErrorValidacion(
            'cuenta_invalida',
            'La cuenta de la que se debita el préstamo ya no está activa.',
          ),
        );
      }
      if (cuota.total.esPositivo) {
        await movimientos.insertar(
          MovimientosCompanion(
            libroId: Value(prestamo.libroId),
            tipo: const Value(TipoMovimiento.aporte),
            fecha: Value(fecha),
            monto: Value(cuota.total),
            cuentaOrigenId: Value(debito),
            cuentaDestinoId: Value(prestamo.cuentaPagoId),
            personaId: Value(IdsSemilla.personaTitular),
            nota: Value(
              'Cuota ${cuota.numero} de ${prestamo.nombre}: débito desde ${cuentaDebito.nombre}',
            ),
            cuotaPrestamoId: Value(cuota.id),
          ),
        );
      }
    }
    final interesYSeguros = cuota.interes + cuota.seguros;
    MovimientosCompanion movimiento(TipoMovimiento tipo, Dinero monto, String que) =>
        MovimientosCompanion(
          libroId: Value(prestamo.libroId),
          tipo: Value(tipo),
          fecha: Value(fecha),
          monto: Value(monto),
          cuentaOrigenId: Value(prestamo.cuentaPagoId),
          categoriaId: Value(
            tipo == TipoMovimiento.gasto ? IdsSemilla.categoriaInteresesPrestamo : null,
          ),
          nota: Value('Cuota ${cuota.numero} de ${prestamo.nombre}: $que'),
          cuotaPrestamoId: Value(cuota.id),
        );
    if (interesYSeguros.esPositivo) {
      await movimientos.insertar(
        movimiento(TipoMovimiento.gasto, interesYSeguros, 'interés y seguros'),
      );
    }
    if (cuota.capital.esPositivo) {
      await movimientos.insertar(movimiento(TipoMovimiento.pagoCapital, cuota.capital, 'capital'));
    }
    await _cuotas.actualizar(
      cuota.id,
      const CuotasPrestamoCompanion(estado: Value(EstadoCuota.pagada)),
    );
    return const Exito(null);
  });

  /// Deshace el pago de la última cuota pagada: sus movimientos se borran (borrado suave) y la
  /// cuota vuelve a pendiente. Una cuota pagada antes de JJ Wallet (sin movimientos) solo vuelve
  /// a pendiente.
  Future<Resultado<void>> deshacerPago(String cuotaId) => db.transaction(() async {
    final cuota = await _cuotas.porId(cuotaId);
    final datos = cuota == null ? null : await completo(cuota.prestamoId);
    if (cuota == null || datos == null) {
      return const Fallo(_noEncontrado);
    }
    if (cuota.estado == EstadoCuota.pendiente) {
      return Fallo(ErrorValidacion('no_pagada', 'La cuota ${cuota.numero} no está pagada.'));
    }
    final ultima = datos.ultimaPagada!;
    if (ultima.id != cuota.id) {
      return Fallo(
        ErrorValidacion(
          'orden',
          'Los pagos se deshacen del último al primero: deshaz primero la cuota ${ultima.numero}.',
        ),
      );
    }
    await borrarMovimientosDeCuota(db, cuota.id, ahoraMs);
    await _cuotas.actualizar(
      cuota.id,
      const CuotasPrestamoCompanion(estado: Value(EstadoCuota.pendiente)),
    );
    return const Exito(null);
  });

  /// Cambia las cuotas pendientes por las de [nueva] (por ejemplo, la tabla del banco). Las
  /// pagadas no se tocan: de [nueva] solo se toman las cuotas posteriores a la última pagada.
  Future<Resultado<void>> reemplazarTabla(String prestamoId, List<Cuota> nueva) =>
      db.transaction(() async {
        final datos = await completo(prestamoId);
        if (datos == null) {
          return const Fallo(_noEncontrado);
        }
        if (_validarTabla(nueva) case final error?) {
          return Fallo(error);
        }
        final pagadas = datos.ultimaPagada?.numero ?? 0;
        if (nueva.length <= pagadas) {
          return Fallo(
            ErrorValidacion(
              'sin_pendientes',
              'La tabla nueva tiene ${nueva.length} cuotas y ya hay $pagadas pagadas.',
            ),
          );
        }
        for (final c in datos.cuotas.where((c) => c.estado == EstadoCuota.pendiente)) {
          await _cuotas.eliminar(c.id);
        }
        await _cuotas.insertarTabla(prestamoId, nueva.where((c) => c.numero > pagadas));
        await actualizar(
          prestamoId,
          PrestamosCompanion(
            plazoMeses: Value(nueva.length),
            fuenteTabla: const Value(FuenteTabla.importada),
          ),
        );
        return const Exito(null);
      });

  /// Solo si ninguna cuota se pagó en JJ Wallet (así no quedan movimientos huérfanos).
  Future<Resultado<void>> eliminarPrestamo(String id) => db.transaction(() async {
    final datos = await completo(id);
    if (datos == null) {
      return const Fallo(_noEncontrado);
    }
    if (datos.conMovimientos.isNotEmpty) {
      return const Fallo(
        ErrorValidacion(
          'con_pagos',
          'Hay cuotas pagadas en JJ Wallet: deshaz esos pagos antes de eliminar el préstamo.',
        ),
      );
    }
    for (final c in datos.cuotas) {
      await _cuotas.eliminar(c.id);
    }
    await eliminar(id);
    return const Exito(null);
  });

  /// Un aviso por cada préstamo cuya próxima cuota necesita un aporte: se mira la cuenta de la que
  /// sale el dinero (la de débito, si la hay) contra la fecha tope.
  Future<List<AvisoCobertura>> coberturas(Fecha hoy) async {
    final saldos = await RepositorioMovimientos(db).saldos();
    final avisos = <AvisoCobertura>[];
    for (final p in await todos()) {
      final proxima = (await completo(p.id))?.proximaPorPagar;
      if (proxima == null) {
        continue;
      }
      final cobertura = coberturaCuota(
        hoy: hoy,
        vencimiento: fechaTope(p, proxima),
        totalCuota: proxima.total,
        saldoCuenta: saldos[p.cuentaDebitoId ?? p.cuentaPagoId] ?? Dinero.cero,
      );
      if (cobertura != null && cobertura.necesitaAporte) {
        avisos.add(AvisoCobertura(prestamo: p, cuota: proxima, cobertura: cobertura));
      }
    }
    return avisos;
  }

  Stream<List<AvisoCobertura>> observarCoberturas(Fecha Function() hoy) => db
      .cambiosEn({db.prestamos, db.cuotasPrestamo, db.movimientos, db.cuentas})
      .asyncMap((_) => coberturas(hoy()));

  /// La próxima cuota de cada préstamo cuya fecha tope ya llegó y que aún no se registró (Hito 19):
  /// el Inicio pregunta si ya se debitó.
  Future<List<AvisoDebito>> debitosPorConfirmar(Fecha hoy) async {
    final avisos = <AvisoDebito>[];
    for (final p in await todos()) {
      final proxima = (await completo(p.id))?.proximaPorPagar;
      if (proxima == null) {
        continue;
      }
      final tope = fechaTope(p, proxima);
      if (!tope.esDespuesDe(hoy)) {
        avisos.add(AvisoDebito(prestamo: p, cuota: proxima, fechaTope: tope));
      }
    }
    return avisos;
  }

  Stream<List<AvisoDebito>> observarDebitos(Fecha Function() hoy) => db
      .cambiosEn({db.prestamos, db.cuotasPrestamo, db.movimientos})
      .asyncMap((_) => debitosPorConfirmar(hoy()));
}

/// «¿Ya te debitaron la cuota N?» (Hito 19): llegó la fecha tope de la próxima cuota y no se ha
/// registrado su pago.
final class AvisoDebito {
  const AvisoDebito({required this.prestamo, required this.cuota, required this.fechaTope});

  final Prestamo prestamo;
  final CuotaPrestamo cuota;
  final Fecha fechaTope;

  /// Fecha del pago al confirmar [hoy]: el vencimiento de la tabla (el día en que el banco
  /// debita), salvo que aún no llegue; entonces, hoy.
  Fecha fechaDePago(Fecha hoy) =>
      cuota.fechaVencimiento.esDespuesDe(hoy) ? hoy : cuota.fechaVencimiento;
}

/// «Aporta $X al negocio» (5.5): la próxima cuota de un préstamo vence en 3 días o menos y el saldo
/// de su cuenta de pago no alcanza.
final class AvisoCobertura {
  const AvisoCobertura({required this.prestamo, required this.cuota, required this.cobertura});

  final Prestamo prestamo;
  final CuotaPrestamo cuota;
  final CoberturaCuota cobertura;
}
