import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';

/// One outlined pill under the clinic name (`.acts4 .abtn`): icon and label.
class ClinicAction extends StatelessWidget {
  const ClinicAction({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: const StadiumBorder(
        side: BorderSide(color: AppColors.blue, width: 1.5),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap ?? () {},
        child: Container(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 4,
            children: [
              AppIcon(icon, filled: true, size: 18, color: AppColors.blue),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.label.copyWith(color: AppColors.blue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The row of [ClinicAction]s: equal widths, 6 apart (`.acts4`).
class ClinicActionsRow extends StatelessWidget {
  const ClinicActionsRow({super.key, required this.actions});

  final List<ClinicAction> actions;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.s6,
    children: [for (final a in actions) Expanded(child: a)],
  );
}
