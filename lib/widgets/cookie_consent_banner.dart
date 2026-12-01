import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

/// Persists the optional-storage preference; no optional tracking is loaded by default.
class CookieConsentBanner extends StatefulWidget {
  final ValueChanged<bool>? onConsentChanged;
  const CookieConsentBanner({super.key, this.onConsentChanged});

  @override
  State<CookieConsentBanner> createState() => _CookieConsentBannerState();
}

class _CookieConsentBannerState extends State<CookieConsentBanner> {
  static const _key = 'portfolio_cookie_choice_v1';
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _readChoice();
  }

  Future<void> _readChoice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) setState(() => _visible = !prefs.containsKey(_key));
    } catch (_) {
      if (mounted) setState(() => _visible = true);
    }
  }

  Future<void> _decide(bool accepted) async {
    if (!mounted) return;
    setState(() => _visible = false);
    widget.onConsentChanged?.call(accepted);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_key, accepted);
    } catch (_) {
      // Consent stays in memory this session even if storage is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final mobile = MediaQuery.sizeOf(context).width < 600;
    return Positioned(
      left: mobile ? 12 : 24,
      right: mobile ? 12 : 24,
      bottom: mobile ? 12 : 24,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: EdgeInsets.all(mobile ? 17 : 22),
                decoration: BoxDecoration(
                  color: AppTheme.surface.withValues(alpha: .93),
                  border:
                      Border.all(color: AppTheme.grey.withValues(alpha: .35)),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0xAA000000),
                      blurRadius: 28,
                      offset: Offset(0, 8),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('YOUR PRIVACY MATTERS',
                        style: TextStyle(
                            color: AppTheme.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                            letterSpacing: 2)),
                    const SizedBox(height: 9),
                    const Text(
                      'We save your choice in this browser. Optional analytics and advertising cookies are not enabled on this site. Learn more in the privacy notice.',
                      style: TextStyle(
                          color: AppTheme.grey, fontSize: 12, height: 1.55),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _ConsentButton('Accept', () => _decide(true), true),
                        _ConsentButton('Decline', () => _decide(false), false),
                        TextButton(
                          onPressed: () => context.go('/privacy'),
                          child: const Text('Privacy Policy',
                              style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline)),
                        ),
                        TextButton(
                          onPressed: () => context.go('/terms'),
                          child: const Text('Terms',
                              style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 12,
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsentButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;
  const _ConsentButton(this.label, this.onTap, this.filled);

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '$label optional cookies',
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            backgroundColor: filled ? AppTheme.white : AppTheme.black,
            side: BorderSide(color: filled ? AppTheme.white : AppTheme.grey),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          child: Text(label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: filled ? AppTheme.black : AppTheme.white,
              )),
        ),
      );
}
