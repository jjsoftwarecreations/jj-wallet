import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/importar_tabla_banco.dart';
import 'package:jj_wallet/datos/plantilla_prestamo.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_prestamos.dart';
import 'package:jj_wallet/repositorios/repositorio_reportes.dart';

Dinero d(int centavos) => Dinero.centavos(centavos);

/// Un préstamo inventado con las rarezas de una tabla de banco: títulos arriba, columnas
/// abreviadas, cuota de gracia e interés por días reales. La tabla se importa limpia y la cuota se
/// debita de una cuenta personal el día 2 de cada mes.
void main() {
  late AppDatabase db;
  late RepositorioPrestamos prestamos;
  late String cuentaCasa;
  late String boreal;
  late List<Cuota> tabla;

  setUpAll(() {
    final archivo = leerArchivoPrestamo(
      Uint8List.fromList(File('test/fixtures/tabla_del_banco.csv').readAsBytesSync()),
    ).valorOLanzar;
    final importada = interpretarTabla(archivo.filas, adivinarMapeo(archivo.filas)).valorOLanzar;
    tabla = importada.cuotas;
  });

  setUp(() async {
    db = AppDatabase.enMemoria();
    prestamos = RepositorioPrestamos(db);
    Future<String> cuenta(String libro, String nombre, int saldo, [TipoCuenta? tipo]) async =>
        (await RepositorioCuentas(db).crear(
          CuentasCompanion(
            libroId: Value(libro),
            nombre: Value(nombre),
            tipo: Value(tipo ?? TipoCuenta.banco),
            saldoInicial: Value(d(saldo)),
            fechaSaldoInicial: Value(Fecha(2026, 10, 1)),
            diaCorte: Value(tipo == TipoCuenta.tarjetaCredito ? 20 : null),
            diaPago: Value(tipo == TipoCuenta.tarjetaCredito ? 5 : null),
          ),
        )).valorOLanzar;
    cuentaCasa = await cuenta(IdsSemilla.libroNegocio, 'Cuenta Mirador', 30000);
    boreal = await cuenta(IdsSemilla.libroPersonal, 'Boreal', 150000);
  });
  tearDown(() => db.close());

  test('la tabla importa limpia: 240 cuotas y los totales del banco', () {
    final archivo = leerArchivoPrestamo(
      Uint8List.fromList(File('test/fixtures/tabla_del_banco.csv').readAsBytesSync()),
    ).valorOLanzar;
    expect(archivo.notas, ['Se saltaron 2 filas de título antes del encabezado de la tabla.']);
    final importada = interpretarTabla(archivo.filas, adivinarMapeo(archivo.filas)).valorOLanzar;
    expect(importada.avisos, [
      'Se ignoró 1 fila sin fecha o de la cuota 0 (encabezado, totales o desembolso).',
    ], reason: 'ni saldo, ni dividendo, ni cuota total, ni fechas fuera de lugar');
    expect(tabla, hasLength(240));
    expect(tabla.first.numero, 1);
    expect(tabla.first.total, Dinero.cero, reason: 'la cuota de gracia');
    expect(tabla[1].total, d(61289));
    expect(Dinero.suma(tabla.map((c) => c.capital)), d(4800000));
    expect(Dinero.suma(tabla.map((c) => c.interes)), d(3175403));
    expect(Dinero.suma(tabla.map((c) => c.seguros)), d(669885));
    expect(Dinero.suma(tabla.map((c) => c.total)), d(8645288));
    expect(tabla.last.saldoDespues, Dinero.cero);
    expect(revisarTabla(tabla, monto: d(4800000)), isEmpty);
  });

  Future<PrestamoCompleto> crear({String? debito, int? dia, int yaPagadas = 7}) async {
    final id = (await prestamos.crear(
      NuevoPrestamo(
        nombre: 'Préstamo de prueba',
        entidad: 'Banco Boreal',
        datos: DatosPrestamo(
          monto: d(4800000),
          tasaAnual: const Tasa.ppm(65000),
          plazoMeses: 240,
          fechaDesembolso: Fecha(2026, 2, 20),
          fechaPrimeraCuota: Fecha(2026, 3, 2),
          convencion: ConvencionInteres.diasReales360,
        ),
        cuentaPagoId: cuentaCasa,
        cuentaDebitoId: debito,
        diaDebito: dia,
      ),
      tabla: tabla,
      fuente: FuenteTabla.importada,
      cuotasYaPagadas: yaPagadas,
    )).valorOLanzar;
    return (await prestamos.completo(id))!;
  }

  test(
    'el débito desde Boreal: la fecha tope pide confirmar y el pago cuadra en todas partes',
    () async {
      final p = await crear(debito: boreal, dia: 2);
      expect((p.prestamo.cuentaDebitoId, p.prestamo.diaDebito), (boreal, 2));
      final cuota8 = p.proximaPorPagar!;
      expect(
        (cuota8.numero, cuota8.fechaVencimiento, cuota8.total),
        (8, Fecha(2026, 10, 2), d(49511)),
      );

      // Antes de la fecha tope no se pregunta nada; desde ese día, sí.
      expect(await prestamos.debitosPorConfirmar(Fecha(2026, 10, 1)), isEmpty);
      final avisos = await prestamos.debitosPorConfirmar(Fecha(2026, 10, 2));
      expect(avisos.single.cuota.numero, 8);
      expect(avisos.single.fechaTope, Fecha(2026, 10, 2));
      expect(avisos.single.fechaDePago(Fecha(2026, 10, 3)), Fecha(2026, 10, 2));

      // «Sí, ya se pagó».
      expect(
        (await prestamos.pagarCuota(
          cuota8.id,
          fecha: avisos.single.fechaDePago(Fecha(2026, 10, 2)),
        )).esExito,
        isTrue,
      );
      final movs = await (RepositorioMovimientos(
        db,
      ).consultarVigentes()..where((m) => m.cuotaPrestamoId.equals(cuota8.id))).get();
      expect(
        movs.map((m) => (m.tipo, m.monto, m.cuentaOrigenId, m.cuentaDestinoId, m.libroId)).toSet(),
        {
          (TipoMovimiento.aporte, d(49511), boreal, cuentaCasa, IdsSemilla.libroNegocio),
          (TipoMovimiento.gasto, d(25347 + 2730 + 1350), cuentaCasa, null, IdsSemilla.libroNegocio),
          (TipoMovimiento.pagoCapital, d(20084), cuentaCasa, null, IdsSemilla.libroNegocio),
        },
      );
      final saldos = await RepositorioMovimientos(db).saldos();
      expect(saldos[boreal], d(150000 - 49511), reason: 'el dinero sale de Boreal');
      expect(saldos[cuentaCasa], d(30000), reason: 'por la cuenta del negocio solo pasa');
      final aportes = await RepositorioReportes(db).aportes();
      expect(aportes.porPersona[IdsSemilla.personaTitular]!.aportes, d(49511));
      final negocio = await RepositorioReportes(db).resumenNegocio(Periodo(2026, 10));
      expect(negocio.mes.interesYSeguros, d(25347 + 2730 + 1350));
      expect(negocio.mes.pagosCapital, d(20084));
      expect(negocio.mes.aportes, d(49511));
      expect(await prestamos.debitosPorConfirmar(Fecha(2026, 10, 5)), isEmpty);

      // Deshacer quita los tres movimientos y el dinero vuelve a Boreal.
      expect((await prestamos.deshacerPago(cuota8.id)).esExito, isTrue);
      expect((await RepositorioMovimientos(db).saldos())[boreal], d(150000));
      expect(
        (await RepositorioReportes(db).aportes()).porPersona[IdsSemilla.personaTitular]?.aportes,
        anyOf(isNull, Dinero.cero),
      );
    },
  );

  test('la cobertura mira la cuenta de débito y la fecha tope', () async {
    // La cuota 11 vence el lunes 04/01/2027; con fecha tope el día 2, se revisa desde el 30/12.
    final p = await crear(debito: boreal, dia: 2, yaPagadas: 10);
    expect(p.proximaPorPagar!.fechaVencimiento, Fecha(2027, 1, 4));
    expect(fechaTope(p.prestamo, p.proximaPorPagar!), Fecha(2027, 1, 2));
    expect(await prestamos.coberturas(Fecha(2026, 12, 29)), isEmpty, reason: 'faltan 4 días');
    await RepositorioMovimientos(db).registrar(
      NuevoMovimiento(
        libroId: IdsSemilla.libroPersonal,
        tipo: TipoMovimiento.gasto,
        fecha: Fecha(2026, 10, 20),
        monto: d(120000),
        cuentaOrigenId: boreal,
        categoriaId: idSemilla(0x1004),
      ),
    );
    final aviso = (await prestamos.coberturas(Fecha(2026, 12, 30))).single;
    expect(aviso.cobertura.saldoCuenta, d(30000), reason: 'Boreal, no la cuenta del negocio');
    expect(aviso.cobertura.faltante, d(52056 - 30000));
    expect(aviso.cobertura.vencimiento, Fecha(2027, 1, 2));
  });

  test('sin débito ni fecha tope, todo sigue como antes', () async {
    final p = await crear();
    expect(fechaTope(p.prestamo, p.proximaPorPagar!), Fecha(2026, 10, 2));
    await prestamos.pagarCuota(p.proximaPorPagar!.id, fecha: Fecha(2026, 10, 2));
    final saldos = await RepositorioMovimientos(db).saldos();
    expect(saldos[boreal], d(150000));
    expect(saldos[cuentaCasa], d(30000 - 49511));
  });

  test('validaciones del débito y cambio desde el detalle', () async {
    final tarjeta = (await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Visa'),
        tipo: const Value(TipoCuenta.tarjetaCredito),
        saldoInicial: const Value(Dinero.cero),
        fechaSaldoInicial: Value(Fecha(2026, 10, 1)),
        diaCorte: const Value(20),
        diaPago: const Value(5),
      ),
    )).valorOLanzar;
    Future<String?> error(String? debito, int? dia) async => (await prestamos.crear(
      NuevoPrestamo(
        nombre: 'X',
        entidad: 'Y',
        datos: DatosPrestamo(
          monto: d(4800000),
          tasaAnual: const Tasa.ppm(65000),
          plazoMeses: 240,
          fechaDesembolso: Fecha(2026, 2, 20),
          fechaPrimeraCuota: Fecha(2026, 3, 2),
        ),
        cuentaPagoId: cuentaCasa,
        cuentaDebitoId: debito,
        diaDebito: dia,
      ),
      tabla: tabla,
    )).errorONulo?.codigo;
    expect(await error(cuentaCasa, null), 'cuenta_debito_invalida', reason: 'es del negocio');
    expect(await error(tarjeta, null), 'cuenta_debito_invalida', reason: 'una tarjeta no');
    expect(await error(null, 0), 'dia_invalido');
    expect(await error(null, 32), 'dia_invalido');

    final p = await crear();
    expect(
      (await prestamos.fijarDebito(p.prestamo.id, cuentaDebitoId: boreal, diaDebito: 31)).esExito,
      isTrue,
    );
    final cambiado = (await prestamos.completo(p.prestamo.id))!;
    expect((cambiado.prestamo.cuentaDebitoId, cambiado.prestamo.diaDebito), (boreal, 31));
    // Día 31 en un mes de 30: el último día del mes.
    final cuota = cambiado.cuotas.firstWhere(
      (c) => c.fechaVencimiento.periodo == Periodo(2026, 11),
    );
    expect(fechaTope(cambiado.prestamo, cuota), Fecha(2026, 11, 30));
    expect(
      (await prestamos.fijarDebito(p.prestamo.id, cuentaDebitoId: tarjeta)).errorONulo?.codigo,
      'cuenta_debito_invalida',
    );
    expect((await prestamos.fijarDebito('no-existe')).errorONulo?.codigo, 'no_encontrado');
    expect((await prestamos.fijarDebito(p.prestamo.id)).esExito, isTrue, reason: 'se puede quitar');
  });
}
