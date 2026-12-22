import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../motores/rol_anual.dart';

/// Qué proponer sobre el sueldo del mes (Hito 8). Lo muestra el panel Pendientes.
sealed class EstadoSueldo {
  const EstadoSueldo();
}

/// Ya hay un ingreso «Sueldo» en el mes: no hay nada que proponer.
final class SueldoRegistrado extends EstadoSueldo {
  const SueldoRegistrado();
}

/// Falta el rol del año: no se puede sugerir el monto.
final class FaltaRol extends EstadoSueldo {
  const FaltaRol(this.anio);

  final int anio;
}

/// «Registrar sueldo de (mes)» con el monto sugerido por el rol.
final class SueldoPorRegistrar extends EstadoSueldo {
  const SueldoPorRegistrar(this.periodo, this.sugerido);

  final Periodo periodo;
  final Dinero sugerido;
}

/// Decide qué proponer para [actual]. Antes del mes de arranque no se propone nada (`null`):
/// La persona empieza limpio desde ese mes.
EstadoSueldo? estadoSueldo({
  required Periodo actual,
  required Periodo? mesArranque,
  required bool haySueldo,
  required CalculoRol? calculo,
}) {
  if (mesArranque != null && actual.compareTo(mesArranque) < 0) {
    return null;
  }
  if (haySueldo) {
    return const SueldoRegistrado();
  }
  if (calculo == null) {
    return FaltaRol(actual.anio);
  }
  return SueldoPorRegistrar(actual, calculo.ingresoSugerido);
}

/// Nota del ingreso. Si la persona ajusta el monto real, guarda la diferencia con el sugerido
/// (5.3).
String notaSueldo(Periodo periodo, {required Dinero sugerido, required Dinero real}) {
  final base = 'Sueldo de ${periodo.nombre}';
  final diferencia = real - sugerido;
  if (diferencia.esCero) {
    return base;
  }
  final conSigno = diferencia.esNegativo ? diferencia.formatear() : '+${diferencia.formatear()}';
  return '$base · el rol sugería ${sugerido.formatear()} (diferencia $conSigno)';
}
