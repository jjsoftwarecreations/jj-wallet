import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/controlador_sesion.dart';
import 'package:jj_wallet/app/enrutador.dart';
import 'package:jj_wallet/app/version.dart';

void main() {
  group('redirigir', () {
    test('con la sesión bloqueada, ninguna pantalla con datos es alcanzable', () {
      const estado = Bloqueada();
      for (final ruta in [
        Rutas.inicio,
        Rutas.analisis,
        Rutas.ajustes,
        Rutas.cambiarContrasena,
        Rutas.configurar,
      ]) {
        expect(redirigir(estado, ruta), Rutas.desbloqueo, reason: ruta);
      }
      expect(redirigir(estado, Rutas.desbloqueo), isNull);
      expect(redirigir(estado, Rutas.recuperar), isNull);
    });

    test('sin configurar solo permite bienvenida y configuración', () {
      const estado = SinConfigurar(hayBaseHuerfana: false);
      expect(redirigir(estado, Rutas.inicio), Rutas.bienvenida);
      expect(redirigir(estado, Rutas.desbloqueo), Rutas.bienvenida);
      expect(redirigir(estado, Rutas.configurar), isNull);
    });

    test('errores y carpeta en uso llevan a la pantalla de estado', () {
      expect(redirigir(const ErrorCarpeta('x'), Rutas.inicio), Rutas.estado);
      expect(redirigir(const CarpetaEnUso(null, abandonada: true), Rutas.estado), isNull);
    });
  });

  test('la versión mostrada coincide con pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*(\d+\.\d+\.\d+)', multiLine: true).firstMatch(pubspec);
    expect(version?.group(1), versionApp);
  });
}
