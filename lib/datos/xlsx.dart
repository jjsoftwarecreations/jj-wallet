import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../core/fechas.dart';

/// Libros de Excel (.xlsx) sin nada de red (Hito 19). Un .xlsx es un zip de XML (Office Open XML):
/// aquí se leen sus hojas como texto y se escriben plantillas sencillas.

/// Un libro leído: sus hojas en orden.
final class LibroExcel {
  const LibroExcel(this.hojas);

  final List<HojaExcel> hojas;
}

/// Una hoja leída: sus filas como texto, sin filas vacías. Las celdas con formato de fecha llegan
/// como `AAAA-MM-DD`; los números, con punto decimal, tal como los guardó Excel.
final class HojaExcel {
  const HojaExcel(this.nombre, this.filas);

  final String nombre;
  final List<List<String>> filas;
}

/// ¿Parece un .xlsx? (todo zip empieza con `PK`).
bool pareceXlsx(Uint8List bytes) => bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

/// ¿Es un .xls de Excel 97-2003? (formato binario que no se lee: hay que guardarlo como .xlsx).
bool pareceXlsViejo(Uint8List bytes) =>
    bytes.length > 8 && bytes[0] == 0xD0 && bytes[1] == 0xCF && bytes[2] == 0x11;

/// Lee un .xlsx; `null` si no es un libro de Excel válido.
LibroExcel? leerXlsx(Uint8List bytes) {
  final Archive zip;
  try {
    zip = ZipDecoder().decodeBytes(bytes);
  } on Object {
    return null;
  }
  String? texto(String ruta) {
    final archivo = zip.findFile(ruta);
    return archivo == null ? null : utf8.decode(archivo.content, allowMalformed: true);
  }

  final libroXml = texto('xl/workbook.xml');
  if (libroXml == null) {
    return null;
  }
  try {
    final libro = XmlDocument.parse(libroXml);
    final fecha1904 = libro
        .findAllElements('workbookPr')
        .any((e) => const {'1', 'true'}.contains(e.getAttribute('date1904')));
    final relaciones = <String, String>{};
    if (texto('xl/_rels/workbook.xml.rels') case final rels?) {
      for (final r in XmlDocument.parse(rels).findAllElements('Relationship')) {
        relaciones[r.getAttribute('Id') ?? ''] = r.getAttribute('Target') ?? '';
      }
    }
    final compartidos = <String>[
      if (texto('xl/sharedStrings.xml') case final ss?)
        for (final si in XmlDocument.parse(ss).findAllElements('si'))
          si.findAllElements('t').map((t) => t.innerText).join(),
    ];
    final fechas = _estilosDeFecha(texto('xl/styles.xml'));
    final hojas = <HojaExcel>[];
    for (final (i, hoja) in libro.findAllElements('sheet').indexed) {
      final id = hoja.attributes.where((a) => a.name.local == 'id').firstOrNull?.value;
      final destino = relaciones[id] ?? 'worksheets/sheet${i + 1}.xml';
      final ruta = destino.startsWith('/') ? destino.substring(1) : 'xl/$destino';
      final hojaXml = texto(ruta);
      if (hojaXml == null) {
        continue;
      }
      hojas.add(
        HojaExcel(
          hoja.getAttribute('name') ?? 'Hoja ${i + 1}',
          _filas(XmlDocument.parse(hojaXml), compartidos, fechas, fecha1904: fecha1904),
        ),
      );
    }
    return LibroExcel(hojas);
  } on XmlException {
    return null;
  }
}

List<List<String>> _filas(
  XmlDocument hoja,
  List<String> compartidos,
  Set<int> estilosFecha, {
  required bool fecha1904,
}) {
  final filas = <List<String>>[];
  for (final fila in hoja.findAllElements('row')) {
    final celdas = <int, String>{};
    var siguiente = 0;
    for (final c in fila.findElements('c')) {
      final referencia = c.getAttribute('r');
      final columna = referencia == null ? siguiente : _columna(referencia);
      siguiente = columna + 1;
      celdas[columna] = _valor(c, compartidos, estilosFecha, fecha1904: fecha1904).trim();
    }
    if (celdas.values.every((v) => v.isEmpty)) {
      continue;
    }
    final largo = celdas.keys.reduce(math.max) + 1;
    filas.add([for (var i = 0; i < largo; i++) celdas[i] ?? '']);
  }
  return filas;
}

/// Columna de una referencia como `AB12` (A = 0).
int _columna(String referencia) {
  var columna = 0;
  for (final letra in referencia.toUpperCase().codeUnits) {
    if (letra < 0x41 || letra > 0x5A) {
      break;
    }
    columna = columna * 26 + (letra - 0x40);
  }
  return columna - 1;
}

String _valor(
  XmlElement c,
  List<String> compartidos,
  Set<int> estilosFecha, {
  required bool fecha1904,
}) {
  final v = c.getElement('v')?.innerText ?? '';
  switch (c.getAttribute('t')) {
    case 's':
      final i = int.tryParse(v);
      return i != null && i < compartidos.length ? compartidos[i] : '';
    case 'inlineStr':
      return c.findAllElements('t').map((t) => t.innerText).join();
    case 'b':
      return v == '1' ? 'VERDADERO' : 'FALSO';
    case 'str' || 'e':
      return v;
  }
  if (v.isEmpty) {
    return '';
  }
  final estilo = int.tryParse(c.getAttribute('s') ?? '');
  if (estilo != null && estilosFecha.contains(estilo)) {
    if (double.tryParse(v) case final serie?) {
      return fechaDeExcel(serie, fecha1904: fecha1904).iso;
    }
  }
  return _numero(v);
}

/// Un número de Excel como texto con punto decimal y sin notación científica.
String _numero(String v) {
  if (!v.contains(RegExp('[eE]'))) {
    return v;
  }
  final valor = double.tryParse(v);
  if (valor == null) {
    return v;
  }
  final fijo = valor.toStringAsFixed(10);
  return fijo.contains('.') ? fijo.replaceFirst(RegExp(r'\.?0+$'), '') : fijo;
}

/// La fecha de un número de serie de Excel: días desde el 30/12/1899 (o desde el 01/01/1904 en los
/// libros con ese sistema). La parte de la hora se ignora.
Fecha fechaDeExcel(double serie, {bool fecha1904 = false}) {
  final base = fecha1904 ? DateTime.utc(1904) : DateTime.utc(1899, 12, 30);
  return Fecha.desdeDateTime(base.add(Duration(days: serie.floor())));
}

/// Número de serie de Excel de una fecha (sistema 1900).
int serieDeExcel(Fecha f) =>
    DateTime.utc(f.anio, f.mes, f.dia).difference(DateTime.utc(1899, 12, 30)).inDays;

/// Qué estilos de celda (índices de `cellXfs`) muestran fechas: los formatos de fecha de Excel
/// (14–22, 27–36, 45–47, 50–58) y los propios cuyo código lleva día o año.
Set<int> _estilosDeFecha(String? estilosXml) {
  if (estilosXml == null) {
    return const {};
  }
  final estilos = XmlDocument.parse(estilosXml);
  final propios = {
    for (final f in estilos.findAllElements('numFmt'))
      int.tryParse(f.getAttribute('numFmtId') ?? '') ?? -1: f.getAttribute('formatCode') ?? '',
  };
  bool esFecha(int id) {
    if ((id >= 14 && id <= 22) ||
        (id >= 27 && id <= 36) ||
        (id >= 45 && id <= 47) ||
        (id >= 50 && id <= 58)) {
      return true;
    }
    final codigo = propios[id];
    if (codigo == null) {
      return false;
    }
    final limpio = codigo
        .replaceAll(RegExp(r'"[^"]*"'), '')
        .replaceAll(RegExp(r'\[[^\]]*\]'), '')
        .replaceAll(RegExp(r'\\.'), '');
    return RegExp('[dy]', caseSensitive: false).hasMatch(limpio);
  }

  final xfs = estilos.findAllElements('cellXfs').firstOrNull?.findElements('xf').toList() ?? [];
  return {
    for (final (i, xf) in xfs.indexed)
      if (esFecha(int.tryParse(xf.getAttribute('numFmtId') ?? '') ?? 0)) i,
  };
}

// ------------------------------------------------------------------------------------------------
// Escritura

/// Formato de una columna de una hoja nueva: también se aplica a las celdas que la persona llene
/// después.
enum FormatoColumna { texto, fecha, monto, largo }

/// Una hoja para escribir. Las celdas pueden ser texto, número ([num]), [Fecha] o `null`.
final class HojaNueva {
  const HojaNueva(
    this.nombre,
    this.filas, {
    this.anchos = const [],
    this.formatos = const {},
    this.filasEnNegrita = const {},
    this.filasFijas = 0,
  });

  final String nombre;
  final List<List<Object?>> filas;

  /// Ancho de cada columna, en caracteres.
  final List<double> anchos;
  final Map<int, FormatoColumna> formatos;

  /// Índices (desde 0) de las filas en negrita, como los encabezados.
  final Set<int> filasEnNegrita;

  /// Cuántas filas de arriba quedan fijas al desplazarse.
  final int filasFijas;
}

// Índices de `cellXfs` del styles.xml de abajo.
const _estiloNormal = 0;
const _estiloNegrita = 1;
const _estiloFecha = 2;
const _estiloMonto = 3;
const _estiloLargo = 4;

/// Crea un .xlsx con [hojas].
Uint8List crearXlsx(List<HojaNueva> hojas) {
  const ns =
      'xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"';
  const cabecera = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n';
  final zip = Archive()
    ..addFile(
      ArchiveFile.string(
        '[Content_Types].xml',
        '$cabecera<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
            '<Default Extension="rels" '
            'ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Override PartName="/xl/workbook.xml" ContentType="application/'
            'vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
            '<Override PartName="/xl/styles.xml" ContentType="application/'
            'vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
            '${[for (var i = 1; i <= hojas.length; i++) '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'].join()}'
            '</Types>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        '_rels/.rels',
        '$cabecera<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/'
            'relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/'
            'officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
            '</Relationships>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/workbook.xml',
        '$cabecera<workbook $ns><sheets>'
            '${[for (final (i, h) in hojas.indexed) '<sheet name="${_escapar(h.nombre)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
            '</sheets></workbook>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/_rels/workbook.xml.rels',
        '$cabecera<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/'
            'relationships">'
            '${[for (var i = 1; i <= hojas.length; i++) '<Relationship Id="rId$i" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet$i.xml"/>'].join()}'
            '<Relationship Id="rId${hojas.length + 1}" Type="http://schemas.openxmlformats.org/'
            'officeDocument/2006/relationships/styles" Target="styles.xml"/>'
            '</Relationships>',
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'xl/styles.xml',
        '$cabecera<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
            '<numFmts count="1"><numFmt numFmtId="164" formatCode="dd/mm/yyyy"/></numFmts>'
            '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font>'
            '<font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
            '<fills count="2"><fill><patternFill patternType="none"/></fill>'
            '<fill><patternFill patternType="gray125"/></fill></fills>'
            '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border>'
            '</borders>'
            '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/>'
            '</cellStyleXfs>'
            '<cellXfs count="5">'
            '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
            '<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>'
            '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" '
            'applyNumberFormat="1"/>'
            '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
            '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0" applyAlignment="1">'
            '<alignment wrapText="1" vertical="top"/></xf>'
            '</cellXfs></styleSheet>',
      ),
    );
  for (final (i, hoja) in hojas.indexed) {
    zip.addFile(ArchiveFile.string('xl/worksheets/sheet${i + 1}.xml', _hojaXml(hoja, ns)));
  }
  return Uint8List.fromList(ZipEncoder().encodeBytes(zip));
}

int _estiloDe(FormatoColumna? formato) => switch (formato) {
  FormatoColumna.fecha => _estiloFecha,
  FormatoColumna.monto => _estiloMonto,
  FormatoColumna.largo => _estiloLargo,
  FormatoColumna.texto || null => _estiloNormal,
};

String _hojaXml(HojaNueva hoja, String ns) {
  final b = StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n')
    ..write('<worksheet $ns>');
  if (hoja.filasFijas > 0) {
    b.write(
      '<sheetViews><sheetView workbookViewId="0"><pane ySplit="${hoja.filasFijas}" '
      'topLeftCell="A${hoja.filasFijas + 1}" activePane="bottomLeft" state="frozen"/>'
      '</sheetView></sheetViews>',
    );
  }
  final columnas = math.max(
    hoja.anchos.length,
    hoja.filas.fold(0, (m, f) => math.max(m, f.length)),
  );
  if (columnas > 0) {
    b.write('<cols>');
    for (var c = 0; c < columnas; c++) {
      final ancho = c < hoja.anchos.length ? hoja.anchos[c] : 12;
      b.write(
        '<col min="${c + 1}" max="${c + 1}" width="$ancho" customWidth="1" '
        'style="${_estiloDe(hoja.formatos[c])}"/>',
      );
    }
    b.write('</cols>');
  }
  b.write('<sheetData>');
  for (final (f, fila) in hoja.filas.indexed) {
    b.write('<row r="${f + 1}">');
    for (final (c, valor) in fila.indexed) {
      if (valor == null) {
        continue;
      }
      final ref = '${_letras(c)}${f + 1}';
      final estilo = hoja.filasEnNegrita.contains(f) ? _estiloNegrita : _estiloDe(hoja.formatos[c]);
      switch (valor) {
        case Fecha():
          b.write('<c r="$ref" s="$_estiloFecha"><v>${serieDeExcel(valor)}</v></c>');
        case num():
          b.write('<c r="$ref" s="$estilo"><v>$valor</v></c>');
        default:
          b.write(
            '<c r="$ref" t="inlineStr" s="$estilo"><is><t xml:space="preserve">'
            '${_escapar('$valor')}</t></is></c>',
          );
      }
    }
    b.write('</row>');
  }
  return (b..write('</sheetData></worksheet>')).toString();
}

String _letras(int columna) {
  var n = columna + 1;
  final letras = StringBuffer();
  while (n > 0) {
    final resto = (n - 1) % 26;
    letras.write(String.fromCharCode(0x41 + resto));
    n = (n - 1) ~/ 26;
  }
  return letras.toString().split('').reversed.join();
}

String _escapar(String texto) => texto
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
