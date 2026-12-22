import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/ids.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';

void main() {
  late AppDatabase db;
  late RepositorioPerfiles perfiles;
  var ahora = DateTime.utc(2026, 9, 28, 12);

  setUp(() async {
    db = AppDatabase.enMemoria();
    ahora = DateTime.utc(2026, 9, 28, 12);
    await RepositorioAjustes(db).guardar(ClavesAjuste.dispositivoId, 'PC-CASA');
    perfiles = RepositorioPerfiles(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<List<RegistroCambio>> cambios(String id) =>
      (db.select(db.registroCambios)
            ..where((r) => r.registroId.equals(id))
            ..orderBy([(r) => OrderingTerm(expression: r.id)]))
          .get();

  const gata = PerfilesCompanion(nombre: Value('Michi'), tipo: Value(TipoPerfil.mascota));

  test('insertar asigna id v7, marcas de tiempo y dispositivo', () async {
    final id = await perfiles.insertar(gata);
    final fila = (await perfiles.porId(id))!;
    expect(esUuidV7(id), isTrue);
    expect(fila.creadoEn, ahora.millisecondsSinceEpoch);
    expect(fila.actualizadoEn, ahora.millisecondsSinceEpoch);
    expect(fila.eliminadoEn, isNull);
    expect(fila.dispositivoId, 'PC-CASA');
  });

  test('los valores comunes que traiga la fila se ignoran', () async {
    final id = await perfiles.insertar(
      gata.copyWith(
        id: const Value('id-inventado'),
        creadoEn: const Value(1),
        dispositivoId: const Value('otro'),
      ),
    );
    final fila = (await perfiles.porId(id))!;
    expect(fila.id, isNot('id-inventado'));
    expect(fila.creadoEn, ahora.millisecondsSinceEpoch);
    expect(fila.dispositivoId, 'PC-CASA');
  });

  test('actualizar renueva actualizado_en y conserva creado_en', () async {
    final id = await perfiles.insertar(gata);
    ahora = ahora.add(const Duration(minutes: 5));
    expect(
      await perfiles.actualizar(id, const PerfilesCompanion(notas: Value('Gata negra'))),
      isTrue,
    );
    final fila = (await perfiles.porId(id))!;
    expect(fila.notas, 'Gata negra');
    expect(fila.nombre, 'Michi');
    expect(fila.actualizadoEn - fila.creadoEn, const Duration(minutes: 5).inMilliseconds);
  });

  test('el borrado suave oculta la fila de las consultas normales y se puede deshacer', () async {
    final id = await perfiles.insertar(gata);
    final antes = (await perfiles.vigentes()).length;

    expect(await perfiles.eliminar(id), isTrue);
    expect(await perfiles.porId(id), isNull);
    expect((await perfiles.vigentes()).length, antes - 1);
    expect((await perfiles.porId(id, incluirEliminados: true))?.eliminadoEn, isNotNull);
    expect(await perfiles.actualizar(id, const PerfilesCompanion(notas: Value('x'))), isFalse);
    expect(await perfiles.eliminar(id), isFalse, reason: 'ya estaba borrada');

    expect(await perfiles.restaurar(id), isTrue);
    expect(await perfiles.porId(id), isNotNull);
    expect(await perfiles.restaurar(id), isFalse, reason: 'ya estaba vigente');
  });

  test('observar vigentes emite de nuevo tras un borrado', () async {
    final id = await perfiles.insertar(gata);
    final emisiones = perfiles.observarVigentes().map((l) => l.length);
    final esperado = expectLater(emisiones, emitsInOrder([4, 3]));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await perfiles.eliminar(id);
    await esperado;
  });

  group('registro_cambios (triggers)', () {
    test('registra insert, update y borrado suave con su momento', () async {
      final id = await perfiles.insertar(gata);
      ahora = ahora.add(const Duration(seconds: 1));
      await perfiles.actualizar(id, const PerfilesCompanion(notas: Value('n')));
      ahora = ahora.add(const Duration(seconds: 1));
      await perfiles.eliminar(id);
      ahora = ahora.add(const Duration(seconds: 1));
      await perfiles.restaurar(id);

      final registro = await cambios(id);
      expect(registro.map((r) => r.operacion), ['insert', 'update', 'delete', 'update']);
      expect(registro.every((r) => r.tabla == 'perfiles'), isTrue);
      expect(registro.map((r) => r.momento), [
        for (var s = 0; s < 4; s++) DateTime.utc(2026, 9, 28, 12, 0, s).millisecondsSinceEpoch,
      ]);
    });

    test('las semillas también quedan registradas', () async {
      expect(await cambios(IdsSemilla.libroPersonal), hasLength(1));
    });

    test('funciona en todas las tablas de negocio', () async {
      final cuentas = RepositorioCuentas(db, reloj: () => ahora);
      final id = await cuentas.insertar(
        CuentasCompanion(
          libroId: Value(IdsSemilla.libroNegocio),
          nombre: const Value('Banco del negocio'),
          tipo: const Value(TipoCuenta.banco),
          fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
        ),
      );
      await cuentas.eliminar(id);
      expect((await cambios(id)).map((r) => (r.tabla, r.operacion)), [
        ('cuentas', 'insert'),
        ('cuentas', 'delete'),
      ]);
    });
  });

  test('repositorios de catálogo filtran por libro y respetan el orden', () async {
    final categorias = await RepositorioCategorias(db).delLibro(IdsSemilla.libroNegocio);
    expect(categorias, hasLength(13));
    expect(categorias.first.nombre, 'Servicios (luz, agua, internet)');
    expect((await RepositorioLibros(db).ordenados()).map((l) => l.nombre), [
      'Personal',
      'Casa Mirador',
    ]);
    expect(
      (await RepositorioCuentas(db).delLibro(IdsSemilla.libroPersonal)).single.nombre,
      'Efectivo',
    );
    expect(await RepositorioPersonas(db).vigentes(), hasLength(2));
  });

  test('sin dispositivo guardado, se crea uno y se reutiliza', () async {
    final otra = AppDatabase.enMemoria();
    addTearDown(otra.close);
    final repo = RepositorioPerfiles(otra);
    final a = (await repo.porId(await repo.insertar(gata)))!.dispositivoId;
    final b = (await repo.porId(await repo.insertar(gata)))!.dispositivoId;
    expect(esUuidV7(a), isTrue);
    expect(b, a);
    expect(await RepositorioAjustes(otra).leer(ClavesAjuste.dispositivoId), a);
  });
}
