import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/proveedores.dart';
import '../../core/fechas.dart';
import '../../motores/analisis.dart';
import '../../repositorios/repositorio_reportes.dart';

/// Atajos de fechas del tablero.
enum PresetPeriodo {
  esteMes('Este mes'),
  mesAnterior('Mes anterior'),
  unMes('Un mes…'),
  ultimos3('Últimos 3 meses'),
  ultimos12('Últimos 12 meses'),
  esteAnio('Este año'),
  unAnio('Un año…'),
  personalizado('Rango de fechas…');

  const PresetPeriodo(this.etiqueta);

  final String etiqueta;
}

/// Lo que eligió la persona en la barra de filtros. Se conserva al cambiar de pantalla.
final class EstadoFiltro {
  const EstadoFiltro({
    required this.libros,
    required this.preset,
    required this.mes,
    required this.anio,
    this.personalizado,
    this.categoriaId,
    this.cuentaId,
  });

  final LibrosAnalisis libros;
  final PresetPeriodo preset;

  /// Para «Un mes…» y «Un año…».
  final Periodo mes;
  final int anio;
  final RangoFechas? personalizado;

  /// Filtro cruzado (tocar una categoría o una cuenta en un gráfico).
  final String? categoriaId;
  final String? cuentaId;

  /// Qué se analiza y con qué se compara. Un periodo en curso llega solo hasta [hoy] (lo que aún no
  /// pasa no cuenta) y se compara con el mismo tramo antes: este mes con los mismos días del mes
  /// anterior; los últimos 3 o 12 meses con los 3 o 12 anteriores; un año con el mismo tramo del
  /// año anterior (no con el año completo). Un rango a elección se compara con los mismos días
  /// justo antes. [enCurso] dice si se cortó en hoy.
  ({RangoFechas rango, RangoFechas comparacion, bool enCurso}) rangos(Fecha hoy) {
    final actual = hoy.periodo;
    final (completo, meses) = switch (preset) {
      PresetPeriodo.esteMes => (RangoFechas.mes(actual), 1),
      PresetPeriodo.mesAnterior => (RangoFechas.mes(actual.anterior), 1),
      PresetPeriodo.unMes => (RangoFechas.mes(mes), 1),
      PresetPeriodo.ultimos3 => (RangoFechas.meses(actual.sumarMeses(-2), actual), 3),
      PresetPeriodo.ultimos12 => (RangoFechas.meses(actual.sumarMeses(-11), actual), 12),
      PresetPeriodo.esteAnio => (RangoFechas.anio(actual.anio), 12),
      PresetPeriodo.unAnio => (RangoFechas.anio(anio), 12),
      PresetPeriodo.personalizado => (personalizado ?? RangoFechas.mes(actual), 0),
    };
    if (meses == 0) {
      return (rango: completo, comparacion: completo.anterior, enCurso: false);
    }
    final rango = completo.hastaHoy(hoy);
    return (rango: rango, comparacion: rango.mesesAntes(meses), enCurso: rango != completo);
  }

  FiltroAnalisis filtro(Fecha hoy) {
    final (:rango, :comparacion, enCurso: _) = rangos(hoy);
    return FiltroAnalisis(
      libros: libros,
      rango: rango,
      comparacion: comparacion,
      categoriaId: categoriaId,
      cuentaId: cuentaId,
    );
  }

  EstadoFiltro copiar({
    LibrosAnalisis? libros,
    PresetPeriodo? preset,
    Periodo? mes,
    int? anio,
    RangoFechas? personalizado,
    String? Function()? categoriaId,
    String? Function()? cuentaId,
  }) => EstadoFiltro(
    libros: libros ?? this.libros,
    preset: preset ?? this.preset,
    mes: mes ?? this.mes,
    anio: anio ?? this.anio,
    personalizado: personalizado ?? this.personalizado,
    categoriaId: categoriaId == null ? this.categoriaId : categoriaId(),
    cuentaId: cuentaId == null ? this.cuentaId : cuentaId(),
  );
}

final filtroAnalisisProvider = NotifierProvider<ControlFiltroAnalisis, EstadoFiltro>(
  ControlFiltroAnalisis.new,
);

class ControlFiltroAnalisis extends Notifier<EstadoFiltro> {
  @override
  EstadoFiltro build() {
    final actual = Fecha.desdeDateTime(ref.read(relojProvider)()).periodo;
    return EstadoFiltro(
      libros: LibrosAnalisis.personal,
      preset: PresetPeriodo.esteMes,
      mes: actual,
      anio: actual.anio,
    );
  }

  /// Otro libro: las categorías y cuentas elegidas ya no aplican.
  void libros(LibrosAnalisis l) =>
      state = state.copiar(libros: l, categoriaId: () => null, cuentaId: () => null);

  void preset(PresetPeriodo p) => state = state.copiar(preset: p);

  void mes(Periodo p) => state = state.copiar(mes: p);

  void anio(int a) => state = state.copiar(anio: a);

  void rango(RangoFechas r) =>
      state = state.copiar(preset: PresetPeriodo.personalizado, personalizado: r);

  /// Tocar la misma categoría otra vez quita el filtro.
  void categoria(String id) =>
      state = state.copiar(categoriaId: () => state.categoriaId == id ? null : id);

  void cuenta(String id) => state = state.copiar(cuentaId: () => state.cuentaId == id ? null : id);

  void quitarCategoria() => state = state.copiar(categoriaId: () => null);

  void quitarCuenta() => state = state.copiar(cuentaId: () => null);
}

/// Filtros en una fila, arriba del tablero: libro, periodo y los filtros cruzados activos.
class BarraFiltros extends ConsumerWidget {
  const BarraFiltros({required this.tablero, super.key});

  /// Para los nombres de la categoría o cuenta filtrada (si ya cargó).
  final TableroAnalisis? tablero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(filtroAnalisisProvider);
    final control = ref.read(filtroAnalisisProvider.notifier);
    final hoy = Fecha.desdeDateTime(ref.watch(relojProvider)());
    final (:rango, :comparacion, :enCurso) = estado.rangos(hoy);
    final tema = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<LibrosAnalisis>(
                  showSelectedIcon: false,
                  segments: [
                    for (final l in LibrosAnalisis.values)
                      ButtonSegment(value: l, label: Text(l.etiqueta)),
                  ],
                  selected: {estado.libros},
                  onSelectionChanged: (s) => control.libros(s.single),
                ),
                DropdownButton<PresetPeriodo>(
                  key: const Key('preset_periodo'),
                  value: estado.preset,
                  items: [
                    for (final p in PresetPeriodo.values)
                      DropdownMenuItem(value: p, child: Text(p.etiqueta)),
                  ],
                  onChanged: (p) async {
                    if (p == PresetPeriodo.personalizado) {
                      await _elegirRango(context, control, rango);
                    } else if (p != null) {
                      control.preset(p);
                    }
                  },
                ),
                if (estado.preset == PresetPeriodo.unMes)
                  _Flechas(
                    texto: estado.mes.nombre,
                    alAnterior: () => control.mes(estado.mes.anterior),
                    alSiguiente: () => control.mes(estado.mes.siguiente),
                  ),
                if (estado.preset == PresetPeriodo.unAnio)
                  _Flechas(
                    texto: '${estado.anio}',
                    alAnterior: () => control.anio(estado.anio - 1),
                    alSiguiente: () => control.anio(estado.anio + 1),
                  ),
                if (estado.preset == PresetPeriodo.personalizado)
                  OutlinedButton.icon(
                    onPressed: () => _elegirRango(context, control, rango),
                    icon: const Icon(Icons.date_range),
                    label: Text('${rango.desde.corta} – ${rango.hasta.corta}'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Del ${rango.desde.corta} al ${rango.hasta.corta}${enCurso ? ' (hasta hoy)' : ''}'
                  ' · se compara con ${comparacion.desde.corta} – ${comparacion.hasta.corta}',
                  key: const Key('rango_analisis'),
                  style: tema.textTheme.bodySmall,
                ),
                if (estado.categoriaId case final id?)
                  InputChip(
                    key: const Key('filtro_categoria'),
                    avatar: const Icon(Icons.filter_alt, size: 18),
                    label: Text('Categoría: ${tablero?.categorias[id]?.nombre ?? '…'}'),
                    onDeleted: control.quitarCategoria,
                    deleteButtonTooltipMessage: 'Quitar el filtro de categoría',
                  ),
                if (estado.cuentaId case final id?)
                  InputChip(
                    key: const Key('filtro_cuenta'),
                    avatar: const Icon(Icons.filter_alt, size: 18),
                    label: Text('Cuenta: ${tablero?.cuentas[id]?.nombre ?? '…'}'),
                    onDeleted: control.quitarCuenta,
                    deleteButtonTooltipMessage: 'Quitar el filtro de cuenta',
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> _elegirRango(
    BuildContext context,
    ControlFiltroAnalisis control,
    RangoFechas actual,
  ) async {
    final elegido = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: DateTimeRange(
        start: DateTime(actual.desde.anio, actual.desde.mes, actual.desde.dia),
        end: DateTime(actual.hasta.anio, actual.hasta.mes, actual.hasta.dia),
      ),
      helpText: 'Elige las fechas',
      fieldStartLabelText: 'Desde',
      fieldEndLabelText: 'Hasta',
    );
    if (elegido != null) {
      control.rango(
        RangoFechas(Fecha.desdeDateTime(elegido.start), Fecha.desdeDateTime(elegido.end)),
      );
    }
  }
}

class _Flechas extends StatelessWidget {
  const _Flechas({required this.texto, required this.alAnterior, required this.alSiguiente});

  final String texto;
  final VoidCallback alAnterior;
  final VoidCallback alSiguiente;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(tooltip: 'Anterior', onPressed: alAnterior, icon: const Icon(Icons.chevron_left)),
      Text(texto, style: Theme.of(context).textTheme.titleSmall),
      IconButton(
        tooltip: 'Siguiente',
        onPressed: alSiguiente,
        icon: const Icon(Icons.chevron_right),
      ),
    ],
  );
}
