import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../widgets/animated_page_wrapper.dart';
import '../widgets/portfolio_icons.dart';
import '../widgets/portfolio_layout.dart';

class HobbiesPage extends StatelessWidget {
  const HobbiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final cols = w < 480
        ? 1
        : PortfolioLayout.cards(context,
            phoneSpan: 2, tabletSpan: 4, desktopSpan: 4);

    return AnimatedPageWrapper(
      child: StreamBuilder<List<HobbyEntry>>(
        stream: FirebaseService.hobbiesStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const SafeArea(child: ContentState(error: true));
          }
          if (!snap.hasData) {
            return const SafeArea(child: PageSkeleton());
          }
          final hobbies = snap.data!;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
                  horizontal: PortfolioLayout.margin(context),
                  vertical: 64,
                ) +
                MediaQuery.paddingOf(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                    label: 'HOBBIES',
                    title: 'Hobbies',
                    subtitle: 'Beyond the screen.'),
                const SizedBox(height: 56),
                if (hobbies.isEmpty)
                  const ContentState()
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      mainAxisSpacing: PortfolioLayout.gutter(context),
                      crossAxisSpacing: PortfolioLayout.gutter(context),
                      childAspectRatio: w < 480 ? 1.65 : 0.95,
                    ),
                    itemCount: hobbies.length,
                    itemBuilder: (_, i) => _HobbyCard(hobby: {
                      'name': hobbies[i].name,
                      'desc': hobbies[i].desc
                    }, index: i),
                  ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HobbyCard extends StatefulWidget {
  final Map<String, dynamic> hobby;
  final int index;
  const _HobbyCard({required this.hobby, required this.index});

  @override
  State<_HobbyCard> createState() => _HobbyCardState();
}

class _HobbyCardState extends State<_HobbyCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final icon = PortfolioIcons.forHobby(widget.hobby['name'] as String);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: PortfolioLayout.motion(context),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(22),
        transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: _hovered ? AppTheme.card : AppTheme.surface,
          border:
              Border.all(color: _hovered ? AppTheme.greyDark : AppTheme.border),
          borderRadius: BorderRadius.circular(14),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  )
                ]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vector icon badge
            AnimatedContainer(
              duration: PortfolioLayout.motion(context),
              curve: Curves.easeOutCubic,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _hovered ? AppTheme.greyDark : AppTheme.border,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon,
                  size: 20, color: _hovered ? AppTheme.white : AppTheme.grey),
            ),
            const Spacer(),
            Text(widget.hobby['name'] as String,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.white,
                )),
            const SizedBox(height: 6),
            Text(widget.hobby['desc'] as String,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.grey,
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: 60 * widget.index), duration: 500.ms)
        .slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic);
  }
}
