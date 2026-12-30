import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/repositories/profile_repository.dart';

/// I4 "حسابك بينحذف بعد X يوم" (`R.restore`): full screen, no tabs. The days
/// left are still the mock's until the server reports them (round 3, item 11).
class PendingDeletionScreen extends StatelessWidget {
  const PendingDeletionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ProfileRepository>();
    final copy = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s16,
            AppSpacing.s16 * 2 + AppSpacing.s24,
            AppSpacing.s16,
            AppSpacing.s24,
          ),
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s12,
                children: [
                  Align(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.redCircle,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const AppIcon(
                        AppIcons.trash,
                        size: 32,
                        color: AppColors.red,
                      ),
                    ),
                  ),
                  FutureBuilder<int>(
                    future: repo.deletionDaysLeft(),
                    builder: (context, snap) => Text(
                      snap.hasData
                          ? copy.settingsDeletingIn(context.digits(snap.data!))
                          : '',
                      textAlign: TextAlign.center,
                      style: AppText.title.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    copy.settingsDeletingBody,
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(
                      height: 1.9,
                      color: AppColors.muted,
                    ),
                  ),
                  AppButton(
                    copy.settingsRestore,
                    onPressed: () async {
                      await repo.restoreAccount();
                      if (context.mounted) context.go(AppRoutes.home);
                    },
                  ),
                  Align(
                    child: AppLink(
                      copy.settingsLogout,
                      fontSize: 14,
                      muted: true,
                      onTap: () => context.go(AppRoutes.login),
                    ),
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
