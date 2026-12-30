import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';

/// A card of the profile list (`.card.mitem`): a round icon, the title with a
/// grey line under it, an optional [badge] and a chevron.
class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.badge,
    this.danger = false,
    this.trailing,
  });

  final String icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  /// Unread count: shown in a dark pill before the chevron.
  final int? badge;

  /// "تسجيل خروج": red icon and title, no chevron.
  final bool danger;

  /// Replaces the chevron (e.g. a spinner while logging out).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? AppColors.red : AppColors.blue;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s14,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: danger ? AppColors.redSoft : AppColors.menuIconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: AppIcon(icon, size: 24, color: fg),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s2,
              children: [
                Text(
                  title,
                  style: AppText.h2.copyWith(
                    fontSize: 16,
                    color: danger ? AppColors.red : AppColors.ink,
                  ),
                ),
                Text(subtitle, style: AppText.caption),
              ],
            ),
          ),
          if (badge != null && badge! > 0) _Badge(badge!),
          if (trailing != null)
            trailing!
          else if (!danger)
            const AppIcon(AppIcons.chevron, size: 18, color: AppColors.hint),
        ],
      ),
    );
  }
}

/// `.nbadge`: how many notifications are unread.
class _Badge extends StatelessWidget {
  const _Badge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 24),
    height: 24,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s6),
    decoration: BoxDecoration(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    alignment: Alignment.center,
    child: Text(
      context.digits(count),
      style: AppText.caption.copyWith(
        fontSize: 12,
        color: AppColors.onColor,
        height: 1,
      ),
    ),
  );
}
