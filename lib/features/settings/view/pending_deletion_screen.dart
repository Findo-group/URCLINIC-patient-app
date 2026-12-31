import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/days_left.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../auth/cubit/auth_session_cubit.dart';

/// I4 "حسابك بينحذف بعد X يوم" (`R.restore`): full screen, no tabs. The token
/// is already revoked, so restoring goes through log in (POST /account/restore
/// needs the credentials).
class PendingDeletionScreen extends StatelessWidget {
  const PendingDeletionScreen({super.key, this.restoreUntil});

  /// Null when opened from a notification: no day count is shown.
  final DateTime? restoreUntil;

  void _leave(BuildContext context) {
    context.read<AuthSessionCubit>().expire();
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final until = restoreUntil;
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
                  Text(
                    until == null
                        ? copy.settingsDeletionPending
                        : copy.settingsDeletingIn(
                            context.digits(daysLeft(until)),
                          ),
                    textAlign: TextAlign.center,
                    style: AppText.title.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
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
                    onPressed: () => _leave(context),
                  ),
                  Align(
                    child: AppLink(
                      copy.settingsLogout,
                      fontSize: 14,
                      muted: true,
                      onTap: () => _leave(context),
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
