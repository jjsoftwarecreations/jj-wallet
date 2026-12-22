import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/exportar_csv.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';

void main() {
  late AppDatabase db;
  late List<Movimiento> movimientos;
  late Map<String, String> categorias;
  late Map<String, String> cuentas;
  late Map<String, String> perfiles;
  late Map<String, String> personas;

  setUp(() async {
    db = AppDatabase.enMemoria();
    final banco = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Prisma ahorros'),
        tipo: const Value(TipoCuenta.banco),
        saldoInicial: const Value(Dinero.centavos(100000)),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
      ),
    )).valorOLanzar;
    final repo = RepositorioMovimientos(db);
    await repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 9, 15),
        monto: const Dinero.centavos(123456),
        cuentaOrigenId: banco,
        categoriaId: idSemilla(0x100F), // Educación
        perfilId: idSemilla(0x0301),
        nota: 'matrícula, 1.er pago "mañana"',
      ),
    );
    await repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.transferencia,
        fecha: Fecha(2026, 9, 2),
        monto: const Dinero.centavos(4000),
        cuentaOrigenId: banco,
        cuentaDestinoId: IdsSemilla.cuentaEfectivo,
      ),
    );
    await repo.ajustarAlSaldoReal(banco, const Dinero.centavos(97000), fecha: Fecha(2026, 9, 30));
    await repo.registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 10, 1),
        monto: const Dinero.centavos(100),
        cuentaOrigenId: banco,
        categoriaId: idSemilla(0x1001),
      ),
    );
    movimientos = await repo.entreFechas(
      IdsSemilla.libroPersonal,
      Fecha(2026, 9, 1),
      Fecha(2026, 9, 30),
    );
    categorias = {for (final c in await db.select(db.categorias).get()) c.id: c.nombre};
    cuentas = {for (final c in await db.select(db.cuentas).get()) c.id: c.nombre};
    perfiles = {for (final p in await db.select(db.perfiles).get()) p.id: p.nombre};
    personas = {for (final p in await db.select(db.personas).get()) p.id: p.nombre};
  });
  tearDown(() => db.close());

  String csv(SeparadorCsv separador) => movimientosACsv(
    movimientos,
    categorias: categorias,
    cuentas: cuentas,
    perfiles: perfiles,
    personas: personas,
    separador: separador,
  );

  test('el rango de fechas es inclusivo y va del más antiguo al más reciente', () {
    expect(movimientos.map((m) => m.fecha.iso), ['2026-09-02', '2026-09-15', '2026-09-30']);
  });

  test('UTF-8 con BOM, fin de línea de Windows y tildes intactas', () {
    final texto = csv(SeparadorCsv.coma);
    expect(texto.startsWith('﻿'), isTrue, reason: 'Excel necesita el BOM para las tildes');
    final bytes = utf8.encode(texto);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(texto, contains('\r\n'));
    expect(texto, contains('Categoría'));
    expect(texto, contains('Educación'));
    expect(texto, contains('Prisma ahorros'));
  });

  test('con coma: montos con punto decimal y comillas donde hace falta', () {
    final filas = Csv().decode(csv(SeparadorCsv.coma).substring(1));
    expect(filas.first, [
      'Fecha',
      'Tipo',
      'Categoría',
      'Cuenta origen',
      'Cuenta destino',
      'Perfil',
      'Persona',
      'Monto',
      'Nota',
    ]);
    expect(filas[1].map((c) => '$c'), [
      '2026-09-02',
      'Transferencia',
      '',
      'Prisma ahorros',
      'Efectivo',
      '',
      '',
      '40.00',
      '',
    ]);
    expect(filas[2].map((c) => '$c'), [
      '2026-09-15',
      'Gasto',
      'Educación',
      'Prisma ahorros',
      '',
      'Luna',
      '',
      '1234.56',
      'matrícula, 1.er pago "mañana"',
    ]);
    expect('${filas[3][1]}|${filas[3][4]}|${filas[3][7]}', 'Ajuste|Prisma ahorros|1244.56');
  });

  test('por defecto usa punto y coma, que es lo que lee Excel en español', () {
    expect(
      movimientosACsv(
        movimientos,
        categorias: categorias,
        cuentas: cuentas,
        perfiles: perfiles,
        personas: personas,
      ),
      csv(SeparadorCsv.puntoYComa),
    );
  });

  test('con punto y coma: montos con coma decimal', () {
    final texto = csv(SeparadorCsv.puntoYComa);
    final filas = Csv(fieldDelimiter: ';').decode(texto.substring(1));
    expect('${filas[2][7]}', '1234,56');
    expect('${filas[3][7]}', '1244,56');
    expect(texto.split('\r\n').first, contains('Fecha;Tipo;Categoría'));
  });

  test('montos para CSV', () {
    expect(montoParaCsv(const Dinero.centavos(5), '.'), '0.05');
    expect(montoParaCsv(const Dinero.centavos(-123456789), ','), '-1234567,89');
    expect(avisoCsvSinCifrar, contains('NO está cifrado'));
  });
}
