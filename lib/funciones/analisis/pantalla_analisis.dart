import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../compartido/administracion_ui.dart';
import '../../compartido/paleta_graficos.dart';
import '../../compartido/seguridad_ui.dart';
import '../../core/dinero.dart';
import '../../core/fechas.dart';
import '../../motores/analisis.dart';
import '../../repositorios/repositorio_reportes.dart';
import 'filtros_analisis.dart';
import 'graficos_analisis.dart';

/// Tablero de análisis (Hito 18): la parte detallada, estilo Power BI. Arriba los filtros (libro y
/// fechas); luego las cifras clave comparadas con el periodo anterior y los gráficos. Tocar una
/// categoría o una cuenta filtra todo el tablero por ella.
class PantallaAnalisis extends ConsumerStatefulWidget {
  const PantallaAnalisis({super.key});

  @override
  ConsumerState<PantallaAnalisis> createState() => _PantallaAnalisisState();
}

class _PantallaAnalisisState extends ConsumerState<PantallaAnalisis> {
  /// El último tablero cargado: al cambiar un filtro se sigue viendo mientras llega el nuevo, para
  /// que los gráficos no parpadeen.
  TableroAnalisis? _ultimo;

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(filtroAnalisisProvider);
    final hoy = Fecha.desdeDateTime(ref.watch(relojProvider)());
    final valor = ref.watch(tableroProvider(estado.filtro(hoy)));
    if (valor case AsyncData(:final value)) {
      _ultimo = value;
    }
    final tablero = _ultimo;
    // La barra de filtros queda fija arriba al desplazarse: al tocar una categoría abajo, se ve
    // enseguida el filtro que quedó puesto y cómo quitarlo.
    return CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(
          child: EncabezadoPantalla(
            titulo: 'Análisis',
            ayuda:
                'Tus números en gráficos. Elige el libro y las fechas; toca una categoría o una '
                'cuenta para ver solo eso. Pasa el mouse sobre un gráfico para ver el detalle.',
          ),
        ),
        PinnedHeaderSliver(
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BarraFiltros(tablero: tablero),
                SizedBox(
                  height: 4,
                  child: valor.isLoading && tablero != null
                      ? const LinearProgressIndicator()
                      : null,
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: switch ((valor, tablero)) {
            (AsyncError(:final error), _) => Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text(mensajeDeError(error))),
            ),
            (_, null) => const Padding(
              padding: EdgeInsets.all(48),
              child: Center(child: CircularProgressIndicator()),
            ),
            (_, final t?) => _Tablero(t),
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _Tablero extends ConsumerWidget {
  const _Tablero(this.tablero);

  final TableroAnalisis tablero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final control = ref.read(filtroAnalisisProvider.notifier);
    final filtro = tablero.filtro;
    final a = tablero.actual;
    final sinMovimientos = a.ingresos.esCero && a.gastos.esCero && a.capital.esCero;
    if (sinMovimientos) {
      return _Vacio(
        filtrado: filtro.categoriaId != null || filtro.cuentaId != null,
        alQuitarFiltros: () => control
          ..quitarCategoria()
          ..quitarCuenta(),
      );
    }
    final nombresCategorias = {for (final c in tablero.categorias.values) c.id: c.nombre};
    final nombresCuentas = {for (final c in tablero.cuentas.values) c.id: c.nombre};
    final nombresPerfiles = {for (final p in tablero.perfiles.values) p.id: p.nombre};
    final porDia = a.agrupacion == Agrupacion.dia;
    // Con una categoría de gasto elegida, ingresos y balance no dicen nada: solo se ve el gasto.
    final soloGasto = filtro.categoriaId != null;

    final dona = TarjetaGrafico(
      key: const Key('grafico_categorias'),
      titulo: '¿En qué se fue el dinero?',
      subtitulo: 'Gasto por categoría. Toca una para ver solo esa.',
      grafico: GraficoCategorias(
        porCategoria: a.porCategoria,
        colores: tablero.colores,
        nombres: nombresCategorias,
        seleccionada: filtro.categoriaId,
        alElegir: control.categoria,
      ),
    );
    final barras = TarjetaGrafico(
      key: const Key('grafico_ingresos_gastos'),
      titulo: '${soloGasto ? 'Gastos' : 'Ingresos y gastos'} por ${porDia ? 'día' : 'mes'}',
      subtitulo: 'Pasa el mouse sobre una columna para ver las cifras.',
      grafico: GraficoIngresosGastos(a, soloGastos: soloGasto),
      tabla: () => TablaSerie(a, soloGastos: soloGasto),
    );
    final balance = TarjetaGrafico(
      key: const Key('grafico_balance'),
      titulo: 'Balance acumulado',
      subtitulo:
          'Ingresos − gastos sumados desde el inicio del periodo. Bajo la línea punteada, '
          'gastaste más de lo que entró.',
      grafico: GraficoBalance(a),
      tabla: () => TablaSerie(a),
    );
    final medios = TarjetaGrafico(
      key: const Key('grafico_medios'),
      titulo: 'Gasto por medio de pago',
      subtitulo: 'Con qué cuenta o tarjeta se pagó. Toca una para ver solo esa.',
      grafico: BarrasHorizontales(
        filas: a.porMedio,
        nombres: nombresCuentas,
        seleccionada: filtro.cuentaId,
        alTocar: control.cuenta,
      ),
    );
    final perfiles = a.porPerfil.isEmpty
        ? null
        : TarjetaGrafico(
            key: const Key('grafico_perfiles'),
            titulo: 'Gasto por perfil',
            subtitulo: 'Lo que se gastó en cada perfil (mascotas, personas, la casa…).',
            grafico: BarrasHorizontales(filas: a.porPerfil, nombres: nombresPerfiles),
          );
    final mayores = TarjetaGrafico(
      key: const Key('tabla_mayores_gastos'),
      titulo: 'Los gastos más grandes',
      subtitulo: 'Los ${a.mayoresGastos.length} gastos de mayor monto del periodo.',
      grafico: _TablaMayores(tablero),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Kpis(tablero),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, restricciones) {
              if (restricciones.maxWidth < 980) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [dona, barras, if (!soloGasto) balance, medios, ?perfiles, mayores],
                );
              }
              // Dos columnas independientes: cada tarjeta sube hasta la anterior de su columna, sin
              // huecos cuando una es más alta que su vecina.
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [barras, if (!soloGasto) balance, mayores],
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [dona, medios, ?perfiles],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Las cifras clave del periodo, cada una con su cambio frente al periodo anterior.
class _Kpis extends StatelessWidget {
  const _Kpis(this.tablero);

  final TableroAnalisis tablero;

  @override
  Widget build(BuildContext context) {
    final a = tablero.actual;
    final b = tablero.anterior;
    final esquema = Theme.of(context).colorScheme;
    final negocio = tablero.filtro.libros.incluyeNegocio;
    final soloNegocio = tablero.filtro.libros == LibrosAnalisis.negocio;
    final soloGasto = tablero.filtro.categoriaId != null;
    final tasa = a.tasaAhorro;
    final tasaAnterior = b.tasaAhorro;
    Color? signo(Dinero d) => d.esNegativo ? esquema.error : null;
    final tarjetas = [
      if (!soloGasto)
        TarjetaKpi(
          titulo: 'Ingresos',
          valor: a.ingresos.formatear(),
          ayuda: 'Todo lo que entró en el periodo (sueldo, reservas…).',
          cambio: Cambio(variacion(a.ingresos, b.ingresos)),
        ),
      TarjetaKpi(
        titulo: 'Gastos',
        valor: a.gastos.formatear(),
        ayuda: 'Todo lo que se gastó. Transferencias, aportes y pagos de tarjeta no cuentan.',
        cambio: Cambio(variacion(a.gastos, b.gastos), subirEsBueno: false),
      ),
      if (!soloGasto) ...[
        TarjetaKpi(
          titulo: negocio ? 'Resultado' : 'Balance',
          valor: a.balance.formatear(),
          colorValor: signo(a.balance),
          ayuda: 'Lo que quedó: ingresos menos gastos. Negativo = se gastó más de lo que entró.',
          cambio: Cambio(variacion(a.balance, b.balance)),
        ),
        TarjetaKpi(
          titulo: soloNegocio ? 'Margen' : 'Tasa de ahorro',
          valor: tasa == null ? '—' : porcentaje(tasa),
          colorValor: tasa != null && tasa < 0 ? esquema.error : null,
          ayuda: soloNegocio
              ? 'Qué parte de las reservas quedó como resultado (ingresos − gastos). Sin ingresos '
                    'no se puede calcular.'
              : 'Qué parte de los ingresos no se gastó. Sin ingresos no se puede calcular.',
          cambio: Cambio(
            tasa == null || tasaAnterior == null ? null : tasa - tasaAnterior,
            enPuntos: true,
          ),
        ),
      ],
      TarjetaKpi(
        titulo: 'Gasto por día',
        valor: a.gastoDiario.formatear(),
        ayuda:
            'Gasto promedio por día: los gastos del periodo divididos entre sus ${a.rango.dias} días.',
        cambio: Cambio(variacion(a.gastoDiario, b.gastoDiario), subirEsBueno: false),
      ),
      if (negocio && !soloGasto) ...[
        TarjetaKpi(
          titulo: 'Capital del préstamo',
          valor: a.capital.formatear(),
          ayuda: 'Pagos de capital del préstamo: salen de la caja pero no son gasto.',
          cambio: Cambio(variacion(a.capital, b.capital), subirEsBueno: null),
        ),
        TarjetaKpi(
          titulo: 'Flujo de caja',
          valor: a.flujoDeCaja.formatear(),
          colorValor: signo(a.flujoDeCaja),
          ayuda: 'Ingresos − gastos − capital del préstamo: el efectivo que se generó o faltó.',
          cambio: Cambio(variacion(a.flujoDeCaja, b.flujoDeCaja)),
        ),
      ],
    ];
    // Filas parejas que llenan el ancho: 7 cifras en una ventana para 6 quedan 4 + 3.
    return LayoutBuilder(
      builder: (context, restricciones) {
        final caben = math.max(1, restricciones.maxWidth ~/ 190);
        final filas = (tarjetas.length / caben).ceil();
        final porFila = (tarjetas.length / filas).ceil();
        final ancho = restricciones.maxWidth / porFila;
        return Wrap(
          children: [for (final t in tarjetas) SizedBox(width: ancho, child: t)],
        );
      },
    );
  }
}

class _TablaMayores extends StatelessWidget {
  const _TablaMayores(this.tablero);

  final TableroAnalisis tablero;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final gastos = tablero.actual.mayoresGastos;
    if (gastos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Text('No hay gastos en este periodo.', textAlign: TextAlign.center),
      );
    }
    final negrita = tema.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700);
    Widget celda(String texto, {TextStyle? estilo, bool derecha = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 6),
      child: Text(
        texto,
        overflow: TextOverflow.ellipsis,
        textAlign: derecha ? TextAlign.right : TextAlign.left,
        style: estilo ?? tema.textTheme.bodySmall,
      ),
    );
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1.4),
        3: FlexColumnWidth(1.4),
        4: IntrinsicColumnWidth(),
      },
      border: TableBorder(horizontalInside: BorderSide(color: PaletaGraficos.de(context).rejilla)),
      children: [
        TableRow(
          children: [
            celda('Fecha', estilo: negrita),
            celda('Nota', estilo: negrita),
            celda('Categoría', estilo: negrita),
            celda('Pagado con', estilo: negrita),
            celda('Monto', estilo: negrita, derecha: true),
          ],
        ),
        for (final m in gastos)
          TableRow(
            children: [
              celda(m.fecha.corta),
              celda(m.nota ?? '—'),
              celda(tablero.categorias[m.categoriaId]?.nombre ?? '—'),
              celda(tablero.cuentas[m.cuentaOrigenId]?.nombre ?? '—'),
              celda(m.monto.formatear(), derecha: true),
            ],
          ),
      ],
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio({required this.filtrado, required this.alQuitarFiltros});

  final bool filtrado;
  final VoidCallback alQuitarFiltros;

  @override
  Widget build(BuildContext context) => Card(
    key: const Key('analisis_vacio'),
    margin: const EdgeInsets.fromLTRB(24, 8, 24, 16),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.insights, size: 40, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(
            filtrado
                ? 'No hay movimientos con este filtro en estas fechas.'
                : 'No hay ingresos ni gastos en estas fechas.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'Prueba con otro periodo (por ejemplo «Últimos 12 meses») u otro libro.',
            textAlign: TextAlign.center,
          ),
          if (filtrado) ...[
            const SizedBox(height: 12),
            FilledButton(onPressed: alQuitarFiltros, child: const Text('Quitar los filtros')),
          ],
        ],
      ),
    ),
  );
}
