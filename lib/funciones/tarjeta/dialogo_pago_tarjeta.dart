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
import '../../repositorios/repositorio_movimientos.dart';

/// «Registrar pago de tarjeta» (Hito 16): una transferencia desde una cuenta del mismo libro hacia
/// la tarjeta. Se abre prellenado con lo que falta pagar del ciclo. Devuelve `true` si se guardó.
Future<bool> abrirPagoTarjeta(
  BuildContext context, {
  required Cuenta tarjeta,
  Dinero? monto,
}) async =>
    await showDialog<bool>(context: context, builder: (_) => _DialogoPagoTarjeta(tarjeta, monto)) ??
    false;

class _DialogoPagoTarjeta extends ConsumerStatefulWidget {
  const _DialogoPagoTarjeta(this.tarjeta, this.monto);

  final Cuenta tarjeta;
  final Dinero? monto;

  @override
  ConsumerState<_DialogoPagoTarjeta> createState() => _DialogoPagoTarjetaState();
}

class _DialogoPagoTarjetaState extends ConsumerState<_DialogoPagoTarjeta> {
  final _clave = GlobalKey<FormState>();
  late final _monto = TextEditingController(text: widget.monto?.formatear(conSimbolo: false));
  late final _fecha = TextEditingController(
    text: Fecha.desdeDateTime(ref.read(relojProvider)()).corta,
  );
  String? _origen;
  String? _error;

  @override
  void dispose() {
    _monto.dispose();
    _fecha.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final resultado = await ref
        .read(repoMovimientosProvider)
        .registrar(
          NuevoMovimiento(
            libroId: widget.tarjeta.libroId,
            tipo: TipoMovimiento.transferencia,
            fecha: CampoFecha.leer(_fecha)!,
            monto: CampoDinero.leer(_monto)!,
            cuentaOrigenId: _origen,
            cuentaDestinoId: widget.tarjeta.id,
            nota: 'Pago de ${widget.tarjeta.nombre}',
          ),
        );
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
    final cuentas = (ref.watch(cuentasDelLibroProvider(widget.tarjeta.libroId)).value ?? <Cuenta>[])
        .where((c) => c.activa && c.tipo != TipoCuenta.tarjetaCredito)
        .toList();
    if (_origen == null && cuentas.isNotEmpty) {
      _origen = (cuentas.where((c) => c.tipo == TipoCuenta.banco).firstOrNull ?? cuentas.first).id;
    }
    return AlertDialog(
      title: Text('Pagar ${widget.tarjeta.nombre}'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Se registra como una transferencia hacia la tarjeta: baja la deuda y el saldo de '
                'la cuenta de donde sale. No es un gasto (las compras ya se registraron).',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                // Se recrea cuando llegan las cuentas, para tomar la preseleccionada.
                key: ValueKey('origen_pago_${cuentas.length}'),
                isExpanded: true,
                initialValue: _origen,
                decoration: const InputDecoration(
                  labelText: 'Desde la cuenta',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in cuentas) DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                ],
                validator: (v) => v == null ? 'Elige la cuenta.' : null,
                onChanged: (v) => setState(() => _origen = v),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: CampoDinero(controlador: _monto, etiqueta: 'Monto', permitirCero: false),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CampoFecha(controlador: _fecha, etiqueta: 'Fecha'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Registrar pago')),
      ],
    );
  }
}
