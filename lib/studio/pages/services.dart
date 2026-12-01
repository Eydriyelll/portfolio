import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../data/portfolio_data.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class RateCard extends StatelessWidget {
  final RatePlan plan;
  final String type;
  const RateCard({super.key, required this.plan, required this.type});
  @override
  Widget build(BuildContext context) => GlassCard(
      tint: plan.highlighted ? const Color(0xFF1B2F40) : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(plan.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                      color: StudioPalette.text))),
          if (plan.highlighted)
            const Icon(Icons.auto_awesome, color: StudioPalette.aqua, size: 20),
        ]),
        const SizedBox(height: 12),
        Text(plan.lead,
            style: const TextStyle(
                color: StudioPalette.muted, fontSize: 13, height: 1.5)),
        const SizedBox(height: 23),
        Text(plan.unit.toUpperCase(),
            style: const TextStyle(
                color: StudioPalette.aqua,
                fontWeight: FontWeight.w800,
                fontSize: 10,
                letterSpacing: 1.2)),
        const SizedBox(height: 4),
        Text(plan.price,
            style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: StudioPalette.text,
                letterSpacing: -1.5)),
        const Divider(height: 36, color: StudioPalette.line),
        Text(plan.description,
            style: const TextStyle(
                color: StudioPalette.muted, fontSize: 13, height: 1.65)),
        const SizedBox(height: 18),
        for (final inclusion in plan.includes)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.check_circle_outline_rounded,
                    color: StudioPalette.aqua, size: 16),
                const SizedBox(width: 11),
                Expanded(
                    child: Text(inclusion,
                        style: const TextStyle(
                            color: StudioPalette.text,
                            fontSize: 12,
                            height: 1.45))),
              ])),
        const SizedBox(height: 17),
        StudioButton(
            label: 'Request this package',
            primary: plan.highlighted,
            onTap: () => context.go(Uri(
                    path: '/contact',
                    queryParameters: {'service': '$type: ${plan.title}'})
                .toString())),
      ]));
}

class StudioServices extends StatelessWidget {
  final ConsentService consent;
  const StudioServices({super.key, required this.consent});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
          child: PageFrame(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
            const SizedBox(height: 74),
            const SectionIntro(
                eyebrow: '02 / Services & rates',
                title: 'Clear work.\nClear starting rates.',
                subtitle:
                    'Flexible packages for web development and photo coverage. Prices are introductory estimates in Philippine pesos, not an automatic final quotation.'),
            const SizedBox(height: 56),
            const _CategoryTitle(
                icon: Icons.code_rounded,
                title: 'Digital experiences',
                subtitle:
                    'Websites and web apps tailored to the scope of your idea.'),
            const SizedBox(height: 22),
            const _RatesGrid(plans: developmentPlans, type: 'Web development'),
            const SizedBox(height: 65),
            const _CategoryTitle(
                icon: Icons.photo_camera_outlined,
                title: 'Photography',
                subtitle:
                    'Simple, authentic coverage with straightforward digital delivery.'),
            const SizedBox(height: 22),
            const _RatesGrid(plans: photographyPlans, type: 'Photography'),
            const SizedBox(height: 27),
            const GlassCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('A few important notes',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: StudioPalette.text)),
                  SizedBox(height: 12),
                  Text(
                      'Photography includes RAW capture and converted JPEG files without individual edits or advanced retouching. Travel outside the agreed area, rush turnaround, and extensive editing are quoted separately. Web pricing depends on features, integrations, timeline, revisions, and ownership/licensing scope. Domain, hosting, third-party subscriptions, and ongoing maintenance are not included unless agreed in writing.',
                      style: TextStyle(
                          color: StudioPalette.muted,
                          height: 1.7,
                          fontSize: 13)),
                  SizedBox(height: 10),
                  Text(
                      'Rates are suggestions for this portfolio; update them to match your final offer before publishing.',
                      style: TextStyle(
                          color: StudioPalette.aqua,
                          fontSize: 12,
                          height: 1.5)),
                ])),
            const SizedBox(height: 72),
            const SectionIntro(
                eyebrow: 'How I work',
                title: 'A simple process.',
                subtitle:
                    'No confusing jargon. Just an honest conversation, a workable plan, and consistent communication.'),
            const SizedBox(height: 25),
            LayoutBuilder(builder: (context, box) {
              final count = box.maxWidth < 680 ? 1 : 3;
              final tile = (box.maxWidth - (count - 1) * 16) / count;
              const steps = [
                (
                  '01',
                  'Talk',
                  'Tell me the idea, goals, constraints, and deadline.'
                ),
                (
                  '02',
                  'Plan',
                  'We agree on scope, inclusions, pricing, and deliverables.'
                ),
                (
                  '03',
                  'Create',
                  'I build or capture the work, then deliver and review.'
                )
              ];
              return Wrap(spacing: 16, runSpacing: 16, children: [
                for (final s in steps)
                  SizedBox(
                      width: tile,
                      child: GlassCard(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(s.$1,
                                style: const TextStyle(
                                    color: StudioPalette.aqua,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900)),
                            const SizedBox(height: 18),
                            Text(s.$2,
                                style: const TextStyle(
                                    color: StudioPalette.text,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            Text(s.$3,
                                style: const TextStyle(
                                    color: StudioPalette.muted,
                                    fontSize: 13,
                                    height: 1.6)),
                          ]))),
              ]);
            }),
            StudioFooter(consent: consent),
          ])));
}

class _CategoryTitle extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _CategoryTitle(
      {required this.icon, required this.title, required this.subtitle});
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
                color: StudioPalette.raised,
                borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: StudioPalette.aqua)),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  color: StudioPalette.text,
                  fontWeight: FontWeight.w800,
                  fontSize: 20)),
          Text(subtitle,
              style: const TextStyle(color: StudioPalette.muted, fontSize: 12)),
        ])),
      ]);
}

class _RatesGrid extends StatelessWidget {
  final List<RatePlan> plans;
  final String type;
  const _RatesGrid({required this.plans, required this.type});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final count = box.maxWidth < 690 ? 1 : (plans.length == 2 ? 2 : 3);
        final tile = (box.maxWidth - (count - 1) * 18) / count;
        return Wrap(spacing: 18, runSpacing: 18, children: [
          for (final p in plans)
            SizedBox(width: tile, child: RateCard(plan: p, type: type)),
        ]);
      });
}
