import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../studio_theme.dart';
import '../widgets/studio_ui.dart';

/// GoRouter.errorBuilder is the Router API equivalent of onUnknownRoute.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
          body: Stack(children: [
        const Positioned.fill(child: AmbientBackground()),
        Center(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 610),
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(26),
                        child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                            child: GlassCard(
                                child: Padding(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Eyebrow('Lost in the pixels'),
                                          const SizedBox(height: 18),
                                          const Text('404',
                                              style: TextStyle(
                                                  fontSize: 104,
                                                  letterSpacing: -6,
                                                  fontWeight: FontWeight.w900,
                                                  color: StudioPalette.aqua)),
                                          const SizedBox(height: 12),
                                          Text('This page wandered off.',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium,
                                              textAlign: TextAlign.center),
                                          const SizedBox(height: 13),
                                          const Text(
                                              'There is nothing at this address, but there is plenty more to explore.',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                  color: StudioPalette.muted,
                                                  height: 1.65)),
                                          const SizedBox(height: 28),
                                          StudioButton(
                                              label: 'Back to homepage',
                                              icon: Icons.home_outlined,
                                              onTap: () => context.go('/')),
                                        ]))))))))
      ]));
}
