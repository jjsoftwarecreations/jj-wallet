import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jj_wallet/app/app.dart';
import 'package:jj_wallet/app/controlador_sesion.dart';
import 'package:jj_wallet/datos/registro_tecnico.dart';
import 'package:jj_wallet/datos/ubicacion.dart';
import 'package:jj_wallet/funciones/ajustes/pantalla_ajustes.dart';
import 'package:jj_wallet/funciones/configuracion_inicial/pantalla_asistente.dart';
import 'package:jj_wallet/funciones/configuracion_inicial/pantalla_bienvenida.dart';
import 'package:jj_wallet/funciones/desbloqueo/pantalla_desbloqueo.dart';
import 'package:jj_wallet/funciones/inicio/pantalla_inicio.dart';
import 'package:jj_wallet/repositorios/repositorio_ajustes.dart';
import 'package:jj_wallet/seguridad/archivo_en_uso.dart';
import 'package:jj_wallet/seguridad/kdf.dart';
import 'package:jj_wallet/seguridad/sesion.dart';

import 'ayudantes.dart';

const contrasena = 'La Luna y Bolita 2026';

void main() {
  late Directory temporal;
  late RutasDatos rutas;
  var ahora = DateTime(2026, 9, 28, 12);

  ServicioSesion servicio({int proceso = 100}) => ServicioSesion(
    rutas,
    enUso: ArchivoEnUso(rutas.enUso, equipo: 'PC-PRUEBA', proceso: proceso),
    calibrar: () async => const Calibracion(ParametrosKdf.prueba, 1),
  );

  Widget app() => crearApp(
    reemplazos: [
      fabricaServicioSesionProvider.overrideWithValue(servicio),
      relojProvider.overrideWithValue(() => ahora),
      registroTecnicoProvider.overrideWithValue(RegistroTecnico(rutas.logs)),
      sinEfectos,
    ],
  );

  /// Todo lo que hay en la carpeta de datos, incluidos los registros técnicos.
  String contenidoDeLaCarpeta() => [
    for (final archivo in temporal.listSync(recursive: true).whereType<File>())
      String.fromCharCodes(archivo.readAsBytesSync()),
  ].join('\n');

  String registro() => RegistroTecnico(rutas.logs).actual.readAsStringSync();

  /// Ventana de escritorio (1366×1000) en lugar de la superficie de 800×600 por defecto.
  Future<void> abrirApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1366, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
  }

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('jj_wallet_ui_');
    rutas = RutasDatos(temporal);
    ahora = DateTime(2026, 9, 28, 12);
  });

  tearDown(() => temporal.deleteSync(recursive: true));

  /// Deja correr el trabajo real (Argon2id en isolate, base en segundo plano) hasta que aparezca
  /// [buscado].
  Future<void> esperarA(WidgetTester tester, Finder buscado) async {
    for (var i = 0; i < 400 && buscado.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(buscado, findsOneWidget);
  }

  /// Deja correr el trabajo real hasta que se cumpla [condicion] (por ejemplo, que al bloquear se
  /// suelte `.en_uso`, lo que ocurre después de cerrar la base en su isolate).
  Future<void> esperarQue(WidgetTester tester, bool Function() condicion) async {
    for (var i = 0; i < 400 && !condicion(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(condicion(), isTrue);
  }

  /// Carpeta ya configurada y bloqueada.
  Future<void> configurarCarpeta(WidgetTester tester) => tester.runAsync(() async {
    final s = servicio();
    final sesion = await s.completarConfiguracion(await s.prepararConfiguracion(contrasena));
    await sesion.ajustes.guardar(ClavesAjuste.asistenteCompletado, '1');
    await s.bloquear(sesion);
  });

  Finder campo(String etiqueta) => find.widgetWithText(TextField, etiqueta);

  testWidgets('desbloqueo: la contraseña incorrecta avisa y la correcta entra', (tester) async {
    await configurarCarpeta(tester);
    await abrirApp(tester);
    expect(find.byType(PantallaDesbloqueo), findsOneWidget);

    await tester.enterText(campo('Contraseña maestra'), 'no es esta contraseña');
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await esperarA(tester, find.text('La contraseña no es correcta. Vuelve a intentarlo.'));

    await tester.enterText(campo('Contraseña maestra'), contrasena);
    await tester.tap(find.text('Desbloquear'));
    await esperarA(tester, find.byType(PantallaInicio));
    expect(rutas.enUso.existsSync(), isTrue);

    await tester.tap(find.byTooltip('Bloquear'));
    await esperarA(tester, find.byType(PantallaDesbloqueo));
    await esperarQue(tester, () => !rutas.enUso.existsSync());

    // El registro técnico anota lo que pasó, nunca lo que se escribió.
    expect(registro(), contains('desbloqueo_fallido · ContrasenaIncorrecta'));
    expect(registro(), contains('INFO  desbloqueo\n'));
    expect(registro(), contains('bloqueo · manual'));
    expect(contenidoDeLaCarpeta(), isNot(contains('no es esta contraseña')));
    expect(contenidoDeLaCarpeta(), isNot(contains(contrasena)));
  });

  testWidgets('bloqueo automático tras los minutos configurados sin actividad', (tester) async {
    await configurarCarpeta(tester);
    await abrirApp(tester);
    await tester.enterText(campo('Contraseña maestra'), contrasena);
    await tester.tap(find.text('Desbloquear'));
    await esperarA(tester, find.byType(PantallaInicio));

    ahora = ahora.add(const Duration(minutes: 4, seconds: 50));
    await tester.pump(const Duration(seconds: 6));
    expect(find.byType(PantallaInicio), findsOneWidget, reason: 'aún no llega a 5 minutos');

    ahora = ahora.add(const Duration(seconds: 10));
    await tester.pump(const Duration(seconds: 6));
    await esperarA(
      tester,
      find.text('Se bloqueó por inactividad. Escribe tu contraseña para continuar.'),
    );
    await esperarQue(tester, () => !rutas.enUso.existsSync());
    expect(registro(), contains('bloqueo · por inactividad'));
  });

  testWidgets('abrir la misma carpeta dos veces muestra el aviso', (tester) async {
    await configurarCarpeta(tester);
    final otraVentana = ArchivoEnUso(rutas.enUso, equipo: 'PC-PRUEBA', proceso: 999)..tomar();
    addTearDown(otraVentana.soltar);

    await abrirApp(tester);
    expect(find.text('JJ Wallet ya está abierta'), findsOneWidget);
    expect(find.textContaining('«PC-PRUEBA»'), findsOneWidget);

    otraVentana.soltar();
    await tester.tap(find.text('Volver a revisar'));
    await tester.pumpAndSettle();
    expect(find.byType(PantallaDesbloqueo), findsOneWidget);
  });

  testWidgets('configuración inicial completa solo con la interfaz', (tester) async {
    await abrirApp(tester);
    expect(find.byType(PantallaBienvenida), findsOneWidget);
    await tester.tap(find.text('Empezar'));
    await tester.pumpAndSettle();

    await tester.enterText(campo('Contraseña maestra'), 'corta');
    await tester.pump();
    expect(find.textContaining('llevas 5'), findsOneWidget);
    await tester.enterText(campo('Contraseña maestra'), contrasena);
    await tester.enterText(campo('Repite la contraseña'), contrasena);
    await tester.pump();
    await tester.tap(find.text('Continuar'));
    await esperarA(tester, find.text('Tu clave de recuperación'));

    final clave = tester.widget<SelectableText>(find.byType(SelectableText)).data!.split('-');
    expect(clave, hasLength(7));
    expect(temporal.listSync(), isEmpty, reason: 'nada se escribe antes de confirmar');

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    final pedidos = RegExp(r'grupos (\d) y (\d)')
        .firstMatch(tester.widget<Text>(find.textContaining('Escribe los grupos')).data!)!;
    final a = int.parse(pedidos.group(1)!) - 1;
    final b = int.parse(pedidos.group(2)!) - 1;

    await tester.enterText(campo('Grupo ${a + 1}'), 'ZZZZ');
    await tester.enterText(campo('Grupo ${b + 1}'), clave[b]);
    await tester.tap(find.text('Confirmar y crear mis datos'));
    await tester.pump();
    expect(find.text('No coincide con la clave. Revisa lo que anotaste.'), findsOneWidget);

    await tester.enterText(campo('Grupo ${a + 1}'), clave[a].toLowerCase());
    await tester.tap(find.text('Confirmar y crear mis datos'));
    await esperarA(tester, find.text('Todo listo'));
    expect(rutas.llaves.existsSync(), isTrue);
    expect(rutas.base.existsSync(), isTrue);

    await tester.tap(find.text('Empezar a usar JJ Wallet'));
    await esperarA(tester, find.byType(PantallaAsistente));
    await tester.tap(find.text('Continuar'));
    await esperarA(tester, find.text('Tus cuentas'));
    await esperarA(tester, find.text('Efectivo'));
    await tester.tap(find.text('Terminar'));
    await esperarA(tester, find.byType(PantallaInicio));

    await irAlMenu(tester, 'Ajustes', esperar: false);
    await esperarA(tester, find.byType(PantallaAjustes));
    expect(find.byType(PantallaAjustes), findsOneWidget);
    expect(find.text('5 minutos'), findsOneWidget);

    await tester.tap(find.text('Bloquear ahora'));
    await esperarA(tester, find.byType(PantallaDesbloqueo));
    await esperarQue(tester, () => !rutas.enUso.existsSync());
  });
}
