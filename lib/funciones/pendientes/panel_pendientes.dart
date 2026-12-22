import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/enrutador.dart';
import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/colores.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/fechas.dart';
import '../../core/resultado.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../../repositorios/repositorio_checklist.dart';
import '../../repositorios/repositorio_prestamos.dart';
import '../../repositorios/repositorio_tarjetas.dart';
import '../aportes/dialogo_aporte.dart';
import '../checklist/pantalla_checklist.dart';
import '../respaldo/acciones_respaldo.dart';
import '../rol/dialogo_sueldo.dart';
import '../tarjeta/dialogo_pago_tarjeta.dart';
import 'pendientes.dart';

/// Pendientes (Hito 11): lo que falta hacer. Cada tarjeta desaparece sola cuando se resuelve. Desde
/// el Hito 18 va dentro del Inicio, que es la primera pantalla al desbloquear.
class PanelPendientes extends ConsumerWidget {
  const PanelPendientes({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => VistaAsync(
    ref.watch(pendientesProvider),
    datos: (pendientes) => pendientes.isEmpty
        ? const _TodoAlDia()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in pendientes)
                switch (p) {
                  // La tarjeta del sueldo decide sola entre registrar y cargar el rol.
                  RegistrarSueldo() ||
                  CargarRol() => TarjetaSueldo(alIrAlRol: () => context.go(Rutas.rol)),
                  ConfirmarDebito(:final aviso) => _TarjetaConfirmarDebito(aviso),
                  AportarAlNegocio(:final aviso) => _TarjetaAporte(aviso),
                  PagarTarjeta(:final aviso) => _TarjetaPagoTarjeta(aviso),
                  PagarDelMes() => _TarjetaPagos(p),
                  CrearRespaldo(:final ultimo) => _TarjetaRespaldo(ultimo),
                },
            ],
          ),
  );
}

class _TarjetaAporte extends ConsumerWidget {
  const _TarjetaAporte(this.aviso);

  final AvisoCobertura aviso;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cobertura = aviso.cobertura;
    final cuota = aviso.cuota;
    // Con débito desde una cuenta personal (Hito 19), el dinero tiene que estar en esa cuenta.
    final debito = aviso.prestamo.cuentaDebitoId;
    final cuenta =
        (ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[])
            .where((c) => c.id == (debito ?? aviso.prestamo.cuentaPagoId))
            .firstOrNull
            ?.nombre ??
        'la cuenta de pago';
    final cuando = switch (cobertura.diasFaltan) {
      0 => 'vence hoy',
      1 => 'vence mañana',
      < 0 && final d when d == -1 => 'venció ayer',
      < 0 && final d => 'venció hace ${-d} días',
      final d => 'vence en $d días',
    };
    final esquema = Theme.of(context).colorScheme;
    return Card(
      key: const Key('tarjeta_aporte_cuota'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      color: esquema.errorContainer,
      child: ListTile(
        leading: Icon(Icons.warning_amber_rounded, color: esquema.onErrorContainer),
        title: Text(
          debito == null
              ? 'Aporta ${cobertura.faltante.formatear()} al negocio'
              : 'Deposita ${cobertura.faltante.formatear()} en $cuenta',
        ),
        subtitle: Text(
          'La cuota ${cuota.numero} de ${aviso.prestamo.nombre} '
          '(${cuota.total.formatear()}) $cuando y $cuenta tiene '
          '${cobertura.saldoCuenta.formatear()}.',
        ),
        trailing: debito != null
            ? null
            : FilledButton(
                onPressed: () => abrirAporte(
                  context,
                  tipo: TipoMovimiento.aporte,
                  monto: cobertura.faltante,
                  cuentaNegocioId: aviso.prestamo.cuentaPagoId,
                  nota: 'Para la cuota ${cuota.numero} de ${aviso.prestamo.nombre}',
                ),
                child: const Text('Registrar aporte'),
              ),
      ),
    );
  }
}

/// «¿Ya te debitaron la cuota N?» (Hito 19): el botón registra el pago completo de la cuota.
class _TarjetaConfirmarDebito extends ConsumerStatefulWidget {
  const _TarjetaConfirmarDebito(this.aviso);

  final AvisoDebito aviso;

  @override
  ConsumerState<_TarjetaConfirmarDebito> createState() => _TarjetaConfirmarDebitoState();
}

class _TarjetaConfirmarDebitoState extends ConsumerState<_TarjetaConfirmarDebito> {
  var _registrando = false;

  Future<void> _confirmar() async {
    final aviso = widget.aviso;
    final hoy = Fecha.desdeDateTime(ref.read(relojProvider)());
    final repo = ref.read(repoPrestamosProvider);
    setState(() => _registrando = true);
    final resultado = await repo.pagarCuota(aviso.cuota.id, fecha: aviso.fechaDePago(hoy));
    if (!mounted) {
      return;
    }
    setState(() => _registrando = false);
    switch (resultado) {
      case Exito():
        avisar(
          context,
          'Se registró la cuota ${aviso.cuota.numero}: ${aviso.cuota.total.formatear()}.',
          accion: 'Deshacer',
          alAccion: () => repo.deshacerPago(aviso.cuota.id),
        );
      case Fallo(:final error):
        avisar(context, mensajeDeError(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final aviso = widget.aviso;
    final cuota = aviso.cuota;
    final prestamo = aviso.prestamo;
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    final desde = cuentas[prestamo.cuentaDebitoId ?? prestamo.cuentaPagoId] ?? 'la cuenta';
    final esquema = Theme.of(context).colorScheme;
    return Card(
      key: ValueKey('confirmar_debito_${cuota.id}'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      color: esquema.primaryContainer,
      child: ListTile(
        leading: Icon(Icons.account_balance, color: esquema.onPrimaryContainer),
        title: Text('¿Ya te debitaron la cuota ${cuota.numero} de ${prestamo.nombre}?'),
        subtitle: Text(
          'Fecha tope: ${aviso.fechaTope.corta} · ${cuota.total.formatear()} desde $desde '
          '(interés, seguros y capital).',
        ),
        trailing: FilledButton(
          key: const Key('confirmar_debito'),
          onPressed: _registrando ? null : _confirmar,
          child: const Text('Sí, ya se pagó'),
        ),
      ),
    );
  }
}

class _TarjetaPagoTarjeta extends StatelessWidget {
  const _TarjetaPagoTarjeta(this.aviso);

  final AvisoPagoTarjeta aviso;

  @override
  Widget build(BuildContext context) {
    final estado = aviso.estado;
    final cuando = switch (aviso.diasFaltan) {
      0 => 'vence hoy',
      1 => 'vence mañana',
      -1 => 'venció ayer',
      < 0 && final d => 'venció hace ${-d} días',
      final d => 'vence en $d días',
    };
    return Card(
      key: ValueKey('tarjeta_pago_${aviso.tarjeta.id}'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: ListTile(
        leading: const Icon(Icons.credit_card),
        title: Text('Paga ${estado.porPagar.formatear()} de ${aviso.tarjeta.nombre}'),
        subtitle: Text(
          'El ciclo que cortó el ${estado.corte.corta} $cuando (${estado.pago.corta}).',
        ),
        trailing: FilledButton(
          onPressed: () =>
              abrirPagoTarjeta(context, tarjeta: aviso.tarjeta, monto: estado.porPagar),
          child: const Text('Registrar pago'),
        ),
      ),
    );
  }
}

class _TodoAlDia extends StatelessWidget {
  const _TodoAlDia();

  @override
  Widget build(BuildContext context) => Card(
    key: const Key('todo_al_dia'),
    margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    child: ListTile(
      leading: Icon(Icons.task_alt, color: Theme.of(context).colorScheme.exito, size: 32),
      title: const Text('Todo al día'),
      subtitle: const Text('No tienes sueldo, pagos ni respaldos pendientes.'),
    ),
  );
}

class _TarjetaPagos extends ConsumerWidget {
  const _TarjetaPagos(this.pendiente);

  final PagarDelMes pendiente;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libros = {for (final l in ref.watch(librosProvider).value ?? <Libro>[]) l.id: l.nombre};
    final items = pendiente.items;
    final mes = pendiente.periodo.nombre;
    return Card(
      key: const Key('tarjeta_pagos_pendientes'),
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Icons.checklist),
            title: Text(
              items.length == 1
                  ? 'Tienes 1 pago pendiente de $mes'
                  : 'Tienes ${items.length} pagos pendientes de $mes',
            ),
            trailing: OutlinedButton(
              onPressed: () => context.go(Rutas.checklist),
              child: const Text('Ver pagos del mes'),
            ),
          ),
          for (final item in items) _FilaPago(item, libro: _nombreLibro(item, libros)),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// Solo se nombra el libro cuando no es el Personal.
  static String? _nombreLibro(ItemChecklist item, Map<String, String> libros) =>
      item.pago.libroId == IdsSemilla.libroPersonal ? null : libros[item.pago.libroId];
}

class _FilaPago extends StatelessWidget {
  const _FilaPago(this.item, {this.libro});

  final ItemChecklist item;
  final String? libro;

  @override
  Widget build(BuildContext context) {
    final pago = item.pago;
    return ListTile(
      key: ValueKey('pendiente_${item.ocurrencia.id}'),
      contentPadding: const EdgeInsets.only(left: 72, right: 16),
      dense: true,
      title: Text(pago.nombre),
      subtitle: Text(
        [
          pago.monto.formatear(),
          if (pago.diaSugerido != null) 'Día ${pago.diaSugerido}',
          ?libro,
        ].join(' · '),
      ),
      trailing: FilledButton.tonal(
        onPressed: () => abrirPagoDeItem(context, item),
        child: const Text('Pagar'),
      ),
    );
  }
}

class _TarjetaRespaldo extends ConsumerWidget {
  const _TarjetaRespaldo(this.ultimo);

  final DateTime? ultimo;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    key: const Key('recordatorio_respaldo'),
    margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    child: ListTile(
      leading: const Icon(Icons.backup_outlined),
      title: Text(
        ultimo == null
            ? 'Aún no has creado un respaldo'
            : 'Tu último respaldo fue ${haceCuanto(ultimo!, ref.watch(relojProvider)())}',
      ),
      subtitle: const Text(
        'Crea uno y guárdalo fuera de esta PC: si el disco falla, es la única copia de tus datos.',
      ),
      trailing: FilledButton(
        onPressed: () => crearRespaldoInteractivo(context, ref),
        child: const Text('Crear respaldo'),
      ),
    ),
  );
}
