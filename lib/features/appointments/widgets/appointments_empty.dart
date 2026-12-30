import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';

/// Empty state of "مواعيدي" (`.empty`): "ما في مواعيد".
class AppointmentsEmpty extends StatelessWidget {
  const AppointmentsEmpty({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: 40,
      horizontal: AppSpacing.s10,
    ),
    child: Text(
      context.l10n.appointmentsEmpty,
      textAlign: TextAlign.center,
      style: AppText.body.copyWith(color: AppColors.hint),
    ),
  );
}
