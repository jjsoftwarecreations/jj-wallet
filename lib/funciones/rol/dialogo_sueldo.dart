import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../../repositorios/repositorio_movimientos.dart';
import 'sueldo_del_mes.dart';

/// «Registrar sueldo de (mes)»: el monto viene del rol; la persona lo confirma o escribe el real, y
/// la diferencia queda en la nota (5.3). Devuelve un mensaje para mostrar, o `null` si se canceló.
Future<String?> abrirRegistroSueldo(BuildContext context, SueldoPorRegistrar propuesta) =>
    showDialog<String>(context: context, builder: (_) => _DialogoSueldo(propuesta));

class _DialogoSueldo extends ConsumerStatefulWidget {
  const _DialogoSueldo(this.propuesta);

  final SueldoPorRegistrar propuesta;

  @override
  ConsumerState<_DialogoSueldo> createState() => _DialogoSueldoState();
}

class _DialogoSueldoState extends ConsumerState<_DialogoSueldo> {
  final _clave = GlobalKey<FormState>();
  late final _monto = TextEditingController(
    text: widget.propuesta.sugerido.formatear(conSimbolo: false),
  );
  String? _cuentaId;
  Fecha _fecha = Fecha.hoy();
  String? _error;

  @override
  void initState() {
    super.initState();
    _monto.addListener(() => setState(() {}));
    _cargarCuenta();
  }

  @override
  void dispose() {
    _monto.dispose();
    super.dispose();
  }

  Future<void> _cargarCuenta() async {
    final id = await ref.read(repoAjustesProvider).ultimaCuenta(IdsSemilla.libroPersonal);
    if (id != null && mounted && _cuentaId == null) {
      setState(() => _cuentaId = id);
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

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final real = CampoDinero.leer(_monto)!;
    final resultado = await ref
        .read(repoMovimientosProvider)
        .registrar(
          NuevoMovimiento(
            libroId: IdsSemilla.libroPersonal,
            tipo: TipoMovimiento.ingreso,
            fecha: _fecha,
            monto: real,
            cuentaDestinoId: _cuentaId,
            categoriaId: IdsSemilla.categoriaSueldo,
            nota: notaSueldo(
              widget.propuesta.periodo,
              sugerido: widget.propuesta.sugerido,
              real: real,
            ),
          ),
        );
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito():
        await ref.read(repoAjustesProvider).recordarCuenta(IdsSemilla.libroPersonal, _cuentaId!);
        if (mounted) {
          Navigator.pop(
            context,
            'Se registró el sueldo de ${widget.propuesta.periodo.nombre}: ${real.formatear()}.',
          );
        }
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuentas =
        (ref.watch(cuentasDelLibroProvider(IdsSemilla.libroPersonal)).value ?? <Cuenta>[])
            .where((c) => c.activa)
            .toList();
    final real = CampoDinero.leer(_monto);
    final diferencia = real == null ? null : real - widget.propuesta.sugerido;
    return AlertDialog(
      title: Text('Sueldo de ${widget.propuesta.periodo.nombre}'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('El rol sugiere ${widget.propuesta.sugerido.formatear()}.'),
              const SizedBox(height: 16),
              CampoDinero(
                controlador: _monto,
                etiqueta: 'Monto que recibiste',
                permitirCero: false,
                autofocus: true,
                alEnviar: _guardar,
              ),
              if (diferencia != null && !diferencia.esCero) ...[
                const SizedBox(height: 8),
                Text(
                  'Diferencia con el rol: '
                  '${diferencia.esNegativo ? diferencia.formatear() : '+${diferencia.formatear()}'}. '
                  'Quedará anotada.',
                ),
              ],
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(_cuentaId),
                isExpanded: true,
                initialValue: cuentas.any((c) => c.id == _cuentaId) ? _cuentaId : null,
                decoration: const InputDecoration(
                  labelText: 'Cuenta donde entra',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final c in cuentas) DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                ],
                validator: (v) => v == null ? 'Elige una cuenta.' : null,
                onChanged: (v) => setState(() => _cuentaId = v),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _elegirFecha,
                  icon: const Icon(Icons.event),
                  label: Text(_fecha.larga),
                ),
              ),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Registrar sueldo')),
      ],
    );
  }
}

/// Tarjeta del panel Pendientes con la propuesta del sueldo del mes (o el aviso de cargar el rol).
class TarjetaSueldo extends ConsumerWidget {
  const TarjetaSueldo({required this.alIrAlRol, super.key});

  final VoidCallback alIrAlRol;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(estadoSueldoProvider)) {
    AsyncData(value: final SueldoPorRegistrar propuesta) => Card(
      key: const Key('tarjeta_sueldo'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: ListTile(
        leading: const Icon(Icons.payments_outlined),
        title: Text('Registrar sueldo de ${propuesta.periodo.nombre}'),
        subtitle: Text('El rol sugiere ${propuesta.sugerido.formatear()}.'),
        trailing: FilledButton(
          onPressed: () async {
            final mensaje = await abrirRegistroSueldo(context, propuesta);
            if (mensaje != null && context.mounted) {
              avisar(context, mensaje);
            }
          },
          child: const Text('Registrar sueldo'),
        ),
      ),
    ),
    AsyncData(value: FaltaRol(:final anio)) => Card(
      key: const Key('tarjeta_sueldo'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: ListTile(
        leading: const Icon(Icons.badge_outlined),
        title: Text('Carga tu rol $anio'),
        subtitle: const Text(
          'Con el haber y los descuentos, JJ Wallet te sugiere el sueldo del mes.',
        ),
        trailing: OutlinedButton(onPressed: alIrAlRol, child: const Text('Ir al rol')),
      ),
    ),
    _ => const SizedBox.shrink(),
  };
}
