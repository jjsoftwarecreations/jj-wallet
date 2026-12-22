import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.enMemoria());
  tearDown(() => db.close());

  Future<List<String>> nombres(String tipo) async => [
    for (final fila
        in await db
            .customSelect(
              "SELECT name FROM sqlite_master WHERE type = ? AND name NOT LIKE 'sqlite_%' ORDER BY name",
              variables: [Variable(tipo)],
            )
            .get())
      fila.read<String>('name'),
  ];

  const tablasDeNegocio = [
    'atajos',
    'categorias',
    'compras_diferidas',
    'cuentas',
    'cuotas_diferidas',
    'cuotas_prestamo',
    'libros',
    'metas_ahorro',
    'movimientos',
    'ocurrencias_checklist',
    'pagos_recurrentes',
    'perfiles',
    'personas',
    'prestamos',
    'presupuestos',
    'rol_conceptos',
    'roles_anuales',
  ];

  test('crea las 19 tablas de la sección 6', () async {
    expect(await nombres('table'), [...tablasDeNegocio, 'ajustes', 'registro_cambios']..sort());
  });

  test('todas las tablas de negocio tienen las columnas de sincronización', () async {
    for (final tabla in tablasDeNegocio) {
      final columnas = {
        for (final c in await db.customSelect('PRAGMA table_info($tabla)').get())
          c.read<String>('name'): c.read<int>('notnull'),
      };
      expect(columnas['id'], 1, reason: tabla);
      expect(columnas['creado_en'], 1, reason: tabla);
      expect(columnas['actualizado_en'], 1, reason: tabla);
      expect(columnas['eliminado_en'], 0, reason: '$tabla: eliminado_en admite NULL');
      expect(columnas['dispositivo_id'], 1, reason: tabla);
    }
  });

  test('crea los índices mínimos de la sección 6', () async {
    expect(
      await nombres('index'),
      containsAll([
        'movimientos_libro_fecha',
        'movimientos_categoria_fecha',
        'movimientos_cuenta_origen',
        'movimientos_cuenta_destino',
        'cuotas_prestamo_numero',
        'ocurrencias_checklist_periodo',
      ]),
    );
  });

  test('un trigger de insert y otro de update por cada tabla de negocio', () async {
    final triggers = await nombres('trigger');
    expect(triggers, hasLength(tablasDeNegocio.length * 2));
    for (final tabla in tablasDeNegocio) {
      expect(triggers, containsAll(['${tabla}_cambios_insert', '${tabla}_cambios_update']));
    }
    expect(db.tablasSincronizadas.map((t) => t.actualTableName).toSet(), tablasDeNegocio.toSet());
  });

  test('las claves foráneas están activas', () async {
    final fila = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(fila.read<int>('foreign_keys'), 1);
    await expectLater(
      db.customStatement(
        'INSERT INTO cuentas (id, creado_en, actualizado_en, dispositivo_id, libro_id, nombre, tipo, '
        "fecha_saldo_inicial) VALUES ('x', 0, 0, 'd', 'libro-que-no-existe', 'C', 'banco', "
        "'2026-09-28')",
      ),
      throwsA(anything),
    );
  });

  group('las restricciones CHECK rechazan datos inválidos', () {
    var siguiente = 0;
    Future<void> movimiento({
      String tipo = 'gasto',
      String fecha = '2026-09-28',
      int monto = 100,
    }) => db.customStatement(
      'INSERT INTO movimientos (id, creado_en, actualizado_en, dispositivo_id, libro_id, tipo, '
      "fecha, monto) VALUES ('m${siguiente++}', 0, 0, 'd', "
      "'${IdsSemilla.libroPersonal}', '$tipo', '$fecha', $monto)",
    );

    test('un movimiento válido se acepta', () async {
      await movimiento();
      await movimiento(tipo: 'pago_capital');
      await movimiento(tipo: 'ajuste', monto: -500);
    });

    test('tipo desconocido', () async {
      await expectLater(movimiento(tipo: 'regalo'), throwsA(anything));
    });

    test('fecha con otro formato', () async {
      await expectLater(movimiento(fecha: '28/09/2026'), throwsA(anything));
      await expectLater(movimiento(fecha: '2026-9-28'), throwsA(anything));
    });

    test('monto cero o negativo fuera de un ajuste', () async {
      await expectLater(movimiento(monto: 0), throwsA(anything));
      await expectLater(movimiento(monto: -100), throwsA(anything));
    });

    test('día de corte fuera de 1 a 31', () async {
      await expectLater(
        db.customStatement(
          'INSERT INTO cuentas (id, creado_en, actualizado_en, dispositivo_id, libro_id, nombre, '
          "tipo, fecha_saldo_inicial, dia_corte) VALUES ('t', 0, 0, 'd', "
          "'${IdsSemilla.libroPersonal}', 'Visa', 'tarjeta_credito', '2026-09-28', 32)",
        ),
        throwsA(anything),
      );
    });
  });

  test('los montos y enumeraciones se leen con sus tipos del dominio', () async {
    final efectivo = await (db.select(
      db.cuentas,
    )..where((c) => c.id.equals(IdsSemilla.cuentaEfectivo))).getSingle();
    expect(efectivo.saldoInicial.centavos, 0);
    expect(efectivo.tipo.codigo, 'efectivo');
    expect(efectivo.controlaSaldo, isFalse);
    final crudo = await db
        .customSelect(
          'SELECT tipo, saldo_inicial FROM cuentas WHERE id = ?',
          variables: [Variable(IdsSemilla.cuentaEfectivo)],
        )
        .getSingle();
    expect(crudo.read<String>('tipo'), 'efectivo');
    expect(crudo.read<int>('saldo_inicial'), 0);
  });
}
