import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/funciones/analisis/filtros_analisis.dart';
import 'package:jj_wallet/motores/analisis.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

RangoFechas r(Fecha desde, Fecha hasta) => RangoFechas(desde, hasta);

/// Los atajos de fechas del tablero: un periodo en curso llega hasta hoy y se compara con el mismo
/// tramo antes (el año, con el mismo tramo del año anterior).
void main() {
  EstadoFiltro con(PresetPeriodo preset, {RangoFechas? personalizado}) => EstadoFiltro(
    libros: LibrosAnalisis.personal,
    preset: preset,
    mes: Periodo(2026, 9),
    anio: 2025,
    personalizado: personalizado,
  );

  test('a mitad de mes', () {
    final hoy = Fecha(2026, 9, 14);
    void espera(
      PresetPeriodo preset,
      RangoFechas rango,
      RangoFechas comparacion, {
      required bool enCurso,
    }) {
      final p = con(preset).rangos(hoy);
      expect(p.rango, rango, reason: '$preset: rango');
      expect(p.comparacion, comparacion, reason: '$preset: comparación');
      expect(p.enCurso, enCurso, reason: '$preset: en curso');
    }

    espera(
      PresetPeriodo.esteMes,
      r(Fecha(2026, 9, 1), hoy),
      r(Fecha(2026, 8, 1), Fecha(2026, 8, 14)),
      enCurso: true,
    );
    espera(
      PresetPeriodo.mesAnterior,
      RangoFechas.mes(Periodo(2026, 8)),
      RangoFechas.mes(Periodo(2026, 7)),
      enCurso: false,
    );
    espera(
      PresetPeriodo.unMes,
      r(Fecha(2026, 9, 1), hoy),
      r(Fecha(2026, 8, 1), Fecha(2026, 8, 14)),
      enCurso: true,
    );
    espera(
      PresetPeriodo.ultimos3,
      r(Fecha(2026, 7, 1), hoy),
      r(Fecha(2026, 4, 1), Fecha(2026, 6, 14)),
      enCurso: true,
    );
    espera(
      PresetPeriodo.ultimos12,
      r(Fecha(2025, 10, 1), hoy),
      r(Fecha(2024, 10, 1), Fecha(2025, 9, 14)),
      enCurso: true,
    );
    espera(
      PresetPeriodo.esteAnio,
      r(Fecha(2026, 1, 1), hoy),
      r(Fecha(2025, 1, 1), Fecha(2025, 9, 14)),
      enCurso: true,
    );
    espera(PresetPeriodo.unAnio, RangoFechas.anio(2025), RangoFechas.anio(2024), enCurso: false);
  });

  test('el último día del mes, el mes está completo', () {
    final p = con(PresetPeriodo.esteMes).rangos(Fecha(2026, 9, 30));
    expect(p.rango, RangoFechas.mes(Periodo(2026, 9)));
    expect(p.comparacion, RangoFechas.mes(Periodo(2026, 8)));
    expect(p.enCurso, isFalse);
    final marzo = con(PresetPeriodo.esteMes).rangos(Fecha(2026, 3, 30));
    expect(marzo.comparacion, r(Fecha(2026, 2, 1), Fecha(2026, 2, 28)));
    final bisiesto = con(PresetPeriodo.esteAnio).rangos(Fecha(2028, 2, 29));
    expect(bisiesto.comparacion, r(Fecha(2027, 1, 1), Fecha(2027, 2, 28)));
  });

  test('un rango a elección se compara con los mismos días justo antes', () {
    final elegido = r(Fecha(2026, 8, 15), Fecha(2026, 9, 14));
    final p = con(PresetPeriodo.personalizado, personalizado: elegido).rangos(Fecha(2026, 9, 14));
    expect(p.rango, elegido);
    expect(p.comparacion, r(Fecha(2026, 7, 15), Fecha(2026, 8, 14)));
    expect(p.enCurso, isFalse);
    final sinElegir = con(PresetPeriodo.personalizado).rangos(Fecha(2026, 9, 14));
    expect(sinElegir.rango, RangoFechas.mes(Periodo(2026, 9)));
  });

  test('el filtro lleva el rango, la comparación y los filtros cruzados', () {
    final estado = con(PresetPeriodo.esteAnio).copiar(categoriaId: () => 'c', cuentaId: () => 'k');
    final filtro = estado.filtro(Fecha(2026, 9, 14));
    expect(filtro.rango, r(Fecha(2026, 1, 1), Fecha(2026, 9, 14)));
    expect(filtro.comparacion, r(Fecha(2025, 1, 1), Fecha(2025, 9, 14)));
    expect((filtro.categoriaId, filtro.cuentaId), ('c', 'k'));
    expect(filtro.libros, LibrosAnalisis.personal);
  });
}
