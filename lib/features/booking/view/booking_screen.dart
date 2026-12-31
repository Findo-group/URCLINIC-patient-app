import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/datasources/report_picker.dart';
import '../../../data/models/offer.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/medical_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_summary_cubit.dart';
import '../../reports/cubit/reports_cubit.dart';
import '../widgets/booking_bottom_bar.dart';
import '../widgets/booking_form.dart';
import '../widgets/booking_skeleton.dart';
import '../widgets/booking_summary_dialog.dart';

/// E3 booking form: E3-Day, E3-Time, E3-Dependants (+ X2 report picker,
/// X3 camera permission / denied).
class BookingScreen extends StatelessWidget {
  const BookingScreen({
    super.key,
    required this.clinicId,
    required this.departmentId,
    required this.doctorId,
    required this.department,
    this.offer,
  });

  final Offer? offer;

  final String clinicId;

  /// Server id of the department (the booking's `specialityId`).
  final String? departmentId;
  final String doctorId;
  final String department;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (c) => BookingCubit(
            c.read<ClinicRepository>(),
            c.read<ProfileRepository>(),
            clinicId: clinicId,
            departmentId: departmentId,
            doctorId: doctorId,
            offer: offer,
            lang: context.languageCode,
          ),
        ),
        // Above the form, so the uploaded files survive a change of day.
        BlocProvider(
          create: (c) => ReportsCubit(
            c.read<MedicalRepository>(),
            c.read<ReportPicker>(),
            newOnly: true,
          ),
        ),
      ],
      child: BlocListener<BookingCubit, BookingState>(
        listenWhen: (a, b) => a.patientId != b.patientId,
        listener: (context, s) =>
            context.read<ReportsCubit>().setPatient(s.patientId),
        child: _BookingView(department: department),
      ),
    );
  }
}

class _BookingView extends StatelessWidget {
  const _BookingView({required this.department});

  final String department;

  /// E4: the summary dialog. It books; when the time was taken meanwhile it
  /// closes and the form shows the times again.
  Future<void> _openSummary(BuildContext context) async {
    final cubit = context.read<BookingCubit>();
    final draft = cubit.draft(
      department: department,
      reportIds: [
        for (final r in context.read<ReportsCubit>().state.reports) r.id,
      ],
    );
    final result = await showAppDialog<BookingSummaryState>(
      context,
      builder: (ctx) => BookingSummaryDialog(draft: draft),
    );
    if (!context.mounted || result == null) return;
    if (result.status == BookingSummaryStatus.success) {
      context.go(AppRoutes.bookingSuccess, extra: (draft, result.number!));
    } else if (result.slotTaken) {
      showAppToast(context, result.failure!.message(context.l10n));
      cubit.reloadSelectedDay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingCubit>();
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, s) => Scaffold(
        bottomNavigationBar: s.status == BookingStatus.ready
            ? BookingBottomBar(
                dateTime: s.chosenDateTime,
                // A file still uploading would be left out.
                enabled:
                    s.canContinue &&
                    !context.select((ReportsCubit c) => c.state.isUploading),
                onNext: () => _openSummary(context),
              )
            : null,
        body: Column(
          children: [
            AppBlueHeader(title: context.l10n.bookingFormTitle),
            Expanded(
              child: switch (s.status) {
                BookingStatus.loading => const BookingSkeleton(),
                BookingStatus.failure => Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: Center(
                    child: AppErrorView(
                      offline: s.offline,
                      onRetry: cubit.load,
                    ),
                  ),
                ),
                BookingStatus.ready => BookingForm(state: s),
              },
            ),
          ],
        ),
      ),
    );
  }
}
