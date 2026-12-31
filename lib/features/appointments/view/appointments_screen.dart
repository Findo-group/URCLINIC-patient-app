import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/error/failure.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../core/widgets/app_contact_sheet.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/cards/appointment_card.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/models/appointment.dart';
import '../../../data/repositories/appointment_repository.dart';
import '../cubit/appointments_cubit.dart';
import '../widgets/appointments_cancel.dart';
import '../widgets/appointments_empty.dart';
import '../widgets/appointments_skeleton.dart';
import '../widgets/appointments_tabs.dart';
import '../widgets/appointments_toolbar.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/locale/app_locale_cubit.dart';

/// G1 "مواعيدي" (tab root). "تواصل معنا" and tapping a card have no action
/// in the demo; "إلغاء" opens G2.
class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key, this.tab = AppointmentsTab.upcoming});

  final AppointmentsTab tab;

  @override
  Widget build(BuildContext context) {
    // One cubit for every tab, so the filter stays when the tab changes.
    return BlocProvider(
      create: (c) =>
          AppointmentsCubit(c.read<AppointmentRepository>(), tab: tab),
      child: BlocListener<AppLocaleCubit, Locale>(
        listenWhen: (a, b) => a.languageCode != b.languageCode,
        listener: (context, locale) =>
            context.read<AppointmentsCubit>().relocalize(locale.languageCode),
        child: _TabSync(tab: tab),
      ),
    );
  }
}

/// Loads the tab of the URL when it changes.
class _TabSync extends StatefulWidget {
  const _TabSync({required this.tab});

  final AppointmentsTab tab;

  @override
  State<_TabSync> createState() => _TabSyncState();
}

class _TabSyncState extends State<_TabSync> {
  @override
  void didUpdateWidget(_TabSync old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) {
      context.read<AppointmentsCubit>().selectTab(widget.tab);
    }
  }

  @override
  Widget build(BuildContext context) => const _AppointmentsView();
}

class _AppointmentsView extends StatelessWidget {
  const _AppointmentsView();

  /// G2: confirm, then "تم إلغاء الموعد", then the cancelled tab (like the
  /// demo, which moves there after 1.6 seconds).
  /// "تواصل معنا" on a booking: choose WhatsApp or a call to the clinic.
  Future<void> _contactClinic(BuildContext context, String phone) async {
    final choice = await showContactSheet(context);
    if (choice == null) return;
    final opened = switch (choice) {
      ContactChoice.whatsapp => await ExternalLauncher.whatsappChat(phone),
      ContactChoice.call => await ExternalLauncher.call(phone),
    };
    if (!opened && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  Future<void> _confirmCancel(BuildContext context, Appointment a) async {
    final cubit = context.read<AppointmentsCubit>();
    Failure? failure;
    final ok = await showAppDialog<bool>(
      context,
      builder: (ctx) => CancelConfirmBody(
        number: a.number,
        onConfirm: () async => (failure = await cubit.cancel(a.number)) == null,
      ),
    );
    if (!context.mounted) return;
    if (ok == false) {
      showAppToast(
        context,
        failure?.message(context.l10n) ?? context.l10n.errorsUnknown,
      );
      return;
    }
    if (ok != true) return;
    await showAppDialog<void>(context, builder: (_) => const CancelDoneBody());
    if (!context.mounted) return;
    context.go(
      '${AppRoutes.appointments}?tab=${AppointmentsTab.cancelled.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(
            title: context.l10n.commonMyAppointments,
            showBack: false,
          ),
          Expanded(
            child: BlocBuilder<AppointmentsCubit, AppointmentsState>(
              builder: (context, s) => ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s4,
                  AppSpacing.s16,
                  bottom + 96,
                ),
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s14,
                    children: [
                      AppointmentsTabs(
                        selected: s.tab,
                        // The tab lives in the URL (keyed route), so every
                        // link to G1 opens on its own tab ("القادمة" unless
                        // ?tab=…).
                        onChanged: (t) => context.go(
                          t == AppointmentsTab.upcoming
                              ? AppRoutes.appointments
                              : '${AppRoutes.appointments}?tab=${t.name}',
                        ),
                      ),
                      AppointmentsToolbar(state: s),
                      ..._content(context, s),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, AppointmentsState s) {
    switch (s.status) {
      case AppointmentsStatus.loading:
        return const [AppointmentsSkeleton()];
      case AppointmentsStatus.failure:
        return [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s24),
            child: AppErrorView(
              offline: s.offline,
              onRetry: () => context.read<AppointmentsCubit>().selectTab(s.tab),
            ),
          ),
        ];
      case AppointmentsStatus.ready:
        final items = s.items;
        if (items.isEmpty) return const [AppointmentsEmpty()];
        return [
          for (final a in items)
            AppointmentCard(
              appointment: a,
              onTap: () => context.push(
                '${AppRoutes.appointment}?number=${a.number}'
                '${a.isEmergency ? '&type=emergency' : ''}',
              ),
              onContact: a.clinicPhone == null
                  ? null
                  : () => _contactClinic(context, a.clinicPhone!),
              onCancel: a.status == AppointmentStatus.confirmed
                  ? () => _confirmCancel(context, a)
                  : null,
            ),
        ];
    }
  }
}
