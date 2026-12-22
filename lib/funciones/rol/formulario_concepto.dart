import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/resultado.dart';
import '../../core/tasa.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../motores/rol_anual.dart';

const nombresBase = {
  BaseCalculoRol.fijo: 'Monto fijo',
  BaseCalculoRol.porcentajeHaber: 'Porcentaje del haber',
  BaseCalculoRol.haberDiv12: 'Haber ÷ 12',
  BaseCalculoRol.sbuDiv12: 'SBU ÷ 12',
};

/// Crea (con [rolId]) o edita (con [concepto]) un concepto del rol.
Future<bool> abrirFormularioConcepto(
  BuildContext context, {
  required String rolId,
  RolConcepto? concepto,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _FormularioConcepto(rolId: rolId, concepto: concepto),
    ) ??
    false;

class _FormularioConcepto extends ConsumerStatefulWidget {
  const _FormularioConcepto({required this.rolId, required this.concepto});

  final String rolId;
  final RolConcepto? concepto;

  @override
  ConsumerState<_FormularioConcepto> createState() => _FormularioConceptoState();
}

class _FormularioConceptoState extends ConsumerState<_FormularioConcepto> {
  late final _nombre = TextEditingController(text: widget.concepto?.nombre);
  late TipoConceptoRol _tipo = widget.concepto?.tipo ?? TipoConceptoRol.descuento;
  late BaseCalculoRol _base = widget.concepto?.baseCalculo ?? BaseCalculoRol.fijo;
  late bool _enRol = widget.concepto?.descontadoEnRol ?? true;
  late final _monto = TextEditingController(
    text: widget.concepto?.baseCalculo == BaseCalculoRol.fijo
        ? Dinero.centavos(widget.concepto!.valor).formatear(conSimbolo: false)
        : null,
  );
  late final _porcentaje = TextEditingController(
    text: widget.concepto?.baseCalculo == BaseCalculoRol.porcentajeHaber
        ? Tasa.ppm(widget.concepto!.valor).formatear(separadorDecimal: ',').replaceAll(' %', '')
        : null,
  );
  String? _error;

  @override
  void dispose() {
    _nombre.dispose();
    _monto.dispose();
    _porcentaje.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    int valor;
    switch (_base) {
      case BaseCalculoRol.fijo:
        final monto = _monto.text.trim().isEmpty
            ? Dinero.cero
            : Dinero.parsear(_monto.text).valorONulo;
        if (monto == null || monto.esNegativo) {
          setState(() => _error = 'Escribe un monto válido (0 si todavía no lo sabes).');
          return;
        }
        valor = monto.centavos;
      case BaseCalculoRol.porcentajeHaber:
        final tasa = Tasa.parsear(_porcentaje.text);
        if (tasa.valorONulo == null) {
          setState(() => _error = tasa.errorONulo!.mensaje);
          return;
        }
        valor = tasa.valorONulo!.ppm;
      case BaseCalculoRol.haberDiv12 || BaseCalculoRol.sbuDiv12:
        valor = 0;
    }
    final concepto = ConceptoRol(
      nombre: _nombre.text,
      tipo: _tipo,
      base: _base,
      valor: valor,
      enRol: _enRol,
    );
    final repo = ref.read(repoRolProvider);
    final resultado = widget.concepto == null
        ? await repo.agregarConcepto(widget.rolId, concepto)
        : await repo.editarConcepto(widget.concepto!.id, concepto);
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
    title: Text(widget.concepto == null ? 'Nuevo concepto' : 'Editar concepto'),
    content: SizedBox(
      width: 460,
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
          SegmentedButton<TipoConceptoRol>(
            segments: const [
              ButtonSegment(value: TipoConceptoRol.ingreso, label: Text('Ingreso')),
              ButtonSegment(value: TipoConceptoRol.descuento, label: Text('Descuento')),
            ],
            selected: {_tipo},
            onSelectionChanged: (s) => setState(() => _tipo = s.single),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<BaseCalculoRol>(
            isExpanded: true,
            initialValue: _base,
            decoration: const InputDecoration(
              labelText: 'Cómo se calcula',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final MapEntry(key: base, value: nombre) in nombresBase.entries)
                DropdownMenuItem(value: base, child: Text(nombre)),
            ],
            onChanged: (b) => setState(() => _base = b!),
          ),
          const SizedBox(height: 16),
          if (_base == BaseCalculoRol.fijo)
            CampoDinero(
              controlador: _monto,
              etiqueta: 'Monto mensual',
              obligatorio: false,
              alEnviar: _guardar,
            ),
          if (_base == BaseCalculoRol.porcentajeHaber)
            TextField(
              controller: _porcentaje,
              onSubmitted: (_) => _guardar(),
              decoration: const InputDecoration(
                labelText: 'Porcentaje',
                hintText: 'Por ejemplo: 8,33',
                suffixText: '%',
                border: OutlineInputBorder(),
              ),
            ),
          CheckboxListTile(
            value: _enRol,
            onChanged: (v) => setState(() => _enRol = v ?? true),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Se aplica en el rol mensual'),
            subtitle: Text(
              _tipo == TipoConceptoRol.descuento
                  ? 'Marcado: se resta del sueldo. Sin marcar: lo pagas por fuera.'
                  : 'Marcado: lo cobras con el sueldo. Sin marcar: lo cobras aparte.',
            ),
          ),
          const SizedBox(height: 8),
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
