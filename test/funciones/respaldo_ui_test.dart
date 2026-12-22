import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/controlador_sesion.dart';
import 'package:jj_wallet/app/enrutador.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/exportar_csv.dart';
import 'package:jj_wallet/funciones/respaldo/acciones_respaldo.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';

import 'ayudantes.dart';

void main() {
  late AppDatabase db;

  group('pantallas', () {
    setUp(() => db = AppDatabase.enMemoria());

    testWidgets('Inicio recuerda crear un respaldo si nunca se hizo', (tester) async {
      await abrirAppDePrueba(tester, db);
      expect(find.byKey(const Key('recordatorio_respaldo')), findsOneWidget);
      expect(find.text('Aún no has creado un respaldo'), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('con un respaldo de hace más de 7 días, lo recuerda con los días', (tester) async {
      await RepositorioAjustes(db)
          .registrarRespaldo(DateTime.now().subtract(const Duration(days: 9)));
      await abrirAppDePrueba(tester, db);
      expect(find.text('Tu último respaldo fue hace 9 días'), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('con un respaldo reciente no hay recordatorio; Ajustes lo informa', (tester) async {
      await RepositorioAjustes(db)
          .registrarRespaldo(DateTime.now().subtract(const Duration(days: 2)));
      await abrirAppDePrueba(tester, db);
      expect(find.byKey(const Key('recordatorio_respaldo')), findsNothing);

      await irAlMenu(tester, 'Ajustes');
      expect(find.text('Respaldo y exportación'), findsOneWidget);
      expect(find.textContaining('Último respaldo: hace 2 días'), findsOneWidget);
      expect(find.text('Exportar movimientos a CSV'), findsOneWidget);
      await cerrarAppDePrueba(tester, db);
    });

    testWidgets('exportar a CSV avisa que el archivo no está cifrado', (tester) async {
      await abrirAppDePrueba(tester, db);
      await irAlMenu(tester, 'Ajustes');
      await tester.tap(find.text('Exportar movimientos a CSV'));
      await tester.pumpAndSettle();
      expect(find.text(avisoCsvSinCifrar), findsOneWidget);
      await tester.tap(find.text('Exportar…'));
      await tester.pumpAndSettle();
      expect(find.text('Archivo sin cifrar'), findsOneWidget);
      expect(find.textContaining('NO está cifrado'), findsWidgets);
      await tester.tap(find.text('Cancelar').last);
      await tester.pumpAndSettle();
      await cerrarAppDePrueba(tester, db);
    });
  });

  test(
    '«Restaurar un respaldo» se alcanza sin configurar y con la app bloqueada, nunca abierta',
    () {
      expect(redirigir(const SinConfigurar(hayBaseHuerfana: false), Rutas.restaurar), isNull);
      expect(redirigir(const Bloqueada(), Rutas.restaurar), isNull);
      expect(redirigir(const ErrorCarpeta('x'), Rutas.restaurar), Rutas.estado);
    },
  );

  test('«hace cuánto» en palabras', () {
    final ahora = DateTime(2026, 9, 28, 10);
    expect(haceCuanto(DateTime(2026, 9, 28, 8), ahora), 'hoy');
    expect(haceCuanto(DateTime(2026, 9, 27, 23), ahora), 'ayer');
    expect(haceCuanto(DateTime(2026, 9, 18), ahora), 'hace 10 días');
  });
}
