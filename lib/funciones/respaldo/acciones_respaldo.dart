import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/controlador_sesion.dart';
import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/fechas.dart';
import '../../datos/base/app_database.dart';
import '../../datos/exportar_csv.dart';
import '../../datos/respaldo.dart';
import '../../repositorios/repositorio_ajustes.dart';

const _grupoRespaldo = XTypeGroup(label: 'Respaldo de JJ Wallet', extensions: [extensionRespaldo]);

String _conExtension(String ruta, String extension) =>
    ruta.toLowerCase().endsWith('.$extension') ? ruta : '$ruta.$extension';

/// Pide dónde guardar y crea el respaldo `.jjwallet` (Ajustes y panel Pendientes).
Future<void> crearRespaldoInteractivo(BuildContext context, WidgetRef ref) async {
  final destino = await getSaveLocation(
    suggestedName: 'JJ_Wallet_respaldo_${Fecha.hoy().iso}.$extensionRespaldo',
    acceptedTypeGroups: const [_grupoRespaldo],
  );
  if (destino == null || !context.mounted) {
    return;
  }
  final archivo = File(_conExtension(destino.path, extensionRespaldo));
  try {
    await ref.read(controladorSesionProvider.notifier).crearRespaldo(archivo);
    if (context.mounted) {
      avisar(
        context,
        'Respaldo guardado en ${archivo.path}. Guárdalo también fuera de esta PC (una USB, por '
        'ejemplo).',
      );
    }
  } on Object catch (e) {
    if (context.mounted) {
      avisar(context, mensajeDeError(e));
    }
  }
}

/// Elige un archivo `.jjwallet` para restaurar.
Future<File?> elegirRespaldo() async {
  final elegido = await openFile(acceptedTypeGroups: const [_grupoRespaldo]);
  return elegido == null ? null : File(elegido.path);
}

/// Momento del último respaldo manual, en vivo (para el recordatorio de Pendientes y Ajustes).
final ultimoRespaldoProvider = StreamProvider.autoDispose<DateTime?>(
  (ref) => ref
      .watch(repoAjustesProvider)
      .observar(ClavesAjuste.ultimoRespaldo)
      .map((valor) => valor == null ? null : DateTime.tryParse(valor)),
);

/// «Hoy», «ayer» o «hace N días».
String haceCuanto(DateTime momento, DateTime ahora) {
  final dias = DateTime(ahora.year, ahora.month, ahora.day)
      .difference(DateTime(momento.toLocal().year, momento.toLocal().month, momento.toLocal().day))
      .inDays;
  return switch (dias) {
    <= 0 => 'hoy',
    1 => 'ayer',
    _ => 'hace $dias días',
  };
}

/// Diálogo para exportar movimientos a CSV (sección 7, punto 10: con aviso explícito).
Future<void> exportarCsvInteractivo(BuildContext context) =>
    showDialog<void>(context: context, builder: (_) => const _DialogoExportar());

class _DialogoExportar extends ConsumerStatefulWidget {
  const _DialogoExportar();

  @override
  ConsumerState<_DialogoExportar> createState() => _DialogoExportarState();
}

class _DialogoExportarState extends ConsumerState<_DialogoExportar> {
  late String _libroId = ref.read(libroActivoProvider);
  Fecha _desde = Periodo.actual().primerDia;
  Fecha _hasta = Fecha.hoy();
  SeparadorCsv _separador = SeparadorCsv.puntoYComa;

  @override
  void initState() {
    super.initState();
    _cargarSeparador();
  }

  /// La última elección de la persona (si todo salió en una columna, habrá cambiado de separador).
  Future<void> _cargarSeparador() async {
    final guardado = await ref.read(repoAjustesProvider).leer(ClavesAjuste.separadorCsv);
    final separador = SeparadorCsv.values.where((s) => s.name == guardado).firstOrNull;
    if (separador != null && mounted) {
      setState(() => _separador = separador);
    }
  }

  String? _error;

  Future<void> _elegir(bool desde) async {
    final actual = desde ? _desde : _hasta;
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(actual.anio, actual.mes, actual.dia),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null) {
      setState(() {
        if (desde) {
          _desde = Fecha.desdeDateTime(elegida);
        } else {
          _hasta = Fecha.desdeDateTime(elegida);
        }
      });
    }
  }

  Future<void> _exportar(List<Libro> libros) async {
    if (_hasta.esAntesDe(_desde)) {
      setState(() => _error = 'La fecha final es anterior a la inicial.');
      return;
    }
    final seguro = await confirmar(
      context,
      titulo: 'Archivo sin cifrar',
      mensaje:
          '$avisoCsvSinCifrar\n\nGuárdalo solo donde nadie más tenga acceso y bórralo cuando ya '
          'no lo necesites.',
      accion: 'Exportar de todos modos',
    );
    if (!seguro || !mounted) {
      return;
    }
    final libro = libros.firstWhere((l) => l.id == _libroId);
    final destino = await getSaveLocation(
      suggestedName:
          'JJ_Wallet_${libro.nombre.replaceAll(' ', '_')}_${_desde.iso}_a_${_hasta.iso}.csv',
      acceptedTypeGroups: const [
        XTypeGroup(label: 'CSV para Excel', extensions: ['csv']),
      ],
    );
    if (destino == null || !mounted) {
      return;
    }
    try {
      final db = ref.read(baseDatosProvider);
      final movimientos = await ref
          .read(repoMovimientosProvider)
          .entreFechas(_libroId, _desde, _hasta);
      final texto = movimientosACsv(
        movimientos,
        categorias: {for (final c in await db.select(db.categorias).get()) c.id: c.nombre},
        cuentas: {for (final c in await db.select(db.cuentas).get()) c.id: c.nombre},
        perfiles: {for (final p in await db.select(db.perfiles).get()) p.id: p.nombre},
        personas: {for (final p in await db.select(db.personas).get()) p.id: p.nombre},
        separador: _separador,
      );
      final archivo = File(_conExtension(destino.path, 'csv'));
      await archivo.writeAsBytes(utf8.encode(texto), flush: true);
      await ref.read(repoAjustesProvider).guardar(ClavesAjuste.separadorCsv, _separador.name);
      if (mounted) {
        Navigator.pop(context);
        avisar(context, 'Se exportaron ${movimientos.length} movimientos a ${archivo.path}.');
      }
    } on Object catch (e) {
      setState(() => _error = mensajeDeError(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final libros = ref.watch(librosProvider).value ?? const <Libro>[];
    return AlertDialog(
      title: const Text('Exportar movimientos a CSV'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: _libroId,
              decoration: const InputDecoration(labelText: 'Libro', border: OutlineInputBorder()),
              items: [for (final l in libros) DropdownMenuItem(value: l.id, child: Text(l.nombre))],
              onChanged: (v) => setState(() => _libroId = v!),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _elegir(true),
                    icon: const Icon(Icons.event),
                    label: Text('Desde ${_desde.corta}'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => _elegir(false),
                    icon: const Icon(Icons.event),
                    label: Text('Hasta ${_hasta.corta}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Separador'),
            const SizedBox(height: 8),
            SegmentedButton<SeparadorCsv>(
              segments: [
                for (final s in SeparadorCsv.values)
                  ButtonSegment(value: s, label: Text(s.etiqueta)),
              ],
              selected: {_separador},
              onSelectionChanged: (s) => setState(() => _separador = s.single),
            ),
            const SizedBox(height: 8),
            const Text(
              'Si al abrirlo en Excel todo aparece en una sola columna, vuelve a exportar con el otro '
              'separador.',
            ),
            const SizedBox(height: 12),
            Text(avisoCsvSinCifrar, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 8),
            TextoError(_error),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: libros.isEmpty ? null : () => _exportar(libros),
          child: const Text('Exportar…'),
        ),
      ],
    );
  }
}
