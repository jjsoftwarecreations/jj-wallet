import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/ids.dart';
import 'package:jj_wallet/core/resultado.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';

void main() {
  late AppDatabase db;
  late RepositorioCuentas cuentas;
  late RepositorioCategorias categorias;
  late RepositorioPerfiles perfiles;
  late RepositorioAtajos atajos;

  setUp(() {
    db = AppDatabase.enMemoria();
    cuentas = RepositorioCuentas(db);
    categorias = RepositorioCategorias(db);
    perfiles = RepositorioPerfiles(db);
    atajos = RepositorioAtajos(db);
  });
  tearDown(() => db.close());

  String codigo<T>(Resultado<T> r) => r.errorONulo!.codigo;

  CuentasCompanion cuenta(
    String nombre, {
    TipoCuenta tipo = TipoCuenta.banco,
    String? libro,
    int? corte,
    int? pago,
  }) => CuentasCompanion(
    libroId: Value(libro ?? IdsSemilla.libroPersonal),
    nombre: Value(nombre),
    tipo: Value(tipo),
    saldoInicial: const Value(Dinero.centavos(123456)),
    fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
    diaCorte: Value(corte),
    diaPago: Value(pago),
  );

  /// Movimiento mínimo que usa una categoría, cuenta o perfil.
  Future<String> movimiento({String? categoria, String? cuentaOrigen, String? perfil}) async {
    final id = nuevoId();
    await db
        .into(db.movimientos)
        .insert(
          MovimientosCompanion.insert(
            id: id,
            creadoEn: 0,
            actualizadoEn: 0,
            dispositivoId: 'prueba',
            libroId: IdsSemilla.libroPersonal,
            tipo: TipoMovimiento.gasto,
            fecha: Fecha(2026, 9, 28),
            monto: const Dinero.centavos(1500),
            categoriaId: Value(categoria),
            cuentaOrigenId: Value(cuentaOrigen),
            perfilId: Value(perfil),
          ),
        );
    return id;
  }

  group('cuentas', () {
    test('crear una cuenta bancaria real con saldo inicial', () async {
      final id = (await cuentas.crear(cuenta('  Prisma  '))).valorOLanzar;
      final c = (await cuentas.porId(id))!;
      expect(c.nombre, 'Prisma');
      expect(c.saldoInicial, const Dinero.centavos(123456));
      expect(c.controlaSaldo, isTrue);
      expect(c.diaCorte, isNull);
      expect(c.orden, 1, reason: 'va después de Efectivo');
    });

    test('una tarjeta exige día de corte y de pago', () async {
      expect(
        codigo(await cuentas.crear(cuenta('Visa', tipo: TipoCuenta.tarjetaCredito))),
        'tarjeta_sin_dias',
      );
      final id = (await cuentas.crear(
        cuenta('Visa', tipo: TipoCuenta.tarjetaCredito, corte: 20, pago: 5),
      )).valorOLanzar;
      final visa = (await cuentas.porId(id))!;
      expect((visa.diaCorte, visa.diaPago), (20, 5));
    });

    test(
      'los días de corte y pago se descartan si no es tarjeta; efectivo no controla saldo',
      () async {
        final banco = (await cuentas.crear(cuenta('Colina', corte: 20, pago: 5))).valorOLanzar;
        expect((await cuentas.porId(banco))!.diaCorte, isNull);
        final caja = (await cuentas.crear(cuenta('Caja chica', tipo: TipoCuenta.efectivo)))
            .valorOLanzar;
        expect((await cuentas.porId(caja))!.controlaSaldo, isFalse);
      },
    );

    test('nombre vacío, largo o repetido en el mismo libro', () async {
      expect(codigo(await cuentas.crear(cuenta('   '))), 'nombre_vacio');
      expect(codigo(await cuentas.crear(cuenta('x' * 61))), 'nombre_largo');
      expect(codigo(await cuentas.crear(cuenta('efectivo'))), 'nombre_repetido');
      // En el otro libro sí se puede.
      expect(
        (await cuentas.crear(cuenta('Efectivo', libro: IdsSemilla.libroNegocio))).esExito,
        isTrue,
      );
    });

    test('editar cambia datos; no permite cambiar el tipo si ya tiene movimientos', () async {
      final id = (await cuentas.crear(cuenta('Prisma'))).valorOLanzar;
      expect(
        (await cuentas.editar(
          id,
          const CuentasCompanion(institucion: Value('Banco Prisma')),
        )).esExito,
        isTrue,
      );
      expect((await cuentas.porId(id))!.institucion, 'Banco Prisma');
      await movimiento(cuentaOrigen: id);
      expect(
        codigo(await cuentas.editar(id, const CuentasCompanion(tipo: Value(TipoCuenta.ahorro)))),
        'tipo_en_uso',
      );
    });

    test('quitar: sin uso se elimina; con movimientos se archiva y no se pierde nada', () async {
      final libre = (await cuentas.crear(cuenta('Libre'))).valorOLanzar;
      expect((await cuentas.quitar(libre)).valorOLanzar, Quitado.eliminado);
      expect(await cuentas.porId(libre), isNull);

      final usada = (await cuentas.crear(cuenta('Usada'))).valorOLanzar;
      final mov = await movimiento(cuentaOrigen: usada);
      expect((await cuentas.quitar(usada)).valorOLanzar, Quitado.archivado);
      final archivada = (await cuentas.porId(usada))!;
      expect(archivada.activa, isFalse);
      expect(archivada.eliminadoEn, isNull);
      expect(
        (await (db.select(
          db.movimientos,
        )..where((m) => m.id.equals(mov))).getSingle()).cuentaOrigenId,
        usada,
      );
      expect((await cuentas.delLibro(IdsSemilla.libroPersonal)).map((c) => c.nombre), ['Efectivo']);
      expect((await cuentas.fijarActiva(usada, activa: true)).esExito, isTrue);
      expect(
        (await cuentas.delLibro(IdsSemilla.libroPersonal)).map((c) => c.nombre),
        contains('Usada'),
      );
    });

    test('Efectivo está protegida: se renombra, pero no se borra ni archiva', () async {
      expect(codigo(await cuentas.quitar(IdsSemilla.cuentaEfectivo)), 'protegido');
      expect(
        codigo(await cuentas.fijarActiva(IdsSemilla.cuentaEfectivo, activa: false)),
        'protegido',
      );
      expect(
        (await cuentas.editar(
          IdsSemilla.cuentaEfectivo,
          const CuentasCompanion(nombre: Value('Billetera')),
        )).esExito,
        isTrue,
      );
    });

    test('reordenar', () async {
      final a = (await cuentas.crear(cuenta('A'))).valorOLanzar;
      final b = (await cuentas.crear(cuenta('B'))).valorOLanzar;
      await cuentas.reordenar([b, IdsSemilla.cuentaEfectivo, a]);
      expect((await cuentas.delLibro(IdsSemilla.libroPersonal)).map((c) => c.nombre), [
        'B',
        'Efectivo',
        'A',
      ]);
    });
  });

  group('categorías', () {
    CategoriasCompanion categoria(String nombre, {TipoCategoria tipo = TipoCategoria.gasto}) =>
        CategoriasCompanion(
          libroId: Value(IdsSemilla.libroPersonal),
          nombre: Value(nombre),
          tipo: Value(tipo),
        );

    test('crear, renombrar y evitar repetidos dentro del mismo tipo', () async {
      final id = (await categorias.crear(categoria('Gimnasio'))).valorOLanzar;
      expect((await categorias.porId(id))!.orden, 18, reason: 'al final de los 18 gastos');
      expect(codigo(await categorias.crear(categoria('gasolina'))), 'nombre_repetido');
      expect(
        (await categorias.crear(categoria('Gasolina', tipo: TipoCategoria.ingreso))).esExito,
        isTrue,
      );
      expect(
        (await categorias.editar(id, const CategoriasCompanion(nombre: Value('Gym')))).esExito,
        isTrue,
      );
      expect((await categorias.porId(id))!.nombre, 'Gym');
    });

    test('archivar una categoría con movimientos conserva los movimientos', () async {
      final supermercado = idSemilla(0x1004);
      final mov = await movimiento(categoria: supermercado);
      expect((await categorias.quitar(supermercado)).valorOLanzar, Quitado.archivado);
      final c = (await categorias.porId(supermercado))!;
      expect((c.activa, c.eliminadoEn), (false, null));
      final m = await (db.select(db.movimientos)..where((m) => m.id.equals(mov))).getSingle();
      expect(m.categoriaId, supermercado);
      expect(
        (await categorias.delLibro(IdsSemilla.libroPersonal)).map((c) => c.nombre),
        isNot(contains('Supermercado')),
      );
      expect(
        (await categorias.delLibro(
          IdsSemilla.libroPersonal,
          incluirArchivadas: true,
        )).map((c) => c.nombre),
        contains('Supermercado'),
      );
    });

    test('una categoría usada solo por un atajo también se archiva', () async {
      final ropa = idSemilla(0x100E);
      await atajos.crear(
        AtajosCompanion(
          libroId: Value(IdsSemilla.libroPersonal),
          nombre: const Value('Ropa'),
          categoriaId: Value(ropa),
        ),
      );
      expect((await categorias.quitar(ropa)).valorOLanzar, Quitado.archivado);
    });

    test('no cambia de gasto a ingreso si ya se usa', () async {
      final gasolina = idSemilla(0x1001);
      await movimiento(categoria: gasolina);
      expect(
        codigo(
          await categorias.editar(
            gasolina,
            const CategoriasCompanion(tipo: Value(TipoCategoria.ingreso)),
          ),
        ),
        'tipo_en_uso',
      );
    });

    test('las categorías de intereses están protegidas', () async {
      expect(codigo(await categorias.quitar(IdsSemilla.categoriaInteresesTarjeta)), 'protegido');
      expect(codigo(await categorias.quitar(IdsSemilla.categoriaInteresesPrestamo)), 'protegido');
    });
  });

  group('perfiles', () {
    test('crear, repetido y archivar con movimientos', () async {
      final id = (await perfiles.crear(
        const PerfilesCompanion(nombre: Value('Michi'), tipo: Value(TipoPerfil.mascota)),
      )).valorOLanzar;
      expect(
        codigo(
          await perfiles.crear(
            const PerfilesCompanion(nombre: Value('luna'), tipo: Value(TipoPerfil.mascota)),
          ),
        ),
        'nombre_repetido',
      );
      await movimiento(perfil: id);
      expect((await perfiles.quitar(id)).valorOLanzar, Quitado.archivado);
      expect((await perfiles.porId(id))!.activo, isFalse);
      expect((await perfiles.fijarActivo(id, activo: true)).esExito, isTrue);
    });
  });

  group('atajos', () {
    AtajosCompanion atajo(
      String nombre,
      String categoria, {
      String? cuenta,
      Dinero? monto,
      String? libro,
    }) => AtajosCompanion(
      libroId: Value(libro ?? IdsSemilla.libroPersonal),
      nombre: Value(nombre),
      categoriaId: Value(categoria),
      cuentaId: Value(cuenta),
      monto: Value(monto),
    );

    test('crear y ordenar atajos', () async {
      final a = (await atajos.crear(
        atajo('Gasolina Minivan', idSemilla(0x1001), monto: const Dinero.centavos(2000)),
      )).valorOLanzar;
      final b = (await atajos.crear(atajo('Almuerzo', idSemilla(0x1003)))).valorOLanzar;
      expect((await atajos.delLibro(IdsSemilla.libroPersonal)).map((x) => x.nombre), [
        'Gasolina Minivan',
        'Almuerzo',
      ]);
      await atajos.reordenar([b, a]);
      expect((await atajos.delLibro(IdsSemilla.libroPersonal)).map((x) => x.nombre), [
        'Almuerzo',
        'Gasolina Minivan',
      ]);
    });

    test('valida categoría y cuenta del mismo libro, monto positivo y nombre único', () async {
      expect(codigo(await atajos.crear(atajo('X', idSemilla(0x1201)))), 'categoria_invalida');
      expect(
        codigo(await atajos.crear(atajo('X', idSemilla(0x1001), cuenta: 'no-existe'))),
        'cuenta_invalida',
      );
      expect(
        codigo(await atajos.crear(atajo('X', idSemilla(0x1001), monto: Dinero.cero))),
        'monto_invalido',
      );
      await atajos.crear(atajo('Café', idSemilla(0x1003)));
      expect(codigo(await atajos.crear(atajo('café', idSemilla(0x1003)))), 'nombre_repetido');
    });

    test('quitar un atajo lo borra y se puede deshacer', () async {
      final id = (await atajos.crear(atajo('Café', idSemilla(0x1003)))).valorOLanzar;
      await atajos.quitar(id);
      expect(await atajos.delLibro(IdsSemilla.libroPersonal), isEmpty);
      await atajos.restaurar(id);
      expect(await atajos.delLibro(IdsSemilla.libroPersonal), hasLength(1));
    });
  });
}
