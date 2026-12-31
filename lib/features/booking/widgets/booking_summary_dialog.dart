import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/discount_text.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/ar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_summary_box.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/booking_summary_cubit.dart';

/// E4 summary (`O.summary`): a dialog with the booking rows and "تأكيد
/// الحجز". It pops the final [BookingSummaryState] once the booking is done,
/// or when the time was taken meanwhile; any other failure stays on the
/// dialog, with the reason, so the same booking can be sent again.
class BookingSummaryDialog extends StatelessWidget {
  const BookingSummaryDialog({super.key, required this.draft});

  final BookingDraft draft;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          BookingSummaryCubit(c.read<AppointmentRepository>(), draft),
      child: BlocConsumer<BookingSummaryCubit, BookingSummaryState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, s) {
          if (s.status == BookingSummaryStatus.success || s.slotTaken) {
            Navigator.pop(context, s);
          }
        },
        builder: (context, s) => _Body(draft: draft, state: s),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.draft, required this.state});

  final BookingDraft draft;
  final BookingSummaryState state;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final lang = context.languageCode;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        const Align(
          child: AppIcon(AppIcons.calendar, size: 30, color: AppColors.indigo),
        ),
        Text(
          copy.bookingSummaryTitle,
          textAlign: TextAlign.center,
          style: AppText.title.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        SummaryBox(
          children: [
            SummaryRow(
              copy.bookingSumDate,
              ArDate.fullDate(draft.dateTime, lang: lang),
            ),
            SummaryRow(
              copy.bookingSumTime,
              ArDate.time(draft.dateTime, lang: lang),
            ),
            SummaryRow(copy.bookingSumDepartment, draft.department),
            if (state.withOffer)
              SummaryRow(
                copy.offerLabel,
                discountText(
                  context,
                  value: draft.offer!.discountLabel,
                  isAmount: draft.offer!.isAmount,
                ),
                valueColor: AppColors.green,
              ),
            SummaryRow(copy.bookingSumDoctor, draft.doctor.name),
            SummaryRow(copy.bookingSumClinic, draft.clinic.label),
            if (draft.area != null)
              SummaryRow(copy.bookingSumArea, draft.area!),
            const SummaryRule(),
            SummaryRow(
              copy.bookingSumPatient,
              draft.dependant?.displayName ?? draft.patientName,
            ),
          ],
        ),
        if (state.status == BookingSummaryStatus.failure)
          Text(
            state.failure!.fieldErrors['offerId'] ??
                state.failure!.message(copy),
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.red),
          ),
        if (state.offerRejected)
          AppButton(
            copy.offerBookWithout,
            variant: AppButtonVariant.navy,
            onPressed: context.read<BookingSummaryCubit>().confirmWithoutOffer,
          )
        else
          AppButton(
            copy.bookingConfirm,
            variant: AppButtonVariant.navy,
            loading: state.isSubmitting,
            onPressed: context.read<BookingSummaryCubit>().confirm,
          ),
      ],
    );
  }
}
