import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/lista_administrable.dart';
import '../../compartido/seguridad_ui.dart';
import '../../compartido/selector_periodo.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../motores/reportes.dart';

const nombresTipoPerfil = {
  TipoPerfil.mascota: 'Mascota',
  TipoPerfil.vehiculo: 'Vehículo',
  TipoPerfil.otro: 'Otro',
};

const iconosTipoPerfil = {
  TipoPerfil.mascota: Icons.pets,
  TipoPerfil.vehiculo: Icons.directions_car,
  TipoPerfil.otro: Icons.label_outline,
};

/// Perfiles de costo (Luna, Bolita, Minivan…). Son comunes a ambos libros. La pestaña
/// «Costos» (Hito 11) muestra cuánto cuesta cada uno; «Administrar», crearlos y archivarlos.
class PantallaPerfiles extends ConsumerWidget {
  const PantallaPerfiles({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DefaultTabController(
    length: 2,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EncabezadoPantalla(
          titulo: 'Perfiles',
          ayuda:
              'Etiqueta un gasto con un perfil para saber cuánto cuesta cada uno. Son comunes a '
              'ambos libros.',
          textoBoton: 'Nuevo perfil',
          alBoton: () => abrirFormularioPerfil(context),
        ),
        const TabBar(
          tabs: [
            Tab(text: 'Costos'),
            Tab(text: 'Administrar'),
          ],
        ),
        const Expanded(child: TabBarView(children: [_Costos(), _Administrar()])),
      ],
    ),
  );
}

class _Administrar extends ConsumerWidget {
  const _Administrar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoPerfilesProvider);
    return ListView(
      children: [
        VistaAsync(
          ref.watch(perfilesProvider),
          datos: (perfiles) => ListaAdministrable<Perfil>(
            activos: perfiles.where((p) => p.activo).toList(),
            archivados: perfiles.where((p) => !p.activo).toList(),
            idDe: (p) => p.id,
            titulo: (p) => p.nombre,
            subtitulo: (p) => [nombresTipoPerfil[p.tipo]!, ?p.notas].join(' · '),
            icono: (p) => iconosTipoPerfil[p.tipo]!,
            textoVacio: 'No hay perfiles.',
            alEditar: (p) => abrirFormularioPerfil(context, perfil: p),
            alQuitar: (p) => repo.quitar(p.id),
            alReactivar: (p) => repo.fijarActivo(p.id, activo: true),
            alDeshacerBorrado: (p) => repo.restaurar(p.id),
          ),
        ),
      ],
    );
  }
}

/// Costo de cada perfil (5.8): del mes, del año y promedio mensual, con desglose por categoría.
class _Costos extends ConsumerStatefulWidget {
  const _Costos();

  @override
  ConsumerState<_Costos> createState() => _CostosState();
}

class _CostosState extends ConsumerState<_Costos> {
  late Periodo _periodo = Fecha.desdeDateTime(ref.read(relojProvider)()).periodo;

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      SelectorPeriodo(periodo: _periodo, alCambiar: (p) => setState(() => _periodo = p)),
      VistaAsync(
        ref.watch(costosDePerfilesProvider(_periodo)),
        datos: (reporte) => reporte.perfiles.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('No hay perfiles. Créalos con «Nuevo perfil».'),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (:perfil, :costo) in reporte.perfiles)
                    _TarjetaCosto(
                      perfil: perfil,
                      costo: costo,
                      periodo: _periodo,
                      categorias: reporte.categorias,
                    ),
                ],
              ),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Text(
          'Solo cuentan los gastos etiquetados con el perfil, de ambos libros. El promedio divide '
          'el costo del año entre los meses que llevas usando JJ Wallet ese año.',
        ),
      ),
    ],
  );
}

class _TarjetaCosto extends StatelessWidget {
  const _TarjetaCosto({
    required this.perfil,
    required this.costo,
    required this.periodo,
    required this.categorias,
  });

  final Perfil perfil;
  final CostoPerfil costo;
  final Periodo periodo;
  final Map<String, Categoria> categorias;

  static Widget _celda(Widget hijo) => Padding(
    padding: const EdgeInsets.only(left: 24),
    child: Align(alignment: Alignment.centerRight, child: hijo),
  );

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final id = perfil.id;
    final desglose = ordenadoPorMonto(costo.anioPorCategoria);
    Widget cifra(String titulo, Dinero monto, String clave) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: tema.textTheme.bodySmall),
        Text(monto.formatear(), key: ValueKey(clave), style: tema.textTheme.titleMedium),
      ],
    );
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey('costo_$id'),
        leading: Icon(iconosTipoPerfil[perfil.tipo]),
        title: Text(perfil.activo ? perfil.nombre : '${perfil.nombre} (archivado)'),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Wrap(
            spacing: 32,
            runSpacing: 8,
            children: [
              cifra(periodo.nombre, costo.delMes, 'costo_mes_$id'),
              cifra('En ${periodo.anio}', costo.delAnio, 'costo_anio_$id'),
              cifra(
                costo.meses == 1
                    ? 'Promedio mensual (1 mes)'
                    : 'Promedio mensual (${costo.meses} meses)',
                costo.promedioMensual,
                'costo_promedio_$id',
              ),
            ],
          ),
        ),
        childrenPadding: const EdgeInsets.fromLTRB(72, 0, 24, 16),
        children: [
          if (desglose.isEmpty)
            Text('Sin gastos en ${periodo.anio}.')
          else
            Table(
              columnWidths: const {
                0: FlexColumnWidth(),
                1: IntrinsicColumnWidth(),
                2: IntrinsicColumnWidth(),
              },
              children: [
                TableRow(
                  children: [
                    Text('Categoría', style: tema.textTheme.labelMedium),
                    _celda(Text(periodo.nombre, style: tema.textTheme.labelMedium)),
                    _celda(Text('${periodo.anio}', style: tema.textTheme.labelMedium)),
                  ],
                ),
                for (final (id: categoriaId, :monto) in desglose)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(categorias[categoriaId]?.nombre ?? 'Sin categoría'),
                      ),
                      _celda(Text((costo.mesPorCategoria[categoriaId] ?? Dinero.cero).formatear())),
                      _celda(Text(monto.formatear(), key: ValueKey('desglose_${id}_$categoriaId'))),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

Future<bool> abrirFormularioPerfil(BuildContext context, {Perfil? perfil}) async =>
    await showDialog<bool>(context: context, builder: (_) => _FormularioPerfil(perfil)) ?? false;

class _FormularioPerfil extends ConsumerStatefulWidget {
  const _FormularioPerfil(this.perfil);

  final Perfil? perfil;

  @override
  ConsumerState<_FormularioPerfil> createState() => _FormularioPerfilState();
}

class _FormularioPerfilState extends ConsumerState<_FormularioPerfil> {
  late final _nombre = TextEditingController(text: widget.perfil?.nombre);
  late final _notas = TextEditingController(text: widget.perfil?.notas);
  late TipoPerfil _tipo = widget.perfil?.tipo ?? TipoPerfil.mascota;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _notas.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final repo = ref.read(repoPerfilesProvider);
    final notas = _notas.text.trim();
    final datos = PerfilesCompanion(
      nombre: Value(_nombre.text),
      tipo: Value(_tipo),
      notas: Value(notas.isEmpty ? null : notas),
    );
    final resultado = widget.perfil == null
        ? await repo.crear(datos)
        : await repo.editar(widget.perfil!.id, datos);
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito():
        Navigator.pop(context, true);
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.perfil == null ? 'Nuevo perfil' : 'Editar perfil'),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nombre,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<TipoPerfil>(
            isExpanded: true,
            initialValue: _tipo,
            decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
            items: [
              for (final MapEntry(key: tipo, value: nombre) in nombresTipoPerfil.entries)
                DropdownMenuItem(value: tipo, child: Text(nombre)),
            ],
            onChanged: (t) => setState(() => _tipo = t!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notas,
            onSubmitted: (_) => _guardar(),
            decoration: const InputDecoration(
              labelText: 'Notas (opcional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextoError(_error),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
      FilledButton(onPressed: _guardar, child: const Text('Guardar')),
    ],
  );
}
