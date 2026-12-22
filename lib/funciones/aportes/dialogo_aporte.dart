import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/campo_fecha.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../../repositorios/repositorio_movimientos.dart';

/// Registra (o corrige, con [existente]) un aporte al negocio o un retiro de utilidades (Hito 14).
/// Se puede abrir prellenado: por ejemplo, desde Pendientes con el faltante de la cuota. Devuelve
/// `true` si se guardó.
Future<bool> abrirAporte(
  BuildContext context, {
  required TipoMovimiento tipo,
  Movimiento? existente,
  Dinero? monto,
  String? cuentaNegocioId,
  String? nota,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _DialogoAporte(
        tipo: existente?.tipo ?? tipo,
        existente: existente,
        monto: monto,
        cuentaNegocioId: cuentaNegocioId,
        nota: nota,
      ),
    ) ??
    false;

class _DialogoAporte extends ConsumerStatefulWidget {
  const _DialogoAporte({
    required this.tipo,
    this.existente,
    this.monto,
    this.cuentaNegocioId,
    this.nota,
  });

  final TipoMovimiento tipo;
  final Movimiento? existente;
  final Dinero? monto;
  final String? cuentaNegocioId;
  final String? nota;

  @override
  ConsumerState<_DialogoAporte> createState() => _DialogoAporteState();
}

class _DialogoAporteState extends ConsumerState<_DialogoAporte> {
  final _clave = GlobalKey<FormState>();
  late final _existente = widget.existente;
  late final bool _esAporte = widget.tipo == TipoMovimiento.aporte;
  late final _fecha = TextEditingController(
    text: (_existente?.fecha ?? Fecha.desdeDateTime(ref.read(relojProvider)())).corta,
  );
  late final _monto = TextEditingController(
    text: (_existente?.monto ?? widget.monto)?.formatear(conSimbolo: false),
  );
  late final _nota = TextEditingController(text: _existente?.nota ?? widget.nota);
  late String _persona = _existente?.personaId ?? IdsSemilla.personaTitular;
  late String? _cuentaNegocio =
      (_esAporte ? _existente?.cuentaDestinoId : _existente?.cuentaOrigenId) ??
      widget.cuentaNegocioId;
  late String? _cuentaPersonal = _esAporte
      ? _existente?.cuentaOrigenId
      : _existente?.cuentaDestinoId;
  String? _error;

  @override
  void dispose() {
    _fecha.dispose();
    _monto.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _guardar(bool titular) async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final personal = titular ? _cuentaPersonal : null;
    final datos = NuevoMovimiento(
      libroId: IdsSemilla.libroNegocio,
      tipo: widget.tipo,
      fecha: CampoFecha.leer(_fecha)!,
      monto: CampoDinero.leer(_monto)!,
      cuentaOrigenId: _esAporte ? personal : _cuentaNegocio,
      cuentaDestinoId: _esAporte ? _cuentaNegocio : personal,
      personaId: _persona,
      nota: _nota.text,
    );
    final repo = ref.read(repoMovimientosProvider);
    final resultado = _existente == null
        ? await repo.registrar(datos)
        : await repo.editar(_existente.id, datos);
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
    final personas = ref.watch(personasProvider).value ?? <Persona>[];
    final titular = personas.where((p) => p.id == _persona).firstOrNull?.esTitular ?? true;
    List<Cuenta> activas(String libro) =>
        (ref.watch(cuentasDelLibroProvider(libro)).value ?? <Cuenta>[])
            .where((c) => c.activa || c.id == _cuentaNegocio || c.id == _cuentaPersonal)
            .toList();
    final delNegocio = activas(IdsSemilla.libroNegocio);
    final personales = activas(IdsSemilla.libroPersonal);
    if (_cuentaNegocio == null && delNegocio.length == 1) {
      _cuentaNegocio = delNegocio.single.id;
    }
    final nombre = _esAporte ? 'aporte' : 'retiro';
    return AlertDialog(
      title: Text('${_existente == null ? 'Registrar' : 'Corregir'} $nombre'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _esAporte
                    ? 'Dinero que entra al negocio. No es gasto del libro Personal: solo baja el '
                          'saldo de la cuenta de donde sale.'
                    : 'Utilidades que salen del negocio. No es ingreso del libro Personal: solo '
                          'sube el saldo de la cuenta a donde entra.',
              ),
              const SizedBox(height: 16),
              if (personas.isNotEmpty)
                SegmentedButton<String>(
                  segments: [
                    for (final p in personas) ButtonSegment(value: p.id, label: Text(p.nombre)),
                  ],
                  selected: {_persona},
                  onSelectionChanged: (s) => setState(() => _persona = s.single),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CampoFecha(controlador: _fecha, etiqueta: 'Fecha'),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoDinero(
                      controlador: _monto,
                      etiqueta: 'Monto',
                      permitirCero: false,
                      autofocus: widget.monto == null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _selector(
                clave: 'cuenta_negocio',
                etiqueta: _esAporte ? 'Entra a (Casa Mirador)' : 'Sale de (Casa Mirador)',
                cuentas: delNegocio,
                valor: _cuentaNegocio,
                alCambiar: (v) => setState(() => _cuentaNegocio = v),
              ),
              if (titular) ...[
                const SizedBox(height: 16),
                _selector(
                  clave: 'cuenta_personal',
                  etiqueta: _esAporte ? 'Sale de (tu cuenta)' : 'Entra a (tu cuenta)',
                  cuentas: personales,
                  valor: _cuentaPersonal,
                  alCambiar: (v) => setState(() => _cuentaPersonal = v),
                ),
              ],
              const SizedBox(height: 16),
              TextField(
                controller: _nota,
                decoration: const InputDecoration(
                  labelText: 'Nota (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () => _guardar(titular),
          child: Text(_existente == null ? 'Registrar $nombre' : 'Guardar'),
        ),
      ],
    );
  }

  Widget _selector({
    required String clave,
    required String etiqueta,
    required List<Cuenta> cuentas,
    required String? valor,
    required ValueChanged<String?> alCambiar,
  }) => DropdownButtonFormField<String>(
    // Se recrea cuando llegan las cuentas, para tomar la preseleccionada.
    key: ValueKey('${clave}_${cuentas.length}'),
    isExpanded: true,
    initialValue: cuentas.any((c) => c.id == valor) ? valor : null,
    decoration: InputDecoration(labelText: etiqueta, border: const OutlineInputBorder()),
    items: [for (final c in cuentas) DropdownMenuItem(value: c.id, child: Text(c.nombre))],
    validator: (v) => v == null ? 'Elige la cuenta.' : null,
    onChanged: alCambiar,
  );
}
