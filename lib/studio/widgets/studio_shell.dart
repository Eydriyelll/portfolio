import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../studio_theme.dart';
import '../services/consent_service.dart';
import 'studio_ui.dart';

class StudioShell extends StatefulWidget {
  final Widget child;
  final ConsentService consent;
  const StudioShell({super.key, required this.child, required this.consent});
  @override
  State<StudioShell> createState() => _StudioShellState();
}

class _StudioShellState extends State<StudioShell> {
  bool _menuOpen = false;
  static const _nav = <(String, String)>[
    ('Work', '/projects'),
    ('Services', '/services'),
    ('Photography', '/photography'),
    ('About', '/about'),
  ];
  void _go(String path) {
    setState(() => _menuOpen = false);
    context.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 1024;
    final current = GoRouterState.of(context).uri.path;
    return Scaffold(
        body: Stack(children: [
      const Positioned.fill(child: AmbientBackground()),
      Column(children: [
        DecoratedBox(
          decoration: BoxDecoration(
              color: StudioPalette.bg.withValues(alpha: .94),
              border:
                  const Border(bottom: BorderSide(color: StudioPalette.line))),
          child: PageFrame(
              child: SizedBox(
                  height: compact ? 76 : 88,
                  child: Row(children: [
                    Semantics(
                        button: true,
                        label: 'Go to homepage',
                        child: InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: () => _go('/'),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Container(
                                  width: 43,
                                  height: 43,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [
                                        StudioPalette.aqua,
                                        StudioPalette.violet
                                      ]),
                                      borderRadius: BorderRadius.circular(12)),
                                  child: const Text('A.',
                                      style: TextStyle(
                                          color: StudioPalette.bg,
                                          fontSize: 22,
                                          fontWeight: FontWeight.w900))),
                              const SizedBox(width: 12),
                              const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('ADRIEL ARAOS',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 1.5,
                                            color: StudioPalette.text)),
                                    SizedBox(height: 2),
                                    Text('CODE  /  CAPTURE  /  CREATE',
                                        style: TextStyle(
                                            fontSize: 8.3,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 1.4,
                                            color: StudioPalette.muted)),
                                  ])
                            ]))),
                    const Spacer(),
                    if (!compact) ...[
                      for (final item in _nav) ...[
                        _NavLink(
                            label: item.$1,
                            selected: current == item.$2,
                            onTap: () => _go(item.$2)),
                        const SizedBox(width: 12),
                      ],
                      const SizedBox(width: 18),
                      StudioButton(
                          label: 'Let’s talk', onTap: () => _go('/contact')),
                    ] else ...[
                      Semantics(
                          button: true,
                          label: _menuOpen
                              ? 'Close navigation'
                              : 'Open navigation',
                          child: IconButton(
                              tooltip: _menuOpen ? 'Close menu' : 'Open menu',
                              onPressed: () =>
                                  setState(() => _menuOpen = !_menuOpen),
                              icon: Icon(
                                  _menuOpen
                                      ? Icons.close_rounded
                                      : Icons.menu_rounded,
                                  color: StudioPalette.text))),
                    ],
                  ]))),
        ),
        if (compact && _menuOpen)
          DecoratedBox(
              decoration: const BoxDecoration(
                  color: StudioPalette.panel,
                  border:
                      Border(bottom: BorderSide(color: StudioPalette.line))),
              child: PageFrame(
                  child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Column(children: [
                        for (final item in [..._nav, ('Contact', '/contact')])
                          ListTile(
                              title: Text(item.$1),
                              trailing: const Icon(Icons.arrow_outward_rounded,
                                  size: 17),
                              selected: current == item.$2,
                              onTap: () => _go(item.$2)),
                      ])))),
        Expanded(child: widget.child),
      ]),
      AnimatedBuilder(
          animation: widget.consent,
          builder: (context, _) {
            if (widget.consent.hasChoice) return const SizedBox.shrink();
            return Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: BackdropFilter(
                                  filter:
                                      ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                  child: Container(
                                    padding: const EdgeInsets.all(22),
                                    decoration: BoxDecoration(
                                        color: const Color(0xF21C2740),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                            color: StudioPalette.line)),
                                    child: Wrap(
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        spacing: 20,
                                        runSpacing: 16,
                                        children: [
                                          SizedBox(
                                              width: 340,
                                              child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Text(
                                                        'Your privacy, your choice',
                                                        style: TextStyle(
                                                            color: StudioPalette
                                                                .text,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            fontSize: 15)),
                                                    const SizedBox(height: 6),
                                                    const Text(
                                                        'Essential storage keeps your preference. No optional analytics are enabled unless you accept.',
                                                        style: TextStyle(
                                                            fontSize: 12,
                                                            height: 1.5,
                                                            color: StudioPalette
                                                                .muted)),
                                                    const SizedBox(height: 4),
                                                    TextButton(
                                                        onPressed: () =>
                                                            _go('/privacy'),
                                                        child: const Text(
                                                            'Read privacy policy')),
                                                  ])),
                                          Wrap(
                                              spacing: 9,
                                              runSpacing: 9,
                                              children: [
                                                StudioButton(
                                                    label: 'Decline',
                                                    primary: false,
                                                    icon: Icons.close_rounded,
                                                    onTap: () => widget.consent
                                                        .choose(false)),
                                                StudioButton(
                                                    label: 'Accept',
                                                    icon: Icons.check_rounded,
                                                    onTap: () => widget.consent
                                                        .choose(true)),
                                              ])
                                        ]),
                                  )))),
                    )));
          }),
    ]));
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavLink(
      {required this.label, required this.selected, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
      button: true,
      label: label,
      child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
              foregroundColor:
                  selected ? StudioPalette.aqua : StudioPalette.muted,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 16)),
          child: Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))));
}

class StudioFooter extends StatelessWidget {
  final ConsentService? consent;
  const StudioFooter({super.key, this.consent});
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(top: 95),
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: StudioPalette.line))),
      child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 16,
          spacing: 24,
          children: [
            const Text('© 2026 Adriel Lewis L. Araos. Crafted with care.',
                style: TextStyle(fontSize: 12, color: StudioPalette.muted)),
            Wrap(spacing: 13, runSpacing: 6, children: [
              TextButton(
                  onPressed: () => context.go('/privacy'),
                  child: const Text('Privacy')),
              TextButton(
                  onPressed: () => context.go('/terms'),
                  child: const Text('Terms')),
              if (consent != null)
                TextButton(
                    onPressed: () => consent!.reset(),
                    child: const Text('Cookie settings')),
            ]),
          ]));
}
