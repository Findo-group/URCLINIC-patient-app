import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';

/// White card holding the settings rows (`.card.list`).
class SettingsCard extends StatelessWidget {
  const SettingsCard({super.key, required this.children});

  final List<SettingsRow> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++)
          DecoratedBox(
            decoration: BoxDecoration(
              border: i == children.length - 1
                  ? null
                  : const Border(bottom: BorderSide(color: AppColors.divider)),
            ),
            child: children[i],
          ),
      ],
    ),
  );
}

/// One row (`.srow`): a blue icon, the label, and a [trailing] widget; a
/// chevron when it opens something. [danger] makes it red.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    this.icon,
    required this.label,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.chevron = false,
  });

  /// Null for a row that is only text (the "حول التطبيق" list).
  final String? icon;
  final String label;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool danger;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.red : AppColors.blue;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: 15,
        ),
        child: Row(
          spacing: AppSpacing.s12,
          children: [
            if (icon != null) AppIcon(icon!, color: color),
            Expanded(
              child: Text(
                label,
                style: AppText.bodyStrong.copyWith(
                  fontWeight: FontWeight.w400,
                  color: danger ? AppColors.red : AppColors.ink,
                ),
              ),
            ),
            ?trailing,
            if (chevron)
              const AppIcon(AppIcons.chevron, size: 16, color: AppColors.hint),
          ],
        ),
      ),
    );
  }
}
