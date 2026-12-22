/// Enumeraciones del dominio. Cada valor tiene el [codigo] que se guarda en la base (sección 6);
/// así el nombre en Dart puede seguir las convenciones del lenguaje sin cambiar los datos.
abstract interface class ConCodigo {
  String get codigo;
}

/// Busca el valor cuyo código es [codigo]; lanza [ArgumentError] si no existe.
T porCodigo<T extends ConCodigo>(List<T> valores, String codigo) => valores.firstWhere(
  (v) => v.codigo == codigo,
  orElse: () => throw ArgumentError.value(codigo, 'codigo', 'Código desconocido'),
);

enum TipoLibro implements ConCodigo {
  personal('personal'),
  negocio('negocio');

  const TipoLibro(this.codigo);
  @override
  final String codigo;
}

enum TipoCuenta implements ConCodigo {
  banco('banco'),
  efectivo('efectivo'),
  tarjetaCredito('tarjeta_credito'),
  ahorro('ahorro');

  const TipoCuenta(this.codigo);
  @override
  final String codigo;
}

enum TipoCategoria implements ConCodigo {
  gasto('gasto'),
  ingreso('ingreso');

  const TipoCategoria(this.codigo);
  @override
  final String codigo;
}

enum TipoPerfil implements ConCodigo {
  mascota('mascota'),
  vehiculo('vehiculo'),
  otro('otro');

  const TipoPerfil(this.codigo);
  @override
  final String codigo;
}

/// Tipos de movimiento (5.2). Solo [aporte] y [retiro] cruzan libros.
enum TipoMovimiento implements ConCodigo {
  gasto('gasto'),
  ingreso('ingreso'),
  transferencia('transferencia'),
  aporte('aporte'),
  retiro('retiro'),
  pagoCapital('pago_capital'),
  ajuste('ajuste');

  const TipoMovimiento(this.codigo);
  @override
  final String codigo;

  /// Cuenta como gasto o ingreso en presupuestos y en el resultado del libro.
  bool get cuentaEnResultado => this == gasto || this == ingreso;
}

enum TipoConceptoRol implements ConCodigo {
  ingreso('ingreso'),
  descuento('descuento');

  const TipoConceptoRol(this.codigo);
  @override
  final String codigo;
}

/// Base de cálculo de un concepto del rol (5.3).
enum BaseCalculoRol implements ConCodigo {
  fijo('fijo'),
  porcentajeHaber('porcentaje_haber'),
  haberDiv12('haber_div_12'),
  sbuDiv12('sbu_div_12');

  const BaseCalculoRol(this.codigo);
  @override
  final String codigo;
}

enum EstadoOcurrencia implements ConCodigo {
  pendiente('pendiente'),
  pagado('pagado'),
  omitido('omitido');

  const EstadoOcurrencia(this.codigo);
  @override
  final String codigo;
}

/// Convención de cálculo de intereses del préstamo (5.4).
enum ConvencionInteres implements ConCodigo {
  mensual30360('mensual_30_360'),
  diasReales360('dias_reales_360'),
  diasReales365('dias_reales_365');

  const ConvencionInteres(this.codigo);
  @override
  final String codigo;
}

enum FuenteTabla implements ConCodigo {
  calculada('calculada'),
  importada('importada');

  const FuenteTabla(this.codigo);
  @override
  final String codigo;
}

/// Estado de una cuota (préstamo o diferido).
enum EstadoCuota implements ConCodigo {
  pendiente('pendiente'),
  pagada('pagada');

  const EstadoCuota(this.codigo);
  @override
  final String codigo;
}
