import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/compartido/paleta_graficos.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/analisis/filtros_analisis.dart';
import 'package:jj_wallet/funciones/analisis/pantalla_analisis.dart';
import 'package:jj_wallet/funciones/inicio/pantalla_inicio.dart';
import 'package:jj_wallet/funciones/presupuesto/pantalla_presupuesto.dart';
import 'package:jj_wallet/funciones/registro/formulario_registro.dart';
import 'package:jj_wallet/motores/analisis.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';

import 'ayudantes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// Hito 18: el Inicio simple es la primera pantalla y sus cifras son las mismas de Cuentas,
/// Movimientos y Presupuesto; el tablero de análisis muestra lo mismo que SQL para cada libro y
/// cada filtro de fechas, y el filtro cruzado (tocar una categoría o cuenta) se aplica a todo.
void main() {
  late AppDatabase db;
  late String banco;
  late String ahorro;
  late String visa;
  late String cajaCasa;
  final personal = IdsSemilla.libroPersonal;
  final negocio = IdsSemilla.libroNegocio;
  final gasolina = idSemilla(0x1001);
  final restaurantes = idSemilla(0x1003);
  final limpieza = idSemilla(0x1201);
  final reservas = idSemilla(0x1301);
  // Presupuesto y Movimientos usan el mes real: las pruebas también.
  final hoy = DateTime.now();
  final mes = Periodo(hoy.year, hoy.month);
  // En el tablero, «este mes» llega hasta hoy: con el reloj en el día 20 entran todos los
  // movimientos de prueba del mes, corra la prueba el día que corra.
  final dia20 = relojProvider.overrideWithValue(() => DateTime(mes.anio, mes.mes, 20, 10));
  final hasta20 = mes.dia(20);

  setUp(() async {
    db = AppDatabase.enMemoria();
    final cuentas = RepositorioCuentas(db);
    Future<String> cuenta(String libro, String nombre, TipoCuenta tipo, int saldo) async =>
        (await cuentas.crear(
          CuentasCompanion(
            libroId: Value(libro),
            nombre: Value(nombre),
            tipo: Value(tipo),
            saldoInicial: Value(d(saldo)),
            fechaSaldoInicial: Value(Fecha(2020, 1, 1)),
            diaCorte: Value(tipo == TipoCuenta.tarjetaCredito ? 20 : null),
            diaPago: Value(tipo == TipoCuenta.tarjetaCredito ? 5 : null),
          ),
        )).valorOLanzar;
    banco = await cuenta(personal, 'Prisma', TipoCuenta.banco, 200000);
    ahorro = await cuenta(personal, 'Ahorro Minivan', TipoCuenta.ahorro, 30000);
    visa = await cuenta(personal, 'Visa', TipoCuenta.tarjetaCredito, 0);
    cajaCasa = await cuenta(negocio, 'Caja casa', TipoCuenta.banco, 0);
  });

  Future<void> movimiento(
    TipoMovimiento tipo,
    int centavos,
    String categoria,
    Fecha fecha, {
    String? origen,
    String? destino,
    String? libro,
  }) async => (await RepositorioMovimientos(db).registrar(
    NuevoMovimiento(
      libroId: libro ?? personal,
      tipo: tipo,
      fecha: fecha,
      monto: d(centavos),
      cuentaOrigenId: origen,
      cuentaDestinoId: destino,
      categoriaId: categoria,
      nota: 'Prueba $centavos',
    ),
  )).valorOLanzar;

  /// Movimientos de este mes, del anterior y de hace medio año, en los dos libros.
  Future<void> sembrarMovimientos() async {
    const ingreso = TipoMovimiento.ingreso;
    const gasto = TipoMovimiento.gasto;
    final sueldo = IdsSemilla.categoriaSueldo;
    await movimiento(ingreso, 250000, sueldo, mes.dia(1), destino: banco);
    await movimiento(gasto, 4000, gasolina, mes.dia(2), origen: banco);
    await movimiento(gasto, 2550, restaurantes, mes.dia(3), origen: visa);
    await movimiento(gasto, 1800, gasolina, mes.dia(4), origen: IdsSemilla.cuentaEfectivo);
    await movimiento(ingreso, 250000, sueldo, mes.anterior.dia(1), destino: banco);
    await movimiento(gasto, 3000, gasolina, mes.anterior.dia(15), origen: banco);
    await movimiento(gasto, 10000, restaurantes, mes.sumarMeses(-6).dia(10), origen: banco);
    await movimiento(ingreso, 120000, reservas, mes.dia(5), destino: cajaCasa, libro: negocio);
    await movimiento(gasto, 30000, limpieza, mes.dia(6), origen: cajaCasa, libro: negocio);
  }

  /// Suma escrita aparte, en SQL, para comparar con lo que muestra la pantalla.
  Future<Dinero> suma(
    String tipo,
    List<String> libros,
    RangoFechas rango, {
    String extra = '',
  }) async => d(
    (await db
            .customSelect(
              'SELECT COALESCE(SUM(monto), 0) AS v FROM movimientos WHERE eliminado_en IS NULL '
              "AND tipo = '$tipo' AND libro_id IN (${libros.map((l) => "'$l'").join(', ')}) "
              "AND fecha BETWEEN '${rango.desde.iso}' AND '${rango.hasta.iso}' $extra",
            )
            .getSingle())
        .read<int>('v'),
  );

  String texto(WidgetTester tester, Key clave) => tester.widget<Text>(find.byKey(clave)).data!;
  String kpi(WidgetTester tester, String titulo) => texto(tester, ValueKey('kpi_$titulo'));

  Future<void> tocar(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  /// Un libro en la barra de filtros del tablero (no en el selector de la barra superior).
  Finder libro(String nombre) =>
      find.descendant(of: find.byType(BarraFiltros), matching: find.text(nombre));

  Future<void> elegirPreset(WidgetTester tester, String preset) async {
    await tocar(tester, find.byKey(const Key('preset_periodo')));
    await tester.tap(find.text(preset).last);
    await tester.pumpAndSettle();
  }

  group('Inicio', () {
    testWidgets('es la primera pantalla y sus cifras coinciden con Cuentas, Movimientos y '
        'Presupuesto', (tester) async {
      await sembrarMovimientos();
      await RepositorioPresupuestos(db).fijar(gasolina, mes, d(10000));
      await abrirAppDePrueba(tester, db);
      expect(find.byType(PantallaInicio), findsOneWidget, reason: 'primera pantalla');

      // Tienes: bancos, ahorros y efectivo del libro Personal que controlan saldo (el efectivo de
      // la semilla no lo controla); la tarjeta va aparte, como deuda.
      final saldos = await RepositorioMovimientos(db).observarSaldos().first;
      expect(saldos, isNot(contains(IdsSemilla.cuentaEfectivo)));
      final tienes = saldos[banco]! + saldos[ahorro]!;
      expect(texto(tester, const Key('inicio_tienes')), tienes.formatear());
      expect(find.textContaining('Debes \$25.50 en tarjetas.'), findsOneWidget);

      final gastado = await suma('gasto', [personal], RangoFechas.mes(mes));
      expect(gastado, d(4000 + 2550 + 1800), reason: 'la prueba no es trivial');
      expect(texto(tester, const Key('inicio_gastaste')), gastado.formatear());
      expect(texto(tester, const Key('inicio_presupuesto')), r'$42.00');
      expect(find.text('Te queda del presupuesto'), findsOneWidget);
      // La línea del negocio va al final: se baja hasta verla.
      await tester.scrollUntilVisible(
        find.byKey(const Key('inicio_negocio')),
        300,
        scrollable: find
            .descendant(of: find.byType(PantallaInicio), matching: find.byType(Scrollable))
            .first,
      );
      expect(find.byKey(const Key('inicio_negocio')), findsOneWidget);
      expect(find.textContaining(r'Resultado $900.00'), findsOneWidget);

      await irAlMenu(tester, 'Movimientos');
      expect(texto(tester, const Key('total_gastos')), 'Gastos: ${gastado.formatear()}');
      await irAlMenu(tester, 'Presupuesto');
      expect(texto(tester, const Key('disponible_mes')), r'$42.00');
      await irAlMenu(tester, 'Cuentas');
      expect(find.textContaining('saldo ${saldos[banco]!.formatear()}'), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('pasarse del presupuesto se dice en palabras y en rojo', (tester) async {
      await sembrarMovimientos();
      await RepositorioPresupuestos(db).fijar(gasolina, mes, d(5000));
      await abrirAppDePrueba(tester, db);
      expect(find.text('Te pasaste del presupuesto'), findsOneWidget);
      expect(texto(tester, const Key('inicio_presupuesto')), r'$8.00');
      final valor = tester.widget<Text>(find.byKey(const Key('inicio_presupuesto')));
      final tema = Theme.of(tester.element(find.byType(PantallaInicio)));
      expect(valor.style?.color, tema.colorScheme.error);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('sin presupuesto invita a ponerlo; los botones grandes abren el registro', (
      tester,
    ) async {
      await abrirAppDePrueba(tester, db);
      expect(find.text('Aún no tienes presupuesto para este mes.'), findsOneWidget);
      expect(texto(tester, const Key('inicio_gastaste')), r'$0.00');

      await tocar(tester, find.byKey(const Key('inicio_registrar_ingreso')));
      expect(find.byType(FormularioRegistro), findsOneWidget);
      expect(
        tester
            .widget<SegmentedButton<TipoMovimiento>>(find.byType(SegmentedButton<TipoMovimiento>))
            .selected,
        {TipoMovimiento.ingreso},
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tocar(tester, find.byKey(const Key('inicio_registrar_gasto')));
      expect(
        tester
            .widget<SegmentedButton<TipoMovimiento>>(find.byType(SegmentedButton<TipoMovimiento>))
            .selected,
        {TipoMovimiento.gasto},
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      await tocar(tester, find.text('Poner presupuesto'));
      expect(find.byType(PantallaPresupuesto), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });
  });

  group('Análisis', () {
    testWidgets('las cifras coinciden con SQL para cada libro y periodo', (tester) async {
      await sembrarMovimientos();
      await abrirAppDePrueba(tester, db, reemplazos: [dia20]);
      await tocar(tester, find.byKey(const Key('inicio_ver_analisis')));
      expect(find.byType(PantallaAnalisis), findsOneWidget);

      Future<void> comprobar(List<String> libros, RangoFechas rango, String caso) async {
        final ingresos = await suma('ingreso', libros, rango);
        final gastos = await suma('gasto', libros, rango);
        expect(kpi(tester, 'Ingresos'), ingresos.formatear(), reason: '$caso: ingresos');
        expect(kpi(tester, 'Gastos'), gastos.formatear(), reason: '$caso: gastos');
        expect(
          kpi(tester, 'Gasto por día'),
          gastos.porFraccion(1, rango.dias).formatear(),
          reason: '$caso: gasto diario',
        );
        expect(
          texto(tester, const Key('rango_analisis')),
          startsWith('Del ${rango.desde.corta} al ${rango.hasta.corta}'),
          reason: caso,
        );
      }

      final esteMes = RangoFechas(mes.primerDia, hasta20);
      await comprobar([personal], esteMes, 'Personal, este mes');
      expect(
        texto(tester, const Key('rango_analisis')),
        contains(
          '(hasta hoy) · se compara con ${mes.anterior.primerDia.corta} – '
          '${mes.anterior.dia(20).corta}',
        ),
      );
      expect(kpi(tester, 'Tasa de ahorro'), porcentaje((250000 - 8350) * 10000 ~/ 250000));
      expect(find.byKey(const ValueKey('kpi_Flujo de caja')), findsNothing);

      await tocar(tester, libro('Ambos'));
      await comprobar([personal, negocio], esteMes, 'Ambos, este mes');
      expect(kpi(tester, 'Resultado'), d(370000 - 38350).formatear());
      expect(find.byKey(const ValueKey('kpi_Flujo de caja')), findsOneWidget);

      await tocar(tester, libro('Casa Mirador'));
      await comprobar([negocio], esteMes, 'Casa Mirador, este mes');

      await tocar(tester, libro('Personal'));
      await elegirPreset(tester, 'Mes anterior');
      await comprobar([personal], RangoFechas.mes(mes.anterior), 'Personal, mes anterior');

      await elegirPreset(tester, 'Últimos 12 meses');
      await comprobar(
        [personal],
        RangoFechas(mes.sumarMeses(-11).primerDia, hasta20),
        'Personal, 12 meses',
      );
      expect(find.text('Ingresos y gastos por mes'), findsOneWidget);

      await elegirPreset(tester, 'Este año');
      await comprobar(
        [personal],
        RangoFechas(Fecha(mes.anio, 1, 1), hasta20),
        'Personal, este año',
      );
      expect(
        texto(tester, const Key('rango_analisis')),
        endsWith(
          'se compara con 01/01/${mes.anio - 1} – ${Periodo(mes.anio - 1, mes.mes).dia(20).corta}',
        ),
        reason: 'el año se compara con el mismo tramo del año anterior',
      );

      await elegirPreset(tester, 'Un mes…');
      for (var i = 0; i < 6; i++) {
        await tocar(tester, find.byTooltip('Anterior'));
      }
      await comprobar([personal], RangoFechas.mes(mes.sumarMeses(-6)), 'Personal, hace 6 meses');
      expect(kpi(tester, 'Gastos'), r'$100.00', reason: 'la prueba no es trivial');
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('tocar una categoría o una cuenta filtra todo el tablero', (tester) async {
      await sembrarMovimientos();
      await abrirAppDePrueba(tester, db, reemplazos: [dia20]);
      await irAlMenu(tester, 'Análisis');
      await elegirPreset(tester, 'Últimos 12 meses');
      final rango = RangoFechas(mes.sumarMeses(-11).primerDia, hasta20);

      await tocar(tester, find.byKey(ValueKey('leyenda_$gasolina')));
      expect(find.text('Categoría: Gasolina'), findsOneWidget);
      final soloGasolina = "AND categoria_id = '$gasolina'";
      expect(
        kpi(tester, 'Gastos'),
        (await suma('gasto', [personal], rango, extra: soloGasolina)).formatear(),
      );
      expect(
        find.byKey(const ValueKey('kpi_Ingresos')),
        findsNothing,
        reason: 'con una categoría de gasto, solo hay cifras de gasto',
      );
      expect(find.byKey(const ValueKey('kpi_Balance')), findsNothing);
      expect(find.byKey(const Key('grafico_balance')), findsNothing);
      expect(find.byKey(ValueKey('leyenda_$restaurantes')), findsNothing);

      await tocar(tester, find.byKey(ValueKey('barra_$banco')));
      expect(find.text('Cuenta: Prisma'), findsOneWidget);
      expect(
        kpi(tester, 'Gastos'),
        (await suma(
          'gasto',
          [personal],
          rango,
          extra: "$soloGasolina AND cuenta_origen_id = '$banco'",
        )).formatear(),
      );

      await tocar(tester, find.byTooltip('Quitar el filtro de categoría'));
      expect(find.byKey(const Key('filtro_categoria')), findsNothing);
      final soloBanco = "AND (cuenta_origen_id = '$banco' OR cuenta_destino_id = '$banco')";
      expect(
        kpi(tester, 'Gastos'),
        (await suma('gasto', [personal], rango, extra: soloBanco)).formatear(),
      );
      expect(
        kpi(tester, 'Ingresos'),
        (await suma('ingreso', [personal], rango, extra: soloBanco)).formatear(),
      );

      // Cambiar de libro quita los filtros cruzados.
      await tocar(tester, libro('Ambos'));
      expect(find.byKey(const Key('filtro_cuenta')), findsNothing);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('los gráficos tienen su tabla y los gastos más grandes', (tester) async {
      await sembrarMovimientos();
      await abrirAppDePrueba(tester, db, reemplazos: [dia20]);
      await irAlMenu(tester, 'Análisis');
      final barras = find.byKey(const Key('grafico_ingresos_gastos'));
      await tocar(tester, find.descendant(of: barras, matching: find.byTooltip('Ver como tabla')));
      expect(find.descendant(of: barras, matching: find.text('Total')), findsOneWidget);
      expect(find.descendant(of: barras, matching: find.text(d(250000).formatear())), findsWidgets);

      final mayores = find.byKey(const Key('tabla_mayores_gastos'));
      expect(find.descendant(of: mayores, matching: find.text('Prueba 4000')), findsOneWidget);
      expect(find.descendant(of: mayores, matching: find.text('Visa')), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('sin movimientos muestra un aviso claro', (tester) async {
      await abrirAppDePrueba(tester, db);
      await irAlMenu(tester, 'Análisis');
      expect(find.byKey(const Key('analisis_vacio')), findsOneWidget);
      expect(find.text('No hay ingresos ni gastos en estas fechas.'), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('en una ventana angosta y en tema oscuro se dibuja sin errores', (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await sembrarMovimientos();
      await abrirAppDePrueba(tester, db);
      tester.view.physicalSize = const Size(900, 1000);
      await tester.pumpAndSettle();
      await irAlMenu(tester, 'Análisis');
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('grafico_categorias')), findsOneWidget);
      await elegirPreset(tester, 'Últimos 12 meses');
      expect(tester.takeException(), isNull);
      await irAlMenu(tester, 'Inicio');
      expect(tester.takeException(), isNull);
      await cerrarAppDePrueba(tester, db);
    });
  });
}
