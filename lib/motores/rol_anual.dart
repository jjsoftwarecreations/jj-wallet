import '../core/dinero.dart';
import '../core/tasa.dart';
import '../core/tipos.dart';

/// Un concepto del rol de pagos (5.3).
final class ConceptoRol {
  const ConceptoRol({
    required this.nombre,
    required this.tipo,
    required this.base,
    this.valor = 0,
    this.enRol = true,
  });

  final String nombre;
  final TipoConceptoRol tipo;
  final BaseCalculoRol base;

  /// Centavos si la base es [BaseCalculoRol.fijo]; ppm si es [BaseCalculoRol.porcentajeHaber];
  /// sin uso en las divisiones entre 12.
  final int valor;

  /// `true` si forma parte del pago mensual: un descuento que se resta en el rol o un ingreso que
  /// se cobra con el sueldo. `false`: se paga o se cobra por fuera y no cambia el sueldo sugerido.
  final bool enRol;
}

/// Datos de un rol anual: haber mensual, SBU y conceptos.
final class DatosRol {
  const DatosRol({
    required this.anio,
    required this.haber,
    required this.sbu,
    required this.conceptos,
  });

  final int anio;
  final Dinero haber;

  /// Salario básico unificado que usa el rol de ese año.
  final Dinero sbu;
  final List<ConceptoRol> conceptos;
}

/// Un concepto con su monto calculado.
final class LineaRol {
  const LineaRol(this.concepto, this.monto);

  final ConceptoRol concepto;
  final Dinero monto;
}

/// Resultado del rol de un mes.
final class CalculoRol {
  const CalculoRol({
    required this.haber,
    required this.lineas,
    required this.ingresosEnRol,
    required this.descuentosEnRol,
    required this.ingresosFuera,
    required this.descuentosFuera,
  });

  final Dinero haber;
  final List<LineaRol> lineas;
  final Dinero ingresosEnRol;
  final Dinero descuentosEnRol;

  /// Ingresos que se cobran aparte (no entran en el sueldo sugerido).
  final Dinero ingresosFuera;

  /// Descuentos que se pagan por fuera (no se restan en el rol).
  final Dinero descuentosFuera;

  /// Ingreso sugerido del mes = haber + ingresos en rol − descuentos en rol (5.3).
  Dinero get ingresoSugerido => haber + ingresosEnRol - descuentosEnRol;
}

/// Monto de un concepto con el haber y el SBU dados. Todo el redondeo pasa por `Dinero`
/// (medio hacia arriba al centavo).
Dinero montoConcepto(ConceptoRol concepto, {required Dinero haber, required Dinero sbu}) =>
    switch (concepto.base) {
      BaseCalculoRol.fijo => Dinero.centavos(concepto.valor),
      BaseCalculoRol.porcentajeHaber => haber.porTasa(Tasa.ppm(concepto.valor)),
      BaseCalculoRol.haberDiv12 => haber.porFraccion(1, 12),
      BaseCalculoRol.sbuDiv12 => sbu.porFraccion(1, 12),
    };

/// Calcula el rol de un mes. Como todo depende del haber y del SBU, cambiar cualquiera de los dos
/// recalcula todos los conceptos.
CalculoRol calcularRol(DatosRol rol) {
  final lineas = [
    for (final c in rol.conceptos) LineaRol(c, montoConcepto(c, haber: rol.haber, sbu: rol.sbu)),
  ];
  Dinero total({required TipoConceptoRol tipo, required bool enRol}) => Dinero.suma(
    lineas.where((l) => l.concepto.tipo == tipo && l.concepto.enRol == enRol).map((l) => l.monto),
  );
  return CalculoRol(
    haber: rol.haber,
    lineas: lineas,
    ingresosEnRol: total(tipo: TipoConceptoRol.ingreso, enRol: true),
    descuentosEnRol: total(tipo: TipoConceptoRol.descuento, enRol: true),
    ingresosFuera: total(tipo: TipoConceptoRol.ingreso, enRol: false),
    descuentosFuera: total(tipo: TipoConceptoRol.descuento, enRol: false),
  );
}

/// Conceptos por defecto (5.3), editables. Los descuentos fijos empiezan en $0: la persona ingresa
/// sus montos.
const conceptosPredeterminados = [
  ConceptoRol(
    nombre: 'Seguridad social',
    tipo: TipoConceptoRol.descuento,
    base: BaseCalculoRol.porcentajeHaber,
    valor: 94500,
  ),
  ConceptoRol(
    nombre: 'Décimo tercero',
    tipo: TipoConceptoRol.ingreso,
    base: BaseCalculoRol.haberDiv12,
  ),
  ConceptoRol(
    nombre: 'Décimo cuarto',
    tipo: TipoConceptoRol.ingreso,
    base: BaseCalculoRol.sbuDiv12,
  ),
  ConceptoRol(
    nombre: 'Fondos de reserva',
    tipo: TipoConceptoRol.ingreso,
    base: BaseCalculoRol.porcentajeHaber,
    valor: 83300,
  ),
  ConceptoRol(nombre: 'Cooperativa', tipo: TipoConceptoRol.descuento, base: BaseCalculoRol.fijo),
  ConceptoRol(nombre: 'Vivienda', tipo: TipoConceptoRol.descuento, base: BaseCalculoRol.fijo),
  ConceptoRol(nombre: 'Gimnasio', tipo: TipoConceptoRol.descuento, base: BaseCalculoRol.fijo),
  ConceptoRol(nombre: 'Seguro de vida', tipo: TipoConceptoRol.descuento, base: BaseCalculoRol.fijo),
  ConceptoRol(
    nombre: 'Fondo solidario',
    tipo: TipoConceptoRol.descuento,
    base: BaseCalculoRol.fijo,
  ),
];
