import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:urclinic_patient_app/core/error/failure.dart';
import 'package:urclinic_patient_app/data/models/social_auth.dart';
import 'package:urclinic_patient_app/core/router/app_routes.dart';
import 'package:urclinic_patient_app/core/widgets/app_icon.dart';
import 'package:urclinic_patient_app/core/theme/app_dimens.dart';
import 'package:urclinic_patient_app/core/widgets/app_button.dart';
import 'package:urclinic_patient_app/core/widgets/app_field.dart';
import 'package:urclinic_patient_app/core/widgets/app_inputs.dart';
import 'package:urclinic_patient_app/features/auth/cubit/login_cubit.dart';
import 'package:urclinic_patient_app/features/auth/cubit/auth_session_cubit.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_switch_line.dart';
import 'package:urclinic_patient_app/features/auth/widgets/auth_widgets.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/utils/days_left.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  void _onStateChanged(BuildContext context, LoginState state) {
    switch (state.status) {
      case LoginStatus.success:
        final account = state.account;
        if (account != null) {
          context.read<AuthSessionCubit>().authenticate(account);
          context.go(AppRoutes.home);
        }
      case LoginStatus.profileRequired:
        context.push(AppRoutes.signup, extra: state.profile);
      case LoginStatus.failure:
        final failure = state.failure!;
        if (failure.code == 'deletion_pending') {
          _confirmRestore(
            social: state.social,
            restoreUntil: failure.restoreUntil,
          );
        }
      case LoginStatus.idle:
      case LoginStatus.submitting:
        break;
    }
  }

  /// Server error that isn't tied to a field (e.g. wrong email or password).
  Failure? _bannerFailure(LoginState state) {
    final failure = state.failure;
    if (state.status != LoginStatus.failure || failure == null) return null;
    if (failure.code == 'deletion_pending') return null;
    if (failure.fieldErrors['email'] != null ||
        failure.fieldErrors['password'] != null) {
      return null;
    }
    return failure;
  }

  Future<void> _confirmRestore({
    bool social = false,
    DateTime? restoreUntil,
  }) async {
    final cubit = context.read<LoginCubit>();
    final copy = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(copy.authRestoreTitle),
        content: Text(
          restoreUntil == null
              ? copy.authRestoreBody
              : copy.authRestoreBodyDays(
                  context.digits(daysLeft(restoreUntil)),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(copy.authLater),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(copy.authRestoreTitle),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    if (social) {
      await cubit.restoreSocial();
    } else {
      await cubit.restoreAccount(email: _email.text, password: _password.text);
    }
  }

  String? _emailError(LoginState state, AppLocalizations copy) =>
      switch (state.emailIssue) {
        EmailIssue.empty => copy.authEmailRequired,
        EmailIssue.invalid => copy.authEmailInvalid,
        null => state.failure?.fieldErrors['email'],
      };

  String? _passwordError(LoginState state, AppLocalizations copy) =>
      state.passwordMissing
      ? copy.authPasswordRequired
      : state.failure?.fieldErrors['password'];

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return BlocConsumer<LoginCubit, LoginState>(
      listener: _onStateChanged,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s11,
        children: [
          const _Greeting(),
          if (_bannerFailure(state) case final failure?)
            AppAlert(
              danger: true,
              showIcon: false,
              icon: AppIcons.info,
              text: state.social && failure.code == 'account_exists'
                  ? copy.errorsSocialAccountExists
                  : failure.message(copy),
            ),
          AppField(
            label: copy.authEmail,
            child: AppTextField(
              controller: _email,
              hint: 'name@email.com',
              icon: AppIcons.mail,
              keyboardType: TextInputType.emailAddress,
              errorText: _emailError(state, copy),
              ltr: true,
            ),
          ),
          AppField(
            label: copy.commonPassword,
            child: AppPasswordField(
              controller: _password,
              hint: '••••••••',
              errorText: _passwordError(state, copy),
              onSubmitted: (_) => _submit(),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: AppLink(
              copy.authForgotPassword,
              underline: true,
              onTap: () => context.push(AppRoutes.forgotPassword),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s8),
            child: Row(
              spacing: AppSpacing.s10,
              children: [
                Expanded(
                  child: AppButton(
                    state.isSubmitting ? copy.authLoggingIn : copy.authLogin,
                    variant: AppButtonVariant.navy,
                    onPressed: _submit,
                    disabled: state.isSubmitting,
                  ),
                ),
                if (context.read<LoginCubit>().appleAvailable)
                  SocialButton.apple(
                    onTap: state.isSubmitting
                        ? null
                        : () => context.read<LoginCubit>().socialLogin(
                            SocialProvider.apple,
                          ),
                  ),
                SocialButton.google(
                  onTap: state.isSubmitting
                      ? null
                      : () => context.read<LoginCubit>().socialLogin(
                          SocialProvider.google,
                        ),
                ),
              ],
            ),
          ),
          AuthSwitchLine(
            prompt: copy.authNotMember,
            action: copy.authCreateAccount,
            onTap: () => context.push(AppRoutes.signup),
          ),
        ],
      ),
    );
  }
}

/// "مرحباً!" above the fields (`.hi`).
class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
    child: Column(
      spacing: AppSpacing.s2,
      children: [
        Text(
          context.l10n.authHi,
          style: AppText.title.copyWith(color: AppColors.ink),
        ),
        Text(context.l10n.authWelcome, style: AppText.caption),
      ],
    ),
  );
}
