import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../services/firebase_service.dart';
import '../services/consent_service.dart';
import '../studio_theme.dart';
import '../widgets/studio_ui.dart';
import '../widgets/studio_shell.dart';

class StudioPhotography extends StatelessWidget {
  final ConsentService consent;
  const StudioPhotography({super.key, required this.consent});
  @override
  Widget build(BuildContext context) => StreamBuilder<List<PhotoEntry>>(
      stream: FirebaseService.photosStream(),
      builder: (context, snapshot) {
        final photos = snapshot.data ?? [];
        final loading = snapshot.connectionState == ConnectionState.waiting;
        return SingleChildScrollView(
            child: PageFrame(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
              const SizedBox(height: 74),
              const SectionIntro(
                  eyebrow: '03 / Photography',
                  title: 'A moment,\nworth keeping.',
                  subtitle:
                      'A collection of frames, details, and fleeting stories. I shoot with a candid perspective and a love for genuine moments.'),
              const SizedBox(height: 34),
              GlassCard(
                  child: Wrap(
                      spacing: 28,
                      runSpacing: 20,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                    SizedBox(
                        width: 520,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Eyebrow('Photography services'),
                              const SizedBox(height: 12),
                              Text('Your day, through my lens.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium),
                              const SizedBox(height: 9),
                              const Text(
                                  'Photo-only coverage with RAW capture and JPEG delivery, no advanced retouching unless arranged separately.',
                                  style: TextStyle(
                                      color: StudioPalette.muted,
                                      height: 1.65)),
                            ])),
                    StudioButton(
                        label: 'View photo rates',
                        onTap: () => context.go('/services')),
                  ])),
              const SizedBox(height: 52),
              Row(children: [
                const Expanded(child: Eyebrow('Selected frames / Gallery')),
                if (!loading && photos.isNotEmpty)
                  Text('${photos.length} images',
                      style: const TextStyle(
                          color: StudioPalette.quiet, fontSize: 12)),
              ]),
              const SizedBox(height: 20),
              if (loading)
                const _GallerySkeleton()
              else if (snapshot.hasError)
                const _GalleryEmpty(
                    message:
                        'Gallery is temporarily unavailable. You can still ask me for recent photo samples.')
              else if (photos.isEmpty)
                const _GalleryEmpty(
                    message:
                        'New photographs will appear here once the gallery is connected. Reach out to request sample work.')
              else
                LayoutBuilder(builder: (context, box) {
                  final count = box.maxWidth < 600
                      ? 2
                      : box.maxWidth < 1024
                          ? 3
                          : 4;
                  final tile = (box.maxWidth - (count - 1) * 12) / count;
                  return Wrap(spacing: 12, runSpacing: 12, children: [
                    for (final photo in photos)
                      SizedBox(width: tile, child: _GalleryPhoto(photo: photo)),
                  ]);
                }),
              StudioFooter(consent: consent),
            ])));
      });
}

class _GalleryPhoto extends StatelessWidget {
  final PhotoEntry photo;
  const _GalleryPhoto({required this.photo});
  @override
  Widget build(BuildContext context) => Semantics(
      label: 'Photo: ${photo.name}, tap to view full screen',
      button: true,
      child: InkWell(
          onTap: () => showDialog<void>(
              context: context,
              builder: (ctx) => Dialog(
                  backgroundColor: StudioPalette.bg,
                  insetPadding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                      constraints:
                          const BoxConstraints(maxWidth: 1100, maxHeight: 820),
                      child: Stack(children: [
                        Center(
                            child: Image.network(photo.url,
                                fit: BoxFit.contain,
                                semanticLabel:
                                    'Full-size photograph: ${photo.name}',
                                errorBuilder: (_, __, ___) => const Icon(
                                    Icons.broken_image_outlined,
                                    size: 50))),
                        Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                                tooltip: 'Close photograph',
                                onPressed: () => Navigator.of(ctx).pop(),
                                icon: const Icon(Icons.close_rounded,
                                    color: StudioPalette.text))),
                      ])))),
          borderRadius: BorderRadius.circular(16),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                  aspectRatio: .78,
                  child: CachedNetworkImage(
                    imageUrl: photo.thumbnailUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const _PhotoPlaceholder(),
                    errorWidget: (context, url, error) =>
                        const _PhotoPlaceholder(),
                  )))));
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();
  @override
  Widget build(BuildContext context) => Container(
      color: StudioPalette.raised,
      child: const Center(
          child: Icon(Icons.photo_camera_back_outlined,
              size: 40, color: StudioPalette.quiet)));
}

class _GallerySkeleton extends StatefulWidget {
  const _GallerySkeleton();
  @override
  State<_GallerySkeleton> createState() => _GallerySkeletonState();
}

class _GallerySkeletonState extends State<_GallerySkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300))
    ..repeat(reverse: true);
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => LayoutBuilder(builder: (context, box) {
            final count = box.maxWidth < 600
                ? 2
                : box.maxWidth < 1024
                    ? 3
                    : 4;
            final tile = (box.maxWidth - (count - 1) * 12) / count;
            return Wrap(spacing: 12, runSpacing: 12, children: [
              for (var i = 0; i < 8; i++)
                SizedBox(
                    width: tile,
                    child: AspectRatio(
                        aspectRatio: .78,
                        child: Container(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    StudioPalette.raised.withValues(alpha: .6),
                                    Color.lerp(StudioPalette.raised,
                                        StudioPalette.line, _controller.value)!
                                  ])),
                        ))),
            ]);
          }));
}

class _GalleryEmpty extends StatelessWidget {
  final String message;
  const _GalleryEmpty({required this.message});
  @override
  Widget build(BuildContext context) => GlassCard(
      child: Center(
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 45),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.collections_outlined,
                    color: StudioPalette.aqua, size: 48),
                const SizedBox(height: 18),
                Text(message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: StudioPalette.muted, height: 1.6)),
                const SizedBox(height: 20),
                StudioButton(
                    label: 'Ask for samples',
                    onTap: () => context.go('/contact')),
              ]))));
}
