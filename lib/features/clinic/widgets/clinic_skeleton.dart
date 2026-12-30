import 'package:flutter/material.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_shimmer.dart';
import 'clinic_gallery.dart';

/// Shimmer placeholder with the layout of the loaded clinic page.
class ClinicSkeleton extends StatelessWidget {
  const ClinicSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return AppShimmer(
      child: ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          ShimmerBox(height: width / ClinicHero.ratio, radius: 0),
          const SizedBox(height: ClinicHero.logoOverhang + AppSpacing.s10),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                ShimmerBox(width: 200, height: 22),
                ShimmerBox(width: 120, height: 14),
                Row(
                  spacing: AppSpacing.s6,
                  children: [
                    Expanded(child: ShimmerBox(height: 42, radius: 21)),
                    Expanded(child: ShimmerBox(height: 42, radius: 21)),
                    Expanded(child: ShimmerBox(height: 42, radius: 21)),
                  ],
                ),
                ShimmerBox(height: 56, radius: AppRadius.sm),
                ShimmerBox(width: 100, height: 18),
                ShimmerBox(height: 58, radius: AppRadius.field),
                ShimmerBox(width: 100, height: 18),
                ShimmerBox(height: 100, radius: AppRadius.card),
                ShimmerBox(height: 100, radius: AppRadius.card),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
