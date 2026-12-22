import 'package:drift/drift.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../motores/presupuesto.dart';
import 'repositorio_base.dart';
import 'repositorio_catalogos.dart';
import 'repositorio_movimientos.dart';

/// Aviso tras guardar un gasto, con su color del semáforo (amarillo o rojo).
typedef AvisoPresupuesto = ({String mensaje, Semaforo semaforo});

/// Topes mensuales por categoría de gasto (Hito 9, 5.6).
class RepositorioPresupuestos extends RepositorioSync<$PresupuestosTable, Presupuesto> {
  RepositorioPresupuestos(AppDatabase db, {super.reloj}) : super(db, db.presupuestos);

  /// Historial de topes de las categorías del libro.
  Future<List<TopePresupuesto>> topesDelLibro(String libroId) async {
    final consulta = db.select(db.presupuestos).join([
      innerJoin(db.categorias, db.categorias.id.equalsExp(db.presupuestos.categoriaId)),
    ])..where(db.presupuestos.eliminadoEn.isNull() & db.categorias.libroId.equals(libroId));
    return [
      for (final fila in await consulta.get())
        TopePresupuesto(
          categoriaId: fila.readTable(db.presupuestos).categoriaId,
          desde: fila.readTable(db.presupuestos).desdePeriodo,
          monto: fila.readTable(db.presupuestos).monto,
        ),
    ];
  }

  /// Fija el tope de la categoría desde [desde] en adelante (hasta el próximo cambio). Con $0 se
  /// quita el presupuesto desde ese mes; los meses anteriores conservan su tope.
  Future<Resultado<void>> fijar(String categoriaId, Periodo desde, Dinero monto) async {
    if (monto.esNegativo) {
      return const Fallo(
        ErrorValidacion('monto_invalido', 'El presupuesto no puede ser negativo.'),
      );
    }
    final categoria = await RepositorioCategorias(db).porId(categoriaId);
    if (categoria == null || categoria.tipo != TipoCategoria.gasto) {
      return const Fallo(
        ErrorValidacion('categoria_invalida', 'Solo las categorías de gasto llevan presupuesto.'),
      );
    }
    final existente =
        await (consultarVigentes()
              ..where((p) => p.categoriaId.equals(categoriaId) & p.desdePeriodo.equals(desde.iso)))
            .getSingleOrNull();
    if (existente != null) {
      await actualizar(existente.id, PresupuestosCompanion(monto: Value(monto)));
    } else {
      await insertar(
        PresupuestosCompanion(
          categoriaId: Value(categoriaId),
          desdePeriodo: Value(desde),
          monto: Value(monto),
        ),
      );
    }
    return const Exito(null);
  }

  /// Estado de cada categoría con presupuesto vigente en el mes.
  Future<List<EstadoPresupuesto>> estado(String libroId, Periodo periodo) async {
    final movimientos = await RepositorioMovimientos(db)
        .entreFechas(libroId, periodo.primerDia, periodo.ultimoDia);
    return evaluarPresupuestos(
      topes: await topesDelLibro(libroId),
      periodo: periodo,
      movimientos: [
        for (final m in movimientos)
          GastoPresupuesto(
            tipo: m.tipo,
            fecha: m.fecha,
            monto: m.monto,
            categoriaId: m.categoriaId,
          ),
      ],
    );
  }

  Stream<List<EstadoPresupuesto>> observarEstado(String libroId, Periodo periodo) => db
      .cambiosEn({db.presupuestos, db.movimientos, db.categorias})
      .asyncMap((_) => estado(libroId, periodo));

  /// Aviso tras guardar un gasto en [categoriaId] con fecha [fecha]: «En Gasolina te quedan $X»
  /// o «Gasolina se pasó por $X». `null` si no tiene presupuesto o sigue en verde.
  Future<AvisoPresupuesto?> avisoParaGasto(String categoriaId, Fecha fecha) async {
    final categoria = await RepositorioCategorias(db).porId(categoriaId, incluirEliminados: true);
    if (categoria == null) {
      return null;
    }
    final estados = await estado(categoria.libroId, fecha.periodo);
    final delGasto = estados.where((e) => e.categoriaId == categoriaId).firstOrNull;
    if (delGasto == null) {
      return null;
    }
    final mensaje = avisoPresupuesto(delGasto, categoria.nombre);
    return mensaje == null ? null : (mensaje: mensaje, semaforo: delGasto.semaforo);
  }
}
