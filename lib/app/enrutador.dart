import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../funciones/ajustes/pantalla_ajustes.dart';
import '../funciones/ajustes/pantalla_cambiar_contrasena.dart';
import '../funciones/analisis/pantalla_analisis.dart';
import '../funciones/aportes/pantalla_aportes.dart';
import '../funciones/atajos/pantalla_atajos.dart';
import '../funciones/categorias/pantalla_categorias.dart';
import '../funciones/checklist/pantalla_checklist.dart';
import '../funciones/configuracion_inicial/pantalla_asistente.dart';
import '../funciones/configuracion_inicial/pantalla_bienvenida.dart';
import '../funciones/configuracion_inicial/pantalla_configuracion.dart';
import '../funciones/cuentas/pantalla_cuentas.dart';
import '../funciones/dashboard_personal/pantalla_resumen.dart';
import '../funciones/desbloqueo/pantalla_desbloqueo.dart';
import '../funciones/desbloqueo/pantalla_recuperacion.dart';
import '../funciones/inicio/pantalla_inicio.dart';
import '../funciones/metas/pantalla_metas.dart';
import '../funciones/movimientos/pantalla_movimientos.dart';
import '../funciones/perfiles/pantalla_perfiles.dart';
import '../funciones/prestamo/pantalla_prestamo.dart';
import '../funciones/presupuesto/pantalla_presupuesto.dart';
import '../funciones/respaldo/pantalla_restaurar.dart';
import '../funciones/rol/pantalla_rol.dart';
import '../funciones/tarjeta/pantalla_tarjeta.dart';
import 'controlador_sesion.dart';
import 'marco_principal.dart';
import 'pantalla_estado.dart';

abstract final class Rutas {
  static const estado = '/';
  static const bienvenida = '/bienvenida';
  static const configurar = '/configurar';
  static const desbloqueo = '/desbloqueo';
  static const recuperar = '/recuperar';
  static const restaurar = '/restaurar';
  static const asistente = '/asistente';
  static const inicio = '/inicio';
  static const analisis = '/analisis';
  static const resumen = '/resumen';
  static const movimientos = '/movimientos';
  static const rol = '/rol';
  static const presupuesto = '/presupuesto';
  static const checklist = '/checklist';
  static const metas = '/metas';
  static const cuentas = '/cuentas';
  static const categorias = '/categorias';
  static const perfiles = '/perfiles';
  static const prestamo = '/prestamo';
  static const aportes = '/aportes';
  static const tarjeta = '/tarjeta';
  static const atajos = '/atajos';
  static const ajustes = '/ajustes';
  static const cambiarContrasena = '/ajustes/contrasena';
}

const _sinConfigurar = {Rutas.bienvenida, Rutas.configurar, Rutas.restaurar};
const _bloqueada = {Rutas.desbloqueo, Rutas.recuperar, Rutas.restaurar};
const _desbloqueada = {
  Rutas.inicio,
  Rutas.analisis,
  Rutas.resumen,
  Rutas.movimientos,
  Rutas.rol,
  Rutas.presupuesto,
  Rutas.checklist,
  Rutas.metas,
  Rutas.cuentas,
  Rutas.categorias,
  Rutas.perfiles,
  Rutas.prestamo,
  Rutas.aportes,
  Rutas.tarjeta,
  Rutas.atajos,
  Rutas.ajustes,
  Rutas.cambiarContrasena,
};

/// A dónde debe ir la ventana según el estado de la sesión; `null` si puede quedarse.
/// Con la sesión bloqueada, ninguna pantalla con datos es alcanzable.
String? redirigir(EstadoSesion estado, String ubicacion) {
  String? permitir(Set<String> rutas, String predeterminada) =>
      rutas.contains(ubicacion) ? null : predeterminada;

  return switch (estado) {
    ErrorCarpeta() || CarpetaEnUso() => ubicacion == Rutas.estado ? null : Rutas.estado,
    SinConfigurar() => permitir(_sinConfigurar, Rutas.bienvenida),
    Bloqueada() => permitir(_bloqueada, Rutas.desbloqueo),
    Desbloqueada(recienConfigurada: true) => permitir({Rutas.configurar}, Rutas.configurar),
    Desbloqueada(asistentePendiente: true) => permitir({Rutas.asistente}, Rutas.asistente),
    // El Inicio (con los pendientes) es la primera pantalla al desbloquear (Hito 18).
    Desbloqueada() => permitir(_desbloqueada, Rutas.inicio),
  };
}

final enrutadorProvider = Provider<GoRouter>((ref) {
  final aviso = ValueNotifier<int>(0);
  ref.listen(controladorSesionProvider, (_, _) => aviso.value++);

  final enrutador = GoRouter(
    initialLocation: Rutas.estado,
    refreshListenable: aviso,
    redirect: (_, estado) => redirigir(ref.read(controladorSesionProvider), estado.matchedLocation),
    routes: [
      GoRoute(path: Rutas.estado, builder: (_, _) => const PantallaEstado()),
      GoRoute(path: Rutas.bienvenida, builder: (_, _) => const PantallaBienvenida()),
      GoRoute(path: Rutas.configurar, builder: (_, _) => const PantallaConfiguracion()),
      GoRoute(path: Rutas.desbloqueo, builder: (_, _) => const PantallaDesbloqueo()),
      GoRoute(path: Rutas.recuperar, builder: (_, _) => const PantallaRecuperacion()),
      GoRoute(path: Rutas.restaurar, builder: (_, _) => const PantallaRestaurar()),
      GoRoute(path: Rutas.asistente, builder: (_, _) => const PantallaAsistente()),
      ShellRoute(
        builder: (_, estado, hijo) => MarcoPrincipal(ubicacion: estado.matchedLocation, hijo: hijo),
        routes: [
          GoRoute(path: Rutas.inicio, builder: (_, _) => const PantallaInicio()),
          GoRoute(path: Rutas.analisis, builder: (_, _) => const PantallaAnalisis()),
          GoRoute(path: Rutas.resumen, builder: (_, _) => const PantallaResumen()),
          GoRoute(path: Rutas.movimientos, builder: (_, _) => const PantallaMovimientos()),
          GoRoute(path: Rutas.rol, builder: (_, _) => const PantallaRol()),
          GoRoute(path: Rutas.presupuesto, builder: (_, _) => const PantallaPresupuesto()),
          GoRoute(path: Rutas.checklist, builder: (_, _) => const PantallaChecklist()),
          GoRoute(path: Rutas.metas, builder: (_, _) => const PantallaMetas()),
          GoRoute(path: Rutas.cuentas, builder: (_, _) => const PantallaCuentas()),
          GoRoute(path: Rutas.categorias, builder: (_, _) => const PantallaCategorias()),
          GoRoute(path: Rutas.perfiles, builder: (_, _) => const PantallaPerfiles()),
          GoRoute(path: Rutas.prestamo, builder: (_, _) => const PantallaPrestamo()),
          GoRoute(path: Rutas.aportes, builder: (_, _) => const PantallaAportes()),
          GoRoute(path: Rutas.tarjeta, builder: (_, _) => const PantallaTarjeta()),
          GoRoute(path: Rutas.atajos, builder: (_, _) => const PantallaAtajos()),
          GoRoute(
            path: Rutas.ajustes,
            builder: (_, _) => const PantallaAjustes(),
            routes: [
              GoRoute(path: 'contrasena', builder: (_, _) => const PantallaCambiarContrasena()),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    enrutador.dispose();
    aviso.dispose();
  });
  return enrutador;
});
