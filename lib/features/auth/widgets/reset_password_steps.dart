import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../cubit/reset_password_cubit.dart';
import 'auth_widgets.dart';
import 'otp_footer.dart';

/// The emailed 6-digit code, drawn like the registration code page.
class ResetCodeStep extends StatelessWidget {
  const ResetCodeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final cubit = context.read<ResetPasswordCubit>();
    final state = context.watch<ResetPasswordCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s18,
            vertical: AppSpacing.s28,
          ),
          child: Column(
            spacing: AppSpacing.s12,
            children: [
              const IconBubble(AppIcons.mail),
              Text(
                copy.authOtpHeading,
                textAlign: TextAlign.center,
                style: AppText.h2.copyWith(fontSize: 18, color: AppColors.ink),
              ),
              Text(
                copy.authResetCodeSent(cubit.email),
                textAlign: TextAlign.center,
                style: AppText.body.copyWith(color: AppColors.muted),
              ),
              OtpInput(
                length: ResetPasswordCubit.length,
                code: state.code,
                hasError: state.codeRejected,
                onChanged: cubit.setCode,
              ),
              OtpFooter(
                secondsLeft: state.secondsLeft,
                codeRejected: state.codeRejected,
                busy: state.busy,
                onResend: cubit.resend,
              ),
            ],
          ),
        ),
        AppButton(
          state.busy ? copy.authVerifying : copy.authVerify,
          disabled:
              state.busy || state.code.length != ResetPasswordCubit.length,
          onPressed: cubit.verify,
        ),
      ],
    );
  }
}

/// The new password and its confirmation.
class NewPasswordStep extends StatefulWidget {
  const NewPasswordStep({super.key});

  @override
  State<NewPasswordStep> createState() => _NewPasswordStepState();
}

class _NewPasswordStepState extends State<NewPasswordStep> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<ResetPasswordCubit>().submit(
      _password.text,
      _confirmation.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final state = context.watch<ResetPasswordCubit>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        AppField(
          label: copy.authNewPassword,
          child: AppPasswordField(
            controller: _password,
            errorText: state.issue == NewPasswordIssue.tooShort
                ? copy.authPasswordTooShort
                : state.failure?.fieldErrors['password'],
          ),
        ),
        AppField(
          label: copy.authConfirmPassword,
          child: AppPasswordField(
            controller: _confirmation,
            onSubmitted: (_) => _submit(),
            errorText: state.issue == NewPasswordIssue.mismatch
                ? copy.authPasswordMismatch
                : null,
          ),
        ),
        AppButton(
          copy.authSavePassword,
          loading: state.busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}
