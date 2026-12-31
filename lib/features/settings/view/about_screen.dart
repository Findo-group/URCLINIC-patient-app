import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../data/models/app_settings.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../cubit/about_cubit.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/settings_card.dart';

/// I5 "حول التطبيق" (`R.about`): the information pages, which are the
/// server's links, and "طلب حذف البيانات".
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => AboutCubit(c.read<AppSettingsRepository>()),
      child: const _AboutView(),
    );
  }
}

class _AboutView extends StatelessWidget {
  const _AboutView();

  String _title(BuildContext context, LegalPage page) {
    final copy = context.l10n;
    return switch (page) {
      LegalPage.privacy => copy.commonPrivacy,
      LegalPage.terms => copy.commonTerms,
      LegalPage.help => copy.settingsHelp,
      LegalPage.cancellation => copy.settingsCancellation,
      LegalPage.about => copy.settingsAboutUs,
    };
  }

  Future<void> _open(BuildContext context, LegalPage page) async {
    final opened = await context.read<AboutCubit>().open(page);
    if (!opened && context.mounted) {
      showAppToast(context, context.l10n.errorsUnknown);
    }
  }

  Future<void> _deleteData(BuildContext context) async {
    final restoreUntil = await showDeleteAccountDialog(context);
    if (restoreUntil != null && context.mounted) {
      context.go(AppRoutes.pendingDeletion, extra: restoreUntil);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AboutCubit>();
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(title: context.l10n.commonAbout),
          Expanded(
            child: BlocBuilder<AboutCubit, AboutState>(
              builder: (context, s) => ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s4,
                  AppSpacing.s16,
                  AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  switch (s.status) {
                    AboutStatus.loading => const _Skeleton(),
                    AboutStatus.failure => AppErrorView(
                      offline: s.offline,
                      onRetry: cubit.load,
                    ),
                    AboutStatus.ready => SettingsCard(
                      children: [
                        for (final page in s.pages)
                          SettingsRow(
                            label: _title(context, page),
                            chevron: true,
                            onTap: () => _open(context, page),
                          ),
                        SettingsRow(
                          label: context.l10n.settingsDataDeletion,
                          chevron: true,
                          onTap: () => _deleteData(context),
                        ),
                      ],
                    ),
                  },
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => AppShimmer(
    child: Column(
      spacing: AppSpacing.s14,
      children: [
        for (var i = 0; i < 5; i++)
          const ShimmerBox(width: double.infinity, height: 20),
      ],
    ),
  );
}
