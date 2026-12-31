import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_inputs.dart';
import '../../../core/widgets/app_overlays.dart';
import '../../../core/widgets/app_surfaces.dart';

/// Asks for the current password before the email is changed. Returns it, or
/// null when dismissed. [wrong]: the last one was rejected.
Future<String?> showEmailPasswordDialog(
  BuildContext context, {
  required bool wrong,
}) => showAppDialog<String>(
  context,
  builder: (_) => _EmailPasswordBody(wrong: wrong),
);

class _EmailPasswordBody extends StatefulWidget {
  const _EmailPasswordBody({required this.wrong});

  final bool wrong;

  @override
  State<_EmailPasswordBody> createState() => _EmailPasswordBodyState();
}

class _EmailPasswordBodyState extends State<_EmailPasswordBody> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.isNotEmpty) Navigator.pop(context, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        const Center(child: IconBubble(AppIcons.mail)),
        Text(
          copy.profileEmailPasswordTitle,
          textAlign: TextAlign.center,
          style: AppText.h2.copyWith(fontSize: 18, color: AppColors.ink),
        ),
        Text(
          copy.profileEmailPasswordBody,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppColors.muted),
        ),
        AppPasswordField(
          controller: _password,
          hint: copy.settingsCurrentPassword,
          errorText: widget.wrong ? copy.settingsWrongCurrentPassword : null,
          onSubmitted: (_) => _submit(),
        ),
        AppButton(copy.profileContinue, onPressed: _submit),
        Align(
          child: AppLink(
            copy.widgetCancel,
            fontSize: 14,
            muted: true,
            onTap: () => Navigator.pop(context),
          ),
        ),
      ],
    );
  }
}
