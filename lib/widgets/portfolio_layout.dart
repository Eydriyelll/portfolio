import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Shared public-page design tokens; values are in logical pixels.
abstract final class PortfolioLayout {
  static const double tabletBreakpoint = 600;
  static const double desktopBreakpoint = 1024;
  static const double maxContentWidth = 1200;

  static int columnsForWidth(double width) =>
      width < tabletBreakpoint ? 4 : (width < desktopBreakpoint ? 8 : 12);

  static double marginForWidth(double width) {
    if (width < tabletBreakpoint) return 16;
    if (width < desktopBreakpoint) return 32;
    return math.max(32.0, (width - maxContentWidth) / 2);
  }

  static double gutterForWidth(double width) =>
      width < tabletBreakpoint ? 16 : 24;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;
  static double margin(BuildContext context) => marginForWidth(width(context));
  static double gutter(BuildContext context) => gutterForWidth(width(context));

  /// A card occupies whole columns, not one card per grid column.
  static int cards(
    BuildContext context, {
    required int phoneSpan,
    required int tabletSpan,
    required int desktopSpan,
  }) {
    final columns = columnsForWidth(width(context));
    final span =
        columns == 4 ? phoneSpan : (columns == 8 ? tabletSpan : desktopSpan);
    assert(span > 0 && columns % span == 0);
    return columns ~/ span;
  }

  static double heroSize(BuildContext context) {
    final w = width(context);
    if (w < tabletBreakpoint) return (w * .125).clamp(40.0, 56.0).toDouble();
    return w < desktopBreakpoint ? 64 : 80;
  }

  static double headingSize(BuildContext context) {
    final w = width(context);
    if (w < tabletBreakpoint) return (w * .09).clamp(30.0, 40.0).toDouble();
    return w < desktopBreakpoint ? 44 : 52;
  }

  static double sectionSize(BuildContext context) =>
      width(context) < tabletBreakpoint
          ? 26
          : (width(context) < desktopBreakpoint ? 32 : 36);

  static Duration motion(BuildContext context, [int milliseconds = 180]) =>
      MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Duration(milliseconds: milliseconds);
}

/// One small title-only translation. No full-page fade, blur or repeating ticker.
class PortfolioTitleReveal extends StatelessWidget {
  final Widget child;
  const PortfolioTitleReveal({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 4, end: 0),
      duration: PortfolioLayout.motion(context, 200),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, offset, title) => Transform.translate(
        offset: Offset(0, offset),
        child: title,
      ),
    );
  }
}
