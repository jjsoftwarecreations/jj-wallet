import 'dart:io';

import 'package:cryptography/dart.dart';
import 'package:jj_wallet/core/resultado.dart';
import 'package:jj_wallet/datos/base/base_cifrada.dart';
import 'package:jj_wallet/datos/ubicacion.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/seguridad/archivo_en_uso.dart';
import 'package:jj_wallet/seguridad/errores_seguridad.dart';
import 'package:jj_wallet/seguridad/kdf.dart';
import 'package:jj_wallet/seguridad/sesion.dart';
import 'package:test/test.dart';

const contrasena = 'La Luna y Bolita 2026';
const otraContrasena = 'Minivan azul en la costa 99';

void main() {
  late Directory temporal;
  late RutasDatos rutas;
  late ServicioSesion servicio;

  ServicioSesion nuevoServicio({int proceso = 100}) => ServicioSesion(
    rutas,
    enUso: ArchivoEnUso(rutas.enUso, equipo: 'PC-PRUEBA', proceso: proceso),
    calibrar: () async => const Calibracion(ParametrosKdf.prueba, 1),
  );

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('jj_wallet_sesion_');
    rutas = RutasDatos(temporal);
    servicio = nuevoServicio();
  });

  tearDown(() => temporal.deleteSync(recursive: true));

  Future<(SesionAbierta, String)> configurar() async {
    final pendiente = await servicio.prepararConfiguracion(contrasena);
    final clave = pendiente.claveRecuperacion.formateada;
    final sesion = await servicio.completarConfiguracion(pendiente);
    return (sesion, clave);
  }

  String huella(File archivo) => const DartSha256().hashSync(archivo.readAsBytesSync()).toString();

  group('configuración inicial', () {
    test('carpeta vacía: sin configurar', () {
      expect(servicio.revisar(), isA<CarpetaSinConfigurar>());
    });

    test('preparar no escribe nada hasta confirmar la clave de recuperación', () async {
      final pendiente = await servicio.prepararConfiguracion(contrasena);
      expect(temporal.listSync(), isEmpty);
      expect(pendiente.claveRecuperacion.grupos, hasLength(7));
      pendiente.descartar();
      expect(() => servicio.completarConfiguracion(pendiente), throwsStateError);
    });

    test('rechaza una contraseña débil con un mensaje claro', () async {
      await expectLater(
        servicio.prepararConfiguracion('corta'),
        throwsA(isA<ContrasenaDebil>().having((e) => e.mensaje, 'mensaje', contains('12'))),
      );
    });

    test('al completar crea la base cifrada, llaves.json y los ajustes iniciales', () async {
      final (sesion, _) = await configurar();
      expect(rutas.base.existsSync(), isTrue);
      expect(rutas.llaves.existsSync(), isTrue);
      expect(tieneCabeceraSqliteEnClaro(rutas.base), isFalse);
      expect(esLegibleSinLlave(rutas.base.path), isFalse);
      expect(await sesion.ajustes.leer(ClavesAjuste.dispositivoId), isNotNull);
      expect(await sesion.ajustes.minutosBloqueo(), 5);
      expect(servicio.revisar(), isA<CarpetaConfigurada>());
      await servicio.bloquear(sesion);
    });

    test('una base sin llaves (la de prueba del Hito 0) se aparta, nunca se borra', () async {
      rutas.base.writeAsStringSync('base anterior');
      final estado = servicio.revisar();
      expect(estado, isA<CarpetaSinConfigurar>());
      expect((estado as CarpetaSinConfigurar).hayBaseHuerfana, isTrue);
      final (sesion, _) = await configurar();
      final apartadas = temporal.listSync().whereType<File>().where(
        (f) => f.path.contains('jj_wallet.db.sin_llaves_'),
      );
      expect(apartadas.single.readAsStringSync(), 'base anterior');
      await servicio.bloquear(sesion);
    });
  });

  group('desbloqueo', () {
    test('la contraseña correcta abre y los datos siguen ahí', () async {
      final (sesion, _) = await configurar();
      await sesion.ajustes.guardar('prueba', 'valor guardado');
      await servicio.bloquear(sesion);

      final abierta = await nuevoServicio().desbloquear(contrasena);
      expect(await abierta.ajustes.leer('prueba'), 'valor guardado');
      await nuevoServicio().bloquear(abierta);
    });

    test('la contraseña incorrecta no abre y el error no revela nada', () async {
      final (sesion, _) = await configurar();
      await servicio.bloquear(sesion);

      for (final mala in ['la luna y bolita 2026', 'La Luna y Bolita 202', '', 'x' * 200]) {
        await expectLater(
          servicio.desbloquear(mala),
          throwsA(
            isA<ContrasenaIncorrecta>().having(
              (e) => e.mensaje,
              'mensaje',
              'La contraseña no es correcta. Vuelve a intentarlo.',
            ),
          ),
        );
      }
      expect(rutas.enUso.existsSync(), isFalse, reason: 'un intento fallido no toma la carpeta');
    });

    test('al bloquear, la base queda cerrada, la llave en ceros y la carpeta libre', () async {
      final (sesion, _) = await configurar();
      expect(rutas.enUso.existsSync(), isTrue);
      await servicio.bloquear(sesion);
      expect(sesion.cerrada, isTrue);
      expect(sesion.llaveParaPruebas.every((b) => b == 0), isTrue);
      expect(rutas.enUso.existsSync(), isFalse);
      await expectLater(sesion.ajustes.leer(ClavesAjuste.dispositivoId), throwsA(anything));
    });

    test('abrir la misma carpeta dos veces: la segunda no se abre y avisa', () async {
      final (sesion, _) = await configurar();
      final segundaVentana = nuevoServicio(proceso: 200);
      expect(segundaVentana.revisar(), isA<CarpetaOcupada>());
      await expectLater(segundaVentana.desbloquear(contrasena), throwsA(isA<CarpetaEnUsoError>()));
      await servicio.bloquear(sesion);
      expect(segundaVentana.revisar(), isA<CarpetaConfigurada>());
    });
  });

  group('clave de recuperación', () {
    test('permite fijar una contraseña nueva; la vieja deja de servir', () async {
      final (sesion, clave) = await configurar();
      await sesion.ajustes.guardar('prueba', 'sigue aquí');
      await servicio.bloquear(sesion);

      final recuperada = await servicio.recuperar(clave.toLowerCase(), otraContrasena);
      expect(await recuperada.ajustes.leer('prueba'), 'sigue aquí');
      await servicio.bloquear(recuperada);

      await expectLater(servicio.desbloquear(contrasena), throwsA(isA<ContrasenaIncorrecta>()));
      await servicio.bloquear(await servicio.desbloquear(otraContrasena));
      // La misma clave de recuperación sigue sirviendo.
      await servicio.bloquear(await servicio.recuperar(clave, contrasena));
    });

    test('una clave válida pero de otros datos no abre', () async {
      final (sesion, _) = await configurar();
      await servicio.bloquear(sesion);
      final ajena = (await servicio.prepararConfiguracion(contrasena)).claveRecuperacion;
      await expectLater(
        servicio.recuperar(ajena.formateada, otraContrasena),
        throwsA(isA<ClaveRecuperacionIncorrecta>()),
      );
    });

    test('una clave mal copiada se detecta antes de intentar abrir', () async {
      final (sesion, clave) = await configurar();
      await servicio.bloquear(sesion);
      await expectLater(
        servicio.recuperar(clave.substring(0, 20), otraContrasena),
        throwsA(isA<ErrorEntrada>()),
      );
    });
  });

  group('cambiar contraseña', () {
    test('no altera la base de datos y la nueva contraseña abre', () async {
      final (sesion, _) = await configurar();
      final antes = huella(rutas.base);
      await servicio.cambiarContrasena(sesion, contrasena, otraContrasena);
      expect(huella(rutas.base), antes);
      await servicio.bloquear(sesion);

      await expectLater(servicio.desbloquear(contrasena), throwsA(isA<ContrasenaIncorrecta>()));
      await servicio.bloquear(await servicio.desbloquear(otraContrasena));
    });

    test('exige la contraseña actual correcta', () async {
      final (sesion, _) = await configurar();
      final llavesAntes = rutas.llaves.readAsStringSync();
      await expectLater(
        servicio.cambiarContrasena(sesion, 'no es la actual 123', otraContrasena),
        throwsA(isA<ContrasenaIncorrecta>()),
      );
      expect(rutas.llaves.readAsStringSync(), llavesAntes);
      await servicio.bloquear(sesion);
    });
  });

  group('carpeta dañada', () {
    test('llaves.json dañado: error claro, no se ofrece configurar de nuevo', () async {
      final (sesion, _) = await configurar();
      await servicio.bloquear(sesion);
      rutas.llaves.writeAsStringSync('{roto');
      final estado = servicio.revisar();
      expect(estado, isA<CarpetaConError>());
      expect((estado as CarpetaConError).error, isA<LlavesDanadas>());
    });

    test('falta la base: error claro, no se crea una vacía', () async {
      final (sesion, _) = await configurar();
      await servicio.bloquear(sesion);
      rutas.base.deleteSync();
      final estado = servicio.revisar();
      expect((estado as CarpetaConError).error, isA<BaseNoEncontrada>());
      expect(rutas.base.existsSync(), isFalse);
    });
  });

  test('ningún archivo de la carpeta contiene la contraseña ni la clave', () async {
    final (sesion, clave) = await configurar();
    await servicio.bloquear(sesion);
    for (final archivo in temporal.listSync().whereType<File>()) {
      final texto = String.fromCharCodes(archivo.readAsBytesSync());
      expect(texto, isNot(contains(contrasena)), reason: archivo.path);
      expect(texto, isNot(contains(clave.replaceAll('-', ''))), reason: archivo.path);
    }
  });
}
