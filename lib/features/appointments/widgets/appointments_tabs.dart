import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/appointment.dart';

/// Three equal buttons: upcoming, completed, cancelled (`.atabs`).
class AppointmentsTabs extends StatelessWidget {
  const AppointmentsTabs({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppointmentsTab selected;
  final ValueChanged<AppointmentsTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final tabs = [
      (AppointmentsTab.upcoming, AppIcons.calendar, copy.appointmentsUpcoming),
      (AppointmentsTab.completed, AppIcons.check, copy.appointmentsCompleted),
      (AppointmentsTab.cancelled, AppIcons.close, copy.appointmentsCancelled),
    ];
    return Row(
      spacing: AppSpacing.s8,
      children: [
        for (final (tab, icon, label) in tabs)
          Expanded(
            child: _TabButton(
              icon: icon,
              label: label,
              on: tab == selected,
              onTap: () => onChanged(tab),
            ),
          ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.field);
    final fg = on ? AppColors.onColor : AppColors.chipInk;
    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.blue : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: on ? AppColors.blue : AppColors.chipLine),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: AppSpacing.s6,
              children: [
                AppIcon(icon, size: 16, color: fg),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.label.copyWith(color: fg),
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
