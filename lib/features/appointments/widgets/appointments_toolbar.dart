import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_filters.dart';
import '../../../core/widgets/app_icon.dart';
import '../cubit/appointments_cubit.dart';
import 'appointments_filter_sheet.dart';

/// "فلتر" button, and "مسح الفلتر" once a filter is on (`.otool`).
class AppointmentsToolbar extends StatelessWidget {
  const AppointmentsToolbar({super.key, required this.state});

  final AppointmentsState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AppointmentsCubit>();
    final active = state.filter.activeCount;
    return Row(
      spacing: AppSpacing.s8,
      children: [
        AppChip(
          filterLabel(context, active),
          compact: true,
          alert: active > 0,
          leading: AppIcons.filter,
          onTap: () async {
            final f = await showAppointmentsFilterSheet(
              context,
              initial: state.filter,
              options: state.filterOptions,
              countFor: cubit.countFor,
            );
            if (f != null) cubit.applyFilter(f);
          },
        ),
        if (active > 0)
          AppLink(
            context.l10n.appointmentsClearFilter,
            bold: true,
            onTap: cubit.clearFilter,
          ),
      ],
    );
  }
}
