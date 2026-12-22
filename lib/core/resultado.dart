/// Resultado de una operación que puede fallar por una causa de negocio esperada.
///
/// Los errores de programación (un argumento imposible) siguen lanzando excepciones; `Resultado`
/// es para lo que el usuario puede provocar y la UI debe explicar (un monto mal escrito, etc.).
sealed class Resultado<T> {
  const Resultado();

  bool get esExito => this is Exito<T>;

  /// El valor si hubo éxito, o `null`.
  T? get valorONulo => switch (this) {
    Exito<T>(:final valor) => valor,
    Fallo<T>() => null,
  };

  /// El error si falló, o `null`.
  ErrorDominio? get errorONulo => switch (this) {
    Exito<T>() => null,
    Fallo<T>(:final error) => error,
  };

  /// El valor si hubo éxito; si no, lanza el [ErrorDominio].
  T get valorOLanzar => switch (this) {
    Exito<T>(:final valor) => valor,
    Fallo<T>(:final error) => throw error,
  };

  /// Transforma el valor si hubo éxito; conserva el error si falló.
  Resultado<R> mapear<R>(R Function(T valor) transformar) => switch (this) {
    Exito<T>(:final valor) => Exito(transformar(valor)),
    Fallo<T>(:final error) => Fallo(error),
  };
}

final class Exito<T> extends Resultado<T> {
  const Exito(this.valor);

  final T valor;

  @override
  bool operator ==(Object other) => other is Exito<T> && other.valor == valor;

  @override
  int get hashCode => Object.hash(Exito, valor);

  @override
  String toString() => 'Exito($valor)';
}

final class Fallo<T> extends Resultado<T> {
  const Fallo(this.error);

  final ErrorDominio error;

  @override
  bool operator ==(Object other) => other is Fallo<T> && other.error == error;

  @override
  int get hashCode => Object.hash(Fallo, error);

  @override
  String toString() => 'Fallo(${error.codigo})';
}

/// Error de dominio con un código estable (para pruebas y logs) y un mensaje humano en español.
abstract base class ErrorDominio implements Exception {
  const ErrorDominio(this.codigo, this.mensaje);

  /// Identificador estable, sin datos sensibles. Apto para el log técnico.
  final String codigo;

  /// Texto para mostrar a la persona. Puede citar lo que escribió; no va al log.
  final String mensaje;

  @override
  bool operator ==(Object other) =>
      other is ErrorDominio &&
      other.runtimeType == runtimeType &&
      other.codigo == codigo &&
      other.mensaje == mensaje;

  @override
  int get hashCode => Object.hash(runtimeType, codigo, mensaje);

  @override
  String toString() => '$runtimeType($codigo)';
}

/// Lo que escribió el usuario no se puede interpretar (monto, tasa, fecha…).
final class ErrorEntrada extends ErrorDominio {
  const ErrorEntrada(super.codigo, super.mensaje);
}

/// Los datos no cumplen una regla de negocio (nombre repetido, falta el día de corte…).
final class ErrorValidacion extends ErrorDominio {
  const ErrorValidacion(super.codigo, super.mensaje);
}
