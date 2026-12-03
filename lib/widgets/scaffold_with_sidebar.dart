import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import 'graphite.dart';
import 'web_extras.dart';
import 'portfolio_layout.dart';
import 'portfolio_assistant_button.dart';
import 'navigation_glass.dart';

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

  // Public More sheet: preserve its mobile-friendly upward opening direction.
  Future<void> _sheet(BuildContext context, String location) async {
    final items = [
      ..._items.where((i) => !_mobileItems.any((m) => m.path == i.path)),
      ..._more,
    ];
    final reduced = MediaQuery.disableAnimationsOf(context);
    final path = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black45,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      constraints: const BoxConstraints(maxWidth: 480),
      sheetAnimationStyle: reduced
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: Duration(milliseconds: 220),
              reverseDuration: Duration(milliseconds: 180),
            ),
      builder: (sheet) => SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * .76,
          ),
          child: _PublicMorePanel(
            items: items,
            location: location,
            heading: true,
            onSelected: (path) => Navigator.of(sheet).pop(path),
          ),
        ),
      ),
    );
    if (context.mounted && path != null) {
      context.go(path);
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final width = MediaQuery.of(context).size.width;
    final desktop = width >= 1024;

    return Graphite(
      child: SafeArea(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          extendBody: true,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(72),
            child: NavigationGlass(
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
                    _DesktopMoreMenu(items: _more, location: location),
                  ],
                ],
              ),
            ),
          ),
          body: child,
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CookieBanner(),
              if (!desktop)
                Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: PortfolioLayout.margin(context), vertical: 8),
                  child: NavigationGlass(
                    radius: 30,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
                    child: RepaintBoundary(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Positioned.fill(
                            child: IgnorePointer(
                              child: AnimatedAlign(
                                alignment: Alignment(
                                  -1.0 +
                                      2.0 *
                                          (_mobileItems.any((item) =>
                                                  _active(location, item))
                                              ? _mobileItems.indexWhere(
                                                  (item) =>
                                                      _active(location, item))
                                              : _mobileItems.length) /
                                          _mobileItems.length,
                                  0,
                                ),
                                duration: PortfolioLayout.motion(context, 200),
                                curve: Curves.easeOutCubic,
                                child: FractionallySizedBox(
                                  widthFactor: 1.0 / (_mobileItems.length + 1),
                                  heightFactor: 1,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0xFFFF7937),
                                          AppTheme.accent,
                                          Color(0xFFE74800)
                                        ],
                                        stops: [0, .36, 1],
                                      ),
                                      border: Border.all(
                                          color: NavigationGlass.edgeColor),
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Row(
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
                                  !_mobileItems
                                      .any((i) => _active(location, i)),
                                  () => _sheet(context, location),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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
            foregroundColor: active ? AppTheme.black : AppTheme.white,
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: tap,
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AnimatedScale(
                    scale: active ? 1 : .92,
                    duration: PortfolioLayout.motion(context, 160),
                    curve: Curves.easeOutCubic,
                    child: Icon(icon,
                        size: 20,
                        color: active ? AppTheme.black : AppTheme.white),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: active ? AppTheme.black : AppTheme.white,
                    ),
                  ),
                ],
              ),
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

// Public More menus share one rounded Material panel without an extra live blur.
class _PublicMorePanel extends StatelessWidget {
  const _PublicMorePanel(
      {required this.items,
      required this.location,
      required this.onSelected,
      this.heading = false});
  final List<_Nav> items;
  final String location;
  final ValueChanged<String> onSelected;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xF51A1A1A),
      elevation: 4,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0x1FFFFFFF)),
      ),
      clipBehavior: Clip.antiAlias,
      child: FocusTraversalGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (heading) ...[
              const SizedBox(height: 9),
              Center(
                  child: Container(
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                          color: AppTheme.grey,
                          borderRadius: BorderRadius.circular(4)))),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 6, top: 2),
                child: Row(children: [
                  const Expanded(
                      child: Text('Explore portfolio',
                          style: TextStyle(fontWeight: FontWeight.w700))),
                  IconButton(
                      tooltip: 'Close menu',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close, size: 20)),
                ]),
              ),
            ],
            Flexible(
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final item in items)
                      TextButton(
                        style: ButtonStyle(
                          alignment: Alignment.centerLeft,
                          minimumSize:
                              const WidgetStatePropertyAll(Size(0, 48)),
                          padding: const WidgetStatePropertyAll(
                              EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8)),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10))),
                          foregroundColor: WidgetStatePropertyAll(
                              location == item.path
                                  ? AppTheme.accent
                                  : AppTheme.white),
                          backgroundColor: WidgetStatePropertyAll(
                              location == item.path
                                  ? const Color(0x20FE5101)
                                  : Colors.transparent),
                          overlayColor:
                              WidgetStateProperty.resolveWith<Color?>((states) {
                            if (states.contains(WidgetState.focused)) {
                              return const Color(0x20FFFFFF);
                            }
                            if (states.contains(WidgetState.hovered) ||
                                states.contains(WidgetState.pressed)) {
                              return const Color(0x12FFFFFF);
                            }
                            return Colors.transparent;
                          }),
                        ),
                        onPressed: () => onSelected(item.path),
                        child: Semantics(
                          selected: location == item.path,
                          child: Row(children: [
                            Icon(item.icon, size: 18),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Text(item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis)),
                            if (location == item.path)
                              const Icon(Icons.check, size: 16),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopMoreMenu extends StatefulWidget {
  const _DesktopMoreMenu({required this.items, required this.location});
  final List<_Nav> items;
  final String location;

  @override
  State<_DesktopMoreMenu> createState() => _DesktopMoreMenuState();
}

class _DesktopMoreMenuState extends State<_DesktopMoreMenu> {
  bool _open = false;

  Future<void> _show() async {
    if (_open) {
      return;
    }
    final box = context.findRenderObject();
    final overlay = Navigator.of(context, rootNavigator: true)
        .overlay
        ?.context
        .findRenderObject();
    if (box is! RenderBox || overlay is! RenderBox || !box.hasSize) {
      return;
    }
    final anchor = box.localToGlobal(Offset.zero, ancestor: overlay) & box.size;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final items = widget.items;
    final location = widget.location;
    setState(() => _open = true);
    String? result;
    try {
      result = await showGeneralDialog<String>(
        context: context,
        useRootNavigator: true,
        barrierDismissible: true,
        barrierLabel:
            MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.transparent,
        transitionDuration: duration,
        pageBuilder: (menuContext, animation, secondaryAnimation) =>
            _PublicMorePanel(
          items: items,
          location: location,
          onSelected: (path) => Navigator.of(menuContext).pop(path),
        ),
        transitionBuilder:
            (routeContext, animation, secondaryAnimation, child) {
          return LayoutBuilder(builder: (context, constraints) {
            final media = MediaQuery.of(context);
            final right = (constraints.maxWidth - media.padding.right - 8)
                .clamp(0.0, constraints.maxWidth)
                .toDouble();
            final minLeft =
                (media.padding.left + 8).clamp(0.0, right).toDouble();
            final width = 208.0.clamp(0.0, right - minLeft).toDouble();
            final left =
                (anchor.right - width).clamp(minLeft, right - width).toDouble();
            final bottom = (constraints.maxHeight -
                    media.padding.bottom -
                    media.viewInsets.bottom -
                    8)
                .clamp(0.0, constraints.maxHeight)
                .toDouble();
            final top = (anchor.bottom + 6).clamp(0.0, bottom).toDouble();
            final maxHeight = (bottom - top).clamp(0.0, 380.0).toDouble();
            final progress = Curves.easeOutCubic
                .transform(animation.value.clamp(0.0, 1.0).toDouble());
            return Stack(children: [
              if (width > 0 && maxHeight > 0)
                Positioned(
                  left: left,
                  top: top,
                  width: width,
                  child: ClipRect(
                      child: Align(
                          alignment: Alignment.topCenter,
                          heightFactor: progress,
                          child: ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: maxHeight),
                              child: child))),
                ),
            ]);
          });
        },
      );
    } finally {
      if (mounted) {
        setState(() => _open = false);
      }
    }
    if (mounted && result != null) {
      context.go(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.items.any((item) => item.path == widget.location);
    return Semantics(
      expanded: _open,
      child: TextButton(
        onPressed: _show,
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppTheme.accent : AppTheme.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          minimumSize: const Size(48, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('More'),
          const SizedBox(width: 3),
          AnimatedRotation(
              turns: _open ? .5 : 0,
              duration: PortfolioLayout.motion(context, 180),
              curve: Curves.easeOutCubic,
              child: const Icon(Icons.expand_more, size: 16)),
        ]),
      ),
    );
  }
}
