import 'package:flutter/material.dart';

import '../../../data/models/clinic.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_dimens.dart';
import '../../theme/app_text.dart';
import '../app_controls.dart';
import '../app_icon.dart';
import '../app_surfaces.dart';
import '../../l10n/l10n.dart';

/// Clinic row (`.up-clinic`): thumb, name, orange offer line, tags.
class ClinicTile extends StatelessWidget {
  const ClinicTile({
    super.key,
    required this.clinic,
    this.onTap,
    this.dense = false,
  });

  final Clinic clinic;
  final VoidCallback? onTap;

  /// The home list (`.crow`): 62 thumb, tighter rows, small-radius tags.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: dense ? AppSpacing.s10 : AppSpacing.s12,
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            dense
                ? AppThumb(size: 62, radius: 16, imageUrl: clinic.logoUrl)
                : AppThumb(imageUrl: clinic.logoUrl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s2,
                children: [
                  Text(
                    clinic.label,
                    style: AppText.bodyStrong.copyWith(height: 1.4),
                  ),
                  if (clinic.offerLine != null)
                    Text(
                      clinic.offerLine!,
                      style: AppText.caption.copyWith(
                        fontWeight: dense ? FontWeight.w500 : null,
                        color: dense ? AppColors.offerNote : AppColors.orange,
                      ),
                    ),
                  if (clinic.emergency || clinic.acceptsInsurance)
                    Wrap(
                      spacing: AppSpacing.s6,
                      runSpacing: AppSpacing.s6,
                      children: [
                        if (clinic.emergency)
                          AppTag(
                            context.l10n.commonEmergency,
                            tone: AppTagTone.emergency,
                            squared: dense,
                          ),
                        if (clinic.acceptsInsurance)
                          AppTag(
                            context.l10n.commonInsurance,
                            tone: AppTagTone.insurance,
                            squared: dense,
                            icon: AppIcons.shield,
                            iconFilled: true,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
