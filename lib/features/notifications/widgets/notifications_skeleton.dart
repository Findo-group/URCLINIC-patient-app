import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the notification cards.
class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key, this.count = 5});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: AppSpacing.s14,
      children: [
        for (var i = 0; i < count; i++)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.s16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.card),
            ),
            // The shimmer sits on the bars only, so the card stays white.
            child: const AppShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s8,
                children: [
                  ShimmerBox(width: 140, height: 14),
                  ShimmerBox(width: double.infinity, height: 12),
                  ShimmerBox(width: 90, height: 10),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
