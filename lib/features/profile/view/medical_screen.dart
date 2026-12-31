import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../reports/widgets/reports_section.dart';
import '../cubit/profile_cubits.dart';
import '../widgets/medical_questions.dart';

/// H3 medical file (`R.medical`): a card per yes / no question, then the
/// medical documents.
class MedicalScreen extends StatelessWidget {
  const MedicalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          MedicalCubit(c.read<ProfileRepository>(), lang: context.languageCode),
      child: Scaffold(
        body: Column(
          children: [
            AppBlueHeader(title: context.l10n.profileMedical),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s4,
                  AppSpacing.s16,
                  AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s14,
                    children: [
                      AppAlert(
                        text: context.l10n.profileMedicalNote,
                        icon: AppIcons.info,
                        info: true,
                        showIcon: false,
                      ),
                      const MedicalQuestions(),
                      ReportsSection(
                        dependantId: null,
                        title: context.l10n.profileDocuments,
                        addLabel: context.l10n.pickerAddFiles,
                        showFormatsHint: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
