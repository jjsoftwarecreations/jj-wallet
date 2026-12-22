import 'package:drift/drift.dart';

import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/tasa.dart';
import '../../core/tipos.dart';

/// Montos: `INTEGER` en centavos ↔ [Dinero].
class ConvertidorDinero extends TypeConverter<Dinero, int> {
  const ConvertidorDinero();

  @override
  Dinero fromSql(int fromDb) => Dinero.centavos(fromDb);

  @override
  int toSql(Dinero value) => value.centavos;
}

/// Tasas: `INTEGER` en ppm ↔ [Tasa].
class ConvertidorTasa extends TypeConverter<Tasa, int> {
  const ConvertidorTasa();

  @override
  Tasa fromSql(int fromDb) => Tasa.ppm(fromDb);

  @override
  int toSql(Tasa value) => value.ppm;
}

/// Días: `TEXT 'AAAA-MM-DD'` ↔ [Fecha].
class ConvertidorFecha extends TypeConverter<Fecha, String> {
  const ConvertidorFecha();

  @override
  Fecha fromSql(String fromDb) => Fecha.parsear(fromDb).valorOLanzar;

  @override
  String toSql(Fecha value) => value.iso;
}

/// Meses: `TEXT 'AAAA-MM'` ↔ [Periodo].
class ConvertidorPeriodo extends TypeConverter<Periodo, String> {
  const ConvertidorPeriodo();

  @override
  Periodo fromSql(String fromDb) => Periodo.parsear(fromDb).valorOLanzar;

  @override
  String toSql(Periodo value) => value.iso;
}

/// Enumeraciones del dominio: `TEXT` con el código de la sección 6 ↔ el valor en Dart.
class ConvertidorCodigo<T extends ConCodigo> extends TypeConverter<T, String> {
  const ConvertidorCodigo(this.valores);

  final List<T> valores;

  @override
  T fromSql(String fromDb) => porCodigo(valores, fromDb);

  @override
  String toSql(T value) => value.codigo;
}

/// Condición SQL `columna IN (códigos…)` para restringir una enumeración con `CHECK`.
Expression<bool> soloCodigos(Expression<String> columna, List<ConCodigo> valores) =>
    columna.isIn([for (final v in valores) v.codigo]);

/// Formato de fecha `AAAA-MM-DD` para `CHECK`.
Expression<bool> formatoFecha(Expression<String> columna) =>
    columna.like('____-__-__') & columna.length.equals(10);

/// Formato de periodo `AAAA-MM` para `CHECK`.
Expression<bool> formatoPeriodo(Expression<String> columna) =>
    columna.like('____-__') & columna.length.equals(7);
