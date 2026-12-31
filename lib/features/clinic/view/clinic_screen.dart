import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/clinic.dart';
import '../../../data/repositories/clinic_repository.dart';
import '../../emergency/widgets/emergency_sheet.dart';
import '../../offers/widgets/offer_sheet.dart';
import '../cubit/clinic_cubit.dart';
import '../widgets/clinic_actions_row.dart';
import '../widgets/clinic_emergency_card.dart';
import '../widgets/clinic_gallery.dart';
import '../widgets/clinic_offers.dart';
import '../widgets/clinic_sheets.dart';
import '../widgets/clinic_skeleton.dart';
import '../widgets/department_card.dart';

/// D1-Clinic: the branch that was opened (+ D2 hours, D3 address, D4
/// insurance sheets).
class ClinicScreen extends StatelessWidget {
  const ClinicScreen({super.key, required this.clinicId});

  final String clinicId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ClinicCubit(c.read<ClinicRepository>(), clinicId),
      // The server sends both languages: switch the shown texts without a
      // new request when the app language changes.
      child: Builder(
        builder: (context) => BlocListener<AppLocaleCubit, Locale>(
          listenWhen: (a, b) => a.languageCode != b.languageCode,
          listener: (context, locale) =>
              context.read<ClinicCubit>().relocalize(locale.languageCode),
          child: const _ClinicView(),
        ),
      ),
    );
  }
}

class _ClinicView extends StatelessWidget {
  const _ClinicView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(title: context.l10n.clinicDetailsTitle, cap: false),
          // The page's rounded top edge (`.body`, radius 24): it stays fixed
          // and clips the content that scrolls under it, so it belongs to the
          // page, not to the photo. Blue shows behind its two corners.
          Expanded(
            child: ColoredBox(
              color: AppColors.blue,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.dialog),
                ),
                child: ColoredBox(
                  color: AppColors.page,
                  child: BlocBuilder<ClinicCubit, ClinicState>(
                    builder: (context, state) {
                      if (state.status == ClinicStatus.loading) {
                        return const ClinicSkeleton();
                      }
                      final clinic = state.clinic;
                      if (clinic == null) {
                        return _ClinicFailure(offline: state.offline);
                      }
                      return _ClinicBody(state: state, clinic: clinic);
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClinicBody extends StatelessWidget {
  const _ClinicBody({required this.state, required this.clinic});

  final ClinicState state;
  final Clinic clinic;

  /// The area is only needed here, so it is asked for when the sheet opens.
  Future<void> _openAddress(BuildContext context) async {
    final area = await context.read<ClinicCubit>().areaName(
      context.languageCode,
    );
    if (!context.mounted) return;
    await showAddressSheet(context, clinic, area: area);
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    void clinicOffers() => context.push(
      '${AppRoutes.clinicOffers}?id=${clinic.id}'
      '&name=${Uri.encodeComponent(clinic.name)}',
    );
    return ListView(
      padding: EdgeInsets.only(
        bottom: AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        ClinicHero(urls: clinic.photoUrls, logoUrl: clinic.logoUrl),
        const SizedBox(height: ClinicHero.logoOverhang + AppSpacing.s10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clinic.name,
                    style: AppText.title.copyWith(fontSize: 20),
                  ),
                  if (clinic.branch != null)
                    Text(
                      clinic.branch!,
                      style: AppText.body.copyWith(fontSize: 15),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s10),
                child: ClinicActionsRow(
                  actions: [
                    ClinicAction(
                      icon: AppIcons.phoneFill,
                      label: copy.clinicCall,
                      onTap: clinic.phone == null
                          ? null
                          : () => ExternalLauncher.call(clinic.phone!),
                    ),
                    ClinicAction(
                      icon: AppIcons.pinFill,
                      label: copy.commonAddress,
                      onTap: () => _openAddress(context),
                    ),
                    ClinicAction(
                      icon: AppIcons.clockFill,
                      label: copy.clinicHours,
                      onTap: () => showHoursSheet(context, clinic),
                    ),
                    // Only when the branch has insurance companies to list.
                    if (state.insurers.isNotEmpty)
                      ClinicAction(
                        icon: AppIcons.shield,
                        label: copy.commonInsurance2,
                        onTap: () =>
                            showInsuranceSheet(context, state.insurers),
                      ),
                  ],
                ),
              ),
              if (clinic.emergency)
                EmergencyCard(
                  onBook: () => showEmergencySheet(context, clinic),
                ),
            ],
          ),
        ),
        if (state.offers.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s12),
          ClinicOffers(
            offers: state.offers,
            total: state.offersTotal,
            onSeeAll: clinicOffers,
          ),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(copy.clinicDepartments, style: AppText.h2),
              const SizedBox(height: AppSpacing.s10),
              for (final d in clinic.departments) ...[
                DepartmentCard(
                  department: d,
                  onOffer: switch (state.departmentOffer(d.id)) {
                    final offer? => () => openOffer(context, offer),
                    null => null,
                  },
                  onChoose: () => context.push(
                    '${AppRoutes.doctors}?clinic=${clinic.id}&deptId=${d.id}'
                    '&dept=${Uri.encodeComponent(d.name)}',
                  ),
                ),
                const SizedBox(height: AppSpacing.s10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ClinicFailure extends StatelessWidget {
  const _ClinicFailure({required this.offline});

  final bool offline;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      children: [
        AppErrorView(
          offline: offline,
          onRetry: () => context.read<ClinicCubit>().load(),
        ),
      ],
    );
  }
}
