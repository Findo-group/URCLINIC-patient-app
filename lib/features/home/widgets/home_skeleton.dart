import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';
import 'home_layout.dart';

/// Shimmer placeholder with the same layout as the loaded home screen.
class HomeSkeleton extends StatelessWidget {
  const HomeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bannerWidth = (media.size.width - AppSpacing.s16) * 0.88;
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: media.padding.bottom + 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(37),
              ),
              child: ShimmerBox(height: media.padding.top + 162, radius: 0),
            ),
            const SizedBox(height: AppSpacing.s8),
            _Strip(
              itemWidth: bannerWidth,
              itemHeight: AppSizes.bannerH,
              count: 2,
              radius: AppRadius.banner,
            ),
            const SizedBox(height: AppSpacing.s16),
            const _SectionTitle(),
            const SizedBox(height: AppSpacing.s8),
            const _Strip(
              itemWidth: 178,
              itemHeight: 56,
              count: 3,
              radius: AppRadius.sm,
            ),
            const SizedBox(height: AppSpacing.s16),
            const _SectionTitle(),
            const SizedBox(height: AppSpacing.s8),
            const HomePadded(child: _ClinicRows()),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle();

  @override
  Widget build(BuildContext context) =>
      const HomePadded(child: ShimmerBox(width: 120, height: 20));
}

class _Strip extends StatelessWidget {
  const _Strip({
    required this.itemWidth,
    required this.itemHeight,
    required this.count,
    required this.radius,
  });

  final double itemWidth;
  final double itemHeight;
  final int count;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return HomeHScroll(
      stretch: false,
      children: [
        for (var i = 0; i < count; i++)
          ShimmerBox(width: itemWidth, height: itemHeight, radius: radius),
      ],
    );
  }
}

class _ClinicRows extends StatelessWidget {
  const _ClinicRows();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.list),
      ),
      child: Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s10),
              child: Row(
                spacing: AppSpacing.s12,
                children: [
                  ShimmerBox(width: 62, height: 62, radius: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s8,
                      children: [
                        ShimmerBox(width: 150, height: 16),
                        ShimmerBox(width: 100, height: 12),
                        ShimmerBox(width: 70, height: 20, radius: 10),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
