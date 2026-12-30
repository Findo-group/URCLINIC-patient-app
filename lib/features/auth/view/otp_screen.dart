import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_blue_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../cubit/auth_session_cubit.dart';
import '../cubit/otp_cubit.dart';
import '../../../data/models/verification_challenge.dart';
import '../../../data/repositories/auth_repository.dart';
import '../widgets/auth_widgets.dart';
import '../widgets/otp_footer.dart';
import '../../../core/l10n/l10n.dart';

class OtpScreen extends StatelessWidget {
  const OtpScreen({super.key, required this.phone, required this.challenge});

  final String phone;
  final VerificationChallenge challenge;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          OtpCubit(context.read<AuthRepository>(), challenge: challenge),
      child: _OtpView(phone: phone),
    );
  }
}

class _OtpView extends StatelessWidget {
  const _OtpView({required this.phone});

  final String phone;

  String get _phoneLastTwo {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length < 2 ? digits : digits.substring(digits.length - 2);
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return BlocConsumer<OtpCubit, OtpState>(
      listener: (context, state) {
        if (state.status == OtpStatus.success && state.account != null) {
          context.read<AuthSessionCubit>().authenticate(state.account!);
          context.go(AppRoutes.enableNotifications);
        } else if (state.status == OtpStatus.failure &&
            state.failure != null &&
            !state.codeRejected) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(state.failure!.message(context.l10n))),
            );
        }
      },
      builder: (context, state) => Scaffold(
        body: Column(
          children: [
            AppBlueHeader(
              title: copy.authOtpTitle,
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.login),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.s16,
                  AppSpacing.s4,
                  AppSpacing.s16,
                  AppSpacing.s24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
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
                          const IconBubble(AppIcons.phone),
                          Text(
                            copy.authOtpHeading,
                            style: AppText.h2.copyWith(
                              fontSize: 18,
                              color: AppColors.ink,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            state.challenge.channel == 'sms'
                                ? copy.authCodeSentSms(
                                    context.isArabic
                                        ? _phoneLastTwo.arDigits
                                        : _phoneLastTwo,
                                  )
                                : copy.authCodeSentEmail,
                            textAlign: TextAlign.center,
                            style: AppText.body.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                          OtpInput(
                            length: OtpCubit.length,
                            code: state.code,
                            hasError: state.codeRejected,
                            onChanged: context.read<OtpCubit>().setCode,
                            resetKey: state.challenge,
                          ),
                          OtpFooter(
                            secondsLeft: state.secondsLeft,
                            codeRejected: state.codeRejected,
                            busy: state.isSubmitting,
                            onResend: context.read<OtpCubit>().resend,
                          ),
                        ],
                      ),
                    ),
                    AppButton(
                      state.isSubmitting ? copy.authVerifying : copy.authVerify,
                      disabled:
                          state.isSubmitting ||
                          state.code.length != OtpCubit.length,
                      onPressed: context.read<OtpCubit>().verify,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
