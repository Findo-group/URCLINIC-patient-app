import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../data/models/doctor.dart';

/// Time slots (`.tgrid` / `.slot`): 3 columns, 44 high; booked = dark grey
/// with "محجوز".
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.selected,
    required this.onSelect,
  });

  final List<TimeSlot> slots;
  final TimeSlot? selected;
  final ValueChanged<TimeSlot> onSelect;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.s8 * 2) / 3;
        return Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            for (final s in slots) SizedBox(width: w, child: _slot(context, s)),
          ],
        );
      },
    );
  }

  Widget _slot(BuildContext context, TimeSlot s) {
    final on = s == selected;
    final bg = s.booked
        ? AppColors.booked
        : on
        ? AppColors.blue
        : AppColors.card;
    final fg = s.booked
        ? AppColors.chipLine
        : on
        ? AppColors.onColor
        : AppColors.ink;
    final r = BorderRadius.circular(AppRadius.field);
    return Semantics(
      selected: on,
      enabled: !s.booked,
      button: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(
            color: s.booked
                ? AppColors.booked
                : (on ? AppColors.blue : AppColors.chipLine),
          ),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: s.booked ? null : () => onSelect(s),
          child: SizedBox(
            height: 44,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  ArDate.time(s.time, lang: context.languageCode),
                  style: AppText.label.copyWith(
                    fontSize: s.booked ? 12 : 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    color: fg,
                  ),
                ),
                if (s.booked)
                  Text(
                    context.l10n.bookingBooked,
                    style: AppText.caption.copyWith(
                      fontSize: 10.5,
                      height: 1.2,
                      color: AppColors.onColor,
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
