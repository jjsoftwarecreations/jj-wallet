import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/colores.dart';
import '../../compartido/lista_administrable.dart';
import '../../compartido/seguridad_ui.dart';
import '../../compartido/selector_periodo.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../repositorios/repositorio_checklist.dart';
import '../../repositorios/repositorio_movimientos.dart';

/// Checklist de inicio de mes (Hito 10) y administración de los pagos recurrentes.
class PantallaChecklist extends ConsumerStatefulWidget {
  const PantallaChecklist({super.key});

  @override
  ConsumerState<PantallaChecklist> createState() => _PantallaChecklistState();
}

class _PantallaChecklistState extends ConsumerState<PantallaChecklist> {
  Periodo _periodo = Periodo.actual();

  @override
  void initState() {
    super.initState();
    _generar();
  }

  /// Al ver un mes se crean las ocurrencias que falten (es idempotente).
  Future<void> _generar() => ref.read(repoChecklistProvider).generar(_periodo);

  void _cambiarMes(Periodo periodo) {
    setState(() => _periodo = periodo);
    _generar();
  }

  @override
  Widget build(BuildContext context) {
    final libroId = ref.watch(libroActivoProvider);
    return DefaultTabController(
      length: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EncabezadoPantalla(
            titulo: 'Pagos del mes',
            ayuda:
                'Lo que pagas cada mes. Marca cada pago al hacerlo: se registra el movimiento, que '
                'puedes corregir antes de guardar.',
          ),
          const TabBar(
            tabs: [
              Tab(text: 'Este mes'),
              Tab(text: 'Pagos recurrentes'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ChecklistDelMes(libroId: libroId, periodo: _periodo, alCambiarMes: _cambiarMes),
                _PagosRecurrentes(libroId: libroId, alCambiar: _generar),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistDelMes extends ConsumerWidget {
  const _ChecklistDelMes({
    required this.libroId,
    required this.periodo,
    required this.alCambiarMes,
  });

  final String libroId;
  final Periodo periodo;
  final ValueChanged<Periodo> alCambiarMes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    final categorias = {
      for (final c in ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[])
        c.id: c.nombre,
    };
    final tema = Theme.of(context);
    return ListView(
      children: [
        SelectorPeriodo(periodo: periodo, alCambiar: alCambiarMes),
        VistaAsync(
          ref.watch(checklistDelMesProvider((libroId, periodo))),
          datos: (items) {
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No hay pagos para este mes. Agrégalos en la pestaña «Pagos recurrentes».',
                ),
              );
            }
            final pagados = items.where((i) => i.estado == EstadoOcurrencia.pagado).length;
            final contados = items.where((i) => i.estado != EstadoOcurrencia.omitido).length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '$pagados de $contados pagados',
                        key: const Key('avance_checklist'),
                        style: tema.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: contados == 0 ? 1 : pagados / contados,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                for (final item in items)
                  _FilaItem(item: item, cuentas: cuentas, categorias: categorias),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FilaItem extends ConsumerWidget {
  const _FilaItem({required this.item, required this.cuentas, required this.categorias});

  final ItemChecklist item;
  final Map<String, String> cuentas;
  final Map<String, String> categorias;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pago = item.pago;
    final repo = ref.read(repoChecklistProvider);
    final origen = cuentas[pago.cuentaOrigenId];
    final detalle = [
      if (pago.diaSugerido != null) 'Día ${pago.diaSugerido}',
      pago.monto.formatear(),
      if (pago.cuentaDestinoId != null)
        '${origen ?? ''} → ${cuentas[pago.cuentaDestinoId] ?? ''}'.trim()
      else ...[
        ?origen,
        ?categorias[pago.categoriaId],
      ],
    ].join(' · ');
    final esquema = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: switch (item.estado) {
        EstadoOcurrencia.pagado => Icon(Icons.check_circle, color: esquema.exito),
        EstadoOcurrencia.omitido => Icon(Icons.block, color: esquema.outline),
        EstadoOcurrencia.pendiente => const Icon(Icons.radio_button_unchecked),
      },
      title: Text(
        pago.nombre,
        style: item.estado == EstadoOcurrencia.omitido
            ? const TextStyle(decoration: TextDecoration.lineThrough)
            : null,
      ),
      subtitle: Text(switch (item.estado) {
        EstadoOcurrencia.pagado => 'Pagado · $detalle',
        EstadoOcurrencia.omitido => 'Omitido este mes · $detalle',
        EstadoOcurrencia.pendiente => detalle,
      }),
      trailing: switch (item.estado) {
        EstadoOcurrencia.pendiente => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () => repo.omitir(item.ocurrencia.id),
              child: const Text('Omitir'),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => abrirPagoDeItem(context, item),
              child: const Text('Pagar'),
            ),
          ],
        ),
        EstadoOcurrencia.pagado => TextButton(
          onPressed: () async {
            final seguro = await confirmar(
              context,
              titulo: '¿Desmarcar «${pago.nombre}»?',
              mensaje: 'Se borrará el movimiento de este pago y quedará pendiente.',
              accion: 'Desmarcar',
            );
            if (seguro) {
              await repo.desmarcar(item.ocurrencia.id);
            }
          },
          child: const Text('Desmarcar'),
        ),
        EstadoOcurrencia.omitido => TextButton(
          onPressed: () => repo.reactivar(item.ocurrencia.id),
          child: const Text('Reactivar'),
        ),
      },
    );
  }
}

/// Diálogo de pago: el movimiento viene prellenado desde el pago recurrente y se puede corregir.
Future<void> abrirPagoDeItem(BuildContext context, ItemChecklist item) =>
    showDialog<void>(context: context, builder: (_) => _DialogoPagar(item));

class _DialogoPagar extends ConsumerStatefulWidget {
  const _DialogoPagar(this.item);

  final ItemChecklist item;

  @override
  ConsumerState<_DialogoPagar> createState() => _DialogoPagarState();
}

class _DialogoPagarState extends ConsumerState<_DialogoPagar> {
  final _clave = GlobalKey<FormState>();
  late final NuevoMovimiento _sugerido = ref
      .read(repoChecklistProvider)
      .movimientoSugerido(widget.item, fecha: Fecha.hoy());
  late final _monto = TextEditingController(text: _sugerido.monto.formatear(conSimbolo: false));
  late final _nota = TextEditingController(text: _sugerido.nota);
  late Fecha _fecha = _sugerido.fecha;
  late String? _origen = _sugerido.cuentaOrigenId;
  late String? _destino = _sugerido.cuentaDestinoId;
  late String? _categoria = _sugerido.categoriaId;
  String? _error;

  bool get _esTransferencia => _sugerido.tipo == TipoMovimiento.transferencia;

  @override
  void dispose() {
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final resultado = await ref
        .read(repoChecklistProvider)
        .pagar(
          widget.item.ocurrencia.id,
          NuevoMovimiento(
            libroId: _sugerido.libroId,
            tipo: _sugerido.tipo,
            fecha: _fecha,
            monto: CampoDinero.leer(_monto)!,
            cuentaOrigenId: _origen,
            cuentaDestinoId: _esTransferencia ? _destino : null,
            categoriaId: _esTransferencia ? null : _categoria,
            nota: _nota.text,
          ),
        );
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito():
        // El aviso del presupuesto se muestra en la pantalla, después de cerrar el diálogo.
        final mensajero = ScaffoldMessenger.of(context);
        final presupuestos = ref.read(repoPresupuestosProvider);
        final categoria = _esTransferencia ? null : _categoria;
        Navigator.pop(context);
        final aviso = categoria == null
            ? null
            : await presupuestos.avisoParaGasto(categoria, _fecha);
        if (aviso != null) {
          mensajero.showSnackBar(SnackBar(content: Text(aviso.mensaje)));
        }
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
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

  Widget _desplegable(
    String etiqueta,
    String? valor,
    List<(String, String)> opciones,
    ValueChanged<String?> alCambiar,
  ) => DropdownButtonFormField<String>(
    isExpanded: true,
    initialValue: opciones.any((o) => o.$1 == valor) ? valor : null,
    decoration: InputDecoration(labelText: etiqueta, border: const OutlineInputBorder()),
    items: [for (final (id, nombre) in opciones) DropdownMenuItem(value: id, child: Text(nombre))],
    validator: (v) => v == null ? 'Elige una opción.' : null,
    onChanged: alCambiar,
  );

  @override
  Widget build(BuildContext context) {
    final libroId = _sugerido.libroId;
    final cuentasLibro = (ref.watch(cuentasDelLibroProvider(libroId)).value ?? <Cuenta>[])
        .where((c) => c.activa)
        .toList();
    final todas = (ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[])
        .where((c) => c.activa)
        .toList();
    final categorias = (ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[])
        .where((c) => c.activa && c.tipo == TipoCategoria.gasto)
        .toList();
    return AlertDialog(
      title: Text('Pagar «${widget.item.pago.nombre}»'),
      content: SizedBox(
        width: 460,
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
                CampoDinero(
                  controlador: _monto,
                  etiqueta: 'Monto',
                  permitirCero: false,
                  autofocus: true,
                  alEnviar: _guardar,
                ),
                const SizedBox(height: 16),
                _desplegable('Desde la cuenta', _origen, [
                  for (final c in cuentasLibro) (c.id, c.nombre),
                ], (v) => setState(() => _origen = v)),
                const SizedBox(height: 16),
                if (_esTransferencia)
                  _desplegable('Hacia la cuenta', _destino, [
                    for (final c in todas) (c.id, c.nombre),
                  ], (v) => setState(() => _destino = v))
                else
                  _desplegable('Categoría', _categoria, [
                    for (final c in categorias) (c.id, c.nombre),
                  ], (v) => setState(() => _categoria = v)),
                const SizedBox(height: 16),
                TextField(
                  controller: _nota,
                  decoration: const InputDecoration(
                    labelText: 'Nota',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextoError(_error),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Marcar como pagado')),
      ],
    );
  }
}

class _PagosRecurrentes extends ConsumerWidget {
  const _PagosRecurrentes({required this.libroId, required this.alCambiar});

  final String libroId;
  final Future<void> Function() alCambiar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repoPagosRecurrentesProvider);
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    final categorias = {
      for (final c in ref.watch(categoriasDelLibroProvider(libroId)).value ?? <Categoria>[])
        c.id: c.nombre,
    };
    Future<void> abrir([PagoRecurrente? pago]) async {
      if (await abrirFormularioPago(context, libroId: libroId, pago: pago)) {
        await alCambiar();
      }
    }

    return ListView(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: FilledButton.icon(
              onPressed: abrir,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo pago recurrente'),
            ),
          ),
        ),
        VistaAsync(
          ref.watch(pagosRecurrentesProvider(libroId)),
          datos: (pagos) => ListaAdministrable<PagoRecurrente>(
            activos: pagos.where((p) => p.activo).toList(),
            archivados: pagos.where((p) => !p.activo).toList(),
            idDe: (p) => p.id,
            titulo: (p) => p.nombre,
            subtitulo: (p) => [
              if (p.diaSugerido != null) 'Día ${p.diaSugerido}',
              p.monto.formatear(),
              if (p.cuentaDestinoId != null)
                'Ahorro: ${cuentas[p.cuentaOrigenId]} → ${cuentas[p.cuentaDestinoId]}'
              else
                '${categorias[p.categoriaId]} · ${cuentas[p.cuentaOrigenId]}',
            ].join(' · '),
            icono: (p) =>
                p.cuentaDestinoId == null ? Icons.receipt_outlined : Icons.savings_outlined,
            textoVacio: 'Todavía no hay pagos recurrentes en este libro.',
            alEditar: abrir,
            alQuitar: (p) async => Exito(await repo.quitar(p.id)),
            alReactivar: (p) async {
              await repo.fijarActivo(p.id, activo: true);
              await alCambiar();
              return const Exito(null);
            },
            alDeshacerBorrado: (p) => repo.restaurar(p.id),
          ),
        ),
      ],
    );
  }
}

/// Crea o edita un pago recurrente. Devuelve `true` si se guardó.
Future<bool> abrirFormularioPago(
  BuildContext context, {
  required String libroId,
  PagoRecurrente? pago,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _FormularioPago(libroId: libroId, pago: pago),
    ) ??
    false;

class _FormularioPago extends ConsumerStatefulWidget {
  const _FormularioPago({required this.libroId, required this.pago});

  final String libroId;
  final PagoRecurrente? pago;

  @override
  ConsumerState<_FormularioPago> createState() => _FormularioPagoState();
}

class _FormularioPagoState extends ConsumerState<_FormularioPago> {
  final _clave = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.pago?.nombre);
  late final _monto = TextEditingController(text: widget.pago?.monto.formatear(conSimbolo: false));
  late final _dia = TextEditingController(text: widget.pago?.diaSugerido?.toString());
  late bool _esAhorro = widget.pago?.cuentaDestinoId != null;
  late String? _origen = widget.pago?.cuentaOrigenId;
  late String? _categoria = widget.pago?.categoriaId;
  late String? _destino = widget.pago?.cuentaDestinoId;
  late String? _meta = widget.pago?.metaAhorroId;
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    _dia.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final datos = PagosRecurrentesCompanion(
      libroId: Value(widget.libroId),
      nombre: Value(_nombre.text),
      monto: Value(CampoDinero.leer(_monto)!),
      diaSugerido: Value(int.tryParse(_dia.text.trim())),
      cuentaOrigenId: Value(_origen),
      categoriaId: Value(_esAhorro ? null : _categoria),
      cuentaDestinoId: Value(_esAhorro ? _destino : null),
      metaAhorroId: Value(_esAhorro ? _meta : null),
    );
    final repo = ref.read(repoPagosRecurrentesProvider);
    final resultado = widget.pago == null
        ? await repo.crear(datos)
        : await repo.editar(widget.pago!.id, datos);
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
    final cuentas = (ref.watch(cuentasDelLibroProvider(widget.libroId)).value ?? <Cuenta>[])
        .where((c) => c.activa)
        .toList();
    final todas = (ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[])
        .where((c) => c.activa && c.controlaSaldo)
        .toList();
    final categorias =
        (ref.watch(categoriasDelLibroProvider(widget.libroId)).value ?? <Categoria>[])
            .where((c) => c.activa && c.tipo == TipoCategoria.gasto)
            .toList();
    final metas = (ref.watch(metasProvider).value ?? <MetaAhorro>[])
        .where((m) => m.activa)
        .toList();

    DropdownButtonFormField<String?> desplegable(
      String etiqueta,
      String? valor,
      List<(String, String)> opciones,
      ValueChanged<String?> alCambiar, {
      bool opcional = false,
    }) => DropdownButtonFormField<String?>(
      isExpanded: true,
      initialValue: opciones.any((o) => o.$1 == valor) ? valor : null,
      decoration: InputDecoration(labelText: etiqueta, border: const OutlineInputBorder()),
      items: [
        if (opcional) const DropdownMenuItem(child: Text('— Ninguna —')),
        for (final (id, nombre) in opciones) DropdownMenuItem(value: id, child: Text(nombre)),
      ],
      validator: (v) => !opcional && v == null ? 'Elige una opción.' : null,
      onChanged: alCambiar,
    );

    return AlertDialog(
      title: Text(widget.pago == null ? 'Nuevo pago recurrente' : 'Editar pago recurrente'),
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
                    hintText: 'Por ejemplo: Internet, Arriendo, Ahorro llantas',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe un nombre.' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CampoDinero(
                        controlador: _monto,
                        etiqueta: 'Monto',
                        permitirCero: false,
                      ),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 140,
                      child: TextFormField(
                        controller: _dia,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Día (opcional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Gasto')),
                    ButtonSegment(value: true, label: Text('Ahorro o transferencia')),
                  ],
                  selected: {_esAhorro},
                  onSelectionChanged: (s) => setState(() => _esAhorro = s.single),
                ),
                const SizedBox(height: 16),
                desplegable('Desde la cuenta', _origen, [
                  for (final c in cuentas) (c.id, c.nombre),
                ], (v) => setState(() => _origen = v)),
                const SizedBox(height: 16),
                if (!_esAhorro)
                  desplegable('Categoría', _categoria, [
                    for (final c in categorias) (c.id, c.nombre),
                  ], (v) => setState(() => _categoria = v))
                else ...[
                  desplegable(
                    'Meta de ahorro (opcional)',
                    _meta,
                    [for (final m in metas) (m.id, m.nombre)],
                    (v) => setState(() {
                      _meta = v;
                      final meta = metas.where((m) => m.id == v).firstOrNull;
                      if (meta != null) {
                        _destino = meta.cuentaId;
                        if (_monto.text.trim().isEmpty && meta.aporteMensual.esPositivo) {
                          _monto.text = meta.aporteMensual.formatear(conSimbolo: false);
                        }
                      }
                    }),
                    opcional: true,
                  ),
                  const SizedBox(height: 16),
                  desplegable('Hacia la cuenta', _destino, [
                    for (final c in todas) (c.id, c.nombre),
                  ], (v) => setState(() => _destino = v)),
                ],
                const SizedBox(height: 8),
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
