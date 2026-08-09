import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import '../services/cloudinary_service.dart';
import '../services/firebase_service.dart';
import '../widgets/animated_page_wrapper.dart';

const _defaultProjects = <Map<String, dynamic>>[
  {
    'name': 'ToGo',
    'description':
        'A scheduling web application built for streamlined task and appointment management.',
    'url': 'https://togo-scheduling.vercel.app/',
    'tags': ['Web App', 'Scheduling', 'Vercel'],
    'status': 'Live',
  },
  {
    'name': 'Games of the General',
    'description':
        'A web-based strategy game inspired by the classic Filipino board game.',
    'url': 'https://games-of-the-general.vercel.app/',
    'tags': ['Game', 'Web', 'Vercel'],
    'status': 'Live',
  },
  {
    'name': 'MakiPrint',
    'description':
        'An ongoing printing service platform designed to streamline print orders online.',
    'url': 'https://maki-print.vercel.app/',
    'tags': ['Web App', 'E-commerce', 'Ongoing'],
    'status': 'In Progress',
  },
];

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;

    return AnimatedPageWrapper(
      child: StreamBuilder<List<ProjectEntry>>(
        stream: FirebaseService.projectsStream(),
        builder: (context, snap) {
          final firestoreProjects = snap.data ?? [];
          final allProjects = [
            ..._defaultProjects.map((p) => ProjectEntry(
                  name: p['name'],
                  url: p['url'],
                  description: p['description'],
                  status: p['status'],
                  tags: List<String>.from(p['tags']),
                )),
            ...firestoreProjects.where(
                (fp) => !_defaultProjects.any((d) => d['name'] == fp.name)),
          ];

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 28 : 80,
              vertical: 64,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeading(
                    label: 'PROJECTS', title: 'Things I\'ve\nbuilt.'),
                const SizedBox(height: 56),
                ...allProjects.asMap().entries.map(
                      (e) => _ProjectCard(project: e.value, index: e.key),
                    ),
                const SizedBox(height: 80),
                const SectionHeading(
                    label: 'DESIGNS', title: 'Graphic work & presentations.'),
                const SizedBox(height: 34),
                StreamBuilder<List<DesignEntry>>(
                  stream: FirebaseService.designsStream(),
                  builder: (context, designSnap) {
                    final designs = designSnap.data ?? [];
                    if (designSnap.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.white, strokeWidth: 1));
                    }
                    if (designs.isEmpty) {
                      return const _EmptyBox(
                          label: 'No designs or presentations yet');
                    }
                    return LayoutBuilder(builder: (context, constraints) {
                      final cols = constraints.maxWidth < 768 ? 1 : 2;
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: designs
                            .asMap()
                            .entries
                            .map((entry) => SizedBox(
                                  width: cols == 1
                                      ? double.infinity
                                      : (constraints.maxWidth - 16) / cols,
                                  child: _DesignCard(
                                      design: entry.value, index: entry.key),
                                ))
                            .toList(),
                      );
                    });
                  },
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

class _ProjectCard extends StatefulWidget {
  final ProjectEntry project;
  final int index;
  const _ProjectCard({required this.project, required this.index});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => launchUrl(Uri.parse(widget.project.url)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(28),
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.card : AppTheme.surface,
            border: Border.all(
                color: _hovered ? AppTheme.greyDark : AppTheme.border),
            borderRadius: BorderRadius.circular(4),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    )
                  ]
                : [],
          ),
          child: isMobile
              ? _MobileContent(project: widget.project, hovered: _hovered)
              : _DesktopContent(project: widget.project, hovered: _hovered),
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: 120 * widget.index), duration: 600.ms)
        .slideY(begin: 0.1, end: 0, curve: Curves.easeOutCubic);
  }
}

class _DesktopContent extends StatelessWidget {
  final ProjectEntry project;
  final bool hovered;
  const _DesktopContent({required this.project, required this.hovered});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(project.name,
              style: const TextStyle(
                fontFamily: 'SpaceGrotesk',
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.white,
              )),
          const SizedBox(width: 12),
          _StatusBadge(status: project.status),
        ]),
        const SizedBox(height: 10),
        Text(project.description,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.grey,
              height: 1.6,
            )),
        const SizedBox(height: 16),
        Wrap(
            spacing: 8,
            children: project.tags.map((t) => _Tag(label: t)).toList()),
      ])),
      const SizedBox(width: 24),
      AnimatedRotation(
        turns: hovered ? 0.125 : 0,
        duration: const Duration(milliseconds: 220),
        child: Icon(Icons.arrow_outward,
            color: hovered ? AppTheme.white : AppTheme.greyDark, size: 20),
      ),
    ]);
  }
}

class _MobileContent extends StatelessWidget {
  final ProjectEntry project;
  final bool hovered;
  const _MobileContent({required this.project, required this.hovered});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _StatusBadge(status: project.status),
        AnimatedRotation(
          turns: hovered ? 0.125 : 0,
          duration: const Duration(milliseconds: 220),
          child: Icon(Icons.arrow_outward,
              color: hovered ? AppTheme.white : AppTheme.greyDark, size: 18),
        ),
      ]),
      const SizedBox(height: 10),
      Text(project.name,
          style: const TextStyle(
            fontFamily: 'SpaceGrotesk',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppTheme.white,
          )),
      const SizedBox(height: 8),
      Text(project.description,
          style: const TextStyle(
            fontSize: 14,
            color: AppTheme.grey,
            height: 1.6,
          )),
      const SizedBox(height: 14),
      Wrap(
          spacing: 8,
          children: project.tags.map((t) => _Tag(label: t)).toList()),
    ]);
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});
  @override
  Widget build(BuildContext context) {
    final isLive = status == 'Live';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isLive
            ? const Color(0xFF4ADE80).withOpacity(0.1)
            : const Color(0xFFFBBF24).withOpacity(0.1),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
            color: isLive
                ? const Color(0xFF4ADE80).withOpacity(0.3)
                : const Color(0xFFFBBF24).withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: isLive ? const Color(0xFF4ADE80) : const Color(0xFFFBBF24),
              shape: BoxShape.circle,
            )),
        const SizedBox(width: 5),
        Text(status.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: isLive ? const Color(0xFF4ADE80) : const Color(0xFFFBBF24),
            )),
      ]),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.border),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(label,
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.grey,
              letterSpacing: 0.5,
            )),
      );
}

class _DesignCard extends StatefulWidget {
  final DesignEntry design;
  final int index;
  const _DesignCard({required this.design, required this.index});

  @override
  State<_DesignCard> createState() => _DesignCardState();
}

class _DesignCardState extends State<_DesignCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 768;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => showDialog(
          context: context,
          barrierColor: Colors.black.withAlpha(220),
          builder: (_) => _DesignViewer(design: widget.design),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            border: Border.all(
                color: _hovered ? AppTheme.greyDark : AppTheme.border),
            borderRadius: BorderRadius.circular(4),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    )
                  ]
                : [],
          ),
          child: Column(children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(4)),
              child: CachedNetworkImage(
                imageUrl: widget.design.thumbnailUrl,
                height: isMobile ? 220 : 200,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  height: isMobile ? 220 : 200,
                  color: AppTheme.surface,
                  child: const Center(
                    child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 1, color: AppTheme.greyDark)),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  height: isMobile ? 220 : 200,
                  color: AppTheme.surface,
                  child: const Icon(Icons.broken_image_outlined,
                      color: AppTheme.greyDark),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.design.title,
                        style: const TextStyle(
                            fontFamily: 'SpaceGrotesk',
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.white)),
                    const SizedBox(height: 6),
                    Text(widget.design.type,
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.greyDark)),
                    const SizedBox(height: 8),
                    Text(
                        widget.design.pageCount > 1
                            ? '${widget.design.pageCount} pages'
                            : 'Single page',
                        style: const TextStyle(
                            fontSize: 12, color: AppTheme.grey)),
                  ]),
            ),
          ]),
        ),
      ),
    )
        .animate()
        .fadeIn(
            delay: Duration(milliseconds: 60 * widget.index), duration: 500.ms)
        .slideY(begin: 0.08, end: 0);
  }
}

class _DesignViewer extends StatefulWidget {
  final DesignEntry design;
  const _DesignViewer({required this.design});

  @override
  State<_DesignViewer> createState() => _DesignViewerState();
}

class _DesignViewerState extends State<_DesignViewer> {
  int _page = 1;

  @override
  Widget build(BuildContext context) {
    final isPdf = widget.design.type == 'Presentation';
    final imageUrl = isPdf
        ? CloudinaryService.getPdfPageUrl(widget.design.publicId, _page)
        : widget.design.url;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(color: Colors.transparent),
          ),
          Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                placeholder: (_, __) => const Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.white, strokeWidth: 1),
                ),
                errorWidget: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image_outlined,
                      color: AppTheme.greyDark, size: 42),
                ),
              ),
            ),
          ),
          Positioned(
            top: 20,
            right: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border.all(color: AppTheme.border),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.close, color: AppTheme.white, size: 18),
              ),
            ),
          ),
          if (isPdf)
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _page > 1 ? () => setState(() => _page--) : null,
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: AppTheme.white),
                  ),
                  Text('Page $_page / ${widget.design.pageCount}',
                      style: const TextStyle(color: AppTheme.white)),
                  IconButton(
                    onPressed: _page < widget.design.pageCount
                        ? () => setState(() => _page++)
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios,
                        color: AppTheme.white),
                  ),
                ],
              ),
            )
          else
            Positioned(
              bottom: 24,
              left: 24,
              child: Text(widget.design.type,
                  style: const TextStyle(color: AppTheme.white)),
            ),
        ]),
      ),
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final String label;
  const _EmptyBox({required this.label});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(4)),
        child: Center(
            child: Text(label,
                style:
                    const TextStyle(fontSize: 13, color: AppTheme.greyDark))),
      );
}
