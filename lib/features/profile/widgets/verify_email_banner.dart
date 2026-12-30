import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';

/// "وثّق بريدك الإلكتروني" (`.verify`): shown while the email is not verified.
class VerifyEmailBanner extends StatelessWidget {
  const VerifyEmailBanner({super.key, required this.onResend});

  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: AppColors.verifyBg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.verifyLine),
      ),
      child: Row(
        spacing: AppSpacing.s10,
        children: [
          const AppIcon(AppIcons.mail, color: AppColors.verifyIcon),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.profileVerifyTitle,
                  style: AppText.bodyStrong.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.verifyInk,
                  ),
                ),
                Text(
                  context.l10n.profileVerifyBody,
                  style: AppText.caption.copyWith(
                    fontSize: 11.5,
                    color: AppColors.verifyInk,
                  ),
                ),
              ],
            ),
          ),
          AppLink(context.l10n.profileResend, bold: true, onTap: onResend),
        ],
      ),
    );
  }
}
