import 'package:flutter/material.dart';
import '../studio_theme.dart';

class StudioBreakpoints {
  static bool mobile(double width) => width < 600;
  static bool tablet(double width) => width >= 600 && width < 1024;
  static double gutter(double width) =>
      mobile(width) ? 20 : (tablet(width) ? 36 : 56);
}

class PageFrame extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  const PageFrame({super.key, required this.child, this.padding});
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Center(
        child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1320),
      child: Padding(
          padding: padding ??
              EdgeInsets.symmetric(horizontal: StudioBreakpoints.gutter(width)),
          child: child),
    ));
  }
}

class Eyebrow extends StatelessWidget {
  final String text;
  const Eyebrow(this.text, {super.key});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
                color: StudioPalette.aqua, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Flexible(
            child: Text(text.toUpperCase(),
                style: const TextStyle(
                    color: StudioPalette.aqua,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0))),
      ]);
}

class SectionIntro extends StatelessWidget {
  final String eyebrow, title, subtitle;
  const SectionIntro(
      {super.key,
      required this.eyebrow,
      required this.title,
      this.subtitle = ''});
  @override
  Widget build(BuildContext context) {
    final mobile = StudioBreakpoints.mobile(MediaQuery.sizeOf(context).width);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Eyebrow(eyebrow),
      const SizedBox(height: 15),
      Text(title,
          style: Theme.of(context)
              .textTheme
              .displayMedium
              ?.copyWith(fontSize: mobile ? 37 : 48)),
      if (subtitle.isNotEmpty) ...[
        const SizedBox(height: 15),
        ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child:
                Text(subtitle, style: Theme.of(context).textTheme.bodyLarge)),
      ],
    ]);
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final VoidCallback? onTap;
  const GlassCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(26),
      this.tint,
      this.onTap});
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [tint ?? const Color(0xEE182039), StudioPalette.panel]),
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: StudioPalette.line.withValues(alpha: .75)),
        ),
        child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(23),
              child: Padding(padding: padding, child: child),
            )),
      );
}

class StudioButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool primary;
  const StudioButton(
      {super.key,
      required this.label,
      required this.onTap,
      this.icon = Icons.arrow_outward_rounded,
      this.primary = true});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
            color: primary ? StudioPalette.aqua : StudioPalette.raised,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(label,
                        style: TextStyle(
                            color:
                                primary ? StudioPalette.bg : StudioPalette.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(width: 13),
                    Icon(icon,
                        size: 17,
                        color: primary ? StudioPalette.bg : StudioPalette.text),
                  ])),
            )),
      );
}

class TagChip extends StatelessWidget {
  final String text;
  const TagChip(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xFF1E2940),
          border: Border.all(color: StudioPalette.line.withValues(alpha: .75)),
          borderRadius: BorderRadius.circular(100)),
      child: Text(text,
          style: const TextStyle(
              fontSize: 11,
              color: StudioPalette.muted,
              fontWeight: FontWeight.w600)));
}

class AmbientBackground extends StatelessWidget {
  const AmbientBackground({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
          child: Stack(children: [
        Positioned(
            top: -230,
            right: -160,
            child: Container(
                width: 670,
                height: 670,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      StudioPalette.violet.withValues(alpha: .16),
                      Colors.transparent
                    ])))),
        Positioned(
            top: 300,
            left: -230,
            child: Container(
                width: 600,
                height: 600,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      StudioPalette.aqua.withValues(alpha: .07),
                      Colors.transparent
                    ])))),
      ]));
}
