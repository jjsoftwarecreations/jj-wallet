import 'package:flutter/material.dart';

import '../core/dinero.dart';

/// Colores de los gráficos del tablero, sobre el fondo oscuro del tema Kali (Hito 19). Paleta
/// categórica de 8 tonos en orden fijo, sin verde, validada para daltonismo, luminosidad y
/// contraste contra el fondo de las tarjetas. Los colores de estado (bien, advertencia, error) no
/// se usan para series.
final class PaletaGraficos {
  const PaletaGraficos._();

  factory PaletaGraficos.de(BuildContext context) => kali;

  /// La única paleta: el tema es siempre el oscuro estilo Kali.
  static const kali = PaletaGraficos._();

  static const _tonos = [
    Color(0xFF4A81EB), // azul Kali
    Color(0xFFDE6E29), // naranja
    Color(0xFF01A2C5), // cian
    Color(0xFFB68C00), // ocre
    Color(0xFFC34189), // magenta
    Color(0xFF7B57C8), // violeta
    Color(0xFFD03739), // rojo
    Color(0xFFB379C0), // lila
  ];

  /// Color del lugar [slot] (0 a 7) de la paleta categórica, siempre en el mismo orden.
  Color categoria(int slot) => _tonos[slot];

  /// Lo que no lleva color propio («Otras»).
  Color get otras => const Color(0xFF7C8394);

  Color get ingresos => categoria(2);
  Color get gastos => categoria(1);
  Color get balance => categoria(0);

  /// Un solo tono para comparar magnitudes (barras de un solo color).
  Color get magnitud => categoria(0);

  /// Rejilla y ejes, discretos.
  Color get rejilla => const Color(0xFF2A3140);
  Color get tintaSecundaria => const Color(0xFFA9B2C3);
}

/// Monto corto para ejes y etiquetas pequeñas: `$850`, `$1.2k`, `$3.4M`. Los valores de los
/// gráficos van en centavos (enteros); aquí solo se da formato.
String montoCorto(num centavos) {
  final unidades = centavos.round() ~/ 100;
  final signo = unidades < 0 ? '-' : '';
  final valor = unidades.abs();
  if (valor >= 1000000) {
    return '$signo\$${_unDecimal(valor, 1000000)}M';
  }
  if (valor >= 1000) {
    return '$signo\$${_unDecimal(valor, 1000)}k';
  }
  return '$signo\$$valor';
}

String _unDecimal(int valor, int escala) {
  final decimas = (valor * 10 + escala ~/ 2) ~/ escala;
  return decimas % 10 == 0 ? '${decimas ~/ 10}' : '${decimas ~/ 10}.${decimas % 10}';
}

/// Porcentaje en puntos básicos como texto: `51,6 %`.
String porcentaje(int puntosBasicos) {
  final decimas = (puntosBasicos.abs() + 5) ~/ 10;
  final signo = puntosBasicos < 0 ? '-' : '';
  return '$signo${decimas ~/ 10},${decimas % 10} %';
}

/// El monto de un gráfico (centavos como número) con el formato normal de la app.
String montoCompleto(num centavos) => Dinero.centavos(centavos.round()).formatear();
