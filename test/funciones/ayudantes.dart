import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/app.dart';
import 'package:jj_wallet/app/controlador_sesion.dart';
import 'package:jj_wallet/app/proveedores.dart';
import 'package:jj_wallet/datos/base/app_database.dart';
import 'package:jj_wallet/seguridad/sesion.dart';

/// Sesión ya desbloqueada sobre una base en memoria, sin archivos ni Argon2id.
class ControladorPrueba extends ControladorSesion {
  ControladorPrueba(this.db, {this.asistentePendiente = false});

  final AppDatabase db;
  final bool asistentePendiente;

  @override
  EstadoSesion build() => Desbloqueada(
    SesionAbierta.paraPruebas(db),
    minutosBloqueo: 5,
    asistentePendiente: asistentePendiente,
  );

  @override
  Future<void> bloquear({bool porInactividad = false}) async =>
      state = Bloqueada(porInactividad: porInactividad);
}

/// Apaga las animaciones y los efectos del estilo hacker (Hito 20), como el interruptor de Ajustes.
/// Los que no terminan nunca (el cursor, el escáner, la cinta) dejarían a `pumpAndSettle` esperando
/// para siempre. Las animaciones de Flutter (diálogos, indicador de carga) siguen igual.
final sinEfectos = efectosProvider.overrideWithValue(const AsyncData(false));

/// Pide «reducir movimiento», como en la configuración de Windows: también apaga los efectos.
void reducirMovimiento(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Abre la app desbloqueada sobre [db] en una ventana de escritorio de 1400×1000. [reemplazos]
/// permite, por ejemplo, fijar el reloj. Sin los efectos del estilo hacker, salvo que se pidan
/// [efectos] (entonces hay que avanzar con `pump`, no con `pumpAndSettle`).
Future<void> abrirAppDePrueba(
  WidgetTester tester,
  AppDatabase db, {
  bool asistentePendiente = false,
  bool efectos = false,
  List<Override> reemplazos = const [],
}) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    crearApp(
      reemplazos: [
        controladorSesionProvider.overrideWith(
          () => ControladorPrueba(db, asistentePendiente: asistentePendiente),
        ),
        if (!efectos) sinEfectos,
        ...reemplazos,
      ],
    ),
  );
  if (efectos) {
    // Lo que tarda en cargar la base y en terminar las animaciones de entrada.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  } else {
    await tester.pumpAndSettle();
  }
}

/// Desmonta la app y cierra la base dentro de la prueba. Drift usa temporizadores al cerrar sus
/// consultas y la base; con el reloj simulado de las pruebas hay que dejarlos correr.
Future<void> cerrarAppDePrueba(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  final cierre = db.close();
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  await cierre;
}

/// Toca una sección del menú lateral. El menú se desplaza cuando no caben todas: primero se
/// asegura de que esté a la vista.
Future<void> irAlMenu(WidgetTester tester, String seccion, {bool esperar = true}) async {
  final destino = find.descendant(of: find.byType(NavigationRail), matching: find.text(seccion));
  await tester.ensureVisible(destino);
  await tester.tap(destino);
  if (esperar) {
    await tester.pumpAndSettle();
  }
}
