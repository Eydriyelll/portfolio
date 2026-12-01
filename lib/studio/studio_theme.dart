import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class StudioPalette {
  static const bg = Color(0xFF080B16);
  static const panel = Color(0xFF11182A);
  static const raised = Color(0xFF192137);
  static const line = Color(0xFF364158);
  static const text = Color(0xFFF5F7FF);
  static const muted = Color(0xFFC1CCE0);
  static const quiet = Color(0xFFABB9D1);
  static const aqua = Color(0xFF8FF7DF);
  static const violet = Color(0xFFB7A8FF);
  static const gold = Color(0xFFFFD5A7);
}

class StudioTheme {
  static ThemeData get dark {
    final base = GoogleFonts.spaceGroteskTextTheme(ThemeData.dark().textTheme);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: StudioPalette.bg,
      colorScheme: const ColorScheme.dark(
        primary: StudioPalette.aqua,
        onPrimary: StudioPalette.bg,
        surface: StudioPalette.panel,
        onSurface: StudioPalette.text,
        secondary: StudioPalette.violet,
        outline: StudioPalette.line,
      ),
      textTheme: base
          .apply(
              bodyColor: StudioPalette.text, displayColor: StudioPalette.text)
          .copyWith(
            displayLarge: GoogleFonts.spaceGrotesk(
                fontSize: 68,
                fontWeight: FontWeight.w700,
                height: 1.04,
                letterSpacing: -3.1,
                color: StudioPalette.text),
            displayMedium: GoogleFonts.spaceGrotesk(
                fontSize: 46,
                fontWeight: FontWeight.w700,
                height: 1.09,
                letterSpacing: -2.0,
                color: StudioPalette.text),
            headlineMedium: GoogleFonts.spaceGrotesk(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.8,
                color: StudioPalette.text),
            bodyLarge: GoogleFonts.spaceGrotesk(
                fontSize: 16, height: 1.65, color: StudioPalette.muted),
            bodyMedium: GoogleFonts.spaceGrotesk(
                fontSize: 14, height: 1.6, color: StudioPalette.muted),
          ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: StudioPalette.bg,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        hintStyle: const TextStyle(color: StudioPalette.quiet),
        enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: StudioPalette.line),
            borderRadius: BorderRadius.circular(14)),
        focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: StudioPalette.aqua, width: 1.6),
            borderRadius: BorderRadius.circular(14)),
        errorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFFF9B9B)),
            borderRadius: BorderRadius.circular(14)),
        focusedErrorBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFFFF9B9B)),
            borderRadius: BorderRadius.circular(14)),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: StudioPalette.aqua,
        selectionColor: Color(0x667EE4D1),
      ),
    );
  }
}
