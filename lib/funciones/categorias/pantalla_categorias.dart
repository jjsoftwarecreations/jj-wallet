import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/lista_administrable.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';

class PantallaCategorias extends ConsumerWidget {
  const PantallaCategorias({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libroId = ref.watch(libroActivoProvider);
    final repo = ref.watch(repoCategoriasProvider);

    Widget lista(List<Categoria> todas, TipoCategoria tipo) {
      final delTipo = todas.where((c) => c.tipo == tipo);
      return ListaAdministrable<Categoria>(
        activos: delTipo.where((c) => c.activa).toList(),
        archivados: delTipo.where((c) => !c.activa).toList(),
        idDe: (c) => c.id,
        titulo: (c) => c.nombre,
        icono: (c) => iconoDeCategoria(c.icono),
        textoVacio: 'No hay categorías de este tipo.',
        alEditar: (c) => abrirFormularioCategoria(context, libroId: libroId, categoria: c),
        alQuitar: (c) => repo.quitar(c.id),
        alReordenar: repo.reordenar,
        alReactivar: (c) => repo.fijarActiva(c.id, activa: true),
        alDeshacerBorrado: (c) => repo.restaurar(c.id),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) => ListView(
          children: [
            EncabezadoPantalla(
              titulo: 'Categorías',
              ayuda: 'Cómo agrupas los gastos e ingresos de este libro.',
              textoBoton: 'Nueva categoría',
              alBoton: () => abrirFormularioCategoria(
                context,
                libroId: libroId,
                tipo: DefaultTabController.of(context).index == 0
                    ? TipoCategoria.gasto
                    : TipoCategoria.ingreso,
              ),
            ),
            const TabBar(
              tabs: [
                Tab(text: 'Gastos'),
                Tab(text: 'Ingresos'),
              ],
            ),
            VistaAsync(
              ref.watch(categoriasDelLibroProvider(libroId)),
              datos: (categorias) => AnimatedBuilder(
                animation: DefaultTabController.of(context),
                builder: (context, _) => lista(
                  categorias,
                  DefaultTabController.of(context).index == 0
                      ? TipoCategoria.gasto
                      : TipoCategoria.ingreso,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Crea (sin [categoria]) o edita una categoría. El tipo solo se elige al crear.
Future<bool> abrirFormularioCategoria(
  BuildContext context, {
  required String libroId,
  Categoria? categoria,
  TipoCategoria tipo = TipoCategoria.gasto,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _FormularioCategoria(
        libroId: libroId,
        categoria: categoria,
        tipo: categoria?.tipo ?? tipo,
      ),
    ) ??
    false;

class _FormularioCategoria extends ConsumerStatefulWidget {
  const _FormularioCategoria({required this.libroId, required this.categoria, required this.tipo});

  final String libroId;
  final Categoria? categoria;
  final TipoCategoria tipo;

  @override
  ConsumerState<_FormularioCategoria> createState() => _FormularioCategoriaState();
}

class _FormularioCategoriaState extends ConsumerState<_FormularioCategoria> {
  late final _nombre = TextEditingController(text: widget.categoria?.nombre);
  late TipoCategoria _tipo = widget.tipo;
  late String _icono = widget.categoria?.icono ?? 'more_horiz';
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final repo = ref.read(repoCategoriasProvider);
    final datos = CategoriasCompanion(
      libroId: Value(widget.libroId),
      nombre: Value(_nombre.text),
      tipo: Value(_tipo),
      icono: Value(_icono),
    );
    final resultado = widget.categoria == null
        ? await repo.crear(datos)
        : await repo.editar(widget.categoria!.id, datos);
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
    title: Text(widget.categoria == null ? 'Nueva categoría' : 'Editar categoría'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nombre,
              autofocus: true,
              onSubmitted: (_) => _guardar(),
              decoration: const InputDecoration(labelText: 'Nombre', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            if (widget.categoria == null)
              SegmentedButton<TipoCategoria>(
                segments: const [
                  ButtonSegment(value: TipoCategoria.gasto, label: Text('Gasto')),
                  ButtonSegment(value: TipoCategoria.ingreso, label: Text('Ingreso')),
                ],
                selected: {_tipo},
                onSelectionChanged: (s) => setState(() => _tipo = s.single),
              ),
            const SizedBox(height: 16),
            const Text('Ícono'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final MapEntry(key: nombre, value: icono) in iconosCategoria.entries)
                  IconButton(
                    tooltip: nombresIconoCategoria[nombre] ?? nombre,
                    isSelected: _icono == nombre,
                    style: IconButton.styleFrom(
                      backgroundColor: _icono == nombre
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                    ),
                    onPressed: () => setState(() => _icono = nombre),
                    icon: Icon(icono),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextoError(_error),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
      FilledButton(onPressed: _guardar, child: const Text('Guardar')),
    ],
  );
}
