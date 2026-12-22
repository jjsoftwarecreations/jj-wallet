import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../core/fechas.dart';
import '../../datos/respaldo.dart';
import '../../repositorios/repositorio_checklist.dart';
import '../../repositorios/repositorio_prestamos.dart';
import '../../repositorios/repositorio_tarjetas.dart';
import '../respaldo/acciones_respaldo.dart';
import '../rol/sueldo_del_mes.dart';

/// Algo que la persona tiene que hacer. El panel Pendientes (Hito 11) los muestra en este orden:
/// confirmar el débito de una cuota, aporte para la cuota del préstamo, pago de la tarjeta, sueldo,
/// pagos del mes y respaldo.
sealed class Pendiente {
  const Pendiente();
}

/// «¿Ya te debitaron la cuota N?» (Hito 19): llegó la fecha tope y el pago no se ha registrado.
final class ConfirmarDebito extends Pendiente {
  const ConfirmarDebito(this.aviso);

  final AvisoDebito aviso;
}

/// «Aporta $X al negocio» (5.5, Hito 14): la próxima cuota vence en 3 días o menos y la cuenta no
/// alcanza.
final class AportarAlNegocio extends Pendiente {
  const AportarAlNegocio(this.aviso);

  final AvisoCobertura aviso;
}

/// «Registrar sueldo de (mes)» con el monto del rol (Hito 8).
final class RegistrarSueldo extends Pendiente {
  const RegistrarSueldo(this.propuesta);

  final SueldoPorRegistrar propuesta;
}

/// Falta el rol del año para sugerir el sueldo.
final class CargarRol extends Pendiente {
  const CargarRol(this.anio);

  final int anio;
}

/// «Paga $X de la tarjeta» (Hito 16): el último ciclo cerrado vence en 5 días o menos.
final class PagarTarjeta extends Pendiente {
  const PagarTarjeta(this.aviso);

  final AvisoPagoTarjeta aviso;
}

/// Pagos del mes sin marcar, de ambos libros (Hito 10). Aparecen desde el día 5.
final class PagarDelMes extends Pendiente {
  const PagarDelMes(this.periodo, this.items);

  final Periodo periodo;
  final List<ItemChecklist> items;
}

/// Pasaron más de 7 días desde el último respaldo, o nunca se hizo uno (Hito 7).
final class CrearRespaldo extends Pendiente {
  const CrearRespaldo(this.ultimo);

  final DateTime? ultimo;
}

/// Qué mostrar en el panel con el estado de cada fuente.
List<Pendiente> calcularPendientes({
  required EstadoSueldo? sueldo,
  required List<ItemChecklist> pagos,
  required DateTime? ultimoRespaldo,
  required DateTime ahora,
  List<AvisoCobertura> coberturas = const [],
  List<AvisoPagoTarjeta> tarjetas = const [],
  List<AvisoDebito> debitos = const [],
}) {
  final hoy = Fecha.desdeDateTime(ahora);
  return [
    for (final aviso in debitos) ConfirmarDebito(aviso),
    for (final aviso in coberturas)
      if (aviso.cobertura.necesitaAporte) AportarAlNegocio(aviso),
    for (final aviso in tarjetas) PagarTarjeta(aviso),
    if (sueldo case final SueldoPorRegistrar propuesta) RegistrarSueldo(propuesta),
    if (sueldo case FaltaRol(:final anio)) CargarRol(anio),
    if (pagos.isNotEmpty && mostrarPagosPendientes(hoy)) PagarDelMes(hoy.periodo, pagos),
    if (necesitaRespaldo(ultimoRespaldo, ahora)) CrearRespaldo(ultimoRespaldo),
  ];
}

/// Cuántas cosas hay por hacer (cada pago cuenta por separado), para el número del menú.
int cantidadPendientes(List<Pendiente> pendientes) =>
    pendientes.fold(0, (total, p) => total + (p is PagarDelMes ? p.items.length : 1));

/// Lo que muestra el panel, en vivo. Mientras alguna fuente carga, el panel también.
final pendientesProvider = Provider.autoDispose<AsyncValue<List<Pendiente>>>((ref) {
  final ahora = ref.watch(relojProvider)();
  final fuentes = (
    ref.watch(estadoSueldoProvider),
    ref.watch(pagosPendientesProvider),
    ref.watch(ultimoRespaldoProvider),
    ref.watch(coberturasProvider),
    ref.watch(avisosTarjetaProvider),
    ref.watch(debitosPorConfirmarProvider),
  );
  return switch (fuentes) {
    (
      AsyncData(value: final sueldo),
      AsyncData(value: final pagos),
      AsyncData(value: final ultimo),
      AsyncData(value: final coberturas),
      AsyncData(value: final tarjetas),
      AsyncData(value: final debitos),
    ) =>
      AsyncData(
        calcularPendientes(
          sueldo: sueldo,
          pagos: pagos,
          ultimoRespaldo: ultimo,
          ahora: ahora,
          coberturas: coberturas,
          tarjetas: tarjetas,
          debitos: debitos,
        ),
      ),
    (AsyncError(:final error, :final stackTrace), _, _, _, _, _) ||
    (_, AsyncError(:final error, :final stackTrace), _, _, _, _) ||
    (_, _, AsyncError(:final error, :final stackTrace), _, _, _) ||
    (_, _, _, AsyncError(:final error, :final stackTrace), _, _) ||
    (_, _, _, _, AsyncError(:final error, :final stackTrace), _) ||
    (_, _, _, _, _, AsyncError(:final error, :final stackTrace)) => AsyncError(error, stackTrace),
    _ => const AsyncLoading(),
  };
});
