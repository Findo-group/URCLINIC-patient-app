import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Blue page header (`.hdr`): centred title, back button at the start and an
/// optional [trailing] widget at the end. The page colour rises over its
/// bottom edge with rounded corners (`.body`, margin-top -22, radius 24), so
/// the screen body starts right under it.
class AppBlueHeader extends StatelessWidget {
  const AppBlueHeader({
    super.key,
    required this.title,
    this.onBack,
    this.showBack = true,
    this.trailing,
    this.cap = true,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;
  final bool showBack;
  final Widget? trailing;

  /// Draws the page-coloured rounded edge over the bottom. A page that puts
  /// its own rounded image right under the header turns it off.
  final bool cap;

  /// Title row under the status bar.
  static const _rowHeight = 56.0;

  /// Radius of the page colour drawn over the bottom edge.
  static const _capHeight = AppRadius.dialog;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        height: top + _rowHeight + (cap ? _capHeight : 0),
        color: AppColors.blue,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: top,
              height: _rowHeight,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: Center(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.header.copyWith(
                      color: AppColors.onColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            if (cap)
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _capHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.page,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(_capHeight),
                    ),
                  ),
                ),
              ),
            if (showBack)
              PositionedDirectional(
                start: AppSpacing.s12,
                top: top + (_rowHeight - AppSizes.headerBtn) / 2,
                child: AppGlassButton(
                  icon: AppIcons.back,
                  label: context.l10n.commonBack,
                  onTap: onBack ?? () => Navigator.of(context).maybePop(),
                ),
              ),
            if (trailing != null)
              PositionedDirectional(
                end: AppSpacing.s14,
                top: top,
                height: _rowHeight,
                child: Center(child: trailing),
              ),
          ],
        ),
      ),
    );
  }
}

/// Translucent white square on a blue header (`.hib`). [badge] shows the
/// small amber dot of the unread notifications.
class AppGlassButton extends StatelessWidget {
  const AppGlassButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = false,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: AppColors.onColor.withValues(alpha: 0.13),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: SizedBox.square(
          dimension: AppSizes.headerBtn,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AppIcon(icon, color: AppColors.onColor),
              if (badge)
                const PositionedDirectional(
                  top: 6,
                  end: 7,
                  child: SizedBox.square(
                    dimension: 10,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.badge,
                        shape: BoxShape.circle,
                      ),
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
