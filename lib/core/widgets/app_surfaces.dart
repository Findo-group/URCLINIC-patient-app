import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_button.dart';
import 'app_icon.dart';

/// White rounded card (`.up-card`).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.radius = AppRadius.card,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    return Material(
      color: AppColors.card,
      borderRadius: r,
      child: InkWell(
        borderRadius: r,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Section title row (`.up-sec`) with an optional link, e.g. "عرض الكل".
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: Text(title, style: AppText.h2)),
        if (action != null) AppLink(action!, onTap: onAction),
      ],
    );
  }
}

/// Label/value rows with dividers (`.up-kv`), e.g. appointment summary.
class AppKeyValue extends StatelessWidget {
  const AppKeyValue(this.rows, {super.key});

  /// (label, value). Value may be a String or a Widget.
  final List<(String, Object)> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s10),
            decoration: i == 0
                ? null
                : const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s12,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    rows[i].$1,
                    style: AppText.body.copyWith(color: AppColors.muted),
                  ),
                ),
                Expanded(
                  child: switch (rows[i].$2) {
                    // Inline like the demo: tags keep their own width.
                    final Widget w => Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: w,
                    ),
                    final v => Text(
                      '$v',
                      style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// White grouped list (`.up-list`) with dividers between rows.
class AppList extends StatelessWidget {
  const AppList({
    super.key,
    required this.children,
    this.radius = AppRadius.card,
    this.horizontal = AppSpacing.s14,
  });

  final List<Widget> children;
  final double radius;
  final double horizontal;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontal),
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: AppColors.divider),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// Row of [AppList] (`.up-item`): icon tile, title/subtitle, trailing, chevron.
class AppListItem extends StatelessWidget {
  const AppListItem({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.danger = false,
    this.showChevron = true,
  });

  final String title;
  final String? icon;

  /// Custom content of the 40px icon box (e.g. a flag); page background.
  final Widget? leading;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// `.up-item.out` (red), e.g. "تسجيل خروج".
  final bool danger;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final fg = danger ? AppColors.red : AppColors.blue;
    return InkWell(
      onTap: onTap ?? () {},
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              if (leading != null)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.page,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: leading,
                )
              else if (icon != null)
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: danger ? AppColors.redSoft : AppColors.blueSoft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: AppIcon(icon!, color: fg),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.bodyStrong.copyWith(
                        color: danger ? AppColors.red : AppColors.ink,
                      ),
                    ),
                    if (subtitle != null)
                      Text(subtitle!, style: AppText.caption),
                  ],
                ),
              ),
              ?trailing,
              if (showChevron)
                const AppIcon(
                  AppIcons.chevron,
                  color: AppColors.muted,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centered grey note (`.up-note`).
class AppNote extends StatelessWidget {
  const AppNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: AppText.body.copyWith(color: AppColors.inkSoft),
      ),
    );
  }
}

/// Placeholder avatar (`.up-avatar`): 60px (or 96px `xl`).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    this.large = false,
    this.icon = AppIcons.user,
    this.imageUrl,
  });

  final bool large;
  final String icon;

  /// Photo shown over the placeholder; the placeholder stays while it loads
  /// or if it fails.
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final size = large ? 96.0 : 60.0;
    final placeholder = Center(
      child: AppIcon(
        icon,
        color: AppColors.placeholder,
        size: large ? 44 : AppSizes.icon,
        strokeWidth: large ? 1.4 : 1.8,
      ),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.blueSoft,
        borderRadius: BorderRadius.circular(large ? AppRadius.xl : 20),
      ),
      child: imageUrl == null
          ? placeholder
          : Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// Clinic image (`.up-thumb`): the logo from [imageUrl], or the tooth tile
/// while it loads, when there is none, or when it fails.
class AppThumb extends StatelessWidget {
  const AppThumb({
    super.key,
    this.size = 70,
    this.radius = 20,
    this.imageUrl,
    this.placeholder = AppIcons.tooth,
  });

  final double size;
  final double radius;
  final String? imageUrl;

  /// Icon shown when there is no picture (a tooth for a clinic).
  final String placeholder;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(
      child: AppIcon(
        this.placeholder,
        color: AppColors.placeholder,
        size: 28,
        strokeWidth: 1.6,
      ),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.blueSoft,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: imageUrl == null || imageUrl!.isEmpty
          ? placeholder
          : Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) =>
                  progress == null ? child : placeholder,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// Green success check (`.up-ok`).
class AppSuccessMark extends StatelessWidget {
  const AppSuccessMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: const BoxDecoration(
        color: AppColors.greenSoft,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: const AppIcon(
        AppIcons.check,
        size: 34,
        strokeWidth: 2.4,
        color: AppColors.green,
      ),
    );
  }
}

/// Soft blue circle with an icon (`.bubble`): 60, or 84 when [large].
class IconBubble extends StatelessWidget {
  const IconBubble(this.icon, {super.key, this.large = false});

  final String icon;
  final bool large;

  @override
  Widget build(BuildContext context) => Container(
    width: large ? 84 : 60,
    height: large ? 84 : 60,
    decoration: const BoxDecoration(
      color: AppColors.blueSoft,
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: AppIcon(icon, size: large ? 38 : 26, color: AppColors.blue),
  );
}

/// Thin dashed rule (`.dashline`, `.dash`).
class AppDashedLine extends StatelessWidget {
  const AppDashedLine({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    width: double.infinity,
    child: CustomPaint(painter: _DashedLinePainter()),
  );
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.chipLine
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 8) {
      canvas.drawLine(Offset(x, 0), Offset(x + 4, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter old) => false;
}

/// Solid blue circle with a white check (`.okc`).
class AppCheckBadge extends StatelessWidget {
  const AppCheckBadge({super.key, this.size = 84, this.iconSize = 40});

  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: AppColors.green.withValues(alpha: 0.4),
      shape: BoxShape.circle,
    ),
    alignment: Alignment.center,
    child: AppIcon(AppIcons.check, size: iconSize, color: AppColors.onColor),
  );
}
