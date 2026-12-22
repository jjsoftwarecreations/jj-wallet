import 'package:flutter/material.dart';

import '../../compartido/colores.dart';
import '../../core/dinero.dart';
import '../../motores/amortizacion_alemana.dart';

/// Resultado de comparar la tabla calculada con la del banco.
class TarjetaComparacion extends StatelessWidget {
  const TarjetaComparacion(this.diferencias, {super.key});

  final List<DiferenciaCuota> diferencias;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final coincide = diferencias.isEmpty;
    return Card(
      key: const Key('comparacion_tablas'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      color: coincide ? esquema.contenedorExito : esquema.contenedorAdvertencia,
      child: ListTile(
        leading: Icon(
          coincide ? Icons.verified_outlined : Icons.difference_outlined,
          color: coincide ? esquema.sobreContenedorExito : esquema.sobreContenedorAdvertencia,
        ),
        title: Text(
          coincide
              ? 'La tabla del banco coincide al centavo con la calculada.'
              : diferencias.length == 1
              ? '1 cuota no coincide con la calculada. Manda la tabla del banco.'
              : '${diferencias.length} cuotas no coinciden con la calculada. Manda la tabla '
                    'del banco.',
          style: TextStyle(
            color: coincide ? esquema.sobreContenedorExito : esquema.sobreContenedorAdvertencia,
          ),
        ),
        subtitle: coincide
            ? null
            : Text(
                [
                  for (final d in diferencias.take(5))
                    'Cuota ${d.numero}: ${d.campos.join(', ')}'
                        '${d.diferenciaTotal.esCero ? '' : ' (total ${_conSigno(d.diferenciaTotal)})'}',
                  if (diferencias.length > 5) '… y ${diferencias.length - 5} más.',
                ].join('\n'),
              ),
      ),
    );
  }

  static String _conSigno(Dinero m) => m.esNegativo ? m.formatear() : '+${m.formatear()}';
}

/// Avisos de la tabla importada del banco, plegados.
class TarjetaAvisos extends StatelessWidget {
  const TarjetaAvisos(this.avisos, {super.key});

  final List<String> avisos;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
    child: ExpansionTile(
      leading: const Icon(Icons.info_outline),
      title: Text(
        avisos.length == 1
            ? '1 aviso sobre la tabla del banco'
            : '${avisos.length} avisos sobre la tabla del banco',
      ),
      childrenPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final a in avisos) Text('• $a')],
    ),
  );
}

/// Primera y última cuota, intereses, seguros y total de una tabla.
class TarjetaResumenTabla extends StatelessWidget {
  const TarjetaResumenTabla(this.tabla, {super.key});

  final List<Cuota> tabla;

  @override
  Widget build(BuildContext context) {
    final resumen = ResumenTabla.de(tabla);
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 32,
          runSpacing: 12,
          children: [
            Cifra('Primera cuota', tabla.first.total, clave: 'tabla_primera'),
            Cifra('Última cuota', tabla.last.total, clave: 'tabla_ultima'),
            Cifra('Intereses', resumen.interes, clave: 'tabla_intereses'),
            Cifra('Seguros', resumen.seguros, clave: 'tabla_seguros'),
            Cifra('Total a pagar (${resumen.cuotas} cuotas)', resumen.total, clave: 'tabla_total'),
          ],
        ),
      ),
    );
  }
}

/// Un título pequeño con un monto destacado debajo.
class Cifra extends StatelessWidget {
  const Cifra(this.titulo, this.monto, {this.clave, super.key});

  final String titulo;
  final Dinero monto;

  /// Clave del texto del monto (para las pruebas).
  final String? clave;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: tema.textTheme.bodySmall),
        Text(
          monto.formatear(),
          key: clave == null ? null : Key(clave!),
          style: tema.textTheme.titleMedium,
        ),
      ],
    );
  }
}

/// La tabla de cuotas. Con [estado], agrega una columna con el estado de cada cuota y otra con
/// [accion] (por ejemplo, «Pagar» o «Deshacer»).
class TablaCuotas extends StatelessWidget {
  const TablaCuotas(this.cuotas, {this.diferentes = const {}, this.estado, this.accion, super.key});

  final List<Cuota> cuotas;

  /// Números de cuota que no coinciden entre ambas tablas (se resaltan).
  final Set<int> diferentes;
  final String Function(Cuota c)? estado;
  final Widget? Function(Cuota c)? accion;

  @override
  Widget build(BuildContext context) {
    // Ámbar, no rojo: que una cuota no coincida con la calculada no es un error (manda la del
    // banco).
    final resaltado = Theme.of(context).colorScheme.contenedorAdvertencia;
    DataCell monto(Dinero m) =>
        DataCell(Align(alignment: Alignment.centerRight, child: Text(m.formatear())));
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 24,
          columns: [
            const DataColumn(label: Text('N.º'), numeric: true),
            const DataColumn(label: Text('Vence')),
            const DataColumn(label: Text('Capital'), numeric: true),
            const DataColumn(label: Text('Interés'), numeric: true),
            const DataColumn(label: Text('Seguros'), numeric: true),
            const DataColumn(label: Text('Cuota'), numeric: true),
            const DataColumn(label: Text('Saldo'), numeric: true),
            if (estado != null) ...[
              const DataColumn(label: Text('Estado')),
              const DataColumn(label: Text('')),
            ],
          ],
          rows: [
            for (final c in cuotas)
              DataRow(
                color: diferentes.contains(c.numero) ? WidgetStatePropertyAll(resaltado) : null,
                cells: [
                  DataCell(Text('${c.numero}')),
                  DataCell(Text(c.fechaVencimiento.corta)),
                  monto(c.capital),
                  monto(c.interes),
                  monto(c.seguros),
                  monto(c.total),
                  monto(c.saldoDespues),
                  if (estado != null) ...[
                    DataCell(Text(estado!(c), key: ValueKey('estado_cuota_${c.numero}'))),
                    DataCell(accion?.call(c) ?? const SizedBox.shrink()),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}
