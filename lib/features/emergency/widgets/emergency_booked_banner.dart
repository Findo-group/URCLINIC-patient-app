import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';

/// Green "تم حجز الطوارئ / توجّه الحين لـ …" box (`.erok`).
class EmergencyBookedBanner extends StatelessWidget {
  const EmergencyBookedBanner({super.key, required this.clinic});

  final String clinic;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s14,
      vertical: AppSpacing.s18,
    ),
    decoration: BoxDecoration(
      color: AppColors.okSoft,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Column(
      spacing: AppSpacing.s6,
      children: [
        const AppIcon(AppIcons.check, size: 26, color: AppColors.okInk),
        Text(
          context.l10n.emergencySuccess,
          style: AppText.h2.copyWith(fontSize: 18, color: AppColors.okInk),
        ),
        Text(
          context.l10n.emergencyGoNowTo(clinic),
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppColors.okInk),
        ),
      ],
    ),
  );
}
