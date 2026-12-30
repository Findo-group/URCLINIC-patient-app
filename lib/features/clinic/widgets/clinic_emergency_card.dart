import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';

/// Red "طوارئ ٢٤/٧" bar (`.erbtn`): the whole bar opens the booking sheet.
class EmergencyCard extends StatelessWidget {
  const EmergencyCard({super.key, this.onBook});

  final VoidCallback? onBook;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.sm);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 12,
            color: AppColors.redShadow,
          ),
        ],
      ),
      child: Material(
        color: AppColors.red,
        borderRadius: r,
        child: InkWell(
          borderRadius: r,
          onTap: onBook,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s12,
            ),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.onColor.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const AppIcon(
                    AppIcons.siren,
                    size: 20,
                    color: AppColors.onColor,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      Text(
                        context.l10n.commonEmergency,
                        style: AppText.h2.copyWith(
                          fontSize: 16,
                          color: AppColors.onColor,
                        ),
                      ),
                      Text(
                        context.l10n.clinicEmergencyHint,
                        style: AppText.caption.copyWith(
                          fontSize: 11.5,
                          color: AppColors.onColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    context.l10n.clinicBookNow,
                    maxLines: 1,
                    style: AppText.label.copyWith(
                      fontSize: 13.5,
                      color: AppColors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
