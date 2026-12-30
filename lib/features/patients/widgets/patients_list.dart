import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_surfaces.dart';
import '../../../data/models/patient.dart';

/// "إدارة المريض": a card per dependant (→ H6) and "+ إضافة مريض" (→ H5),
/// or the empty state. [onChanged] runs when the opened screen saved
/// something.
class PatientsList extends StatelessWidget {
  const PatientsList({super.key, required this.items, required this.onChanged});

  final List<Dependant> items;
  final VoidCallback onChanged;

  Future<void> _open(BuildContext context, String route) async {
    final saved = await context.push<bool>(route);
    if (saved == true) onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    final add = AppButton(
      copy.profileAddPatient,
      icon: AppIcons.plus,
      dense: true,
      onPressed: () => _open(context, AppRoutes.addPatient),
    );
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 90),
        child: Column(
          spacing: AppSpacing.s12,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: AppColors.socialBg,
                borderRadius: BorderRadius.circular(AppRadius.dialog),
              ),
              alignment: Alignment.center,
              child: const AppIcon(
                AppIcons.users,
                size: 48,
                color: AppColors.hint,
              ),
            ),
            Text(
              copy.profileNoPatients,
              style: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w700),
            ),
            add,
            Text(
              copy.profileNoPatientsHint,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(fontSize: 11.5),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s14,
      children: [
        for (final d in items)
          _PatientCard(
            dependant: d,
            onTap: () => _open(context, '${AppRoutes.patientData}?id=${d.id}'),
          ),
        add,
      ],
    );
  }
}

/// `.depcard`: initial, name with the relation under it, chevron.
class _PatientCard extends StatelessWidget {
  const _PatientCard({required this.dependant, required this.onTap});

  final Dependant dependant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = dependant.displayName;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.insSoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              name.isEmpty ? '' : name.substring(0, 1),
              style: AppText.title.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppText.bodyStrong.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  dependant.relationship.label(context.l10n),
                  style: AppText.caption,
                ),
              ],
            ),
          ),
          const AppIcon(AppIcons.chevron, size: 18, color: AppColors.hint),
        ],
      ),
    );
  }
}
