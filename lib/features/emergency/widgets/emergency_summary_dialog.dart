import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_summary_box.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/emergency_summary_cubit.dart';

/// F2 summary (`O.ersum`): a dialog over the emergency sheet. "تأكيد الحجز"
/// creates the request and pops the final [EmergencySummaryState]; "رجوع"
/// pops null and leaves the sheet as it was. A failure stays on the dialog,
/// with the reason, so it can be sent again.
class EmergencySummaryDialog extends StatelessWidget {
  const EmergencySummaryDialog({super.key, required this.draft});

  final EmergencyDraft draft;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          EmergencySummaryCubit(c.read<AppointmentRepository>(), draft),
      child: BlocConsumer<EmergencySummaryCubit, EmergencySummaryState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, s) {
          if (s.status == EmergencySummaryStatus.success) {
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

  final EmergencyDraft draft;
  final EmergencySummaryState state;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final area = draft.area ?? draft.clinic.area;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Align(
          child: Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.redCircle,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const AppIcon(
              AppIcons.siren,
              size: 30,
              color: AppColors.red,
            ),
          ),
        ),
        Text(
          copy.emergencySummaryTitle,
          textAlign: TextAlign.center,
          style: AppText.title.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w600,
          ),
        ),
        SummaryBox(
          children: [
            SummaryRow(
              copy.detailsType,
              copy.commonEmergency,
              valueColor: AppColors.red,
            ),
            SummaryRow(copy.emergencySumTime, copy.emergencyNow),
            SummaryRow(copy.bookingSumClinic, draft.clinic.label),
            if (area != null) SummaryRow(copy.bookingSumArea, area),
            const SummaryRule(),
            SummaryRow(
              copy.bookingSumPatient,
              draft.dependant?.displayName ?? draft.patientName,
            ),
          ],
        ),
        if (state.status == EmergencySummaryStatus.failure)
          Text(
            state.unavailable
                ? copy.errorsEmergencyUnavailable
                : state.failure!.message(copy),
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: AppColors.red),
          ),
        AppButton(
          copy.bookingConfirm,
          variant: AppButtonVariant.red,
          loading: state.isSubmitting,
          onPressed: context.read<EmergencySummaryCubit>().confirm,
        ),
        Align(
          child: AppLink(
            copy.commonBack,
            fontSize: 14,
            muted: true,
            onTap: state.isSubmitting ? null : () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }
}
