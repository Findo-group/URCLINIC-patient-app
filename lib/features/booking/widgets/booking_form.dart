import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_controls.dart';
import '../cubit/booking_cubit.dart';
import '../../reports/widgets/reports_section.dart';
import 'booking_day_strip.dart';
import 'booking_slots.dart';
import 'dependant_picker.dart';
import 'history_field.dart';

/// E3 body: day strip, times, who the booking is for, history and report.
class BookingForm extends StatelessWidget {
  const BookingForm({super.key, required this.state});

  final BookingState state;

  /// "اليوم" for today, otherwise "الأحد ٦ ديسمبر".
  String _dayTitle(BuildContext context) {
    final date = state.selectedDay!.date;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return date == today
        ? context.l10n.bookingToday
        : ArDate.weekdayDayMonth(date, lang: context.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    final s = state;
    final day = s.selectedDay;
    final copy = context.l10n;
    final canPickTime = day != null && s.slotsStatus == SlotsStatus.ready;
    final free = s.slots.where((t) => !t.booked).length;
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s4,
        AppSpacing.s16,
        AppSpacing.s24,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s14,
          children: [
            if (day != null) Text(_dayTitle(context), style: _title),
            BookingDayStrip(
              days: s.days,
              selected: day,
              onSelect: cubit.selectDay,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(copy.bookingChooseTime, style: _title),
                if (canPickTime && s.slots.isNotEmpty)
                  Text(
                    copy.bookingAvailableSlots(context.digits(free)),
                    style: AppText.caption,
                  ),
              ],
            ),
            BookingSlots(state: s),
            if (canPickTime && s.slots.isNotEmpty) ...[
              Text(copy.bookingBookingFor, style: _title),
              AppChoiceChips<bool>(
                selected: s.forDependant,
                onChanged: cubit.setForDependant,
                options: [
                  (false, copy.bookingMe),
                  (true, copy.bookingDependant),
                ],
              ),
              if (s.forDependant)
                DependantPicker(
                  dependants: s.dependants,
                  selected: s.selectedDependant,
                  onSelect: cubit.selectDependant,
                  onAdd: () async {
                    final saved = await context.push<bool>(
                      '${AppRoutes.addPatient}?from=booking',
                    );
                    if (saved == true) cubit.reloadDependants();
                  },
                ),
              HistoryField(value: s.history, onChanged: cubit.setHistory),
              // A report belongs to the patient, so it follows who the
              // booking is for.
              if (!s.forDependant || s.selectedDependant != null)
                ReportsSection(
                  dependantId: s.forDependant ? s.selectedDependant!.id : null,
                  title: copy.bookingReportOptional,
                  addLabel: copy.pickerAddReport,
                ),
            ],
          ],
        ),
      ],
    );
  }

  /// `.t18`: section titles of the form.
  static final _title = AppText.h2.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
}
