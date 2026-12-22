import 'package:csv/csv.dart';

import '../core/dinero.dart';
import '../core/tipos.dart';
import 'base/app_database.dart';

/// Separador de campos del CSV. Excel usa el separador de listas de Windows: punto y coma con coma
/// decimal en la configuración regional de una PC común (comprobado abriendo el archivo con Excel
/// en el Hito 7), y coma con punto decimal en la configuración inglesa.
enum SeparadorCsv {
  puntoYComa(';', ',', 'Punto y coma (;)'),
  coma(',', '.', 'Coma (,)');

  const SeparadorCsv(this.campo, this.decimal, this.etiqueta);

  final String campo;
  final String decimal;
  final String etiqueta;
}

/// Aviso obligatorio antes de exportar (sección 7, punto 10).
const avisoCsvSinCifrar = 'Este archivo NO está cifrado. Cualquiera que lo abra verá tus finanzas.';

const nombresTipoMovimiento = {
  TipoMovimiento.gasto: 'Gasto',
  TipoMovimiento.ingreso: 'Ingreso',
  TipoMovimiento.transferencia: 'Transferencia',
  TipoMovimiento.aporte: 'Aporte',
  TipoMovimiento.retiro: 'Retiro',
  TipoMovimiento.pagoCapital: 'Pago de capital',
  TipoMovimiento.ajuste: 'Ajuste',
};

/// Monto sin símbolo ni separador de miles, con el signo y el decimal indicados: `-1234.50`.
String montoParaCsv(Dinero monto, String decimal) {
  final absoluto = monto.centavos.abs();
  final texto = '${absoluto ~/ 100}$decimal${(absoluto % 100).toString().padLeft(2, '0')}';
  return monto.esNegativo ? '-$texto' : texto;
}

/// CSV de movimientos listo para Excel: UTF-8 con BOM (tildes correctas), fin de línea `\r\n`,
/// fechas `AAAA-MM-DD` y montos como números. Los montos son positivos salvo en los ajustes
/// (con signo); la columna «Tipo» dice si es gasto, ingreso, etc.
String movimientosACsv(
  List<Movimiento> movimientos, {
  required Map<String, String> categorias,
  required Map<String, String> cuentas,
  required Map<String, String> perfiles,
  required Map<String, String> personas,
  SeparadorCsv separador = SeparadorCsv.puntoYComa,
}) {
  final filas = <List<String>>[
    [
      'Fecha',
      'Tipo',
      'Categoría',
      'Cuenta origen',
      'Cuenta destino',
      'Perfil',
      'Persona',
      'Monto',
      'Nota',
    ],
    for (final m in movimientos)
      [
        m.fecha.iso,
        nombresTipoMovimiento[m.tipo]!,
        categorias[m.categoriaId] ?? '',
        cuentas[m.cuentaOrigenId] ?? '',
        cuentas[m.cuentaDestinoId] ?? '',
        perfiles[m.perfilId] ?? '',
        personas[m.personaId] ?? '',
        montoParaCsv(m.monto, separador.decimal),
        m.nota ?? '',
      ],
  ];
  return Csv(fieldDelimiter: separador.campo, lineDelimiter: '\r\n', addBom: true).encode(filas);
}
