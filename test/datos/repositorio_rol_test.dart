import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/funciones/rol/sueldo_del_mes.dart';
import 'package:jj_wallet/motores/rol_anual.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_rol.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

void main() {
  late AppDatabase db;
  late RepositorioRol roles;

  setUp(() {
    db = AppDatabase.enMemoria();
    roles = RepositorioRol(db);
  });
  tearDown(() => db.close());

  Future<RolCompleto> rol2026() async {
    (await roles.crear(anio: 2026, haber: d(135000), sbu: d(46000))).valorOLanzar;
    return (await roles.delAnio(2026))!;
  }

  test('crear el rol con los conceptos por defecto y calcularlo (fixture 10.2)', () async {
    final rol = await rol2026();
    expect(rol.conceptos.map((c) => c.nombre), conceptosPredeterminados.map((c) => c.nombre));
    final calculo = calcularRol(rol.datos);
    final montos = {for (final l in calculo.lineas) l.concepto.nombre: l.monto.centavos};
    expect(montos['Seguridad social'], 12758);
    expect(montos['Décimo tercero'], 11250);
    expect(montos['Fondos de reserva'], 11246);
    expect(montos['Décimo cuarto'], 3833);
  });

  test('cambiar el haber recalcula todo', () async {
    final rol = await rol2026();
    await roles.fijarHaberYSbu(rol.rol.id, haber: d(160000));
    final calculo = calcularRol((await roles.delAnio(2026))!.datos);
    final montos = {for (final l in calculo.lineas) l.concepto.nombre: l.monto.centavos};
    expect(montos['Seguridad social'], 15120);
    expect(montos['Décimo tercero'], 13333);
    expect(montos['Fondos de reserva'], 13328);
  });

  test('editar un descuento fijo, agregar, quitar y restaurar conceptos', () async {
    final rol = await rol2026();
    final cooperativa = rol.conceptos.firstWhere((c) => c.nombre == 'Cooperativa');
    await roles.editarConcepto(
      cooperativa.id,
      const ConceptoRol(
        nombre: 'Cooperativa',
        tipo: TipoConceptoRol.descuento,
        base: BaseCalculoRol.fijo,
        valor: 1500,
      ),
    );
    final bono = (await roles.agregarConcepto(
      rol.rol.id,
      const ConceptoRol(
        nombre: 'Bono de alimentación',
        tipo: TipoConceptoRol.ingreso,
        base: BaseCalculoRol.fijo,
        valor: 5000,
      ),
    )).valorOLanzar;
    var actual = (await roles.delAnio(2026))!;
    expect(actual.conceptos.last.nombre, 'Bono de alimentación');
    expect(calcularRol(actual.datos).ingresoSugerido, d(135000 + 26329 + 5000 - 12758 - 1500));

    await roles.quitarConcepto(bono);
    actual = (await roles.delAnio(2026))!;
    expect(actual.conceptos.map((c) => c.nombre), isNot(contains('Bono de alimentación')));
    await roles.restaurarConcepto(bono);
    expect((await roles.delAnio(2026))!.conceptos, hasLength(10));
  });

  test('copiar el rol del año anterior como punto de partida', () async {
    final rol = await rol2026();
    final fondo = rol.conceptos.firstWhere((c) => c.nombre == 'Fondo solidario');
    await roles.editarConcepto(
      fondo.id,
      const ConceptoRol(
        nombre: 'Fondo solidario',
        tipo: TipoConceptoRol.descuento,
        base: BaseCalculoRol.fijo,
        valor: 2000,
        enRol: false,
      ),
    );
    (await roles.copiar(desde: 2026, hacia: 2027)).valorOLanzar;
    final copia = (await roles.delAnio(2027))!;
    expect(copia.rol.haber, d(135000));
    expect(copia.conceptos, hasLength(9));
    final fondoCopia = copia.conceptos.firstWhere((c) => c.nombre == 'Fondo solidario');
    expect((fondoCopia.valor, fondoCopia.descontadoEnRol), (2000, false));
    expect(await roles.anios(), [2026, 2027]);
    // Cambiar la copia no toca el original.
    await roles.fijarHaberYSbu(copia.rol.id, haber: d(170000));
    expect((await roles.delAnio(2026))!.rol.haber, d(135000));
  });

  test('validaciones', () async {
    await rol2026();
    expect(
      (await roles.crear(anio: 2026, haber: d(1), sbu: d(1))).errorONulo?.codigo,
      'rol_repetido',
    );
    expect(
      (await roles.crear(anio: 2028, haber: Dinero.cero, sbu: d(1))).errorONulo?.codigo,
      'haber_invalido',
    );
    expect((await roles.copiar(desde: 2020, hacia: 2029)).errorONulo?.codigo, 'rol_inexistente');
    final rol = (await roles.delAnio(2026))!;
    expect(
      (await roles.agregarConcepto(
        rol.rol.id,
        const ConceptoRol(
          nombre: 'X',
          tipo: TipoConceptoRol.descuento,
          base: BaseCalculoRol.porcentajeHaber,
          valor: 1000001,
        ),
      )).errorONulo?.codigo,
      'porcentaje_invalido',
    );
  });

  group('sueldo del mes', () {
    final septiembre = Periodo(2026, 9);

    test('decide qué proponer', () {
      final calculo = calcularRol(
        DatosRol(anio: 2026, haber: d(135000), sbu: d(46000), conceptos: const []),
      );
      expect(
        estadoSueldo(
          actual: septiembre,
          mesArranque: Periodo(2026, 10),
          haySueldo: false,
          calculo: calculo,
        ),
        isNull,
        reason: 'antes del mes de arranque no se propone nada',
      );
      expect(
        estadoSueldo(
          actual: septiembre,
          mesArranque: septiembre,
          haySueldo: true,
          calculo: calculo,
        ),
        isA<SueldoRegistrado>(),
      );
      expect(
        (estadoSueldo(
          actual: septiembre,
          mesArranque: null,
          haySueldo: false,
          calculo: null,
        ) as FaltaRol).anio,
        2026,
      );
      final propuesta = estadoSueldo(
        actual: septiembre,
        mesArranque: null,
        haySueldo: false,
        calculo: calculo,
      ) as SueldoPorRegistrar;
      expect((propuesta.periodo, propuesta.sugerido), (septiembre, d(135000)));
    });

    test('la nota guarda la diferencia con el sugerido', () {
      expect(
        notaSueldo(septiembre, sugerido: d(143071), real: d(143071)),
        'Sueldo de septiembre 2026',
      );
      expect(
        notaSueldo(septiembre, sugerido: d(143071), real: d(144305)),
        r'Sueldo de septiembre 2026 · el rol sugería $1,430.71 (diferencia +$12.34)',
      );
      expect(
        notaSueldo(septiembre, sugerido: d(143071), real: d(142747)),
        endsWith(r'(diferencia -$3.24)'),
      );
    });

    test('detecta si ya hay un ingreso de sueldo en el mes', () async {
      final repo = RepositorioMovimientos(db);
      final banco = (await RepositorioCuentas(db).crear(
        CuentasCompanion(
          libroId: Value(IdsSemilla.libroPersonal),
          nombre: const Value('Prisma'),
          tipo: const Value(TipoCuenta.banco),
          fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
        ),
      )).valorOLanzar;
      expect(await repo.hayIngresoEn(IdsSemilla.categoriaSueldo, septiembre), isFalse);
      final id = (await repo.registrar(
        NuevoMovimiento(
          libroId: IdsSemilla.libroPersonal,
          tipo: TipoMovimiento.ingreso,
          fecha: Fecha(2026, 9, 30),
          monto: d(143071),
          cuentaDestinoId: banco,
          categoriaId: IdsSemilla.categoriaSueldo,
        ),
      )).valorOLanzar;
      expect(await repo.hayIngresoEn(IdsSemilla.categoriaSueldo, septiembre), isTrue);
      expect(await repo.hayIngresoEn(IdsSemilla.categoriaSueldo, Periodo(2026, 10)), isFalse);
      await repo.eliminar(id);
      expect(await repo.hayIngresoEn(IdsSemilla.categoriaSueldo, septiembre), isFalse);
    });
  });
}
