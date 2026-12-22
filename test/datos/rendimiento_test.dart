// Mide tiempos: se corre aparte (ver dart_test.yaml).
@Tags(['rendimiento'])
library;

import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/motores/analisis.dart';
import 'package:jj_wallet/repositorios/repositorio_checklist.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

import 'movimientos_de_prueba.dart';

/// Límite del Hito 11: el dashboard carga en menos de 300 ms con 10.000 movimientos. El tablero
/// de análisis (Hito 18) se mide con el mismo límite.
const limite = Duration(milliseconds: 300);

void main() {
  late Directory carpeta;
  late AppDatabase db;
  final actual = Periodo(2026, 9);

  setUpAll(() async {
    carpeta = await Directory.systemTemp.createTemp('jj_wallet_rendimiento_');
    final llave = Uint8List.fromList(List<int>.generate(32, (i) => i * 7 % 256));
    final archivo = File('${carpeta.path}${Platform.pathSeparator}jj_wallet.db');
    // Misma base que usa la app: cifrada, en disco y en su propio isolate.
    db = AppDatabase.cifrada(archivo, llave);
    final cuentas = await crearCuentasDePrueba(db, Fecha(2024, 10, 1));
    await sembrarMovimientos(db, cuentas, cantidad: 10000, desde: Periodo(2024, 10), meses: 24);

    final presupuestos = RepositorioPresupuestos(db);
    for (final categoria in gastosPersonal.take(8)) {
      await presupuestos.fijar(categoria, Periodo(2025, 1), const Dinero.unidades(250));
    }
    final metas = RepositorioMetas(db);
    for (final cuenta in [cuentas.ahorro, cuentas.banco]) {
      await metas.crear(
        MetasAhorroCompanion(
          nombre: Value('Meta $cuenta'),
          cuentaId: Value(cuenta),
          objetivo: const Value(Dinero.unidades(10000)),
        ),
      );
    }
    final pagos = RepositorioPagosRecurrentes(db, reloj: () => DateTime(2026, 1, 1));
    for (final (i, categoria) in gastosPersonal.take(10).indexed) {
      await pagos.crear(
        PagosRecurrentesCompanion(
          libroId: Value(IdsSemilla.libroPersonal),
          nombre: Value('Pago $i'),
          monto: const Value(Dinero.unidades(20)),
          cuentaOrigenId: Value(cuentas.banco),
          categoriaId: Value(categoria),
        ),
      );
    }
    await RepositorioChecklist(db).generar(actual);
  });

  tearDownAll(() async {
    await db.close();
    await carpeta.delete(recursive: true);
  });

  Future<Duration> medir(Future<void> Function() carga) async {
    final reloj = Stopwatch()..start();
    await carga();
    return reloj.elapsed;
  }

  test('con 10.000 movimientos, el resumen del mes carga en menos de 300 ms', () async {
    final reportes = RepositorioReportes(db, reloj: () => DateTime(2026, 9, 15));
    final cantidad = await db.movimientos.count().getSingle();
    expect(cantidad, greaterThanOrEqualTo(10000));

    // La primera carga (sin consultas preparadas ni caché) es la que ve la persona al abrir el
    // panel.
    final primera = await medir(() => reportes.resumenDelMes(actual));
    final siguientes = [
      for (var i = 0; i < 5; i++) await medir(() => reportes.resumenDelMes(actual)),
    ];
    final perfiles = await medir(() => reportes.costosDePerfiles(actual));
    // ignore: avoid_print
    print(
      'Resumen: primera ${primera.inMilliseconds} ms, luego '
      '${siguientes.map((d) => d.inMilliseconds).join('/')} ms; '
      'perfiles ${perfiles.inMilliseconds} ms',
    );
    expect(primera, lessThan(limite));
    expect(siguientes, everyElement(lessThan(limite)));
    expect(perfiles, lessThan(limite));

    final resumen = await reportes.resumenDelMes(actual);
    expect(resumen.porCategoria, isNotEmpty);
    expect(resumen.metas, hasLength(2));
    expect(resumen.checklist, hasLength(10));
  });

  test(
    'con 10.000 movimientos, el tablero de 12 meses de ambos libros carga en menos de 300 ms',
    () async {
      final reportes = RepositorioReportes(db);
      // El caso más pesado: dos años de movimientos (12 meses y los 12 anteriores) de ambos libros.
      final filtro = FiltroAnalisis(
        libros: LibrosAnalisis.ambos,
        rango: RangoFechas.meses(actual.sumarMeses(-11), actual),
      );
      final primera = await medir(() => reportes.tablero(filtro));
      final siguientes = [for (var i = 0; i < 5; i++) await medir(() => reportes.tablero(filtro))];
      final porCategoria = await medir(
        () => reportes.tablero(filtro.copiar(categoriaId: () => gastosPersonal.first)),
      );
      // ignore: avoid_print
      print(
        'Tablero: primera ${primera.inMilliseconds} ms, luego '
        '${siguientes.map((d) => d.inMilliseconds).join('/')} ms; '
        'con filtro de categoría ${porCategoria.inMilliseconds} ms',
      );
      expect(primera, lessThan(limite));
      expect(siguientes, everyElement(lessThan(limite)));
      expect(porCategoria, lessThan(limite));

      final tablero = await reportes.tablero(filtro);
      expect(tablero.actual.serie, hasLength(12));
      expect(tablero.actual.gastos.esPositivo, isTrue);
      expect(tablero.anterior.gastos.esPositivo, isTrue);
    },
  );
}
