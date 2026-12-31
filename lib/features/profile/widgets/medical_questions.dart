import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../cubit/profile_cubits.dart';

/// The yes / no questions of the [MedicalCubit] above, a card each. Each
/// answer is saved as it is given.
class MedicalQuestions extends StatelessWidget {
  const MedicalQuestions({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MedicalCubit>();
    return BlocConsumer<MedicalCubit, MedicalState>(
      listenWhen: (a, b) => a.saveFailures != b.saveFailures,
      listener: (context, s) =>
          showAppToast(context, context.l10n.errorsUnknown),
      builder: (context, s) => switch (s.status) {
        MedicalStatus.loading => const _Skeleton(),
        MedicalStatus.failure => AppErrorView(
          offline: s.offline,
          onRetry: cubit.load,
        ),
        MedicalStatus.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s14,
          children: [
            for (final q in s.questions)
              _QuestionCard(
                text: q.text,
                answer: q.answer,
                onAnswer: (v) => cubit.answer(q.id, v),
              ),
          ],
        ),
      },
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
