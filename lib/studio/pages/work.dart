import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/portfolio_data.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/project_tile.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class StudioWork extends StatelessWidget {
  final ConsentService consent;
  const StudioWork({super.key, required this.consent});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
          child: PageFrame(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            const SizedBox(height: 74),
            const SectionIntro(
                eyebrow: '01 / Work',
                title: 'Built with purpose.\nMade to be used.',
                subtitle:
                    'A mix of real client software, web products, and experiments. Each one is a chance to make technology feel more useful.'),
            const SizedBox(height: 48),
            LayoutBuilder(builder: (context, box) {
              final width = box.maxWidth;
              final cols = width < 690 ? 1 : 2;
              final tile = (width - (cols - 1) * 18) / cols;
              return Wrap(spacing: 18, runSpacing: 18, children: [
                for (final item in studioProjects)
                  SizedBox(width: tile, child: ProjectTile(project: item)),
              ]);
            }),
            const SizedBox(height: 55),
            GlassCard(
                child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 28,
                    runSpacing: 20,
                    children: [
                  SizedBox(
                      width: 430,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Eyebrow('Have something in mind?'),
                            const SizedBox(height: 12),
                            Text('Your next project could be here.',
                                style:
                                    Theme.of(context).textTheme.headlineMedium),
                            const SizedBox(height: 10),
                            const Text(
                                'Tell me what you need. I’ll help you figure out the right first version.',
                                style: TextStyle(
                                    color: StudioPalette.muted, height: 1.6)),
                          ])),
                  StudioButton(
                      label: 'Discuss a project',
                      onTap: () => context.go('/contact')),
                ])),
            StudioFooter(consent: consent),
          ])));
}
