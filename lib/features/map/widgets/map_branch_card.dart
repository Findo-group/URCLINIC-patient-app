import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/map_branch.dart';

/// The selected branch (`.mapcard`): tapping it opens the clinic page; the
/// round button opens the branch in Google Maps.
class MapBranchCard extends StatelessWidget {
  const MapBranchCard({super.key, required this.branch, required this.onTap});

  final MapBranch branch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final url = branch.mapsUrl;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: AppShadows.float,
      ),
      child: AppCard(
        onTap: onTap,
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            const AppThumb(size: 56, radius: AppRadius.field),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.label,
                    style: AppText.bodyStrong.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (branch.area != null)
                    Text(branch.area!, style: AppText.caption),
                ],
              ),
            ),
            if (url != null)
              Semantics(
                button: true,
                label: context.l10n.clinicGoogleMaps,
                child: Material(
                  color: AppColors.insSoft,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => ExternalLauncher.maps(url),
                    child: const SizedBox.square(
                      dimension: AppSizes.iconBtn,
                      child: AppIcon(AppIcons.pin, color: AppColors.blue),
                    ),
                  ),
                ),
              ),
            const AppIcon(AppIcons.chevron, size: 18, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}
