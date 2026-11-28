import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'sky_palette.dart';

/// Night Sky (dark) and Day Sky (light) themes.
class AppTheme {
  AppTheme._();

  static ThemeData get nightSkyTheme =>
      _build(SkyPalette.night, Brightness.dark);

  static ThemeData get daySkyTheme => _build(SkyPalette.day, Brightness.light);

  static ThemeData _build(SkyPalette p, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: p.accent,
        onPrimary: p.onAccent,
        secondary: p.accent,
        onSecondary: p.onAccent,
        error: p.expense,
        onError: Colors.white,
        surface: p.surface,
        onSurface: p.textPrimary,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.poppins().fontFamily,
        bodyColor: p.textPrimary,
        displayColor: p.textPrimary,
      ),
      cardColor: p.surface,
      dividerColor: p.border,
      iconTheme: IconThemeData(color: p.textPrimary),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: p.textPrimary,
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: p.surface,
        elevation: 0,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.surface,
        contentTextStyle: TextStyle(color: p.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: p.border),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[p],
    );
  }
}
