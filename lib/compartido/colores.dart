import 'package:flutter/material.dart';

import '../app/tema.dart';

/// Colores de estado del tema Kali (Hito 19). El rojo de error ya lo trae el esquema (`error`);
/// aquí van el cian de «bien» (no hay verde en la app) y el ámbar de advertencia.
extension ColoresDeEstado on ColorScheme {
  /// Cian de «bien»: pagado, ganancia, meta cumplida, semáforo dentro del presupuesto, ingresos.
  Color get exito => TemaKali.cian;

  /// Fondo suave para un aviso de éxito, con [sobreContenedorExito] encima.
  Color get contenedorExito => const Color(0xFF0D3440);

  Color get sobreContenedorExito => const Color(0xFFBFEFFA);

  /// Ámbar de advertencia: semáforo amarillo, contraseña apenas aceptable.
  Color get advertencia => const Color(0xFFF4B942);

  /// Fondo suave de «atención» (no es un error), con [sobreContenedorAdvertencia] encima: por
  /// ejemplo, la tabla del banco que no coincide con la calculada, donde manda la del banco.
  Color get contenedorAdvertencia => const Color(0xFF3D2E0A);

  Color get sobreContenedorAdvertencia => const Color(0xFFFFE3A3);
}
