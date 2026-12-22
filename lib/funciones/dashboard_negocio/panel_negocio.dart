import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/enrutador.dart';
import '../../app/proveedores.dart';
import '../../compartido/colores.dart';
import '../../core/dinero.dart';
import '../../core/tipos.dart';
import '../../datos/base/app_database.dart';
import '../../motores/reportes.dart';
import '../../repositorios/repositorio_reportes.dart';
import '../aportes/dialogo_aporte.dart';

/// Resumen del negocio del mes (Hito 15): resultado (flujo de caja y resultado real, 5.4),
/// préstamo con su próxima cuota y cobertura, aportes acumulados e historial de 12 meses.
class PanelNegocio extends StatelessWidget {
  const PanelNegocio(this.resumen, {super.key});

  final ResumenNegocio resumen;

  @override
  Widget build(BuildContext context) {
    final izquierda = [_TarjetaResultado(resumen.mes), _TarjetaHistorial(resumen.historial)];
    final derecha = [
      if (resumen.prestamos.isEmpty) const _SinPrestamo(),
      for (final p in resumen.prestamos) _TarjetaPrestamo(p),
      _TarjetaAportes(resumen),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, restricciones) => restricciones.maxWidth >= 760
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Column(children: izquierda)),
                  Expanded(child: Column(children: derecha)),
                ],
              )
            : Column(children: [...izquierda, ...derecha]),
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.titulo, required this.hijos, this.accion, this.alAccion});

  final String titulo;
  final List<Widget> hijos;
  final String? accion;
  final VoidCallback? alAccion;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.all(8),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(titulo, style: Theme.of(context).textTheme.titleMedium)),
              if (accion != null)
                TextButton(onPressed: alAccion, child: Text(accion!))
              else
                const SizedBox(height: 40),
            ],
          ),
          const SizedBox(height: 8),
          ...hijos,
        ],
      ),
    ),
  );
}

/// Nombre a la izquierda y monto a la derecha.
class _Linea extends StatelessWidget {
  const _Linea(this.texto, this.monto, {this.clave, this.estilo});

  final String texto;
  final String monto;
  final String? clave;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(child: Text(texto, style: estilo)),
        Text(monto, key: clave == null ? null : ValueKey<String>(clave!), style: estilo),
      ],
    ),
  );
}

String _conSigno(Dinero m) => m.esNegativo ? '−${(-m).formatear()}' : m.formatear();

class _TarjetaResultado extends StatelessWidget {
  const _TarjetaResultado(this.mes);

  final ResultadoMes mes;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final fuerte = tema.textTheme.titleMedium;
    final flujo = mes.flujoDeCaja;
    return _Tarjeta(
      titulo: 'Resultado del mes',
      hijos: [
        _Linea('Ingresos', mes.ingresos.formatear(), clave: 'negocio_ingresos'),
        _Linea('Gastos operativos', '−${mes.gastosOperativos.formatear()}'),
        _Linea('Interés y seguros del préstamo', '−${mes.interesYSeguros.formatear()}'),
        _Linea('Pago de capital', '−${mes.pagosCapital.formatear()}'),
        const Divider(height: 20),
        _Linea(
          'Flujo de caja',
          _conSigno(flujo),
          clave: 'negocio_flujo',
          estilo: fuerte?.copyWith(color: flujo.esNegativo ? tema.colorScheme.error : null),
        ),
        if (flujo.esNegativo)
          Text(
            'Hizo falta aportar ${(-flujo).formatear()} para cubrir el mes.',
            style: TextStyle(color: tema.colorScheme.error),
          ),
        _Linea(
          'Resultado real',
          _conSigno(mes.resultadoReal),
          clave: 'negocio_resultado',
          estilo: fuerte?.copyWith(
            color: mes.resultadoReal.esNegativo ? tema.colorScheme.error : tema.colorScheme.exito,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'El resultado real no resta el capital del préstamo: no es un costo, es deuda que baja.',
          style: tema.textTheme.bodySmall,
        ),
        if (mes.aportes.esPositivo || mes.retiros.esPositivo) ...[
          const Divider(height: 20),
          _Linea('Aportes del mes', mes.aportes.formatear()),
          _Linea('Retiros del mes', mes.retiros.formatear()),
        ],
      ],
    );
  }
}

class _TarjetaHistorial extends StatelessWidget {
  const _TarjetaHistorial(this.historial);

  final List<ResultadoMes> historial;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    Widget marca(String texto, IconData icono, Color color) => Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Tooltip(
        message: texto,
        child: Icon(icono, size: 18, color: color, semanticLabel: texto),
      ),
    );
    return _Tarjeta(
      titulo: 'Últimos 12 meses',
      hijos: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Resultado real y flujo de caja. '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(Icons.check_circle, size: 14, color: tema.colorScheme.exito),
              ),
              const TextSpan(text: ' mes con ganancia · '),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Icon(Icons.volunteer_activism, size: 14, color: tema.colorScheme.primary),
              ),
              const TextSpan(text: ' mes con aporte.'),
            ],
          ),
          style: tema.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        for (final m in historial.reversed)
          Padding(
            key: ValueKey('historial_${m.periodo.iso}'),
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(width: 130, child: Text(m.periodo.nombre)),
                Expanded(
                  child: Text(
                    _conSigno(m.resultadoReal),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: m.resultadoReal.esNegativo ? tema.colorScheme.error : null,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    _conSigno(m.flujoDeCaja),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: m.flujoDeCaja.esNegativo ? tema.colorScheme.error : null,
                    ),
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (m.conGanancia)
                        marca('Mes con ganancia', Icons.check_circle, tema.colorScheme.exito),
                      if (m.conAporte)
                        marca('Mes con aporte', Icons.volunteer_activism, tema.colorScheme.primary),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SinPrestamo extends StatelessWidget {
  const _SinPrestamo();

  @override
  Widget build(BuildContext context) => _Tarjeta(
    titulo: 'Préstamo',
    accion: 'Registrar préstamo',
    alAccion: () => context.go(Rutas.prestamo),
    hijos: const [Text('No hay un préstamo registrado.')],
  );
}

class _TarjetaPrestamo extends ConsumerWidget {
  const _TarjetaPrestamo(this.prestamo);

  final PrestamoEnResumen prestamo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = Theme.of(context);
    final datos = prestamo.datos;
    final estado = datos.estado;
    final proxima = datos.proximaPorPagar;
    final cobertura = prestamo.cobertura;
    final cuenta =
        (ref.watch(todasLasCuentasProvider).value ?? <Cuenta>[])
            .where((c) => c.id == datos.prestamo.cuentaPagoId)
            .firstOrNull
            ?.nombre ??
        'la cuenta de pago';
    return _Tarjeta(
      titulo: datos.prestamo.nombre,
      accion: 'Ver préstamo',
      alAccion: () => context.go(Rutas.prestamo),
      hijos: [
        _Linea(
          'Saldo del préstamo',
          estado.saldoPendiente.formatear(),
          clave: 'negocio_saldo_prestamo',
          estilo: tema.textTheme.titleMedium,
        ),
        _Linea('Cuotas pagadas', '${estado.cuotasPagadas} de ${estado.cuotasTotales}'),
        _Linea('Intereses por pagar', estado.interesPorPagar.formatear()),
        const Divider(height: 20),
        if (proxima == null || cobertura == null)
          const Text('¡Préstamo pagado!')
        else ...[
          _Linea(
            'Próxima: cuota ${proxima.numero}, ${proxima.fechaVencimiento.corta}',
            proxima.total.formatear(),
            clave: 'negocio_proxima_cuota',
          ),
          _Linea('Saldo de $cuenta', prestamo.saldoCuenta.formatear()),
          if (cobertura.necesitaAporte) ...[
            _Linea(
              'Faltan para la cuota',
              cobertura.faltante.formatear(),
              clave: 'negocio_faltante',
              estilo: TextStyle(color: tema.colorScheme.error, fontWeight: FontWeight.w600),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonal(
                onPressed: () => abrirAporte(
                  context,
                  tipo: TipoMovimiento.aporte,
                  monto: cobertura.faltante,
                  cuentaNegocioId: datos.prestamo.cuentaPagoId,
                  nota: 'Para la cuota ${proxima.numero} de ${datos.prestamo.nombre}',
                ),
                child: const Text('Registrar aporte'),
              ),
            ),
          ] else
            Text(
              'La cuenta alcanza para la próxima cuota.',
              key: const Key('negocio_cuota_cubierta'),
              style: TextStyle(color: tema.colorScheme.exito),
            ),
        ],
      ],
    );
  }
}

class _TarjetaAportes extends ConsumerWidget {
  const _TarjetaAportes(this.resumen);

  final ResumenNegocio resumen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aportes = resumen.aportes;
    return _Tarjeta(
      titulo: 'Aportes acumulados',
      accion: 'Ver aportes',
      alAccion: () => context.go(Rutas.aportes),
      hijos: [
        for (final p in ref.watch(personasProvider).value ?? <Persona>[])
          _Linea(
            'Neto de ${p.nombre}',
            (aportes.porPersona[p.id]?.neto ?? Dinero.cero).formatear(),
            clave: 'negocio_neto_${p.id}',
          ),
        const Divider(height: 20),
        _Linea(
          'Entre los dos',
          aportes.neto.formatear(),
          clave: 'negocio_neto_total',
          estilo: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}
