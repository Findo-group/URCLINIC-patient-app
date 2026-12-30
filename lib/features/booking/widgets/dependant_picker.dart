import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/relationship_label.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_controls.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../data/models/patient.dart';

/// The dependants as radio rows in one white card (`.deplist`), then
/// "إضافة مريض جديد". With none, a card says so and offers to add one.
class DependantPicker extends StatelessWidget {
  const DependantPicker({
    super.key,
    required this.dependants,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  final List<Dependant> dependants;
  final Dependant? selected;
  final ValueChanged<Dependant> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final copy = context.l10n;
    if (dependants.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.s20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          spacing: AppSpacing.s8,
          children: [
            Text(
              copy.bookingNoDependants,
              style: AppText.body.copyWith(color: AppColors.muted),
            ),
            AppAddButton(copy.bookingAddPatient, onPressed: onAdd),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        children: [
          for (final d in dependants)
            _Row(
              dependant: d,
              selected: d == selected,
              onTap: () => onSelect(d),
            ),
          AppLink(
            copy.bookingAddPatient,
            bold: true,
            fontSize: 14.5,
            icon: AppIcons.plus,
            onTap: onAdd,
          ),
        ],
      ),
    );
  }
}

/// `.frow`: avatar, name with the relation, radio.
class _Row extends StatelessWidget {
  const _Row({
    required this.dependant,
    required this.selected,
    required this.onTap,
  });

  final Dependant dependant;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = dependant.displayName;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s2,
            vertical: AppSpacing.s12,
          ),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.graySoft)),
          ),
          child: Row(
            spacing: AppSpacing.s10,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.insSoft,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  name.isEmpty ? '' : name.substring(0, 1),
                  style: AppText.label.copyWith(color: AppColors.navy),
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
                      style: AppText.caption.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              AppRadio(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}
