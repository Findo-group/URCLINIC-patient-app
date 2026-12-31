import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../auth/cubit/auth_session_cubit.dart';
import '../cubit/delete_account_cubit.dart';

/// "حذف الحساب" (`O.delete`), from the settings and from "طلب حذف البيانات".
/// Returns the last day the account can be restored once the server accepted
/// the request, or null when the dialog was dismissed.
Future<DateTime?> showDeleteAccountDialog(BuildContext context) async {
  final auth = context.read<AuthRepository>();
  final account = context.read<AuthSessionCubit>().state.account;
  return showDialog<DateTime>(
    context: context,
    useRootNavigator: true,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.s24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s20,
          26,
          AppSpacing.s20,
          AppSpacing.s18,
        ),
        child: BlocProvider(
          create: (_) => DeleteAccountCubit(auth, account),
          child: const _DeleteBody(),
        ),
      ),
    ),
  );
}

class _DeleteBody extends StatefulWidget {
  const _DeleteBody();

  @override
  State<_DeleteBody> createState() => _DeleteBodyState();
}

class _DeleteBodyState extends State<_DeleteBody> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final cubit = context.read<DeleteAccountCubit>();
    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, s) {
        if (s.status == DeleteAccountStatus.done) {
          Navigator.pop(context, s.restoreUntil);
        }
      },
      builder: (context, s) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s10,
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
                size: 28,
                color: AppColors.red,
              ),
            ),
          ),
          Text(
            copy.settingsDeleteAccount,
            textAlign: TextAlign.center,
            style: AppText.title.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            copy.settingsDeleteBody,
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(height: 1.9, color: AppColors.muted),
          ),
          if (cubit.needsPassword)
            AppPasswordField(
              controller: _password,
              hint: copy.commonPassword,
              errorText: s.status == DeleteAccountStatus.failure
                  ? s.failure!.message(copy)
                  : null,
            ),
          AppButton(
            copy.settingsConfirmDelete,
            variant: AppButtonVariant.red,
            loading: s.isSubmitting,
            onPressed: () => cubit.submit(_password.text),
          ),
          Align(
            child: AppLink(
              copy.widgetCancel,
              fontSize: 14,
              muted: true,
              onTap: s.isSubmitting ? null : () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
