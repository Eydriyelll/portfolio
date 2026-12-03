import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';
import '../widgets/animated_page_wrapper.dart';
import '../widgets/portfolio_icons.dart';
import '../widgets/portfolio_layout.dart';

// Hardcoded defaults — Firestore additions merge on top

class SkillsPage extends StatelessWidget {
  const SkillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedPageWrapper(
      child: StreamBuilder<List<SkillEntry>>(
        stream: FirebaseService.skillsStream(),
        builder: (context, snap) {
          if (snap.hasError) {
            return const SafeArea(child: ContentState(error: true));
          }
          if (!snap.hasData) {
            return const SafeArea(child: PageSkeleton());
          }
          final allSkills = snap.data ?? <SkillEntry>[];

          // Group by category
          final grouped = <String, List<SkillEntry>>{};
          for (final s in allSkills) {
            grouped.putIfAbsent(s.category, () => []).add(s);
          }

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
                    label: 'SKILLS',
                    title: 'Skills',
                    subtitle: 'What I work with.'),
                const SizedBox(height: 56),
                if (allSkills.isEmpty) const ContentState(),
                ...grouped.entries.toList().asMap().entries.map((outer) {
                  final gi = outer.key;
                  final entry = outer.value;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Text(entry.key.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.grey,
                                  letterSpacing: 2,
                                ))
                            .animate()
                            .fadeIn(
                                delay: Duration(milliseconds: gi * 80),
                                duration: 500.ms),
                        const SizedBox(width: 14),
                        const Expanded(child: Divider(color: AppTheme.border)),
                      ]),
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: entry.value
                            .asMap()
                            .entries
                            .map(
                              (e) => _SkillChip(
                                skill: e.value,
                                delay: Duration(
                                    milliseconds: (gi * 60) + (e.key * 45)),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 40),
                    ],
                  );
                }),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SkillChip extends StatefulWidget {
  final SkillEntry skill;
  final Duration delay;
  const _SkillChip({required this.skill, required this.delay});

  @override
  State<_SkillChip> createState() => _SkillChipState();
}

class _SkillChipState extends State<_SkillChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final icon = PortfolioIcons.forSkill(widget.skill.name);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: PortfolioLayout.motion(context),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        transform: Matrix4.translationValues(0, _hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: _hovered ? AppTheme.card : AppTheme.surface,
          border:
              Border.all(color: _hovered ? AppTheme.greyDark : AppTheme.border),
          borderRadius: BorderRadius.circular(14),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon,
              size: 16, color: _hovered ? AppTheme.white : AppTheme.grey),
          const SizedBox(width: 8),
          Text(widget.skill.name,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _hovered ? AppTheme.white : AppTheme.grey,
              )),
        ]),
      ),
    )
        .animate()
        .fadeIn(delay: widget.delay, duration: 400.ms)
        .slideY(begin: 0.2, end: 0, curve: Curves.easeOutCubic);
  }
}
