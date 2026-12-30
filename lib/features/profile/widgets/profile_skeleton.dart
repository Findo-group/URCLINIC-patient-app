import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the profile tab: the person, then
/// a card per menu item.
class ProfileSkeleton extends StatelessWidget {
  const ProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s14,
      children: [
        const _Card(
          child: Row(
            spacing: AppSpacing.s16,
            children: [
              ShimmerBox(width: 88, height: 88, circle: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s10,
                  children: [
                    ShimmerBox(width: 140, height: 18),
                    ShimmerBox(width: 190, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (var i = 0; i < 5; i++)
          const _Card(
            child: Row(
              spacing: AppSpacing.s14,
              children: [
                ShimmerBox(width: 52, height: 52, circle: true),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.s8,
                    children: [
                      ShimmerBox(width: 120, height: 14),
                      ShimmerBox(width: 180, height: 11),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.s16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    // The shimmer sits on the bars only, so the white card stays white.
    child: AppShimmer(child: child),
  );
}
