import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/models/clinic.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/emergency_cubit.dart';
import '../cubit/emergency_summary_cubit.dart';
import 'emergency_summary_dialog.dart';

/// F1-Me / F1-Dependant: "حجز طوارئ" sheet over the clinic page.
///
/// The summary opens as a dialog over it, so "رجوع" there returns to the
/// sheet, like the demo (F2 → F1).
Future<void> showEmergencySheet(BuildContext context, Clinic clinic) {
  final profile = context.read<ProfileRepository>();
  final clinics = context.read<ClinicRepository>();
  final lang = context.languageCode;
  return showAppSheet<void>(
    context,
    title: context.l10n.emergencySheetTitle,
    builder: (_) => BlocProvider(
      create: (_) =>
          EmergencyCubit(profile, clinics, clinicId: clinic.id, lang: lang),
      child: _EmergencySheetBody(clinic: clinic),
    ),
  );
}

class _EmergencySheetBody extends StatelessWidget {
  const _EmergencySheetBody({required this.clinic});

  final Clinic clinic;

  /// "حجز": the summary dialog. When the request was created, the sheet
  /// closes and the page after booking opens.
  Future<void> _book(BuildContext context, EmergencyCubit cubit) async {
    final draft = cubit.draft(clinic);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final result = await showAppDialog<EmergencySummaryState>(
      context,
      builder: (_) => EmergencySummaryDialog(draft: draft),
    );
    final receipt = result?.receipt;
    if (receipt == null || !context.mounted) return;
    if (receipt.alreadyRequested) {
      showAppToast(context, context.l10n.emergencyAlreadyRequested);
    }
    navigator.pop();
    router.go(AppRoutes.emergencySuccess, extra: (draft, receipt));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EmergencyCubit>();
    return BlocBuilder<EmergencyCubit, EmergencyState>(
      builder: (context, s) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            clinic.label,
            style: AppText.body.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.s14),
          Text(
            context.l10n.emergencyBookingFor,
            style: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.s8),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              _WhoChip(
                label: context.l10n.bookingMe,
                on: s.dependant == null,
                onTap: cubit.selectMe,
              ),
              for (final d in s.dependants)
                _WhoChip(
                  label: d.displayName,
                  on: d == s.dependant,
                  onTap: () => cubit.selectDependant(d),
                ),
              _WhoChip(
                label: '+ ${context.l10n.bookingAddPatient}',
                dashed: true,
                onTap: () async {
                  final saved = await context.push<bool>(
                    '${AppRoutes.addPatient}?from=emergency',
                  );
                  if (saved == true) cubit.reloadDependants();
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          AppButton(
            context.l10n.emergencyBook,
            variant: AppButtonVariant.red,
            onPressed: () => _book(context, cubit),
          ),
        ],
      ),
    );
  }
}

/// Who the booking is for (`.erwho`): a small rounded box; blue when chosen,
/// dashed for "add a patient".
class _WhoChip extends StatelessWidget {
  const _WhoChip({
    required this.label,
    required this.onTap,
    this.on = false,
    this.dashed = false,
  });

  final String label;
  final bool on;
  final bool dashed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.tag);
    final fg = on
        ? AppColors.onColor
        : (dashed ? AppColors.blue : AppColors.ink);
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? AppColors.blue : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(
            color: on
                ? AppColors.blue
                : (dashed ? AppColors.blue : AppColors.softLine),
          ),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s8,
            ),
            child: Text(
              label,
              style: AppText.body.copyWith(
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
