import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/clinic.dart';

/// Department card (`.up-card` in "الأقسام") with "اختر الطبيب".
class DepartmentCard extends StatelessWidget {
  const DepartmentCard({super.key, required this.department, this.onChoose});

  final Department department;
  final VoidCallback? onChoose;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s10,
        children: [
          Text(
            department.name,
            style: AppText.h2.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(
            context.l10n.clinicServicesList(
              context.joinList(department.services),
            ),
            style: AppText.bodySoft,
          ),
          AppButton(
            context.l10n.clinicChooseDoctor,
            variant: AppButtonVariant.soft,
            small: true,
            expand: false,
            onPressed: onChoose,
          ),
        ],
      ),
    );
  }
}
