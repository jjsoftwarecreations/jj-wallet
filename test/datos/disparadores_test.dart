import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.enMemoria());
  tearDown(() => db.close());

  test('dos disparadores con tablas distintas no se mezclan (regresión del Hito 8)', () async {
    // La primera escritura de un repositorio guarda el id del equipo en `ajustes`: se fija antes.
    await RepositorioAjustes(db).guardar(ClavesAjuste.dispositivoId, 'PC-PRUEBA');
    var cambiosAjustes = 0;
    var cambiosCuentas = 0;
    // Primero se suscribe el de ajustes, como hacía Inicio antes que Cuentas.
    final a = db.cambiosEn({db.ajustes}).listen((_) => cambiosAjustes++);
    final c = db.cambiosEn({db.cuentas}).listen((_) => cambiosCuentas++);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect((cambiosAjustes, cambiosCuentas), (1, 1), reason: 'emiten al suscribirse');

    await RepositorioCuentas(db).crear(
      CuentasCompanion(
        libroId: Value(IdsSemilla.libroPersonal),
        nombre: const Value('Visa'),
        tipo: const Value(TipoCuenta.tarjetaCredito),
        fechaSaldoInicial: Value(Fecha(2026, 9, 1)),
        diaCorte: const Value(20),
        diaPago: const Value(5),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(cambiosCuentas, 2, reason: 'el de cuentas se entera del cambio');
    expect(cambiosAjustes, 1, reason: 'el de ajustes no');

    await RepositorioAjustes(db).guardar('x', 'y');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect((cambiosAjustes, cambiosCuentas), (2, 2));
    await a.cancel();
    await c.cancel();
  });
}
