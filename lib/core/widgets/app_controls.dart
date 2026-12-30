import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Status / info tag (`.up-tag`).
enum AppTagTone { neutral, emergency, insurance, info, ok, warn, dependant, ad }

class AppTag extends StatelessWidget {
  const AppTag(
    this.label, {
    super.key,
    this.tone = AppTagTone.neutral,
    this.large = false,
    this.squared = false,
    this.icon,
    this.iconFilled = false,
  });

  final String label;
  final AppTagTone tone;

  /// Small-radius tag of the clinic rows (`.ertag`, `.instag`).
  final bool squared;

  /// `.up-tag.lg`
  final bool large;
  final String? icon;
  final bool iconFilled;

  (Color, Color) get _colors => switch (tone) {
    AppTagTone.neutral => (AppColors.graySoft, AppColors.muted),
    AppTagTone.emergency => (AppColors.redSoft, AppColors.redInk),
    AppTagTone.insurance => (AppColors.insSoft, AppColors.blueInk),
    AppTagTone.info => (AppColors.blueSoft, AppColors.blueInk),
    AppTagTone.ok => (AppColors.greenSoft, AppColors.green),
    AppTagTone.warn => (AppColors.amberSoft, AppColors.amber),
    AppTagTone.dependant => (AppColors.dependantSoft, AppColors.dependant),
    AppTagTone.ad => (AppColors.card, AppColors.navy),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors;
    return Container(
      height: large ? 26 : 22,
      padding: EdgeInsets.symmetric(
        horizontal: large ? AppSpacing.s10 : AppSpacing.s8,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(squared ? 7 : AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: squared ? 3 : AppSpacing.s6,
        children: [
          if (icon != null)
            AppIcon(
              icon!,
              color: fg,
              size: squared ? 13 : 12,
              filled: iconFilled,
            ),
          Text(
            label,
            style: AppText.caption.copyWith(
              color: fg,
              fontSize: squared ? 12 : (large ? 12.5 : 11.5),
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pill segmented control (`.up-seg`), e.g. القادمة / مكتمل / تم الإلغاء.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.full = true,
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onChanged;

  /// `.up-seg.full`: segments share the width.
  final bool full;

  @override
  Widget build(BuildContext context) {
    final segments = [
      for (final (value, label) in options)
        _segment(value == selected, label, () => onChanged(value)),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
        spacing: AppSpacing.s6,
        children: [for (final s in segments) full ? Expanded(child: s) : s],
      ),
    );
  }

  Widget _segment(bool on, String label, VoidCallback onTap) {
    return Material(
      color: on ? AppColors.navy : Colors.transparent,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Container(
          height: AppSizes.touchMin,
          padding: EdgeInsets.symmetric(
            horizontal: full ? AppSpacing.s8 : AppSpacing.s24,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: on ? AppColors.onColor : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Square checkbox (`.up-box`), optionally with a label (`.up-check`).
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.dense = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget? label;

  /// The small form consent row (`.agree`): 18px box, 12.5 muted text.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: dense ? 18 : 20,
      height: dense ? 18 : 20,
      decoration: BoxDecoration(
        color: value ? AppColors.blue : AppColors.card,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: value ? AppColors.blue : AppColors.checkLine,
          width: 2,
        ),
      ),
      child: value
          ? const AppIcon(
              AppIcons.check,
              size: 16,
              strokeWidth: 3,
              color: AppColors.onColor,
            )
          : null,
    );
    return InkWell(
      onTap: () => onChanged(!value),
      child: Container(
        constraints: BoxConstraints(minHeight: dense ? 0 : AppSizes.touchMin),
        padding: EdgeInsets.symmetric(vertical: dense ? AppSpacing.s4 : 0),
        child: Row(
          crossAxisAlignment: dense
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          spacing: dense ? AppSpacing.s8 : AppSpacing.s10,
          children: [
            box,
            if (label != null)
              Expanded(
                child: DefaultTextStyle.merge(
                  style: dense
                      ? AppText.caption
                      : AppText.body.copyWith(fontSize: 13.5, height: 1.7),
                  child: label!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Round radio (`.up-radio`).
class AppRadio extends StatelessWidget {
  const AppRadio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.card,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.blue : AppColors.checkLine,
          width: selected ? 6 : 2,
        ),
      ),
    );
  }
}

/// Switch (`.switch`): 48x28.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 48,
          height: 28,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? AppColors.blue : AppColors.toggleOff,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 150),
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Radio row (`.up-who > .up-opt`): radio, label and an optional trailing
/// widget (e.g. relation tag). Inside sheets the demo uses the page colour.
class AppOption extends StatelessWidget {
  const AppOption({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.trailing,
    this.background = AppColors.card,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.md);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: selected ? AppColors.blueSoft : background,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(
            color: selected ? AppColors.blue : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: AppSizes.controlH),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
            child: Row(
              spacing: AppSpacing.s12,
              children: [
                AppRadio(selected: selected),
                Expanded(
                  child: Text(
                    label,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Separate choice pills (`.seg > .chip`), e.g. ذكر / أنثى.
class AppChoiceChips<T> extends StatelessWidget {
  const AppChoiceChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.s8,
    children: [
      for (final (value, label) in options)
        _chip(value == selected, label, () => onChanged(value)),
    ],
  );

  Widget _chip(bool on, String label, VoidCallback onTap) {
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      button: true,
      // The pill is 36 high; the tap area keeps the 44 minimum.
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: AppSizes.touchMin,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              decoration: BoxDecoration(
                color: on ? AppColors.blue : AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(
                  color: on ? AppColors.blue : AppColors.chipLine,
                ),
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppText.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: on ? AppColors.onColor : AppColors.chipInk,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
