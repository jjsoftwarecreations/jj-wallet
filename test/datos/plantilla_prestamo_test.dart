import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/datos/importar_tabla_banco.dart';
import 'package:jj_wallet/datos/plantilla_prestamo.dart';
import 'package:jj_wallet/datos/xlsx.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// Un .xlsx como lo guarda Excel: textos compartidos, fechas como número con formato de fecha,
/// celdas sueltas y, si se pide, el sistema de fechas 1904.
Uint8List xlsxComoExcel(List<List<Object>> filas, {bool fecha1904 = false}) {
  final compartidos = <String>[];
  String celda(int f, int c, Object v) {
    final ref = '${String.fromCharCode(65 + c)}${f + 1}';
    return switch (v) {
      Fecha() => '<c r="$ref" s="1"><v>${serieDeExcel(v) - (fecha1904 ? 1462 : 0)}</v></c>',
      num() => '<c r="$ref"><v>$v</v></c>',
      _ => '<c r="$ref" t="s"><v>${(compartidos..add('$v')).length - 1}</v></c>',
    };
  }

  final hoja = StringBuffer('<worksheet><sheetData>');
  for (final (f, fila) in filas.indexed) {
    hoja.write('<row r="${f + 1}">');
    for (final (c, v) in fila.indexed) {
      hoja.write(celda(f, c, v));
    }
    hoja.write('</row>');
  }
  hoja.write('</sheetData></worksheet>');
  final zip = Archive()
    ..addFile(
      ArchiveFile.string(
        'xl/workbook.xml',
        '<workbook xmlns:r="r"><workbookPr date1904="${fecha1904 ? 1 : 0}"/><sheets>'
            '<sheet name="Hoja1" sheetId="1" r:id="rId1"/></sheets></workbook>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/_rels/workbook.xml.rels',
        '<Relationships><Relationship Id="rId1" Target="/xl/worksheets/hoja.xml"/>'
            '</Relationships>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/styles.xml',
        '<styleSheet><numFmts><numFmt numFmtId="165" formatCode="[\$-es-EC]d/m/yyyy;@"/>'
            '</numFmts><cellXfs><xf numFmtId="0"/><xf numFmtId="165"/></cellXfs></styleSheet>',
      ),
    )
    ..addFile(ArchiveFile.string('xl/worksheets/hoja.xml', hoja.toString()))
    ..addFile(
      ArchiveFile.string(
        'xl/sharedStrings.xml',
        '<sst>${[for (final t in compartidos) '<si><r><t>${t.substring(0, t.length ~/ 2)}</t></r><r><t>${t.substring(t.length ~/ 2)}</t></r></si>'].join()}</sst>',
      ),
    );
  return Uint8List.fromList(ZipEncoder().encodeBytes(zip));
}

void main() {
  group('xlsx', () {
    test('lo que se escribe se vuelve a leer: texto, números y fechas', () {
      final bytes = crearXlsx([
        HojaNueva(
          'Datos & más',
          [
            ['Nombre', 'Monto', 'Fecha'],
            ['Préstamo <casa>', 48000.5, Fecha(2026, 2, 20)],
            [null, 12, 'texto "con comillas"'],
          ],
          filasEnNegrita: const {0},
          filasFijas: 1,
        ),
        const HojaNueva('Vacía', []),
      ]);
      expect(pareceXlsx(bytes), isTrue);
      final libro = leerXlsx(bytes)!;
      expect(libro.hojas.map((h) => h.nombre), ['Datos & más', 'Vacía']);
      expect(libro.hojas.first.filas, [
        ['Nombre', 'Monto', 'Fecha'],
        ['Préstamo <casa>', '48000.5', '2026-02-20'],
        ['', '12', 'texto "con comillas"'],
      ]);
      expect(libro.hojas.last.filas, isEmpty);
    });

    test('un libro guardado por Excel: textos compartidos, formato de fecha propio y celdas '
        'sueltas', () {
      final libro = leerXlsx(
        xlsxComoExcel([
          ['FECHA', 'CAPITAL'],
          [Fecha(2026, 4, 2), 200.83],
          [Fecha(2029, 12, 3), 1.5e-3],
        ]),
      )!;
      expect(libro.hojas.single.filas, [
        ['FECHA', 'CAPITAL'],
        ['2026-04-02', '200.83'],
        ['2029-12-03', '0.0015'],
      ]);
      final de1904 = leerXlsx(
        xlsxComoExcel([
          [Fecha(2026, 4, 2)],
        ], fecha1904: true),
      )!;
      expect(de1904.hojas.single.filas.single.single, '2026-04-02');
    });

    test('lo que no es un .xlsx no se lee', () {
      expect(leerXlsx(Uint8List.fromList(utf8.encode('hola'))), isNull);
      expect(pareceXlsViejo(Uint8List.fromList([0xD0, 0xCF, 0x11, 0xE0, 0, 0, 0, 0, 0])), isTrue);
      expect(fechaDeExcel(46083), Fecha(2026, 3, 2));
      expect(serieDeExcel(Fecha(2026, 3, 2)), 46083);
    });
  });

  group('plantilla del préstamo', () {
    test('la plantilla vacía trae sus tres hojas y la app reconoce todas sus columnas', () {
      final libro = leerXlsx(crearPlantillaPrestamo())!;
      expect(libro.hojas.map((h) => h.nombre), ['Préstamo', 'Tabla', 'Instrucciones']);
      expect(libro.hojas[1].filas.single, columnasPlantilla);
      expect(adivinarMapeo(libro.hojas[1].filas).porColumna, [
        CampoTabla.numero,
        CampoTabla.fecha,
        CampoTabla.capital,
        CampoTabla.interes,
        CampoTabla.seguros,
        CampoTabla.seguros,
        CampoTabla.seguros,
        CampoTabla.total,
        CampoTabla.saldo,
      ]);
      expect(
        libro.hojas.first.filas.skip(1).map((f) => f.first),
        CampoPrestamo.values.map((c) => c.etiqueta),
      );
    });

    test('la plantilla llenada trae los datos del préstamo y su tabla', () {
      final llena = crearXlsx([
        HojaNueva('Préstamo', [
          ['Dato', 'Valor'],
          ['Nombre del préstamo', 'Préstamo de la casa'],
          ['Banco o cooperativa', 'Boreal'],
          ['Monto del préstamo', 48000],
          ['Tasa de interés anual (%)', 0.065],
          ['Número de cuotas', 3],
          ['Fecha de desembolso', Fecha(2026, 2, 20)],
          ['Fecha tope de pago (día del mes)', 2],
          ['Cuenta de la que se debita', 'Boreal'],
          ['Cuotas ya pagadas antes de usar la app', ''],
        ]),
        HojaNueva('Tabla', [
          columnasPlantilla,
          [1, Fecha(2026, 3, 2), 0, 0, 0, 0, null, 0, 300],
          [2, '02/04/2026', '100,00', '1,22', '0,51', '0,19', null, '101,92', '200,00'],
          [3, Fecha(2026, 5, 4), 200, 0.81, 0.46, 0.17, 0.1, 201.54, 0],
        ]),
      ]);
      final archivo = leerArchivoPrestamo(llena).valorOLanzar;
      expect(archivo.dato(CampoPrestamo.nombre), 'Préstamo de la casa');
      expect(archivo.monto, d(4800000));
      expect(archivo.tasa?.ppm, 65000, reason: '0,065 con formato de porcentaje es 6,5 %');
      expect(archivo.plazo, 3);
      expect(archivo.desembolso, Fecha(2026, 2, 20));
      expect(archivo.diaDebito, 2);
      expect(archivo.cuentaDebito, 'Boreal');
      expect(archivo.yaPagadas, isNull);
      final tabla = interpretarTabla(archivo.filas, adivinarMapeo(archivo.filas)).valorOLanzar;
      expect(tabla.cuotas.map((c) => (c.numero, c.capital, c.interes, c.seguros, c.total)), [
        (1, d(0), d(0), d(0), d(0)),
        (2, d(10000), d(122), d(70), d(10192)),
        (3, d(20000), d(81), d(73), d(20154)),
      ]);
      expect(tabla.avisos, isEmpty);
    });

    test('la tabla de otro libro, con títulos arriba y los encabezados de un banco', () {
      final libro = xlsxComoExcel([
        ['BANCO BOREAL'],
        ['DETALLE TABLA AMORTIZACION'],
        [
          'N.',
          'FECHA',
          'DIAS',
          'SLDO.CAPITAL',
          'CAPITAL',
          'INTERES',
          'DIVIDENDO',
          'COM.ADM',
          'S.DESG',
          'S.INC',
          'MOR.OPA',
          'CUOTA TOTAL',
        ],
        [0, Fecha(2026, 2, 20), '0 dias vista', 48000, 0, 0, 0, 0, 41.1, 15.4, 0, 56.5],
        [1, Fecha(2026, 3, 2), '10 dias vista', 48000, 0, 0, 0, 0, 0, 0, 0, 0],
        [
          2,
          Fecha(2026, 4, 2),
          '41 dias vista',
          47800,
          200,
          355.33,
          555.33,
          0,
          37.48,
          14.1,
          0,
          606.91,
        ],
        [
          3,
          Fecha(2026, 5, 4),
          '73 dias vista',
          47600,
          200,
          276.18,
          476.18,
          0,
          34.12,
          12.9,
          0,
          523.2,
        ],
      ]);
      final archivo = leerArchivoPrestamo(libro).valorOLanzar;
      expect(archivo.notas, ['Se saltaron 2 filas de título antes del encabezado de la tabla.']);
      final mapeo = adivinarMapeo(archivo.filas);
      expect(mapeo.porColumna, [
        CampoTabla.numero,
        CampoTabla.fecha,
        null,
        CampoTabla.saldo,
        CampoTabla.capital,
        CampoTabla.interes,
        CampoTabla.dividendo,
        CampoTabla.seguros,
        CampoTabla.seguros,
        CampoTabla.seguros,
        CampoTabla.seguros,
        CampoTabla.total,
      ]);
      final tabla = interpretarTabla(archivo.filas, mapeo).valorOLanzar;
      expect(tabla.cuotas.map((c) => (c.numero, c.total, c.saldoDespues)), [
        (1, d(0), d(4800000)),
        (2, d(60691), d(4780000)),
        (3, d(52320), d(4760000)),
      ]);
      // Solo avisa que la cuota 0 se ignoró y que el saldo final no llega a cero (tabla parcial).
      expect(tabla.avisos.first, contains('cuota 0'));
      expect(tabla.avisos.where((a) => a.contains('dividendo')), isEmpty);
    });

    test('verifica el dividendo, la cuota total y que las fechas vayan mes a mes', () {
      final filas = [
        ['Fecha', 'Capital', 'Interés', 'Dividendo', 'Seguro', 'Cuota total', 'Saldo'],
        ['02/03/2026', '100', '10', '110', '1', '111', '200'],
        ['02/04/2026', '100', '9', '119', '1', '120', '100'],
        ['02/07/2026', '100', '8', '108', '1', '109', '0'],
      ];
      final tabla = interpretarTabla(filas, adivinarMapeo(filas)).valorOLanzar;
      expect(tabla.avisos, [
        'Fila 3: el dividendo del banco (\$119.00) no es capital + interés (\$109.00).',
        'Fila 3: la cuota total del banco (\$120.00) no es capital + interés + seguros (\$110.00).',
        'Entre la cuota 2 (02/04/2026) y la 3 (02/07/2026) pasan 91 días; en una tabla mensual son '
            'unos 30.',
      ]);
      expect(revisarTabla(tabla.cuotas), [tabla.avisos.last]);
    });

    test('un «Dividendo» sin cuota total es la cuota total', () {
      expect(
        adivinarMapeo([
          ['Fecha', 'Capital', 'Interés', 'Dividendo'],
        ]).porColumna.last,
        CampoTabla.total,
      );
    });

    test('un CSV también sirve, y un .xls viejo o un archivo vacío dan un mensaje claro', () {
      final csv = Uint8List.fromList(
        utf8.encode('Fecha;Capital;Interés\n02/03/2026;100,00;1,00\n02/04/2026;100,00;0,50\n'),
      );
      final archivo = leerArchivoPrestamo(csv).valorOLanzar;
      expect(archivo.filas.length, 3);
      expect(archivo.datos, isEmpty);
      expect(
        leerArchivoPrestamo(Uint8List.fromList([0xD0, 0xCF, 0x11, 0xE0, 0, 0, 0, 0, 0]))
            .errorONulo
            ?.codigo,
        'xls_viejo',
      );
      expect(leerArchivoPrestamo(Uint8List(0)).errorONulo?.codigo, 'vacio');
      expect(
        leerArchivoPrestamo(Uint8List.fromList([0x50, 0x4B, 3, 4, 9, 9, 9])).errorONulo?.codigo,
        'xlsx_invalido',
      );
    });
  });
}
