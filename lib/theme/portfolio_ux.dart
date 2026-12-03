import 'package:flutter/material.dart';

/// Small, shared UI tokens. No network requests or animation controllers.
abstract final class PortfolioUx {
  static const fieldBorder = Color(0xFF777777);
  static const error = Color(0xFFFF8A8A);
  static const success = Color(0xFF86EFAC);
  static const warning = Color(0xFFFBBF24);
  static const information = Color(0xFF93C5FD);
  static const destructive = Color(0xFFB4232C);
  static const tight = 8.0;
  static const fieldGap = 24.0;
  static const section = 32.0;

  static OutlineInputBorder outline(Color color, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  static ButtonStyle destructiveStyle() => FilledButton.styleFrom(
        backgroundColor: destructive,
        foregroundColor: Colors.white,
      );

  static ThemeData refineTheme(ThemeData base) {
    final accent = base.colorScheme.primary;
    final fg = base.colorScheme.onSurface;
    final text = base.textTheme;
    ButtonStyle interactive(ButtonStyle? style, {bool filled = false}) {
      return (style ?? const ButtonStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
        animationDuration: const Duration(milliseconds: 160),
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return Colors.transparent;
          }
          final ink = filled ? base.colorScheme.onPrimary : accent;
          if (states.contains(WidgetState.pressed)) {
            return ink.withValues(alpha: .16);
          }
          if (states.contains(WidgetState.focused)) {
            return ink.withValues(alpha: .14);
          }
          if (states.contains(WidgetState.hovered)) {
            return ink.withValues(alpha: .08);
          }
          return Colors.transparent;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return BorderSide(color: filled ? fg : accent, width: 2);
          }
          return style?.side?.resolve(states);
        }),
      );
    }

    return base.copyWith(
      textTheme: text.copyWith(
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 16, height: 1.5),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 16, height: 1.5),
        bodySmall: text.bodySmall?.copyWith(fontSize: 12, height: 1.5),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        constraints: const BoxConstraints(minHeight: 48),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelStyle: TextStyle(color: fg, fontSize: 14),
        floatingLabelStyle: TextStyle(color: fg, fontSize: 14),
        border: outline(fieldBorder),
        enabledBorder: outline(fieldBorder),
        focusedBorder: outline(accent, width: 2),
        errorBorder: outline(error),
        focusedErrorBorder: outline(error, width: 2),
        disabledBorder: outline(const Color(0xFF505050)),
        errorStyle: const TextStyle(color: error, fontSize: 12),
        errorMaxLines: 3,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: interactive(base.filledButtonTheme.style, filled: true),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: interactive(base.elevatedButtonTheme.style, filled: true),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: interactive(base.outlinedButtonTheme.style),
      ),
      textButtonTheme: TextButtonThemeData(
        style: interactive(base.textButtonTheme.style),
      ),
      snackBarTheme: base.snackBarTheme.copyWith(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: text.bodyMedium?.copyWith(color: fg, fontSize: 14),
      ),
    );
  }
}
