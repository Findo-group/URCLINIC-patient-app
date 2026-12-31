import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../data/models/appointment_filter.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../../../data/repositories/profile_repository.dart';
import '../cubit/appointments_filter_cubit.dart';

/// Opens the G1 filter sheet (`O.apfilter`). Returns the filter to apply, or
/// null when it was dismissed.
Future<AppointmentFilter?> showAppointmentsFilterSheet(
  BuildContext context, {
  required AppointmentFilter initial,
}) async {
  final cubit = AppointmentsFilterCubit(
    context.read<AppointmentRepository>(),
    context.read<ProfileRepository>(),
    initial: initial,
  );
  final result = await showAppSheet<AppointmentFilter>(
    context,
    title: context.l10n.commonFilter,
    trailing: (_) => AppLink(
      context.l10n.homeClear,
      bold: true,
      fontSize: 15,
      onTap: cubit.clear,
    ),
    builder: (_) =>
        BlocProvider.value(value: cubit, child: const _FilterBody()),
  );
  await cubit.close();
  return result;
}

class _FilterBody extends StatelessWidget {
  const _FilterBody();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppointmentsFilterCubit>();
    return BlocBuilder<AppointmentsFilterCubit, AppointmentsFilterState>(
      builder: (context, s) => switch (s.status) {
        FilterSheetStatus.loading => const _FilterSkeleton(),
        FilterSheetStatus.failure => AppErrorView(
          offline: s.offline,
          onRetry: cubit.load,
        ),
        FilterSheetStatus.ready => _Choices(state: s),
      },
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.state});

  final AppointmentsFilterState state;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final cubit = context.read<AppointmentsFilterCubit>();
    final draft = state.draft;
    final count = state.count;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s12,
              children: [
                _Section<String>(
                  title: copy.commonPatient,
                  selected: draft.patient,
                  onPick: (v) => cubit.pick(draft.withPatient(v)),
                  choices: [
                    (AppointmentFilter.me, copy.bookingMe, null),
                    for (final p in state.patients) (p.id, p.name, null),
                  ],
                ),
                _Section<int>(
                  title: copy.commonDoctor,
                  selected: draft.doctorId,
                  onPick: (v) => cubit.pick(draft.withDoctor(v)),
                  choices: [
                    for (final d in state.choices.doctors)
                      (d.id, d.name, d.branch),
                  ],
                ),
                _Section<int>(
                  title: copy.commonClinic,
                  selected: draft.branchId,
                  onPick: (v) => cubit.pick(draft.withBranch(v)),
                  choices: [
                    for (final b in state.choices.branches)
                      (b.id, b.label, null),
                  ],
                ),
              ],
            ),
          ),
        ),
        AppButton(
          count == null
              ? copy.appointmentsShowResults
              : copy.homeShowResults(context.digits(count)),
          loading: state.counting,
          onPressed: () => Navigator.pop(context, draft),
        ),
      ],
    );
  }
}

/// Placeholder of the choice rows while they load.
class _FilterSkeleton extends StatelessWidget {
  const _FilterSkeleton();

  @override
  Widget build(BuildContext context) {
    return const AppShimmer(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
        children: [
          ShimmerBox(width: 90),
          ShimmerBox(height: 46, radius: AppRadius.sm),
          ShimmerBox(height: 46, radius: AppRadius.sm),
          ShimmerBox(width: 90),
          ShimmerBox(height: 46, radius: AppRadius.sm),
          ShimmerBox(height: 46, radius: AppRadius.sm),
        ],
      ),
    );
  }
}

/// A titled group of radio choices; "الكل" (null) always comes first.
class _Section<T> extends StatelessWidget {
  const _Section({
    required this.title,
    required this.selected,
    required this.onPick,
    required this.choices,
  });

  final String title;
  final T? selected;
  final ValueChanged<T?> onPick;

  /// (value, title, subtitle)
  final List<(T, String, String?)> choices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s6,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s4),
          child: Text(
            title,
            style: AppText.label.copyWith(
              fontSize: 13,
              color: AppColors.sectionInk,
            ),
          ),
        ),
        _Choice(
          title: context.l10n.homeAll,
          on: selected == null,
          onTap: () => onPick(null),
        ),
        for (final (value, label, subtitle) in choices)
          _Choice(
            title: label,
            subtitle: subtitle,
            on: selected == value,
            onTap: () => onPick(value),
          ),
      ],
    );
  }
}

/// `.hfopt`: white row with a thin outline, blue when chosen.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.on,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(AppRadius.sm);
    return Semantics(
      selected: on,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: r,
          side: BorderSide(color: on ? AppColors.blue : AppColors.softLine),
        ),
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s12),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.bodyStrong),
                      if (subtitle != null)
                        Text(subtitle!, style: AppText.caption),
                    ],
                  ),
                ),
                AppRadio(selected: on),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
