import 'package:flutter/material.dart';

/// Tema de la app: oscuro estilo Kali Linux, siempre (Hito 19), con aire de terminal (Hito 20).
/// Fondo casi negro con cuadrícula, acento azul Kali y cian, letra monoespaciada, bordes rectos y
/// brillo de neón; nada de verde. Los contrastes cumplen WCAG AA: texto 14:1, texto secundario
/// 7,7:1, texto tenue 5,4:1, azul sobre el fondo 7:1 y texto de los botones 6,8:1.
abstract final class TemaKali {
  /// Azul Kali, un poco más claro que el del logo para que se lea sobre el fondo oscuro.
  static const azul = Color(0xFF5B9BFF);

  /// Cian: lo que está bien (pagado, ganancia, dentro del presupuesto) y el cursor.
  static const cian = Color(0xFF35C6E8);

  static const fondo = Color(0xFF0A0D12);

  /// Tarjetas y paneles, un punto más claros que el fondo.
  static const panel = Color(0xFF10151E);

  /// Barra superior, menú y barra de registro.
  static const barra = Color(0xFF07090D);

  /// Bordes de tarjetas y campos.
  static const borde = Color(0xFF1F3354);

  /// Texto tenue: rótulos y comandos del prompt.
  static const tenue = Color(0xFF7C8AA5);

  /// Letra de terminal. Cascadia Mono viene con Windows 11 y Consolas con todos los Windows: no
  /// se empaqueta ninguna fuente. Las de respaldo cubren los signos que les falten (㉿, ▓).
  static const fuente = 'Cascadia Mono';
  static const fuentesDeRespaldo = ['Consolas', 'Courier New', 'Malgun Gothic', 'Segoe UI Symbol'];

  static const esquema = ColorScheme(
    brightness: Brightness.dark,
    primary: azul,
    onPrimary: Color(0xFF07111F),
    primaryContainer: Color(0xFF0F2A4A),
    onPrimaryContainer: Color(0xFFC9DEFF),
    secondary: cian,
    onSecondary: Color(0xFF00202A),
    secondaryContainer: Color(0xFF0B3340),
    onSecondaryContainer: Color(0xFFB8ECF8),
    tertiary: Color(0xFFA58BFF),
    onTertiary: Color(0xFF1A0E3D),
    tertiaryContainer: Color(0xFF33276B),
    onTertiaryContainer: Color(0xFFE6DEFF),
    error: Color(0xFFFF6B6B),
    onError: Color(0xFF2B0000),
    errorContainer: Color(0xFF5A1A1C),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: fondo,
    onSurface: Color(0xFFD6DEEB),
    onSurfaceVariant: Color(0xFF9AA6BC),
    surfaceDim: barra,
    surfaceBright: Color(0xFF1F2A3F),
    surfaceContainerLowest: barra,
    surfaceContainerLow: panel,
    surfaceContainer: Color(0xFF121824),
    surfaceContainerHigh: Color(0xFF172033),
    surfaceContainerHighest: Color(0xFF1F2A3F),
    outline: Color(0xFF3A4A68),
    outlineVariant: borde,
    shadow: Colors.black,
    scrim: Colors.black,
    inverseSurface: Color(0xFFD6DEEB),
    onInverseSurface: Color(0xFF10151E),
    inversePrimary: Color(0xFF1F5BC7),
    surfaceTint: azul,
  );

  static final tema = _crear();

  static ThemeData _crear() {
    const esquina = BorderRadius.all(Radius.circular(4));
    const forma = RoundedRectangleBorder(borderRadius: esquina);
    const marco = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(6)),
      side: BorderSide(color: borde),
    );
    // Tamaños de la tipografía de Material con los colores del esquema, en letra de terminal. La
    // monoespaciada es más ancha que la de antes: un poco más pequeña cabe lo mismo.
    final tipografia = Typography.material2021(
      platform: TargetPlatform.windows,
      colorScheme: esquema,
    );
    final texto = tipografia.englishLike
        .merge(tipografia.white)
        .apply(fontFamily: fuente, fontFamilyFallback: fuentesDeRespaldo, fontSizeFactor: 0.92);
    final base = ThemeData(
      colorScheme: esquema,
      brightness: Brightness.dark,
      fontFamily: fuente,
      fontFamilyFallback: fuentesDeRespaldo,
      scaffoldBackgroundColor: fondo,
      canvasColor: const Color(0xFF0D1118),
      textTheme: texto,
    );
    OutlineInputBorder campo(Color color, [double ancho = 1]) => OutlineInputBorder(
      borderRadius: esquina,
      borderSide: BorderSide(color: color, width: ancho),
    );
    return base.copyWith(
      textTheme: texto,
      appBarTheme: AppBarTheme(
        backgroundColor: barra,
        scrolledUnderElevation: 0,
        shape: const Border(bottom: BorderSide(color: Color(0xFF1B2A44))),
        titleTextStyle: texto.titleLarge?.copyWith(
          color: azul,
          fontWeight: FontWeight.w800,
          shadows: [Shadow(color: azul.withValues(alpha: 0.6), blurRadius: 10)],
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: barra,
        indicatorColor: esquema.primaryContainer,
        indicatorShape: forma,
        selectedIconTheme: const IconThemeData(color: cian),
        unselectedIconTheme: const IconThemeData(color: tenue),
        selectedLabelTextStyle: texto.bodyMedium?.copyWith(
          color: const Color(0xFF9CC2FF),
          shadows: [Shadow(color: azul.withValues(alpha: 0.6), blurRadius: 8)],
        ),
        unselectedLabelTextStyle: texto.bodyMedium?.copyWith(color: const Color(0xFF8793A8)),
      ),
      cardTheme: const CardThemeData(color: panel, elevation: 0, shape: marco),
      dialogTheme: const DialogThemeData(backgroundColor: Color(0xFF0D1118), shape: marco),
      popupMenuTheme: const PopupMenuThemeData(color: Color(0xFF0D1118), shape: marco),
      dividerTheme: const DividerThemeData(color: Color(0xFF1B2A44)),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: forma,
          textStyle: texto.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: forma,
          foregroundColor: cian,
          side: const BorderSide(color: cian),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(shape: forma)),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(shape: forma),
      ),
      inputDecorationTheme: InputDecorationTheme(
        enabledBorder: campo(const Color(0xFF2B3A55)),
        focusedBorder: campo(cian, 1.5),
        errorBorder: campo(esquema.error),
        focusedErrorBorder: campo(esquema.error, 1.5),
        disabledBorder: campo(const Color(0xFF1B2A44)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: esquema.primaryContainer,
        contentTextStyle: texto.bodyMedium?.copyWith(color: esquema.onPrimaryContainer),
        actionTextColor: cian,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: const Color(0xFF0D1118),
          borderRadius: esquina,
          border: Border.all(color: cian.withValues(alpha: 0.6)),
        ),
        textStyle: texto.bodySmall?.copyWith(color: esquema.onSurface),
      ),
      listTileTheme: const ListTileThemeData(iconColor: tenue),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: cian),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: cian,
        selectionColor: azul.withValues(alpha: 0.35),
      ),
      scrollbarTheme: const ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(Color(0xFF2B3A55)),
      ),
      chipTheme: const ChipThemeData(shape: forma),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: texto.labelLarge?.copyWith(color: tenue),
        dividerThickness: 1,
      ),
      datePickerTheme: const DatePickerThemeData(backgroundColor: Color(0xFF0D1118), shape: marco),
    );
  }
}
