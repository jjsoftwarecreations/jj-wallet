import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/enrutador.dart';
import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/colores.dart';
import '../../compartido/selector_periodo.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../core/tipos.dart';
import '../../datos/semillas.dart';
import '../../motores/presupuesto.dart';
import '../../motores/reportes.dart';
import '../../repositorios/repositorio_checklist.dart';
import '../../repositorios/repositorio_reportes.dart';
import '../cuentas/formulario_cuenta.dart';
import '../dashboard_negocio/panel_negocio.dart';
import '../perfiles/pantalla_perfiles.dart';
import '../presupuesto/pantalla_presupuesto.dart';

/// Resumen del mes del libro elegido arriba. Personal (Hito 11): disponible del presupuesto, gasto
/// por categoría y por medio de pago, avance de los pagos del mes, metas y costo de cada perfil.
/// Casa Mirador (Hito 15): resultado del negocio, préstamo, aportes e historial de 12 meses.
class PantallaResumen extends ConsumerStatefulWidget {
  const PantallaResumen({super.key});

  @override
  ConsumerState<PantallaResumen> createState() => _PantallaResumenState();
}

class _PantallaResumenState extends ConsumerState<PantallaResumen> {
  late Periodo _periodo = Fecha.desdeDateTime(ref.read(relojProvider)()).periodo;

  @override
  Widget build(BuildContext context) {
    final negocio = ref.watch(libroActivoProvider) == IdsSemilla.libroNegocio;
    return ListView(
      children: [
        EncabezadoPantalla(
          titulo: 'Resumen del mes',
          ayuda: negocio
              ? 'Casa Mirador. Flujo de caja = ingresos − gastos − capital del préstamo; '
                    'resultado real = ingresos − gastos. Aportes y retiros no son ingreso ni gasto.'
              : 'Libro Personal. Solo cuentan los gastos: transferencias, aportes, retiros y '
                    'ajustes no suman.',
        ),
        SelectorPeriodo(periodo: _periodo, alCambiar: (p) => setState(() => _periodo = p)),
        if (negocio)
          VistaAsync(ref.watch(resumenNegocioProvider(_periodo)), datos: PanelNegocio.new)
        else
          VistaAsync(ref.watch(resumenDelMesProvider(_periodo)), datos: _Paneles.new),
        const SizedBox(height: 16),
      ],
    );
  }
}

/// Dos columnas en una ventana ancha; una sola en una angosta.
class _Paneles extends StatelessWidget {
  const _Paneles(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) {
    final izquierda = [_TarjetaDisponible(resumen), _TarjetaCategorias(resumen)];
    final derecha = [
      _TarjetaMedios(resumen),
      _TarjetaPagos(resumen),
      _TarjetaMetas(resumen),
      _TarjetaPerfiles(resumen),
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
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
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
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: hijos),
          ),
        ],
      ),
    ),
  );
}

/// Barra de avance; [puntosBasicos] en 10000 = 100 %.
class _Barra extends StatelessWidget {
  const _Barra(this.puntosBasicos, {this.color, this.clave});

  final int puntosBasicos;
  final Color? color;
  final Key? clave;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: LinearProgressIndicator(
      key: clave,
      value: (puntosBasicos / 10000).clamp(0, 1),
      color: color,
      minHeight: 8,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

/// Una línea con nombre a la izquierda y monto a la derecha.
class _Linea extends StatelessWidget {
  const _Linea({required this.texto, required this.monto, this.icono, this.claveMonto});

  final String texto;
  final String monto;
  final IconData? icono;
  final Key? claveMonto;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (icono != null) ...[Icon(icono, size: 20), const SizedBox(width: 8)],
      Expanded(child: Text(texto, overflow: TextOverflow.ellipsis)),
      const SizedBox(width: 8),
      Text(monto, key: claveMonto, textAlign: TextAlign.right),
    ],
  );
}

Text _vacio(String texto) => Text(texto);

class _TarjetaDisponible extends StatelessWidget {
  const _TarjetaDisponible(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final r = resumen;
    final sinPresupuesto = r.presupuestos.isEmpty;
    final semaforo = semaforoDe(gastado: r.gastadoConTope, presupuesto: r.presupuestado);
    final color = colorSemaforo(semaforo, tema.colorScheme);
    final disponible = r.disponible;
    return _Tarjeta(
      titulo: 'Disponible del mes',
      accion: sinPresupuesto ? 'Poner presupuesto' : 'Ver presupuesto',
      alAccion: () => context.go(Rutas.presupuesto),
      hijos: [
        if (sinPresupuesto)
          _vacio('No hay presupuesto para este mes.')
        else ...[
          Text(
            disponible.esNegativo ? 'Te pasaste por' : 'Te quedan',
            style: tema.textTheme.bodySmall,
          ),
          Text(
            disponible.abs.formatear(),
            key: const Key('resumen_disponible'),
            style: tema.textTheme.headlineMedium?.copyWith(color: color),
          ),
          Text(
            '${r.gastadoConTope.formatear()} gastados de '
            '${r.presupuestado.formatear()} presupuestados',
          ),
          _Barra(
            participacion(r.gastadoConTope, r.presupuestado),
            color: color,
            clave: const Key('resumen_barra_disponible'),
          ),
        ],
        const Divider(height: 24),
        _Linea(
          texto: 'Gasto total del mes',
          monto: r.gastoTotal.formatear(),
          claveMonto: const Key('resumen_gasto_total'),
        ),
        if (!sinPresupuesto && r.gastoSinTope.esPositivo)
          Text(
            'Incluye ${r.gastoSinTope.formatear()} en categorías sin presupuesto.',
            style: tema.textTheme.bodySmall,
          ),
      ],
    );
  }
}

class _TarjetaCategorias extends StatelessWidget {
  const _TarjetaCategorias(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final gastado = {for (final c in resumen.porCategoria) c.id: c.monto};
    final topes = {for (final e in resumen.presupuestos) e.categoriaId: e};
    // Primero lo gastado (de mayor a menor); al final, los topes aún sin gasto.
    final ids = [...gastado.keys, ...topes.keys.where((id) => !gastado.containsKey(id))];
    final maximo = resumen.porCategoria.firstOrNull?.monto ?? Dinero.cero;
    return _Tarjeta(
      titulo: 'Gasto por categoría',
      hijos: [
        if (ids.isEmpty) _vacio('Sin gastos este mes.'),
        for (final id in ids)
          if (topes[id] case final tope?) ...[
            _Linea(
              icono: iconoDeCategoria(resumen.categorias[id]?.icono),
              texto: resumen.categorias[id]?.nombre ?? 'Sin categoría',
              monto: '${tope.gastado.formatear()} de ${tope.presupuesto.formatear()}',
              claveMonto: ValueKey('resumen_categoria_$id'),
            ),
            _Barra(tope.puntosBasicos, color: colorSemaforo(tope.semaforo, esquema)),
          ] else ...[
            _Linea(
              icono: iconoDeCategoria(resumen.categorias[id]?.icono),
              texto: resumen.categorias[id]?.nombre ?? 'Sin categoría',
              monto: gastado[id]!.formatear(),
              claveMonto: ValueKey('resumen_categoria_$id'),
            ),
            _Barra(participacion(gastado[id]!, maximo), color: esquema.primary),
          ],
      ],
    );
  }
}

class _TarjetaMedios extends StatelessWidget {
  const _TarjetaMedios(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) => _Tarjeta(
    titulo: 'Por medio de pago',
    hijos: [
      if (resumen.porMedio.isEmpty) _vacio('Sin gastos este mes.'),
      for (final (:id, :monto) in resumen.porMedio) ...[
        _Linea(
          icono: iconosTipoCuenta[resumen.cuentas[id]?.tipo] ?? Icons.account_balance_outlined,
          texto:
              '${resumen.cuentas[id]?.nombre ?? 'Cuenta borrada'} · '
              '${participacion(monto, resumen.gastoTotal) ~/ 100} %',
          monto: monto.formatear(),
          claveMonto: ValueKey('resumen_medio_$id'),
        ),
        _Barra(participacion(monto, resumen.gastoTotal)),
      ],
    ],
  );
}

class _TarjetaPagos extends StatelessWidget {
  const _TarjetaPagos(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) {
    final pendientes = [
      for (final i in resumen.checklist)
        if (i.estado == EstadoOcurrencia.pendiente) i.pago.nombre,
    ];
    final total = resumen.porPagarEnTotal;
    return _Tarjeta(
      titulo: 'Pagos del mes',
      accion: 'Ver pagos',
      alAccion: () => context.go(Rutas.checklist),
      hijos: [
        if (resumen.checklist.isEmpty)
          _vacio('No tienes pagos recurrentes en este mes.')
        else ...[
          Text('${resumen.pagados} de $total pagados', key: const Key('resumen_checklist')),
          _Barra(
            total == 0 ? 10000 : resumen.pagados * 10000 ~/ total,
            color: Theme.of(context).colorScheme.exito,
          ),
          if (pendientes.isNotEmpty) Text('Por pagar: ${pendientes.join(' · ')}'),
        ],
      ],
    );
  }
}

class _TarjetaMetas extends StatelessWidget {
  const _TarjetaMetas(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) => _Tarjeta(
    titulo: 'Metas de ahorro',
    accion: 'Ver metas',
    alAccion: () => context.go(Rutas.metas),
    hijos: [
      if (resumen.metas.isEmpty) _vacio('No tienes metas de ahorro.'),
      for (final (:meta, :saldo) in resumen.metas) ...[
        _Linea(
          icono: Icons.flag_outlined,
          texto: meta.nombre,
          monto: meta.objetivo == null
              ? saldo.formatear()
              : '${saldo.formatear()} de ${meta.objetivo!.formatear()}',
          claveMonto: ValueKey('resumen_meta_${meta.id}'),
        ),
        if (avanceMeta(saldo, meta.objetivo) case final avance?)
          _Barra(avance, color: avance >= 10000 ? Theme.of(context).colorScheme.exito : null)
        else
          const SizedBox(height: 8),
      ],
      if (resumen.metas.isNotEmpty)
        Text('Saldos de hoy.', style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _TarjetaPerfiles extends StatelessWidget {
  const _TarjetaPerfiles(this.resumen);

  final ResumenMes resumen;

  @override
  Widget build(BuildContext context) => _Tarjeta(
    titulo: 'Costo de cada perfil',
    accion: 'Ver perfiles',
    alAccion: () => context.go(Rutas.perfiles),
    hijos: [
      if (resumen.perfiles.isEmpty) _vacio('No tienes perfiles.'),
      for (final (:perfil, :costo) in resumen.perfiles)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _Linea(
            icono: iconosTipoPerfil[perfil.tipo],
            texto: perfil.nombre,
            monto: costo.formatear(),
            claveMonto: ValueKey('resumen_perfil_${perfil.id}'),
          ),
        ),
    ],
  );
}
