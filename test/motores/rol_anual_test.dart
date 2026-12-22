import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/motores/rol_anual.dart';
import 'package:test/test.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

DatosRol rol(int haber, {int sbu = 46000, List<ConceptoRol>? conceptos}) => DatosRol(
  anio: 2026,
  haber: d(haber),
  sbu: d(sbu),
  conceptos: conceptos ?? conceptosPredeterminados,
);

Map<String, int> montos(CalculoRol c) => {
  for (final l in c.lineas) l.concepto.nombre: l.monto.centavos,
};

void main() {
  group('fixture 10.2 (ejemplo de la especificación)', () {
    test(r'haber $1,350.00 y SBU $460.00', () {
      final m = montos(calcularRol(rol(135000)));
      expect(m['Seguridad social'], 12758); // 9,45 % = 127,575 → 127,58
      expect(m['Décimo tercero'], 11250); // haber ÷ 12 = 112,50
      expect(m['Fondos de reserva'], 11246); // 8,33 % = 112,455 → 112,46
      expect(m['Décimo cuarto'], 3833); // SBU ÷ 12 = 38,333 → 38,33
    });

    test(r'cambiar el haber a $1,600.00 recalcula todos los conceptos', () {
      final m = montos(calcularRol(rol(160000)));
      expect(m['Seguridad social'], 15120);
      expect(m['Décimo tercero'], 13333);
      expect(m['Fondos de reserva'], 13328);
      expect(m['Décimo cuarto'], 3833, reason: 'el décimo cuarto depende del SBU, no del haber');
    });
  });

  test('ingreso sugerido = haber + ingresos en rol − descuentos en rol', () {
    final conceptos = [
      ...conceptosPredeterminados.where((c) => c.base != BaseCalculoRol.fijo),
      const ConceptoRol(
        nombre: 'Cooperativa',
        tipo: TipoConceptoRol.descuento,
        base: BaseCalculoRol.fijo,
        valor: 1500,
      ),
      const ConceptoRol(
        nombre: 'Gimnasio',
        tipo: TipoConceptoRol.descuento,
        base: BaseCalculoRol.fijo,
        valor: 4000,
      ),
    ];
    final c = calcularRol(rol(135000, conceptos: conceptos));
    expect(c.ingresosEnRol, d(11250 + 3833 + 11246));
    expect(c.descuentosEnRol, d(12758 + 1500 + 4000));
    expect(c.ingresoSugerido, d(135000 + 26329 - 18258));
    expect(c.ingresoSugerido, d(143071));
  });

  test('lo que va por fuera del rol no cambia el sueldo sugerido', () {
    final conceptos = [
      const ConceptoRol(
        nombre: 'Décimo tercero',
        tipo: TipoConceptoRol.ingreso,
        base: BaseCalculoRol.haberDiv12,
        enRol: false,
      ),
      const ConceptoRol(
        nombre: 'Seguro de vida',
        tipo: TipoConceptoRol.descuento,
        base: BaseCalculoRol.fijo,
        valor: 6000,
        enRol: false,
      ),
      const ConceptoRol(
        nombre: 'Seguridad social',
        tipo: TipoConceptoRol.descuento,
        base: BaseCalculoRol.porcentajeHaber,
        valor: 94500,
      ),
    ];
    final c = calcularRol(rol(135000, conceptos: conceptos));
    expect(c.ingresoSugerido, d(135000 - 12758));
    expect(c.ingresosFuera, d(11250));
    expect(c.descuentosFuera, d(6000));
  });

  test('conceptos por defecto: los de 5.3, con descuentos fijos en cero', () {
    expect(conceptosPredeterminados.map((c) => c.nombre), [
      'Seguridad social',
      'Décimo tercero',
      'Décimo cuarto',
      'Fondos de reserva',
      'Cooperativa',
      'Vivienda',
      'Gimnasio',
      'Seguro de vida',
      'Fondo solidario',
    ]);
    final fijos = conceptosPredeterminados.where((c) => c.base == BaseCalculoRol.fijo);
    expect(fijos.every((c) => c.tipo == TipoConceptoRol.descuento && c.valor == 0), isTrue);
    expect(conceptosPredeterminados.every((c) => c.enRol), isTrue);
  });

  test('sin conceptos, el sueldo sugerido es el haber', () {
    final c = calcularRol(rol(135000, conceptos: const []));
    expect(c.lineas, isEmpty);
    expect(c.ingresoSugerido, d(135000));
    expect(c.haber, d(135000));
  });
}
