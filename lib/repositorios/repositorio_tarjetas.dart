import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tasa.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import '../motores/tarjeta.dart';
import 'repositorio_base.dart';
import 'repositorio_catalogos.dart';
import 'repositorio_movimientos.dart';

/// Plazo máximo de un diferido.
const cuotasMaximasDiferido = 60;

/// Una compra diferida con su movimiento (el gasto completo) y sus cuotas.
final class CompraConCuotas {
  const CompraConCuotas(this.compra, this.movimiento, this.cuotas);

  final CompraDiferida compra;
  final Movimiento movimiento;
  final List<CuotaDiferida> cuotas;

  /// Cuotas que ya entraron a un ciclo cerrado.
  int get cobradas => cuotas.where((c) => c.estado == EstadoCuota.pagada).length;

  /// Capital de las cuotas que faltan por cobrar.
  Dinero get capitalPendiente =>
      Dinero.suma(cuotas.where((c) => c.estado == EstadoCuota.pendiente).map((c) => c.capital));
}

/// Una cuota diferida que cae en el ciclo, con su compra.
typedef CuotaDelCiclo = ({CuotaDiferida cuota, CompraConCuotas compra});

/// Estado de cuenta de un ciclo con su detalle para la pantalla.
final class EstadoCuentaDetallado {
  const EstadoCuentaDetallado({
    required this.tarjeta,
    required this.estado,
    required this.consumos,
    required this.cuotas,
    required this.pagos,
  });

  final Cuenta tarjeta;
  final EstadoCuenta estado;

  /// Compras corrientes del ciclo, del más antiguo al más reciente.
  final List<Movimiento> consumos;
  final List<CuotaDelCiclo> cuotas;
  final List<Movimiento> pagos;
}

/// «Paga $X de la tarjeta hasta el dd/mm» (Hito 16): faltan 5 días o menos para el pago del último
/// ciclo cerrado (o ya venció) y queda algo por pagar.
final class AvisoPagoTarjeta {
  const AvisoPagoTarjeta({required this.tarjeta, required this.estado, required this.diasFaltan});

  final Cuenta tarjeta;
  final EstadoCuenta estado;

  /// Negativo si ya venció.
  final int diasFaltan;
}

/// Tarjetas de crédito, compras diferidas y estados de cuenta (5.7, Hito 16).
class RepositorioTarjetas {
  RepositorioTarjetas(this.db, {DateTime Function()? reloj}) : reloj = reloj ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() reloj;

  RepositorioSync<$ComprasDiferidasTable, CompraDiferida> get _compras =>
      RepositorioSync(db, db.comprasDiferidas, reloj: reloj);

  RepositorioSync<$CuotasDiferidasTable, CuotaDiferida> get _cuotas =>
      RepositorioSync(db, db.cuotasDiferidas, reloj: reloj);

  RepositorioMovimientos get _movimientos => RepositorioMovimientos(db, reloj: reloj);

  static bool _esTarjeta(Cuenta? c) =>
      c != null && c.tipo == TipoCuenta.tarjetaCredito && c.diaCorte != null && c.diaPago != null;

  /// Tarjetas de crédito activas: primero las del libro Personal, luego por orden y nombre.
  Future<List<Cuenta>> tarjetas() async {
    final lista = [
      for (final c in await (db.select(
        db.cuentas,
      )..where((c) => c.eliminadoEn.isNull() & c.activa)).get())
        if (_esTarjeta(c)) c,
    ];
    int libro(Cuenta c) => c.libroId == IdsSemilla.libroPersonal ? 0 : 1;
    lista.sort((a, b) {
      final porLibro = libro(a).compareTo(libro(b));
      if (porLibro != 0) {
        return porLibro;
      }
      final porOrden = a.orden.compareTo(b.orden);
      return porOrden != 0 ? porOrden : a.nombre.compareTo(b.nombre);
    });
    return lista;
  }

  Stream<List<Cuenta>> observarTarjetas() => db.cambiosEn({db.cuentas}).asyncMap((_) => tarjetas());

  /// Registra una compra diferida (5.7): el gasto se reconoce completo en la fecha de compra
  /// (cuenta para el presupuesto de ese mes) y se arma su calendario de cuotas desde el ciclo al
  /// que entra la compra. Devuelve el id del movimiento.
  Future<Resultado<String>> registrarCompraDiferida(
    NuevoMovimiento gasto, {
    required int cuotas,
    required Tasa tasaAnual,
  }) async {
    if (gasto.tipo != TipoMovimiento.gasto) {
      return const Fallo(ErrorValidacion('tipo_invalido', 'Solo se difiere un gasto.'));
    }
    if (cuotas < 2 || cuotas > cuotasMaximasDiferido) {
      return const Fallo(
        ErrorValidacion('cuotas_invalidas', 'Difiere en 2 a $cuotasMaximasDiferido cuotas.'),
      );
    }
    final tarjeta = gasto.cuentaOrigenId == null
        ? null
        : await RepositorioCuentas(db).porId(gasto.cuentaOrigenId!);
    if (!_esTarjeta(tarjeta)) {
      return const Fallo(
        ErrorValidacion('no_es_tarjeta', 'Solo se difieren compras con tarjeta de crédito.'),
      );
    }
    if (!tasaAnual.esCero && tarjeta!.libroId != IdsSemilla.libroPersonal) {
      return const Fallo(
        ErrorValidacion(
          'interes_fuera_de_personal',
          'Los diferidos con interés solo se registran en tarjetas del libro Personal (ahí está '
              'la categoría «Intereses de tarjeta»).',
        ),
      );
    }
    return db.transaction(() async {
      final registrado = await _movimientos.registrar(gasto);
      if (registrado case Fallo(:final error)) {
        return Fallo(error);
      }
      final movimientoId = registrado.valorOLanzar;
      final primerCiclo = cicloDeCompra(gasto.fecha, tarjeta!.diaCorte!);
      final compraId = await _compras.insertar(
        ComprasDiferidasCompanion(
          movimientoId: Value(movimientoId),
          cuentaTarjetaId: Value(tarjeta.id),
          numeroCuotas: Value(cuotas),
          tasaAnualPpm: Value(tasaAnual),
          primerCiclo: Value(primerCiclo),
        ),
      );
      await _movimientos.actualizar(
        movimientoId,
        MovimientosCompanion(compraDiferidaId: Value(compraId)),
      );
      for (final c in calendarioDiferido(
        monto: gasto.monto,
        cuotas: cuotas,
        tasaAnual: tasaAnual,
        primerCiclo: primerCiclo,
      )) {
        await _cuotas.insertar(
          CuotasDiferidasCompanion(
            compraDiferidaId: Value(compraId),
            numero: Value(c.numero),
            ciclo: Value(c.ciclo),
            capital: Value(c.capital),
            interes: Value(c.interes),
            estado: const Value(EstadoCuota.pendiente),
          ),
        );
      }
      return Exito(movimientoId);
    });
  }

  /// Cobra las cuotas diferidas cuyo ciclo ya cortó hasta [hoy]: quedan como cobradas y, si llevan
  /// interés, se registra como gasto en «Intereses de tarjeta» con la fecha del corte (5.7). Es
  /// idempotente: se llama al desbloquear. Devuelve cuántas cuotas cobró.
  Future<int> cobrarCuotasVencidas(Fecha hoy) => db.transaction(() async {
    final consulta =
        db.select(db.cuotasDiferidas).join([
          innerJoin(
            db.comprasDiferidas,
            db.comprasDiferidas.id.equalsExp(db.cuotasDiferidas.compraDiferidaId),
          ),
          innerJoin(db.cuentas, db.cuentas.id.equalsExp(db.comprasDiferidas.cuentaTarjetaId)),
        ])..where(
          db.cuotasDiferidas.eliminadoEn.isNull() &
              db.comprasDiferidas.eliminadoEn.isNull() &
              db.cuotasDiferidas.estado.equals(EstadoCuota.pendiente.codigo),
        );
    var cobradas = 0;
    for (final fila in await consulta.get()) {
      final cuota = fila.readTable(db.cuotasDiferidas);
      final compra = fila.readTable(db.comprasDiferidas);
      final tarjeta = fila.readTable(db.cuentas);
      final corte = fechaCorte(cuota.ciclo, tarjeta.diaCorte ?? 31);
      if (corte.esDespuesDe(hoy)) {
        continue;
      }
      if (cuota.interes.esPositivo) {
        await _movimientos.insertar(
          MovimientosCompanion(
            libroId: Value(tarjeta.libroId),
            tipo: const Value(TipoMovimiento.gasto),
            fecha: Value(corte),
            monto: Value(cuota.interes),
            cuentaOrigenId: Value(tarjeta.id),
            categoriaId: Value(IdsSemilla.categoriaInteresesTarjeta),
            nota: Value('Intereses de la cuota ${cuota.numero} de ${compra.numeroCuotas}'),
            compraDiferidaId: Value(compra.id),
          ),
        );
      }
      await _cuotas.actualizar(
        cuota.id,
        const CuotasDiferidasCompanion(estado: Value(EstadoCuota.pagada)),
      );
      cobradas++;
    }
    return cobradas;
  });

  /// Compras diferidas vigentes de la tarjeta, de la más reciente a la más antigua.
  Future<List<CompraConCuotas>> comprasDiferidas(String tarjetaId) async {
    final compras =
        await (_compras.consultarVigentes()
              ..where((c) => c.cuentaTarjetaId.equals(tarjetaId))
              ..orderBy([(c) => OrderingTerm.desc(c.creadoEn)]))
            .get();
    final resultado = <CompraConCuotas>[];
    for (final compra in compras) {
      final movimiento = await _movimientos.porId(compra.movimientoId);
      if (movimiento == null) {
        continue;
      }
      final cuotas =
          await (_cuotas.consultarVigentes()
                ..where((c) => c.compraDiferidaId.equals(compra.id))
                ..orderBy([(c) => OrderingTerm(expression: c.numero)]))
              .get();
      resultado.add(CompraConCuotas(compra, movimiento, cuotas));
    }
    return resultado;
  }

  Stream<List<CompraConCuotas>> observarComprasDiferidas(String tarjetaId) => db
      .cambiosEn({db.comprasDiferidas, db.cuotasDiferidas, db.movimientos})
      .asyncMap((_) => comprasDiferidas(tarjetaId));

  /// Estado de cuenta del [ciclo] (5.7): compras corrientes del ciclo, cuotas diferidas que caen en
  /// él y sus intereses, y los pagos y abonos hechos después del corte y hasta el corte siguiente.
  /// `null` si la cuenta no es una tarjeta de crédito.
  Future<EstadoCuentaDetallado?> estadoDelCiclo(String tarjetaId, Periodo ciclo) async {
    final tarjeta = await RepositorioCuentas(db).porId(tarjetaId);
    if (!_esTarjeta(tarjeta)) {
      return null;
    }
    final corte = tarjeta!.diaCorte!;
    final desde = fechaCorte(ciclo.anterior, corte).sumarDias(1);
    final hasta = fechaCorte(ciclo, corte);
    final consumos =
        await (_movimientos.consultarVigentes()
              ..where(
                (m) =>
                    m.cuentaOrigenId.equals(tarjetaId) &
                    m.compraDiferidaId.isNull() &
                    m.fecha.isBetweenValues(desde.iso, hasta.iso),
              )
              ..orderBy([(m) => OrderingTerm(expression: m.fecha)]))
            .get();
    final pagos =
        await (_movimientos.consultarVigentes()
              ..where(
                (m) =>
                    m.cuentaDestinoId.equals(tarjetaId) &
                    m.tipo.equals(TipoMovimiento.ajuste.codigo).not() &
                    m.fecha.isBetweenValues(
                      hasta.sumarDias(1).iso,
                      fechaCorte(ciclo.siguiente, corte).iso,
                    ),
              )
              ..orderBy([(m) => OrderingTerm(expression: m.fecha)]))
            .get();
    final cuotas = <CuotaDelCiclo>[
      for (final compra in await comprasDiferidas(tarjetaId))
        for (final cuota in compra.cuotas)
          if (cuota.ciclo == ciclo) (cuota: cuota, compra: compra),
    ];
    return EstadoCuentaDetallado(
      tarjeta: tarjeta,
      estado: estadoDeCuenta(
        ciclo: ciclo,
        diaCorte: corte,
        diaPago: tarjeta.diaPago!,
        consumos: [for (final m in consumos) MovimientoTarjeta(m.fecha, m.monto)],
        cuotas: [
          for (final (:cuota, compra: _) in cuotas)
            CuotaCalendario(
              numero: cuota.numero,
              ciclo: cuota.ciclo,
              capital: cuota.capital,
              interes: cuota.interes,
            ),
        ],
        pagos: [for (final m in pagos) MovimientoTarjeta(m.fecha, m.monto)],
      ),
      consumos: consumos,
      cuotas: cuotas,
      pagos: pagos,
    );
  }

  Stream<EstadoCuentaDetallado?> observarEstadoDelCiclo(String tarjetaId, Periodo ciclo) => db
      .cambiosEn({db.movimientos, db.cuentas, db.comprasDiferidas, db.cuotasDiferidas})
      .asyncMap((_) => estadoDelCiclo(tarjetaId, ciclo));

  /// Un aviso por tarjeta cuyo último ciclo cerrado vence en [diasAvisoPagoTarjeta] días o menos
  /// (o ya venció) y todavía tiene algo por pagar.
  Future<List<AvisoPagoTarjeta>> avisosDePago(Fecha hoy) async {
    final avisos = <AvisoPagoTarjeta>[];
    for (final t in await tarjetas()) {
      final detalle = await estadoDelCiclo(t.id, cicloDePago(hoy, t.diaCorte!));
      final estado = detalle!.estado;
      final dias = hoy.diasHasta(estado.pago);
      if (dias <= diasAvisoPagoTarjeta && estado.porPagar.esPositivo) {
        avisos.add(AvisoPagoTarjeta(tarjeta: t, estado: estado, diasFaltan: dias));
      }
    }
    return avisos;
  }

  Stream<List<AvisoPagoTarjeta>> observarAvisosDePago(Fecha Function() hoy) => db
      .cambiosEn({db.movimientos, db.cuentas, db.comprasDiferidas, db.cuotasDiferidas})
      .asyncMap((_) => avisosDePago(hoy()));
}
