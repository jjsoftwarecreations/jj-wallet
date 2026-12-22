import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/importar_tabla_banco.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// El caso A de 10.1 con seguros de $3 (desgravamen) + $2 (incendio), como lo exportaría un
/// banco: punto y coma, coma decimal, fila de desembolso y fila de totales.
List<Cuota> casoA() => calcularTablaAlemana(
  DatosPrestamo(
    monto: d(1200000),
    tasaAnual: const Tasa.ppm(120000),
    plazoMeses: 12,
    fechaDesembolso: Fecha(2026, 1, 15),
    fechaPrimeraCuota: Fecha(2026, 2, 15),
    segurosPorCuota: d(500),
  ),
).valorOLanzar;

String montoBanco(Dinero m) {
  final texto = m.formatear(conSimbolo: false); // 1,125.00
  return texto.replaceAll(',', '#').replaceAll('.', ',').replaceAll('#', '.');
}

String csvDelBanco(List<Cuota> tabla) {
  final lineas = [
    'Nº;Fecha de vencimiento;Capital;Interés;Seguro de desgravamen;Seguro de incendio;'
        'Valor cuota;Saldo capital',
    '0;15/01/2026;;;;;;12.000,00',
    for (final c in tabla)
      [
        c.numero,
        '${c.fechaVencimiento.dia.toString().padLeft(2, '0')}/'
            '${c.fechaVencimiento.mes.toString().padLeft(2, '0')}/${c.fechaVencimiento.anio}',
        montoBanco(c.capital),
        montoBanco(c.interes),
        '3,00',
        '2,00',
        montoBanco(c.total),
        montoBanco(c.saldoDespues),
      ].join(';'),
    'TOTAL;;12.000,00;780,00;36,00;24,00;12.840,00;',
  ];
  return lineas.join('\r\n');
}

void main() {
  group('leer el archivo', () {
    test('UTF-8 con y sin BOM, y Latin-1 de Excel', () {
      final utf = Uint8List.fromList(utf8.encode('Interés;Capital'));
      expect(decodificarArchivo(utf), 'Interés;Capital');
      expect(decodificarArchivo(Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf])), 'Interés;Capital');
      expect(
        decodificarArchivo(Uint8List.fromList(latin1.encode('Interés;Capital'))),
        'Interés;Capital',
      );
    });

    test('detecta el separador, respeta comillas y salta filas vacías', () {
      expect(leerFilasCsv('a;"1.234,56";c\r\n\r\n ; ;\r\nd;"x;y";f'), [
        ['a', '1.234,56', 'c'],
        ['d', 'x;y', 'f'],
      ]);
      expect(leerFilasCsv('a,b\n1,2'), [
        ['a', 'b'],
        ['1', '2'],
      ]);
      expect(leerFilasCsv('a\tb\n1\t2', separador: SeparadorImportacion.tabulador), [
        ['a', 'b'],
        ['1', '2'],
      ]);
      expect(leerFilasCsv('1,5;2', separador: SeparadorImportacion.puntoYComa), [
        ['1,5', '2'],
      ]);
      expect(leerFilasCsv('1;2', separador: SeparadorImportacion.coma), [
        ['1;2'],
      ]);
    });
  });

  test('fechas en los formatos de los bancos, con el día primero', () {
    final enero15 = Fecha(2027, 1, 15);
    for (final texto in [
      '2027-01-15',
      '2027-01-15 00:00:00',
      '2027/01/15',
      '15/01/2027',
      '15-01-2027',
      '15.01.2027',
      '15/1/27',
      '15-ene-2027',
      '15-Jan-27',
      '15 enero 2027',
      '15 de enero de 2027',
      ' 15/01/2027 ',
    ]) {
      expect(leerFecha(texto), enero15, reason: texto);
    }
    expect(leerFecha('03/09/2027'), Fecha(2027, 9, 3), reason: 'día primero');
    expect(leerFecha('1-sept.-2027'), Fecha(2027, 9, 1));
    expect(leerFecha('20-set-2027'), Fecha(2027, 9, 20));
    for (final texto in [
      '',
      'TOTAL',
      '31/02/2027',
      '2027-13-01',
      '15-xyz-2027',
      '15/01',
      '2027/01-15',
    ]) {
      expect(leerFecha(texto), isNull, reason: texto);
    }
  });

  test('montos del banco', () {
    Dinero? m(String texto) => leerMonto(texto).valorONulo;
    expect(m(''), Dinero.cero);
    expect(m('-'), Dinero.cero);
    expect(m('—'), Dinero.cero);
    expect(m('1.234,56'), d(123456));
    expect(m('1,234.56'), d(123456));
    expect(m(r'$ 120.00'), d(12000));
    expect(m('USD 5,00'), d(500));
    expect(m('5.00 USD'), d(500));
    expect(m('12.505'), d(1250500), reason: 'regla aprobada: tres dígitos tras el punto = miles');
    expect(m('20.6667'), d(2067), reason: 'cuatro decimales: redondea al centavo');
    expect(m('20,6650'), d(2067), reason: 'medio hacia arriba');
    expect(m('-0.12345'), d(-12));
    expect(m('abc'), isNull);
    expect(m('1.2.3'), isNull);
  });

  group('adivinar las columnas', () {
    test('por el encabezado; varias columnas de seguro se suman', () {
      final mapeo = adivinarMapeo(leerFilasCsv(csvDelBanco(casoA())));
      expect(mapeo.conEncabezado, isTrue);
      expect(mapeo.porColumna, [
        CampoTabla.numero,
        CampoTabla.fecha,
        CampoTabla.capital,
        CampoTabla.interes,
        CampoTabla.seguros,
        CampoTabla.seguros,
        CampoTabla.total,
        CampoTabla.saldo,
      ]);
      expect(mapeo.validar(), isNull);
    });

    test('otros nombres habituales', () {
      CampoTabla? campo(String nombre) => adivinarMapeo([
        [nombre],
        ['x'],
      ]).porColumna.single;
      expect(campo('Nro. Cuota'), CampoTabla.numero);
      expect(campo('No.'), CampoTabla.numero);
      expect(campo('#'), CampoTabla.numero);
      expect(campo('Cuota N°'), CampoTabla.numero);
      expect(campo('Número de pago'), CampoTabla.numero);
      expect(campo('Cuota'), CampoTabla.total);
      expect(campo('Dividendo'), CampoTabla.total);
      expect(campo('Valor a pagar'), CampoTabla.total);
      expect(campo('Amortización'), CampoTabla.capital);
      expect(campo('Abono a capital'), CampoTabla.capital);
      expect(campo('Vencimiento'), CampoTabla.fecha);
      expect(campo('Saldo'), CampoTabla.saldo);
      expect(campo('Observaciones'), isNull);
    });

    test('un campo que no es seguro no se asigna dos veces', () {
      final mapeo = adivinarMapeo([
        ['Capital', 'Capital pagado'],
        ['1', '2'],
      ]);
      expect(mapeo.porColumna, [CampoTabla.capital, null]);
    });

    test('sin encabezado reconoce el número y la fecha; los montos los elige la persona', () {
      final mapeo = adivinarMapeo([
        ['1', '15/02/2026', '1000', '120'],
        ['2', '15/03/2026', '1000', '110'],
      ]);
      expect(mapeo.conEncabezado, isFalse);
      expect(mapeo.porColumna, [CampoTabla.numero, CampoTabla.fecha, null, null]);
      expect(adivinarMapeo(const []).porColumna, isEmpty);
    });

    test('cambiar una columna y validar', () {
      var mapeo = const MapeoColumnas([CampoTabla.fecha, null, null]);
      expect(mapeo.validar()?.codigo, 'falta_columna');
      mapeo = mapeo.conColumna(1, CampoTabla.capital).conColumna(2, CampoTabla.interes);
      expect(mapeo.validar(), isNull);
      expect(
        mapeo.conColumna(2, CampoTabla.capital).conColumna(0, CampoTabla.interes).validar(),
        isNotNull,
      );
      final repetida = const MapeoColumnas([
        CampoTabla.fecha,
        CampoTabla.capital,
        CampoTabla.interes,
        CampoTabla.total,
        CampoTabla.total,
      ]).validar();
      expect(repetida?.codigo, 'columna_repetida');
      expect(mapeo.conPrimeraFilaComoEncabezado(false).conEncabezado, isFalse);
    });
  });

  group('interpretar la tabla', () {
    test('la tabla del banco del caso A coincide al centavo con la calculada', () {
      final filas = leerFilasCsv(csvDelBanco(casoA()));
      final importada = interpretarTabla(filas, adivinarMapeo(filas)).valorOLanzar;
      expect(importada.cuotas, hasLength(12));
      expect(compararTablas(casoA(), importada.cuotas), isEmpty);
      expect(importada.avisos, [
        'Se ignoraron 2 filas sin fecha o de la cuota 0 (encabezados, totales o desembolso).',
      ]);
    });

    test('sin columna de seguros, los seguros salen del total; sin saldo, se calcula', () {
      final filas = [
        ['Fecha', 'Capital', 'Interés', 'Cuota'],
        ['15/02/2026', '500,00', '10,00', '515,00'],
        ['15/03/2026', '500,00', '5,00', '505,00'],
      ];
      final t = interpretarTabla(filas, adivinarMapeo(filas)).valorOLanzar;
      expect(t.cuotas.map((c) => (c.numero, c.seguros, c.saldoDespues)), [
        (1, d(500), d(50000)),
        (2, Dinero.cero, Dinero.cero),
      ]);
      expect(t.avisos, isEmpty);
    });

    test('avisa si el total no cuadra y si el saldo del banco no sigue al capital', () {
      final filas = [
        ['Fecha', 'Capital', 'Interés', 'Seguro', 'Total', 'Saldo'],
        ['15/02/2026', '500', '10', '1', '512', '500'],
        ['15/03/2026', '500', '5', '1', '506', '10'],
      ];
      final t = interpretarTabla(filas, adivinarMapeo(filas)).valorOLanzar;
      expect(t.avisos, [
        r'Fila 2: la cuota total del banco ($512.00) no es capital + interés + seguros ($511.00).',
        r'En la cuota 2 el saldo es $10.00; con el capital pagado debería ser $0.00.',
        r'La última cuota deja un saldo de $10.00.',
      ]);
    });

    test('una sola fila ignorada se dice en singular', () {
      final filas = [
        ['Fecha', 'Capital', 'Interés'],
        ['Totales', '1', '1'],
        ['15/02/2026', '1', '1'],
      ];
      expect(interpretarTabla(filas, adivinarMapeo(filas)).valorOLanzar.avisos, [
        'Se ignoró 1 fila sin fecha o de la cuota 0 (encabezado, totales o desembolso).',
      ]);
    });

    test('errores con el número de fila', () {
      String? error(List<List<String>> filas, [MapeoColumnas? mapeo]) =>
          interpretarTabla(filas, mapeo ?? adivinarMapeo(filas)).errorONulo?.mensaje;
      const encabezado = ['Fecha', 'Capital', 'Interés', 'Cuota'];
      expect(
        error([
          encabezado,
          ['31/02/2026', '1', '1', '2'],
        ]),
        'Fila 2: «31/02/2026» no es una fecha.',
      );
      expect(
        error([
          encabezado,
          ['15/02/2026', 'mil', '1', '2'],
        ]),
        'Fila 2, columna «Capital»: «mil» no es un monto.',
      );
      expect(
        error([
          encabezado,
          ['15/02/2026', '10', '1', '2'],
        ]),
        r'Fila 2: la cuota total ($2.00) es menor que capital + interés ($11.00).',
      );
      expect(error([encabezado]), 'No se encontró ninguna cuota con fecha en el archivo.');
      expect(
        error([encabezado], const MapeoColumnas([CampoTabla.fecha])),
        'Indica qué columna es «Capital».',
      );
      expect(
        error(
          [
            ['15/02/2026', '1'],
          ],
          const MapeoColumnas([
            CampoTabla.fecha,
            CampoTabla.capital,
            CampoTabla.interes,
          ], conEncabezado: false),
        ),
        isNull,
        reason: 'una celda que falta cuenta como vacía (cero)',
      );
    });
  });

  // Tabla de ejemplo calculada aparte, con otro programa, y guardada como la exporta un banco.
  final csvBanco = File('test/fixtures/prestamo_banco.csv');
  final datosBanco = File('test/fixtures/prestamo_banco.json');
  test('la tabla de ejemplo de un banco coincide al centavo con la calculada', () {
    final datos = jsonDecode(datosBanco.readAsStringSync()) as Map<String, dynamic>;
    final prestamo = DatosPrestamo(
      monto: Dinero.parsear(datos['monto'] as String).valorOLanzar,
      tasaAnual: Tasa.parsear(datos['tasaAnual'] as String).valorOLanzar,
      plazoMeses: datos['plazoMeses'] as int,
      fechaDesembolso: Fecha.parsear(datos['fechaDesembolso'] as String).valorOLanzar,
      fechaPrimeraCuota: Fecha.parsear(datos['fechaPrimeraCuota'] as String).valorOLanzar,
      convencion: ConvencionInteres.values.firstWhere((c) => c.codigo == datos['convencion']),
      segurosPorCuota: Dinero.parsear(datos['segurosPorCuota'] as String).valorOLanzar,
    );
    final filas = leerFilasCsv(decodificarArchivo(csvBanco.readAsBytesSync()));
    final banco = interpretarTabla(filas, adivinarMapeo(filas)).valorOLanzar;
    final diferencias = compararTablas(calcularTablaAlemana(prestamo).valorOLanzar, banco.cuotas);
    expect(diferencias.map((x) => '${x.numero}: ${x.campos}'), isEmpty);
  });
}
