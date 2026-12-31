import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/appointment_details_cubit.dart';
import '../widgets/appointment_offer_card.dart';
import '../widgets/appointment_details_card.dart';
import '../widgets/appointment_details_extras.dart';
import '../widgets/appointment_details_skeleton.dart';
import '../widgets/clinic_actions.dart';
import '../widgets/emergency_details_card.dart';

/// G3 "تفاصيل الموعد": opened from a card in "مواعيدي" or from a
/// notification.
class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({
    super.key,
    required this.number,
    this.emergency = false,
  });

  final int number;

  /// An emergency booking: its own header, banner and buttons.
  final bool emergency;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => AppointmentDetailsCubit(
        c.read<AppointmentRepository>(),
        number,
        emergency: emergency,
      ),
      child: Scaffold(
        body: Column(
          children: [
            AppBlueHeader(
              title: emergency
                  ? context.l10n.emergencyTitle
                  : context.l10n.commonApptHash(context.digits(number)),
            ),
            Expanded(
              child:
                  BlocBuilder<AppointmentDetailsCubit, AppointmentDetailsState>(
                    builder: (context, s) => ListView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s4,
                        AppSpacing.s16,
                        AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                      ),
                      children: [_Content(state: s)],
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state});

  final AppointmentDetailsState state;

  @override
  Widget build(BuildContext context) {
    final a = state.appointment;
    switch (state.status) {
      case AppointmentDetailsStatus.loading:
        return const AppointmentDetailsSkeleton();
      case AppointmentDetailsStatus.failure:
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s24),
          child: AppErrorView(
            offline: state.offline,
            onRetry: () => context.read<AppointmentDetailsCubit>().load(),
          ),
        );
      case AppointmentDetailsStatus.ready:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s14,
          children: [
            if (a!.isEmergency)
              EmergencyDetailsCard(appointment: a)
            else ...[
              AppointmentDetailsCard(appointment: a),
              if (a.offer != null)
                AppointmentOfferCard(offer: a.offer!, clinic: a.clinicLabel),
              if (a.status == AppointmentStatus.cancelled &&
                  a.cancelledBy == CancelledBy.clinic)
                CancelReasonBox(reason: a.cancelReason ?? ''),
              if (a.history != null) MedicalHistoryCard(history: a.history!),
              for (final r in a.reports) ReportChip(report: r),
            ],
            ClinicActions(appointment: a),
          ],
        );
    }
  }
}
