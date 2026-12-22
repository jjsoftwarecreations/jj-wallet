import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/selector_periodo.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../datos/base/app_database.dart';
import '../../motores/tarjeta.dart';
import '../../repositorios/repositorio_tarjetas.dart';
import 'dialogo_pago_tarjeta.dart';

/// Tarjeta de crédito (Hito 16): estado de cuenta por ciclo, compras diferidas y pago.
class PantallaTarjeta extends ConsumerStatefulWidget {
  const PantallaTarjeta({super.key});

  @override
  ConsumerState<PantallaTarjeta> createState() => _PantallaTarjetaState();
}

class _PantallaTarjetaState extends ConsumerState<PantallaTarjeta> {
  String? _elegida;

  /// Ciclo elegido por tarjeta; si no hay, el último que cortó (el que toca pagar).
  final _ciclos = <String, Periodo>{};

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const EncabezadoPantalla(
        titulo: 'Tarjeta de crédito',
        ayuda:
            'Una compra entra al ciclo que corta ese mes si es hasta el día de corte; si no, al '
            'siguiente. Una compra diferida cuenta completa en el presupuesto de su mes y sus cuotas '
            'se cobran ciclo a ciclo.',
      ),
      VistaAsync(
        ref.watch(tarjetasProvider),
        datos: (tarjetas) {
          if (tarjetas.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No tienes tarjetas de crédito. Créalas en Cuentas, con su día de corte y de pago.',
              ),
            );
          }
          final tarjeta = tarjetas.where((t) => t.id == _elegida).firstOrNull ?? tarjetas.first;
          final hoy = Fecha.desdeDateTime(ref.watch(relojProvider)());
          final ciclo = _ciclos[tarjeta.id] ?? cicloDePago(hoy, tarjeta.diaCorte!);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tarjetas.length > 1)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: SegmentedButton<String>(
                    segments: [
                      for (final t in tarjetas) ButtonSegment(value: t.id, label: Text(t.nombre)),
                    ],
                    selected: {tarjeta.id},
                    onSelectionChanged: (s) => setState(() => _elegida = s.single),
                  ),
                ),
              SelectorPeriodo(
                periodo: ciclo,
                alCambiar: (p) => setState(() => _ciclos[tarjeta.id] = p),
              ),
              VistaAsync(
                ref.watch(estadoDelCicloProvider((tarjeta.id, ciclo))),
                datos: (detalle) => detalle == null
                    ? const SizedBox.shrink()
                    : _EstadoDelCiclo(detalle, cerrado: !detalle.estado.corte.esDespuesDe(hoy)),
              ),
              _ComprasDiferidas(tarjeta),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    ],
  );
}

class _EstadoDelCiclo extends ConsumerWidget {
  const _EstadoDelCiclo(this.detalle, {required this.cerrado});

  final EstadoCuentaDetallado detalle;

  /// `false` mientras el ciclo sigue abierto (aún no llega el corte).
  final bool cerrado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final e = detalle.estado;
    final categorias = {
      for (final c
          in ref.watch(categoriasDelLibroProvider(detalle.tarjeta.libroId)).value ?? <Categoria>[])
        c.id: c.nombre,
    };
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[]) c.id: c.nombre,
    };
    final porPagar = e.porPagar;
    Widget linea(String texto, Dinero monto, {String? clave, bool fuerte = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: fuerte ? tema.textTheme.titleMedium : null)),
          Text(
            monto.formatear(),
            key: clave == null ? null : ValueKey<String>(clave),
            style: fuerte ? tema.textTheme.titleMedium : null,
          ),
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${cerrado ? 'Cortó' : 'Corta'} el ${e.corte.corta} · se paga hasta el ${e.pago.corta}',
              key: const Key('tarjeta_fechas'),
              style: tema.textTheme.titleSmall,
            ),
            if (!cerrado)
              Text(
                'El ciclo sigue abierto: puede sumar más compras.',
                style: tema.textTheme.bodySmall,
              ),
            const SizedBox(height: 12),
            linea('Compras del ciclo', e.consumos, clave: 'tarjeta_consumos'),
            linea('Cuotas diferidas', e.cuotasDiferidas, clave: 'tarjeta_cuotas'),
            linea('Intereses de las cuotas', e.intereses, clave: 'tarjeta_intereses'),
            linea('Total del ciclo', e.totalDelCiclo, clave: 'tarjeta_total', fuerte: true),
            linea('Pagos y abonos', e.pagos, clave: 'tarjeta_pagos'),
            const Divider(height: 20),
            if (porPagar.esNegativo)
              linea('Saldo a favor', -porPagar, clave: 'tarjeta_a_favor', fuerte: true)
            else
              linea('Por pagar', porPagar, clave: 'tarjeta_por_pagar', fuerte: true),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                onPressed: () => abrirPagoTarjeta(
                  context,
                  tarjeta: detalle.tarjeta,
                  monto: porPagar.esPositivo ? porPagar : null,
                ),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Registrar pago de tarjeta'),
              ),
            ),
            if (detalle.consumos.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('Compras del ciclo (${detalle.consumos.length})'),
                children: [
                  for (final m in detalle.consumos)
                    ListTile(
                      dense: true,
                      title: Text(m.nota ?? categorias[m.categoriaId] ?? 'Compra'),
                      subtitle: Text(m.fecha.corta),
                      trailing: Text(m.monto.formatear()),
                    ),
                ],
              ),
            if (detalle.cuotas.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('Cuotas diferidas (${detalle.cuotas.length})'),
                children: [
                  for (final (:cuota, :compra) in detalle.cuotas)
                    ListTile(
                      dense: true,
                      title: Text(_descripcion(compra, categorias)),
                      subtitle: Text(
                        'Cuota ${cuota.numero} de ${compra.compra.numeroCuotas}'
                        '${cuota.interes.esPositivo ? ' · interés ${cuota.interes.formatear()}' : ''}',
                      ),
                      trailing: Text((cuota.capital + cuota.interes).formatear()),
                    ),
                ],
              ),
            if (detalle.pagos.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('Pagos y abonos (${detalle.pagos.length})'),
                children: [
                  for (final m in detalle.pagos)
                    ListTile(
                      dense: true,
                      title: Text(
                        m.cuentaOrigenId == null
                            ? 'Abono'
                            : 'Desde ${cuentas[m.cuentaOrigenId] ?? 'otra cuenta'}',
                      ),
                      subtitle: Text(m.fecha.corta),
                      trailing: Text(m.monto.formatear()),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String _descripcion(CompraConCuotas c, Map<String, String> categorias) =>
    '${c.movimiento.nota ?? categorias[c.movimiento.categoriaId] ?? 'Compra'} · '
    '${c.movimiento.fecha.corta}';

class _ComprasDiferidas extends ConsumerWidget {
  const _ComprasDiferidas(this.tarjeta);

  final Cuenta tarjeta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categorias = {
      for (final c in ref.watch(categoriasDelLibroProvider(tarjeta.libroId)).value ?? <Categoria>[])
        c.id: c.nombre,
    };
    final compras = ref.watch(comprasDiferidasProvider(tarjeta.id)).value ?? const [];
    if (compras.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text('Compras diferidas', style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final c in compras)
              ListTile(
                key: ValueKey('diferida_${c.compra.id}'),
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(_descripcion(c, categorias)),
                subtitle: Text(
                  '${c.movimiento.monto.formatear()} en ${c.compra.numeroCuotas} cuotas'
                  '${c.compra.tasaAnualPpm.esCero ? ' sin interés' : ' con interés'} · '
                  'cobradas ${c.cobradas} de ${c.compra.numeroCuotas}',
                ),
                trailing: Text(
                  c.capitalPendiente.esCero
                      ? 'Terminada'
                      : 'Falta ${c.capitalPendiente.formatear()}',
                ),
              ),
          ],
        ),
      ),
    );
  }
}
