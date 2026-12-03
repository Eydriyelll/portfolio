import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Real, clipped backdrop blur. The shell paints scrollable content first.
class NavigationGlass extends StatelessWidget {
  const NavigationGlass(
      {super.key,
      required this.child,
      this.padding = EdgeInsets.zero,
      this.radius = 0,
      this.liveBlur = true});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool liveBlur;
  static const bool blurEnabled =
      bool.fromEnvironment('PORTFOLIO_NAV_BLUR', defaultValue: true);
  static const double blurSigma = 12;
  static const double surfaceOpacity = 0.55;
  static const Color edgeColor = Color.fromRGBO(255, 255, 255, 0.12);
  static final double _tint = (double.tryParse(const String.fromEnvironment(
              'PORTFOLIO_NAV_TINT',
              defaultValue: '0.55')) ??
          surfaceOpacity)
      .clamp(0.25, 0.85)
      .toDouble();
  static final ui.ImageFilter _filter =
      ui.ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma);

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius);
    final frosted = liveBlur && blurEnabled;
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius == 0 ? null : corners,
        // No solid Material or dark gradient between the page and the filter.
        color: Colors.black.withValues(alpha: frosted ? _tint : 0.88),
        border: radius == 0
            ? const Border(bottom: BorderSide(color: edgeColor))
            : Border.all(color: edgeColor),
      ),
      child: Material(
          type: MaterialType.transparency,
          child: Padding(padding: padding, child: child)),
    );
    final painted =
        frosted ? BackdropFilter(filter: _filter, child: surface) : surface;
    return radius == 0
        ? ClipRect(child: painted)
        : ClipRRect(borderRadius: corners, child: painted);
  }
}
