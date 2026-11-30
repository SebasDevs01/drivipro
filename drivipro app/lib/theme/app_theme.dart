import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema de Diseño de Modo Oscuro de Alto Contraste de DriviPro.
/// Optimizado para conducción nocturna y lectura rápida bajo el sol.
class DriviProTheme {
  DriviProTheme._();

  // Paleta oficial
  static const Color deepAsphalt = Color(0xFF0B0E14);
  static const Color carbonCard = Color(0xFF151B26);
  static const Color subtleBorder = Color(0xFF263042);

  static const Color electricCyan = Color(0xFF00D2FF);
  static const Color brandBlue = Color(0xFF0066FF);

  // Semáforo de Rentabilidad
  static const Color profitGreen = Color(0xFF00E676);
  static const Color warningAmber = Color(0xFFFFB300);
  static const Color alertRed = Color(0xFFFF3D57);

  // Tipografía
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF94A3B8);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [electricCyan, brandBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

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
