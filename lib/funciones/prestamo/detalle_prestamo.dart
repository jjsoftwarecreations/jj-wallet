import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/campo_fecha.dart';
import '../../compartido/colores.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../../motores/amortizacion_alemana.dart';
import '../../repositorios/repositorio_prestamos.dart';
import 'archivo_prestamo_ui.dart';
import 'formulario_prestamo.dart';
import 'tabla_cuotas.dart';

/// Un préstamo guardado (Hito 13): cómo va, la próxima cuota y la tabla con el estado de cada
/// cuota. Las cuotas se pagan en orden y los pagos se deshacen del último al primero.
class DetallePrestamo extends ConsumerWidget {
  const DetallePrestamo(this.prestamoId, {super.key});

  final String prestamoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => VistaAsync(
    ref.watch(prestamoCompletoProvider(prestamoId)),
    datos: (datos) => datos == null
        ? const Padding(padding: EdgeInsets.all(24), child: Text('El préstamo ya no existe.'))
        : _Detalle(datos),
  );
}

class _Detalle extends ConsumerWidget {
  const _Detalle(this.datos);

  final PrestamoCompleto datos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Un Excel o CSV soltado sobre la pantalla reemplaza la tabla de este préstamo (Hito 19).
    ref.listen(archivoSoltadoProvider, (_, archivo) {
      if (archivo != null) {
        final soltado = ref.read(archivoSoltadoProvider.notifier).tomar();
        if (soltado != null) {
          reemplazarTablaConArchivo(context, ref, datos, soltado);
        }
      }
    });
    final prestamo = datos.prestamo;
    final estado = datos.estado;
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    final porNumero = {for (final c in datos.cuotas) c.numero: c};
    final proxima = datos.proximaPorPagar;
    final ultima = datos.ultimaPagada;
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${prestamo.nombre} · ${prestamo.entidad}',
                        style: tema.textTheme.titleMedium,
                      ),
                    ),
                    _Menu(datos),
                  ],
                ),
                Text(
                  [
                    '${prestamo.monto.formatear()} al ${_porcentaje(prestamo.tasaAnualPpm.ppm)} '
                        'anual',
                    '${prestamo.plazoMeses} cuotas',
                    // El cálculo del interés solo describe la tabla calculada; la del banco trae
                    // sus propios montos (algunos cobran por días reales).
                    if (prestamo.fuenteTabla == FuenteTabla.importada)
                      'tabla del banco'
                    else ...[
                      nombresConvencion[prestamo.convencion]!,
                      'tabla calculada',
                    ],
                    'se paga desde ${cuentas[prestamo.cuentaPagoId] ?? 'una cuenta borrada'}',
                  ].join(' · '),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          if (prestamo.cuentaDebitoId case final id?)
                            'El banco lo debita de ${cuentas[id] ?? 'una cuenta borrada'} (cada '
                                'cuota cuenta como tu aporte)',
                          if (prestamo.diaDebito case final dia?)
                            'Fecha tope: día $dia de cada mes'
                          else
                            'Fecha tope: el vencimiento de cada cuota',
                        ].join(' · '),
                        key: const Key('prestamo_debito'),
                      ),
                    ),
                    TextButton(
                      onPressed: () => abrirDebito(context, prestamo),
                      child: const Text('Cambiar'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 32,
                  runSpacing: 12,
                  children: [
                    Cifra('Saldo pendiente', estado.saldoPendiente, clave: 'prestamo_saldo'),
                    Cifra(
                      'Intereses pagados',
                      estado.interesPagado,
                      clave: 'prestamo_interes_pagado',
                    ),
                    Cifra(
                      'Intereses por pagar',
                      estado.interesPorPagar,
                      clave: 'prestamo_interes_por_pagar',
                    ),
                    Cifra('Seguros por pagar', estado.segurosPorPagar),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cuotas pagadas', style: tema.textTheme.bodySmall),
                        Text(
                          '${estado.cuotasPagadas} de ${estado.cuotasTotales}',
                          key: const Key('prestamo_cuotas'),
                          style: tema.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Card(
          margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          child: proxima == null
              ? ListTile(
                  leading: Icon(Icons.celebration_outlined, color: tema.colorScheme.exito),
                  title: const Text('¡Préstamo pagado!'),
                )
              : ListTile(
                  leading: const Icon(Icons.event_outlined),
                  title: Text(
                    'Próxima: cuota ${proxima.numero}, vence el ${proxima.fechaVencimiento.corta}',
                  ),
                  subtitle: Text(_desglose(proxima)),
                  trailing: FilledButton(
                    onPressed: () => abrirPagoDeCuota(context, datos, proxima),
                    child: Text('Pagar ${proxima.total.formatear()}'),
                  ),
                ),
        ),
        TablaCuotas(
          datos.tabla,
          estado: (c) => switch (porNumero[c.numero]!) {
            CuotaPrestamo(estado: EstadoCuota.pendiente) => 'Pendiente',
            final pagada when datos.conMovimientos.contains(pagada.id) => 'Pagada',
            _ => 'Pagada antes',
          },
          accion: (c) {
            final cuota = porNumero[c.numero]!;
            if (cuota.id == proxima?.id) {
              return TextButton(
                onPressed: () => abrirPagoDeCuota(context, datos, cuota),
                child: const Text('Pagar'),
              );
            }
            if (cuota.id == ultima?.id) {
              return TextButton(
                onPressed: () => _deshacer(context, ref, cuota),
                child: const Text('Deshacer'),
              );
            }
            return null;
          },
        ),
      ],
    );
  }

  Future<void> _deshacer(BuildContext context, WidgetRef ref, CuotaPrestamo cuota) async {
    final conMovimientos = datos.conMovimientos.contains(cuota.id);
    final seguro = await confirmar(
      context,
      titulo: '¿Deshacer el pago de la cuota ${cuota.numero}?',
      mensaje: conMovimientos
          ? 'Se borran sus dos movimientos (interés y seguros, y capital) y la cuota vuelve a '
                'pendiente. El dinero regresa al saldo de la cuenta.'
          : 'La cuota vuelve a pendiente. Se había marcado como pagada antes de usar JJ Wallet.',
      accion: 'Deshacer',
    );
    if (!seguro || !context.mounted) {
      return;
    }
    final resultado = await ref.read(repoPrestamosProvider).deshacerPago(cuota.id);
    if (context.mounted) {
      avisar(context, switch (resultado) {
        Exito() => 'La cuota ${cuota.numero} volvió a pendiente.',
        Fallo(:final error) => mensajeDeError(error),
      });
    }
  }
}

String _desglose(CuotaPrestamo c) => [
  'Capital ${c.capital.formatear()}',
  'interés ${c.interes.formatear()}',
  if (c.seguros.esPositivo) 'seguros ${c.seguros.formatear()}',
].join(' · ');

/// `120000` ppm → `12 %`; `107500` → `10,75 %`.
String _porcentaje(int ppm) {
  final entero = ppm ~/ 10000;
  final decimales = (ppm % 10000).toString().padLeft(4, '0').replaceFirst(RegExp(r'0+$'), '');
  return decimales.isEmpty ? '$entero %' : '$entero,$decimales %';
}

class _Menu extends ConsumerWidget {
  const _Menu(this.datos);

  final PrestamoCompleto datos;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PopupMenuButton<String>(
    tooltip: 'Opciones del préstamo',
    onSelected: (opcion) => switch (opcion) {
      'tabla' => _reemplazarTabla(context, ref),
      'plantilla' => descargarPlantilla(context, ref),
      'debito' => abrirDebito(context, datos.prestamo),
      _ => _eliminar(context, ref),
    },
    itemBuilder: (_) => const [
      PopupMenuItem(value: 'tabla', child: Text('Reemplazar la tabla (Excel o CSV)')),
      PopupMenuItem(value: 'plantilla', child: Text('Descargar plantilla')),
      PopupMenuItem(value: 'debito', child: Text('Débito y fecha tope')),
      PopupMenuItem(value: 'eliminar', child: Text('Eliminar préstamo')),
    ],
  );

  Future<void> _reemplazarTabla(BuildContext context, WidgetRef ref) async {
    final elegido = await ref.read(lectorArchivoPrestamoProvider)();
    if (elegido != null && context.mounted) {
      await reemplazarTablaConArchivo(context, ref, datos, elegido);
    }
  }

  Future<void> _eliminar(BuildContext context, WidgetRef ref) async {
    final seguro = await confirmar(
      context,
      titulo: '¿Eliminar «${datos.prestamo.nombre}»?',
      mensaje:
          'Se borran el préstamo y su tabla. Solo se puede si no hay cuotas pagadas en JJ '
          'Wallet.',
      accion: 'Eliminar',
    );
    if (!seguro || !context.mounted) {
      return;
    }
    final resultado = await ref.read(repoPrestamosProvider).eliminarPrestamo(datos.prestamo.id);
    if (context.mounted) {
      avisar(context, switch (resultado) {
        Exito() => 'Se eliminó «${datos.prestamo.nombre}».',
        Fallo(:final error) => mensajeDeError(error),
      });
    }
  }
}

/// Diálogo para pagar una cuota: fecha (hoy por defecto), desglose y saldo de la cuenta de pago.
Future<void> abrirPagoDeCuota(BuildContext context, PrestamoCompleto datos, CuotaPrestamo cuota) =>
    showDialog<void>(context: context, builder: (_) => _DialogoPago(datos, cuota));

class _DialogoPago extends ConsumerStatefulWidget {
  const _DialogoPago(this.datos, this.cuota);

  final PrestamoCompleto datos;
  final CuotaPrestamo cuota;

  @override
  ConsumerState<_DialogoPago> createState() => _DialogoPagoState();
}

class _DialogoPagoState extends ConsumerState<_DialogoPago> {
  final _clave = GlobalKey<FormState>();
  late final _fecha = TextEditingController(
    text: Fecha.desdeDateTime(ref.read(relojProvider)()).corta,
  );
  String? _error;

  @override
  void dispose() {
    _fecha.dispose();
    super.dispose();
  }

  Future<void> _pagar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final cuota = widget.cuota;
    final mensajero = ScaffoldMessenger.of(context);
    final resultado = await ref
        .read(repoPrestamosProvider)
        .pagarCuota(cuota.id, fecha: CampoFecha.leer(_fecha)!);
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito():
        Navigator.pop(context);
        mensajero.showSnackBar(
          SnackBar(content: Text('Se pagó la cuota ${cuota.numero}: ${cuota.total.formatear()}.')),
        );
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cuota = widget.cuota;
    final prestamo = widget.datos.prestamo;
    // Con débito desde una cuenta personal, el dinero sale de esa cuenta (Hito 19).
    final origen = prestamo.cuentaDebitoId ?? prestamo.cuentaPagoId;
    final saldo = ref.watch(saldosProvider).value?[origen];
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c,
    };
    final cuenta = cuentas[prestamo.cuentaPagoId];
    final debito = prestamo.cuentaDebitoId == null ? null : cuentas[prestamo.cuentaDebitoId];
    final alcanza = saldo == null || saldo >= cuota.total;
    return AlertDialog(
      title: Text('Pagar la cuota ${cuota.numero}'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Vence el ${cuota.fechaVencimiento.corta}.'),
              const SizedBox(height: 8),
              _Fila('Capital (pago de capital)', cuota.capital),
              _Fila('Interés', cuota.interes),
              if (cuota.seguros.esPositivo) _Fila('Seguros', cuota.seguros),
              const Divider(),
              _Fila('Total', cuota.total, fuerte: true),
              const SizedBox(height: 8),
              Text(
                [
                  if (prestamo.cuentaDebitoId != null)
                    'El banco lo debita de ${debito?.nombre ?? 'tu cuenta'}: se registra tu aporte '
                        'de ${cuota.total.formatear()} a ${cuenta?.nombre ?? 'la cuenta de pago'}.',
                  'Se registran dos movimientos en Casa Mirador desde '
                      '${cuenta?.nombre ?? 'la cuenta de pago'}: el interés y los seguros como '
                      'gasto («Intereses y seguros del préstamo») y el capital como pago de capital.',
                ].join(' '),
              ),
              if (saldo != null) ...[
                const SizedBox(height: 8),
                Text(
                  alcanza
                      ? 'Saldo de la cuenta: ${saldo.formatear()}.'
                      : 'Saldo de la cuenta: ${saldo.formatear()}. No alcanza: quedará en '
                            '${(saldo - cuota.total).formatear()}.',
                  key: const Key('saldo_cuenta_pago'),
                  style: alcanza ? null : TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              CampoFecha(controlador: _fecha, etiqueta: 'Fecha del pago'),
              const SizedBox(height: 8),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _pagar, child: Text('Pagar ${cuota.total.formatear()}')),
      ],
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila(this.texto, this.monto, {this.fuerte = false});

  final String texto;
  final Dinero monto;
  final bool fuerte;

  @override
  Widget build(BuildContext context) {
    final estilo = fuerte ? const TextStyle(fontWeight: FontWeight.w600) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: estilo)),
          Text(monto.formatear(), style: estilo),
        ],
      ),
    );
  }
}

/// Reemplaza las cuotas pendientes de [datos] con la tabla de un Excel o CSV (Hito 19): la lee, la
/// limpia y la revisa, muestra qué cambia y pide confirmación. Las cuotas pagadas no se tocan.
Future<void> reemplazarTablaConArchivo(
  BuildContext context,
  WidgetRef ref,
  PrestamoCompleto datos,
  ArchivoElegido elegido,
) async {
  final importacion = await importarArchivoPrestamo(context, elegido);
  if (importacion == null || !context.mounted) {
    return;
  }
  final importada = importacion.tabla;
  final pagadas = datos.ultimaPagada?.numero ?? 0;
  final diferencias = compararTablas(
    datos.tabla,
    importada.cuotas,
  ).where((d) => d.numero > pagadas).toList();
  final seguro = await confirmar(
    context,
    titulo: '¿Reemplazar la tabla de «${datos.prestamo.nombre}»?',
    mensaje: [
      if (diferencias.isEmpty)
        'Las cuotas pendientes ya coinciden al centavo con la tabla del banco.'
      else if (diferencias.length == 1)
        '1 cuota pendiente cambia.'
      else
        '${diferencias.length} cuotas pendientes cambian.',
      if (pagadas > 0) 'Las $pagadas cuotas pagadas no se tocan.',
      if (importada.avisos.isNotEmpty) 'Avisos: ${importada.avisos.join(' ')}',
    ].join('\n'),
    accion: 'Reemplazar la tabla',
  );
  if (!seguro || !context.mounted) {
    return;
  }
  final resultado = await ref
      .read(repoPrestamosProvider)
      .reemplazarTabla(datos.prestamo.id, importada.cuotas);
  if (context.mounted) {
    avisar(context, switch (resultado) {
      Exito() => 'Listo: el préstamo usa la tabla de ${elegido.nombre}.',
      Fallo(:final error) => mensajeDeError(error),
    });
  }
}

/// Diálogo «Débito y fecha tope» (Hito 19): de qué cuenta personal debita el banco y qué día.
Future<void> abrirDebito(BuildContext context, Prestamo prestamo) =>
    showDialog<void>(context: context, builder: (_) => _DialogoDebito(prestamo));

class _DialogoDebito extends ConsumerStatefulWidget {
  const _DialogoDebito(this.prestamo);

  final Prestamo prestamo;

  @override
  ConsumerState<_DialogoDebito> createState() => _DialogoDebitoState();
}

class _DialogoDebitoState extends ConsumerState<_DialogoDebito> {
  final _clave = GlobalKey<FormState>();
  late String? _cuentaDebitoId = widget.prestamo.cuentaDebitoId;
  late final _dia = TextEditingController(text: widget.prestamo.diaDebito?.toString() ?? '');
  String? _error;

  @override
  void dispose() {
    _dia.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_clave.currentState!.validate()) {
      return;
    }
    final resultado = await ref
        .read(repoPrestamosProvider)
        .fijarDebito(
          widget.prestamo.id,
          cuentaDebitoId: _cuentaDebitoId,
          diaDebito: int.tryParse(_dia.text.trim()),
        );
    if (!mounted) {
      return;
    }
    switch (resultado) {
      case Exito():
        Navigator.pop(context);
      case Fallo(:final error):
        setState(() => _error = mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final personales = cuentasDeDebito(
      ref.watch(cuentasDelLibroProvider(IdsSemilla.libroPersonal)).value ?? const [],
    );
    return AlertDialog(
      title: const Text('Débito y fecha tope'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _clave,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Si el banco debita la cuota de tu cuenta personal, cada pago registra también tu '
                'aporte al negocio. Desde la fecha tope, el Inicio te pregunta si ya se pagó.',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                // Se recrea cuando llegan las cuentas; antes, sin valor (no está en la lista).
                key: ValueKey('debito_${personales.length}'),
                isExpanded: true,
                initialValue: personales.any((c) => c.id == _cuentaDebitoId)
                    ? _cuentaDebitoId
                    : null,
                decoration: const InputDecoration(
                  labelText: 'El banco lo debita de',
                  border: OutlineInputBorder(),
                ),
                items: [
                  const DropdownMenuItem<String?>(child: Text('De la cuenta de pago')),
                  for (final c in personales) DropdownMenuItem(value: c.id, child: Text(c.nombre)),
                ],
                onChanged: (v) => setState(() => _cuentaDebitoId = v),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dia,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'Fecha tope',
                  prefixText: 'Día ',
                  helperText: 'Vacío: el vencimiento de cada cuota',
                  border: OutlineInputBorder(),
                ),
                validator: validarDiaDebito,
              ),
              const SizedBox(height: 8),
              TextoError(_error),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(onPressed: _guardar, child: const Text('Guardar')),
      ],
    );
  }
}
