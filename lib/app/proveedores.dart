import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import '../funciones/rol/sueldo_del_mes.dart';
import '../motores/presupuesto.dart';
import '../motores/rol_anual.dart';
import '../repositorios/repositorio_ajustes.dart';
import '../repositorios/repositorio_catalogos.dart';
import '../repositorios/repositorio_checklist.dart';
import '../repositorios/repositorio_movimientos.dart';
import '../repositorios/repositorio_prestamos.dart';
import '../repositorios/repositorio_presupuestos.dart';
import '../repositorios/repositorio_reportes.dart';
import '../repositorios/repositorio_rol.dart';
import '../repositorios/repositorio_tarjetas.dart';
import 'controlador_sesion.dart';

// El reloj de la app vive junto a la sesión (lo usa el bloqueo por inactividad); las pantallas
// lo toman de aquí.
export 'controlador_sesion.dart' show relojProvider;

/// Base de la sesión abierta. Solo existe con la sesión desbloqueada; las pantallas con datos
/// no son alcanzables en otro caso (ver `redirigir`).
final baseDatosProvider = Provider<AppDatabase>((ref) {
  final estado = ref.watch(controladorSesionProvider);
  if (estado is Desbloqueada) {
    return estado.sesion.db;
  }
  throw StateError('La sesión está bloqueada.');
});

final repoLibrosProvider = Provider((ref) => RepositorioLibros(ref.watch(baseDatosProvider)));
final repoCuentasProvider = Provider((ref) => RepositorioCuentas(ref.watch(baseDatosProvider)));
final repoCategoriasProvider = Provider(
  (ref) => RepositorioCategorias(ref.watch(baseDatosProvider)),
);
final repoPerfilesProvider = Provider((ref) => RepositorioPerfiles(ref.watch(baseDatosProvider)));
final repoAtajosProvider = Provider((ref) => RepositorioAtajos(ref.watch(baseDatosProvider)));
final repoMovimientosProvider = Provider(
  (ref) => RepositorioMovimientos(ref.watch(baseDatosProvider)),
);
final repoAjustesProvider = Provider((ref) => RepositorioAjustes(ref.watch(baseDatosProvider)));

/// ¿Quiere la persona las animaciones y los efectos del estilo hacker? (Hito 20). Encendidos
/// mientras no los apague en Ajustes; sin sesión abierta no hay ajuste que leer y valen encendidos.
final efectosProvider = StreamProvider<bool>(
  (ref) =>
      ref.watch(repoAjustesProvider).observar(ClavesAjuste.efectos).map((valor) => valor != '0'),
);

final librosProvider = StreamProvider.autoDispose<List<Libro>>(
  (ref) => ref.watch(repoLibrosProvider).observarOrdenados(),
);

/// Libro elegido en la barra superior. Empieza en Personal.
final libroActivoProvider = NotifierProvider<LibroActivo, String>(LibroActivo.new);

class LibroActivo extends Notifier<String> {
  @override
  String build() => IdsSemilla.libroPersonal;

  void elegir(String libroId) => state = libroId;
}

// Las listas se desechan al dejar de mostrarse: así ninguna consulta queda suscrita a la base
// cuando la sesión se bloquea y la base se cierra.

/// Cuentas del libro (activas y archivadas), en orden.
final cuentasDelLibroProvider = StreamProvider.autoDispose.family<List<Cuenta>, String>(
  (ref, libroId) => ref.watch(repoCuentasProvider).observarDelLibro(libroId),
);

/// Categorías del libro (activas y archivadas), por tipo y orden.
final categoriasDelLibroProvider = StreamProvider.autoDispose.family<List<Categoria>, String>(
  (ref, libroId) => ref.watch(repoCategoriasProvider).observarDelLibro(libroId),
);

final perfilesProvider = StreamProvider.autoDispose<List<Perfil>>(
  (ref) => ref.watch(repoPerfilesProvider).observarTodos(),
);

final atajosDelLibroProvider = StreamProvider.autoDispose.family<List<Atajo>, String>(
  (ref, libroId) => ref.watch(repoAtajosProvider).observarDelLibro(libroId),
);

/// Cuentas de ambos libros (para mostrar nombres de aportes y retiros entre libros).
final todasLasCuentasProvider = StreamProvider.autoDispose<List<Cuenta>>(
  (ref) => ref.watch(repoCuentasProvider).consultarVigentes().watch(),
);

/// Saldo actual de cada cuenta que controla saldo (motor de saldos, Hito 6).
final saldosProvider = StreamProvider.autoDispose<Map<String, Dinero>>(
  (ref) => ref.watch(repoMovimientosProvider).observarSaldos(),
);

/// Los últimos movimientos de ambos libros, para la cinta de registro (Hito 20).
final movimientosRecientesProvider = StreamProvider.autoDispose<List<Movimiento>>(
  (ref) => ref.watch(repoMovimientosProvider).observarRecientes(8),
);

final movimientosFiltradosProvider = StreamProvider.autoDispose
    .family<List<Movimiento>, FiltroMovimientos>(
      (ref, filtro) => ref.watch(repoMovimientosProvider).observarFiltrados(filtro),
    );

/// Filtros de la pantalla de movimientos. Se conservan al cambiar de pantalla; el libro sale del
/// selector global.
final class FiltrosPantalla {
  const FiltrosPantalla({
    this.periodo,
    this.todosLosMeses = false,
    this.cuentaId,
    this.categoriaId,
    this.perfilId,
    this.texto = '',
  });

  /// `null` = mes actual.
  final Periodo? periodo;
  final bool todosLosMeses;
  final String? cuentaId;
  final String? categoriaId;
  final String? perfilId;
  final String texto;

  FiltrosPantalla copiar({
    Periodo? periodo,
    bool? todosLosMeses,
    String? Function()? cuentaId,
    String? Function()? categoriaId,
    String? Function()? perfilId,
    String? texto,
  }) => FiltrosPantalla(
    periodo: periodo ?? this.periodo,
    todosLosMeses: todosLosMeses ?? this.todosLosMeses,
    cuentaId: cuentaId == null ? this.cuentaId : cuentaId(),
    categoriaId: categoriaId == null ? this.categoriaId : categoriaId(),
    perfilId: perfilId == null ? this.perfilId : perfilId(),
    texto: texto ?? this.texto,
  );
}

final filtrosMovimientosProvider = NotifierProvider<FiltrosMovimientos, FiltrosPantalla>(
  FiltrosMovimientos.new,
);

class FiltrosMovimientos extends Notifier<FiltrosPantalla> {
  @override
  FiltrosPantalla build() {
    // Al cambiar de libro, la cuenta y la categoría elegidas ya no aplican.
    ref.listen(libroActivoProvider, (_, _) {
      state = state.copiar(cuentaId: () => null, categoriaId: () => null);
    });
    return const FiltrosPantalla();
  }

  void cambiar(FiltrosPantalla Function(FiltrosPantalla actual) cambio) => state = cambio(state);

  void limpiar() => state = const FiltrosPantalla();
}

final repoRolProvider = Provider((ref) => RepositorioRol(ref.watch(baseDatosProvider)));

/// Rol de un año (o `null` si no existe), en vivo.
final rolDelAnioProvider = StreamProvider.autoDispose.family<RolCompleto?, int>(
  (ref, anio) => ref.watch(repoRolProvider).observarAnio(anio),
);

/// Qué proponer sobre el sueldo del mes actual (panel Pendientes).
final estadoSueldoProvider = StreamProvider.autoDispose<EstadoSueldo?>((ref) {
  final db = ref.watch(baseDatosProvider);
  final roles = ref.watch(repoRolProvider);
  final movimientos = ref.watch(repoMovimientosProvider);
  final ajustes = ref.watch(repoAjustesProvider);
  return db.cambiosEn({db.movimientos, db.rolesAnuales, db.rolConceptos, db.ajustes}).asyncMap((
    _,
  ) async {
    final actual = Periodo.actual();
    final arranque = Periodo.parsear(await ajustes.leer(ClavesAjuste.mesArranque) ?? '').valorONulo;
    final rol = await roles.delAnio(actual.anio);
    return estadoSueldo(
      actual: actual,
      mesArranque: arranque,
      haySueldo: await movimientos.hayIngresoEn(IdsSemilla.categoriaSueldo, actual),
      calculo: rol == null ? null : calcularRol(rol.datos),
    );
  });
});

final repoPresupuestosProvider = Provider(
  (ref) => RepositorioPresupuestos(ref.watch(baseDatosProvider)),
);

/// Estado del presupuesto de un libro en un mes, en vivo.
final estadoPresupuestoProvider = StreamProvider.autoDispose
    .family<List<EstadoPresupuesto>, (String, Periodo)>(
      (ref, clave) => ref.watch(repoPresupuestosProvider).observarEstado(clave.$1, clave.$2),
    );

final repoPagosRecurrentesProvider = Provider(
  (ref) => RepositorioPagosRecurrentes(ref.watch(baseDatosProvider)),
);
final repoChecklistProvider = Provider((ref) => RepositorioChecklist(ref.watch(baseDatosProvider)));
final repoMetasProvider = Provider((ref) => RepositorioMetas(ref.watch(baseDatosProvider)));

/// Ítems del checklist de un libro en un mes, en vivo.
final checklistDelMesProvider = StreamProvider.autoDispose
    .family<List<ItemChecklist>, (String, Periodo)>(
      (ref, clave) => ref.watch(repoChecklistProvider).observarDelMes(clave.$1, clave.$2),
    );

final pagosRecurrentesProvider = StreamProvider.autoDispose.family<List<PagoRecurrente>, String>(
  (ref, libroId) => ref.watch(repoPagosRecurrentesProvider).observarDelLibro(libroId),
);

final metasProvider = StreamProvider.autoDispose<List<MetaAhorro>>(
  (ref) => ref.watch(repoMetasProvider).observarTodas(),
);

/// Pagos del checklist del mes actual aún pendientes (ambos libros).
final pagosPendientesProvider = StreamProvider.autoDispose<List<ItemChecklist>>((ref) {
  final actual = Fecha.desdeDateTime(ref.watch(relojProvider)()).periodo;
  return ref.watch(repoChecklistProvider).observarPendientes(actual);
});

final repoReportesProvider = Provider(
  (ref) => RepositorioReportes(ref.watch(baseDatosProvider), reloj: ref.watch(relojProvider)),
);

/// Resumen personal de un mes (dashboard, Hito 11), en vivo.
final resumenDelMesProvider = StreamProvider.autoDispose.family<ResumenMes, Periodo>(
  (ref, periodo) => ref.watch(repoReportesProvider).observarResumenDelMes(periodo),
);

/// Costo de los perfiles en un mes y en su año, en vivo.
final costosDePerfilesProvider = StreamProvider.autoDispose.family<ReportePerfiles, Periodo>(
  (ref, periodo) => ref.watch(repoReportesProvider).observarCostosDePerfiles(periodo),
);

final repoPrestamosProvider = Provider((ref) => RepositorioPrestamos(ref.watch(baseDatosProvider)));

/// Préstamos del negocio (Hito 13), en vivo.
final prestamosProvider = StreamProvider.autoDispose<List<Prestamo>>(
  (ref) => ref.watch(repoPrestamosProvider).observarTodos(),
);

/// Un préstamo con su tabla y el estado de cada cuota, en vivo.
final prestamoCompletoProvider = StreamProvider.autoDispose.family<PrestamoCompleto?, String>(
  (ref, id) => ref.watch(repoPrestamosProvider).observarCompleto(id),
);

final repoPersonasProvider = Provider((ref) => RepositorioPersonas(ref.watch(baseDatosProvider)));

/// El titular y su pareja (el titular primero), para aportes y retiros.
final personasProvider = StreamProvider.autoDispose<List<Persona>>(
  (ref) => ref.watch(repoPersonasProvider).observarTodas(),
);

/// Aportes y retiros acumulados por persona e historial (Hito 14), en vivo.
final resumenAportesProvider = StreamProvider.autoDispose<ResumenAportes>(
  (ref) => ref.watch(repoReportesProvider).observarAportes(),
);

/// Préstamos cuya próxima cuota vence pronto y no está cubierta (5.5), en vivo.
final coberturasProvider = StreamProvider.autoDispose<List<AvisoCobertura>>((ref) {
  final reloj = ref.watch(relojProvider);
  return ref.watch(repoPrestamosProvider).observarCoberturas(() => Fecha.desdeDateTime(reloj()));
});

/// Cuotas cuya fecha tope ya llegó y falta confirmar que se debitaron (Hito 19), en vivo.
final debitosPorConfirmarProvider = StreamProvider.autoDispose<List<AvisoDebito>>((ref) {
  final reloj = ref.watch(relojProvider);
  return ref.watch(repoPrestamosProvider).observarDebitos(() => Fecha.desdeDateTime(reloj()));
});

/// Resumen del negocio de un mes (dashboard del negocio, Hito 15), en vivo.
final resumenNegocioProvider = StreamProvider.autoDispose.family<ResumenNegocio, Periodo>(
  (ref, periodo) => ref.watch(repoReportesProvider).observarResumenNegocio(periodo),
);

final repoTarjetasProvider = Provider(
  (ref) => RepositorioTarjetas(ref.watch(baseDatosProvider), reloj: ref.watch(relojProvider)),
);

/// Tarjetas de crédito activas (Hito 16), en vivo.
final tarjetasProvider = StreamProvider.autoDispose<List<Cuenta>>(
  (ref) => ref.watch(repoTarjetasProvider).observarTarjetas(),
);

/// Estado de cuenta de una tarjeta en un ciclo, en vivo.
final estadoDelCicloProvider = StreamProvider.autoDispose
    .family<EstadoCuentaDetallado?, (String, Periodo)>(
      (ref, clave) => ref.watch(repoTarjetasProvider).observarEstadoDelCiclo(clave.$1, clave.$2),
    );

/// Compras diferidas de una tarjeta, en vivo.
final comprasDiferidasProvider = StreamProvider.autoDispose.family<List<CompraConCuotas>, String>(
  (ref, tarjetaId) => ref.watch(repoTarjetasProvider).observarComprasDiferidas(tarjetaId),
);

/// Tarjetas con un pago que vence en 5 días o menos (o ya venció), en vivo.
final avisosTarjetaProvider = StreamProvider.autoDispose<List<AvisoPagoTarjeta>>((ref) {
  final reloj = ref.watch(relojProvider);
  return ref.watch(repoTarjetasProvider).observarAvisosDePago(() => Fecha.desdeDateTime(reloj()));
});

/// Tablero de análisis con su filtro (Hito 18), en vivo.
final tableroProvider = StreamProvider.autoDispose.family<TableroAnalisis, FiltroAnalisis>(
  (ref, filtro) => ref.watch(repoReportesProvider).observarTablero(filtro),
);
