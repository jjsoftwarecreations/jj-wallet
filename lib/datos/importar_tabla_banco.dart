import 'dart:convert';
import 'dart:typed_data';

import 'package:csv/csv.dart';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/texto.dart';
import '../motores/amortizacion_alemana.dart';

/// Texto de un archivo del banco: UTF-8 (con o sin BOM) o, si no es UTF-8 válido, Latin-1
/// (lo que suele exportar Excel en Windows).
String decodificarArchivo(Uint8List bytes) {
  try {
    final texto = utf8.decode(bytes);
    return texto.startsWith('﻿') ? texto.substring(1) : texto;
  } on FormatException {
    return latin1.decode(bytes);
  }
}

/// Separador de campos del CSV del banco.
enum SeparadorImportacion {
  automatico(null, 'Automático'),
  puntoYComa(';', 'Punto y coma (;)'),
  coma(',', 'Coma (,)'),
  tabulador('\t', 'Tabulador');

  const SeparadorImportacion(this.caracter, this.etiqueta);

  final String? caracter;
  final String etiqueta;
}

/// Filas del CSV como texto, sin espacios sobrantes y sin filas vacías.
List<List<String>> leerFilasCsv(
  String texto, {
  SeparadorImportacion separador = SeparadorImportacion.automatico,
}) {
  final csv = Csv(
    fieldDelimiter: separador.caracter ?? ',',
    autoDetect: separador.caracter == null,
  );
  return [
    for (final fila in csv.decode(texto))
      if (fila.any((c) => '$c'.trim().isNotEmpty)) [for (final c in fila) '$c'.trim()],
  ];
}

/// Lo que puede ser una columna de la tabla del banco.
enum CampoTabla {
  numero('N.º de cuota'),
  fecha('Vencimiento'),
  capital('Capital'),
  interes('Interés'),
  seguros('Seguro o cargo'),
  dividendo('Dividendo'),
  total('Cuota total'),
  saldo('Saldo');

  const CampoTabla(this.etiqueta);

  final String etiqueta;

  /// Sin estos tres no se puede armar la tabla.
  static const obligatorios = {fecha, capital, interes};
}

/// Qué es cada columna del CSV (`null` = se ignora) y si la primera fila es el encabezado.
/// Varias columnas pueden ser «Seguro» (desgravamen, incendio…): se suman.
final class MapeoColumnas {
  const MapeoColumnas(this.porColumna, {this.conEncabezado = true});

  final List<CampoTabla?> porColumna;
  final bool conEncabezado;

  List<int> columnasDe(CampoTabla campo) => [
    for (final (i, c) in porColumna.indexed)
      if (c == campo) i,
  ];

  MapeoColumnas conColumna(int columna, CampoTabla? campo) => MapeoColumnas([
    for (final (i, c) in porColumna.indexed) i == columna ? campo : c,
  ], conEncabezado: conEncabezado);

  MapeoColumnas conPrimeraFilaComoEncabezado(bool valor) =>
      MapeoColumnas(porColumna, conEncabezado: valor);

  /// Error si falta un campo obligatorio o si uno que no es «Seguro» está en dos columnas.
  ErrorValidacion? validar() {
    for (final campo in CampoTabla.obligatorios) {
      if (columnasDe(campo).isEmpty) {
        return ErrorValidacion('falta_columna', 'Indica qué columna es «${campo.etiqueta}».');
      }
    }
    for (final campo in CampoTabla.values) {
      if (campo != CampoTabla.seguros && columnasDe(campo).length > 1) {
        return ErrorValidacion(
          'columna_repetida',
          '«${campo.etiqueta}» está en más de una columna.',
        );
      }
    }
    return null;
  }
}

/// Propone un mapeo mirando los nombres del encabezado y, si no hay encabezado, el contenido.
MapeoColumnas adivinarMapeo(List<List<String>> filas) {
  if (filas.isEmpty) {
    return const MapeoColumnas([]);
  }
  final columnas = filas.map((f) => f.length).reduce((a, b) => a > b ? a : b);
  final primera = filas.first;
  final conEncabezado = !primera.any((c) => leerFecha(c) != null);
  final porColumna = List<CampoTabla?>.filled(columnas, null);
  if (conEncabezado) {
    for (final (i, nombre) in primera.indexed) {
      final campo = _campoPorNombre(normalizarBusqueda(nombre));
      final unico = campo == CampoTabla.seguros || !porColumna.contains(campo);
      if (campo != null && unico) {
        porColumna[i] = campo;
      }
    }
    // «Dividendo» es capital + interés solo si hay además una cuota total; si no, es la cuota.
    final dividendo = porColumna.indexOf(CampoTabla.dividendo);
    if (dividendo >= 0 && !porColumna.contains(CampoTabla.total)) {
      porColumna[dividendo] = CampoTabla.total;
    }
    return MapeoColumnas(porColumna, conEncabezado: true);
  }
  // Sin encabezado solo se reconocen la fecha y el número de cuota; los montos los elige la
  // persona.
  for (var i = 0; i < columnas; i++) {
    final valores = [for (final f in filas) i < f.length ? f[i] : ''];
    if (!porColumna.contains(CampoTabla.fecha) && valores.every((v) => leerFecha(v) != null)) {
      porColumna[i] = CampoTabla.fecha;
    } else if (!porColumna.contains(CampoTabla.numero) &&
        [for (final (n, v) in valores.indexed) int.tryParse(v) == n + 1].every((b) => b)) {
      porColumna[i] = CampoTabla.numero;
    }
  }
  return MapeoColumnas(porColumna, conEncabezado: false);
}

/// Quita las filas de título que algunos bancos ponen antes del encabezado: busca, en las primeras
/// 30 filas, la primera que nombra la fecha, el capital y el interés. Si no la encuentra, deja las
/// filas como están (sin encabezado, o para mapear a mano).
({List<List<String>> filas, int quitadas}) desdeElEncabezado(List<List<String>> filas) {
  for (var i = 0; i < filas.length && i < 30; i++) {
    final campos = {for (final c in filas[i]) _campoPorNombre(normalizarBusqueda(c))};
    if (CampoTabla.obligatorios.every(campos.contains)) {
      return (filas: filas.sublist(i), quitadas: i);
    }
  }
  return (filas: filas, quitadas: 0);
}

/// Qué es una columna por su nombre. Reconoce los nombres de la plantilla y las abreviaturas de
/// los bancos (Hito 19): `SLDO.CAPITAL`, `DIVIDENDO`, `S.DESG`, `S.INC`, `COM.ADM`, `MOR.OPA`…
CampoTabla? _campoPorNombre(String nombre) {
  bool tiene(List<String> claves) => claves.any(nombre.contains);
  final soloPalabras = nombre
      .replaceAll(RegExp(r'[^a-z0-9 #°º]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  // «S.DESG», «COM.ADM», «INT.GRA», «IMP.FOG», «MOR.OPA»: seguros, comisiones, recargos.
  bool abreviatura(List<String> prefijos) => prefijos.any((p) => soloPalabras.startsWith('$p '));
  if (tiene(['saldo', 'sldo'])) {
    return CampoTabla.saldo;
  }
  if (tiene(['dividendo'])) {
    return CampoTabla.dividendo;
  }
  if (tiene(['seguro', 'desgravamen', 'incendio', 'cargo', 'comision', 'mora', 'gracia']) ||
      abreviatura(['s', 'com', 'int', 'imp', 'mor'])) {
    return CampoTabla.seguros;
  }
  if (tiene(['interes'])) {
    return CampoTabla.interes;
  }
  if (tiene(['capital', 'amortizacion', 'abono'])) {
    return CampoTabla.capital;
  }
  if (tiene(['fecha', 'vencimiento', 'vence'])) {
    return CampoTabla.fecha;
  }
  if (RegExp(r'^(n|no|nro|num|numero|#|n°|nº|periodo)( de)?( cuota| pago)?$')
          .hasMatch(soloPalabras) ||
      RegExp(r'^(cuota|pago) (n|no|nro|num|numero|#|n°|nº)$').hasMatch(soloPalabras)) {
    return CampoTabla.numero;
  }
  if (tiene(['total', 'cuota', 'pago', 'valor'])) {
    return CampoTabla.total;
  }
  return null;
}

/// Monto de una celda del banco. Vacío o «-» es cero. Acepta los formatos de 5.1 y un prefijo o
/// sufijo «USD». Con cuatro decimales o más (algunos bancos exportan así) redondea al centavo,
/// medio hacia arriba.
Resultado<Dinero> leerMonto(String texto) {
  final limpio = texto.replaceAll(RegExp('usd', caseSensitive: false), '').trim();
  if (limpio.isEmpty || RegExp(r'^[-–—]$').hasMatch(limpio)) {
    return const Exito(Dinero.cero);
  }
  final normal = Dinero.parsear(limpio);
  if (normal.esExito) {
    return normal;
  }
  final largo = RegExp(r'^(-?)\$?(\d+)[.,](\d{4,})$').firstMatch(limpio.replaceAll(' ', ''));
  if (largo == null) {
    return normal;
  }
  final decimales = largo[3]!;
  final escala = BigInt.from(10).pow(decimales.length - 2);
  final unidades = BigInt.parse('${largo[2]}$decimales');
  var centavos = unidades ~/ escala;
  if (unidades.remainder(escala) * BigInt.two >= escala) {
    centavos += BigInt.one;
  }
  final monto = Dinero.centavos(centavos.toInt());
  return Exito(largo[1]!.isEmpty ? monto : -monto);
}

/// Tabla importada del banco y las advertencias que conviene revisar.
final class TablaImportada {
  const TablaImportada(this.cuotas, this.avisos);

  final List<Cuota> cuotas;
  final List<String> avisos;
}

/// Arma la tabla con el [mapeo]. Se ignoran las filas cuya fecha no tiene dígitos (vacía, «TOTAL»,
/// encabezados repetidos) y la cuota 0 (el desembolso). Si no hay columna de seguros pero sí de
/// total, los seguros son `total − capital − interés`. Sin columna de saldo, se calcula a partir
/// del capital.
Resultado<TablaImportada> interpretarTabla(List<List<String>> filas, MapeoColumnas mapeo) {
  if (mapeo.validar() case final error?) {
    return Fallo(error);
  }
  int? columna(CampoTabla campo) => mapeo.columnasDe(campo).firstOrNull;
  final colNumero = columna(CampoTabla.numero);
  final colFecha = columna(CampoTabla.fecha)!;
  final colCapital = columna(CampoTabla.capital)!;
  final colInteres = columna(CampoTabla.interes)!;
  final colTotal = columna(CampoTabla.total);
  final colDividendo = columna(CampoTabla.dividendo);
  final colSaldo = columna(CampoTabla.saldo);
  final colSeguros = mapeo.columnasDe(CampoTabla.seguros);

  final avisos = <String>[];
  final leidas =
      <
        ({int numero, Fecha fecha, Dinero capital, Dinero interes, Dinero seguros, Dinero? saldo})
      >[];
  var ignoradas = 0;
  final inicio = mapeo.conEncabezado ? 1 : 0;
  for (var i = inicio; i < filas.length; i++) {
    final fila = filas[i];
    final linea = i + 1;
    String celda(int col) => col < fila.length ? fila[col] : '';
    final numeroTexto = colNumero == null ? '' : celda(colNumero).replaceAll(RegExp(r'\D'), '');
    // Sin dígitos en la fecha («», «TOTAL») o cuota 0: no es una cuota.
    if (!celda(colFecha).contains(RegExp(r'\d')) || numeroTexto == '0') {
      ignoradas++;
      continue;
    }
    final fecha = leerFecha(celda(colFecha));
    if (fecha == null) {
      return Fallo(
        ErrorValidacion('fecha_invalida', 'Fila $linea: «${celda(colFecha)}» no es una fecha.'),
      );
    }
    Resultado<Dinero> monto(int col, CampoTabla campo) {
      final leido = leerMonto(celda(col));
      return leido.esExito
          ? leido
          : Fallo(
              ErrorValidacion(
                'monto_invalido',
                'Fila $linea, columna «${campo.etiqueta}»: «${celda(col)}» no es un monto.',
              ),
            );
    }

    final capital = monto(colCapital, CampoTabla.capital);
    final interes = monto(colInteres, CampoTabla.interes);
    final seguros = [for (final c in colSeguros) monto(c, CampoTabla.seguros)];
    final total = colTotal == null ? null : monto(colTotal, CampoTabla.total);
    final dividendo = colDividendo == null ? null : monto(colDividendo, CampoTabla.dividendo);
    final saldo = colSaldo == null ? null : monto(colSaldo, CampoTabla.saldo);
    for (final r in [capital, interes, ...seguros, ?total, ?dividendo, ?saldo]) {
      if (r case Fallo()) {
        return Fallo(r.error);
      }
    }
    var segurosFila = Dinero.suma(seguros.map((r) => r.valorOLanzar));
    final c = capital.valorOLanzar;
    final n = interes.valorOLanzar;
    if (dividendo != null && dividendo.valorOLanzar != c + n) {
      avisos.add(
        'Fila $linea: el dividendo del banco (${dividendo.valorOLanzar.formatear()}) no es capital '
        '+ interés (${(c + n).formatear()}).',
      );
    }
    if (total != null) {
      final t = total.valorOLanzar;
      if (colSeguros.isEmpty) {
        segurosFila = t - c - n;
        if (segurosFila.esNegativo) {
          return Fallo(
            ErrorValidacion(
              'total_invalido',
              'Fila $linea: la cuota total (${t.formatear()}) es menor que capital + interés '
                  '(${(c + n).formatear()}).',
            ),
          );
        }
      } else if (t != c + n + segurosFila) {
        avisos.add(
          'Fila $linea: la cuota total del banco (${t.formatear()}) no es capital + interés + '
          'seguros (${(c + n + segurosFila).formatear()}).',
        );
      }
    }
    leidas.add((
      numero: int.tryParse(numeroTexto) ?? leidas.length + 1,
      fecha: fecha,
      capital: c,
      interes: n,
      seguros: segurosFila,
      saldo: saldo?.valorOLanzar,
    ));
  }
  if (leidas.isEmpty) {
    return const Fallo(
      ErrorValidacion('sin_cuotas', 'No se encontró ninguna cuota con fecha en el archivo.'),
    );
  }
  var saldo = Dinero.suma(leidas.map((l) => l.capital));
  final cuotas = <Cuota>[];
  for (final l in leidas) {
    saldo -= l.capital;
    cuotas.add(
      Cuota(
        numero: l.numero,
        fechaVencimiento: l.fecha,
        capital: l.capital,
        interes: l.interes,
        seguros: l.seguros,
        saldoDespues: l.saldo ?? saldo,
      ),
    );
  }
  if (ignoradas > 0) {
    avisos.insert(
      0,
      ignoradas == 1
          ? 'Se ignoró 1 fila sin fecha o de la cuota 0 (encabezado, totales o desembolso).'
          : 'Se ignoraron $ignoradas filas sin fecha o de la cuota 0 (encabezados, totales o '
                'desembolso).',
    );
  }
  avisos.addAll(revisarTabla(cuotas));
  return Exito(TablaImportada(cuotas, avisos));
}
