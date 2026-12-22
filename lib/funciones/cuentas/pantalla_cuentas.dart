import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/lista_administrable.dart';
import '../../core/dinero.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../movimientos/dialogo_ajuste.dart';
import 'formulario_cuenta.dart';

class PantallaCuentas extends ConsumerWidget {
  const PantallaCuentas({super.key});

  static String? _detalle(Cuenta c, Dinero? saldo) {
    final partes = [
      nombresTipoCuenta[c.tipo]!,
      if (c.institucion != null) c.institucion!,
      if (c.tipo == TipoCuenta.tarjetaCredito) ...[
        'corte ${c.diaCorte} · pago ${c.diaPago}',
        if (saldo != null) 'deuda actual ${(-saldo).formatear()}',
      ] else if (c.controlaSaldo) ...[
        if (saldo != null) 'saldo ${saldo.formatear()}',
        'inicial ${c.saldoInicial.formatear()} al ${c.fechaSaldoInicial.corta}',
      ] else
        'no controla saldo',
    ];
    return partes.join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libroId = ref.watch(libroActivoProvider);
    final repo = ref.watch(repoCuentasProvider);
    final saldos = ref.watch(saldosProvider).value ?? const <String, Dinero>{};
    return ListView(
      children: [
        EncabezadoPantalla(
          titulo: 'Cuentas',
          ayuda: 'Bancos, ahorros, tarjetas y efectivo de este libro.',
          textoBoton: 'Nueva cuenta',
          alBoton: () => abrirFormularioCuenta(context, libroId: libroId),
        ),
        VistaAsync(
          ref.watch(cuentasDelLibroProvider(libroId)),
          datos: (cuentas) => ListaAdministrable<Cuenta>(
            activos: cuentas.where((c) => c.activa).toList(),
            archivados: cuentas.where((c) => !c.activa).toList(),
            idDe: (c) => c.id,
            titulo: (c) => c.nombre,
            subtitulo: (c) => _detalle(c, saldos[c.id]),
            icono: (c) => iconosTipoCuenta[c.tipo]!,
            textoVacio: 'Este libro todavía no tiene cuentas.',
            alEditar: (c) => abrirFormularioCuenta(context, libroId: libroId, cuenta: c),
            alQuitar: (c) => repo.quitar(c.id),
            alReordenar: repo.reordenar,
            alReactivar: (c) => repo.fijarActiva(c.id, activa: true),
            alDeshacerBorrado: (c) => repo.restaurar(c.id),
            accionesExtra: (c) => [
              if (c.controlaSaldo)
                (
                  'Ajustar al saldo real',
                  (c) async {
                    final mensaje = await abrirAjusteSaldo(context, c);
                    if (mensaje != null && context.mounted) {
                      avisar(context, mensaje);
                    }
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
