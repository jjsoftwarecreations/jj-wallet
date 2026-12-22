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

/// «Ajustar al saldo real» (Hito 6): la persona escribe lo que dice el banco y la app registra un
/// ajuste con la diferencia. Devuelve un mensaje para mostrar, o `null` si se canceló.
Future<String?> abrirAjusteSaldo(BuildContext context, Cuenta cuenta) =>
    showDialog<String>(context: context, builder: (_) => _DialogoAjuste(cuenta));

class _DialogoAjuste extends ConsumerStatefulWidget {
  const _DialogoAjuste(this.cuenta);

  final Cuenta cuenta;

  @override
  ConsumerState<_DialogoAjuste> createState() => _DialogoAjusteState();
}

class _DialogoAjusteState extends ConsumerState<_DialogoAjuste> {
  final _clave = GlobalKey<FormState>();
  final _real = TextEditingController();
  final _nota = TextEditingController();
  // El «hoy» del reloj de la app, como en el resto de pantallas (no el del equipo directamente).
  late Fecha _fecha = Fecha.desdeDateTime(ref.read(relojProvider)());
  Dinero? _calculado;
  String? _error;

  bool get _esTarjeta => widget.cuenta.tipo == TipoCuenta.tarjetaCredito;

  @override
  void initState() {
    super.initState();
    _real.addListener(() => setState(() {}));
    _calcular();
  }

  @override
  void dispose() {
    _real.dispose();
    _nota.dispose();
    super.dispose();
  }

  Future<void> _calcular() async {
    final saldos = await ref.read(repoMovimientosProvider).saldos(hasta: _fecha);
    if (mounted) {
      setState(() => _calculado = saldos[widget.cuenta.id] ?? Dinero.cero);
    }
  }

  /// El saldo que la persona escribió (en tarjetas escribe la deuda en positivo).
  Dinero? get _saldoReal {
    final monto = CampoDinero.leer(_real);
    if (monto == null) {
      return null;
    }
    return _esTarjeta ? -monto : monto;
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: DateTime(_fecha.anio, _fecha.mes, _fecha.dia),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null) {
      setState(() {
        _fecha = Fecha.desdeDateTime(elegida);
        _calculado = null;
      });
      await _calcular();
    }
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate() || _calculado == null) {
      return;
    }
    final resultado = await ref
        .read(repoMovimientosProvider)
        .ajustarAlSaldoReal(widget.cuenta.id, _saldoReal!, fecha: _fecha, nota: _nota.text);
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito(valor: null):
        Navigator.pop(context, 'El saldo ya coincidía: no se registró ningún ajuste.');
      case Exito():
        final diferencia = _saldoReal! - _calculado!;
        Navigator.pop(
          context,
          'Se registró un ajuste de ${_conSigno(diferencia)} en «${widget.cuenta.nombre}».',
        );
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  static String _conSigno(Dinero d) => d.esNegativo ? d.formatear() : '+${d.formatear()}';

  String _comoSaldo(Dinero saldo) =>
      _esTarjeta ? 'deuda de ${(-saldo).formatear()}' : saldo.formatear();

  @override
  Widget build(BuildContext context) {
    final calculado = _calculado;
    final real = _saldoReal;
    final diferencia = calculado == null || real == null ? null : real - calculado;
    final tema = Theme.of(context);
    return AlertDialog(
      title: Text('Ajustar «${widget.cuenta.nombre}» al saldo real'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _elegirFecha,
                  icon: const Icon(Icons.event),
                  label: Text('Al ${_fecha.larga}'),
                ),
              ),
              Text(
                calculado == null
                    ? 'Calculando el saldo…'
                    : 'Según JJ Wallet: ${_comoSaldo(calculado)}',
                style: tema.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              CampoDinero(
                controlador: _real,
                etiqueta: _esTarjeta ? 'Deuda real según el banco' : 'Saldo real según el banco',
                autofocus: true,
                alEnviar: _guardar,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nota,
                decoration: const InputDecoration(
                  labelText: 'Nota (opcional)',
                  hintText: 'Ajuste al saldo real',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              if (diferencia != null)
                Text(
                  diferencia.esCero
                      ? 'Coincide: no hace falta ajustar.'
                      : 'Se registrará un ajuste de ${_conSigno(diferencia)}. No cuenta como gasto ni '
                            'ingreso.',
                ),
              const SizedBox(height: 8),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: calculado == null ? null : _guardar, child: const Text('Ajustar')),
      ],
    );
  }
}
