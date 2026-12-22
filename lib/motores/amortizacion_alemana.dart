import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tasa.dart';
import '../core/tipos.dart';

/// Datos de un préstamo para calcular su tabla (5.4).
final class DatosPrestamo {
  const DatosPrestamo({
    required this.monto,
    required this.tasaAnual,
    required this.plazoMeses,
    required this.fechaDesembolso,
    required this.fechaPrimeraCuota,
    this.convencion = ConvencionInteres.mensual30360,
    this.segurosPorCuota = Dinero.cero,
  });

  final Dinero monto;
  final Tasa tasaAnual;
  final int plazoMeses;
  final Fecha fechaDesembolso;

  /// Las demás cuotas vencen el mismo día de los meses siguientes (o el último día del mes, si
  /// ese día no existe).
  final Fecha fechaPrimeraCuota;
  final ConvencionInteres convencion;

  /// Desgravamen, incendio y otros seguros que se suman a cada cuota.
  final Dinero segurosPorCuota;
}

/// Una cuota de la tabla, calculada o importada del banco.
final class Cuota {
  const Cuota({
    required this.numero,
    required this.fechaVencimiento,
    required this.capital,
    required this.interes,
    required this.saldoDespues,
    this.seguros = Dinero.cero,
  });

  final int numero;
  final Fecha fechaVencimiento;
  final Dinero capital;
  final Dinero interes;
  final Dinero seguros;

  /// Deuda que queda después de pagar esta cuota.
  final Dinero saldoDespues;

  Dinero get total => capital + interes + seguros;

  @override
  bool operator ==(Object other) =>
      other is Cuota &&
      other.numero == numero &&
      other.fechaVencimiento == fechaVencimiento &&
      other.capital == capital &&
      other.interes == interes &&
      other.seguros == seguros &&
      other.saldoDespues == saldoDespues;

  @override
  int get hashCode =>
      Object.hash(numero, fechaVencimiento, capital, interes, seguros, saldoDespues);

  @override
  String toString() =>
      'Cuota $numero ($fechaVencimiento): capital $capital, interés $interes, seguros $seguros, '
      'saldo $saldoDespues';
}

/// Plazo máximo aceptado: 50 años.
const plazoMaximoMeses = 600;

/// Tabla de amortización alemana (5.4): capital constante (`monto ÷ plazo`, el residuo en la
/// última cuota) e interés sobre el saldo pendiente según la [DatosPrestamo.convencion]:
/// - `mensual_30_360`: tasa ÷ 12 en cada cuota, sin mirar los días.
/// - `dias_reales_360` y `dias_reales_365`: tasa × días ÷ 360 (o 365), contando los días desde el
///   vencimiento anterior (o desde el desembolso, en la primera cuota).
///
/// Cada interés se redondea al centavo (medio hacia arriba) por separado, como en una tabla
/// bancaria.
Resultado<List<Cuota>> calcularTablaAlemana(DatosPrestamo d) {
  if (!d.monto.esPositivo) {
    return const Fallo(ErrorValidacion('monto_invalido', 'El monto debe ser mayor que cero.'));
  }
  if (d.plazoMeses < 1 || d.plazoMeses > plazoMaximoMeses) {
    return const Fallo(
      ErrorValidacion('plazo_invalido', 'El plazo debe estar entre 1 y $plazoMaximoMeses meses.'),
    );
  }
  if (!d.fechaPrimeraCuota.esDespuesDe(d.fechaDesembolso)) {
    return const Fallo(
      ErrorValidacion('fechas_invalidas', 'La primera cuota debe vencer después del desembolso.'),
    );
  }
  if (d.segurosPorCuota.esNegativo) {
    return const Fallo(
      ErrorValidacion('seguros_invalidos', 'Los seguros no pueden ser negativos.'),
    );
  }

  final capitales = d.monto.repartir(d.plazoMeses);
  final cuotas = <Cuota>[];
  var saldo = d.monto;
  var anterior = d.fechaDesembolso;
  for (var i = 0; i < d.plazoMeses; i++) {
    final vencimiento = d.fechaPrimeraCuota.sumarMeses(i);
    final interes = switch (d.convencion) {
      ConvencionInteres.mensual30360 => saldo.porTasa(d.tasaAnual, 1, 12),
      ConvencionInteres.diasReales360 => saldo.porTasa(
        d.tasaAnual,
        anterior.diasHasta(vencimiento),
        360,
      ),
      ConvencionInteres.diasReales365 => saldo.porTasa(
        d.tasaAnual,
        anterior.diasHasta(vencimiento),
        365,
      ),
    };
    saldo -= capitales[i];
    cuotas.add(
      Cuota(
        numero: i + 1,
        fechaVencimiento: vencimiento,
        capital: capitales[i],
        interes: interes,
        seguros: d.segurosPorCuota,
        saldoDespues: saldo,
      ),
    );
    anterior = vencimiento;
  }
  return Exito(cuotas);
}

/// Totales de una tabla.
final class ResumenTabla {
  const ResumenTabla({
    required this.capital,
    required this.interes,
    required this.seguros,
    required this.cuotas,
  });

  factory ResumenTabla.de(List<Cuota> tabla) => ResumenTabla(
    capital: Dinero.suma(tabla.map((c) => c.capital)),
    interes: Dinero.suma(tabla.map((c) => c.interes)),
    seguros: Dinero.suma(tabla.map((c) => c.seguros)),
    cuotas: tabla.length,
  );

  final Dinero capital;
  final Dinero interes;
  final Dinero seguros;
  final int cuotas;

  /// Todo lo que se paga: capital + intereses + seguros.
  Dinero get total => capital + interes + seguros;
}

/// Cómo va un préstamo según las cuotas pagadas (Hito 13).
final class EstadoPrestamo {
  const EstadoPrestamo({
    required this.saldoPendiente,
    required this.capitalPagado,
    required this.interesPagado,
    required this.interesPorPagar,
    required this.segurosPagados,
    required this.segurosPorPagar,
    required this.cuotasPagadas,
    required this.cuotasTotales,
    this.proxima,
  });

  /// [pagadas]: números de las cuotas ya pagadas.
  factory EstadoPrestamo.de(List<Cuota> tabla, Set<int> pagadas) {
    Dinero suma(bool pagada, Dinero Function(Cuota c) campo) =>
        Dinero.suma(tabla.where((c) => pagadas.contains(c.numero) == pagada).map(campo));
    return EstadoPrestamo(
      saldoPendiente: suma(false, (c) => c.capital),
      capitalPagado: suma(true, (c) => c.capital),
      interesPagado: suma(true, (c) => c.interes),
      interesPorPagar: suma(false, (c) => c.interes),
      segurosPagados: suma(true, (c) => c.seguros),
      segurosPorPagar: suma(false, (c) => c.seguros),
      cuotasPagadas: tabla.where((c) => pagadas.contains(c.numero)).length,
      cuotasTotales: tabla.length,
      proxima: tabla.where((c) => !pagadas.contains(c.numero)).firstOrNull,
    );
  }

  /// Capital que todavía se debe.
  final Dinero saldoPendiente;
  final Dinero capitalPagado;
  final Dinero interesPagado;
  final Dinero interesPorPagar;
  final Dinero segurosPagados;
  final Dinero segurosPorPagar;
  final int cuotasPagadas;
  final int cuotasTotales;

  /// La primera cuota sin pagar; `null` si el préstamo está pagado.
  final Cuota? proxima;

  bool get pagado => proxima == null;
}

/// Problemas de coherencia de una tabla (sobre todo de una importada). Vacía si todo cuadra.
///
/// Revisa que las cuotas estén numeradas 1, 2, 3… sin saltos, que los vencimientos avancen, que
/// ningún monto sea negativo, que cada saldo sea el anterior menos el capital, que la tabla
/// termine en cero y, si se indica [monto], que la suma del capital sea igual a él.
List<String> revisarTabla(List<Cuota> tabla, {Dinero? monto}) {
  final problemas = <String>[];
  if (tabla.isEmpty) {
    return ['La tabla no tiene cuotas.'];
  }
  final capital = Dinero.suma(tabla.map((c) => c.capital));
  var saldoEsperado = monto ?? tabla.first.saldoDespues + tabla.first.capital;
  for (final (i, c) in tabla.indexed) {
    // Cada cuota sigue a la anterior: una que falta se avisa una vez, no en todas las siguientes.
    final esperada = i == 0 ? 1 : tabla[i - 1].numero + 1;
    if (c.numero != esperada) {
      problemas.add(switch (c.numero - esperada) {
        _ when i == 0 => 'La tabla empieza en la cuota ${c.numero}; debería empezar en la 1.',
        1 => 'Falta la cuota $esperada: después de la ${esperada - 1} viene la ${c.numero}.',
        > 1 =>
          'Faltan ${c.numero - esperada} cuotas (de la $esperada a la ${c.numero - 1}): después '
              'de la ${esperada - 1} viene la ${c.numero}.',
        _ =>
          'La cuota ${c.numero} está repetida o fuera de orden: después de la ${esperada - 1} '
              'debería venir la $esperada.',
      });
    }
    if (i > 0 && !c.fechaVencimiento.esDespuesDe(tabla[i - 1].fechaVencimiento)) {
      problemas.add('La cuota ${c.numero} no vence después de la anterior.');
    } else if (i > 0) {
      // Tabla mensual (Hito 19): entre dos cuotas, un mes (con feriados y fines de semana, de 20
      // a 45 días). Si no, falta una fila o hay una fecha mal escrita.
      final anterior = tabla[i - 1];
      final dias = anterior.fechaVencimiento.diasHasta(c.fechaVencimiento);
      if (dias < 20 || dias > 45) {
        problemas.add(
          'Entre la cuota ${anterior.numero} (${anterior.fechaVencimiento.corta}) y la '
          '${c.numero} (${c.fechaVencimiento.corta}) pasan $dias días; en una tabla mensual '
          'son unos 30.',
        );
      }
    }
    if (c.capital.esNegativo || c.interes.esNegativo || c.seguros.esNegativo) {
      problemas.add('La cuota ${c.numero} tiene un monto negativo.');
    }
    saldoEsperado -= c.capital;
    if (c.saldoDespues != saldoEsperado) {
      problemas.add(
        'En la cuota ${c.numero} el saldo es ${c.saldoDespues.formatear()}; con el capital '
        'pagado debería ser ${saldoEsperado.formatear()}.',
      );
      saldoEsperado = c.saldoDespues;
    }
  }
  if (!tabla.last.saldoDespues.esCero) {
    problemas.add('La última cuota deja un saldo de ${tabla.last.saldoDespues.formatear()}.');
  }
  if (monto != null && capital != monto) {
    problemas.add(
      'El capital suma ${capital.formatear()} y el préstamo es de ${monto.formatear()}.',
    );
  }
  return problemas;
}

/// Qué no coincide en una cuota entre la tabla calculada y la del banco.
final class DiferenciaCuota {
  const DiferenciaCuota({required this.numero, this.calculada, this.banco});

  final int numero;

  /// `null` si esa cuota solo existe en la otra tabla.
  final Cuota? calculada;
  final Cuota? banco;

  /// Nombres de los campos que difieren (fecha, capital, interés, seguros, saldo).
  List<String> get campos {
    final a = calculada;
    final b = banco;
    if (a == null || b == null) {
      return const ['cuota'];
    }
    return [
      if (a.fechaVencimiento != b.fechaVencimiento) 'fecha',
      if (a.capital != b.capital) 'capital',
      if (a.interes != b.interes) 'interés',
      if (a.seguros != b.seguros) 'seguros',
      if (a.saldoDespues != b.saldoDespues) 'saldo',
    ];
  }

  /// Total de la cuota del banco menos el calculado (cero si falta alguna).
  Dinero get diferenciaTotal =>
      calculada == null || banco == null ? Dinero.cero : banco!.total - calculada!.total;
}

/// Compara cuota por cuota (por número). Vacía si coinciden al centavo y en fechas.
List<DiferenciaCuota> compararTablas(List<Cuota> calculada, List<Cuota> banco) {
  final porNumero = {for (final c in banco) c.numero: c};
  final numeros = {...calculada.map((c) => c.numero), ...porNumero.keys}.toList()..sort();
  final propias = {for (final c in calculada) c.numero: c};
  return [
    for (final n in numeros)
      if (propias[n] != porNumero[n])
        DiferenciaCuota(numero: n, calculada: propias[n], banco: porNumero[n]),
  ];
}
