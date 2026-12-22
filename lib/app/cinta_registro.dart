import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../compartido/colores.dart';
import '../compartido/hacker.dart';
import '../core/tipos.dart';
import '../datos/base/app_database.dart';
import '../datos/semillas.dart';
import 'proveedores.dart';
import 'tema.dart';

/// Cuántos movimientos recientes muestra la cinta.
const movimientosEnCinta = 8;

/// Una línea de la cinta: `[+] 28/09 +$1,350.00 · Sueldo → Boreal`.
typedef LineaRegistro = ({String texto, TipoMovimiento tipo});

/// Cómo se lee un movimiento en la cinta de registro (Hito 20), con los nombres de su categoría y
/// de sus cuentas.
LineaRegistro lineaDeRegistro(
  Movimiento m, {
  required Map<String, String> categorias,
  required Map<String, String> cuentas,
}) {
  final dia = '${m.fecha.corta.substring(0, 5)} ';
  final monto = m.monto.formatear();
  final origen = cuentas[m.cuentaOrigenId];
  final destino = cuentas[m.cuentaDestinoId];
  final categoria = categorias[m.categoriaId];
  // «inicio · detalle → destino»: lo que falte (sin categoría, sin cuenta) se omite.
  String con(String inicio, {String? detalle, String? hacia}) =>
      '$inicio${detalle == null ? '' : ' · $detalle'}${hacia == null ? '' : ' → $hacia'}';
  final texto = switch (m.tipo) {
    TipoMovimiento.ingreso => con('[+] $dia+$monto', detalle: categoria, hacia: destino),
    TipoMovimiento.gasto => con(
      '[-] $dia-$monto',
      detalle: [categoria, origen].nonNulls.join(' · ').nullSiVacio,
    ),
    TipoMovimiento.transferencia => con('[>] $dia$monto', detalle: origen, hacia: destino),
    TipoMovimiento.aporte => con('[>] ${dia}aporte $monto', detalle: origen, hacia: destino),
    TipoMovimiento.retiro => con('[<] ${dia}retiro $monto', detalle: origen, hacia: destino),
    TipoMovimiento.pagoCapital => con('[-] ${dia}capital $monto', detalle: origen),
    TipoMovimiento.ajuste => con('[~] ${dia}ajuste $monto', detalle: origen ?? destino),
  };
  return (texto: texto, tipo: m.tipo);
}

extension on String {
  String? get nullSiVacio => isEmpty ? null : this;
}

/// La barra de abajo, como el registro de una terminal: los últimos movimientos de ambos libros
/// corriendo de derecha a izquierda (Hito 20). Con los efectos apagados queda quieta.
class CintaRegistro extends ConsumerWidget {
  const CintaRegistro({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final movimientos = ref.watch(movimientosRecientesProvider).value ?? const <Movimiento>[];
    final cuentas = {
      for (final c in ref.watch(todasLasCuentasProvider).value ?? const <Cuenta>[]) c.id: c.nombre,
    };
    final categorias = {
      for (final libro in [IdsSemilla.libroPersonal, IdsSemilla.libroNegocio])
        for (final c in ref.watch(categoriasDelLibroProvider(libro)).value ?? const <Categoria>[])
          c.id: c.nombre,
    };
    final estilo = tema.textTheme.bodySmall!;
    Color colorDe(TipoMovimiento tipo) => switch (tipo) {
      TipoMovimiento.ingreso => esquema.exito,
      TipoMovimiento.aporte ||
      TipoMovimiento.retiro ||
      TipoMovimiento.transferencia => esquema.primary,
      _ => esquema.onSurfaceVariant,
    };
    return Container(
      key: const Key('cinta_registro'),
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: TemaKali.barra,
        border: Border(top: BorderSide(color: Color(0xFF1B2A44))),
      ),
      // Lo mismo está en Movimientos: para un lector de pantalla sería ruido.
      child: ExcludeSemantics(
        child: Row(
          children: [
            Text('● log', style: estilo.copyWith(color: esquema.exito)),
            const SizedBox(width: 12),
            Expanded(
              child: movimientos.isEmpty
                  ? Text(
                      'sin movimientos todavía: pulsa Ctrl+N para registrar el primero',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: estilo.copyWith(color: TemaKali.tenue),
                    )
                  : CintaCorrediza(
                      hijos: [
                        for (final m in movimientos)
                          if (lineaDeRegistro(m, categorias: categorias, cuentas: cuentas)
                              case final linea)
                            Text(linea.texto, style: estilo.copyWith(color: colorDe(linea.tipo))),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
