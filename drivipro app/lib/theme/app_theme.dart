import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema de Diseño Visual de DriviPro.
/// Conserva los colores oficiales (#00D2FF cian eléctrico y #0066FF azul)
/// sobre una interfaz clara moderna con tarjetas oscuras (#0F172A) para módulos destacados,
/// manteniendo además los tokens oscuros previos para pantallas heredadas.
class DriviProTheme {
  DriviProTheme._();

  // Paleta de marca oficial
  static const Color electricCyan = Color(0xFF00D2FF);
  static const Color brandBlue = Color(0xFF0066FF);
  static const Color deepCyanText = Color(0xFF0077CC);

  // Semáforo de Rentabilidad
  static const Color profitGreen = Color(0xFF00E676);
  static const Color profitGreenDark = Color(0xFF16A34A);
  static const Color profitGreenSoft = Color(0xFFDCFCE7);
  static const Color warningAmber = Color(0xFFFFB300);
  static const Color alertRed = Color(0xFFFF3D57);

  // Tokens Modo Claro (Nuevo diseño visual Fase 2A)
  static const Color lightBg = Color(0xFFF4F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSoft = Color(0xFFEEF4FB);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color cyanSoftBg = Color(0xFFE6F8FF);
  static const Color darkFeatureCard = Color(0xFF0F172A);
  static const Color darkFeatureCardBorder = Color(0xFF1E293B);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Tokens Modo Oscuro heredados (retrocompatibilidad con Login/Splash/Rules/Settings)
  static const Color deepAsphalt = Color(0xFF0B0E14);
  static const Color carbonCard = Color(0xFF151B26);
  static const Color subtleBorder = Color(0xFF263042);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [electricCyan, brandBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkFeatureGradient = LinearGradient(
    colors: [Color(0xFF0B1220), Color(0xFF162238)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> get softCardShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static ThemeData get lightTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBg,
      colorScheme: const ColorScheme.light(
        primary: brandBlue,
        secondary: electricCyan,
        surface: lightSurface,
        error: alertRed,
        onPrimary: Colors.white,
        onSurface: lightTextPrimary,
      ),
      textTheme: baseText.copyWith(
        headlineMedium: baseText.headlineMedium?.copyWith(
          color: lightTextPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          color: lightTextPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          color: lightTextPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: lightTextSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lightBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: lightTextPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: lightTextPrimary,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: brandBlue,
        inactiveTrackColor: lightBorder,
        thumbColor: electricCyan,
        overlayColor: electricCyan.withValues(alpha: 0.18),
        trackHeight: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        labelStyle: const TextStyle(color: lightTextSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: brandBlue, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final baseText = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deepAsphalt,
      colorScheme: const ColorScheme.dark(
        primary: electricCyan,
        secondary: brandBlue,
        surface: carbonCard,
        error: alertRed,
        onPrimary: deepAsphalt,
        onSurface: textPrimary,
      ),
      textTheme: baseText.copyWith(
        headlineMedium: baseText.headlineMedium?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseText.titleMedium?.copyWith(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: textSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: carbonCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: subtleBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: deepAsphalt,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: electricCyan,
        inactiveTrackColor: subtleBorder,
        thumbColor: electricCyan,
        overlayColor: electricCyan.withValues(alpha: 0.18),
        trackHeight: 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: deepAsphalt,
        labelStyle: const TextStyle(color: textSecondary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: subtleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: subtleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: electricCyan, width: 1.5),
        ),
      ),
    );
  }
}
