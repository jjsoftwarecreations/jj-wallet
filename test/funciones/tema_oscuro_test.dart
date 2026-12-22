import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/tema.dart';
import 'package:jj_wallet/compartido/colores.dart';
import 'package:jj_wallet/compartido/paleta_graficos.dart';
import 'package:jj_wallet/datos/base/app_database.dart';

import 'ayudantes.dart';

/// Tema oscuro estilo Kali, siempre (Hito 19): aunque Windows esté en claro, la app es oscura, las
/// pantallas se dibujan sin errores y no queda ningún color verde.
void main() {
  testWidgets('las pantallas principales en el tema Kali, con Windows en claro', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final db = AppDatabase.enMemoria();
    await abrirAppDePrueba(tester, db);
    final tema = Theme.of(tester.element(find.byType(Scaffold).first));
    expect(tema.brightness, Brightness.dark, reason: 'siempre oscuro');
    expect(tema.colorScheme.primary, TemaKali.azul);
    expect(tema.colorScheme.exito, TemaKali.cian, reason: 'lo que está bien es cian');

    for (final seccion in [
      'Inicio',
      'Análisis',
      'Resumen',
      'Movimientos',
      'Rol de pagos',
      'Pagos del mes',
      'Presupuesto',
      'Metas',
      'Perfiles',
      'Tarjeta',
      'Préstamo',
      'Aportes',
      'Cuentas',
      'Categorías',
      'Atajos',
      'Ajustes',
    ]) {
      await irAlMenu(tester, seccion);
      expect(tester.takeException(), isNull, reason: seccion);
    }
    await cerrarAppDePrueba(tester, db);
  });

  test('ningún color de la app es verde', () {
    final esquema = TemaKali.esquema;
    final colores = <String, Color>{
      'primario': esquema.primary,
      'secundario': esquema.secondary,
      'terciario': esquema.tertiary,
      'contenedor primario': esquema.primaryContainer,
      'contenedor secundario': esquema.secondaryContainer,
      'error': esquema.error,
      'bien': esquema.exito,
      'fondo de bien': esquema.contenedorExito,
      'texto sobre bien': esquema.sobreContenedorExito,
      'advertencia': esquema.advertencia,
      'fondo': TemaKali.fondo,
      'panel': TemaKali.panel,
      'barra': TemaKali.barra,
      'borde': TemaKali.borde,
      'texto tenue': TemaKali.tenue,
      'fondo de atención': esquema.contenedorAdvertencia,
      'texto sobre atención': esquema.sobreContenedorAdvertencia,
    };
    const graficos = PaletaGraficos.kali;
    for (var i = 0; i < 8; i++) {
      colores['gráfico $i'] = graficos.categoria(i);
    }
    colores['gráfico otras'] = graficos.otras;
    for (final MapEntry(key: nombre, value: color) in colores.entries) {
      final hsv = HSVColor.fromColor(color);
      final esVerde = hsv.hue > 75 && hsv.hue < 170 && hsv.saturation > 0.2;
      expect(esVerde, isFalse, reason: '$nombre (${color.toARGB32().toRadixString(16)}) es verde');
    }
  });
}
