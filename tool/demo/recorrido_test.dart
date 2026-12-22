// Recorrido de revisión: abre la app con los datos de la demostración (dos años), la usa como la
// usaría la persona (clics, filtros, el mouse sobre los gráficos, rango de fechas, ventana angosta,
// tema oscuro) y compara cada cifra del Inicio y del tablero con SQL escrito aparte. Deja:
//   - NN_nombre.png: capturas con fuentes reales (Segoe UI e íconos de Material);
//   - resultados.json: cada cifra mostrada frente a la esperada, y la lista de capturas.
//
// Uso (desde la raíz del proyecto):
//   flutter test tool/demo/recorrido_test.dart --dart-define=SALIDA=C:\ruta\recorrido
//
// No toca datos reales: todo pasa en una base en memoria. No es parte de la suite.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm, Variable;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/compartido/paleta_graficos.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/analisis/filtros_analisis.dart';
import 'package:jj_wallet/funciones/analisis/graficos_analisis.dart';
import 'package:jj_wallet/funciones/prestamo/archivo_prestamo_ui.dart';
import 'package:jj_wallet/motores/analisis.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';
import 'package:path/path.dart' as p;

import '../../test/funciones/ayudantes.dart';
import 'capturas.dart';
import 'crear_demo_test.dart' show sembrarDemo;
import 'prestamo_ejemplo.dart';

const salida = String.fromEnvironment('SALIDA');

/// Lo que se analiza, con qué se compara y si se cortó en hoy.
typedef Periodos = ({RangoFechas rango, RangoFechas comparacion, bool enCurso});

void main() {
  testWidgets('recorrido de revisión', (tester) async {
    if (salida.isEmpty) {
      fail('Indica la carpeta con --dart-define=SALIDA=...');
    }
    Directory(salida).createSync(recursive: true);
    await cargarFuentesReales(tester);

    final db = AppDatabase.enMemoria();
    await sembrarDemo(db);
    final hoy = Fecha.hoy();
    final mes = hoy.periodo;
    final personal = IdsSemilla.libroPersonal;

    // ---------- Registro de lo que se revisa ----------
    final chequeos = <Map<String, Object>>[];
    final capturas = <Map<String, String>>[];
    void chequear(String grupo, String que, String mostrado, String esperado) => chequeos.add({
      'grupo': grupo,
      'que': que,
      'mostrado': mostrado,
      'esperado': esperado,
      'ok': mostrado == esperado,
    });

    Future<void> capturar(String titulo, String nota) async {
      final nombre = '${(capturas.length + 1).toString().padLeft(2, '0')}.png';
      File(p.join(salida, nombre)).writeAsBytesSync(await capturaPng(tester));
      capturas.add({'archivo': nombre, 'titulo': titulo, 'nota': nota});
    }

    // ---------- SQL escrito aparte ----------
    Future<Dinero> suma(
      String tipo,
      List<String> libros,
      RangoFechas rango, {
      String extra = '',
    }) async => Dinero.centavos(
      (await db
              .customSelect(
                'SELECT COALESCE(SUM(monto), 0) AS v FROM movimientos WHERE eliminado_en IS NULL '
                'AND tipo = ? AND libro_id IN (${libros.map((_) => '?').join(', ')}) '
                'AND fecha BETWEEN ? AND ? $extra',
                variables: [
                  Variable(tipo),
                  for (final l in libros) Variable(l),
                  Variable(rango.desde.iso),
                  Variable(rango.hasta.iso),
                ],
              )
              .getSingle())
          .read<int>('v'),
    );

    // ---------- Ayudas para usar la app ----------
    String texto(Finder f) => tester.widget<Text>(f).data!;
    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Finder enFiltros(String t) =>
        find.descendant(of: find.byType(BarraFiltros), matching: find.text(t));
    Future<void> elegirPreset(String preset) async {
      await tocar(find.byKey(const Key('preset_periodo')));
      await tester.tap(find.text(preset).last);
      await tester.pumpAndSettle();
    }

    /// El desplazamiento del contenido: el más alto de los verticales, sin contar el del menú.
    ScrollPosition contenido() {
      ScrollableState? mejor;
      var alto = 0.0;
      for (final e in find.byType(Scrollable).evaluate()) {
        final estado = (e as StatefulElement).state as ScrollableState;
        if (estado.widget.axisDirection != AxisDirection.down) {
          continue;
        }
        final conMenu = find.descendant(
          of: find.byElementPredicate((x) => x == e),
          matching: find.byType(NavigationRail),
        );
        if (conMenu.evaluate().isNotEmpty) {
          continue;
        }
        final caja = e.renderObject;
        final h = caja is RenderBox && caja.hasSize ? caja.size.height : 0.0;
        if (h > alto) {
          alto = h;
          mejor = estado;
        }
      }
      return mejor!.position;
    }

    Future<void> alTope() async {
      contenido().jumpTo(0);
      await tester.pumpAndSettle();
    }

    Future<void> bajar(double pixeles) async {
      final posicion = contenido();
      posicion.jumpTo((posicion.pixels + pixeles).clamp(0, posicion.maxScrollExtent));
      await tester.pumpAndSettle();
    }

    ProviderContainer contenedor() =>
        ProviderScope.containerOf(tester.element(find.byType(BarraFiltros)));
    TableroAnalisis tableroActual() {
      final c = contenedor();
      final filtro = c.read(filtroAnalisisProvider).filtro(hoy);
      return c.read(tableroProvider(filtro)).requireValue;
    }

    String kpi(String titulo) => texto(find.byKey(ValueKey('kpi_$titulo')));
    String cambio(String titulo) {
      final tarjeta = find.ancestor(
        of: find.byKey(ValueKey('kpi_$titulo')),
        matching: find.byType(TarjetaKpi),
      );
      return find
          .descendant(of: tarjeta, matching: find.byType(Text))
          .evaluate()
          .map((e) => (e.widget as Text).data ?? '')
          .last;
    }

    String cambioEsperado(Dinero actual, Dinero anterior) {
      if (anterior.esCero) {
        return 'Sin dato anterior';
      }
      final pb = (actual - anterior).centavos * 10000 ~/ anterior.centavos.abs();
      return '${pb > 0 ? '+' : ''}${porcentaje(pb)} vs. anterior';
    }

    int? tasa(Dinero ingresos, Dinero gastos) =>
        ingresos.esPositivo ? (ingresos - gastos).centavos * 10000 ~/ ingresos.centavos : null;

    /// Los periodos esperados, calculados aquí a mano: un periodo en curso llega hasta hoy y se
    /// compara con el mismo tramo antes (este año con el mismo tramo del año anterior).
    Fecha mismoDiaEn(Periodo p) => hoy.esUltimoDelMes ? p.ultimoDia : p.dia(hoy.dia);
    final mesEnCurso = !hoy.esUltimoDelMes;
    Periodos periodosDe(int i) => switch (i) {
      0 => (
        rango: RangoFechas(mes.primerDia, hoy),
        comparacion: RangoFechas(mes.anterior.primerDia, mismoDiaEn(mes.anterior)),
        enCurso: mesEnCurso,
      ),
      1 => (
        rango: RangoFechas.mes(mes.anterior),
        comparacion: RangoFechas.mes(mes.sumarMeses(-2)),
        enCurso: false,
      ),
      2 => (
        rango: RangoFechas(mes.sumarMeses(-2).primerDia, hoy),
        comparacion: RangoFechas(mes.sumarMeses(-5).primerDia, mismoDiaEn(mes.sumarMeses(-3))),
        enCurso: mesEnCurso,
      ),
      3 => (
        rango: RangoFechas(mes.sumarMeses(-11).primerDia, hoy),
        comparacion: RangoFechas(mes.sumarMeses(-23).primerDia, mismoDiaEn(mes.sumarMeses(-12))),
        enCurso: mesEnCurso,
      ),
      _ => (
        rango: RangoFechas(Fecha(hoy.anio, 1, 1), hoy),
        comparacion: RangoFechas(
          Fecha(hoy.anio - 1, 1, 1),
          mismoDiaEn(Periodo(hoy.anio - 1, hoy.mes)),
        ),
        enCurso: !(hoy.mes == 12 && hoy.dia == 31),
      ),
    };

    /// Todas las cifras clave del tablero frente a SQL, con su cambio frente al periodo con el que
    /// se compara. Con una categoría elegida ([soloGasto]) solo hay cifras de gasto.
    Future<void> comprobarTablero(
      String caso,
      LibrosAnalisis libros,
      Periodos periodos, {
      String extra = '',
      bool soloGasto = false,
    }) async {
      final ids = libros.ids;
      final rango = periodos.rango;
      final anterior = periodos.comparacion;
      final ingresos = await suma('ingreso', ids, rango, extra: extra);
      final gastos = await suma('gasto', ids, rango, extra: extra);
      final ingresosAntes = await suma('ingreso', ids, anterior, extra: extra);
      final gastosAntes = await suma('gasto', ids, anterior, extra: extra);
      final partes = texto(find.byKey(const Key('rango_analisis'))).split(' · ');
      chequear(
        caso,
        'Rango',
        partes.first,
        'Del ${rango.desde.corta} al ${rango.hasta.corta}'
            '${periodos.enCurso ? ' (hasta hoy)' : ''}',
      );
      chequear(
        caso,
        'Se compara con',
        partes.last,
        'se compara con ${anterior.desde.corta} – ${anterior.hasta.corta}',
      );
      // El primer día de un mes puede no haber nada todavía: el tablero lo dice en lugar de mostrar
      // cifras, y eso solo es correcto si SQL tampoco encuentra ingresos ni gastos.
      if (find.byKey(const ValueKey('kpi_Gastos')).evaluate().isEmpty) {
        chequear(
          caso,
          'Sin movimientos en el periodo',
          'sin movimientos',
          ingresos.esCero && gastos.esCero ? 'sin movimientos' : 'hay movimientos',
        );
        return;
      }
      chequear(caso, 'Gastos', kpi('Gastos'), gastos.formatear());
      chequear(caso, 'Gastos vs. anterior', cambio('Gastos'), cambioEsperado(gastos, gastosAntes));
      final diario = gastos.porFraccion(1, rango.dias);
      chequear(caso, 'Gasto por día', kpi('Gasto por día'), diario.formatear());
      chequear(
        caso,
        'Gasto por día vs. anterior',
        cambio('Gasto por día'),
        cambioEsperado(diario, gastosAntes.porFraccion(1, anterior.dias)),
      );
      final nombreBalance = libros.incluyeNegocio ? 'Resultado' : 'Balance';
      final nombreTasa = libros == LibrosAnalisis.negocio ? 'Margen' : 'Tasa de ahorro';
      if (soloGasto) {
        chequear(
          caso,
          'Sin ingresos, balance ni tasa (solo gasto)',
          [
            'Ingresos',
            nombreBalance,
            nombreTasa,
          ].where((t) => find.byKey(ValueKey('kpi_$t')).evaluate().isNotEmpty).join(', '),
          '',
        );
      } else {
        chequear(caso, 'Ingresos', kpi('Ingresos'), ingresos.formatear());
        chequear(
          caso,
          'Ingresos vs. anterior',
          cambio('Ingresos'),
          cambioEsperado(ingresos, ingresosAntes),
        );
        chequear(caso, nombreBalance, kpi(nombreBalance), (ingresos - gastos).formatear());
        chequear(
          caso,
          '$nombreBalance vs. anterior',
          cambio(nombreBalance),
          cambioEsperado(ingresos - gastos, ingresosAntes - gastosAntes),
        );
        final t = tasa(ingresos, gastos);
        final tAntes = tasa(ingresosAntes, gastosAntes);
        chequear(caso, nombreTasa, kpi(nombreTasa), t == null ? '—' : porcentaje(t));
        final pts = t == null || tAntes == null ? null : t - tAntes;
        chequear(
          caso,
          '$nombreTasa vs. anterior',
          cambio(nombreTasa),
          pts == null
              ? 'Sin dato anterior'
              : '${pts > 0 ? '+' : ''}${porcentaje(pts).replaceFirst(' %', ' pts')} vs. anterior',
        );
        if (libros.incluyeNegocio) {
          final capital = await suma('pago_capital', ids, rango, extra: extra);
          final capitalAntes = await suma('pago_capital', ids, anterior, extra: extra);
          chequear(caso, 'Capital del préstamo', kpi('Capital del préstamo'), capital.formatear());
          chequear(
            caso,
            'Flujo de caja',
            kpi('Flujo de caja'),
            (ingresos - gastos - capital).formatear(),
          );
          chequear(
            caso,
            'Flujo de caja vs. anterior',
            cambio('Flujo de caja'),
            cambioEsperado(ingresos - gastos - capital, ingresosAntes - gastosAntes - capitalAntes),
          );
        }
      }
      // La dona y las columnas suman lo mismo que los gastos.
      final t0 = tableroActual();
      chequear(
        caso,
        'Suma de la dona = gastos',
        Dinero.suma(t0.actual.porCategoria.map((c) => c.monto)).formatear(),
        gastos.formatear(),
      );
      chequear(
        caso,
        'Suma de las columnas de gastos = gastos',
        Dinero.suma(t0.actual.serie.map((s) => s.gastos)).formatear(),
        gastos.formatear(),
      );
    }

    // Mouse (para los tooltips).
    final raton = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await raton.addPointer(location: Offset.zero);
    Future<void> pasarMouse(Offset donde) async {
      await raton.moveTo(donde);
      await tester.pumpAndSettle();
    }

    // Una plantilla de ejemplo llena (datos inventados, con las reglas de un banco real), como la
    // que la persona arrastraría a la pantalla Préstamo.
    final plantilla = plantillaDeEjemplo(filas: filasDelEjemplo(hoy), datos: datosDelEjemplo(hoy));
    await abrirAppDePrueba(
      tester,
      db,
      reemplazos: [
        lectorArchivoPrestamoProvider.overrideWithValue(
          () async => (nombre: 'prestamo_de_ejemplo.xlsx', bytes: plantilla),
        ),
      ],
    );

    // ================= INICIO =================
    final cuentas = await db.select(db.cuentas).get();
    final saldos = await RepositorioMovimientos(db).observarSaldos().first;
    Dinero saldo(Cuenta c) => saldos[c.id] ?? Dinero.cero;
    final personales = [
      for (final c in cuentas)
        if (c.libroId == personal && c.activa && c.controlaSaldo) c,
    ];
    final tienes = Dinero.suma([
      for (final c in personales)
        if (c.tipo != TipoCuenta.tarjetaCredito) saldo(c),
    ]);
    final deuda = Dinero.suma([
      for (final c in personales)
        if (c.tipo == TipoCuenta.tarjetaCredito) Dinero.max(-saldo(c), Dinero.cero),
    ]);
    final gastoDelMes = await suma('gasto', [personal], RangoFechas.mes(mes));
    chequear(
      'Inicio',
      'Tienes = saldos de bancos y ahorros',
      texto(find.byKey(const Key('inicio_tienes'))),
      tienes.formatear(),
    );
    chequear(
      'Inicio',
      'Deuda de tarjetas',
      find.textContaining('Debes ').evaluate().isEmpty
          ? '(no aparece)'
          : RegExp(r'Debes (\S+) en tarjetas')
                .firstMatch(texto(find.textContaining('Debes ').first))!
                .group(1)!,
      deuda.formatear(),
    );
    chequear(
      'Inicio',
      'Gastaste este mes = SQL',
      texto(find.byKey(const Key('inicio_gastaste'))),
      gastoDelMes.formatear(),
    );
    // Hito 20: los gráficos del Inicio (últimos seis meses del libro Personal) frente a SQL.
    final barrasInicio = tester.widget<BarChart>(
      find.descendant(
        of: find.byKey(const Key('inicio_graficos')),
        matching: find.byType(BarChart),
      ),
    );
    chequear('Inicio', 'Gráfico: meses dibujados', '${barrasInicio.data.barGroups.length}', '6');
    for (final (i, grupo) in barrasInicio.data.barGroups.indexed) {
      final p = mes.sumarMeses(i - 5);
      final rango = p == mes ? RangoFechas(p.primerDia, hoy) : RangoFechas.mes(p);
      chequear(
        'Inicio',
        'Gráfico: ingresos de ${p.nombre}',
        Dinero.centavos(grupo.barRods.first.toY.round()).formatear(),
        (await suma('ingreso', [personal], rango)).formatear(),
      );
      chequear(
        'Inicio',
        'Gráfico: gastos de ${p.nombre}',
        Dinero.centavos(grupo.barRods.last.toY.round()).formatear(),
        (await suma('gasto', [personal], rango)).formatear(),
      );
    }
    final quedaInicio = texto(find.byKey(const Key('inicio_presupuesto')));
    await capturar(
      'Inicio',
      'La primera pantalla: cuánto tienes, cuánto gastaste este mes y cuánto te queda del '
          'presupuesto, los botones grandes y lo que falta hacer.',
    );
    await bajar(600);
    await capturar(
      'Inicio (abajo)',
      'Lo que falta hacer y la línea de Casa Mirador con su acceso al análisis.',
    );
    // Hito 19: llegó la fecha tope (el 2) de la cuota del préstamo, que el banco debita de Boreal.
    final boreal = cuentas.firstWhere((c) => c.nombre == 'Boreal').id;
    final antes = saldos[boreal]!;
    final confirmar = find.byKey(const Key('confirmar_debito'));
    chequear(
      'Préstamo',
      'Aparece «¿Ya te debitaron la cuota?»',
      confirmar.evaluate().isEmpty ? '(no aparece)' : 'aparece',
      hoy.dia >= 2 ? 'aparece' : '(no aparece)',
    );
    if (confirmar.evaluate().isNotEmpty) {
      await alTope();
      await tester.ensureVisible(confirmar);
      await tester.pumpAndSettle();
      await capturar(
        'Confirmar el débito de la cuota',
        'Desde la fecha tope, el Inicio pregunta si el banco ya debitó la cuota. Un botón y listo.',
      );
      await tocar(confirmar);
      await capturar(
        'Cuota registrada',
        'Se registran tu aporte desde Boreal, el interés y los seguros como gasto del negocio y el '
            'capital. Se puede deshacer.',
      );
      final pagada =
          await (db.select(db.cuotasPrestamo)
                ..where((c) => c.estado.equals('pagada'))
                ..orderBy([(c) => OrderingTerm.desc(c.numero)])
                ..limit(1))
              .getSingle();
      final despues = (await RepositorioMovimientos(db).saldos())[boreal]!;
      chequear(
        'Préstamo',
        'Boreal baja exactamente la cuota',
        (antes - despues).formatear(),
        pagada.total.formatear(),
      );
    }
    await alTope();
    await tocar(find.byKey(const Key('inicio_registrar_ingreso')));
    await capturar(
      'Registrar un ingreso',
      'El botón grande abre el registro ya en «Ingreso». Se cierra con Esc.',
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    // Las mismas cifras en Movimientos, Presupuesto y Cuentas.
    await irAlMenu(tester, 'Movimientos');
    chequear(
      'Inicio',
      '«Gastaste» = total de Movimientos',
      texto(find.byKey(const Key('total_gastos'))),
      'Gastos: ${gastoDelMes.formatear()}',
    );
    await irAlMenu(tester, 'Presupuesto');
    chequear(
      'Inicio',
      '«Te queda» = Presupuesto',
      texto(find.byKey(const Key('disponible_mes'))),
      quedaInicio,
    );

    // ================= ANÁLISIS =================
    await irAlMenu(tester, 'Análisis');
    const presets = {
      'Este mes': 0,
      'Mes anterior': 1,
      'Últimos 3 meses': 2,
      'Últimos 12 meses': 3,
      'Este año': 4,
    };
    for (final libros in LibrosAnalisis.values) {
      await tocar(enFiltros(libros.etiqueta));
      for (final MapEntry(key: preset, value: i) in presets.entries) {
        await elegirPreset(preset);
        await comprobarTablero('${libros.etiqueta} · $preset', libros, periodosDe(i));
        final nombre = '${libros.etiqueta} · $preset';
        if (libros == LibrosAnalisis.personal && i == 0) {
          await alTope();
          await capturar(
            'Análisis: $nombre',
            'Cifras clave con su cambio frente al mes anterior, columnas por día y la dona por '
                'categoría.',
          );
          await bajar(700);
          await capturar(
            'Análisis: $nombre (abajo)',
            'Balance acumulado, los gastos más grandes y las barras por medio de pago y perfil. '
                'La barra de filtros queda fija arriba.',
          );
        } else if (libros == LibrosAnalisis.negocio && i == 0) {
          await alTope();
          await capturar(
            'Análisis: $nombre',
            'Con el negocio aparecen el capital del préstamo y el flujo de caja.',
          );
        } else if (libros == LibrosAnalisis.ambos && i == 3) {
          await alTope();
          await capturar(
            'Análisis: $nombre',
            'Doce meses, agrupados por mes, comparados con los doce anteriores.',
          );
          await bajar(700);
          await capturar(
            'Análisis: $nombre (abajo)',
            'El balance acumulado del año y los medios de pago de ambos libros.',
          );
        } else if (libros == LibrosAnalisis.personal && i == 4) {
          await alTope();
          await capturar(
            'Análisis: $nombre',
            'El año hasta hoy contra el mismo tramo del año anterior (no contra el año completo).',
          );
        }
      }
    }

    // Tooltips con el mouse (Personal, últimos 12 meses).
    await tocar(enFiltros('Personal'));
    await elegirPreset('Últimos 12 meses');
    await alTope();
    final serie = tableroActual().actual.serie;
    final barras = find.byType(BarChart);
    await tester.ensureVisible(barras);
    await tester.pumpAndSettle();
    final rectBarras = tester.getRect(barras);
    var mayor = 0;
    for (final (i, s) in serie.indexed) {
      if (s.gastos > serie[mayor].gastos) {
        mayor = i;
      }
    }
    final anchoGrafico = rectBarras.width - 56;
    await pasarMouse(
      Offset(
        rectBarras.left + 56 + (mayor + 0.5) * anchoGrafico / serie.length,
        rectBarras.center.dy,
      ),
    );
    await capturar(
      'Mouse sobre una columna',
      'Al pasar el mouse sobre un mes se ven sus ingresos, gastos y balance.',
    );
    final dona = find.byType(PieChart);
    await tester.ensureVisible(dona);
    await tester.pumpAndSettle();
    final centro = tester.getCenter(dona);
    await pasarMouse(centro + const Offset(28, -78));
    await capturar(
      'Mouse sobre la dona',
      'El centro de la dona dice qué categoría es, cuánto y qué parte del total.',
    );
    final linea = find.byType(LineChart);
    await tester.ensureVisible(linea);
    await tester.pumpAndSettle();
    final rectLinea = tester.getRect(linea);
    await pasarMouse(
      Offset(rectLinea.left + 56 + (rectLinea.width - 56) * 8 / 11, rectLinea.center.dy),
    );
    await capturar(
      'Mouse sobre el balance acumulado',
      'Cada punto dice el balance acumulado hasta ese mes.',
    );
    await pasarMouse(Offset.zero);

    // Vista de tabla.
    await alTope();
    final tarjetaBarras = find.byKey(const Key('grafico_ingresos_gastos'));
    await tocar(find.descendant(of: tarjetaBarras, matching: find.byTooltip('Ver como tabla')));
    await capturar(
      'Ver como tabla',
      'Los números exactos de cada mes y el total, sin depender de los colores.',
    );
    final t12 = tableroActual();
    final ingresos12 = (await suma('ingreso', [personal], periodosDe(3).rango)).formatear();
    chequear(
      'Tabla',
      'La fila «Total» trae los ingresos de SQL',
      find.descendant(of: tarjetaBarras, matching: find.text(ingresos12)).evaluate().isNotEmpty
          ? ingresos12
          : '(no aparece)',
      ingresos12,
    );
    await tocar(find.descendant(of: tarjetaBarras, matching: find.byTooltip('Ver gráfico')));

    // Filtro cruzado: la categoría con más gasto y, dentro de ella, el medio de pago principal.
    final rango12 = periodosDe(3);
    final categoria = t12.actual.porCategoria.first.id;
    await tocar(find.byKey(ValueKey('leyenda_$categoria')));
    final nombreCategoria = t12.categorias[categoria]!.nombre;
    chequear(
      'Filtro cruzado',
      'Aparece el filtro de categoría',
      find.text('Categoría: $nombreCategoria').evaluate().isEmpty ? '(no)' : 'sí',
      'sí',
    );
    await comprobarTablero(
      'Personal · 12 meses · solo $nombreCategoria',
      LibrosAnalisis.personal,
      rango12,
      extra: "AND categoria_id = '$categoria'",
      soloGasto: true,
    );
    await capturar(
      'Filtro por categoría',
      'Al tocar «$nombreCategoria» todo el tablero muestra solo esa categoría (solo cifras de '
          'gasto); el filtro aparece arriba con su ✕.',
    );
    final medio = tableroActual().actual.porMedio.first.id;
    final nombreMedio = t12.cuentas[medio]!.nombre;
    await tocar(find.byKey(ValueKey('barra_$medio')));
    await comprobarTablero(
      'Personal · 12 meses · $nombreCategoria con $nombreMedio',
      LibrosAnalisis.personal,
      rango12,
      extra:
          "AND categoria_id = '$categoria' "
          "AND (cuenta_origen_id = '$medio' OR cuenta_destino_id = '$medio')",
      soloGasto: true,
    );
    await alTope();
    await capturar(
      'Filtro por categoría y cuenta',
      'Se pueden combinar: $nombreCategoria pagado con $nombreMedio.',
    );
    await tocar(find.byTooltip('Quitar el filtro de categoría'));
    await tocar(find.byTooltip('Quitar el filtro de cuenta'));

    // Rango de fechas a elección: se escribe en el calendario, como lo haría la persona.
    final desde = mes.anterior.dia(15);
    final hasta = mes.dia(hoy.dia < 14 ? hoy.dia : 14);
    await elegirPreset('Rango de fechas…');
    await capturar(
      'Rango de fechas: el calendario',
      'Se elige el inicio y el fin tocando los días, o con el lápiz se escriben.',
    );
    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await tester.pumpAndSettle();
    final campos = find.byType(TextField);
    await tester.enterText(campos.at(0), desde.corta);
    await tester.enterText(campos.at(1), hasta.corta);
    await tester.pumpAndSettle();
    await capturar(
      'Rango de fechas: escrito a mano',
      'Con el lápiz, el inicio y el fin se escriben (${desde.corta} y ${hasta.corta}).',
    );
    // El último botón del diálogo es el de confirmar.
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.byType(TextButton)).last,
    );
    await tester.pumpAndSettle();
    await comprobarTablero(
      'Personal · rango ${desde.corta}–${hasta.corta}',
      LibrosAnalisis.personal,
      (
        rango: RangoFechas(desde, hasta),
        comparacion: RangoFechas(
          desde.sumarDias(-(desde.diasHasta(hasta) + 1)),
          desde.sumarDias(-1),
        ),
        enCurso: false,
      ),
    );
    await alTope();
    await capturar(
      'Rango de fechas aplicado',
      'Del ${desde.corta} al ${hasta.corta}: se agrupa por día y se compara con los mismos días '
          'justo antes.',
    );

    // Un mes cualquiera con las flechas.
    await elegirPreset('Un mes…');
    for (var i = 0; i < 3; i++) {
      await tocar(find.byTooltip('Anterior'));
    }
    await comprobarTablero('Personal · ${mes.sumarMeses(-3).nombre}', LibrosAnalisis.personal, (
      rango: RangoFechas.mes(mes.sumarMeses(-3)),
      comparacion: RangoFechas.mes(mes.sumarMeses(-4)),
      enCurso: false,
    ));
    await capturar('Un mes con las flechas', 'Se retrocede mes a mes con ‹ y ›.');

    // Un año sin datos.
    await elegirPreset('Un año…');
    for (var i = 0; i < 3; i++) {
      await tocar(find.byTooltip('Anterior'));
    }
    chequear(
      'Sin datos',
      'Aviso claro en ${mes.anio - 3}',
      find.byKey(const Key('analisis_vacio')).evaluate().isEmpty ? '(no aparece)' : 'aparece',
      'aparece',
    );
    await capturar(
      'Un año sin datos',
      'Sin movimientos, el tablero lo dice y sugiere otro periodo.',
    );

    // ================= OTRAS PANTALLAS =================
    await elegirPreset('Este mes');
    const secciones = {
      'Resumen': 'El resumen del mes del libro Personal (Hito 11).',
      'Movimientos': 'La lista filtrable del mes.',
      'Rol de pagos': 'El rol del año y el sueldo sugerido.',
      'Pagos del mes': 'Los pagos que se repiten y cuáles faltan.',
      'Presupuesto': 'Topes por categoría con su semáforo.',
      'Metas': 'El fondo de emergencia y cuánto falta.',
      'Perfiles': 'Cuánto cuestan Luna, Bolita y la minivan.',
      'Tarjeta': 'Estado de cuenta del ciclo y cuánto pagar.',
      'Préstamo': 'El préstamo con su tabla y las cuotas pagadas.',
      'Aportes': 'Aportes del titular y de su pareja al negocio.',
      'Cuentas': 'Cuentas con su saldo.',
      'Categorías': 'Categorías del libro.',
      'Atajos': 'Atajos del registro.',
      'Ajustes': 'Bloqueo, respaldo, exportación y contraseña.',
    };
    for (final MapEntry(key: seccion, value: nota) in secciones.entries) {
      await irAlMenu(tester, seccion);
      await capturar(seccion, nota);
    }
    // Hito 19: débito y fecha tope, y un préstamo nuevo desde la plantilla de Excel.
    await irAlMenu(tester, 'Préstamo');
    await tocar(find.widgetWithText(TextButton, 'Cambiar'));
    await capturar(
      'Débito y fecha tope',
      'De qué cuenta personal debita el banco y qué día. Cada cuota cuenta como tu aporte.',
    );
    await tocar(find.text('Cancelar').last);
    await tocar(find.widgetWithText(FilledButton, 'Nuevo préstamo'));
    await tocar(find.text('Importar desde Excel o CSV'));
    await capturar(
      'Nuevo préstamo desde la plantilla',
      'Al soltar o elegir la plantilla llena, la app llena los datos (también el débito y la '
          'fecha tope) y revisa la tabla antes de guardar.',
    );
    await bajar(700);
    await capturar(
      'La tabla importada',
      'El resumen y las cuotas de la tabla del banco, listas para guardar.',
    );
    await tocar(find.widgetWithText(TextButton, 'Cancelar'));
    await irAlMenu(tester, 'Resumen');
    await tocar(find.descendant(of: find.byType(AppBar), matching: find.text('Casa Mirador')));
    await capturar('Resumen de Casa Mirador', 'Flujo de caja, resultado real y 12 meses.');
    await tocar(find.descendant(of: find.byType(AppBar), matching: find.text('Personal')));

    // ================= VENTANA ANGOSTA Y WINDOWS EN MODO CLARO =================
    tester.view.physicalSize = const Size(900, 1000);
    await irAlMenu(tester, 'Análisis');
    await elegirPreset('Últimos 12 meses');
    await alTope();
    await capturar('Ventana angosta: Análisis', 'Una sola columna; nada se corta.');
    await irAlMenu(tester, 'Inicio');
    await capturar('Ventana angosta: Inicio', 'Las cifras y los botones se acomodan.');
    tester.view.physicalSize = const Size(1400, 1000);
    // Hito 19: la app es siempre oscura (tipo Kali), aunque Windows use el modo claro.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    chequear(
      'Tema',
      'Con Windows en modo claro, la app sigue oscura',
      Theme.of(tester.element(find.byType(Scaffold).first)).brightness.name,
      Brightness.dark.name,
    );
    await irAlMenu(tester, 'Análisis');
    await elegirPreset('Este mes');
    await alTope();
    await capturar(
      'Windows en modo claro: Análisis',
      'La app mantiene su tema oscuro tipo Kali, sin verdes.',
    );
    tester.platformDispatcher.clearPlatformBrightnessTestValue();

    expect(tester.takeException(), isNull);
    await raton.removePointer();
    await cerrarAppDePrueba(tester, db);

    File(p.join(salida, 'resultados.json')).writeAsStringSync(
      const JsonEncoder.withIndent('  ')
          .convert({'fecha': hoy.iso, 'capturas': capturas, 'chequeos': chequeos}),
    );
    final fallidos = chequeos.where((c) => c['ok'] != true).toList();
    // ignore: avoid_print
    print(
      'Recorrido: ${capturas.length} capturas, ${chequeos.length} cifras comparadas, '
      '${fallidos.length} diferencias.',
    );
    for (final f in fallidos) {
      // ignore: avoid_print
      print(
        '  DIFERENCIA ${f['grupo']} · ${f['que']}: pantalla ${f['mostrado']} / SQL ${f['esperado']}',
      );
    }
    expect(fallidos, isEmpty);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
