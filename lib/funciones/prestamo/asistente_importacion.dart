import 'package:flutter/material.dart';

import '../../compartido/colores.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/resultado.dart';
import '../../datos/importar_tabla_banco.dart';

/// Filas del archivo que se muestran como vista previa.
const _filasVistaPrevia = 8;

/// Asistente de mapeo de columnas (Hitos 12 y 19): la persona indica qué es cada columna de la
/// tabla del banco (de un Excel o un CSV) y ve en vivo cuántas cuotas se leen o qué falla. Con
/// [textoCsv] también puede probar otro separador. Devuelve la tabla, o `null` si cancela.
Future<TablaImportada?> abrirAsistenteImportacion(
  BuildContext context,
  List<List<String>> filas, {
  String? textoCsv,
}) => showDialog<TablaImportada>(
  context: context,
  builder: (_) => _AsistenteImportacion(filas, textoCsv),
);

class _AsistenteImportacion extends StatefulWidget {
  const _AsistenteImportacion(this.filas, this.textoCsv);

  final List<List<String>> filas;
  final String? textoCsv;

  @override
  State<_AsistenteImportacion> createState() => _AsistenteImportacionState();
}

class _AsistenteImportacionState extends State<_AsistenteImportacion> {
  var _separador = SeparadorImportacion.automatico;
  late List<List<String>> _filas;
  late MapeoColumnas _mapeo;

  @override
  void initState() {
    super.initState();
    _leer();
  }

  void _leer() {
    final texto = widget.textoCsv;
    _filas = texto == null || _separador == SeparadorImportacion.automatico
        ? widget.filas
        : desdeElEncabezado(leerFilasCsv(texto, separador: _separador)).filas;
    _mapeo = adivinarMapeo(_filas);
  }

  int get _columnas => _filas.fold(0, (maximo, f) => f.length > maximo ? f.length : maximo);

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final resultado = _filas.isEmpty
        ? const Fallo<TablaImportada>(ErrorValidacion('vacio', 'El archivo está vacío.'))
        : interpretarTabla(_filas, _mapeo);
    return AlertDialog(
      title: const Text('Importar la tabla del banco'),
      content: SizedBox(
        width: 900,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 24,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.textoCsv != null)
                  SizedBox(
                    width: 240,
                    child: DropdownButtonFormField<SeparadorImportacion>(
                      isExpanded: true,
                      initialValue: _separador,
                      decoration: const InputDecoration(
                        labelText: 'Separador',
                        border: OutlineInputBorder(),
                      ),
                      items: [
                        for (final s in SeparadorImportacion.values)
                          DropdownMenuItem(value: s, child: Text(s.etiqueta)),
                      ],
                      onChanged: (s) => setState(() {
                        _separador = s!;
                        _leer();
                      }),
                    ),
                  ),
                SizedBox(
                  width: 320,
                  child: CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('La primera fila es el encabezado'),
                    value: _mapeo.conEncabezado,
                    onChanged: (v) =>
                        setState(() => _mapeo = _mapeo.conPrimeraFilaComoEncabezado(v!)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Indica qué es cada columna. Obligatorias: vencimiento, capital e interés. Si hay '
              'varias columnas de seguros o cargos, se suman; si no hay ninguna pero sí la cuota '
              'total, los seguros son la diferencia. El dividendo (capital + interés) solo se usa '
              'para revisar.',
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _vistaPrevia(tema),
                ),
              ),
            ),
            const SizedBox(height: 12),
            switch (resultado) {
              Exito(valor: final tabla) => Text(
                tabla.cuotas.length == 1
                    ? 'Se leerá 1 cuota.'
                    : 'Se leerán ${tabla.cuotas.length} cuotas.',
                key: const Key('resultado_importacion'),
                style: TextStyle(color: tema.colorScheme.exito, fontWeight: FontWeight.w600),
              ),
              Fallo(:final error) => Text(
                mensajeDeError(error),
                key: const Key('resultado_importacion'),
                style: TextStyle(color: tema.colorScheme.error),
              ),
            },
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: switch (resultado) {
            Exito(valor: final tabla) => () => Navigator.pop(context, tabla),
            Fallo() => null,
          },
          child: const Text('Importar'),
        ),
      ],
    );
  }

  Widget _vistaPrevia(ThemeData tema) {
    final columnas = _columnas;
    final encabezado = _mapeo.conEncabezado && _filas.isNotEmpty ? _filas.first : null;
    final datos = _filas.skip(encabezado == null ? 0 : 1).take(_filasVistaPrevia).toList();
    String celda(List<String> fila, int i) => i < fila.length ? fila[i] : '';
    return DataTable(
      headingRowHeight: encabezado == null ? 64 : 88,
      columnSpacing: 16,
      columns: [
        for (var i = 0; i < columnas; i++)
          DataColumn(
            label: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ancho fijo: con muchas columnas (la tabla de un banco puede traer 18) caben más a
                // la vista.
                SizedBox(
                  width: 150,
                  child: DropdownButton<CampoTabla?>(
                    key: ValueKey('columna_$i'),
                    isExpanded: true,
                    value: i < _mapeo.porColumna.length ? _mapeo.porColumna[i] : null,
                    hint: const Text('Ignorar'),
                    items: [
                      const DropdownMenuItem<CampoTabla?>(child: Text('Ignorar')),
                      for (final campo in CampoTabla.values)
                        DropdownMenuItem(
                          value: campo,
                          child: Text(campo.etiqueta, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (campo) => setState(() => _mapeo = _conColumna(i, campo)),
                  ),
                ),
                if (encabezado != null)
                  Text(celda(encabezado, i), style: tema.textTheme.labelMedium),
              ],
            ),
          ),
      ],
      rows: [
        for (final fila in datos)
          DataRow(cells: [for (var i = 0; i < columnas; i++) DataCell(Text(celda(fila, i)))]),
      ],
    );
  }

  /// El mapeo puede tener menos columnas que el archivo (filas irregulares): se completa.
  MapeoColumnas _conColumna(int columna, CampoTabla? campo) {
    final completo = MapeoColumnas([
      for (var i = 0; i < _columnas; i++)
        i < _mapeo.porColumna.length ? _mapeo.porColumna[i] : null,
    ], conEncabezado: _mapeo.conEncabezado);
    return completo.conColumna(columna, campo);
  }
}
