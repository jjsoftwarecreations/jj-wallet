import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/motores/analisis.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

import 'movimientos_de_prueba.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// Definición de terminado del Hito 18: los totales del tablero coinciden con consultas SQL
/// escritas aparte, para cada filtro de libro y de fechas, y con el filtro cruzado.
void main() {
  late AppDatabase db;
  late CuentasDePrueba cuentas;
  late RepositorioReportes reportes;

  setUpAll(() async {
    db = AppDatabase.enMemoria();
    reportes = RepositorioReportes(db);
    cuentas = await crearCuentasDePrueba(db, Fecha(2026, 6, 1));
    await sembrarMovimientos(db, cuentas, cantidad: 1500, desde: Periodo(2026, 6), meses: 6);
  });
  tearDownAll(() => db.close());

  String enLista(LibrosAnalisis l) => l.ids.map((id) => "'$id'").join(', ');

  Future<int> suma(String tipo, LibrosAnalisis l, RangoFechas r, {String extra = ''}) async =>
      (await db
              .customSelect(
                'SELECT COALESCE(SUM(monto), 0) AS v FROM movimientos WHERE eliminado_en IS NULL '
                "AND tipo = '$tipo' AND libro_id IN (${enLista(l)}) "
                "AND fecha BETWEEN '${r.desde.iso}' AND '${r.hasta.iso}' $extra",
              )
              .getSingle())
          .read<int>('v');

  Future<Map<String, Dinero>> gastoPor(
    String columna,
    LibrosAnalisis l,
    RangoFechas r, {
    String extra = '',
  }) async => {
    for (final f
        in await db
            .customSelect(
              'SELECT $columna AS k, SUM(monto) AS v FROM movimientos WHERE eliminado_en IS NULL '
              "AND tipo = 'gasto' AND libro_id IN (${enLista(l)}) AND $columna IS NOT NULL "
              "AND fecha BETWEEN '${r.desde.iso}' AND '${r.hasta.iso}' $extra GROUP BY $columna",
            )
            .get())
      f.read<String>('k'): d(f.read<int>('v')),
  };

  final rangos = {
    'un mes': RangoFechas.mes(Periodo(2026, 8)),
    'tres meses': RangoFechas.meses(Periodo(2026, 7), Periodo(2026, 9)),
    'días sueltos': RangoFechas(Fecha(2026, 8, 10), Fecha(2026, 9, 20)),
    'el año': RangoFechas.anio(2026),
  };

  for (final libros in LibrosAnalisis.values) {
    for (final MapEntry(key: nombre, value: rango) in rangos.entries) {
      test('${libros.etiqueta}, $nombre: totales y rankings coinciden con SQL', () async {
        final t = await reportes.tablero(FiltroAnalisis(libros: libros, rango: rango));
        final a = t.actual;
        expect(a.ingresos, d(await suma('ingreso', libros, rango)), reason: 'ingresos');
        expect(a.gastos, d(await suma('gasto', libros, rango)), reason: 'gastos');
        expect(a.capital, d(await suma('pago_capital', libros, rango)), reason: 'capital');
        expect({
          for (final c in a.porCategoria) c.id: c.monto,
        }, await gastoPor('categoria_id', libros, rango));
        expect({
          for (final c in a.porMedio) c.id: c.monto,
        }, await gastoPor('cuenta_origen_id', libros, rango));
        expect({
          for (final c in a.porPerfil) c.id: c.monto,
        }, await gastoPor('perfil_id', libros, rango));
        expect(
          Dinero.suma(a.serie.map((p) => p.gastos)),
          a.gastos,
          reason: 'la serie suma lo mismo',
        );
        final anterior = rango.anterior;
        expect(
          t.anterior.gastos,
          d(await suma('gasto', libros, anterior)),
          reason: 'periodo anterior',
        );
        expect(t.anterior.ingresos, d(await suma('ingreso', libros, anterior)));
      });
    }
  }

  test('con datos variados: la prueba no es trivial', () async {
    final t = await reportes.tablero(
      FiltroAnalisis(libros: LibrosAnalisis.ambos, rango: RangoFechas.anio(2026)),
    );
    expect(t.actual.ingresos.esPositivo, isTrue);
    expect(t.actual.gastos.esPositivo, isTrue);
    expect(t.actual.capital.esPositivo, isTrue);
    expect(t.actual.porCategoria.length, greaterThan(20), reason: 'categorías de ambos libros');
  });

  test('el filtro por categoría y por cuenta se aplica a todo', () async {
    final rango = RangoFechas.meses(Periodo(2026, 6), Periodo(2026, 11));
    final sinFiltro = await reportes.tablero(
      FiltroAnalisis(libros: LibrosAnalisis.personal, rango: rango),
    );
    final categoria = sinFiltro.actual.porCategoria.first.id;
    final porCategoria = await reportes.tablero(
      FiltroAnalisis(libros: LibrosAnalisis.personal, rango: rango, categoriaId: categoria),
    );
    final extraCategoria = "AND categoria_id = '$categoria'";
    expect(
      porCategoria.actual.gastos,
      d(await suma('gasto', LibrosAnalisis.personal, rango, extra: extraCategoria)),
    );
    expect(porCategoria.actual.porCategoria.single.id, categoria);
    expect({
      for (final c in porCategoria.actual.porMedio) c.id: c.monto,
    }, await gastoPor('cuenta_origen_id', LibrosAnalisis.personal, rango, extra: extraCategoria));
    expect(
      porCategoria.anterior.gastos,
      d(await suma('gasto', LibrosAnalisis.personal, rango.anterior, extra: extraCategoria)),
    );

    final porCuenta = await reportes.tablero(
      FiltroAnalisis(libros: LibrosAnalisis.personal, rango: rango, cuentaId: cuentas.banco),
    );
    final extraCuenta =
        "AND (cuenta_origen_id = '${cuentas.banco}' OR cuenta_destino_id = '${cuentas.banco}')";
    expect(
      porCuenta.actual.gastos,
      d(await suma('gasto', LibrosAnalisis.personal, rango, extra: extraCuenta)),
    );
    expect(
      porCuenta.actual.ingresos,
      d(await suma('ingreso', LibrosAnalisis.personal, rango, extra: extraCuenta)),
    );
  });

  test('los colores siguen el gasto histórico, no el del periodo filtrado', () async {
    final historico = [
      for (final f
          in await db
              .customSelect(
                'SELECT categoria_id AS k FROM movimientos WHERE eliminado_en IS NULL '
                "AND tipo = 'gasto' AND libro_id IN (${enLista(LibrosAnalisis.personal)}) "
                'AND categoria_id IS NOT NULL GROUP BY categoria_id '
                'ORDER BY SUM(monto) DESC, categoria_id LIMIT $categoriasConColor',
              )
              .get())
        f.read<String>('k'),
    ];
    for (final rango in rangos.values) {
      final t = await reportes.tablero(
        FiltroAnalisis(libros: LibrosAnalisis.personal, rango: rango),
      );
      expect(t.colores, {for (final (i, id) in historico.indexed) id: i}, reason: '$rango');
    }
  });

  test('se compara con el periodo que diga el filtro', () async {
    final rango = RangoFechas(Fecha(2026, 9, 1), Fecha(2026, 9, 14));
    final comparacion = RangoFechas(Fecha(2026, 6, 1), Fecha(2026, 6, 14));
    final filtro = FiltroAnalisis(
      libros: LibrosAnalisis.ambos,
      rango: rango,
      comparacion: comparacion,
    );
    final t = await reportes.tablero(filtro);
    expect(t.actual.gastos, d(await suma('gasto', LibrosAnalisis.ambos, rango)));
    expect(t.anterior.rango, comparacion);
    expect(t.anterior.gastos, d(await suma('gasto', LibrosAnalisis.ambos, comparacion)));
    expect(t.anterior.ingresos, d(await suma('ingreso', LibrosAnalisis.ambos, comparacion)));
    expect(t.anterior.gastos.esPositivo, isTrue, reason: 'la prueba no es trivial');
    expect(filtro.copiar(categoriaId: () => 'x').comparacion, comparacion);
    expect(filtro == FiltroAnalisis(libros: LibrosAnalisis.ambos, rango: rango), isFalse);
  });

  test('el tablero se observa en vivo y los nombres llegan', () async {
    final filtro = FiltroAnalisis(libros: LibrosAnalisis.ambos, rango: RangoFechas.anio(2026));
    final t = await reportes.observarTablero(filtro).first;
    expect(t.filtro, filtro);
    expect(t.cuentas, contains(cuentas.cuentaCasa));
    expect(t.categorias, hasLength(greaterThan(30)));
    expect(t.perfiles, hasLength(3));
    expect(filtro.copiar(categoriaId: () => 'x').categoriaId, 'x');
    expect(filtro.copiar(categoriaId: () => 'x').copiar(categoriaId: () => null), filtro);
    expect(
      filtro.hashCode,
      FiltroAnalisis(libros: LibrosAnalisis.ambos, rango: RangoFechas.anio(2026)).hashCode,
    );
    expect(LibrosAnalisis.personal.incluyeNegocio, isFalse);
    expect(LibrosAnalisis.ambos.incluyeNegocio, isTrue);
  });
}
