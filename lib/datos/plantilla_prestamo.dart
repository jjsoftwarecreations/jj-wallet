import 'dart:typed_data';

import '../core/dinero.dart';
import '../core/fechas.dart';
import '../core/resultado.dart';
import '../core/tasa.dart';
import '../core/texto.dart';
import 'importar_tabla_banco.dart';
import 'xlsx.dart';

/// Plantilla de Excel del préstamo (Hito 19) y lectura de lo que la persona arrastre o elija: la
/// plantilla llenada, otro libro de Excel con la tabla del banco o un CSV.

const nombreArchivoPlantilla = 'plantilla_prestamo_jj_wallet.xlsx';

/// Columnas de la hoja «Tabla», en orden. [adivinarMapeo] reconoce todos sus nombres.
const columnasPlantilla = [
  'Número de cuota',
  'Fecha de vencimiento',
  'Capital',
  'Interés',
  'Seguro de desgravamen',
  'Seguro de incendio',
  'Otros seguros y cargos',
  'Cuota total',
  'Saldo de capital',
];

/// Los datos del préstamo que lleva la hoja «Préstamo».
enum CampoPrestamo {
  nombre('Nombre del préstamo', 'Cómo lo verás en la app. Ej.: Préstamo de la casa'),
  entidad('Banco o cooperativa', 'Ej.: Banco Boreal'),
  monto('Monto del préstamo', 'En dólares. Ej.: 50000 o 50.000,00'),
  tasa('Tasa de interés anual (%)', 'Ej.: 9,5'),
  plazo('Número de cuotas', 'Todas, incluidas las de gracia. Ej.: 240'),
  desembolso(
    'Fecha de desembolso',
    'Cuando el banco entregó el dinero (fecha de giro). dd/mm/aaaa',
  ),
  diaDebito('Fecha tope de pago (día del mes)', 'El día en que te debitan la cuota. Ej.: 2'),
  cuentaDebito(
    'Cuenta de la que se debita',
    'Nombre de tu cuenta personal en JJ Wallet (Ej.: Boreal). Vacío si se paga desde la cuenta del '
        'negocio.',
  ),
  yaPagadas(
    'Cuotas ya pagadas antes de usar la app',
    'Cuántas cuotas ya pagaste. Vacío: la app lo calcula por las fechas.',
  );

  const CampoPrestamo(this.etiqueta, this.ayuda);

  final String etiqueta;
  final String ayuda;
}

/// La plantilla: hojas «Préstamo», «Tabla» e «Instrucciones». Vacía para que la persona la llene, o
/// ya llena con [datos] y las [cuotas] (filas en el orden de [columnasPlantilla]).
Uint8List crearPlantillaPrestamo({
  Map<CampoPrestamo, Object> datos = const {},
  List<List<Object?>> cuotas = const [],
}) => crearXlsx([
  HojaNueva(
    'Préstamo',
    [
      ['Dato', 'Valor', 'Qué poner'],
      for (final c in CampoPrestamo.values) [c.etiqueta, datos[c], c.ayuda],
    ],
    anchos: const [38, 30, 80],
    formatos: const {1: FormatoColumna.texto},
    filasEnNegrita: const {0},
    filasFijas: 1,
  ),
  HojaNueva(
    'Tabla',
    [columnasPlantilla, ...cuotas],
    anchos: const [16, 20, 14, 14, 22, 20, 22, 14, 18],
    formatos: const {
      1: FormatoColumna.fecha,
      2: FormatoColumna.monto,
      3: FormatoColumna.monto,
      4: FormatoColumna.monto,
      5: FormatoColumna.monto,
      6: FormatoColumna.monto,
      7: FormatoColumna.monto,
      8: FormatoColumna.monto,
    },
    filasEnNegrita: const {0},
    filasFijas: 1,
  ),
  const HojaNueva(
    'Instrucciones',
    [
      ['Cómo llenar esta plantilla'],
      ['1. En la hoja «Préstamo», escribe los datos en la columna Valor.'],
      [
        '2. En la hoja «Tabla», una fila por cuota, como en la tabla de amortización del banco. '
            'Puedes copiar y pegar desde el Excel o el PDF del banco.',
      ],
      [
        '3. Obligatorias: la fecha, el capital y el interés. Los seguros van en sus columnas y se '
            'suman. Si no tienes el detalle de los seguros pero sí la cuota total, deja los seguros '
            'vacíos: se calculan como la diferencia.',
      ],
      [
        '4. La fila del desembolso (cuota 0) se ignora. Las cuotas de gracia, aunque estén en cero, '
            'sí van.',
      ],
      [
        '5. Montos: 1234,56 o 1,234.56 o \$1.234,56. Fechas: 02/10/2026, 2026-10-02 o como fecha '
            'de Excel. La app los entiende todos.',
      ],
      [
        '6. Guarda el archivo y arrástralo a la pantalla Préstamo de JJ Wallet, o usa «Importar '
            'desde Excel o CSV».',
      ],
      [
        '7. La app revisa que las fechas vayan en orden y cada mes, que el saldo baje con el '
            'capital, que la cuota total sea capital + interés + seguros y que el capital sume el '
            'monto. Te muestra lo que no cuadra antes de guardar.',
      ],
    ],
    anchos: [120],
    formatos: {0: FormatoColumna.largo},
    filasEnNegrita: {0},
  ),
]);

/// Lo que trae un archivo del préstamo: las filas de la tabla (desde su encabezado), los datos de
/// la hoja «Préstamo» si es la plantilla, y notas de lo que se limpió.
final class ArchivoPrestamo {
  const ArchivoPrestamo({
    required this.filas,
    this.datos = const {},
    this.notas = const [],
    this.textoCsv,
  });

  final List<List<String>> filas;

  /// El texto, si el archivo es un CSV (para probar otro separador en el asistente).
  final String? textoCsv;
  final Map<CampoPrestamo, String> datos;
  final List<String> notas;

  String? dato(CampoPrestamo campo) {
    final valor = datos[campo]?.trim();
    return valor == null || valor.isEmpty ? null : valor;
  }

  Dinero? get monto => switch (dato(CampoPrestamo.monto)) {
    final t? => leerMonto(t).valorONulo,
    null => null,
  };

  /// La tasa como la escribió la persona; si Excel la guardó como fracción (0,065 con formato de
  /// porcentaje), se lleva a 6,5 %.
  Tasa? get tasa {
    final texto = dato(CampoPrestamo.tasa)?.replaceAll('%', '').trim();
    if (texto == null) {
      return null;
    }
    final numero = double.tryParse(texto.replaceAll(',', '.'));
    final porcentaje = numero != null && numero > 0 && numero < 1 ? numero * 100 : numero;
    if (porcentaje == null) {
      return Tasa.parsear(texto).valorONulo;
    }
    return Tasa.parsear(porcentaje.toStringAsFixed(4)).valorONulo;
  }

  int? get plazo => _entero(dato(CampoPrestamo.plazo));

  Fecha? get desembolso => switch (dato(CampoPrestamo.desembolso)) {
    final t? => leerFecha(t),
    null => null,
  };

  int? get diaDebito {
    final dia = _entero(dato(CampoPrestamo.diaDebito));
    return dia != null && dia >= 1 && dia <= 31 ? dia : null;
  }

  String? get cuentaDebito => dato(CampoPrestamo.cuentaDebito);

  int? get yaPagadas => _entero(dato(CampoPrestamo.yaPagadas));

  static int? _entero(String? texto) {
    if (texto == null) {
      return null;
    }
    final numero = double.tryParse(texto.replaceAll(',', '.'));
    return numero == null || numero != numero.roundToDouble() ? null : numero.round();
  }
}

/// Lee un .xlsx (la plantilla u otro libro con la tabla del banco) o un .csv.
Resultado<ArchivoPrestamo> leerArchivoPrestamo(Uint8List bytes) {
  if (bytes.isEmpty) {
    return const Fallo(ErrorValidacion('vacio', 'El archivo está vacío.'));
  }
  if (pareceXlsViejo(bytes)) {
    return const Fallo(
      ErrorValidacion(
        'xls_viejo',
        'Es un archivo de Excel antiguo (.xls). Ábrelo en Excel y guárdalo como «Libro de Excel '
            '(.xlsx)».',
      ),
    );
  }
  if (!pareceXlsx(bytes)) {
    final texto = decodificarArchivo(bytes);
    return _conTabla(leerFilasCsv(texto), const {}, textoCsv: texto);
  }
  final libro = leerXlsx(bytes);
  if (libro == null) {
    return const Fallo(
      ErrorValidacion('xlsx_invalido', 'No se pudo abrir el archivo como libro de Excel (.xlsx).'),
    );
  }
  HojaExcel? hoja(String nombre) =>
      libro.hojas.where((h) => normalizarBusqueda(h.nombre) == nombre).firstOrNull;
  final datos = <CampoPrestamo, String>{
    if (hoja('prestamo') case final h?)
      for (final fila in h.filas)
        for (final campo in CampoPrestamo.values)
          if (fila.length > 1 && normalizarBusqueda(fila[0]) == normalizarBusqueda(campo.etiqueta))
            campo: fila[1],
  };
  // La hoja «Tabla» de la plantilla o, en otro libro, la primera hoja que tenga una tabla.
  final tabla =
      hoja('tabla') ??
      libro.hojas.where((h) => desdeElEncabezado(h.filas).filas != h.filas).firstOrNull ??
      libro.hojas.where((h) => h.filas.isNotEmpty && hoja('prestamo') != h).firstOrNull;
  if (tabla == null) {
    return const Fallo(
      ErrorValidacion(
        'sin_tabla',
        'No encontré la tabla de cuotas: pon una fila de encabezados con la fecha, el capital y el '
            'interés.',
      ),
    );
  }
  return _conTabla(tabla.filas, datos);
}

Resultado<ArchivoPrestamo> _conTabla(
  List<List<String>> filas,
  Map<CampoPrestamo, String> datos, {
  String? textoCsv,
}) {
  if (filas.isEmpty) {
    return const Fallo(ErrorValidacion('sin_cuotas', 'La tabla no tiene filas.'));
  }
  final (filas: desde, :quitadas) = desdeElEncabezado(filas);
  return Exito(
    ArchivoPrestamo(
      filas: desde,
      datos: datos,
      textoCsv: textoCsv,
      notas: [
        if (quitadas == 1) 'Se saltó 1 fila de título antes del encabezado de la tabla.',
        if (quitadas > 1) 'Se saltaron $quitadas filas de título antes del encabezado de la tabla.',
      ],
    ),
  );
}
