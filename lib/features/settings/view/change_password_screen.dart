import 'package:flutter/material.dart';

import '../../auth/cubit/auth_session_cubit.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/repositories/auth_repository.dart';
import '../cubit/change_password_cubit.dart';
import '../widgets/change_password_form.dart';

/// I2 change password. On success shows a toast and returns to I1.
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ChangePasswordCubit(
        c.read<AuthRepository>(),
        account: c.read<AuthSessionCubit>().state.account,
      ),
      child: const _ChangePasswordView(),
    );
  }
}

class _ChangePasswordView extends StatelessWidget {
  const _ChangePasswordView();

  void _onStateChanged(BuildContext context, ChangePasswordState state) {
    if (state.status == ChangePasswordStatus.success) {
      final session = context.read<AuthSessionCubit>();
      if (session.state.account case final account?) {
        session.authenticate(account.withPassword());
      }
      showAppToast(context, context.l10n.settingsPasswordChanged);
      context.pop();
      return;
    }
    final failure = state.failure;
    if (state.status == ChangePasswordStatus.failure && failure != null) {
      showAppToast(context, failure.message(context.l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChangePasswordCubit, ChangePasswordState>(
      listener: _onStateChanged,
      child: Scaffold(
        body: Column(
          children: [
            AppBlueHeader(title: context.l10n.settingsChangePassword),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s4,
                  AppSpacing.s16,
                  AppSpacing.s16,
                ),
                children: const [ChangePasswordForm()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
