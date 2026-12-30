import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../reports/widgets/reports_section.dart';
import '../cubit/profile_cubits.dart';

/// H3 medical file (`R.medical`): a card per yes / no question, then the
/// medical documents. Each answer is saved as it is given.
class MedicalScreen extends StatelessWidget {
  const MedicalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) =>
          MedicalCubit(c.read<ProfileRepository>(), lang: context.languageCode),
      child: BlocConsumer<MedicalCubit, MedicalState>(
        listenWhen: (a, b) => a.saveFailures != b.saveFailures,
        listener: (context, s) =>
            showAppToast(context, context.l10n.errorsUnknown),
        builder: (context, s) {
          final cubit = context.read<MedicalCubit>();
          return Scaffold(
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
                      switch (s.status) {
                        MedicalStatus.loading => const _Skeleton(),
                        MedicalStatus.failure => AppErrorView(
                          offline: s.offline,
                          onRetry: cubit.load,
                        ),
                        MedicalStatus.ready => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.s14,
                          children: [
                            AppAlert(
                              text: context.l10n.profileMedicalNote,
                              icon: AppIcons.info,
                              info: true,
                              showIcon: false,
                            ),
                            for (final q in s.questions)
                              _QuestionCard(
                                text: q.text,
                                answer: q.answer,
                                onAnswer: (v) => cubit.answer(q.id, v),
                              ),
                            ReportsSection(
                              dependantId: null,
                              title: context.l10n.profileDocuments,
                              addLabel: context.l10n.pickerAddFiles,
                              showFormatsHint: true,
                            ),
                          ],
                        ),
                      },
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A question in its card, with the Yes / No chips under it.
class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.text,
    required this.answer,
    required this.onAnswer,
  });

  final String text;
  final bool? answer;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text(
            text,
            style: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w700),
          ),
          AppChoiceChips<bool>(
            selected: answer,
            onChanged: onAnswer,
            options: [
              (true, context.l10n.profileYes),
              (false, context.l10n.profileNo),
            ],
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpacing.s14,
    children: [
      for (var i = 0; i < 3; i++)
        AppCard(
          child: const AppShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s10,
              children: [
                ShimmerBox(width: 180, height: 14),
                ShimmerBox(width: 120, height: 32, radius: 16),
              ],
            ),
          ),
        ),
    ],
  );
}
