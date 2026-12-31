import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/location_issue_text.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_overlays.dart';
import '../cubit/home_cubit.dart';
import 'home_filter_sheet.dart';
import 'home_sort_sheet.dart';

/// "العيادات" title with the filter and sort buttons (`.sechead`).
class HomeClinicsHeader extends StatelessWidget {
  const HomeClinicsHeader({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final active = state.filter.activeCount;
    return BlocListener<HomeCubit, HomeState>(
      listenWhen: (a, b) => a.sortFailures != b.sortFailures,
      listener: (context, s) => showAppToast(
        context,
        s.locationIssue?.text(context.l10n) ?? context.l10n.errorsNetwork,
      ),
      child: Row(
        spacing: AppSpacing.s6,
        children: [
          Expanded(
            child: Text(
              context.l10n.homeClinics,
              style: AppText.h2.copyWith(height: 1.4),
            ),
          ),
          AppChip(
            context.l10n.commonFilter,
            compact: true,
            alert: active > 0,
            badge: active,
            onTap: () async {
              final f = await showHomeFilterSheet(
                context,
                initial: state.filter,
                insuranceCompanies: state.insuranceCompanies,
                countFor: cubit.countFor,
              );
              if (f != null) cubit.applyFilter(f);
            },
          ),
          AppChip(
            context.l10n.homeSortBy,
            compact: true,
            leading: AppIcons.filter,
            trailing: AppIcons.chevronDown,
            onTap: () async {
              final s = await showHomeSortSheet(context, selected: state.sort);
              if (s != null) cubit.setSort(s);
            },
          ),
        ],
      ),
    );
  }
}
