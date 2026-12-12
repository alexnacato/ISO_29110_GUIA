import 'package:flutter/material.dart';

/// Identidad visual "Savia": orgánica, aireada y luminosa.
///
/// Lienzo verde muy claro, superficies blancas redondeadas con sombra suave,
/// acento verde bosque y destellos ámbar. La jerarquía evita las reglas negras
/// y las etiquetas monoespaciadas en mayúsculas para alejarse del estilo de
/// archivo técnico.
abstract final class AppTheme {
  // Tinta y superficies
  static const ink = Color(0xFF16241D);
  static const body = Color(0xFF4A5A51);
  static const muted = Color(0xFF84968C);
  static const paper = Color(0xFFF2F6F1);
  static const surface = Color(0xFFFFFFFF);
  static const raised = Color(0xFFEDF3EE);
  static const line = Color(0xFF1F3A2E);
  static const hairline = Color(0xFFE2EAE3);
  static const shadow = Color(0x140E2A1E);

  // Acento de marca
  static const green = Color(0xFF17624A);
  static const greenDark = Color(0xFF0E4A37);
  static const greenSoft = Color(0xFFE4F1EA);
  static const gold = Color(0xFFF0A93A);
  static const goldSoft = Color(0xFFFBEDD6);
  static const coral = Color(0xFFD9583B);
  static const coralSoft = Color(0xFFFBE6DF);

  // Estados
  static const ok = Color(0xFF1C7A4D);
  static const warn = Color(0xFFB26A12);
  static const danger = Color(0xFFC0462D);

  // Alias conservados para compatibilidad con pantallas existentes.
  static const navy = greenDark;
  static const teal = green;
  static const canvas = paper;
  static const border = hairline;

  // Geometría compartida.
  static const radiusCard = 20.0;
  static const radiusControl = 14.0;

  static List<BoxShadow> get softShadow => const [
    BoxShadow(color: Color(0x0F0E2A1E), blurRadius: 24, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x080E2A1E), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: green).copyWith(
      primary: green,
      onPrimary: Colors.white,
      secondary: gold,
      onSecondary: ink,
      surface: surface,
      onSurface: ink,
      outline: hairline,
      error: danger,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      fontFamily: 'NotoSans',
      splashFactory: InkSparkle.splashFactory,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.w800,
          height: 1.04,
          letterSpacing: -1.2,
          color: ink,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          height: 1.1,
          letterSpacing: -0.8,
          color: ink,
        ),
        headlineSmall: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.18,
          letterSpacing: -0.4,
          color: ink,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
          letterSpacing: -0.2,
          color: ink,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          height: 1.35,
          letterSpacing: 0,
          color: ink,
        ),
        bodyLarge: TextStyle(fontSize: 14.5, height: 1.6, color: body),
        bodyMedium: TextStyle(fontSize: 13.5, height: 1.55, color: body),
        bodySmall: TextStyle(fontSize: 12, height: 1.5, color: muted),
        labelLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
      ).apply(bodyColor: body, displayColor: ink),
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 68,
        titleSpacing: 20,
        titleTextStyle: TextStyle(
          color: ink,
          fontFamily: 'NotoSans',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        iconTheme: IconThemeData(color: ink, size: 20),
        actionsIconTheme: IconThemeData(color: ink, size: 20),
      ),
      dividerTheme: const DividerThemeData(
        color: hairline,
        space: 1,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: green,
        linearTrackColor: raised,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: raised,
        isDense: true,
        hintStyle: const TextStyle(color: muted, fontSize: 13),
        labelStyle: const TextStyle(color: muted, fontSize: 13),
        floatingLabelStyle: const TextStyle(
          color: green,
          fontWeight: FontWeight.w600,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: green, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: greenDark,
          backgroundColor: Colors.transparent,
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          side: const BorderSide(color: hairline, width: 1.4),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: green,
          textStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: ink,
          shape: const CircleBorder(),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: greenSoft,
        surfaceTintColor: Colors.transparent,
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(
          color: greenDark,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.1,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: greenDark,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: ink,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 11.5),
      ),
    );
  }
}
