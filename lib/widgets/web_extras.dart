import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import 'graphite.dart';
import '../services/analytics_stub.dart'
    if (dart.library.js_interop) '../services/analytics_web.dart' as analytics;

class CookieBanner extends StatefulWidget {
  const CookieBanner({super.key});
  @override
  State<CookieBanner> createState() => _CookieBannerState();
}

class _CookieBannerState extends State<CookieBanner> {
  bool _visible = false;
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final choice = prefs.getString('portfolio.analytics.consent');
      analytics.setConsent(choice == 'accepted');
      if (mounted) {
        setState(() => _visible = choice == null);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _visible = true);
      }
    }
  }

  Future<void> _choose(bool accept) async {
    analytics.setConsent(accept);
    if (mounted) {
      setState(() => _visible = false);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          'portfolio.analytics.consent', accept ? 'accepted' : 'declined');
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => !_visible
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 840),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: AppTheme.card.withValues(alpha: .94),
                        border: Border.all(color: AppTheme.border),
                        borderRadius: BorderRadius.circular(18)),
                    child: LayoutBuilder(builder: (context, c) {
                      final message = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Your privacy, your choice',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.white)),
                            const Text(
                                'Allow optional analytics? Essential storage remains available.',
                                style: TextStyle(
                                    color: AppTheme.grey, fontSize: 12)),
                            TextButton(
                                onPressed: () => context.go('/privacy'),
                                child: const Text('Privacy policy')),
                          ]);
                      final actions = Wrap(spacing: 8, children: [
                        OutlinedButton(
                            onPressed: () => _choose(false),
                            child: const Text('Decline')),
                        FilledButton(
                            onPressed: () => _choose(true),
                            child: const Text('Accept'))
                      ]);
                      return c.maxWidth < 560
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [message, actions])
                          : Row(children: [Expanded(child: message), actions]);
                    }),
                  ))));
}

class PortfolioAnalyticsObserver extends NavigatorObserver {
  void _track(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null && !name.startsWith('/admin')) analytics.track(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _track(route);
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _track(newRoute);
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _track(previousRoute);
}

class LegalPage extends StatelessWidget {
  final bool privacy;
  const LegalPage({super.key, required this.privacy});
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
      padding: const EdgeInsets.all(24) + MediaQuery.paddingOf(context),
      child: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(privacy ? 'Privacy Policy' : 'Terms & Conditions',
                        style: Theme.of(context).textTheme.displaySmall),
                    const SizedBox(height: 16),
                    const Text(
                        'Draft — requires owner review before publication.',
                        style: TextStyle(color: AppTheme.accent)),
                    const SizedBox(height: 20),
                    Text(privacy
                        ? 'Contact inquiries use the information you submit to respond to your message. Portfolio content is stored through Firebase and Cloudinary; contact email is handled through EmailJS. Optional analytics is disabled until you accept it. Essential storage may be used for authentication and preferences. Contact the portfolio owner to ask about your information.'
                        : 'The portfolio presents personal work and information. External links are provided for convenience. Contact the owner for permission to reuse work or for service agreements. Specific project terms and rates must be agreed separately.'),
                    if (privacy) ...[
                      const SizedBox(height: 24),
                      OutlinedButton(
                          onPressed: () async {
                            analytics.setConsent(false);
                            try {
                              final p = await SharedPreferences.getInstance();
                              await p.remove('portfolio.analytics.consent');
                            } catch (_) {}
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Optional analytics disabled. Reload to choose again.')));
                            }
                          },
                          child: const Text('Reset analytics consent'))
                    ],
                    const SizedBox(height: 24),
                    TextButton(
                        onPressed: () => context.go('/contact'),
                        child: const Text('Contact the owner')),
                  ]))));
}

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      body: Graphite(
          child: Center(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 480),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                        color: AppTheme.surface.withValues(alpha: .9),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppTheme.border)),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Text('404',
                          style: TextStyle(
                              fontSize: 84,
                              color: AppTheme.accent,
                              fontWeight: FontWeight.w800)),
                      const Text('Page not found',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      const Text('This page may have moved.',
                          style: TextStyle(color: AppTheme.grey)),
                      const SizedBox(height: 24),
                      FilledButton(
                          onPressed: () => context.go('/'),
                          child: const Text('Back to home')),
                    ]),
                  )))));
}
