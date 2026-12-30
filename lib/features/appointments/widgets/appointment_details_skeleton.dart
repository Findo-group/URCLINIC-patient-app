import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';

/// Shimmer placeholder with the layout of the details card.
class AppointmentDetailsSkeleton extends StatelessWidget {
  const AppointmentDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s16),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: AppShimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s14,
        children: [
          const ShimmerBox(width: 130, height: 18),
          for (var i = 0; i < 3; i++)
            const Row(
              spacing: AppSpacing.s12,
              children: [
                Expanded(child: ShimmerBox(height: 34)),
                Expanded(child: ShimmerBox(height: 34)),
              ],
            ),
        ],
      ),
    ),
  );
}
