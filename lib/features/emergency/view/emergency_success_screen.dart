import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_pickers.dart';
import '../../../data/models/appointment.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../appointments/widgets/clinic_actions.dart';
import '../../appointments/widgets/emergency_details_card.dart';
import '../cubit/emergency_success_cubit.dart';
import '../widgets/emergency_booked_banner.dart';

/// F3-GoToClinic, the page after booking (`R.erdone`): the green banner, the
/// booking details, "الموقع" and "اتصل بالعيادة", and "اذهب إلى المواعيد".
/// It is not the details page opened from a card in "مواعيدي".
class EmergencySuccessScreen extends StatelessWidget {
  const EmergencySuccessScreen({
    super.key,
    required this.draft,
    required this.receipt,
  });

  final EmergencyDraft draft;
  final EmergencyReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => EmergencySuccessCubit(
        c.read<AppointmentRepository>(),
        draft,
        receipt,
      ),
      child: Scaffold(
        bottomNavigationBar: AppBottomBar(
          child: AppButton(
            context.l10n.bookingGoToAppointments,
            variant: AppButtonVariant.navy,
            onPressed: () => context.go(AppRoutes.appointments),
          ),
        ),
        body: Column(
          children: [
            AppBlueHeader(
              title: context.l10n.emergencyTitle,
              onBack: () => context.go(AppRoutes.home),
            ),
            Expanded(
              child: BlocBuilder<EmergencySuccessCubit, Appointment>(
                builder: (context, appointment) => ListView(
                  padding: const EdgeInsets.fromLTRB(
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
                        EmergencyBookedBanner(clinic: draft.clinic.label),
                        EmergencyDetailsCard(appointment: appointment),
                        ClinicActions(appointment: appointment),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
