import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/fechas.dart';
import '../datos/registro_tecnico.dart';
import '../datos/respaldo.dart' as respaldo;
import '../datos/ubicacion.dart';
import '../repositorios/repositorio_ajustes.dart';
import '../repositorios/repositorio_checklist.dart';
import '../repositorios/repositorio_tarjetas.dart';
import '../seguridad/archivo_en_uso.dart';
import '../seguridad/inactividad.dart';
import '../seguridad/sesion.dart';
import 'version.dart';

/// Lo que la app debe mostrar según la carpeta de datos y la sesión.
sealed class EstadoSesion {
  const EstadoSesion();
}

final class ErrorCarpeta extends EstadoSesion {
  const ErrorCarpeta(this.mensaje);

  final String mensaje;
}

final class CarpetaEnUso extends EstadoSesion {
  const CarpetaEnUso(this.info, {required this.abandonada});

  final InfoEnUso? info;
  final bool abandonada;
}

final class SinConfigurar extends EstadoSesion {
  const SinConfigurar({required this.hayBaseHuerfana});

  final bool hayBaseHuerfana;
}

final class Bloqueada extends EstadoSesion {
  const Bloqueada({this.porInactividad = false});

  final bool porInactividad;
}

final class Desbloqueada extends EstadoSesion {
  const Desbloqueada(
    this.sesion, {
    required this.minutosBloqueo,
    this.recienConfigurada = false,
    this.asistentePendiente = false,
  });

  final SesionAbierta sesion;
  final int minutosBloqueo;

  /// La configuración inicial acaba de terminar: se muestra el paso «Listo».
  final bool recienConfigurada;

  /// Falta el asistente de mes de arranque y cuentas (Hito 4).
  final bool asistentePendiente;

  RepositorioAjustes get ajustes => sesion.ajustes;

  Desbloqueada copiar({int? minutosBloqueo, bool? recienConfigurada, bool? asistentePendiente}) =>
      Desbloqueada(
        sesion,
        minutosBloqueo: minutosBloqueo ?? this.minutosBloqueo,
        recienConfigurada: recienConfigurada ?? this.recienConfigurada,
        asistentePendiente: asistentePendiente ?? this.asistentePendiente,
      );
}

/// Crea el servicio de sesión. Se reemplaza en las pruebas.
final fabricaServicioSesionProvider = Provider<ServicioSesion Function()>(
  (ref) =>
      () => ServicioSesion(RutasDatos(obtenerCarpetaDatos())),
);

/// Reloj de la app (bloqueo por inactividad, día 5 de los pagos, avisos de cuotas…). Las pruebas lo
/// reemplazan para fijar el día o simular el paso del tiempo.
final relojProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Registro técnico en `datos/logs/` (sección 7, punto 12). `main` lo crea; en las pruebas no hay.
final registroTecnicoProvider = Provider<RegistroTecnico?>((ref) => null);

final controladorSesionProvider = NotifierProvider<ControladorSesion, EstadoSesion>(
  ControladorSesion.new,
);

/// Cada cuánto se revisa si venció el tiempo de inactividad.
const _revisionInactividad = Duration(seconds: 5);

class ControladorSesion extends Notifier<EstadoSesion> {
  ServicioSesion? _servicio;
  VigilanteInactividad? _vigilante;
  Timer? _temporizador;

  @override
  EstadoSesion build() {
    ref.onDispose(_detenerVigilancia);
    try {
      _servicio = ref.read(fabricaServicioSesionProvider)();
    } on CarpetaDatosNoDisponible catch (e) {
      return ErrorCarpeta(e.mensaje);
    }
    return _desdeCarpeta();
  }

  ServicioSesion get _s => _servicio!;

  SesionAbierta? get _sesion => switch (state) {
    Desbloqueada(:final sesion) => sesion,
    _ => null,
  };

  EstadoSesion _desdeCarpeta() => switch (_s.revisar()) {
    CarpetaSinConfigurar(:final hayBaseHuerfana) => SinConfigurar(hayBaseHuerfana: hayBaseHuerfana),
    CarpetaConfigurada() => const Bloqueada(),
    CarpetaConError(:final error) => ErrorCarpeta(error.mensaje),
    CarpetaOcupada(:final estado) => _enUso(estado),
  };

  EstadoSesion _enUso(EstadoEnUso estado) => switch (estado) {
    OcupadoPorOtro(:final info) => CarpetaEnUso(info, abandonada: false),
    Abandonado(:final info) => CarpetaEnUso(info, abandonada: true),
    Libre() => const Bloqueada(),
  };

  /// Vuelve a revisar la carpeta (por ejemplo, después de cerrar la otra ventana).
  void reintentar() {
    if (_servicio == null) {
      ref.invalidateSelf();
    } else {
      state = _desdeCarpeta();
    }
  }

  /// La persona confirmó que la otra sesión se cerró mal y quiere usar la carpeta aquí.
  void tomarControl() {
    _s.tomarBloqueoAbandonado();
    state = _desdeCarpeta();
  }

  Future<ConfiguracionPendiente> prepararConfiguracion(String contrasena) =>
      _s.prepararConfiguracion(contrasena);

  Future<void> completarConfiguracion(ConfiguracionPendiente pendiente) => _entrar(
    () => _s.completarConfiguracion(pendiente),
    evento: 'configuracion',
    recienConfigurada: true,
  );

  Future<void> desbloquear(String contrasena) =>
      _entrar(() => _s.desbloquear(contrasena), evento: 'desbloqueo');

  Future<void> recuperar(String clave, String nuevaContrasena) =>
      _entrar(() => _s.recuperar(clave, nuevaContrasena), evento: 'recuperacion');

  /// Restaura un respaldo `.jjwallet` (desde la bienvenida o la pantalla de entrada).
  Future<void> restaurar(
    File archivo, {
    String? contrasena,
    String? claveRecuperacion,
    String? nuevaContrasena,
  }) => _entrar(
    () => _s.restaurar(
      archivo,
      contrasena: contrasena,
      claveRecuperacion: claveRecuperacion,
      nuevaContrasena: nuevaContrasena,
    ),
    evento: 'restauracion',
  );

  /// Crea un respaldo `.jjwallet` en [destino] y anota la fecha para el recordatorio.
  Future<void> crearRespaldo(File destino) async {
    final sesion = _sesion;
    if (sesion == null) {
      throw StateError('La sesión está bloqueada.');
    }
    await respaldo.crearRespaldo(
      db: sesion.db,
      rutas: _s.rutas,
      destino: destino,
      versionApp: versionApp,
    );
    await sesion.ajustes.registrarRespaldo(DateTime.now());
    _registrar('respaldo_creado');
  }

  void _registrar(String evento, [String? detalle]) =>
      ref.read(registroTecnicoProvider)?.evento(evento, detalle);

  Future<void> cambiarContrasena(String actual, String nueva) async {
    await _s.cambiarContrasena(_sesion!, actual, nueva);
    _registrar('contrasena_cambiada');
  }

  /// Cierra el paso «Listo» de la configuración inicial.
  void terminarBienvenida() {
    if (state case final Desbloqueada actual) {
      state = actual.copiar(recienConfigurada: false);
    }
  }

  /// Guarda el mes de arranque y marca el asistente como terminado.
  Future<void> completarAsistente(Periodo mesArranque) async {
    if (state case final Desbloqueada actual) {
      await actual.ajustes.guardar(ClavesAjuste.mesArranque, mesArranque.iso);
      await actual.ajustes.guardar(ClavesAjuste.asistenteCompletado, '1');
      state = actual.copiar(asistentePendiente: false);
    }
  }

  Future<void> fijarMinutosBloqueo(int minutos) async {
    final actual = state;
    if (actual is! Desbloqueada) {
      return;
    }
    await actual.ajustes.fijarMinutosBloqueo(minutos);
    _vigilante?.limite = Duration(minutes: minutos);
    state = actual.copiar(minutosBloqueo: minutos);
  }

  void registrarActividad() => _vigilante?.registrarActividad();

  /// Cierra la base y descarta la llave. La ventana pasa a la pantalla de desbloqueo.
  Future<void> bloquear({bool porInactividad = false}) async {
    final sesion = _sesion;
    if (sesion == null) {
      return;
    }
    _detenerVigilancia();
    state = Bloqueada(porInactividad: porInactividad);
    await _s.bloquear(sesion);
    _registrar('bloqueo', porInactividad ? 'por inactividad' : 'manual');
  }

  /// La ventana se está cerrando: bloquear y soltar el archivo `.en_uso`.
  Future<void> alSalir() async {
    if (_sesion != null) {
      await bloquear();
    } else {
      _servicio?.enUso.soltar();
    }
  }

  Future<void> _entrar(
    Future<SesionAbierta> Function() abrir, {
    required String evento,
    bool recienConfigurada = false,
  }) async {
    final SesionAbierta sesion;
    try {
      sesion = await abrir();
    } on CarpetaEnUsoError catch (e) {
      _registrar('${evento}_carpeta_en_uso');
      state = _enUso(e.estado);
      return;
    } on Object catch (e) {
      // Solo el tipo del error (por ejemplo, contraseña incorrecta): nunca lo que se escribió.
      _registrar('${evento}_fallido', '${e.runtimeType}');
      rethrow;
    }
    _registrar(evento);
    // Checklist de inicio de mes: las ocurrencias del mes se crean al abrir (sin duplicarse).
    await RepositorioChecklist(sesion.db).generar(Periodo.actual());
    // Tarjetas: las cuotas diferidas de ciclos ya cortados se cobran (con su interés, si lleva).
    await RepositorioTarjetas(sesion.db).cobrarCuotasVencidas(Fecha.hoy());
    final minutos = await sesion.ajustes.minutosBloqueo();
    _vigilante = VigilanteInactividad(
      limite: Duration(minutes: minutos),
      reloj: ref.read(relojProvider),
    );
    _temporizador?.cancel();
    _temporizador = Timer.periodic(_revisionInactividad, (_) {
      if (_vigilante?.vencido ?? false) {
        unawaited(bloquear(porInactividad: true));
      }
    });
    final asistenteHecho = await sesion.ajustes.leer(ClavesAjuste.asistenteCompletado) != null;
    state = Desbloqueada(
      sesion,
      minutosBloqueo: minutos,
      recienConfigurada: recienConfigurada,
      asistentePendiente: !asistenteHecho,
    );
  }

  void _detenerVigilancia() {
    _temporizador?.cancel();
    _temporizador = null;
    _vigilante = null;
  }
}
