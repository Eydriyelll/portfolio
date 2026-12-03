import 'package:adriel_portfolio/theme/portfolio_ux.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Theme preserves its brand and adds accessible input defaults', () {
    final base = ThemeData.dark().copyWith(
      colorScheme: const ColorScheme.dark(primary: Color(0xFFFE5101)),
    );
    final theme = PortfolioUx.refineTheme(base);
    expect(theme.colorScheme.primary, base.colorScheme.primary);
    expect(theme.textTheme.bodyMedium?.fontSize, 16);
    expect(theme.inputDecorationTheme.constraints?.minHeight, 48);
    final border = theme.inputDecorationTheme.focusedBorder!;
    expect(border.borderSide.width, 2);
    expect(border.borderSide.color, base.colorScheme.primary);
  });
  test('Button interaction states are visible and disabled is neutral', () {
    final theme = PortfolioUx.refineTheme(ThemeData.dark());
    final style = theme.filledButtonTheme.style!;
    expect(style.minimumSize?.resolve({}), const Size(48, 48));
    final overlay = style.overlayColor!;
    expect(overlay.resolve({WidgetState.disabled}), Colors.transparent);
    expect(overlay.resolve({WidgetState.hovered}), isNot(Colors.transparent));
    expect(overlay.resolve({WidgetState.pressed}), isNot(Colors.transparent));
    expect(style.side?.resolve({WidgetState.focused})?.width, 2);
  });
  test('Destructive action has a dedicated color', () {
    final style = PortfolioUx.destructiveStyle();
    expect(style.backgroundColor?.resolve({}), PortfolioUx.destructive);
    expect(style.foregroundColor?.resolve({}), Colors.white);
  });
}
