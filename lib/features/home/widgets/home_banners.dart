import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/auto_slide.dart';
import '../../../core/widgets/snap_physics.dart';
import '../../../data/models/home_feed.dart';
import 'home_widgets.dart';

/// Ad banners strip with page dots (`.banners`, `.dots`). Each banner is 88%
/// of the screen, so the next one peeks in.
class HomeBanners extends StatefulWidget {
  const HomeBanners({super.key, required this.banners, required this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner> onTap;

  @override
  State<HomeBanners> createState() => _HomeBannersState();
}

class _HomeBannersState extends State<HomeBanners> {
  final _controller = ScrollController();
  int _index = 0;
  double _step = 1;

  static const _gap = 10.0;

  late final AutoSlide _slide;

  void _next() {
    if (!_controller.hasClients || widget.banners.length < 2) return;
    final next = (_index + 1) % widget.banners.length;
    _controller.animateTo(
      next == 0
          ? 0
          : (next * _step).clamp(0, _controller.position.maxScrollExtent),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
    );
  }

  @override
  void initState() {
    super.initState();
    _slide = AutoSlide(onTick: _next);
    _controller.addListener(() {
      final i = (_controller.offset / _step).round().clamp(
        0,
        widget.banners.length - 1,
      );
      if (i != _index) setState(() => _index = i);
    });
  }

  @override
  void dispose() {
    _slide.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.banners.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - AppSpacing.s16) * 0.88;
        _step = width + _gap;
        return Column(
          spacing: AppSpacing.s6,
          children: [
            SizedBox(
              height: AppSizes.bannerH,
              child: Listener(
                onPointerDown: (_) => _slide.touch(),
                child: ListView.separated(
                  controller: _controller,
                  scrollDirection: Axis.horizontal,
                  physics: SnapPhysics(_step),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                  ),
                  itemCount: widget.banners.length,
                  separatorBuilder: (_, _) => const SizedBox(width: _gap),
                  itemBuilder: (_, i) => HomeBannerCard(
                    banner: widget.banners[i],
                    width: width,
                    onTap: () => widget.onTap(widget.banners[i]),
                  ),
                ),
              ),
            ),
            PageDots(count: widget.banners.length, index: _index),
          ],
        );
      },
    );
  }
}
