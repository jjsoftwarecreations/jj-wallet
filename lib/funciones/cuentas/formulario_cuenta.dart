import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';

const nombresTipoCuenta = {
  TipoCuenta.banco: 'Cuenta bancaria',
  TipoCuenta.ahorro: 'Cuenta de ahorro',
  TipoCuenta.tarjetaCredito: 'Tarjeta de crédito',
  TipoCuenta.efectivo: 'Efectivo',
};

const iconosTipoCuenta = {
  TipoCuenta.banco: Icons.account_balance,
  TipoCuenta.ahorro: Icons.savings,
  TipoCuenta.tarjetaCredito: Icons.credit_card,
  TipoCuenta.efectivo: Icons.payments,
};

/// Abre el formulario para crear (sin [cuenta]) o editar una cuenta del libro [libroId].
/// Devuelve `true` si se guardó.
Future<bool> abrirFormularioCuenta(
  BuildContext context, {
  required String libroId,
  Cuenta? cuenta,
  Fecha? fechaPredeterminada,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _FormularioCuenta(
        libroId: libroId,
        cuenta: cuenta,
        fechaPredeterminada: fechaPredeterminada ?? Fecha.hoy(),
      ),
    ) ??
    false;

class _FormularioCuenta extends ConsumerStatefulWidget {
  const _FormularioCuenta({
    required this.libroId,
    required this.cuenta,
    required this.fechaPredeterminada,
  });

  final String libroId;
  final Cuenta? cuenta;
  final Fecha fechaPredeterminada;

  @override
  ConsumerState<_FormularioCuenta> createState() => _FormularioCuentaState();
}

class _FormularioCuentaState extends ConsumerState<_FormularioCuenta> {
  final _clave = GlobalKey<FormState>();
  late final _nombre = TextEditingController(text: widget.cuenta?.nombre);
  late final _institucion = TextEditingController(text: widget.cuenta?.institucion);
  late final TextEditingController _saldo;
  late TipoCuenta _tipo = widget.cuenta?.tipo ?? TipoCuenta.banco;
  late Fecha _fecha = widget.cuenta?.fechaSaldoInicial ?? widget.fechaPredeterminada;
  late final _diaCorte = TextEditingController(text: widget.cuenta?.diaCorte?.toString());
  late final _diaPago = TextEditingController(text: widget.cuenta?.diaPago?.toString());
  bool _guardando = false;
  String? _error;

  bool get _esTarjeta => _tipo == TipoCuenta.tarjetaCredito;

  @override
  void initState() {
    super.initState();
    final saldo = widget.cuenta?.saldoInicial;
    // En tarjetas se escribe la deuda en positivo; se guarda como saldo negativo.
    final visible = saldo == null
        ? null
        : (widget.cuenta!.tipo == TipoCuenta.tarjetaCredito ? -saldo : saldo);
    _saldo = TextEditingController(text: visible?.formatear(conSimbolo: false));
  }

  @override
  void dispose() {
    _nombre.dispose();
    _institucion.dispose();
    _saldo.dispose();
    _diaCorte.dispose();
    _diaPago.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(_fecha.anio, _fecha.mes, _fecha.dia),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Fecha del saldo inicial',
    );
    if (elegida != null) {
      setState(() => _fecha = Fecha.desdeDateTime(elegida));
    }
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate() || _guardando) {
      return;
    }
    final monto = CampoDinero.leer(_saldo) ?? Dinero.cero;
    final institucion = _institucion.text.trim();
    final datos = CuentasCompanion(
      libroId: Value(widget.libroId),
      nombre: Value(_nombre.text),
      tipo: Value(_tipo),
      institucion: Value(institucion.isEmpty ? null : institucion),
      saldoInicial: Value(_esTarjeta ? -monto : monto),
      fechaSaldoInicial: Value(_fecha),
      diaCorte: Value(int.tryParse(_diaCorte.text.trim())),
      diaPago: Value(int.tryParse(_diaPago.text.trim())),
    );
    setState(() {
      _guardando = true;
      _error = null;
    });
    final repo = ref.read(repoCuentasProvider);
    final resultado = widget.cuenta == null
        ? await repo.crear(datos)
        : await repo.editar(widget.cuenta!.id, datos);
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito():
        Navigator.pop(context, true);
      case Fallo(:final error):
        setState(() {
          _guardando = false;
          _error = mensajeDeError(error);
        });
    }
  }

  /// Campo numérico de día (1 a 31): más rápido con el teclado que una lista de 31 opciones.
  Widget _campoDia(String etiqueta, TextEditingController controlador) => Expanded(
    child: TextFormField(
      controller: controlador,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: '1 a 31',
        border: const OutlineInputBorder(),
      ),
      validator: (v) {
        final dia = int.tryParse((v ?? '').trim());
        return dia == null || dia < 1 || dia > 31 ? 'Escribe un día del 1 al 31.' : null;
      },
    ),
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.cuenta == null ? 'Nueva cuenta' : 'Editar cuenta'),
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
                  hintText: 'Por ejemplo: Prisma ahorros',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Escribe un nombre.' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TipoCuenta>(
                isExpanded: true,
                initialValue: _tipo,
                decoration: const InputDecoration(labelText: 'Tipo', border: OutlineInputBorder()),
                items: [
                  for (final MapEntry(key: tipo, value: nombre) in nombresTipoCuenta.entries)
                    DropdownMenuItem(value: tipo, child: Text(nombre)),
                ],
                onChanged: (t) => setState(() => _tipo = t!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _institucion,
                decoration: const InputDecoration(
                  labelText: 'Institución (opcional)',
                  hintText: 'Banco o emisor',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              CampoDinero(
                controlador: _saldo,
                etiqueta: _esTarjeta ? 'Deuda en esa fecha' : 'Saldo inicial',
                obligatorio: false,
                ayuda: _tipo == TipoCuenta.efectivo
                    ? 'El efectivo no controla saldo; puedes dejarlo vacío.'
                    : 'Lo que había en la cuenta en la fecha de abajo.',
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _elegirFecha,
                  icon: const Icon(Icons.event),
                  label: Text('Fecha del saldo: ${_fecha.corta}'),
                ),
              ),
              if (_esTarjeta) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    _campoDia('Día de corte', _diaCorte),
                    const SizedBox(width: 16),
                    _campoDia('Día de pago', _diaPago),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'El pago vence el mes siguiente al corte. Si el mes no tiene ese día (corte 31), '
                  'se usa el último día del mes.',
                ),
              ],
              const SizedBox(height: 16),
              TextoError(_error),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
      FilledButton(onPressed: _guardando ? null : _guardar, child: const Text('Guardar')),
    ],
  );
}
