import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../repositorios/repositorio_movimientos.dart';

/// Edita un gasto, ingreso o transferencia. Devuelve `true` si se guardó.
Future<bool> abrirEdicionMovimiento(BuildContext context, Movimiento movimiento) async =>
    await showDialog<bool>(context: context, builder: (_) => _FormularioMovimiento(movimiento)) ??
    false;

class _FormularioMovimiento extends ConsumerStatefulWidget {
  const _FormularioMovimiento(this.original);

  final Movimiento original;

  @override
  ConsumerState<_FormularioMovimiento> createState() => _FormularioMovimientoState();
}

class _FormularioMovimientoState extends ConsumerState<_FormularioMovimiento> {
  final _clave = GlobalKey<FormState>();
  late final _monto = TextEditingController(
    text: widget.original.monto.formatear(conSimbolo: false),
  );
  late final _nota = TextEditingController(text: widget.original.nota);
  late Fecha _fecha = widget.original.fecha;
  late String? _categoriaId = widget.original.categoriaId;
  late String? _origenId = widget.original.cuentaOrigenId;
  late String? _destinoId = widget.original.cuentaDestinoId;
  late String? _perfilId = widget.original.perfilId;
  String? _error;

  TipoMovimiento get _tipo => widget.original.tipo;

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(_fecha.anio, _fecha.mes, _fecha.dia),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null) {
      setState(() => _fecha = Fecha.desdeDateTime(elegida));
    }
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final datos = NuevoMovimiento(
      libroId: widget.original.libroId,
      tipo: _tipo,
      fecha: _fecha,
      monto: CampoDinero.leer(_monto)!,
      cuentaOrigenId: _origenId,
      cuentaDestinoId: _destinoId,
      categoriaId: _categoriaId,
      perfilId: _perfilId,
      nota: _nota.text,
    );
    final resultado = await ref.read(repoMovimientosProvider).editar(widget.original.id, datos);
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

  /// Lista desplegable que incluye el valor actual aunque esté archivado.
  Widget _desplegable<T>({
    required String etiqueta,
    required String? valor,
    required List<T> opciones,
    required String Function(T) id,
    required String Function(T) nombre,
    required bool Function(T) activo,
    required ValueChanged<String?> alCambiar,
    bool opcional = false,
  }) {
    final visibles = opciones.where((o) => activo(o) || id(o) == valor).toList();
    return DropdownButtonFormField<String?>(
      isExpanded: true,
      initialValue: valor,
      decoration: InputDecoration(labelText: etiqueta, border: const OutlineInputBorder()),
      items: [
        if (opcional) const DropdownMenuItem(child: Text('— Ninguno —')),
        for (final o in visibles)
          DropdownMenuItem(
            value: id(o),
            child: Text(activo(o) ? nombre(o) : '${nombre(o)} (archivada)'),
          ),
      ],
      validator: (v) => !opcional && v == null ? 'Elige una opción.' : null,
      onChanged: alCambiar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final libroId = widget.original.libroId;
    final categorias = (ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[])
        .where(
          (c) =>
              c.tipo ==
              (_tipo == TipoMovimiento.ingreso ? TipoCategoria.ingreso : TipoCategoria.gasto),
        )
        .toList();
    final cuentas = ref.watch(cuentasDelLibroProvider(libroId)).value ?? <Cuenta>[];
    final perfiles = ref.watch(perfilesProvider).value ?? <Perfil>[];

    Widget cuenta(String etiqueta, String? valor, ValueChanged<String?> alCambiar) =>
        _desplegable<Cuenta>(
          etiqueta: etiqueta,
          valor: valor,
          opciones: cuentas,
          id: (c) => c.id,
          nombre: (c) => c.nombre,
          activo: (c) => c.activa,
          alCambiar: alCambiar,
        );

    return AlertDialog(
      title: Text(
        'Editar ${switch (_tipo) {
          TipoMovimiento.ingreso => 'ingreso',
          TipoMovimiento.transferencia => 'transferencia',
          _ => 'gasto',
        }}',
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _clave,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _elegirFecha,
                    icon: const Icon(Icons.event),
                    label: Text(_fecha.larga),
                  ),
                ),
                const SizedBox(height: 8),
                CampoDinero(
                  controlador: _monto,
                  etiqueta: 'Monto',
                  permitirCero: false,
                  autofocus: true,
                  alEnviar: _guardar,
                ),
                const SizedBox(height: 16),
                if (_tipo != TipoMovimiento.transferencia) ...[
                  _desplegable<Categoria>(
                    etiqueta: 'Categoría',
                    valor: _categoriaId,
                    opciones: categorias,
                    id: (c) => c.id,
                    nombre: (c) => c.nombre,
                    activo: (c) => c.activa,
                    alCambiar: (v) => setState(() => _categoriaId = v),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_tipo == TipoMovimiento.ingreso)
                  cuenta('Cuenta donde entra', _destinoId, (v) => setState(() => _destinoId = v))
                else
                  cuenta(
                    _tipo == TipoMovimiento.transferencia ? 'Desde la cuenta' : 'Cuenta o medio',
                    _origenId,
                    (v) => setState(() => _origenId = v),
                  ),
                const SizedBox(height: 16),
                if (_tipo == TipoMovimiento.transferencia) ...[
                  cuenta('Hacia la cuenta', _destinoId, (v) => setState(() => _destinoId = v)),
                  const SizedBox(height: 16),
                ],
                if (_tipo == TipoMovimiento.gasto) ...[
                  _desplegable<Perfil>(
                    etiqueta: 'Perfil',
                    valor: _perfilId,
                    opciones: perfiles,
                    id: (p) => p.id,
                    nombre: (p) => p.nombre,
                    activo: (p) => p.activo,
                    opcional: true,
                    alCambiar: (v) => setState(() => _perfilId = v),
                  ),
                  const SizedBox(height: 16),
                ],
                TextField(
                  controller: _nota,
                  decoration: const InputDecoration(
                    labelText: 'Nota (opcional)',
                    border: OutlineInputBorder(),
                  ),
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
