import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/portfolio_data.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/project_tile.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class StudioHome extends StatelessWidget {
  final ConsentService consent;
  const StudioHome({super.key, required this.consent});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
          child: Column(children: [
        const _Hero(),
        const _SkillStrip(),
        PageFrame(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 105),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Expanded(
                child: SectionIntro(
                    eyebrow: 'Featured / 01',
                    title: 'Projects that make\na difference.',
                    subtitle:
                        'From business tools to playful experiments — here is what I have been building.')),
            if (MediaQuery.sizeOf(context).width >= 720)
              TextButton.icon(
                  onPressed: () => context.go('/projects'),
                  label: const Text('All projects'),
                  icon: const Icon(Icons.arrow_outward_rounded)),
          ]),
          const SizedBox(height: 32),
          LayoutBuilder(builder: (context, box) {
            final count = box.maxWidth < 690 ? 1 : 2;
            final tile = (box.maxWidth - (count - 1) * 18) / count;
            return Wrap(spacing: 18, runSpacing: 18, children: [
              for (final p in studioProjects.take(2))
                SizedBox(width: tile, child: ProjectTile(project: p)),
            ]);
          }),
          const SizedBox(height: 110),
          const SectionIntro(
              eyebrow: 'Two worlds / One perspective',
              title: 'Solutions on screen.\nStories behind the lens.',
              subtitle:
                  'I combine technical thinking and a creative eye, whether I’m building software or documenting a moment.'),
          const SizedBox(height: 30),
          LayoutBuilder(builder: (context, box) {
            final count = box.maxWidth < 700 ? 1 : 2;
            final tile = (box.maxWidth - (count - 1) * 18) / count;
            return Wrap(spacing: 18, runSpacing: 18, children: [
              SizedBox(
                  width: tile,
                  child: _DisciplineCard(
                      icon: Icons.code_rounded,
                      number: '01',
                      name: 'Web development',
                      description:
                          'Responsive websites and practical applications designed for real people and real work.',
                      badge: 'Starting at ₱6,000',
                      onTap: () => context.go('/services'))),
              SizedBox(
                  width: tile,
                  child: _DisciplineCard(
                      icon: Icons.camera_alt_outlined,
                      number: '02',
                      name: 'Photography',
                      description:
                          'Candid coverage and honest visual storytelling for events, activities, and memories.',
                      badge: 'Starting at ₱1,500',
                      onTap: () => context.go('/services'))),
            ]);
          }),
          const SizedBox(height: 110),
          const _ContactHighlight(),
          StudioFooter(consent: consent),
        ])),
      ]));
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = StudioBreakpoints.mobile(width);
    final portraitWidth = width >= 1050
        ? 390.0
        : width >= 650
            ? 330.0
            : double.infinity;
    final heroText = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
              decoration: BoxDecoration(
                  color: StudioPalette.raised.withValues(alpha: .9),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: StudioPalette.line)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.circle, color: StudioPalette.aqua, size: 8),
                SizedBox(width: 9),
                Flexible(
                    child: Text('AVAILABLE FOR SELECT FREELANCE PROJECTS',
                        style: TextStyle(
                            fontSize: 10,
                            color: StudioPalette.text,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w800))),
              ])),
          const SizedBox(height: 30),
          Text('Hello, I’m Adriel.',
              style: TextStyle(
                  fontSize: mobile ? 18 : 21,
                  fontWeight: FontWeight.w600,
                  color: StudioPalette.muted)),
          const SizedBox(height: 14),
          Text('I build what\nworks.',
              style: TextStyle(
                  fontSize: mobile
                      ? 53
                      : width < 1100
                          ? 61
                          : 75,
                  fontWeight: FontWeight.w800,
                  color: StudioPalette.text,
                  height: 1.01,
                  letterSpacing: mobile ? -2.5 : -3.2)),
          Text('I capture what\nmatters.',
              style: TextStyle(
                  fontSize: mobile
                      ? 47
                      : width < 1100
                          ? 55
                          : 69,
                  fontWeight: FontWeight.w800,
                  color: StudioPalette.aqua,
                  height: 1.05,
                  letterSpacing: mobile ? -2.4 : -3.0)),
          const SizedBox(height: 25),
          ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 555),
              child: const Text(
                  'Software developer, creative thinker, and photographer based in Laguna, Philippines. I turn thoughtful ideas into useful digital products — and fleeting moments into lasting photographs.',
                  style: TextStyle(
                      fontSize: 15, color: StudioPalette.muted, height: 1.8))),
          const SizedBox(height: 30),
          Wrap(spacing: 12, runSpacing: 12, children: [
            StudioButton(
                label: 'Explore my work', onTap: () => context.go('/projects')),
            StudioButton(
                label: 'Services & pricing',
                primary: false,
                icon: Icons.local_offer_outlined,
                onTap: () => context.go('/services')),
          ]),
          const SizedBox(height: 28),
          Wrap(spacing: 22, runSpacing: 10, children: [
            _TinyLink(
                label: 'Instagram',
                onTap: () => launchUrl(Uri.parse(StudioInfo.instagram),
                    mode: LaunchMode.externalApplication)),
            _TinyLink(
                label: 'Facebook',
                onTap: () => launchUrl(Uri.parse(StudioInfo.facebook),
                    mode: LaunchMode.externalApplication)),
            _TinyLink(label: 'Say hello', onTap: () => context.go('/contact')),
          ]),
        ]);
    return Container(
        width: double.infinity,
        decoration: BoxDecoration(
            border: Border(
                bottom: BorderSide(
                    color: StudioPalette.line.withValues(alpha: .65)))),
        child: PageFrame(
            child: Padding(
                padding: EdgeInsets.symmetric(vertical: mobile ? 52 : 95),
                child: width < 890
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            heroText,
                            const SizedBox(height: 55),
                            SizedBox(
                                width: portraitWidth,
                                child: const _PortraitFeature()),
                          ])
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                            Expanded(flex: 6, child: heroText),
                            const SizedBox(width: 36),
                            const Expanded(flex: 4, child: _PortraitFeature()),
                          ]))));
  }
}

class _PortraitFeature extends StatelessWidget {
  const _PortraitFeature();
  @override
  Widget build(BuildContext context) =>
      Stack(clipBehavior: Clip.none, children: [
        Container(
            height: 420,
            width: double.infinity,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF29334D), Color(0xFF10182E)]),
                border: Border.all(color: StudioPalette.line)),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset('assets/images/profile.jpg',
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -.12),
                      semanticLabel: 'Portrait photograph of Adriel Araos'),
                  Container(
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                        Colors.transparent,
                        Color(0xDA080B16)
                      ]))),
                  const Positioned(
                      left: 24,
                      bottom: 26,
                      right: 20,
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Eyebrow('Developer + Photographer'),
                            SizedBox(height: 8),
                            Text('Adriel Lewis L. Araos',
                                style: TextStyle(
                                    color: StudioPalette.text,
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800)),
                            SizedBox(height: 4),
                            Text('Laguna, Philippines',
                                style: TextStyle(
                                    color: StudioPalette.muted, fontSize: 12)),
                          ])),
                ]))),
        Positioned(
            right: -10,
            top: -16,
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                decoration: BoxDecoration(
                    color: StudioPalette.panel,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: StudioPalette.line)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.stars_rounded,
                      color: StudioPalette.gold, size: 16),
                  SizedBox(width: 8),
                  Text('OPEN TO IDEAS',
                      style: TextStyle(
                          fontSize: 10,
                          color: StudioPalette.text,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1)),
                ]))),
      ]);
}

class _TinyLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _TinyLink({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => TextButton.icon(
      onPressed: onTap,
      icon: const Icon(Icons.arrow_outward_rounded, size: 13),
      label: Text(label),
      style: TextButton.styleFrom(
          foregroundColor: StudioPalette.muted,
          padding: EdgeInsets.zero,
          textStyle:
              const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)));
}

class _SkillStrip extends StatelessWidget {
  const _SkillStrip();
  @override
  Widget build(BuildContext context) => PageFrame(
      child: Padding(
          padding: const EdgeInsets.only(top: 28),
          child: Wrap(
              spacing: 13,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Padding(
                    padding: EdgeInsets.only(right: 14),
                    child: Text('MY TOOLKIT  /',
                        style: TextStyle(
                            fontSize: 10,
                            color: StudioPalette.quiet,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.6))),
                for (final item in [
                  'Flutter',
                  'C# / .NET',
                  'Firebase',
                  'UI / UX',
                  'Vercel',
                  'Photography'
                ])
                  TagChip(item),
              ])));
}

class _DisciplineCard extends StatelessWidget {
  final IconData icon;
  final String number, name, description, badge;
  final VoidCallback onTap;
  const _DisciplineCard(
      {required this.icon,
      required this.number,
      required this.name,
      required this.description,
      required this.badge,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GlassCard(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                  color: const Color(0xFF293C4B),
                  borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: StudioPalette.aqua, size: 25)),
          const Spacer(),
          Text(number,
              style: const TextStyle(
                  color: StudioPalette.quiet,
                  fontWeight: FontWeight.w800,
                  fontSize: 14))
        ]),
        const SizedBox(height: 26),
        Text(name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(description, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 23),
        Row(children: [
          Expanded(
              child: Text(badge,
                  style: const TextStyle(
                      color: StudioPalette.aqua,
                      fontWeight: FontWeight.w800,
                      fontSize: 13))),
          const Icon(Icons.arrow_outward_rounded,
              color: StudioPalette.text, size: 20)
        ]),
      ]));
}

class _ContactHighlight extends StatelessWidget {
  const _ContactHighlight();
  @override
  Widget build(BuildContext context) => Container(
      width: double.infinity,
      padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 600 ? 25 : 44),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: StudioPalette.line),
          gradient: const LinearGradient(colors: [
            Color(0xFF23444B),
            Color(0xFF262342),
            Color(0xFF11182A)
          ])),
      child: Wrap(
          spacing: 20,
          runSpacing: 24,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
                width: 570,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Eyebrow('Next chapter'),
                      const SizedBox(height: 16),
                      Text('Let’s make something\nworth remembering.',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                  fontSize:
                                      MediaQuery.sizeOf(context).width < 600
                                          ? 31
                                          : 43)),
                      const SizedBox(height: 12),
                      const Text(
                          'Need a digital solution or someone to capture the day? I’d love to hear your idea.',
                          style: TextStyle(
                              color: StudioPalette.muted, height: 1.6)),
                    ])),
            StudioButton(
                label: 'Start a conversation',
                onTap: () => context.go('/contact')),
          ]));
}
