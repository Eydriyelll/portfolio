import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/portfolio_data.dart';
import '../studio_theme.dart';
import 'studio_ui.dart';

class ProjectTile extends StatelessWidget {
  final PortfolioProject project;
  const ProjectTile({super.key, required this.project});
  Future<void> _open() async {
    if (project.url == null) return;
    final uri = Uri.tryParse(project.url!);
    if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http')) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) => GlassCard(
      onTap: project.url == null ? null : _open,
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Artwork(kind: project.illustration),
        Padding(
            padding: const EdgeInsets.fromLTRB(25, 22, 25, 28),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                    child: Text(project.category,
                        style: const TextStyle(
                            color: StudioPalette.aqua,
                            fontSize: 10,
                            letterSpacing: 1.35,
                            fontWeight: FontWeight.w800))),
                Text(project.year,
                    style: const TextStyle(
                        color: StudioPalette.muted, fontSize: 11)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: Text(project.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(fontSize: 22))),
                Icon(
                    project.url != null
                        ? Icons.arrow_outward_rounded
                        : Icons.lock_outline_rounded,
                    color: StudioPalette.muted,
                    size: 19),
              ]),
              const SizedBox(height: 12),
              Text(project.description,
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 18),
              Wrap(spacing: 7, runSpacing: 8, children: [
                for (final tag in project.stack) TagChip(tag),
              ]),
              const SizedBox(height: 16),
              Text(project.status,
                  style: const TextStyle(
                      fontSize: 11,
                      color: StudioPalette.violet,
                      fontWeight: FontWeight.w700)),
            ])),
      ]));
}

class _Artwork extends StatelessWidget {
  final String kind;
  const _Artwork({required this.kind});
  @override
  Widget build(BuildContext context) {
    IconData icon = switch (kind) {
      'inventory' => Icons.inventory_2_outlined,
      'print' => Icons.print_outlined,
      'schedule' => Icons.calendar_month_outlined,
      _ => Icons.grid_view_rounded,
    };
    final color = switch (kind) {
      'inventory' => StudioPalette.aqua,
      'print' => StudioPalette.violet,
      'schedule' => StudioPalette.gold,
      _ => StudioPalette.aqua,
    };
    return Semantics(
      label: 'Abstract illustration for project: $kind',
      image: true,
      child: Container(
          height: 190,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color.withValues(alpha: .22), StudioPalette.bg]),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22), topRight: Radius.circular(22))),
          child: Stack(children: [
            Positioned(
                right: -30,
                top: -70,
                child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: color.withValues(alpha: .25), width: 2)))),
            Positioned(
                right: 35,
                top: -30,
                child: Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: color.withValues(alpha: .2), width: 2)))),
            Center(
                child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                        color: StudioPalette.panel,
                        border: Border.all(color: color.withValues(alpha: .6)),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                              blurRadius: 50,
                              spreadRadius: 5,
                              color: color.withValues(alpha: .14))
                        ]),
                    child: Icon(icon, size: 50, color: color))),
            Positioned(
                left: 24,
                bottom: 18,
                child: Text('SELECTED WORK   /   ${kind.toUpperCase()}',
                    style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.5,
                        color: StudioPalette.muted))),
          ])),
    );
  }
}
