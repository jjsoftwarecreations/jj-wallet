import '../datos/base/app_database.dart';

/// Claves conocidas de la tabla `ajustes`.
abstract final class ClavesAjuste {
  static const dispositivoId = 'dispositivo_id';
  static const minutosBloqueo = 'minutos_bloqueo';

  /// Primer mes que la persona registra en la app (`AAAA-MM`).
  static const mesArranque = 'mes_arranque';
  static const asistenteCompletado = 'asistente_completado';

  /// Última cuenta usada al registrar en un libro (5: «recuerda el último por libro»).
  static String ultimaCuenta(String libroId) => 'ultima_cuenta.$libroId';

  /// Momento del último respaldo manual (ISO 8601, UTC).
  static const ultimoRespaldo = 'ultimo_respaldo';

  /// Último separador elegido al exportar a CSV (`coma` o `puntoYComa`).
  static const separadorCsv = 'separador_csv';

  /// Animaciones y efectos del estilo hacker (Hito 20): `0` apagados; sin valor, encendidos.
  static const efectos = 'efectos';
}

/// Acceso a la tabla `ajustes`.
final class RepositorioAjustes {
  const RepositorioAjustes(this._db);

  final AppDatabase _db;

  static const minutosBloqueoPredeterminado = 5;
  static const minutosBloqueoMinimo = 1;
  static const minutosBloqueoMaximo = 30;

  Future<String?> leer(String clave) async {
    final fila = await (_db.select(
      _db.ajustes,
    )..where((a) => a.clave.equals(clave))).getSingleOrNull();
    return fila?.valor;
  }

  Future<void> guardar(String clave, String valor) => _db
      .into(_db.ajustes)
      .insertOnConflictUpdate(AjustesCompanion.insert(clave: clave, valor: valor));

  /// Minutos sin actividad antes del bloqueo automático (de 1 a 30; 5 por defecto).
  Future<int> minutosBloqueo() async {
    final valor = int.tryParse(await leer(ClavesAjuste.minutosBloqueo) ?? '');
    if (valor == null || valor < minutosBloqueoMinimo || valor > minutosBloqueoMaximo) {
      return minutosBloqueoPredeterminado;
    }
    return valor;
  }

  Future<void> fijarMinutosBloqueo(int minutos) {
    if (minutos < minutosBloqueoMinimo || minutos > minutosBloqueoMaximo) {
      throw ArgumentError.value(minutos, 'minutos', 'Debe estar entre 1 y 30.');
    }
    return guardar(ClavesAjuste.minutosBloqueo, '$minutos');
  }

  Future<String?> ultimaCuenta(String libroId) => leer(ClavesAjuste.ultimaCuenta(libroId));

  Future<void> recordarCuenta(String libroId, String cuentaId) =>
      guardar(ClavesAjuste.ultimaCuenta(libroId), cuentaId);

  /// Enciende o apaga las animaciones y los efectos (cursor, escáner, cifras que se descifran).
  Future<void> fijarEfectos({required bool encendidos}) =>
      guardar(ClavesAjuste.efectos, encendidos ? '1' : '0');

  /// Valor de un ajuste que se actualiza en vivo.
  Stream<String?> observar(String clave) => (_db.select(
    _db.ajustes,
  )..where((a) => a.clave.equals(clave))).watchSingleOrNull().map((fila) => fila?.valor);

  Future<void> registrarRespaldo(DateTime momento) =>
      guardar(ClavesAjuste.ultimoRespaldo, momento.toUtc().toIso8601String());
}
