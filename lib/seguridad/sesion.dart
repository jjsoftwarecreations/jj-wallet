import 'dart:io';
import 'dart:typed_data';

import '../core/ids.dart';
import '../core/resultado.dart';
import '../datos/base/app_database.dart';
import '../datos/base/base_cifrada.dart';
import '../datos/respaldo.dart';
import '../datos/ubicacion.dart';
import '../repositorios/repositorio_ajustes.dart';
import 'archivo_en_uso.dart';
import 'archivo_llaves.dart';
import 'clave_recuperacion.dart';
import 'errores_seguridad.dart';
import 'fortaleza.dart';
import 'kdf.dart';

/// Situación de la carpeta de datos al arrancar, antes de pedir la contraseña.
sealed class EstadoCarpeta {
  const EstadoCarpeta();
}

/// No hay `llaves.json`: primera vez. [hayBaseHuerfana] indica una base sin llaves (por ejemplo,
/// la de prueba del Hito 0), que se guardará aparte con otro nombre.
final class CarpetaSinConfigurar extends EstadoCarpeta {
  const CarpetaSinConfigurar({required this.hayBaseHuerfana});

  final bool hayBaseHuerfana;
}

final class CarpetaConfigurada extends EstadoCarpeta {
  const CarpetaConfigurada();
}

final class CarpetaConError extends EstadoCarpeta {
  const CarpetaConError(this.error);

  final ErrorDominio error;
}

final class CarpetaOcupada extends EstadoCarpeta {
  const CarpetaOcupada(this.estado);

  /// [OcupadoPorOtro] o [Abandonado].
  final EstadoEnUso estado;
}

/// Otro proceso tomó la carpeta entre la revisión y la apertura.
final class CarpetaEnUsoError extends ErrorDominio {
  CarpetaEnUsoError(this.estado)
    : super(
        'carpeta_en_uso',
        'JJ Wallet ya está abierta con estos datos en otra ventana o equipo.',
      );

  final EstadoEnUso estado;
}

/// Llaves y clave de recuperación generadas, a la espera de que la persona confirme que anotó la
/// clave. Todavía no se escribió nada en disco.
final class ConfiguracionPendiente {
  ConfiguracionPendiente._(this._llave, this.claveRecuperacion, this._archivo, this.calibracion);

  final Uint8List _llave;
  final ClaveRecuperacion claveRecuperacion;
  final ArchivoLlaves _archivo;
  final Calibracion calibracion;
  bool _usada = false;

  /// Borra la llave de la memoria si la persona abandona la configuración.
  void descartar() {
    if (!_usada) {
      _llave.fillRange(0, _llave.length, 0);
      _usada = true;
    }
  }
}

/// Base abierta con su llave. Al cerrarla, la llave se sobrescribe con ceros (mejor esfuerzo).
final class SesionAbierta {
  SesionAbierta._(this.db, this._llave);

  /// Sesión sobre una base ya abierta (normalmente en memoria), solo para pruebas de interfaz.
  factory SesionAbierta.paraPruebas(AppDatabase db) => SesionAbierta._(db, Uint8List(32));

  final AppDatabase db;
  final Uint8List _llave;
  bool _cerrada = false;

  bool get cerrada => _cerrada;

  RepositorioAjustes get ajustes => RepositorioAjustes(db);

  /// Solo para pruebas: permite comprobar que la llave se borró.
  Uint8List get llaveParaPruebas => _llave;

  Future<void> cerrar() async {
    if (_cerrada) {
      return;
    }
    _cerrada = true;
    try {
      await db.close();
    } finally {
      _llave.fillRange(0, _llave.length, 0);
    }
  }
}

/// Coordina llaves, base y archivo de bloqueo. No depende de Flutter.
final class ServicioSesion {
  ServicioSesion(
    this.rutas, {
    ArchivoEnUso? enUso,
    Future<Calibracion> Function()? calibrar,
    DateTime Function()? reloj,
    this.versionEsquema = versionEsquemaActual,
    this.pasos = pasosMigracion,
  }) : enUso = enUso ?? ArchivoEnUso(rutas.enUso),
       _calibrar = calibrar ?? calibrarKdf,
       _reloj = reloj ?? DateTime.now;

  final RutasDatos rutas;
  final ArchivoEnUso enUso;
  final Future<Calibracion> Function() _calibrar;
  final DateTime Function() _reloj;

  /// Versión del esquema y pasos de migración (solo cambian en las pruebas).
  final int versionEsquema;
  final Map<int, PasoMigracion> pasos;

  EstadoCarpeta revisar() {
    final ocupacion = enUso.revisar();
    if (ocupacion is! Libre) {
      return CarpetaOcupada(ocupacion);
    }
    if (!rutas.llaves.existsSync()) {
      return CarpetaSinConfigurar(hayBaseHuerfana: rutas.base.existsSync());
    }
    try {
      ArchivoLlaves.leer(rutas.llaves);
    } on LlavesDanadas catch (e) {
      return CarpetaConError(e);
    }
    if (!rutas.base.existsSync()) {
      return const CarpetaConError(BaseNoEncontrada());
    }
    return const CarpetaConfigurada();
  }

  /// La persona decidió tomar un bloqueo abandonado (la app se cerró mal hace más de 2 minutos).
  void tomarBloqueoAbandonado() => enUso.tomar(forzar: true);

  /// Paso 1 de la configuración: calibra Argon2id, genera la llave de datos y la clave de
  /// recuperación y prepara los dos sobres. No escribe nada todavía.
  Future<ConfiguracionPendiente> prepararConfiguracion(String contrasena) async {
    _exigirFortaleza(contrasena);
    final calibracion = await _calibrar();
    final llave = bytesAleatorios(32);
    final clave = ClaveRecuperacion.generar();
    final ahora = _reloj().toUtc();
    final archivo = ArchivoLlaves(
      contrasena: await envolver(
        llaveDatos: llave,
        secreto: contrasena,
        parametros: calibracion.parametros,
        uso: UsoSobre.contrasena,
      ),
      recuperacion: await envolver(
        llaveDatos: llave,
        secreto: clave.secreto,
        parametros: calibracion.parametros,
        uso: UsoSobre.recuperacion,
      ),
      creadoEn: ahora,
      actualizadoEn: ahora,
    );
    return ConfiguracionPendiente._(llave, clave, archivo, calibracion);
  }

  /// Paso 2: la persona confirmó la clave de recuperación. Crea la base cifrada y, al final,
  /// `llaves.json` (si algo falla antes, la carpeta sigue «sin configurar» y no queda nada a
  /// medias).
  Future<SesionAbierta> completarConfiguracion(ConfiguracionPendiente pendiente) async {
    if (pendiente._usada) {
      throw StateError('La configuración ya se usó o se descartó.');
    }
    if (rutas.llaves.existsSync()) {
      throw StateError('La carpeta ya está configurada.');
    }
    if (rutas.base.existsSync()) {
      _apartarBaseHuerfana();
    }
    final llave = Uint8List.fromList(pendiente._llave);
    pendiente.descartar();
    final sesion = await _abrir(llave);
    try {
      await sesion.ajustes.guardar(ClavesAjuste.dispositivoId, nuevoId());
      await sesion.ajustes.fijarMinutosBloqueo(RepositorioAjustes.minutosBloqueoPredeterminado);
      pendiente._archivo.escribir(rutas.llaves);
    } on Object {
      await bloquear(sesion);
      rethrow;
    }
    return sesion;
  }

  Future<SesionAbierta> desbloquear(String contrasena) async {
    final llaves = ArchivoLlaves.leer(rutas.llaves);
    final llave = await desenvolver(
      sobre: llaves.contrasena,
      secreto: contrasena,
      uso: UsoSobre.contrasena,
    );
    if (llave == null) {
      throw const ContrasenaIncorrecta();
    }
    return _abrir(llave);
  }

  /// «Olvidé mi contraseña»: la clave de recuperación abre la llave y se fija una contraseña nueva.
  /// La clave de recuperación sigue siendo la misma.
  Future<SesionAbierta> recuperar(String textoClave, String nuevaContrasena) async {
    final clave = ClaveRecuperacion.parsear(textoClave).valorOLanzar;
    _exigirFortaleza(nuevaContrasena);
    final llaves = ArchivoLlaves.leer(rutas.llaves);
    final llave = await desenvolver(
      sobre: llaves.recuperacion,
      secreto: clave.secreto,
      uso: UsoSobre.recuperacion,
    );
    if (llave == null) {
      throw const ClaveRecuperacionIncorrecta();
    }
    try {
      await _reenvolverContrasena(llaves, llave, nuevaContrasena);
    } on Object {
      llave.fillRange(0, llave.length, 0);
      rethrow;
    }
    return _abrir(llave);
  }

  /// Restaura un respaldo `.jjwallet` (sección 7, punto 9), con la contraseña que tenía el
  /// respaldo, o con su clave de recuperación y una contraseña nueva.
  ///
  /// Antes de tocar la carpeta verifica el archivo, las llaves y que la base abra con ellas. Lo
  /// que hubiera en la carpeta no se borra: se aparta en `datos/antes_de_restaurar_<fecha>/`.
  Future<SesionAbierta> restaurar(
    File archivo, {
    String? contrasena,
    String? claveRecuperacion,
    String? nuevaContrasena,
  }) async {
    final respaldo = leerRespaldo(archivo, versionEsquemaActual: versionEsquema);
    final llaves = ArchivoLlaves.desdeTexto(respaldo.llavesTexto);

    final Uint8List llave;
    var llavesFinales = llaves;
    if (claveRecuperacion != null) {
      final clave = ClaveRecuperacion.parsear(claveRecuperacion).valorOLanzar;
      _exigirFortaleza(nuevaContrasena ?? '');
      final abierta = await desenvolver(
        sobre: llaves.recuperacion,
        secreto: clave.secreto,
        uso: UsoSobre.recuperacion,
      );
      if (abierta == null) {
        throw const ClaveRecuperacionIncorrecta();
      }
      llave = abierta;
      llavesFinales = llaves.conContrasena(
        await envolver(
          llaveDatos: llave,
          secreto: nuevaContrasena!,
          parametros: llaves.contrasena.parametros,
          uso: UsoSobre.contrasena,
        ),
      );
    } else {
      final abierta = await desenvolver(
        sobre: llaves.contrasena,
        secreto: contrasena ?? '',
        uso: UsoSobre.contrasena,
      );
      if (abierta == null) {
        throw const ContrasenaIncorrecta();
      }
      llave = abierta;
    }

    try {
      _verificarBaseDelRespaldo(respaldo.base, llave);
      final ocupacion = enUso.revisar();
      if (ocupacion is OcupadoPorOtro) {
        throw CarpetaEnUsoError(ocupacion);
      }
      apartarDatosActuales(rutas, ahora: _reloj());
      final parcial = File('${rutas.base.path}.tmp')..writeAsBytesSync(respaldo.base, flush: true);
      parcial.renameSync(rutas.base.path);
      llavesFinales.escribir(rutas.llaves);
    } on Object {
      llave.fillRange(0, llave.length, 0);
      rethrow;
    }
    return _abrir(llave);
  }

  void _verificarBaseDelRespaldo(Uint8List base, Uint8List llave) {
    final temporal = Directory.systemTemp.createTempSync('jj_wallet_restaurar_');
    try {
      final archivo = File('${temporal.path}${Platform.pathSeparator}verificacion.db')
        ..writeAsBytesSync(base);
      abrirBaseCifrada(archivo.path, llave).close();
    } on Object {
      throw const RespaldoInvalido(
        'La base del respaldo no se pudo abrir con sus llaves. El archivo está dañado.',
      );
    } finally {
      temporal.deleteSync(recursive: true);
    }
  }

  /// Cambia la contraseña. Solo reescribe el sobre de la contraseña: la base no se toca.
  Future<void> cambiarContrasena(SesionAbierta sesion, String actual, String nueva) async {
    _exigirFortaleza(nueva);
    final llaves = ArchivoLlaves.leer(rutas.llaves);
    final comprobada = await desenvolver(
      sobre: llaves.contrasena,
      secreto: actual,
      uso: UsoSobre.contrasena,
    );
    if (comprobada == null) {
      throw const ContrasenaIncorrecta();
    }
    comprobada.fillRange(0, comprobada.length, 0);
    await _reenvolverContrasena(llaves, sesion._llave, nueva);
  }

  /// Cierra la base, borra la llave de la memoria y suelta el archivo de bloqueo.
  Future<void> bloquear(SesionAbierta sesion) async {
    try {
      await sesion.cerrar();
    } finally {
      enUso.soltar();
    }
  }

  Future<void> _reenvolverContrasena(ArchivoLlaves llaves, Uint8List llave, String nueva) async {
    final sobre = await envolver(
      llaveDatos: llave,
      secreto: nueva,
      parametros: llaves.contrasena.parametros,
      uso: UsoSobre.contrasena,
    );
    llaves.conContrasena(sobre).escribir(rutas.llaves);
  }

  Future<SesionAbierta> _abrir(Uint8List llave) async {
    final ocupacion = enUso.tomar();
    if (ocupacion is! Libre) {
      llave.fillRange(0, llave.length, 0);
      throw CarpetaEnUsoError(ocupacion);
    }
    final AppDatabase db;
    try {
      // Sección 7, punto 8: si el esquema va a migrar, primero se copia la base.
      if (rutas.base.existsSync()) {
        respaldoAntesDeMigrar(
          rutas: rutas,
          versionActualDeLaBase: versionEsquemaDe(rutas.base, llave),
          versionObjetivo: versionEsquema,
          ahora: _reloj(),
        );
      }
    } on Object {
      enUso.soltar();
      llave.fillRange(0, llave.length, 0);
      rethrow;
    }
    db = AppDatabase.cifrada(rutas.base, llave, versionEsquema: versionEsquema, pasos: pasos);
    try {
      // Primera consulta: abre el archivo, aplica la llave y comprueba el cifrado.
      await db.customSelect('SELECT count(*) FROM sqlite_master').get();
    } on Object {
      await db.close();
      enUso.soltar();
      llave.fillRange(0, llave.length, 0);
      rethrow;
    }
    return SesionAbierta._(db, llave);
  }

  void _apartarBaseHuerfana() {
    final sello = _reloj()
        .toUtc()
        .toIso8601String()
        .replaceAll(RegExp('[^0-9]'), '')
        .substring(0, 14);
    final destino = File('${rutas.base.path}.sin_llaves_$sello');
    rutas.base.renameSync(destino.path);
  }

  void _exigirFortaleza(String contrasena) {
    final fortaleza = evaluarFortaleza(contrasena);
    if (!fortaleza.aceptable) {
      throw ContrasenaDebil(fortaleza.consejo ?? 'La contraseña no es suficientemente fuerte.');
    }
  }
}
