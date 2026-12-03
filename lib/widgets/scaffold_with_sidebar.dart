import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import 'graphite.dart';
import 'web_extras.dart';
import 'portfolio_layout.dart';
import 'portfolio_assistant_button.dart';

class ScaffoldWithSidebar extends StatelessWidget {
  final Widget child;
  const ScaffoldWithSidebar({super.key, required this.child});

  static const _items = [
    _Nav('Home', '/', Icons.home_outlined),
    _Nav('About', '/about', Icons.person_outline),
    _Nav('Projects', '/projects', Icons.code_outlined),
    _Nav('Photography', '/photography', Icons.camera_alt_outlined),
    _Nav('Rates', '/rates', Icons.price_change_outlined),
    _Nav('Contact', '/contact', Icons.mail_outline),
  ];

  static const _more = [
    _Nav('Skills', '/skills', Icons.bolt_outlined),
    _Nav('Certificates', '/certificates', Icons.workspace_premium_outlined),
    _Nav('Hobbies', '/hobbies', Icons.favorite_outline),
    _Nav('FAQs', '/faqs', Icons.quiz_outlined),
    _Nav('Privacy', '/privacy', Icons.privacy_tip_outlined),
    _Nav('Terms', '/terms', Icons.description_outlined),
    _Nav('Admin', '/admin', Icons.lock_outline),
  ];

  static const _mobileItems = [
    _Nav('Home', '/', Icons.home_outlined),
    _Nav('About', '/about', Icons.person_outline),
    _Nav('Rates', '/rates', Icons.price_change_outlined),
    _Nav('Contact', '/contact', Icons.mail_outline),
  ];

  bool _active(String location, _Nav n) => location == n.path;

  void _sheet(BuildContext context, String location) =>
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppTheme.surface,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const ListTile(
                    title: Text(
                      'Explore portfolio',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  for (final item in [
                    ..._items.where(
                        (i) => !_mobileItems.any((m) => m.path == i.path)),
                    ..._more,
                  ])
                    ListTile(
                      leading: Icon(
                        item.icon,
                        color: _active(location, item)
                            ? AppTheme.accent
                            : AppTheme.grey,
                      ),
                      title: Text(item.label),
                      selected: _active(location, item),
                      selectedColor: AppTheme.accent,
                      onTap: () {
                        Navigator.pop(sheet);
                        context.go(item.path);
                      },
                    ),
                ],
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final width = MediaQuery.of(context).size.width;
    final desktop = width >= 1024;

    return Scaffold(
      backgroundColor: AppTheme.black,
      body: Graphite(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: PortfolioLayout.margin(context), vertical: 10),
                child: Row(
                  children: [
                    if (!desktop &&
                        location != '/' &&
                        !_mobileItems.any((item) => _active(location, item)))
                      IconButton(
                        tooltip: context.canPop() ? 'Go back' : 'Back to Home',
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/');
                          }
                        },
                        icon: const Icon(Icons.arrow_back),
                      ),
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: const Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'ADRIEL',
                              style: TextStyle(
                                color: AppTheme.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 19,
                                letterSpacing: 3,
                              ),
                            ),
                            TextSpan(
                              text: '.',
                              style: TextStyle(
                                color: AppTheme.accent,
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    const PortfolioAssistantButton(),
                    if (desktop) ...[
                      for (final item in _items)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _pill(context, item, _active(location, item)),
                        ),
                      const SizedBox(width: 6),
                      PopupMenuButton<String>(
                        tooltip: 'More pages',
                        color: AppTheme.card,
                        onSelected: (path) => context.go(path),
                        itemBuilder: (_) => [
                          for (final item in _more)
                            PopupMenuItem(
                                value: item.path, child: Text(item.label)),
                        ],
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Text(
                                'More',
                                style: TextStyle(
                                  color: _more.any((i) => _active(location, i))
                                      ? AppTheme.accent
                                      : AppTheme.grey,
                                ),
                              ),
                              const Icon(Icons.expand_more, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(child: child),
              const CookieBanner(),
              if (!desktop)
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: PortfolioLayout.margin(context), vertical: 8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surface.withValues(alpha: 0.94),
                      border: Border.all(color: AppTheme.border),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                    child: Row(
                      children: [
                        for (final item in _mobileItems)
                          Expanded(
                            child: _dock(
                              context,
                              item.label,
                              item.icon,
                              _active(location, item),
                              () => context.go(item.path),
                            ),
                          ),
                        Expanded(
                          child: _dock(
                            context,
                            'More',
                            Icons.more_horiz,
                            !_mobileItems.any((i) => _active(location, i)),
                            () => _sheet(context, location),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(BuildContext context, _Nav item, bool active) => Semantics(
        selected: active,
        button: true,
        child: TextButton(
          onPressed: () => context.go(item.path),
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            foregroundColor: active ? AppTheme.black : AppTheme.grey,
            backgroundColor: active ? AppTheme.accent : Colors.transparent,
          ),
          child: Text(item.label),
        ),
      );

  Widget _dock(BuildContext context, String label, IconData icon, bool active,
          VoidCallback tap) =>
      Semantics(
        selected: active,
        button: true,
        child: InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: active ? AppTheme.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: active ? 1 : .92,
                  duration: PortfolioLayout.motion(context, 160),
                  curve: Curves.easeOutCubic,
                  child: Icon(icon,
                      size: 20, color: active ? AppTheme.black : AppTheme.grey),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: active ? AppTheme.black : AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Nav {
  final String label, path;
  final IconData icon;
  const _Nav(this.label, this.path, this.icon);
}
