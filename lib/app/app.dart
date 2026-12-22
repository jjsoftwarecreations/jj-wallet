import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';

import '../compartido/hacker.dart';
import 'controlador_sesion.dart';
import 'enrutador.dart';
import 'proveedores.dart';
import 'tema.dart';

class JJWalletApp extends ConsumerStatefulWidget {
  const JJWalletApp({super.key});

  @override
  ConsumerState<JJWalletApp> createState() => _JJWalletAppState();
}

class _JJWalletAppState extends ConsumerState<JJWalletApp> {
  late final AppLifecycleListener _ciclo;

  ControladorSesion get _controlador => ref.read(controladorSesionProvider.notifier);

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
      onExitRequested: () async {
        await _controlador.alSalir();
        return AppExitResponse.exit;
      },
    );
    HardwareKeyboard.instance.addHandler(_alTeclado);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_alTeclado);
    _ciclo.dispose();
    super.dispose();
  }

  bool _alTeclado(KeyEvent evento) {
    _controlador.registrarActividad();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Los efectos (Hito 20) siguen el ajuste de la persona; bloqueada, no hay ajuste y valen
    // encendidos.
    final efectos = ref.watch(efectosProvider).value ?? true;
    // Siempre el tema oscuro estilo Kali (Hito 19), sea cual sea el tema de Windows.
    return MaterialApp.router(
      title: 'JJ Wallet',
      debugShowCheckedModeBanner: false,
      theme: TemaKali.tema,
      darkTheme: TemaKali.tema,
      themeMode: ThemeMode.dark,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(enrutadorProvider),
      builder: (context, hijo) => Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _controlador.registrarActividad(),
        onPointerMove: (_) => _controlador.registrarActividad(),
        onPointerSignal: (_) => _controlador.registrarActividad(),
        // Con «reducir movimiento» de Windows, tampoco se anima nada.
        child: EfectosHacker(
          activos: efectos && !MediaQuery.disableAnimationsOf(context),
          child: hijo!,
        ),
      ),
    );
  }
}

/// Punto de entrada común para `main` y las pruebas.
///
/// Sin reintentos automáticos de Riverpod: un fallo aquí (por ejemplo, sesión bloqueada) no se
/// arregla reintentando, y los errores se muestran a la persona como mensajes.
Widget crearApp({List<Override> reemplazos = const []}) =>
    ProviderScope(overrides: reemplazos, retry: (_, _) => null, child: const JJWalletApp());
