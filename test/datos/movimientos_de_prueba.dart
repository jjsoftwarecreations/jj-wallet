import 'dart:math';

import 'package:drift/drift.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/ids.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';

/// Cuentas creadas para las pruebas de reportes.
typedef CuentasDePrueba = ({String banco, String ahorro, String cuentaCasa});

final perfilesSemilla = [idSemilla(0x0301), idSemilla(0x0302), idSemilla(0x0303)];
final gastosPersonal = [for (var i = 0; i < 18; i++) idSemilla(0x1001 + i)];
final gastosNegocio = [for (var i = 0; i < 10; i++) idSemilla(0x1201 + i)];
final ingresosPersonal = [for (var i = 0; i < 3; i++) idSemilla(0x1101 + i)];

/// Crea una cuenta bancaria y una de ahorro en Personal y la del negocio en el negocio, con saldo
/// inicial desde [desde].
Future<CuentasDePrueba> crearCuentasDePrueba(AppDatabase db, Fecha desde) async {
  final repo = RepositorioCuentas(db);
  Future<String> cuenta(String libro, String nombre, TipoCuenta tipo, int saldo) async =>
      (await repo.crear(
        CuentasCompanion(
          libroId: Value(libro),
          nombre: Value(nombre),
          tipo: Value(tipo),
          saldoInicial: Value(Dinero.centavos(saldo)),
          fechaSaldoInicial: Value(desde),
        ),
      )).valorOLanzar;
  return (
    banco: await cuenta(IdsSemilla.libroPersonal, 'Prisma', TipoCuenta.banco, 500000),
    ahorro: await cuenta(IdsSemilla.libroPersonal, 'Ahorro Minivan', TipoCuenta.ahorro, 80000),
    cuentaCasa: await cuenta(IdsSemilla.libroNegocio, 'Cuenta Mirador', TipoCuenta.banco, 120000),
  );
}

/// Inserta [cantidad] movimientos variados en los [meses] que empiezan en [desde]: todos los
/// tipos, ambos libros, con y sin perfil, y algunos borrados. Van directo a la tabla (sin las
/// validaciones del repositorio) para sembrar miles en poco tiempo. Siempre genera lo mismo para
/// la misma [semilla].
Future<void> sembrarMovimientos(
  AppDatabase db,
  CuentasDePrueba cuentas, {
  required int cantidad,
  required Periodo desde,
  required int meses,
  int semilla = 7,
}) async {
  final azar = Random(semilla);
  T uno<T>(List<T> opciones) => opciones[azar.nextInt(opciones.length)];
  final personal = IdsSemilla.libroPersonal;
  final negocio = IdsSemilla.libroNegocio;
  const ms = 1760000000000;

  final filas = <MovimientosCompanion>[];
  for (var i = 0; i < cantidad; i++) {
    final periodo = desde.sumarMeses(azar.nextInt(meses));
    final fecha = periodo.dia(1 + azar.nextInt(periodo.diasEnMes));
    final monto = 100 + azar.nextInt(50000);
    final dado = azar.nextInt(100);
    var fila = MovimientosCompanion.insert(
      id: nuevoId(),
      creadoEn: ms,
      actualizadoEn: ms,
      dispositivoId: 'prueba',
      libroId: personal,
      tipo: TipoMovimiento.gasto,
      fecha: fecha,
      monto: Dinero.centavos(monto),
      eliminadoEn: Value(azar.nextInt(20) == 0 ? ms : null),
    );
    final perfil = Value(azar.nextInt(10) < 3 ? uno(perfilesSemilla) : null);
    fila = switch (dado) {
      < 50 => fila.copyWith(
        categoriaId: Value(uno(gastosPersonal)),
        cuentaOrigenId: Value(uno([cuentas.banco, cuentas.ahorro, IdsSemilla.cuentaEfectivo])),
        perfilId: perfil,
      ),
      < 62 => fila.copyWith(
        libroId: Value(negocio),
        categoriaId: Value(uno(gastosNegocio)),
        cuentaOrigenId: Value(cuentas.cuentaCasa),
        perfilId: perfil,
      ),
      < 72 => fila.copyWith(
        tipo: const Value(TipoMovimiento.ingreso),
        categoriaId: Value(uno(ingresosPersonal)),
        cuentaDestinoId: Value(cuentas.banco),
      ),
      < 82 => fila.copyWith(
        tipo: const Value(TipoMovimiento.transferencia),
        cuentaOrigenId: Value(cuentas.banco),
        cuentaDestinoId: Value(cuentas.ahorro),
      ),
      < 88 => fila.copyWith(
        libroId: Value(negocio),
        tipo: const Value(TipoMovimiento.aporte),
        cuentaOrigenId: Value(cuentas.banco),
        cuentaDestinoId: Value(cuentas.cuentaCasa),
        personaId: Value(IdsSemilla.personaTitular),
      ),
      < 91 => fila.copyWith(
        libroId: Value(negocio),
        tipo: const Value(TipoMovimiento.retiro),
        cuentaOrigenId: Value(cuentas.cuentaCasa),
        cuentaDestinoId: Value(cuentas.banco),
      ),
      < 94 => fila.copyWith(
        libroId: Value(negocio),
        tipo: const Value(TipoMovimiento.pagoCapital),
        cuentaOrigenId: Value(cuentas.cuentaCasa),
      ),
      _ => fila.copyWith(
        tipo: const Value(TipoMovimiento.ajuste),
        monto: Value(Dinero.centavos(azar.nextBool() ? monto : -monto)),
        cuentaDestinoId: Value(uno([cuentas.banco, cuentas.ahorro])),
      ),
    };
    filas.add(fila);
  }
  await db.batch((b) => b.insertAll(db.movimientos, filas));
}
