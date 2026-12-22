import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/ids.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.enMemoria());
  tearDown(() => db.close());

  Future<Map<String, int>> conteos() async => {
    for (final t in db.tablasSincronizadas)
      t.actualTableName:
          (await db.customSelect('SELECT count(*) AS n FROM ${t.actualTableName}').getSingle())
              .read<int>('n'),
  };

  Future<List<String>> categorias(String libroId, TipoCategoria tipo) async => [
    for (final c
        in await (db.select(db.categorias)
              ..where((c) => c.libroId.equals(libroId) & c.tipo.equals(tipo.codigo))
              ..orderBy([(c) => OrderingTerm(expression: c.orden)]))
            .get())
      c.nombre,
  ];

  test('al crear la base se cargan las semillas de la sección 6', () async {
    final libros = await db.select(db.libros).get();
    expect(libros.map((l) => (l.nombre, l.tipo)), [
      ('Personal', TipoLibro.personal),
      ('Casa Mirador', TipoLibro.negocio),
    ]);
    final personas = await db.select(db.personas).get();
    expect(personas.map((p) => (p.nombre, p.esTitular)), [('Titular', true), ('Pareja', false)]);
    final perfiles = await db.select(db.perfiles).get();
    expect(perfiles.map((p) => (p.nombre, p.tipo)), [
      ('Luna', TipoPerfil.mascota),
      ('Bolita', TipoPerfil.mascota),
      ('Minivan Familiar', TipoPerfil.vehiculo),
    ]);
    final cuentas = await db.select(db.cuentas).get();
    expect(cuentas.single.nombre, 'Efectivo');
    expect(cuentas.single.libroId, IdsSemilla.libroPersonal);
    expect(cuentas.single.controlaSaldo, isFalse);
  });

  test('categorías exactas de ambos libros', () async {
    expect(await categorias(IdsSemilla.libroPersonal, TipoCategoria.gasto), [
      'Gasolina',
      'Transporte',
      'Restaurantes',
      'Supermercado',
      'Casa y hogar',
      'Servicios básicos',
      'Internet y teléfono',
      'Mascotas',
      'Vehículo',
      'Salud',
      'Cuidado personal',
      'Pareja',
      'Entretenimiento',
      'Ropa',
      'Educación',
      'Comisiones bancarias',
      'Intereses de tarjeta',
      'Otros',
    ]);
    expect(await categorias(IdsSemilla.libroPersonal, TipoCategoria.ingreso), [
      'Sueldo',
      'Bonos y compensaciones',
      'Otros ingresos',
    ]);
    expect(await categorias(IdsSemilla.libroNegocio, TipoCategoria.gasto), [
      'Servicios (luz, agua, internet)',
      'Limpieza y lavandería',
      'Insumos y amenities',
      'Mantenimiento y reparaciones',
      'Mobiliario y equipamiento',
      'Comisiones de plataforma',
      'Impuestos y permisos',
      'Intereses y seguros del préstamo',
      'Marketing',
      'Otros',
    ]);
    expect(await categorias(IdsSemilla.libroNegocio, TipoCategoria.ingreso), [
      'Reservas en plataformas',
      'Reservas directas',
      'Otros ingresos',
    ]);
  });

  test('ejecutar las semillas dos veces no duplica nada', () async {
    final antes = await conteos();
    await sembrar(db);
    await sembrar(db);
    expect(await conteos(), antes);
    expect(antes['categorias'], 34);
  });

  test('volver a sembrar no deshace ediciones de la persona ni revive lo que borró', () async {
    await (db.update(db.categorias)..where((c) => c.id.equals(idSemilla(0x1001)))).write(
      const CategoriasCompanion(nombre: Value('Combustible')),
    );
    await (db.update(db.perfiles)..where((p) => p.id.equals(idSemilla(0x0302)))).write(
      const PerfilesCompanion(eliminadoEn: Value(1)),
    );
    await sembrar(db);
    final gasolina = await (db.select(
      db.categorias,
    )..where((c) => c.id.equals(idSemilla(0x1001)))).getSingle();
    expect(gasolina.nombre, 'Combustible');
    final bolita = await (db.select(
      db.perfiles,
    )..where((p) => p.id.equals(idSemilla(0x0302)))).getSingle();
    expect(bolita.eliminadoEn, isNotNull);
  });

  test(
    'las semillas usan ids UUID v7 fijos y los ids conocidos apuntan a la fila correcta',
    () async {
      for (final t in db.tablasSincronizadas) {
        final ids = await db.customSelect('SELECT id FROM ${t.actualTableName}').get();
        for (final fila in ids) {
          expect(esUuidV7(fila.read<String>('id')), isTrue, reason: t.actualTableName);
        }
      }
      Future<String> nombreCategoria(String id) async =>
          (await (db.select(db.categorias)..where((c) => c.id.equals(id))).getSingle()).nombre;
      expect(await nombreCategoria(IdsSemilla.categoriaInteresesTarjeta), 'Intereses de tarjeta');
      expect(
        await nombreCategoria(IdsSemilla.categoriaInteresesPrestamo),
        'Intereses y seguros del préstamo',
      );
    },
  );
}
