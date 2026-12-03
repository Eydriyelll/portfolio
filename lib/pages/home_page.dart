import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_page_wrapper.dart';
import '../services/firebase_service.dart';
import '../widgets/portfolio_layout.dart';
import '../widgets/portfolio_stream_builder.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 1024;

    return ListView(
      padding: EdgeInsets.zero + MediaQuery.paddingOf(context),
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
              minHeight:
                  (size.height - 160).clamp(0.0, double.infinity).toDouble()),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: PortfolioLayout.margin(context),
              vertical: isMobile ? 64 : 100,
            ),
            child: isMobile ? const _MobileHero() : const _DesktopHero(),
          ),
        ),
        const _ServicesSection(),
        const _ReviewSection(),
        const _QuickLinks(),
        const Center(child: _FooterCredits()),
        const SizedBox(height: 80),
      ],
    );
  }
}

class _DesktopHero extends StatelessWidget {
  const _DesktopHero();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(flex: 3, child: _HeroText()),
        SizedBox(width: PortfolioLayout.gutter(context)),
        const Expanded(flex: 2, child: _HeroPhotoCard()),
      ],
    );
  }
}

class _MobileHero extends StatelessWidget {
  const _MobileHero();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HeroPhotoCard(height: 280),
        SizedBox(height: 40),
        _HeroText(),
      ],
    );
  }
}

class _HeroPhotoCard extends StatelessWidget {
  final double? height;
  const _HeroPhotoCard({this.height});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1024;
    final avatarSize = isMobile ? 200.0 : 260.0;

    return PortfolioStreamBuilder<String?>(
      streamFactory: FirebaseService.profilePhotoStream,
      builder: (context, snap) {
        if (!snap.hasData && snap.connectionState == ConnectionState.waiting) {
          return const PageSkeleton(compact: true);
        }
        final remoteUrl = snap.data;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.accent, width: 1.5),
              ),
              child: ClipOval(
                child: remoteUrl != null
                    ? Image.network(
                        remoteUrl,
                        fit: BoxFit.cover,
                        semanticLabel: 'Portfolio profile portrait',
                        alignment: const Alignment(0, -0.2),
                      )
                    : Image.asset(
                        'assets/images/profile.jpg',
                        fit: BoxFit.cover,
                        semanticLabel: 'Portfolio profile portrait',
                        alignment: const Alignment(0, -0.2),
                      ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                        color: Color(0xFF4ADE80), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 10),
                  const Text('Open to opportunities',
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.grey,
                          letterSpacing: 0.3)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'PORTFOLIO',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppTheme.grey,
              letterSpacing: 3,
            ),
          ),
        ),
        const SizedBox(height: 24),
        PortfolioTitleReveal(
          child: Text(
            'Adriel\nAraos.',
            style: TextStyle(
              fontSize: PortfolioLayout.heroSize(context),
              fontWeight: FontWeight.w700,
              color: AppTheme.white,
              letterSpacing: -3,
              height: 1.02,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Code. Capture. Create.',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w400,
            color: AppTheme.grey,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'Developer & Photographer\nSanta Rosa, Laguna, Philippines.',
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.greyDark,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 40),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _CTAButton(
              label: 'View Projects',
              onTap: () => GoRouter.of(context).go('/projects'),
              filled: true,
            ),
            _CTAButton(
              label: 'Photography',
              onTap: () => GoRouter.of(context).go('/photography'),
              filled: false,
            ),
            _CTAButton(
                label: 'Rates & Services',
                onTap: () => context.go('/rates'),
                filled: false),
          ],
        ),
        const SizedBox(height: 32),
        const Row(
          children: [
            _SocialLink(
              label: 'Instagram',
              url: 'https://www.instagram.com/iitzme_eydriyel/',
            ),
            SizedBox(width: 4),
            Text('·', style: TextStyle(color: AppTheme.greyDark, fontSize: 16)),
            SizedBox(width: 4),
            _SocialLink(
              label: 'Facebook',
              url: 'https://www.facebook.com/adriel.araos.2024',
            ),
          ],
        ),
      ],
    );
  }
}

class _CTAButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _CTAButton({
    required this.label,
    required this.onTap,
    required this.filled,
  });

  @override
  State<_CTAButton> createState() => _CTAButtonState();
}

class _CTAButtonState extends State<_CTAButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: PortfolioLayout.motion(context),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          decoration: BoxDecoration(
            color: widget.filled
                ? (_hovered ? AppTheme.white : AppTheme.accent)
                : Colors.transparent,
            border: Border.all(
              color: widget.filled
                  ? AppTheme.accent
                  : (_hovered ? AppTheme.white : AppTheme.border),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: widget.filled ? AppTheme.black : AppTheme.white,
              letterSpacing: 0.3,
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialLink extends StatefulWidget {
  final String label;
  final String url;
  const _SocialLink({required this.label, required this.url});

  @override
  State<_SocialLink> createState() => _SocialLinkState();
}

class _SocialLinkState extends State<_SocialLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => launchUrl(Uri.parse(widget.url)),
        child: AnimatedDefaultTextStyle(
          duration: PortfolioLayout.motion(context),
          curve: Curves.easeOutCubic,
          style: TextStyle(
            fontSize: 13,
            color: _hovered ? AppTheme.white : AppTheme.grey,
            decoration:
                _hovered ? TextDecoration.underline : TextDecoration.none,
            decorationColor: AppTheme.white,
          ),
          child: Text(widget.label),
        ),
      ),
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection();

  static const List<Map<String, String>> services = [
    {
      'title': 'Web Development',
      'text':
          'Responsive websites, landing pages, and portfolio experiences built for speed and clarity.'
    },
    {
      'title': 'UI / UX Design',
      'text':
          'Clean layouts, strong hierarchy, and visual polish that make every interaction feel intentional.'
    },
    {
      'title': 'Photography',
      'text':
          'Creative captures and visual storytelling for personal branding, content, and memorable moments.'
    },
    {
      'title': 'Digital Content',
      'text':
          'Creative assets and polished presentation pieces to help your brand stand out online.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: PortfolioLayout.margin(context), vertical: 56),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('WHAT I OFFER',
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.grey,
                letterSpacing: 3)),
        const SizedBox(height: 18),
        Text('Services shaped around design, code, and storytelling.',
            style: TextStyle(
                fontSize: PortfolioLayout.sectionSize(context),
                fontWeight: FontWeight.w700,
                color: AppTheme.white)),
        const SizedBox(height: 24),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: PortfolioLayout.cards(context,
                  phoneSpan: 4, tabletSpan: 4, desktopSpan: 6),
              mainAxisSpacing: PortfolioLayout.gutter(context),
              crossAxisSpacing: PortfolioLayout.gutter(context),
              mainAxisExtent: MediaQuery.textScalerOf(context).scale(184)),
          itemCount: services.length,
          itemBuilder: (context, i) => Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(14)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(services[i]['title']!,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.white)),
                const SizedBox(height: 8),
                Text(services[i]['text']!,
                    style: const TextStyle(
                        fontSize: 13, color: AppTheme.grey, height: 1.6)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
            onPressed: () => context.go('/rates'),
            icon: const Icon(Icons.price_change_outlined),
            label: const Text('View rates & packages')),
      ]),
    );
  }
}

class _ReviewSection extends StatefulWidget {
  const _ReviewSection();

  @override
  State<_ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<_ReviewSection>
    with AutomaticKeepAliveClientMixin<_ReviewSection> {
  @override
  bool get wantKeepAlive => true;

  final _nameCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  int _rating = 5;
  bool _sending = false;

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final comment = _commentCtrl.text.trim();
    if (name.isEmpty || comment.isEmpty) return;
    setState(() => _sending = true);
    final err = await FirebaseService.addReview(
        ReviewEntry(name: name, comment: comment, rating: _rating));
    if (!mounted) return;
    setState(() => _sending = false);
    if (err != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Review could not be saved: $err',
              style: const TextStyle(color: AppTheme.white)),
          backgroundColor: AppTheme.surface));
      return;
    }
    _nameCtrl.clear();
    _commentCtrl.clear();
    setState(() => _rating = 5);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Thanks for your review!',
            style: TextStyle(color: AppTheme.white)),
        backgroundColor: AppTheme.surface));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: PortfolioLayout.margin(context), vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('CLIENT REVIEWS',
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.grey,
                letterSpacing: 3)),
        const SizedBox(height: 18),
        Text('Leave a quick review and rating.',
            style: TextStyle(
                fontSize: PortfolioLayout.sectionSize(context),
                fontWeight: FontWeight.w700,
                color: AppTheme.white)),
        const SizedBox(height: 18),
        PortfolioStreamBuilder<List<ReviewEntry>>(
          streamFactory: FirebaseService.reviewsStream,
          builder: (context, snap) {
            final reviews = snap.data ?? const <ReviewEntry>[];
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        color: AppTheme.surface,
                        border: Border.all(color: AppTheme.border),
                        borderRadius: BorderRadius.circular(14)),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Share your experience',
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.white)),
                          const SizedBox(height: 12),
                          TextField(
                              controller: _nameCtrl,
                              style: const TextStyle(color: AppTheme.white),
                              decoration: const InputDecoration(
                                  hintText: 'Your name',
                                  hintStyle:
                                      TextStyle(color: AppTheme.greyDark),
                                  filled: true,
                                  fillColor: AppTheme.black,
                                  border: OutlineInputBorder())),
                          const SizedBox(height: 10),
                          TextField(
                              controller: _commentCtrl,
                              maxLines: 3,
                              style: const TextStyle(color: AppTheme.white),
                              decoration: const InputDecoration(
                                  hintText: 'Write a short comment',
                                  hintStyle:
                                      TextStyle(color: AppTheme.greyDark),
                                  filled: true,
                                  fillColor: AppTheme.black,
                                  border: OutlineInputBorder())),
                          const SizedBox(height: 12),
                          Row(children: [
                            const Text('Rating:',
                                style: TextStyle(
                                    color: AppTheme.grey, fontSize: 12)),
                            const SizedBox(width: 8),
                            ...List.generate(
                                5,
                                (i) => GestureDetector(
                                    onTap: () =>
                                        setState(() => _rating = i + 1),
                                    child: Padding(
                                        padding:
                                            const EdgeInsets.only(right: 4),
                                        child: Icon(
                                            i < _rating
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: const Color(0xFFFFD166),
                                            size: 20)))),
                          ]),
                          const SizedBox(height: 14),
                          Material(
                              color:
                                  _sending ? AppTheme.border : AppTheme.white,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                  onTap: _sending ? null : _submit,
                                  child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 12),
                                      child: Text(
                                          _sending
                                              ? 'Posting…'
                                              : 'Submit Review',
                                          style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: _sending
                                                  ? AppTheme.grey
                                                  : AppTheme.black))))),
                        ]),
                  ),
                  const SizedBox(height: 16),
                  const Text('Recent feedback',
                      style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.grey,
                          letterSpacing: 2)),
                  const SizedBox(height: 8),
                  if (reviews.isEmpty)
                    const Text(
                        'No reviews yet — your first client review will appear here.',
                        style:
                            TextStyle(color: AppTheme.greyDark, fontSize: 12))
                  else
                    ...reviews.take(4).map((review) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                              color: AppTheme.surface,
                              border: Border.all(color: AppTheme.border),
                              borderRadius: BorderRadius.circular(14)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                    child: Text(review.name,
                                        style: const TextStyle(
                                            color: AppTheme.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13))),
                                Row(
                                    children: List.generate(
                                        5,
                                        (i) => Icon(
                                            i < review.rating
                                                ? Icons.star
                                                : Icons.star_border,
                                            color: const Color(0xFFFFD166),
                                            size: 14))),
                              ]),
                              const SizedBox(height: 6),
                              Text(review.comment,
                                  style: const TextStyle(
                                      color: AppTheme.grey,
                                      fontSize: 12,
                                      height: 1.5)),
                            ],
                          ),
                        )),
                ]);
          },
        ),
      ]),
    );
  }
}

class _FooterCredits extends StatelessWidget {
  const _FooterCredits();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: PortfolioLayout.margin(context), vertical: 6),
      child: const Text(
        '© 2026 Adriel Araos. Built with Flutter, Firebase, and creative web design. All rights reserved.',
        style: TextStyle(
            fontSize: 11, color: AppTheme.greyDark, letterSpacing: 0.4),
      ),
    );
  }
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks();

  static const List<Map<String, dynamic>> links = [
    {
      'label': 'Photography',
      'sub': 'Visual storytelling',
      'path': '/photography',
      'icon': Icons.camera_alt_outlined,
    },
    {
      'label': 'Projects',
      'sub': 'Code & builds',
      'path': '/projects',
      'icon': Icons.code_outlined,
    },
    {
      'label': 'About',
      'sub': 'Who I am',
      'path': '/about',
      'icon': Icons.person_outline,
    },
    {
      'label': 'Contact',
      'sub': 'Get in touch',
      'path': '/contact',
      'icon': Icons.mail_outline,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: PortfolioLayout.margin(context),
        vertical: 56,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EXPLORE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.grey,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 20),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: PortfolioLayout.cards(context,
                  phoneSpan: 2, tabletSpan: 4, desktopSpan: 3),
              mainAxisSpacing: PortfolioLayout.gutter(context),
              crossAxisSpacing: PortfolioLayout.gutter(context),
              mainAxisExtent: MediaQuery.textScalerOf(context).scale(144),
            ),
            itemCount: links.length,
            itemBuilder: (context, i) => _QuickLinkCard(data: links[i]),
          ),
        ],
      ),
    );
  }
}

class _QuickLinkCard extends StatefulWidget {
  final Map<String, dynamic> data;
  const _QuickLinkCard({required this.data});

  @override
  State<_QuickLinkCard> createState() => _QuickLinkCardState();
}

class _QuickLinkCardState extends State<_QuickLinkCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => GoRouter.of(context).go(widget.data['path']),
        child: AnimatedContainer(
          duration: PortfolioLayout.motion(context),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _hovered ? AppTheme.card : AppTheme.surface,
            border: Border.all(
              color: _hovered ? AppTheme.greyDark : AppTheme.border,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                widget.data['icon'] as IconData,
                color: _hovered ? AppTheme.white : AppTheme.grey,
                size: 20,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.data['label'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.data['sub'],
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppTheme.grey,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
