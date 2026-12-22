import 'resultado.dart';
import 'texto.dart';

const _nombresMes = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const _nombresDia = ['lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'];

int _diasEnMes(int anio, int mes) => DateTime.utc(anio, mes + 1, 0).day;

/// Un día del calendario, sin hora ni zona horaria. Se guarda como `'AAAA-MM-DD'`.
final class Fecha implements Comparable<Fecha> {
  /// Fecha exacta; lanza [ArgumentError] si el día no existe (31 de febrero).
  Fecha(this.anio, this.mes, this.dia) {
    if (anio < 1 || anio > 9999 || mes < 1 || mes > 12 || dia < 1 || dia > _diasEnMes(anio, mes)) {
      throw ArgumentError('La fecha $anio-$mes-$dia no existe.');
    }
  }

  /// Día [dia] del mes, o el último día si el mes es más corto (corte 31 en febrero → 28/29).
  factory Fecha.ajustada(int anio, int mes, int dia) {
    final ultimo = _diasEnMes(anio, mes);
    return Fecha(anio, mes, dia > ultimo ? ultimo : dia);
  }

  factory Fecha.desdeDateTime(DateTime momento) => Fecha(momento.year, momento.month, momento.day);

  /// Hoy según el reloj local del equipo.
  factory Fecha.hoy() => Fecha.desdeDateTime(DateTime.now());

  final int anio;
  final int mes;
  final int dia;

  /// Interpreta `'AAAA-MM-DD'` (formato de la base de datos).
  static Resultado<Fecha> parsear(String texto) {
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(texto.trim());
    if (m != null) {
      final anio = int.parse(m.group(1)!);
      final mes = int.parse(m.group(2)!);
      final dia = int.parse(m.group(3)!);
      if (anio >= 1 && mes >= 1 && mes <= 12 && dia >= 1 && dia <= _diasEnMes(anio, mes)) {
        return Exito(Fecha(anio, mes, dia));
      }
    }
    return Fallo(ErrorEntrada('fecha_invalida', '«$texto» no es una fecha válida (AAAA-MM-DD).'));
  }

  DateTime get _utc => DateTime.utc(anio, mes, dia);

  Periodo get periodo => Periodo(anio, mes);

  bool get esUltimoDelMes => dia == _diasEnMes(anio, mes);

  /// 1 = lunes … 7 = domingo.
  int get diaDeSemana => _utc.weekday;

  Fecha sumarDias(int dias) => Fecha.desdeDateTime(_utc.add(Duration(days: dias)));

  /// Mismo día [meses] después; si no existe, el último día de ese mes (31/01 + 1 → 28/02).
  Fecha sumarMeses(int meses) {
    final destino = periodo.sumarMeses(meses);
    return Fecha.ajustada(destino.anio, destino.mes, dia);
  }

  /// Días desde esta fecha hasta [otra] (negativo si [otra] es anterior).
  int diasHasta(Fecha otra) => otra._utc.difference(_utc).inDays;

  bool esAntesDe(Fecha otra) => compareTo(otra) < 0;
  bool esDespuesDe(Fecha otra) => compareTo(otra) > 0;

  /// `'2026-09-28'`.
  String get iso => '${anio.toString().padLeft(4, '0')}-${_dos(mes)}-${_dos(dia)}';

  /// `'28/09/2026'`.
  String get corta => '${_dos(dia)}/${_dos(mes)}/$anio';

  /// `'lunes 28 de septiembre de 2026'`.
  String get larga => '${_nombresDia[diaDeSemana - 1]} $dia de ${_nombresMes[mes - 1]} de $anio';

  @override
  int compareTo(Fecha other) => anio != other.anio
      ? anio - other.anio
      : (mes != other.mes ? mes - other.mes : dia - other.dia);

  @override
  bool operator ==(Object other) =>
      other is Fecha && other.anio == anio && other.mes == mes && other.dia == dia;

  @override
  int get hashCode => Object.hash(anio, mes, dia);

  @override
  String toString() => iso;
}

/// Un mes del calendario (año-mes). Se guarda como `'AAAA-MM'`.
final class Periodo implements Comparable<Periodo> {
  Periodo(this.anio, this.mes) {
    if (anio < 1 || anio > 9999 || mes < 1 || mes > 12) {
      throw ArgumentError('El periodo $anio-$mes no existe.');
    }
  }

  factory Periodo.actual() => Fecha.hoy().periodo;

  final int anio;
  final int mes;

  /// Interpreta `'AAAA-MM'` (formato de la base de datos).
  static Resultado<Periodo> parsear(String texto) {
    final m = RegExp(r'^(\d{4})-(\d{2})$').firstMatch(texto.trim());
    if (m != null) {
      final anio = int.parse(m.group(1)!);
      final mes = int.parse(m.group(2)!);
      if (anio >= 1 && mes >= 1 && mes <= 12) {
        return Exito(Periodo(anio, mes));
      }
    }
    return Fallo(ErrorEntrada('periodo_invalido', '«$texto» no es un mes válido (AAAA-MM).'));
  }

  int get diasEnMes => _diasEnMes(anio, mes);

  Fecha get primerDia => Fecha(anio, mes, 1);
  Fecha get ultimoDia => Fecha(anio, mes, diasEnMes);

  /// El día [dia] de este mes, o el último si el mes es más corto.
  Fecha dia(int dia) => Fecha.ajustada(anio, mes, dia);

  Periodo sumarMeses(int meses) {
    final indice = anio * 12 + (mes - 1) + meses;
    return Periodo(indice ~/ 12, indice % 12 + 1);
  }

  Periodo get siguiente => sumarMeses(1);
  Periodo get anterior => sumarMeses(-1);

  /// Meses desde este periodo hasta [otro] (negativo si [otro] es anterior).
  int mesesHasta(Periodo otro) => (otro.anio * 12 + otro.mes) - (anio * 12 + mes);

  bool contiene(Fecha fecha) => fecha.anio == anio && fecha.mes == mes;

  /// `'2026-09'`.
  String get iso => '${anio.toString().padLeft(4, '0')}-${_dos(mes)}';

  /// `'septiembre 2026'`.
  String get nombre => '${_nombresMes[mes - 1]} $anio';

  @override
  int compareTo(Periodo other) => anio != other.anio ? anio - other.anio : mes - other.mes;

  @override
  bool operator ==(Object other) => other is Periodo && other.anio == anio && other.mes == mes;

  @override
  int get hashCode => Object.hash(anio, mes);

  @override
  String toString() => iso;
}

String _dos(int n) => n.toString().padLeft(2, '0');

/// Abreviaturas de los meses en español e inglés (las tres primeras letras).
const _meses = {
  'ene': 1,
  'jan': 1,
  'feb': 2,
  'mar': 3,
  'abr': 4,
  'apr': 4,
  'may': 5,
  'jun': 6,
  'jul': 7,
  'ago': 8,
  'aug': 8,
  'sep': 9,
  'set': 9,
  'oct': 10,
  'nov': 11,
  'dic': 12,
  'dec': 12,
};

/// Fecha escrita por la persona o leída de un archivo del banco, o `null` si no lo es. Acepta
/// `2027-01-15` y `2027/01/15` (con o sin hora; así imprimen algunos bancos), `15/01/2027`,
/// `15-01-2027`, `15.01.2027`,
/// `15/01/27` y `15-ene-2027` o `15 enero 2027`. Salvo cuando empieza por el año, el día va primero
/// (como en Ecuador).
Fecha? leerFecha(String texto) {
  final t = normalizarBusqueda(texto);
  int? anio;
  int? mes;
  int? dia;
  if (RegExp(r'^(\d{4})([-/])(\d{1,2})\2(\d{1,2})(?:[ t].*)?$').firstMatch(t) case final m?) {
    (anio, mes, dia) = (int.parse(m[1]!), int.parse(m[3]!), int.parse(m[4]!));
  } else if (RegExp(r'^(\d{1,2})[/.-](\d{1,2})[/.-](\d{2}|\d{4})$').firstMatch(t) case final m?) {
    (anio, mes, dia) = (int.parse(m[3]!), int.parse(m[2]!), int.parse(m[1]!));
  } else if (RegExp(r'^(\d{1,2})[ /.-]+(?:de )?([a-z]{3,})\.?[ /.-]+(?:de )?(\d{2}|\d{4})$')
          .firstMatch(t)
      case final m?) {
    (anio, mes, dia) = (int.parse(m[3]!), _meses[m[2]!.substring(0, 3)], int.parse(m[1]!));
  }
  if (anio == null || mes == null || dia == null) {
    return null;
  }
  if (anio < 100) {
    anio += 2000;
  }
  final iso =
      '${anio.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}-'
      '${dia.toString().padLeft(2, '0')}';
  return Fecha.parsear(iso).valorONulo;
}
