import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_digits.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../auth/widgets/auth_widgets.dart';
import '../../auth/widgets/otp_footer.dart';
import '../cubit/contact_otp_cubit.dart';
import '../cubit/edit_profile_cubit.dart';

/// Shows the 4-digit code dialog for [change]. Completes with true when the
/// server confirmed the code, false when the patient cancelled.
/// [accountPhone] is the phone on the account, for "the number ending in …".
Future<bool> showContactOtpDialog(
  BuildContext context, {
  required ContactChange change,
  required String accountPhone,
}) async {
  final confirmed = await showAppDialog<bool>(
    context,
    barrierDismissible: false,
    builder: (_) => BlocProvider(
      create: (c) => ContactOtpCubit(c.read<ProfileRepository>(), change),
      child: _ContactOtpView(accountPhone: accountPhone),
    ),
  );
  return confirmed ?? false;
}

class _ContactOtpView extends StatelessWidget {
  const _ContactOtpView({required this.accountPhone});

  final String accountPhone;

  String _lastTwo(BuildContext context) {
    final digits = accountPhone.replaceAll(RegExp(r'\D'), '');
    final two = digits.length < 2
        ? digits
        : digits.substring(digits.length - 2);
    return context.isArabic ? two.arDigits : two;
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final cubit = context.read<ContactOtpCubit>();
    return BlocConsumer<ContactOtpCubit, ContactOtpState>(
      listener: (context, state) {
        if (state.status == ContactOtpStatus.success) {
          Navigator.of(context).pop(true);
        } else if (state.status == ContactOtpStatus.failure &&
            state.failure != null &&
            !state.codeRejected) {
          showAppToast(context, state.failure!.message(copy));
        }
      },
      builder: (context, state) {
        final isPhone = cubit.change.kind == ContactKind.phone;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            Center(child: IconBubble(isPhone ? AppIcons.phone : AppIcons.mail)),
            Text(
              isPhone ? copy.profileOtpPhoneTitle : copy.profileOtpEmailTitle,
              textAlign: TextAlign.center,
              style: AppText.h2.copyWith(fontSize: 18, color: AppColors.ink),
            ),
            Text(
              state.challenge.channel == 'sms'
                  ? copy.authCodeSentSms(_lastTwo(context))
                  : copy.authCodeSentEmail,
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: AppColors.muted),
            ),
            OtpInput(
              length: ContactOtpCubit.length,
              code: state.code,
              hasError: state.codeRejected,
              onChanged: cubit.setCode,
              resetKey: state.challenge.challenge,
            ),
            OtpFooter(
              secondsLeft: state.secondsLeft,
              codeRejected: state.codeRejected,
              busy: state.isSubmitting,
              onResend: cubit.resend,
            ),
            AppButton(
              state.isSubmitting ? copy.authVerifying : copy.authVerify,
              disabled:
                  state.isSubmitting ||
                  state.code.length != ContactOtpCubit.length,
              onPressed: cubit.verify,
            ),
            AppButton(
              copy.widgetCancel,
              variant: AppButtonVariant.ghost,
              disabled: state.isSubmitting,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        );
      },
    );
  }
}
