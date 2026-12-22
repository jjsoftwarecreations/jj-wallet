import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../app/tema.dart';
import '../../compartido/colores.dart';
import '../../compartido/hacker.dart';
import '../../compartido/paleta_graficos.dart';
import '../../core/dinero.dart';
import '../../motores/analisis.dart';
import '../../motores/reportes.dart';

const _mesesCortos = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// Nombre de un punto de la serie: `14/09/2026` por día o `sep 2026` por mes.
String etiquetaPunto(PuntoSerie p, Agrupacion a) =>
    a == Agrupacion.dia ? p.desde.corta : '${_mesesCortos[p.desde.mes - 1]} ${p.desde.anio}';

/// Etiqueta corta del eje horizontal: el día del mes o el mes.
String _etiquetaEje(PuntoSerie p, Agrupacion a) => a == Agrupacion.dia
    ? '${p.desde.dia}/${p.desde.mes}'
    : (p.desde.mes == 1
          ? '${_mesesCortos[0]} ${p.desde.anio % 100}'
          : _mesesCortos[p.desde.mes - 1]);

/// Intervalo «redondo» (1, 2 o 5 × 10ⁿ centavos) para unas 4 líneas de rejilla.
double intervaloRedondo(double maximo) {
  if (maximo <= 0) {
    return 100;
  }
  final crudo = maximo / 4;
  final potencia = math.pow(10, (math.log(crudo) / math.ln10).floor()).toDouble();
  final base = crudo / potencia;
  final paso = base <= 1 ? 1 : (base <= 2 ? 2 : (base <= 5 ? 5 : 10));
  return paso * potencia;
}

double _redondearArriba(double valor, double intervalo) =>
    valor <= 0 ? 0 : (valor / intervalo).ceil() * intervalo;

double _redondearAbajo(double valor, double intervalo) =>
    valor >= 0 ? 0 : (valor / intervalo).floor() * intervalo;

TextStyle? _estiloEje(BuildContext context) =>
    Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: PaletaGraficos.de(context).tintaSecundaria);

/// Una tarjeta del tablero con título, explicación y, si hay tabla, un botón para verla en lugar
/// del gráfico (los números exactos, y una vista que no depende del color).
class TarjetaGrafico extends StatefulWidget {
  const TarjetaGrafico({
    required this.titulo,
    required this.grafico,
    this.subtitulo,
    this.tabla,
    super.key,
  });

  final String titulo;
  final String? subtitulo;
  final Widget grafico;
  final Widget Function()? tabla;

  @override
  State<TarjetaGrafico> createState() => _TarjetaGraficoState();
}

class _TarjetaGraficoState extends State<TarjetaGrafico> {
  bool _enTabla = false;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.titulo, style: tema.textTheme.titleMedium),
                      if (widget.subtitulo != null)
                        Text(
                          widget.subtitulo!,
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: tema.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.tabla != null)
                  IconButton(
                    tooltip: _enTabla ? 'Ver gráfico' : 'Ver como tabla',
                    icon: Icon(_enTabla ? Icons.bar_chart : Icons.table_rows_outlined),
                    onPressed: () => setState(() => _enTabla = !_enTabla),
                  )
                else
                  const SizedBox(height: 40),
              ],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _enTabla ? widget.tabla!() : widget.grafico,
            ),
          ],
        ),
      ),
    );
  }
}

/// Cambio frente al periodo anterior: en puntos básicos del valor (variación) o en puntos
/// porcentuales (para la tasa de ahorro). `null` si no hay contra qué comparar.
final class Cambio {
  const Cambio(this.puntosBasicos, {this.subirEsBueno = true, this.enPuntos = false});

  final int? puntosBasicos;

  /// En gastos, subir es malo; en ingresos, bueno. `null`: ni bueno ni malo (capital).
  final bool? subirEsBueno;
  final bool enPuntos;
}

/// Una cifra grande con su cambio frente al periodo anterior (flecha + texto, no solo color).
class TarjetaKpi extends StatelessWidget {
  const TarjetaKpi({
    required this.titulo,
    required this.valor,
    required this.ayuda,
    this.cambio,
    this.colorValor,
    super.key,
  });

  final String titulo;
  final String valor;
  final String ayuda;
  final Cambio? cambio;
  final Color? colorValor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    return Tooltip(
      message: ayuda,
      child: Card(
        margin: const EdgeInsets.all(6),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodyMedium?.copyWith(color: esquema.onSurfaceVariant),
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: CifraDescifrada(
                  valor,
                  claveTexto: ValueKey('kpi_$titulo'),
                  style: tema.textTheme.headlineSmall?.copyWith(
                    color: colorValor,
                    fontWeight: FontWeight.w700,
                    shadows: brillo(colorValor ?? TemaKali.azul),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              if (cambio != null) _TextoCambio(cambio!),
            ],
          ),
        ),
      ),
    );
  }
}

class _TextoCambio extends StatelessWidget {
  const _TextoCambio(this.cambio);

  final Cambio cambio;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final pb = cambio.puntosBasicos;
    final estilo = tema.textTheme.bodySmall;
    if (pb == null) {
      return Text(
        'Sin dato anterior',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: estilo?.copyWith(color: esquema.onSurfaceVariant),
      );
    }
    final sube = pb > 0;
    final bueno = cambio.subirEsBueno == null || pb == 0 ? null : sube == cambio.subirEsBueno;
    final color = switch (bueno) {
      true => esquema.exito,
      false => esquema.error,
      null => esquema.onSurfaceVariant,
    };
    final texto = cambio.enPuntos ? porcentaje(pb).replaceFirst(' %', ' pts') : porcentaje(pb);
    return Row(
      children: [
        Icon(
          pb == 0 ? Icons.remove : (sube ? Icons.arrow_upward : Icons.arrow_downward),
          size: 16,
          color: color,
        ),
        const SizedBox(width: 2),
        Flexible(
          child: Text(
            '${pb > 0 ? '+' : ''}$texto vs. anterior',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: estilo?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Una porción de la dona o una fila de su leyenda.
typedef Porcion = ({String? id, String nombre, Dinero monto, Color color});

/// Dona del gasto por categoría: hasta 6 colores estables y «Otras». Al pasar el mouse, el centro
/// dice qué porción es; al tocarla, se filtra el tablero por esa categoría. La leyenda es una tabla
/// con todas las categorías (monto y porcentaje) y también filtra.
class GraficoCategorias extends StatefulWidget {
  const GraficoCategorias({
    required this.porCategoria,
    required this.colores,
    required this.nombres,
    required this.alElegir,
    this.seleccionada,
    super.key,
  });

  final List<MontoPor> porCategoria;
  final Map<String, int> colores;
  final Map<String, String> nombres;
  final void Function(String categoriaId) alElegir;
  final String? seleccionada;

  @override
  State<GraficoCategorias> createState() => _GraficoCategoriasState();
}

class _GraficoCategoriasState extends State<GraficoCategorias> {
  int? _encima;
  bool _todas = false;

  static const _filasVisibles = 10;

  @override
  Widget build(BuildContext context) {
    final paleta = PaletaGraficos.de(context);
    final tema = Theme.of(context);
    final total = Dinero.suma(widget.porCategoria.map((c) => c.monto));
    if (!total.esPositivo) {
      return const _SinDatos('No hay gastos en este periodo.');
    }
    final (:conColor, :otras) = porcionesDona(widget.porCategoria, widget.colores);
    final porciones = <Porcion>[
      for (final c in conColor)
        (
          id: c.id,
          nombre: widget.nombres[c.id] ?? '—',
          monto: c.monto,
          color: paleta.categoria(widget.colores[c.id]!),
        ),
      if (otras.esPositivo) (id: null, nombre: 'Otras', monto: otras, color: paleta.otras),
    ];
    final encima = _encima != null && _encima! < porciones.length ? porciones[_encima!] : null;
    final dona = AnilloGiratorio(
      child: SizedBox(
        width: 220,
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            EntradaAnimada(
              builder: (context, avance) => PieChart(
                duration: avance < 1 ? Duration.zero : duracionGrafico(context),
                curve: Curves.easeOutCubic,
                PieChartData(
                  startDegreeOffset: -90 - 140 * (1 - avance),
                  sectionsSpace: 2,
                  centerSpaceRadius: 66,
                  sections: [
                    for (final (i, p) in porciones.indexed)
                      PieChartSectionData(
                        value: p.monto.centavos.toDouble(),
                        color: p.color,
                        radius: (i == _encima ? 40 : 34) * (0.4 + 0.6 * avance),
                        showTitle: false,
                      ),
                  ],
                  pieTouchData: PieTouchData(
                    mouseCursorResolver: (_, respuesta) =>
                        (respuesta?.touchedSection?.touchedSectionIndex ?? -1) >= 0
                        ? SystemMouseCursors.click
                        : MouseCursor.defer,
                    touchCallback: (evento, respuesta) {
                      final i = respuesta?.touchedSection?.touchedSectionIndex ?? -1;
                      final nuevo = evento.isInterestedForInteractions && i >= 0 ? i : null;
                      if (nuevo != _encima) {
                        setState(() => _encima = nuevo);
                      }
                      if (evento is FlTapUpEvent && i >= 0 && porciones[i].id != null) {
                        widget.alElegir(porciones[i].id!);
                      }
                    },
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 120,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    encima?.nombre ?? 'Total gastado',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: tema.textTheme.bodySmall,
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      (encima?.monto ?? total).formatear(),
                      style: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (encima != null)
                    Text(
                      porcentaje(participacion(encima.monto, total)),
                      style: tema.textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final filas = _todas ? widget.porCategoria : widget.porCategoria.take(_filasVisibles).toList();
    final leyenda = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in filas)
          _FilaLeyenda(
            key: ValueKey('leyenda_${c.id}'),
            color: widget.colores.containsKey(c.id)
                ? paleta.categoria(widget.colores[c.id]!)
                : paleta.otras,
            nombre: widget.nombres[c.id] ?? '—',
            monto: c.monto,
            parte: participacion(c.monto, total),
            elegida: widget.seleccionada == c.id,
            alTocar: () => widget.alElegir(c.id),
          ),
        if (widget.porCategoria.length > _filasVisibles)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => setState(() => _todas = !_todas),
              child: Text(
                _todas ? 'Ver menos' : 'Ver las ${widget.porCategoria.length} categorías',
              ),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, restricciones) => restricciones.maxWidth >= 520
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dona,
                const SizedBox(width: 16),
                Expanded(child: leyenda),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: dona),
                const SizedBox(height: 12),
                leyenda,
              ],
            ),
    );
  }
}

/// Dona pequeña con su leyenda (el Inicio, Hito 20): las categorías con color propio y «Otras».
class DonaCompacta extends StatelessWidget {
  const DonaCompacta({
    required this.porCategoria,
    required this.colores,
    required this.nombres,
    super.key,
  });

  final List<MontoPor> porCategoria;
  final Map<String, int> colores;
  final Map<String, String> nombres;

  @override
  Widget build(BuildContext context) {
    final paleta = PaletaGraficos.de(context);
    final tema = Theme.of(context);
    final total = Dinero.suma(porCategoria.map((c) => c.monto));
    if (!total.esPositivo) {
      return const _SinDatos('No hay gastos en este periodo.');
    }
    final (:conColor, :otras) = porcionesDona(porCategoria, colores);
    final porciones = <Porcion>[
      for (final c in conColor)
        (
          id: c.id,
          nombre: nombres[c.id] ?? '—',
          monto: c.monto,
          color: paleta.categoria(colores[c.id]!),
        ),
      if (otras.esPositivo) (id: null, nombre: 'Otras', monto: otras, color: paleta.otras),
    ];
    return Row(
      children: [
        AnilloGiratorio(
          child: SizedBox.square(
            dimension: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                EntradaAnimada(
                  builder: (context, avance) => PieChart(
                    duration: avance < 1 ? Duration.zero : duracionGrafico(context),
                    curve: Curves.easeOutCubic,
                    PieChartData(
                      startDegreeOffset: -90 - 140 * (1 - avance),
                      sectionsSpace: 2,
                      centerSpaceRadius: 36,
                      pieTouchData: PieTouchData(enabled: false),
                      sections: [
                        for (final p in porciones)
                          PieChartSectionData(
                            value: p.monto.centavos.toDouble(),
                            color: p.color,
                            radius: 20 * (0.4 + 0.6 * avance),
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      montoCorto(total.centavos.toDouble()),
                      style: tema.textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final p in porciones)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Container(width: 9, height: 9, color: p.color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          p.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tema.textTheme.bodySmall,
                        ),
                      ),
                      Text(
                        porcentaje(participacion(p.monto, total)),
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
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

class _FilaLeyenda extends StatelessWidget {
  const _FilaLeyenda({
    required this.color,
    required this.nombre,
    required this.monto,
    required this.parte,
    required this.elegida,
    required this.alTocar,
    super.key,
  });

  final Color color;
  final String nombre;
  final Dinero monto;
  final int parte;
  final bool elegida;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estilo = elegida
        ? tema.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)
        : tema.textTheme.bodyMedium;
    return InkWell(
      onTap: alTocar,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(nombre, style: estilo, overflow: TextOverflow.ellipsis),
            ),
            if (elegida) const Icon(Icons.filter_alt, size: 16),
            const SizedBox(width: 8),
            Text(monto.formatear(), style: estilo),
            SizedBox(
              width: 64,
              child: Text(
                porcentaje(parte),
                textAlign: TextAlign.right,
                style: tema.textTheme.bodySmall?.copyWith(color: tema.colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Leyenda de un gráfico con varias series: cuadro de color + nombre (la identidad nunca va solo
/// en el color).
class LeyendaSeries extends StatelessWidget {
  const LeyendaSeries(this.series, {super.key});

  final List<(String, Color)> series;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    children: [
      for (final (nombre, color) in series)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
            ),
            const SizedBox(width: 6),
            Text(nombre, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
    ],
  );
}

/// Columnas agrupadas de ingresos y gastos por día o por mes, con un solo eje.
class GraficoIngresosGastos extends StatelessWidget {
  const GraficoIngresosGastos(this.analisis, {this.soloGastos = false, this.alto = 260, super.key});

  final Analisis analisis;

  /// Con una categoría de gasto elegida, solo las columnas de gasto.
  final bool soloGastos;

  /// Alto del gráfico (más bajo en el Inicio).
  final double alto;

  @override
  Widget build(BuildContext context) {
    final paleta = PaletaGraficos.de(context);
    final esquema = Theme.of(context).colorScheme;
    final serie = analisis.serie;
    final agrupacion = analisis.agrupacion;
    final mayor = serie.fold<int>(
      0,
      (m, p) => math.max(m, math.max(p.ingresos.centavos, p.gastos.centavos)),
    );
    final intervalo = intervaloRedondo(mayor.toDouble());
    final techo = math.max(_redondearArriba(mayor.toDouble(), intervalo), intervalo);
    final estiloEje = _estiloEje(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LeyendaSeries([if (!soloGastos) ('Ingresos', paleta.ingresos), ('Gastos', paleta.gastos)]),
        const SizedBox(height: 12),
        SizedBox(
          height: alto,
          child: LayoutBuilder(
            builder: (context, restricciones) {
              final anchoGrupo = (restricciones.maxWidth - 60) / math.max(serie.length, 1);
              final ancho = (anchoGrupo * 0.34).clamp(2.0, 22.0);
              final radio = Radius.circular(math.min(4, ancho / 2));
              // Unas 8 etiquetas en el eje, sin encimarse.
              final paso = math.max(1, (serie.length / 8).ceil());
              BarChartRodData barra(Dinero monto, Color color, double avance) => BarChartRodData(
                toY: monto.centavos.toDouble() * avance,
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [color.withValues(alpha: 0.55), color],
                ),
                width: ancho,
                borderRadius: BorderRadius.vertical(top: radio),
                backDrawRodData: BackgroundBarChartRodData(toY: techo),
              );
              return EntradaAnimada(
                builder: (context, avance) => Stack(
                  children: [
                    BarChart(
                      duration: avance < 1 ? Duration.zero : duracionGrafico(context),
                      curve: Curves.easeOutCubic,
                      BarChartData(
                        maxY: techo,
                        alignment: BarChartAlignment.spaceAround,
                        barGroups: [
                          for (final (i, p) in serie.indexed)
                            BarChartGroupData(
                              x: i,
                              barsSpace: 2,
                              barRods: [
                                if (!soloGastos) barra(p.ingresos, paleta.ingresos, avance),
                                barra(p.gastos, paleta.gastos, avance),
                              ],
                            ),
                        ],
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          horizontalInterval: intervalo,
                          getDrawingHorizontalLine: (_) =>
                              FlLine(color: paleta.rejilla, strokeWidth: 1),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 56,
                              interval: intervalo,
                              getTitlesWidget: (valor, meta) => SideTitleWidget(
                                meta: meta,
                                child: Text(montoCorto(valor), style: estiloEje),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 24,
                              getTitlesWidget: (valor, meta) {
                                final i = valor.toInt();
                                if (i < 0 || i >= serie.length || i % paso != 0) {
                                  return const SizedBox.shrink();
                                }
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(_etiquetaEje(serie[i], agrupacion), style: estiloEje),
                                );
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          allowTouchBarBackDraw: true,
                          touchExtraThreshold: EdgeInsets.symmetric(horizontal: anchoGrupo / 3),
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => const Color(0xFF0D1118),
                            tooltipBorder: BorderSide(color: TemaKali.cian.withValues(alpha: 0.6)),
                            fitInsideHorizontally: true,
                            fitInsideVertically: true,
                            getTooltipItem: (grupo, i, _, _) {
                              final p = serie[grupo.x];
                              final estilo = TextStyle(color: esquema.onSurface, fontSize: 12);
                              return BarTooltipItem(
                                '${etiquetaPunto(p, agrupacion)}\n',
                                estilo.copyWith(fontWeight: FontWeight.w700),
                                textAlign: TextAlign.left,
                                children: [
                                  TextSpan(
                                    text: soloGastos
                                        ? 'Gastos: ${p.gastos.formatear()}'
                                        : 'Ingresos: ${p.ingresos.formatear()}\n'
                                              'Gastos: ${p.gastos.formatear()}\n'
                                              'Balance: ${p.balance.formatear()}',
                                    style: estilo,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    // El escáner barre solo el área del gráfico, no los ejes.
                    const Positioned(
                      left: 56,
                      top: 0,
                      right: 0,
                      bottom: 24,
                      child: BarridoEscaner(),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Línea del balance acumulado (ingresos − gastos desde el inicio del rango), con el cero marcado.
class GraficoBalance extends StatelessWidget {
  const GraficoBalance(this.analisis, {super.key});

  final Analisis analisis;

  @override
  Widget build(BuildContext context) {
    final paleta = PaletaGraficos.de(context);
    final esquema = Theme.of(context).colorScheme;
    final serie = analisis.serie;
    final agrupacion = analisis.agrupacion;
    final valores = [for (final p in serie) p.balanceAcumulado.centavos.toDouble()];
    final alto = valores.fold<double>(0, math.max);
    final bajo = valores.fold<double>(0, math.min);
    final intervalo = intervaloRedondo(math.max(alto - bajo, 1));
    final estiloEje = _estiloEje(context);
    final paso = math.max(1, (serie.length / 8).ceil());
    final minY = _redondearAbajo(bajo, intervalo);
    final maxY = math.max(_redondearArriba(alto, intervalo), intervalo);
    final maxX = math.max(serie.length - 1, 1).toDouble();
    return SizedBox(
      height: 240,
      child: EntradaAnimada(
        builder: (context, avance) => Stack(
          children: [
            LineChart(
              duration: avance < 1 ? Duration.zero : duracionGrafico(context),
              curve: Curves.easeOutCubic,
              LineChartData(
                minY: minY,
                maxY: maxY,
                minX: 0,
                maxX: maxX,
                lineBarsData: [
                  LineChartBarData(
                    spots: [for (final (i, v) in valores.indexed) FlSpot(i.toDouble(), v * avance)],
                    color: paleta.balance,
                    barWidth: 2,
                    dotData: FlDotData(show: serie.length <= 24),
                    // Brillo de neón y un velo bajo la línea.
                    shadow: Shadow(color: paleta.balance.withValues(alpha: 0.9), blurRadius: 8),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          paleta.balance.withValues(alpha: 0.22),
                          paleta.balance.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ],
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 0,
                      color: paleta.tintaSecundaria,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ],
                ),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: intervalo,
                  getDrawingHorizontalLine: (_) => FlLine(color: paleta.rejilla, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 56,
                      interval: intervalo,
                      getTitlesWidget: (valor, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(montoCorto(valor), style: estiloEje),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      interval: 1,
                      getTitlesWidget: (valor, meta) {
                        final i = valor.toInt();
                        if (valor != i || i < 0 || i >= serie.length || i % paso != 0) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(_etiquetaEje(serie[i], agrupacion), style: estiloEje),
                        );
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (_) => const Color(0xFF0D1118),
                    tooltipBorder: BorderSide(color: TemaKali.cian.withValues(alpha: 0.6)),
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipItems: (puntos) => [
                      for (final s in puntos)
                        LineTooltipItem(
                          '${etiquetaPunto(serie[s.spotIndex], agrupacion)}\n'
                          'Balance acumulado: ${montoCompleto(s.y)}',
                          TextStyle(color: esquema.onSurface, fontSize: 12),
                          textAlign: TextAlign.left,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(left: 56, top: 0, right: 0, bottom: 24, child: BarridoEscaner()),
            // El dato más reciente, latiendo. El área del gráfico deja 56 px al eje y 24 a las
            // fechas.
            if (valores.isNotEmpty)
              Positioned.fill(
                child: LayoutBuilder(
                  builder: (context, caja) {
                    final ancho = caja.maxWidth - 56;
                    final altoArea = caja.maxHeight - 24;
                    final x = 56 + (valores.length - 1) / maxX * ancho;
                    final y = (maxY - valores.last * avance) / (maxY - minY) * altoArea;
                    return Stack(
                      children: [
                        Positioned(
                          left: x - PuntoEnVivo.lado / 2,
                          top: y - PuntoEnVivo.lado / 2,
                          child: PuntoEnVivo(color: paleta.balance),
                        ),
                      ],
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// La serie como tabla: los números exactos de las columnas y de la línea.
class TablaSerie extends StatelessWidget {
  const TablaSerie(this.analisis, {this.soloGastos = false, super.key});

  final Analisis analisis;

  /// Con una categoría de gasto elegida, solo la columna de gastos.
  final bool soloGastos;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final filas = [
      for (final p in analisis.serie)
        if (!p.ingresos.esCero || !p.gastos.esCero) p,
    ];
    if (filas.isEmpty) {
      return const _SinDatos('No hay ingresos ni gastos en este periodo.');
    }
    final negrita = tema.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700);
    TableRow fila(List<String> celdas, {TextStyle? estilo}) => TableRow(
      children: [
        for (final (i, c) in celdas.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
            child: Text(
              c,
              textAlign: i == 0 ? TextAlign.left : TextAlign.right,
              style: estilo ?? tema.textTheme.bodySmall,
            ),
          ),
      ],
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 360),
      child: SingleChildScrollView(
        child: Table(
          columnWidths: const {0: FlexColumnWidth(1.2)},
          border: TableBorder(
            horizontalInside: BorderSide(color: PaletaGraficos.de(context).rejilla),
          ),
          children: [
            if (soloGastos) ...[
              fila([
                analisis.agrupacion == Agrupacion.dia ? 'Día' : 'Mes',
                'Gastos',
              ], estilo: negrita),
              for (final p in filas)
                fila([etiquetaPunto(p, analisis.agrupacion), p.gastos.formatear()]),
              fila(['Total', analisis.gastos.formatear()], estilo: negrita),
            ] else ...[
              fila([
                analisis.agrupacion == Agrupacion.dia ? 'Día' : 'Mes',
                'Ingresos',
                'Gastos',
                'Balance',
                'Acumulado',
              ], estilo: negrita),
              for (final p in filas)
                fila([
                  etiquetaPunto(p, analisis.agrupacion),
                  p.ingresos.formatear(),
                  p.gastos.formatear(),
                  p.balance.formatear(),
                  p.balanceAcumulado.formatear(),
                ]),
              fila([
                'Total',
                analisis.ingresos.formatear(),
                analisis.gastos.formatear(),
                analisis.balance.formatear(),
                '',
              ], estilo: negrita),
            ],
          ],
        ),
      ),
    );
  }
}

/// Barras horizontales de un solo tono, de mayor a menor (medios de pago, perfiles). Si hay
/// [alTocar], cada fila filtra el tablero.
class BarrasHorizontales extends StatelessWidget {
  const BarrasHorizontales({
    required this.filas,
    required this.nombres,
    this.alTocar,
    this.seleccionada,
    this.vacio = 'No hay gastos en este periodo.',
    this.maximo = 8,
    super.key,
  });

  final List<MontoPor> filas;
  final Map<String, String> nombres;
  final void Function(String id)? alTocar;
  final String? seleccionada;
  final String vacio;
  final int maximo;

  @override
  Widget build(BuildContext context) {
    if (filas.isEmpty) {
      return _SinDatos(vacio);
    }
    final tema = Theme.of(context);
    final color = PaletaGraficos.de(context).magnitud;
    final total = Dinero.suma(filas.map((f) => f.monto));
    final mayor = filas.first.monto.centavos;
    final resto = filas.skip(maximo).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in filas.take(maximo))
          InkWell(
            key: ValueKey('barra_${f.id}'),
            onTap: alTocar == null ? null : () => alTocar!(f.id),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nombres[f.id] ?? '—',
                          overflow: TextOverflow.ellipsis,
                          style: seleccionada == f.id
                              ? tema.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)
                              : tema.textTheme.bodyMedium,
                        ),
                      ),
                      if (seleccionada == f.id) const Icon(Icons.filter_alt, size: 16),
                      Text(
                        '${f.monto.formatear()}  ·  ${porcentaje(participacion(f.monto, total))}',
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // La longitud es solo geometría: la cifra exacta está escrita arriba.
                  EntradaAnimada(
                    builder: (context, avance) => FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: mayor <= 0
                          ? 0
                          : math.max(f.monto.centavos / mayor * avance, 0.01),
                      child: Container(
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
                          boxShadow: [
                            BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 8),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (resto.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              'Y ${resto.length} más: ${Dinero.suma(resto.map((f) => f.monto)).formatear()}',
              style: tema.textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _SinDatos extends StatelessWidget {
  const _SinDatos(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Text(
      texto,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
