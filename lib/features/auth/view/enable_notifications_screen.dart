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
import '../../notifications/cubit/push_cubit.dart';

/// A6-Notifications. Drawn as the demo dialog (`O.notif`) over a dimmed page.
/// Both buttons go home; the first also asks for the system permission.
class EnableNotificationsScreen extends StatelessWidget {
  const EnableNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final push = context.read<PushCubit>();
    void home() => context.go(AppRoutes.home);
    return Scaffold(
      body: ColoredBox(
        color: AppColors.overlay,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Material(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.dialog),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s20,
                  26,
                  AppSpacing.s20,
                  AppSpacing.s18,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s12,
                  children: [
                    const Align(child: IconBubble(AppIcons.bell, large: true)),
                    Text(
                      copy.authEnableNotifTitle,
                      textAlign: TextAlign.center,
                      style: AppText.title.copyWith(
                        fontSize: 21,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      copy.authEnableNotifBody,
                      textAlign: TextAlign.center,
                      style: AppText.body.copyWith(
                        fontSize: 15,
                        height: 1.7,
                        color: AppColors.muted,
                      ),
                    ),
                    AppButton(
                      copy.authEnableNotif,
                      onPressed: () {
                        push.askPermission();
                        home();
                      },
                    ),
                    Align(
                      child: AppLink(
                        copy.authLater,
                        fontSize: 14,
                        onTap: () {
                          push.later();
                          home();
                        },
                        muted: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
