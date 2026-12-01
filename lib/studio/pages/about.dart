import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class StudioAbout extends StatelessWidget {
  final ConsentService consent;
  const StudioAbout({super.key, required this.consent});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
          child: PageFrame(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            const SizedBox(height: 74),
            const SectionIntro(
                eyebrow: '04 / Behind the work',
                title: 'A curious mind.\nA creative eye.',
                subtitle:
                    'A student developer and photographer who enjoys making useful things and telling meaningful stories.'),
            const SizedBox(height: 38),
            LayoutBuilder(builder: (context, box) {
              final compact = box.maxWidth < 780;
              final image = Container(
                  height: compact ? 330 : 470,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: StudioPalette.line)),
                  child: Image.asset('assets/images/profile.jpg',
                      fit: BoxFit.cover,
                      semanticLabel: 'Portrait of Adriel Araos'));
              final story = GlassCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Eyebrow('A little about me'),
                    const SizedBox(height: 20),
                    Text('Hi, I’m Adriel.',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 17),
                    const Text(
                        'I study Information Technology at Mapúa Malayan Colleges Laguna and work on projects where software design, practical problem-solving, and real-world workflows meet.',
                        style: TextStyle(
                            color: StudioPalette.muted,
                            height: 1.75,
                            fontSize: 14)),
                    const SizedBox(height: 17),
                    const Text(
                        'I’ve worked with Flutter, C# / .NET, Firebase, and web deployment workflows. Beyond coding, photography gives me another way to observe details, connect with people, and document life as it happens.',
                        style: TextStyle(
                            color: StudioPalette.muted,
                            height: 1.75,
                            fontSize: 14)),
                    const SizedBox(height: 20),
                    const Wrap(spacing: 8, runSpacing: 8, children: [
                      TagChip('IT student'),
                      TagChip('Software development'),
                      TagChip('Photography'),
                      TagChip('Laguna, PH'),
                    ]),
                  ]));
              if (compact) {
                return Column(
                    children: [image, const SizedBox(height: 18), story]);
              }
              return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: image),
                    const SizedBox(width: 18),
                    Expanded(flex: 6, child: story),
                  ]);
            }),
            const SizedBox(height: 70),
            const SectionIntro(
                eyebrow: 'Values', title: 'Things I care about.'),
            const SizedBox(height: 23),
            LayoutBuilder(builder: (context, box) {
              final count = box.maxWidth < 690 ? 1 : 3;
              final tile = (box.maxWidth - (count - 1) * 15) / count;
              const items = [
                (
                  Icons.handyman_outlined,
                  'Useful by design',
                  'The best solution is one people can actually use.'
                ),
                (
                  Icons.visibility_outlined,
                  'Attention to detail',
                  'Small decisions shape the whole experience.'
                ),
                (
                  Icons.chat_bubble_outline_rounded,
                  'Clear communication',
                  'Honest expectations make collaboration easier.'
                ),
              ];
              return Wrap(spacing: 15, runSpacing: 15, children: [
                for (final item in items)
                  SizedBox(
                      width: tile,
                      child: GlassCard(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Icon(item.$1, color: StudioPalette.aqua, size: 26),
                            const SizedBox(height: 17),
                            Text(item.$2,
                                style: const TextStyle(
                                    color: StudioPalette.text,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16)),
                            const SizedBox(height: 10),
                            Text(item.$3,
                                style: const TextStyle(
                                    color: StudioPalette.muted, height: 1.6)),
                          ]))),
              ]);
            }),
            const SizedBox(height: 45),
            StudioButton(
                label: 'Work with me', onTap: () => context.go('/contact')),
            StudioFooter(consent: consent),
          ])));
}
