import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'portfolio_layout.dart';

/// Shared page wrapper; avoids animating an entire scrollable surface.
class AnimatedPageWrapper extends StatelessWidget {
  final Widget child;
  const AnimatedPageWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// Section heading with the original typography and divider.
class SectionHeading extends StatelessWidget {
  final String label;
  final String title;
  final String? subtitle;
  final int delay;

  const SectionHeading({
    super.key,
    required this.label,
    required this.title,
    this.subtitle,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label with divider
        Row(children: [
          Text(label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.accent,
                letterSpacing: 3,
              )),
          const SizedBox(width: 12),
          const Expanded(
            child: Divider(color: AppTheme.border, height: 1),
          ),
        ]),
        const SizedBox(height: 16),
        PortfolioTitleReveal(
          child: Text(title,
              style: TextStyle(
                fontSize: PortfolioLayout.headingSize(context),
                fontWeight: FontWeight.w700,
                color: AppTheme.white,
                letterSpacing: -1.5,
                height: 1.12,
              )),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Text(subtitle!,
              style: const TextStyle(
                fontSize: 15,
                color: AppTheme.grey,
                height: 1.7,
              )),
        ],
      ],
    );
  }
}

/// Hover card with smooth lift effect
class HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double elevation;

  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(24),
    this.elevation = 8,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: PortfolioLayout.motion(context),
          curve: Curves.easeOutCubic,
          padding: widget.padding,
          transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.card : AppTheme.surface,
            border: Border.all(
              color: _hovered ? AppTheme.greyDark : AppTheme.border,
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: widget.elevation,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Animated counter number
class AnimatedCounter extends StatelessWidget {
  final int value;
  final String suffix;
  final TextStyle? style;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.suffix = '',
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text(
        '$v$suffix',
        style: style ??
            const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: AppTheme.white,
            ),
      ),
    );
  }
}

/// List item wrapper retained without staggered animation.
class StaggeredItem extends StatelessWidget {
  final Widget child;
  final int index;
  final int baseDelayMs;

  const StaggeredItem({
    super.key,
    required this.child,
    required this.index,
    this.baseDelayMs = 80,
  });

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// Layout-shaped loading placeholder; respects reduced-motion preferences.
class PageSkeleton extends StatelessWidget {
  final bool compact;
  const PageSkeleton({super.key, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final reduce = media.disableAnimations || media.size.width < 1024;
    Widget bar(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppTheme.border)));
    final content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          bar(100, 12),
          const SizedBox(height: 16),
          bar(compact ? 150 : 320, 32),
          const SizedBox(height: 14),
          bar(210, 14),
          const SizedBox(height: 28),
          bar(double.infinity, compact ? 88 : 108),
          const SizedBox(height: 12),
          if (!compact) bar(double.infinity, 108),
        ]);
    return Semantics(
        label: 'Loading content',
        liveRegion: true,
        child: Padding(
          padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : PortfolioLayout.margin(context),
              vertical: 16),
          child: reduce
              ? content
              : content
                  .animate(onPlay: (c) => c.repeat())
                  .shimmer(duration: 1800.ms, color: Colors.white12),
        ));
  }
}

class ContentState extends StatelessWidget {
  final bool error;
  const ContentState({super.key, this.error = false});
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(14)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(error ? Icons.cloud_off_outlined : Icons.inbox_outlined,
            color: AppTheme.accent, size: 28),
        const SizedBox(height: 12),
        Text(error ? 'Unable to load content' : 'Nothing published yet',
            style: const TextStyle(
                color: AppTheme.white, fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        Text(
            error
                ? 'Check your connection or try again later.'
                : 'New entries will appear here.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.grey)),
      ]));
}
