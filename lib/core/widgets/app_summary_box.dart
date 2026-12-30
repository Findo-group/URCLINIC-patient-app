import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text.dart';
import 'app_surfaces.dart';

/// Grey box of summary rows inside a dialog (`.sumbox`). Put a [SummaryRule]
/// between two groups of rows.
class SummaryBox extends StatelessWidget {
  const SummaryBox({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s14,
      vertical: AppSpacing.s6,
    ),
    decoration: BoxDecoration(
      color: AppColors.sumBox,
      borderRadius: BorderRadius.circular(AppRadius.field),
    ),
    child: Column(children: children),
  );
}

/// `.sumbox .kv`: a 70 wide muted label and a semi-bold value.
class SummaryRow extends StatelessWidget {
  const SummaryRow(this.label, this.value, {super.key, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s10,
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: AppText.body.copyWith(color: AppColors.muted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppText.bodyStrong.copyWith(
              fontSize: 14,
              color: valueColor ?? AppColors.ink,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Dashed line between two groups of [SummaryRow]s (`.dashline`).
class SummaryRule extends StatelessWidget {
  const SummaryRule({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: AppSpacing.s2),
    child: AppDashedLine(),
  );
}
