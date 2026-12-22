import 'package:jj_wallet/core/texto.dart';
import 'package:test/test.dart';

void main() {
  test('normaliza: minúsculas, sin tildes ni espacios sobrantes', () {
    expect(normalizarBusqueda('  Vehículo '), 'vehiculo');
    expect(normalizarBusqueda('EDUCACIÓN'), 'educacion');
    expect(normalizarBusqueda('Pingüino  Ñandú'), 'pinguino nandu');
  });

  test('coincide por prefijo del nombre o de una palabra, sin tildes (5: «gas» → Gasolina)', () {
    expect(coincidePorPrefijo('Gasolina', 'gas'), isTrue);
    expect(coincidePorPrefijo('Gasolina', 'GAS'), isTrue);
    expect(coincidePorPrefijo('Vehículo', 'vehi'), isTrue);
    expect(coincidePorPrefijo('Vehículo', 'vehí'), isTrue);
    expect(coincidePorPrefijo('Minivan Familiar', 'fami'), isTrue);
    expect(coincidePorPrefijo('Servicios (luz, agua, internet)', 'agua'), isTrue);
    expect(coincidePorPrefijo('Gasolina', 'lina'), isFalse, reason: 'no busca en medio de palabra');
    expect(coincidePorPrefijo('Gasolina', '  '), isFalse);
  });

  test('ordena primero lo que empieza con la consulta y conserva el orden original', () {
    final nombres = ['Servicios básicos', 'Salud', 'Supermercado', 'Casa y hogar', 'Seguros'];
    expect(ordenarPorCoincidencia(nombres, (n) => n, 's'), [
      'Servicios básicos',
      'Salud',
      'Supermercado',
      'Seguros',
    ]);
    expect(ordenarPorCoincidencia(['Pareja', 'Comisiones bancarias', 'Banco'], (n) => n, 'ban'), [
      'Banco',
      'Comisiones bancarias',
    ]);
  });
}
