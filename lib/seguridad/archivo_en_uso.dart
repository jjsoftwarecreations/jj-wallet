import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Cada cuánto se renueva el latido del archivo de bloqueo.
const intervaloLatido = Duration(seconds: 30);

/// Sin latido durante este tiempo, el bloqueo se considera abandonado (la app se cerró mal).
const bloqueoAbandonadoTras = Duration(minutes: 2);

/// Quién tiene la carpeta de datos abierta, según `datos/.en_uso`.
final class InfoEnUso {
  const InfoEnUso({
    required this.equipo,
    required this.proceso,
    required this.inicio,
    required this.latido,
  });

  final String equipo;
  final int proceso;
  final DateTime inicio;
  final DateTime latido;

  bool esDe(String equipo, int proceso) => this.equipo == equipo && this.proceso == proceso;

  bool abandonado(DateTime ahora) => ahora.difference(latido) > bloqueoAbandonadoTras;

  Map<String, Object> aJson() => {
    'equipo': equipo,
    'proceso': proceso,
    'inicio': inicio.toUtc().toIso8601String(),
    'latido': latido.toUtc().toIso8601String(),
  };

  static InfoEnUso? desdeTexto(String texto) {
    try {
      final json = jsonDecode(texto) as Map<String, Object?>;
      return InfoEnUso(
        equipo: json['equipo']! as String,
        proceso: json['proceso']! as int,
        inicio: DateTime.parse(json['inicio']! as String),
        latido: DateTime.parse(json['latido']! as String),
      );
    } on Object {
      // Archivo a medio escribir o ajeno: se trata como un bloqueo abandonado.
      return null;
    }
  }
}

/// Resultado de revisar el archivo de bloqueo.
sealed class EstadoEnUso {
  const EstadoEnUso();
}

/// Nadie más tiene la carpeta abierta (o el bloqueo es de este mismo proceso).
final class Libre extends EstadoEnUso {
  const Libre();
}

/// Otro proceso, en este u otro equipo, la tiene abierta y sigue vivo.
final class OcupadoPorOtro extends EstadoEnUso {
  const OcupadoPorOtro(this.info);

  final InfoEnUso info;
}

/// Hay un bloqueo sin latido reciente: se puede ofrecer tomarlo.
final class Abandonado extends EstadoEnUso {
  const Abandonado(this.info);

  /// `null` si el archivo estaba dañado.
  final InfoEnUso? info;
}

/// Archivo `datos/.en_uso`: evita que dos equipos (o dos ventanas) abran la misma base a la vez.
///
/// No contiene datos sensibles: nombre del equipo, número de proceso y horas.
final class ArchivoEnUso {
  ArchivoEnUso(this.archivo, {String? equipo, int? proceso, DateTime Function()? reloj})
    : equipo = equipo ?? Platform.localHostname,
      proceso = proceso ?? pid,
      _reloj = reloj ?? DateTime.now;

  final File archivo;
  final String equipo;
  final int proceso;
  final DateTime Function() _reloj;
  Timer? _latido;
  DateTime? _inicio;

  bool get tomado => _inicio != null;

  EstadoEnUso revisar() {
    if (!archivo.existsSync()) {
      return const Libre();
    }
    final info = InfoEnUso.desdeTexto(archivo.readAsStringSync());
    if (info == null || info.abandonado(_reloj())) {
      return Abandonado(info);
    }
    if (info.esDe(equipo, proceso)) {
      return const Libre();
    }
    return OcupadoPorOtro(info);
  }

  /// Toma el bloqueo si está libre (o si [forzar] y está abandonado) y empieza el latido.
  /// Devuelve el estado que impidió tomarlo, o [Libre] si se tomó.
  EstadoEnUso tomar({bool forzar = false}) {
    final estado = revisar();
    switch (estado) {
      case OcupadoPorOtro():
        return estado;
      case Abandonado() when !forzar:
        return estado;
      case Libre() || Abandonado():
        _inicio = _reloj();
        if (estado is Libre && !archivo.existsSync()) {
          // Creación exclusiva: si otro proceso lo creó en este instante, gana él.
          try {
            archivo.createSync(exclusive: true);
          } on FileSystemException {
            _inicio = null;
            return revisar();
          }
        }
        _escribir();
        _latido?.cancel();
        _latido = Timer.periodic(intervaloLatido, (_) => latir());
        return const Libre();
    }
  }

  /// Renueva la hora del latido (lo llama el temporizador cada 30 s).
  void latir() {
    if (tomado) {
      _escribir();
    }
  }

  /// Suelta el bloqueo, solo si sigue siendo nuestro.
  void soltar() {
    _latido?.cancel();
    _latido = null;
    if (!tomado) {
      return;
    }
    _inicio = null;
    try {
      final info = archivo.existsSync() ? InfoEnUso.desdeTexto(archivo.readAsStringSync()) : null;
      if (info != null && info.esDe(equipo, proceso)) {
        archivo.deleteSync();
      }
    } on FileSystemException {
      // Si no se puede borrar, el bloqueo quedará abandonado tras 2 minutos sin latido.
    }
  }

  void _escribir() {
    final info = InfoEnUso(equipo: equipo, proceso: proceso, inicio: _inicio!, latido: _reloj());
    archivo.writeAsStringSync(jsonEncode(info.aJson()), flush: true);
  }
}
