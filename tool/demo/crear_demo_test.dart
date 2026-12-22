// Crea una carpeta de datos de DEMOSTRACIÓN con datos de ejemplo, para mostrar la app sin tocar
// datos reales.
//
// Uso (desde la raíz del proyecto; la carpeta destino debe estar vacía o no existir):
//   flutter test tool/demo/crear_demo_test.dart --dart-define=DESTINO=C:\ruta\datos
//
// Con --dart-define=PRESTAMO=no la demostración no trae el préstamo: junto a la carpeta de datos
// quedan dos plantillas de ejemplo llenas (una limpia y otra con errores) para crearlo
// arrastrándolas a la pantalla Préstamo.
//
// Se corre con `flutter test` porque usa el mismo código de la app (sesión cifrada, repositorios).
// No es parte de la suite: `flutter test` sin argumentos solo corre test/. La contraseña de la
// demostración queda en LEEME_DEMO.txt, junto a la carpeta de datos.
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/core/dinero.dart';
import 'package:jj_wallet/core/fechas.dart';
import 'package:jj_wallet/core/tasa.dart';
import 'package:jj_wallet/core/tipos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/datos/plantilla_prestamo.dart';
import 'package:jj_wallet/datos/semillas.dart';
import 'package:jj_wallet/datos/ubicacion.dart';
import 'package:jj_wallet/motores/amortizacion_alemana.dart';
import 'package:jj_wallet/motores/rol_anual.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/repositorios/repositorio_catalogos.dart';
import 'package:jj_wallet/repositorios/repositorio_checklist.dart';
import 'package:jj_wallet/repositorios/repositorio_movimientos.dart';
import 'package:jj_wallet/repositorios/repositorio_prestamos.dart';
import 'package:jj_wallet/repositorios/repositorio_presupuestos.dart';
import 'package:jj_wallet/repositorios/repositorio_rol.dart';
import 'package:jj_wallet/repositorios/repositorio_tarjetas.dart';
import 'package:jj_wallet/seguridad/sesion.dart';
import 'package:path/path.dart' as p;

import 'prestamo_ejemplo.dart';

const destino = String.fromEnvironment('DESTINO');

/// `no`: la demostración sin préstamo, con las plantillas de ejemplo para crearlo.
const conPrestamo = String.fromEnvironment('PRESTAMO') != 'no';

const _leemeSinPrestamo =
    'Para crear el préstamo, abre la pantalla Préstamo y arrastra a la ventana «Préstamo de '
    'ejemplo - plantilla llena.xlsx». «Préstamo de ejemplo - con errores.xlsx» muestra los avisos '
    'de una tabla mal copiada.\r\n';

/// Contraseña solo para la carpeta de demostración (queda escrita en LEEME_DEMO.txt).
const contrasenaDemo = 'Demo Casa Luna Bolita 2026';

/// Dos años de historia: así «Últimos 12 meses» y «Este año» tienen un periodo anterior con datos
/// contra el cual compararse.
const mesesDeHistoria = 24;

Dinero u(num unidades) => Dinero.centavos((unidades * 100).round());

void main() {
  test('crear la carpeta de demostración', () async {
    if (destino.isEmpty) {
      fail('Indica la carpeta con --dart-define=DESTINO=...');
    }
    final carpeta = Directory(destino);
    if (carpeta.existsSync() && carpeta.listSync().isNotEmpty) {
      fail(
        'La carpeta $destino no está vacía: la demostración nunca escribe sobre datos existentes.',
      );
    }
    carpeta.createSync(recursive: true);
    final servicio = ServicioSesion(RutasDatos(carpeta));
    final sesion = await servicio.completarConfiguracion(
      await servicio.prepararConfiguracion(contrasenaDemo),
    );
    await sembrarDemo(sesion.db, conPrestamo: conPrestamo);
    await servicio.bloquear(sesion);
    final junto = carpeta.parent.path;
    if (!conPrestamo) {
      final hoy = Fecha.hoy();
      final filas = filasDelEjemplo(hoy);
      File(p.join(junto, 'Préstamo de ejemplo - plantilla llena.xlsx'))
          .writeAsBytesSync(plantillaDeEjemplo(filas: filas, datos: datosDelEjemplo(hoy)));
      File(p.join(junto, 'Préstamo de ejemplo - con errores.xlsx')).writeAsBytesSync(
        plantillaDeEjemplo(
          filas: filas,
          datos: datosDelEjemplo(hoy),
          comoDelBanco: true,
          conErrores: true,
        ),
      );
    }
    File(p.join(junto, 'LEEME_DEMO.txt')).writeAsStringSync(
      'CARPETA DE DEMOSTRACIÓN de JJ Wallet, con datos de ejemplo (no son datos reales).\r\n'
      'Contraseña: $contrasenaDemo\r\n'
      '${conPrestamo ? '' : _leemeSinPrestamo}'
      'Puedes borrar esta carpeta cuando quieras.\r\n',
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}

/// Cuánto rinde el negocio cada mes frente a uno normal: temporada alta en carnaval, vacaciones de
/// la Sierra y fin de año; baja en mayo y junio.
const _temporada = [1.1, 1.4, 0.9, 1.1, 0.7, 0.8, 1.3, 1.4, 0.8, 0.9, 1.0, 1.5];

/// Datos de ejemplo de la demostración (también los usa `recorrido_test.dart`): dos años de un mes
/// típico, con el sueldo del rol de cada año, gastos que cambian con la época, temporada alta y
/// baja en el negocio, el sueldo en la cuenta Boreal, las cuotas del préstamo debitadas de Boreal
/// el 2 de cada mes (con el aporte del titular), aportes de la pareja, retiros de utilidades y la
/// tarjeta pagada en cada ciclo. El azar usa una semilla fija: para un mismo día, los datos son
/// siempre los mismos. Lo del mes actual deja pendientes a la vista (la cuota por confirmar, pagos
/// del mes, la tarjeta por pagar, el respaldo). Sin [conPrestamo], no hay préstamo: se crea con la
/// plantilla.
Future<void> sembrarDemo(AppDatabase db, {bool conPrestamo = true}) async {
  final hoy = Fecha.hoy();
  final mes = hoy.periodo;
  final arranque = mes.sumarMeses(-(mesesDeHistoria - 1));
  final azar = Random(2026);
  num entre(num minimo, num maximo) =>
      ((minimo + azar.nextDouble() * (maximo - minimo)) * 100).round() / 100;
  bool aVeces(double probabilidad) => azar.nextDouble() < probabilidad;

  final personal = IdsSemilla.libroPersonal;
  final negocio = IdsSemilla.libroNegocio;
  String cat(int n) => idSemilla(n);
  final luna = idSemilla(0x0301);
  final bolita = idSemilla(0x0302);
  final minivan = idSemilla(0x0303);

  final ajustes = RepositorioAjustes(db);
  await ajustes.guardar(ClavesAjuste.mesArranque, arranque.iso);
  await ajustes.guardar(ClavesAjuste.asistenteCompletado, '1');

  // Cuentas, con su saldo al primer día de la historia.
  final cuentas = RepositorioCuentas(db);
  Future<String> cuenta(
    String libro,
    String nombre,
    TipoCuenta tipo,
    num saldo, {
    int? corte,
    int? pago,
  }) async => (await cuentas.crear(
    CuentasCompanion(
      libroId: Value(libro),
      nombre: Value(nombre),
      tipo: Value(tipo),
      saldoInicial: Value(u(saldo)),
      fechaSaldoInicial: Value(arranque.primerDia),
      diaCorte: Value(corte),
      diaPago: Value(pago),
    ),
  )).valorOLanzar;
  final boreal = await cuenta(personal, 'Boreal', TipoCuenta.banco, 9000);
  final ahorro = await cuenta(personal, 'Ahorro Prisma', TipoCuenta.ahorro, 650);
  final visa = await cuenta(personal, 'Visa', TipoCuenta.tarjetaCredito, 0, corte: 20, pago: 5);
  final cuentaCasa = await cuenta(negocio, 'Cuenta Mirador', TipoCuenta.banco, 300);

  // Un rol por año; el sueldo de cada mes es el que sugiere el rol de su año.
  final roles = RepositorioRol(db);
  final sueldos = <int, Dinero>{};
  for (var anio = arranque.anio; anio <= mes.anio; anio++) {
    final haber = anio == mes.anio ? 1350 : (anio == mes.anio - 1 ? 1300 : 1260);
    await roles.crear(anio: anio, haber: u(haber), sbu: u(460));
    sueldos[anio] = calcularRol((await roles.delAnio(anio))!.datos).ingresoSugerido;
  }

  final movimientos = RepositorioMovimientos(db);
  Future<void> mov(
    TipoMovimiento tipo,
    Dinero monto,
    Fecha fecha, {
    String libro = '',
    String? categoria,
    String? origen,
    String? destinoCuenta,
    String? perfil,
    String? persona,
    String? nota,
  }) async => (await movimientos.registrar(
    NuevoMovimiento(
      libroId: libro.isEmpty ? personal : libro,
      tipo: tipo,
      fecha: fecha,
      monto: monto,
      cuentaOrigenId: origen,
      cuentaDestinoId: destinoCuenta,
      categoriaId: categoria,
      perfilId: perfil,
      personaId: persona,
      nota: nota,
    ),
  )).valorOLanzar;

  // Lo cargado a la Visa, para pagar cada ciclo completo (corte el 20, pago el 5).
  final cargosVisa = <(Fecha, Dinero)>[];
  Future<void> gasto(
    num monto,
    Fecha f,
    int categoria,
    String cuentaId, {
    String? perfil,
    String? nota,
  }) async {
    await mov(
      TipoMovimiento.gasto,
      u(monto),
      f,
      categoria: cat(categoria),
      origen: cuentaId,
      perfil: perfil,
      nota: nota,
    );
    if (cuentaId == visa) {
      cargosVisa.add((f, u(monto)));
    }
  }

  // Préstamo de ejemplo (Hito 19), con montos inventados: tabla del banco con las reglas de un
  // banco real (cuota de gracia, interés por días reales), cargada desde la plantilla por el mismo
  // camino que la app, tomado medio año antes de la historia (esas cuotas se pagaron antes de usar
  // la app). El banco lo debita de Boreal con fecha tope el día 2: cada cuota pagada registra
  // también el aporte de la persona. La del mes actual queda por confirmar, para probar «Sí, ya se
  // pagó» en el Inicio.
  final prestamos = RepositorioPrestamos(db);
  String? prestamoId;
  final vencePor = <Periodo, Fecha>{};
  if (conPrestamo) {
    final desembolso = arranque.sumarMeses(-6).dia(20);
    final filas = tablaEstiloBanco(
      monto: u(48000),
      tasaPpm: 54000,
      cuotas: 240,
      desembolso: desembolso,
    );
    final tabla = importarEjemplo(
      plantillaDeEjemplo(
        filas: filas,
        datos: {CampoPrestamo.desembolso: desembolso},
        comoDelBanco: true,
      ),
    ).cuotas;
    for (final c in tabla) {
      vencePor[c.fechaVencimiento.periodo] = c.fechaVencimiento;
    }
    prestamoId = (await prestamos.crear(
      NuevoPrestamo(
        nombre: 'Préstamo de la casa',
        entidad: 'Boreal',
        datos: DatosPrestamo(
          monto: u(48000),
          tasaAnual: const Tasa.ppm(54000),
          plazoMeses: 240,
          fechaDesembolso: desembolso,
          fechaPrimeraCuota: tabla.first.fechaVencimiento,
        ),
        cuentaPagoId: cuentaCasa,
        cuentaDebitoId: boreal,
        diaDebito: 2,
      ),
      tabla: tabla,
      fuente: FuenteTabla.importada,
      cuotasYaPagadas: tabla
          .where((c) => c.fechaVencimiento.periodo.compareTo(arranque) < 0)
          .length,
    )).valorOLanzar;
  }

  for (var periodo = arranque; periodo.compareTo(mes) <= 0; periodo = periodo.siguiente) {
    final esActual = periodo == mes;
    final indice = arranque.mesesHasta(periodo);
    final factor = _temporada[periodo.mes - 1];
    // Lo de cada día del mes, en orden: así la cuenta del negocio se lleva al día.
    final delMes = <(int, Future<void> Function())>[];
    void el(int dia, Future<void> Function() hacer) => delMes.add((dia, hacer));

    // --- Personal ---
    if (!esActual) {
      // En el mes actual estos tres salen de «Pagos del mes».
      el(
        1,
        () => mov(
          TipoMovimiento.transferencia,
          u(100),
          periodo.dia(1),
          origen: boreal,
          destinoCuenta: ahorro,
          nota: 'Ahorro mensual',
        ),
      );
      el(5, () => gasto(35, periodo.dia(5), 0x1007, boreal, nota: 'Internet'));
      el(12, () => gasto(10.99, periodo.dia(12), 0x100D, visa, nota: 'Netflix'));
    }
    el(5, () async {
      // Pago de la Visa: el ciclo que cortó el 20 del mes anterior.
      final corte = periodo.anterior.dia(20);
      final desde = periodo.sumarMeses(-2).dia(20);
      final total = Dinero.suma([
        for (final (f, monto) in cargosVisa)
          if (f.esDespuesDe(desde) && !f.esDespuesDe(corte)) monto,
      ]);
      if (total.esPositivo) {
        await mov(
          TipoMovimiento.transferencia,
          total,
          periodo.dia(5),
          origen: boreal,
          destinoCuenta: visa,
          nota: 'Pago de la Visa',
        );
      }
    });
    el(8, () => gasto(entre(26, 38), periodo.dia(8), 0x1006, boreal, nota: 'Luz y agua'));
    for (final (i, d) in [4, 13, 23].indexed) {
      final monto = entre(38, 52);
      el(d, () => gasto(monto, periodo.dia(d), 0x1001, i == 1 ? visa : boreal, perfil: minivan));
    }
    for (final d in [2, 9, 16, 24]) {
      final monto = entre(55, 115) * (periodo.mes == 12 ? 1.3 : 1);
      el(d, () => gasto(monto, periodo.dia(d), 0x1004, d == 16 ? visa : boreal));
    }
    for (var i = 0; i < (periodo.mes == 12 ? 6 : 3); i++) {
      final d = 3 + azar.nextInt(24);
      final monto = entre(12, 42);
      el(d, () => gasto(monto, periodo.dia(d), 0x1003, visa));
    }
    final comidaLuna = entre(25, 40);
    el(10, () => gasto(comidaLuna, periodo.dia(10), 0x1008, boreal, perfil: luna));
    if (indice % 3 == 0) {
      final veterinario = entre(35, 55);
      el(18, () => gasto(veterinario, periodo.dia(18), 0x1008, boreal, perfil: bolita));
    }
    final cuidado = entre(12, 22);
    el(14, () => gasto(cuidado, periodo.dia(14), 0x100B, boreal));
    if (aVeces(0.6)) {
      final monto = entre(15, 45);
      el(20, () => gasto(monto, periodo.dia(20), 0x100D, visa));
    }
    if (periodo.mes == 7) {
      el(15, () => gasto(280, periodo.dia(15), 0x100D, visa, nota: 'Viaje a Baños'));
    }
    if (periodo.mes == 12) {
      final monto = entre(120, 220);
      el(15, () => gasto(monto, periodo.dia(15), 0x100E, visa, nota: 'Ropa de fin de año'));
    } else if (aVeces(0.2)) {
      final monto = entre(30, 70);
      el(17, () => gasto(monto, periodo.dia(17), 0x100E, visa));
    }
    if (periodo.mes == 3 || periodo.mes == 9) {
      final monto = entre(180, 320);
      el(
        22,
        () => gasto(
          monto,
          periodo.dia(22),
          0x1009,
          boreal,
          perfil: minivan,
          nota: 'Mantenimiento de la minivan',
        ),
      );
    }
    if (aVeces(0.25)) {
      final monto = entre(25, 70);
      el(11, () => gasto(monto, periodo.dia(11), 0x100A, boreal));
    }
    if (aVeces(0.3)) {
      final monto = entre(30, 120);
      el(19, () => gasto(monto, periodo.dia(19), 0x1005, boreal));
    }
    final pareja = switch (periodo.mes) {
      2 => 60,
      12 => 120,
      _ => aVeces(0.3) ? entre(20, 50) : 0,
    };
    if (pareja > 0) {
      el(26, () => gasto(pareja, periodo.dia(26), 0x100C, visa));
    }
    if (aVeces(0.3)) {
      final monto = entre(5, 15);
      el(7, () => gasto(monto, periodo.dia(7), 0x1002, IdsSemilla.cuentaEfectivo));
    }
    el(
      28,
      () => mov(
        TipoMovimiento.ingreso,
        sueldos[periodo.anio]!,
        periodo.dia(28),
        categoria: IdsSemilla.categoriaSueldo,
        destinoCuenta: boreal,
        nota: 'Sueldo de ${periodo.nombre}',
      ),
    );
    if (aVeces(0.1)) {
      final monto = entre(40, 150);
      el(
        17,
        () => mov(
          TipoMovimiento.ingreso,
          u(monto),
          periodo.dia(17),
          categoria: cat(0x1103),
          destinoCuenta: boreal,
          nota: 'Venta de cosas usadas',
        ),
      );
    }

    // --- Casa Mirador ---
    Future<void> enNegocio(TipoMovimiento tipo, num monto, int dia, int categoria, {String? nota}) {
      final valor = u(monto);
      return mov(
        tipo,
        valor,
        periodo.dia(dia),
        libro: negocio,
        categoria: cat(categoria),
        origen: tipo == TipoMovimiento.gasto ? cuentaCasa : null,
        destinoCuenta: tipo == TipoMovimiento.ingreso ? cuentaCasa : null,
        nota: nota,
      );
    }

    final dias = factor >= 1.3 ? [6, 15, 24] : [8, 20];
    final totalReservas = 820 * factor * entre(0.9, 1.1);
    for (final d in dias) {
      final reserva = (totalReservas / dias.length * 100).round() / 100;
      final limpieza = entre(45, 70);
      el(d, () async {
        await enNegocio(TipoMovimiento.ingreso, reserva, d, 0x1301);
        await enNegocio(
          TipoMovimiento.gasto,
          (reserva * 3).round() / 100,
          d,
          0x1206,
          nota: 'Comisión de la plataforma',
        );
      });
      el(d + 1, () => enNegocio(TipoMovimiento.gasto, limpieza, d + 1, 0x1202));
    }
    if (factor >= 1.3) {
      final directa = entre(200, 300);
      el(18, () => enNegocio(TipoMovimiento.ingreso, directa, 18, 0x1302));
    }
    if (!esActual) {
      final servicios = entre(40, 58);
      el(10, () => enNegocio(TipoMovimiento.gasto, servicios, 10, 0x1201, nota: 'Luz del negocio'));
    }
    final insumos = entre(35, 70);
    el(12, () => enNegocio(TipoMovimiento.gasto, insumos, 12, 0x1203));
    if (indice % 4 == 2) {
      final arreglo = entre(80, 220);
      el(21, () => enNegocio(TipoMovimiento.gasto, arreglo, 21, 0x1204));
    }
    if (periodo.mes == 4) {
      el(25, () => enNegocio(TipoMovimiento.gasto, 150, 25, 0x1207, nota: 'Patente municipal'));
    }
    if (indice % 3 == 1) {
      el(
        15,
        () => mov(
          TipoMovimiento.aporte,
          u(150),
          periodo.dia(15),
          libro: negocio,
          destinoCuenta: cuentaCasa,
          persona: IdsSemilla.personaPareja,
        ),
      );
    }
    // Cada seis meses, la persona retira utilidades a su cuenta.
    if (indice % 6 == 5) {
      el(
        27,
        () => mov(
          TipoMovimiento.retiro,
          u(1500),
          periodo.dia(27),
          libro: negocio,
          origen: cuentaCasa,
          destinoCuenta: boreal,
          persona: IdsSemilla.personaTitular,
          nota: 'Retiro de utilidades',
        ),
      );
    }
    // La cuota vence el 2 (o el lunes siguiente) y el banco la debita de Boreal (con el aporte de
    // la persona). La del mes actual no se registra: el Inicio pregunta si ya se pagó.
    final vence = vencePor[periodo];
    if (!esActual && vence != null) {
      el(vence.dia, () async {
        final proxima = (await prestamos.completo(prestamoId!))!.proximaPorPagar;
        if (proxima != null && proxima.fechaVencimiento.periodo == periodo) {
          await prestamos.pagarCuota(proxima.id, fecha: proxima.fechaVencimiento);
        }
      });
    }

    delMes.sort((a, b) => a.$1.compareTo(b.$1));
    for (final (dia, hacer) in delMes) {
      if (!esActual || dia <= hoy.dia) {
        await hacer();
      }
    }
  }

  // Presupuesto desde el inicio de la historia.
  final presupuestos = RepositorioPresupuestos(db);
  for (final (categoria, tope) in [
    (0x1001, 150),
    (0x1004, 350),
    (0x1003, 90),
    (0x1008, 60),
    (0x100D, 40),
  ]) {
    await presupuestos.fijar(cat(categoria), arranque, u(tope));
  }

  // Meta de ahorro y pagos del mes (el mes actual se paga desde «Pagos del mes»).
  final meta = (await RepositorioMetas(db).crear(
    MetasAhorroCompanion(
      nombre: const Value('Fondo de emergencia'),
      cuentaId: Value(ahorro),
      objetivo: Value(u(5000)),
      aporteMensual: Value(u(100)),
    ),
  )).valorOLanzar;
  final pagos = RepositorioPagosRecurrentes(db, reloj: () => DateTime(mes.anio, mes.mes));
  Future<void> recurrente(
    String nombre,
    String libro,
    num monto,
    String origen, {
    int? categoria,
    String? metaId,
    int? diaSugerido,
  }) async => (await pagos.crear(
    PagosRecurrentesCompanion(
      libroId: Value(libro),
      nombre: Value(nombre),
      monto: Value(u(monto)),
      cuentaOrigenId: Value(origen),
      categoriaId: Value(categoria == null ? null : cat(categoria)),
      metaAhorroId: Value(metaId),
      diaSugerido: Value(diaSugerido),
    ),
  )).valorOLanzar;
  await recurrente('Ahorro mensual', personal, 100, boreal, metaId: meta, diaSugerido: 1);
  await recurrente('Internet', personal, 35, boreal, categoria: 0x1007, diaSugerido: 5);
  await recurrente('Netflix', personal, 10.99, visa, categoria: 0x100D, diaSugerido: 12);
  await recurrente('Luz del negocio', negocio, 48, cuentaCasa, categoria: 0x1201, diaSugerido: 10);
  final checklist = RepositorioChecklist(db);
  await checklist.generar(mes);
  for (final item in await checklist.delMes(personal, mes)) {
    final dia = item.pago.diaSugerido ?? 1;
    if ((item.pago.nombre == 'Ahorro mensual' || item.pago.nombre == 'Internet') &&
        dia <= hoy.dia) {
      await checklist.pagar(
        item.ocurrencia.id,
        checklist.movimientoSugerido(item, fecha: mes.dia(dia)),
      );
    }
  }

  // Compra diferida con la tarjeta este mes: $360 en 3 cuotas al 12 %.
  final tarjetas = RepositorioTarjetas(db);
  await tarjetas.registrarCompraDiferida(
    NuevoMovimiento(
      libroId: personal,
      tipo: TipoMovimiento.gasto,
      fecha: mes.dia(hoy.dia < 10 ? hoy.dia : 10),
      monto: u(360),
      cuentaOrigenId: visa,
      categoriaId: cat(0x100E),
      nota: 'Chompa y zapatos',
    ),
    cuotas: 3,
    tasaAnual: const Tasa.ppm(120000),
  );
  await tarjetas.cobrarCuotasVencidas(hoy);
}
