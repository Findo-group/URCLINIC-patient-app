import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/clinic.dart';

/// Department card (`.up-card` in "الأقسام") with "اختر الطبيب".
class DepartmentCard extends StatelessWidget {
  const DepartmentCard({
    super.key,
    required this.department,
    this.onChoose,
    this.onOffer,
  });

  final Department department;
  final VoidCallback? onChoose;

  /// Set when the department has an offer: a green "عرض" button shows.
  final VoidCallback? onOffer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s10,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s10,
            children: [
              Expanded(
                child: Text(
                  department.name,
                  style: AppText.h2.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (onOffer != null)
                AppButton(
                  context.l10n.clinicDepartmentOffer,
                  variant: AppButtonVariant.green,
                  small: true,
                  expand: false,
                  onPressed: onOffer,
                ),
            ],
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
