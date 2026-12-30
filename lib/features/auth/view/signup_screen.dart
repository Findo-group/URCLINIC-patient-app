import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../cubit/signup_cubit.dart';
import '../cubit/signup_validator.dart';
import '../widgets/auth_switch_line.dart';
import '../widgets/signup_form.dart';
import '../../../data/models/social_auth.dart';
import '../../../data/repositories/app_settings_repository.dart';
import '../../../data/repositories/auth_repository.dart';
import 'otp_route_args.dart';
import '../../../core/l10n/l10n.dart';

/// Patient account registration.
class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key, this.social});

  /// Prefill when arriving from Google / Apple sign-in.
  final SocialProfileRequired? social;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => SignupCubit(
        c.read<AuthRepository>(),
        settings: c.read<AppSettingsRepository>(),
        social: social,
      ),
      child: const _SignupView(),
    );
  }
}

class _SignupView extends StatelessWidget {
  const _SignupView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SignupCubit>();

    return BlocListener<SignupCubit, SignupState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        final failure = state.failure;
        final challenge = state.challenge;

        if (state.status == SignupStatus.failure && failure != null) {
          // Field errors are shown under the fields, not in a SnackBar.
          if (state.errors.containsValue(SignupIssue.taken)) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(content: Text(failure.message(context.l10n))),
            );
        } else if (state.status == SignupStatus.success && challenge != null) {
          context.push(
            AppRoutes.otp,
            extra: OtpRouteArgs(
              phone: cubit.phone.text.trim(),
              challenge: challenge,
            ),
          );
        }
      },
      child: const AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(),
                Expanded(child: _SignupBody()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Back button, kept above the scrolling form.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.s16,
      AppSpacing.s8,
      AppSpacing.s16,
      AppSpacing.s8,
    ),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppIconButton(
        icon: AppIcons.back,
        semanticLabel: context.l10n.commonBack,
        background: AppColors.card,
        onTap: () =>
            context.canPop() ? context.pop() : context.go(AppRoutes.login),
      ),
    ),
  );
}

class _SignupBody extends StatelessWidget {
  const _SignupBody();

  @override
  Widget build(BuildContext context) {
    final social = context.read<SignupCubit>().social;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s8,
        AppSpacing.s16,
        AppSpacing.s30 + bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s11,
        children: [
          if (social != null) _SocialIntro(social.provider),
          const SignupForm(),
          if (social == null)
            AuthSwitchLine(
              prompt: context.l10n.authSignupHaveAccount,
              action: context.l10n.authLogin,
              onTap: () => context.go(AppRoutes.login),
            ),
        ],
      ),
    );
  }
}

/// Explains why the form opens after Google / Apple sign-in.
class _SocialIntro extends StatelessWidget {
  const _SocialIntro(this.provider);

  final SocialProvider provider;

  @override
  Widget build(BuildContext context) {
    final name = switch (provider) {
      SocialProvider.google => 'Google',
      SocialProvider.apple => 'Apple',
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Column(
        spacing: AppSpacing.s2,
        children: [
          Text(
            context.l10n.authSocialTitle,
            style: AppText.title.copyWith(color: AppColors.ink),
          ),
          Text(
            context.l10n.authSocialNote(name),
            textAlign: TextAlign.center,
            style: AppText.caption,
          ),
        ],
      ),
    );
  }
}
