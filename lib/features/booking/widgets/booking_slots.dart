import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_icon.dart';
import '../cubit/booking_calendar.dart';
import '../cubit/booking_cubit.dart';
import 'slot_grid.dart';
import 'slots_skeleton.dart';

/// Everything under "اختر الوقت": the period switch and times in a card, or
/// the note for a leave day / a day or period with no times, or the load
/// states.
class BookingSlots extends StatelessWidget {
  const BookingSlots({super.key, required this.state});

  final BookingState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    final day = state.selectedDay;
    final l10n = context.l10n;

    switch (state.slotsStatus) {
      case SlotsStatus.loading:
        return const SlotsSkeleton();
      case SlotsStatus.failure:
        return AppErrorView(
          offline: state.slotsOffline,
          onRetry: cubit.retrySlots,
        );
      case SlotsStatus.idle:
        if (day == null) return BookingNote(l10n.bookingNoTimesDay);
        return BookingNote(
          day.status == BookingDayStatus.leave
              ? l10n.bookingDoctorOnLeave(
                  ArDate.fullDate(day.leaveEnd!, lang: context.languageCode),
                )
              : l10n.bookingNoTimesDay,
        );
      case SlotsStatus.ready:
        if (state.slots.isEmpty) return BookingNote(l10n.bookingNoTimesDay);
        final slots = state.periodSlots;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.s16),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.chipLine),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s14,
            children: [
              Row(
                spacing: AppSpacing.s8,
                children: [
                  _PeriodButton(
                    label: l10n.bookingMorning,
                    on: state.period == SlotPeriod.morning,
                    onTap: () => cubit.setPeriod(SlotPeriod.morning),
                  ),
                  _PeriodButton(
                    label: l10n.bookingEvening,
                    on: state.period == SlotPeriod.evening,
                    onTap: () => cubit.setPeriod(SlotPeriod.evening),
                  ),
                ],
              ),
              if (slots.isEmpty)
                Text(l10n.bookingNoTimesPeriod, style: AppText.caption)
              else
                SlotGrid(
                  slots: slots,
                  selected: state.selectedSlot,
                  onSelect: cubit.selectSlot,
                ),
            ],
          ),
        );
    }
  }
}

/// AM / PM switch (`.seg2 button`).
class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    required this.label,
    required this.on,
    required this.onTap,
  });

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.field);
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: on ? AppColors.daySelected : AppColors.page,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: on ? AppColors.blue : AppColors.chipLine),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: AppSpacing.s8,
            ),
            child: Text(
              label,
              style: AppText.label.copyWith(
                color: on ? AppColors.navy : AppColors.chipInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A white card with a calendar icon and one line (`.card.emptyc`): "no times
/// today", "doctor on leave".
class BookingNote extends StatelessWidget {
  const BookingNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s16,
      vertical: 26,
    ),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: Column(
      spacing: AppSpacing.s10,
      children: [
        const AppIcon(AppIcons.calendar, size: 26, color: AppColors.hint),
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppText.bodyStrong.copyWith(color: AppColors.navy),
        ),
      ],
    ),
  );
}
