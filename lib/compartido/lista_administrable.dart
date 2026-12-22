import 'package:flutter/material.dart';

import '../core/resultado.dart';
import '../repositorios/repositorio_catalogos.dart';
import 'administracion_ui.dart';
import 'seguridad_ui.dart';

/// Lista de un catálogo (cuentas, categorías, perfiles o atajos) con las mismas acciones en todas
/// las pantallas: editar, reordenar (arrastrando o con «Subir»/«Bajar» desde el teclado),
/// quitar (borra o archiva según su uso) y reactivar las archivadas.
class ListaAdministrable<T> extends StatelessWidget {
  const ListaAdministrable({
    required this.activos,
    required this.idDe,
    required this.titulo,
    required this.alEditar,
    required this.alQuitar,
    this.archivados = const [],
    this.subtitulo,
    this.icono,
    this.prefijo,
    this.alReordenar,
    this.alReactivar,
    this.alDeshacerBorrado,
    this.textoVacio = 'Todavía no hay nada aquí.',
    this.accionesExtra,
    super.key,
  });

  final List<T> activos;
  final List<T> archivados;
  final String Function(T) idDe;
  final String Function(T) titulo;
  final String? Function(T)? subtitulo;
  final IconData Function(T)? icono;

  /// Texto antes del título (por ejemplo, el número del atajo).
  final String Function(int indice)? prefijo;
  final void Function(T) alEditar;
  final Future<Resultado<Quitado>> Function(T) alQuitar;
  final Future<void> Function(List<String> ids)? alReordenar;
  final Future<Resultado<void>> Function(T)? alReactivar;
  final Future<void> Function(T)? alDeshacerBorrado;
  final String textoVacio;

  /// Acciones adicionales del menú de cada fila (por ejemplo, «Ajustar al saldo real»); una
  /// función que devuelve la lista según el elemento, vacía si no aplica.
  final List<(String, void Function(T))> Function(T)? accionesExtra;

  Future<void> _mover(int desde, int hasta) async {
    final ids = activos.map(idDe).toList();
    final id = ids.removeAt(desde);
    ids.insert(hasta, id);
    await alReordenar!(ids);
  }

  Future<void> _quitar(BuildContext context, T item) async {
    final nombre = titulo(item);
    final seguro = await confirmar(
      context,
      titulo: '¿Eliminar «$nombre»?',
      mensaje:
          'Si ya tiene movimientos u otros registros asociados, se archivará en vez de borrarse: '
          'desaparece de las listas, pero sus datos se conservan.',
      accion: 'Eliminar',
    );
    if (!seguro || !context.mounted) {
      return;
    }
    final resultado = await alQuitar(item);
    if (!context.mounted) {
      return;
    }
    switch (resultado) {
      case Exito(valor: Quitado.eliminado):
        avisar(
          context,
          'Se eliminó «$nombre».',
          accion: alDeshacerBorrado == null ? null : 'Deshacer',
          alAccion: alDeshacerBorrado == null ? null : () => alDeshacerBorrado!(item),
        );
      case Exito(valor: Quitado.archivado):
        avisar(
          context,
          '«$nombre» tiene registros asociados: se archivó y sus datos se conservan.',
        );
      case Fallo(:final error):
        avisar(context, mensajeDeError(error));
    }
  }

  Future<void> _reactivar(BuildContext context, T item) async {
    final resultado = await alReactivar!(item);
    if (!context.mounted) {
      return;
    }
    if (resultado case Fallo(:final error)) {
      avisar(context, mensajeDeError(error));
    }
  }

  Widget _fila(BuildContext context, T item, int indice) {
    final ultimo = indice == activos.length - 1;
    final texto = subtitulo?.call(item);
    return ListTile(
      key: ValueKey(idDe(item)),
      leading: icono == null ? null : Icon(icono!(item)),
      title: Text('${prefijo?.call(indice) ?? ''}${titulo(item)}'),
      subtitle: texto == null ? null : Text(texto),
      onTap: () => alEditar(item),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PopupMenuButton<String>(
            tooltip: 'Opciones de «${titulo(item)}»',
            onSelected: (opcion) {
              final extra = accionesExtra?.call(item).where((a) => a.$1 == opcion).firstOrNull;
              if (extra != null) {
                return extra.$2(item);
              }
              switch (opcion) {
                case 'editar':
                  alEditar(item);
                case 'subir':
                  _mover(indice, indice - 1);
                case 'bajar':
                  _mover(indice, indice + 1);
                default:
                  _quitar(context, item);
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'editar', child: Text('Editar')),
              if (alReordenar != null && indice > 0)
                const PopupMenuItem(value: 'subir', child: Text('Subir')),
              if (alReordenar != null && !ultimo)
                const PopupMenuItem(value: 'bajar', child: Text('Bajar')),
              for (final (nombre, _) in accionesExtra?.call(item) ?? <(String, void Function(T))>[])
                PopupMenuItem(value: nombre, child: Text(nombre)),
              const PopupMenuItem(value: 'quitar', child: Text('Eliminar')),
            ],
          ),
          if (alReordenar != null)
            ReorderableDragStartListener(
              index: indice,
              child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_handle)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lista = activos.isEmpty
        ? Padding(padding: const EdgeInsets.all(24), child: Text(textoVacio))
        : ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: activos.length,
            onReorderItem: (desde, hasta) {
              if (alReordenar != null) {
                _mover(desde, hasta);
              }
            },
            itemBuilder: (context, i) => _fila(context, activos[i], i),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        lista,
        if (archivados.isNotEmpty)
          ExpansionTile(
            title: Text('Archivados (${archivados.length})'),
            subtitle: const Text('No aparecen al registrar; sus datos se conservan.'),
            children: [
              for (final item in archivados)
                ListTile(
                  leading: icono == null ? null : Icon(icono!(item)),
                  title: Text(titulo(item)),
                  trailing: alReactivar == null
                      ? null
                      : TextButton(
                          onPressed: () => _reactivar(context, item),
                          child: const Text('Reactivar'),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}
