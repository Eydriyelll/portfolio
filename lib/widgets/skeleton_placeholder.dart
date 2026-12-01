import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Lightweight shimmer matching existing monochrome gallery cards.
class SkeletonPlaceholder extends StatefulWidget {
  final double height;
  final double? width;
  final BorderRadiusGeometry? radius;
  const SkeletonPlaceholder(
      {super.key, this.height = 200, this.width, this.radius});

  @override
  State<SkeletonPlaceholder> createState() => _SkeletonPlaceholderState();
}

class _SkeletonPlaceholderState extends State<SkeletonPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1450))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final x = _controller.value;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: widget.radius ?? BorderRadius.circular(3),
              gradient: LinearGradient(
                begin: Alignment(-2 + x * 4, -0.2),
                end: Alignment(-1 + x * 4, 0.2),
                colors: const [
                  AppTheme.surface,
                  AppTheme.card,
                  AppTheme.surface
                ],
                stops: const [0, .5, 1],
              ),
            ),
          );
        },
      );
}

class GallerySkeleton extends StatelessWidget {
  const GallerySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width < 600 ? 2 : (width < 1024 ? 3 : 4);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: width < 768 ? 28 : 80),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cols * 2,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: .8,
        ),
        itemBuilder: (context, i) => Semantics(
          label: 'Photo loading',
          image: true,
          child: const SkeletonPlaceholder(height: 250),
        ),
      ),
    );
  }
}
