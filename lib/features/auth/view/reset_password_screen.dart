import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../data/repositories/auth_repository.dart';
import '../cubit/reset_password_cubit.dart';
import '../widgets/reset_password_steps.dart';

/// "نسيت كلمة المرور" after the email was sent: the code, then the new
/// password, then back to log in.
class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => ResetPasswordCubit(c.read<AuthRepository>(), email: email),
      child: const _ResetPasswordView(),
    );
  }
}

class _ResetPasswordView extends StatelessWidget {
  const _ResetPasswordView();

  void _onStateChanged(BuildContext context, ResetPasswordState state) {
    if (state.step == ResetPasswordStep.done) {
      showAppToast(context, context.l10n.authPasswordChanged);
      context.go(AppRoutes.login);
      return;
    }
    final failure = state.failure;
    // A wrong code is shown under the boxes, a bad password under its field.
    if (failure == null ||
        (state.codeRejected && state.step == ResetPasswordStep.code) ||
        failure.fieldErrors.containsKey('password')) {
      return;
    }
    showAppToast(context, failure.message(context.l10n));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          AppBlueHeader(
            title: context.l10n.authForgotTitle,
            onBack: () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.login),
          ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.s16,
                AppSpacing.s4,
                AppSpacing.s16,
                AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
              ),
              child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
                listenWhen: (a, b) =>
                    a.step != b.step || a.failure != b.failure,
                listener: _onStateChanged,
                buildWhen: (a, b) => a.step != b.step,
                builder: (context, state) => switch (state.step) {
                  ResetPasswordStep.code => const ResetCodeStep(),
                  _ => const NewPasswordStep(),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
