import 'package:flutter/material.dart';

/// A pre-rendered graphite texture instead of thousands of painted particles.
/// The fixed background is separated from the scrollable content's paint work.
class Graphite extends StatelessWidget {
  final Widget child;
  final bool light;
  const Graphite({super.key, required this.child, this.light = false});

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: ColoredBox(
              color: light ? Colors.white : Colors.black,
              child: Image.asset(
                'assets/images/graphite.webp',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.low,
                color: light ? Colors.white : null,
                colorBlendMode: light ? BlendMode.difference : null,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const SizedBox.expand(),
              ),
            ),
          ),
          child,
        ],
      );
}
