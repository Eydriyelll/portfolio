import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'portfolio_ux.dart';

class AppTheme {
  static const Color black = Color(0xFF000000);
  static const Color surface = Color(0xFF101010);
  static const Color card = Color(0xFF191919);
  static const Color border = Color(0xFF303030);
  static const Color white = Color(0xFFFFFFFF);
  static const Color grey = Color(0xFFA0A0A0);
  static const Color greyDark = Color(0xFF949494);
  static const Color accent = Color(0xFFFE5101);

  static ThemeData get dark => PortfolioUx.refineTheme(_baseDark);

  static ThemeData get _baseDark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      colorScheme: const ColorScheme.dark(
        surface: surface,
        primary: accent,
        onPrimary: black,
        secondary: grey,
        onSurface: white,
      ),
      textTheme: GoogleFonts.spaceGroteskTextTheme(
        ThemeData.dark().textTheme.copyWith(
              displayLarge: const TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.w700,
                  color: white,
                  letterSpacing: -3,
                  height: 1.02),
              displayMedium: const TextStyle(
                  fontSize: 52,
                  fontWeight: FontWeight.w700,
                  color: white,
                  letterSpacing: -1.8,
                  height: 1.12),
              displaySmall: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                  color: white,
                  letterSpacing: -1,
                  height: 1.15),
              headlineMedium: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: white,
                  letterSpacing: -.5,
                  height: 1.2),
              titleLarge: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: white,
                  height: 1.25),
              titleMedium: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: white,
                  height: 1.3),
              bodyLarge:
                  const TextStyle(fontSize: 16, color: grey, height: 1.65),
              bodyMedium:
                  const TextStyle(fontSize: 15, color: grey, height: 1.55),
              bodySmall:
                  const TextStyle(fontSize: 12, color: grey, height: 1.45),
              labelLarge: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: grey,
                  letterSpacing: .3),
            ),
      ),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      focusColor: accent.withValues(alpha: .25),
      textSelectionTheme: const TextSelectionThemeData(
          cursorColor: accent, selectionHandleColor: accent),
      snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: card,
          contentTextStyle: TextStyle(color: white)),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: black,
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)))),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: accent))),
      dividerColor: border,
      cardColor: card,
    );
  }
}
