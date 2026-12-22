import 'package:jj_wallet/core/resultado.dart';
import 'package:test/test.dart';

void main() {
  const error = ErrorEntrada('codigo_prueba', 'Mensaje de prueba.');

  test('Exito expone el valor y se puede transformar', () {
    const Resultado<int> r = Exito(21);
    expect(r.esExito, isTrue);
    expect(r.valorONulo, 21);
    expect(r.errorONulo, isNull);
    expect(r.valorOLanzar, 21);
    expect(r.mapear((v) => v * 2), const Exito(42));
    expect(r.toString(), 'Exito(21)');
  });

  test('Fallo expone el error, lo conserva al transformar y lo lanza', () {
    const Resultado<int> r = Fallo(error);
    expect(r.esExito, isFalse);
    expect(r.valorONulo, isNull);
    expect(r.errorONulo, error);
    expect(r.mapear((v) => '$v'), const Fallo<String>(error));
    expect(() => r.valorOLanzar, throwsA(error));
    expect(r.toString(), 'Fallo(codigo_prueba)');
  });

  test('igualdad por valor', () {
    expect(const Exito(1), const Exito(1));
    expect(const Exito(1).hashCode, const Exito(1).hashCode);
    expect(
      const Fallo<int>(error),
      const Fallo<int>(ErrorEntrada('codigo_prueba', 'Mensaje de prueba.')),
    );
    expect(const Fallo<int>(error).hashCode, const Fallo<int>(error).hashCode);
    expect(error == const ErrorEntrada('otro', 'Mensaje de prueba.'), isFalse);
  });

  test('el texto técnico del error no incluye el mensaje (puede citar montos)', () {
    expect(error.toString(), 'ErrorEntrada(codigo_prueba)');
    expect(error.hashCode, const ErrorEntrada('codigo_prueba', 'Mensaje de prueba.').hashCode);
  });
}
