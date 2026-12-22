import 'dart:ui';

import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/controlador_sesion.dart';
import 'app/version.dart';
import 'datos/registro_tecnico.dart';
import 'datos/ubicacion.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final registro = _crearRegistro();
  if (registro != null) {
    registro.inicio(versionApp);
    // Los errores no controlados quedan en el registro técnico, sin datos sensibles.
    final anterior = FlutterError.onError;
    FlutterError.onError = (detalle) {
      registro.error(detalle.exception, detalle.stack);
      anterior?.call(detalle);
    };
    PlatformDispatcher.instance.onError = (error, pila) {
      registro.error(error, pila);
      return false;
    };
  }
  runApp(
    crearApp(
      reemplazos: [if (registro != null) registroTecnicoProvider.overrideWithValue(registro)],
    ),
  );
}

/// El registro va en `datos/logs/`. Si la carpeta de datos no está disponible, no hay registro:
/// la app lo explica en su pantalla de error.
RegistroTecnico? _crearRegistro() {
  try {
    return RegistroTecnico(RutasDatos(obtenerCarpetaDatos()).logs);
  } on CarpetaDatosNoDisponible {
    return null;
  }
}
