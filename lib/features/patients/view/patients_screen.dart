import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_icon.dart';

import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_blue_header.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/patients_cubit.dart';
import '../widgets/patients_list.dart';
import '../widgets/patients_skeleton.dart';

/// H4 "إدارة المريض": dependants → H6, "إضافة مريض" → H5.
class PatientsScreen extends StatelessWidget {
  const PatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => PatientsCubit(c.read<ProfileRepository>()),
      child: Scaffold(
        body: BlocBuilder<PatientsCubit, PatientsState>(
          builder: (context, s) => Column(
            children: [
              AppBlueHeader(
                title: context.l10n.profileManagePatients,
                trailing: AppGlassButton(
                  icon: AppIcons.plus,
                  label: context.l10n.profileAddPatient,
                  onTap: () async {
                    final cubit = context.read<PatientsCubit>();
                    final saved = await context.push<bool>(
                      AppRoutes.addPatient,
                    );
                    if (saved == true) cubit.load();
                  },
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s16,
                    AppSpacing.s4,
                    AppSpacing.s16,
                    AppSpacing.s16,
                  ),
                  children: [
                    switch (s.status) {
                      PatientsStatus.loading => const PatientsSkeleton(),
                      PatientsStatus.failure => AppErrorView(
                        offline: s.offline,
                        onRetry: context.read<PatientsCubit>().load,
                      ),
                      PatientsStatus.ready => PatientsList(
                        items: s.items,
                        onChanged: context.read<PatientsCubit>().load,
                      ),
                    },
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
