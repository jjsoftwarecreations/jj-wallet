// Las restricciones CHECK de Drift referencian la propia columna (`tipo => text().check(tipo…)`);
// Drift reemplaza esos getters en el código generado, así que no hay recursión real.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

import '../../core/tipos.dart';
import 'convertidores.dart';

/// Columnas comunes a todas las tablas de negocio (sección 6), pensadas para sincronizar en la
/// Fase 5: id UUID v7, marcas de tiempo en ms UTC, borrado suave y dispositivo de origen.
mixin ColumnasSync on Table {
  TextColumn get id => text()();
  IntColumn get creadoEn => integer()();
  IntColumn get actualizadoEn => integer()();
  IntColumn get eliminadoEn => integer().nullable()();
  TextColumn get dispositivoId => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('Libro')
class Libros extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  TextColumn get tipo => text()
      .check(soloCodigos(tipo, TipoLibro.values))
      .map(const ConvertidorCodigo(TipoLibro.values))();

  /// Color ARGB para distinguir el libro en la interfaz.
  IntColumn get color => integer()();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

@DataClassName('Persona')
class Personas extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  BoolColumn get esTitular => boolean().withDefault(const Constant(false))();
}

@DataClassName('Cuenta')
class Cuentas extends Table with ColumnasSync {
  TextColumn get libroId => text().references(Libros, #id)();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()
      .check(soloCodigos(tipo, TipoCuenta.values))
      .map(const ConvertidorCodigo(TipoCuenta.values))();
  TextColumn get institucion => text().nullable()();
  IntColumn get saldoInicial =>
      integer().withDefault(const Constant(0)).map(const ConvertidorDinero())();
  TextColumn get fechaSaldoInicial =>
      text().check(formatoFecha(fechaSaldoInicial)).map(const ConvertidorFecha())();

  /// `false` en «Efectivo»: sus gastos se registran, pero no se muestra saldo (5.2).
  BoolColumn get controlaSaldo => boolean().withDefault(const Constant(true))();
  IntColumn get diaCorte => integer().nullable().check(diaCorte.isBetweenValues(1, 31))();
  IntColumn get diaPago => integer().nullable().check(diaPago.isBetweenValues(1, 31))();
  BoolColumn get activa => boolean().withDefault(const Constant(true))();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

@DataClassName('Categoria')
class Categorias extends Table with ColumnasSync {
  TextColumn get libroId => text().references(Libros, #id)();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()
      .check(soloCodigos(tipo, TipoCategoria.values))
      .map(const ConvertidorCodigo(TipoCategoria.values))();

  /// Nombre de un ícono de Material (por ejemplo, `local_gas_station`).
  TextColumn get icono => text().nullable()();
  IntColumn get color => integer().nullable()();
  BoolColumn get activa => boolean().withDefault(const Constant(true))();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

@DataClassName('Perfil')
class Perfiles extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  TextColumn get tipo => text()
      .check(soloCodigos(tipo, TipoPerfil.values))
      .map(const ConvertidorCodigo(TipoPerfil.values))();
  TextColumn get notas => text().nullable()();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
}

@DataClassName('Movimiento')
@TableIndex.sql('CREATE INDEX movimientos_libro_fecha ON movimientos (libro_id, fecha)')
@TableIndex.sql('CREATE INDEX movimientos_categoria_fecha ON movimientos (categoria_id, fecha)')
@TableIndex.sql('CREATE INDEX movimientos_cuenta_origen ON movimientos (cuenta_origen_id)')
@TableIndex.sql('CREATE INDEX movimientos_cuenta_destino ON movimientos (cuenta_destino_id)')
class Movimientos extends Table with ColumnasSync {
  TextColumn get libroId => text().references(Libros, #id)();
  TextColumn get tipo => text()
      .check(soloCodigos(tipo, TipoMovimiento.values))
      .map(const ConvertidorCodigo(TipoMovimiento.values))();
  TextColumn get fecha => text().check(formatoFecha(fecha)).map(const ConvertidorFecha())();

  /// Siempre positivo; el tipo decide la dirección. Solo un `ajuste` puede ser negativo (baja el
  /// saldo de la cuenta).
  IntColumn get monto => integer()
      .check(monto.isBiggerThanValue(0) | tipo.equals(TipoMovimiento.ajuste.codigo))
      .map(const ConvertidorDinero())();
  TextColumn get cuentaOrigenId => text().nullable().references(Cuentas, #id)();
  TextColumn get cuentaDestinoId => text().nullable().references(Cuentas, #id)();
  TextColumn get categoriaId => text().nullable().references(Categorias, #id)();
  TextColumn get perfilId => text().nullable().references(Perfiles, #id)();
  TextColumn get personaId => text().nullable().references(Personas, #id)();
  TextColumn get nota => text().nullable()();
  TextColumn get cuotaPrestamoId => text().nullable().references(CuotasPrestamo, #id)();
  TextColumn get compraDiferidaId => text().nullable().references(ComprasDiferidas, #id)();
  TextColumn get ocurrenciaChecklistId => text().nullable().references(OcurrenciasChecklist, #id)();
}

@DataClassName('Atajo')
class Atajos extends Table with ColumnasSync {
  TextColumn get nombre => text()();

  /// Monto sugerido; `null` si el atajo solo llena categoría y cuenta.
  IntColumn get monto => integer().nullable().map(const ConvertidorDinero())();
  TextColumn get libroId => text().references(Libros, #id)();
  TextColumn get categoriaId => text().references(Categorias, #id)();
  TextColumn get cuentaId => text().nullable().references(Cuentas, #id)();
  TextColumn get perfilId => text().nullable().references(Perfiles, #id)();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

@DataClassName('RolAnual')
@TableIndex.sql(
  'CREATE UNIQUE INDEX roles_anuales_anio ON roles_anuales (anio) WHERE eliminado_en IS NULL',
)
class RolesAnuales extends Table with ColumnasSync {
  IntColumn get anio => integer()();
  IntColumn get haber => integer().map(const ConvertidorDinero())();

  /// Salario básico unificado que usa el rol de ese año.
  IntColumn get sbu => integer().map(const ConvertidorDinero())();
}

@DataClassName('RolConcepto')
class RolConceptos extends Table with ColumnasSync {
  TextColumn get rolId => text().references(RolesAnuales, #id)();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()
      .check(soloCodigos(tipo, TipoConceptoRol.values))
      .map(const ConvertidorCodigo(TipoConceptoRol.values))();
  TextColumn get baseCalculo => text()
      .check(soloCodigos(baseCalculo, BaseCalculoRol.values))
      .map(const ConvertidorCodigo(BaseCalculoRol.values))();

  /// Centavos si la base es `fijo`; ppm si es `porcentaje_haber`; sin uso en las divisiones.
  IntColumn get valor => integer().withDefault(const Constant(0))();
  BoolColumn get descontadoEnRol => boolean().withDefault(const Constant(true))();
  IntColumn get orden => integer().withDefault(const Constant(0))();
}

@DataClassName('PagoRecurrente')
class PagosRecurrentes extends Table with ColumnasSync {
  TextColumn get libroId => text().references(Libros, #id)();
  TextColumn get nombre => text()();
  IntColumn get monto => integer().map(const ConvertidorDinero())();
  TextColumn get cuentaOrigenId => text().nullable().references(Cuentas, #id)();
  TextColumn get categoriaId => text().nullable().references(Categorias, #id)();
  TextColumn get cuentaDestinoId => text().nullable().references(Cuentas, #id)();
  TextColumn get metaAhorroId => text().nullable().references(MetasAhorro, #id)();
  IntColumn get diaSugerido => integer().nullable().check(diaSugerido.isBetweenValues(1, 31))();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
}

@DataClassName('OcurrenciaChecklist')
@TableIndex.sql('CREATE INDEX ocurrencias_checklist_periodo ON ocurrencias_checklist (periodo)')
@TableIndex.sql(
  'CREATE UNIQUE INDEX ocurrencias_checklist_unica ON ocurrencias_checklist '
  '(pago_recurrente_id, periodo) WHERE eliminado_en IS NULL',
)
class OcurrenciasChecklist extends Table with ColumnasSync {
  TextColumn get pagoRecurrenteId => text().references(PagosRecurrentes, #id)();
  TextColumn get periodo => text().check(formatoPeriodo(periodo)).map(const ConvertidorPeriodo())();
  TextColumn get estado => text()
      .check(soloCodigos(estado, EstadoOcurrencia.values))
      .map(const ConvertidorCodigo(EstadoOcurrencia.values))();
  TextColumn get movimientoId => text().nullable().references(Movimientos, #id)();
}

@DataClassName('Presupuesto')
class Presupuestos extends Table with ColumnasSync {
  TextColumn get categoriaId => text().references(Categorias, #id)();

  /// Vigente desde este mes hasta que otro presupuesto de la misma categoría lo reemplace.
  TextColumn get desdePeriodo =>
      text().check(formatoPeriodo(desdePeriodo)).map(const ConvertidorPeriodo())();
  IntColumn get monto =>
      integer().check(monto.isBiggerOrEqualValue(0)).map(const ConvertidorDinero())();
}

@DataClassName('MetaAhorro')
class MetasAhorro extends Table with ColumnasSync {
  TextColumn get nombre => text()();
  TextColumn get cuentaId => text().references(Cuentas, #id)();
  IntColumn get objetivo => integer().nullable().map(const ConvertidorDinero())();
  IntColumn get aporteMensual =>
      integer().withDefault(const Constant(0)).map(const ConvertidorDinero())();
  BoolColumn get activa => boolean().withDefault(const Constant(true))();
}

@DataClassName('Prestamo')
class Prestamos extends Table with ColumnasSync {
  TextColumn get libroId => text().references(Libros, #id)();
  TextColumn get nombre => text()();
  TextColumn get entidad => text()();
  IntColumn get monto =>
      integer().check(monto.isBiggerThanValue(0)).map(const ConvertidorDinero())();
  IntColumn get tasaAnualPpm =>
      integer().check(tasaAnualPpm.isBiggerOrEqualValue(0)).map(const ConvertidorTasa())();
  IntColumn get plazoMeses => integer().check(plazoMeses.isBiggerThanValue(0))();
  TextColumn get fechaDesembolso =>
      text().check(formatoFecha(fechaDesembolso)).map(const ConvertidorFecha())();
  TextColumn get fechaPrimeraCuota =>
      text().check(formatoFecha(fechaPrimeraCuota)).map(const ConvertidorFecha())();
  TextColumn get convencion => text()
      .check(soloCodigos(convencion, ConvencionInteres.values))
      .map(const ConvertidorCodigo(ConvencionInteres.values))();
  TextColumn get fuenteTabla => text()
      .check(soloCodigos(fuenteTabla, FuenteTabla.values))
      .map(const ConvertidorCodigo(FuenteTabla.values))();
  TextColumn get cuentaPagoId => text().references(Cuentas, #id)();

  /// Cuenta personal de la que el banco debita la cuota (Hito 19, esquema v2). Con ella, pagar una
  /// cuota registra también el aporte del titular a [cuentaPagoId]. `null`: sale de [cuentaPagoId].
  TextColumn get cuentaDebitoId => text().nullable().references(Cuentas, #id)();

  /// Fecha tope: día del mes en que se debita la cuota (Hito 19, esquema v2). `null`: el día de
  /// vencimiento de cada cuota en la tabla.
  IntColumn get diaDebito => integer().nullable().check(diaDebito.isBetweenValues(1, 31))();
}

@DataClassName('CuotaPrestamo')
@TableIndex.sql(
  'CREATE UNIQUE INDEX cuotas_prestamo_numero ON cuotas_prestamo (prestamo_id, numero) '
  'WHERE eliminado_en IS NULL',
)
class CuotasPrestamo extends Table with ColumnasSync {
  TextColumn get prestamoId => text().references(Prestamos, #id)();
  IntColumn get numero => integer().check(numero.isBiggerThanValue(0))();
  TextColumn get fechaVencimiento =>
      text().check(formatoFecha(fechaVencimiento)).map(const ConvertidorFecha())();
  IntColumn get capital => integer().map(const ConvertidorDinero())();
  IntColumn get interes => integer().map(const ConvertidorDinero())();
  IntColumn get seguros =>
      integer().withDefault(const Constant(0)).map(const ConvertidorDinero())();
  IntColumn get total => integer().map(const ConvertidorDinero())();
  IntColumn get saldoDespues => integer().map(const ConvertidorDinero())();
  TextColumn get estado => text()
      .check(soloCodigos(estado, EstadoCuota.values))
      .map(const ConvertidorCodigo(EstadoCuota.values))();
}

@DataClassName('CompraDiferida')
class ComprasDiferidas extends Table with ColumnasSync {
  TextColumn get movimientoId => text().references(Movimientos, #id)();
  TextColumn get cuentaTarjetaId => text().references(Cuentas, #id)();
  IntColumn get numeroCuotas => integer().check(numeroCuotas.isBiggerThanValue(0))();
  IntColumn get tasaAnualPpm => integer()
      .withDefault(const Constant(0))
      .check(tasaAnualPpm.isBiggerOrEqualValue(0))
      .map(const ConvertidorTasa())();

  /// Ciclo de la tarjeta (mes de su fecha de corte) en que cae la primera cuota.
  TextColumn get primerCiclo =>
      text().check(formatoPeriodo(primerCiclo)).map(const ConvertidorPeriodo())();
}

@DataClassName('CuotaDiferida')
class CuotasDiferidas extends Table with ColumnasSync {
  TextColumn get compraDiferidaId => text().references(ComprasDiferidas, #id)();
  IntColumn get numero => integer().check(numero.isBiggerThanValue(0))();
  TextColumn get ciclo => text().check(formatoPeriodo(ciclo)).map(const ConvertidorPeriodo())();
  IntColumn get capital => integer().map(const ConvertidorDinero())();
  IntColumn get interes =>
      integer().withDefault(const Constant(0)).map(const ConvertidorDinero())();
  TextColumn get estado => text()
      .check(soloCodigos(estado, EstadoCuota.values))
      .map(const ConvertidorCodigo(EstadoCuota.values))();
}

/// Configuración clave-valor (dispositivo, tiempo de bloqueo, formato, último respaldo…).
/// No es una tabla de negocio: no lleva columnas de sincronización.
@DataClassName('Ajuste')
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column<Object>> get primaryKey => {clave};
}

/// Bitácora de cambios llenada por triggers SQL (insert, update y borrado suave).
@DataClassName('RegistroCambio')
class RegistroCambios extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Nombre de la tabla en SQL (`movimientos`, `cuentas`…).
  TextColumn get tabla => text()();
  TextColumn get registroId => text()();

  /// `insert`, `update` o `delete` (borrado suave).
  TextColumn get operacion => text().check(operacion.isIn(const ['insert', 'update', 'delete']))();

  /// `actualizado_en` de la fila en ese cambio (ms UTC).
  IntColumn get momento => integer()();
}
