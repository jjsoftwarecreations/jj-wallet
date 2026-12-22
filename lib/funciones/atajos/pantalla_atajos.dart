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
import '../../repositorios/repositorio_catalogos.dart';

/// Atajos del libro: gastos frecuentes que se registran con su nombre o su número (Hito 5).
class PantallaAtajos extends ConsumerWidget {
  const PantallaAtajos({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libroId = ref.watch(libroActivoProvider);
    final repo = ref.watch(repoAtajosProvider);
    final categorias = {
      for (final c in ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[])
        c.id: c,
    };
    final cuentas = {
      for (final c in ref.watch(cuentasDelLibroProvider(libroId)).value ?? <Cuenta>[]) c.id: c,
    };

    String detalle(Atajo a) => [
      categorias[a.categoriaId]?.nombre ?? 'categoría no encontrada',
      if (a.monto != null) a.monto!.formatear(),
      if (a.cuentaId != null) cuentas[a.cuentaId]?.nombre ?? 'cuenta no encontrada',
    ].join(' · ');

    return ListView(
      children: [
        EncabezadoPantalla(
          titulo: 'Atajos',
          ayuda:
              'Gastos frecuentes de este libro. Al registrar, escribe su nombre o su número y '
              'pulsa Enter para llenar todo.',
          textoBoton: 'Nuevo atajo',
          alBoton: () => abrirFormularioAtajo(context, libroId: libroId),
        ),
        VistaAsync(
          ref.watch(atajosDelLibroProvider(libroId)),
          datos: (atajos) => ListaAdministrable<Atajo>(
            activos: atajos,
            idDe: (a) => a.id,
            titulo: (a) => a.nombre,
            prefijo: (i) => '${i + 1}. ',
            subtitulo: detalle,
            icono: (a) => iconoDeCategoria(categorias[a.categoriaId]?.icono),
            textoVacio: 'Este libro todavía no tiene atajos.',
            alEditar: (a) => abrirFormularioAtajo(context, libroId: libroId, atajo: a),
            alQuitar: (a) async {
              await repo.quitar(a.id);
              return const Exito(Quitado.eliminado);
            },
            alReordenar: repo.reordenar,
            alDeshacerBorrado: (a) => repo.restaurar(a.id),
          ),
        ),
      ],
    );
  }
}

Future<bool> abrirFormularioAtajo(
  BuildContext context, {
  required String libroId,
  Atajo? atajo,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _FormularioAtajo(libroId: libroId, atajo: atajo),
    ) ??
    false;

class _FormularioAtajo extends ConsumerStatefulWidget {
  const _FormularioAtajo({required this.libroId, required this.atajo});

  final String libroId;
  final Atajo? atajo;

  @override
  ConsumerState<_FormularioAtajo> createState() => _FormularioAtajoState();
}

class _FormularioAtajoState extends ConsumerState<_FormularioAtajo> {
  final _clave = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.atajo?.nombre);
  late final _monto = TextEditingController(
    text: widget.atajo?.monto?.formatear(conSimbolo: false),
  );
  late String? _categoriaId = widget.atajo?.categoriaId;
  late String? _cuentaId = widget.atajo?.cuentaId;
  late String? _perfilId = widget.atajo?.perfilId;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final repo = ref.read(repoAtajosProvider);
    final datos = AtajosCompanion(
      libroId: Value(widget.libroId),
      nombre: Value(_nombre.text),
      categoriaId: Value(_categoriaId!),
      monto: Value(CampoDinero.leer(_monto)),
      cuentaId: Value(_cuentaId),
      perfilId: Value(_perfilId),
    );
    final resultado = widget.atajo == null
        ? await repo.crear(datos)
        : await repo.editar(widget.atajo!.id, datos);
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
  Widget build(BuildContext context) {
    final categorias = (ref.watch(categoriasDelLibroProvider(widget.libroId)).value ?? [])
        .where((c) => c.activa)
        .toList();
    final cuentas = (ref.watch(cuentasDelLibroProvider(widget.libroId)).value ?? [])
        .where((c) => c.activa)
        .toList();
    final perfiles = (ref.watch(perfilesProvider).value ?? []).where((p) => p.activo).toList();

    return AlertDialog(
      title: Text(widget.atajo == null ? 'Nuevo atajo' : 'Editar atajo'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _clave,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nombre,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    hintText: 'Por ejemplo: Gasolina Minivan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe un nombre.' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _categoriaId,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final c in categorias)
                      DropdownMenuItem(
                        value: c.id,
                        child: Text(
                          c.tipo == TipoCategoria.ingreso ? '${c.nombre} (ingreso)' : c.nombre,
                        ),
                      ),
                  ],
                  validator: (v) => v == null ? 'Elige una categoría.' : null,
                  onChanged: (v) => setState(() => _categoriaId = v),
                ),
                const SizedBox(height: 16),
                CampoDinero(
                  controlador: _monto,
                  etiqueta: 'Monto (opcional)',
                  obligatorio: false,
                  permitirCero: false,
                  ayuda: 'Vacío si el monto cambia cada vez.',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: _cuentaId,
                  decoration: const InputDecoration(
                    labelText: 'Cuenta o medio de pago (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(child: Text('— Sin cuenta fija —')),
                    for (final c in cuentas) DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                  ],
                  onChanged: (v) => setState(() => _cuentaId = v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: _perfilId,
                  decoration: const InputDecoration(
                    labelText: 'Perfil (opcional)',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem(child: Text('— Ninguno —')),
                    for (final p in perfiles) DropdownMenuItem(value: p.id, child: Text(p.nombre)),
                  ],
                  onChanged: (v) => setState(() => _perfilId = v),
                ),
                const SizedBox(height: 16),
                TextoError(_error),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
