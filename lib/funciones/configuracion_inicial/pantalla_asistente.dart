import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/controlador_sesion.dart';
import '../../app/proveedores.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/fechas.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../datos/semillas.dart';
import '../cuentas/formulario_cuenta.dart';

/// Configuración inicial asistida (Hito 4): mes de arranque y cuentas reales con su saldo.
class PantallaAsistente extends ConsumerStatefulWidget {
  const PantallaAsistente({super.key});

  @override
  ConsumerState<PantallaAsistente> createState() => _PantallaAsistenteState();
}

class _PantallaAsistenteState extends ConsumerState<PantallaAsistente> {
  late Periodo _mes = Periodo.actual();
  bool _enCuentas = false;
  bool _ocupado = false;

  Future<void> _terminar() async {
    setState(() => _ocupado = true);
    try {
      await ref.read(controladorSesionProvider.notifier).completarAsistente(_mes);
    } finally {
      if (mounted) {
        setState(() => _ocupado = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => _enCuentas ? _pasoCuentas() : _pasoMes();

  Widget _pasoMes() {
    final actual = Periodo.actual();
    final opciones = [for (var i = -3; i <= 1; i++) actual.sumarMeses(i)];
    return MarcoCentrado(
      icono: Icons.calendar_month,
      titulo: '¿Desde qué mes empiezas?',
      subtitulo:
          'JJ Wallet no importa historiales anteriores: empiezas limpio desde el mes que elijas. '
          'Los saldos iniciales de tus cuentas serán los del primer día de ese mes.',
      hijos: [
        DropdownButtonFormField<Periodo>(
          isExpanded: true,
          initialValue: _mes,
          decoration: const InputDecoration(
            labelText: 'Mes de arranque',
            border: OutlineInputBorder(),
          ),
          items: [for (final p in opciones) DropdownMenuItem(value: p, child: Text(p.nombre))],
          onChanged: (p) => setState(() => _mes = p!),
        ),
        const SizedBox(height: 24),
        BotonPrincipal(texto: 'Continuar', alPresionar: () => setState(() => _enCuentas = true)),
      ],
    );
  }

  Widget _pasoCuentas() {
    final libros = ref.watch(librosProvider).value ?? const <Libro>[];
    return MarcoCentrado(
      icono: Icons.account_balance_wallet_outlined,
      titulo: 'Tus cuentas',
      subtitulo:
          'Agrega tus cuentas bancarias y de ahorro con el saldo al ${_mes.primerDia.corta}, y tu '
          'tarjeta de crédito con su día de corte y de pago. «Efectivo» ya está creada. Puedes '
          'agregar más después, en Cuentas.',
      hijos: [
        for (final libro in libros) ...[
          _CuentasDeLibro(libro: libro, mes: _mes),
          const SizedBox(height: 16),
        ],
        const SizedBox(height: 8),
        BotonPrincipal(
          texto: 'Terminar',
          ocupado: _ocupado,
          textoOcupado: 'Guardando…',
          alPresionar: _terminar,
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _ocupado ? null : () => setState(() => _enCuentas = false),
          child: const Text('Volver'),
        ),
      ],
    );
  }
}

class _CuentasDeLibro extends ConsumerWidget {
  const _CuentasDeLibro({required this.libro, required this.mes});

  final Libro libro;
  final Periodo mes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cuentas = (ref.watch(cuentasDelLibroProvider(libro.id)).value ?? const <Cuenta>[])
        .where((c) => c.activa)
        .toList();
    final tema = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(libro.nombre, style: tema.textTheme.titleMedium),
        for (final c in cuentas)
          ListTile(
            dense: true,
            leading: Icon(iconosTipoCuenta[c.tipo]),
            title: Text(c.nombre),
            subtitle: Text(switch (c.tipo) {
              TipoCuenta.efectivo => 'No controla saldo',
              TipoCuenta.tarjetaCredito =>
                'Corte ${c.diaCorte}, pago ${c.diaPago} · deuda ${(-c.saldoInicial).formatear()}',
              _ => 'Saldo inicial ${c.saldoInicial.formatear()}',
            }),
            onTap: c.id == IdsSemilla.cuentaEfectivo
                ? null
                : () => abrirFormularioCuenta(context, libroId: libro.id, cuenta: c),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => abrirFormularioCuenta(
              context,
              libroId: libro.id,
              fechaPredeterminada: mes.primerDia,
            ),
            icon: const Icon(Icons.add),
            label: Text('Agregar cuenta a ${libro.nombre}'),
          ),
        ),
      ],
    );
  }
}
