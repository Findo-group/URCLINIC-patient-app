import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/auto_slide.dart';
import '../../../core/widgets/app_icon.dart';
import '../../home/widgets/home_widgets.dart';

/// Clinic hero (`.hero`): the inside photos, full width, with the logo
/// overlapping the bottom.
///
/// The photo area is always [ratio] wide to tall, so the height follows the
/// screen width on every device. Photos should be uploaded at that ratio
/// (2:1, 1200x600 or more): `BoxFit.cover` crops any other shape from the
/// centre. The photos have square corners: the rounded top edge belongs to
/// the page (see the clinic screen), which clips whatever scrolls under it.
class ClinicHero extends StatelessWidget {
  const ClinicHero({super.key, required this.urls, this.logoUrl});

  /// Aspect ratio of the photo area, width / height.
  static const ratio = 2.0;

  /// How far the logo hangs below the photos (`.clogo` bottom -38).
  static const logoOverhang = 38.0;

  final List<String> urls;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AspectRatio(
          aspectRatio: ratio,
          child: _Gallery(urls: urls),
        ),
        PositionedDirectional(
          start: AppSpacing.s16,
          bottom: -logoOverhang,
          child: ClinicLogo(url: logoUrl),
        ),
      ],
    );
  }
}

/// Swipeable photos with the "١ / ٤" counter and dots. It moves on its own
/// every 4 seconds and pauses for 6 after a touch.
class _Gallery extends StatefulWidget {
  const _Gallery({required this.urls});

  final List<String> urls;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();
  late final AutoSlide _slide;
  int _index = 0;

  int get _count => widget.urls.isEmpty ? 1 : widget.urls.length;

  @override
  void initState() {
    super.initState();
    _slide = AutoSlide(onTick: _next);
  }

  void _next() {
    if (!_controller.hasClients || _count < 2) return;
    _controller.animateToPage(
      (_index + 1) % _count,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _slide.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final counter = context.pageCounter(_index + 1, _count);
    return Semantics(
      image: true,
      label: '${context.l10n.clinicPhotos}, $counter',
      child: Listener(
        onPointerDown: (_) => _slide.touch(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: _count,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => i < widget.urls.length
                  ? Image.network(
                      widget.urls[i],
                      fit: BoxFit.cover,
                      // Same placeholder while loading and when it fails.
                      loadingBuilder: (_, child, progress) =>
                          progress == null ? child : const _Placeholder(),
                      errorBuilder: (_, _, _) => const _Placeholder(),
                    )
                  : const _Placeholder(),
            ),
            if (widget.urls.isNotEmpty) ...[
              PositionedDirectional(
                top: 14,
                end: AppSpacing.s16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.counterBg,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      counter,
                      style: AppText.caption.copyWith(
                        fontSize: 12,
                        color: AppColors.onColor,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: AppSpacing.s10,
                child: IgnorePointer(
                  child: PageDots(count: _count, index: _index, onImage: true),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Light-blue page with a tooth, shown when a photo is missing.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.blueSoft,
    child: Center(
      child: AppIcon(
        AppIcons.tooth,
        size: 44,
        strokeWidth: 1.4,
        color: AppColors.placeholder,
      ),
    ),
  );
}

/// Round logo with a white ring (`.clogo`, 80).
class ClinicLogo extends StatelessWidget {
  const ClinicLogo({super.key, this.url});

  /// Null = tooth placeholder.
  final String? url;

  static const size = 80.0;

  @override
  Widget build(BuildContext context) {
    const tooth = AppIcon(
      AppIcons.tooth,
      size: 34,
      strokeWidth: 1.4,
      color: AppColors.blue,
    );
    return Semantics(
      image: true,
      label: context.l10n.clinicLogo,
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: url == null ? AppColors.logoBg : AppColors.card,
          border: Border.all(color: AppColors.card, width: 4),
        ),
        child: url == null
            ? tooth
            : Image.network(
                url!,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => tooth,
              ),
      ),
    );
  }
}
